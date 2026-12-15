# Where the object model stops — data and ML pipelines

**Sources**
- Joseph Machado, *Should Data Pipelines in Python be Function based or Object-Oriented?* — https://www.startdataengineering.com/post/python-fp-v-oop/

> **Source note — the weak spot in this doctrine.** No authoritative source was
> found that combines a rigorous tradeoff discussion with production-grade
> Spark/Databricks OOP code. The post above is a solo engineering blog and is
> the closest partial. Everything below is original guidance, derived from the
> principles in the other references rather than cited. Treat it as a working
> position, and revise it if a better source appears.

## The tradeoff

Data code inverts the usual OOP assumption. A dataframe is already a rich
abstraction with its own algebra; wrapping it in a class of your own usually
*subtracts* capability. Meanwhile the genuinely object-shaped things in a
pipeline — sessions, connections, config, checkpoint state — are exactly the
parts that make code untestable if you let them leak everywhere.

The dividing line that follows:

**Objects hold state, configuration, and resources. Functions transform data.**

## Anti-pattern: the job class that owns everything

```python
class SalesETL:
    def __init__(self, env: str) -> None:
        self.spark = SparkSession.builder.getOrCreate()   # hidden dependency
        self.env = env

    def run(self) -> None:
        df = self.spark.read.table(f"{self.env}.bronze.sales")
        df = df.filter(F.col("amount") > 0)
        df = df.withColumn("margin", F.col("revenue") - F.col("cost"))
        df = df.dropDuplicates(["order_id"])
        df.write.mode("overwrite").saveAsTable(f"{self.env}.silver.sales")
```

Nothing here is testable without a cluster. The business rule — what a valid
sale is, how margin is computed — is welded to I/O and to a session it created
itself. This is the god-class failure (reference 09) in data clothing.

## The shape that works: pure transforms, injected resources

Transformations take a dataframe and return a dataframe. No reads, no writes,
no session:

```python
from pyspark.sql import DataFrame, functions as F


def valid_sales(df: DataFrame) -> DataFrame:
    return df.filter(F.col("amount") > 0)


def with_margin(df: DataFrame) -> DataFrame:
    return df.withColumn("margin", F.col("revenue") - F.col("cost"))


def deduplicate_orders(df: DataFrame) -> DataFrame:
    return df.dropDuplicates(["order_id"])


def transform_sales(df: DataFrame) -> DataFrame:
    """The whole business rule, in one testable place."""
    return deduplicate_orders(with_margin(valid_sales(df)))
```

These are testable against a tiny local dataframe with no fixtures, no mocks,
and no cluster.

Objects carry the things that genuinely have identity and lifecycle — config
and I/O — and get injected:

```python
from dataclasses import dataclass
from typing import Protocol


@dataclass(frozen=True)
class TableRef:
    catalog: str
    schema: str
    name: str

    def __str__(self) -> str:
        return f"{self.catalog}.{self.schema}.{self.name}"


class TableIO(Protocol):
    def read(self, ref: TableRef) -> DataFrame: ...
    def write(self, df: DataFrame, ref: TableRef) -> None: ...


@dataclass(frozen=True)
class SparkTableIO:
    """The only class that knows Spark exists."""

    spark: "SparkSession"

    def read(self, ref: TableRef) -> DataFrame:
        return self.spark.read.table(str(ref))

    def write(self, df: DataFrame, ref: TableRef) -> None:
        df.write.mode("overwrite").saveAsTable(str(ref))


@dataclass(frozen=True)
class SalesPipeline:
    io: TableIO
    source: TableRef
    target: TableRef

    def run(self) -> None:
        self.io.write(transform_sales(self.io.read(self.source)), self.target)
```

`run` is three lines and contains no business logic, which is the goal: the
logic lives in functions that need no infrastructure, and the infrastructure
lives behind one protocol with one real implementation and one fake.

## Testing what this buys you

```python
def test_margin_and_dedup(spark):
    df = spark.createDataFrame(
        [("o1", 10.0, 6.0, 100.0), ("o1", 10.0, 6.0, 100.0)],
        "order_id string, revenue double, cost double, amount double",
    )
    result = transform_sales(df)
    assert result.count() == 1
    assert result.first()["margin"] == 4.0
```

No table, no catalog, no environment. A fake `TableIO` returning a literal
dataframe covers the orchestration separately.

## Guidance for this domain

- **Do not wrap dataframes in your own classes.** You lose the API and gain
  nothing. Wrap *references* to tables instead, as above.
- **One class may know Spark.** If `SparkSession` appears in more than the I/O
  adapter, the boundary has leaked.
- **Never construct a session inside a job class.** Inject it; a job that calls
  `getOrCreate()` cannot be tested or reused.
- **Config is a frozen value object**, not a dict passed by reference and
  mutated in three notebooks.
- **Prefer a function to a class for a stage.** A stage with no state is a
  function; a class with only a `run` method and a constructor is a function
  wearing a costume.
- **Inheritance between job classes is almost always wrong.** Shared behaviour
  belongs in a shared function or an injected collaborator — a `BaseETL` with
  overridable hooks becomes the template-method trap where subclasses depend on
  parent internals (reference 01).

## Book sources

**No book covers this chapter properly.** Nothing found combines rigorous OO
tradeoff reasoning with production-grade Spark or Databricks code from an
authoritative author. The guidance above is derived from the other references in
this doctrine, not taken from a source. That is worth knowing before you trust
it as heavily as, say, reference 01.

The nearest partial substitutes:

| Source | Where in it | What it grounds here | Code |
|---|---|---|---|
| Architecture Patterns with Python — Percival & Gregory | ch. 2 (repository), ch. 4 (service layer), ch. 13 (dependency injection) | The boundary argument itself, in Python. Substitute a dataframe for the ORM and the structure holds — which is precisely the claim this chapter makes | `book-references/cosmicpython-code/src/allocation/service_layer/`, `adapters/repository.py` |
| High Performance Spark 2e — Karau, Polak & Warren | the testing and validation chapter | What is actually testable without a cluster, and where the seam has to go. *Scala-first* | https://github.com/high-performance-spark/high-performance-spark-examples · https://github.com/holdenk/spark-testing-base (both Apache-2.0) |
| Designing Data-Intensive Applications — Kleppmann | ch. 10–12 | Batch and stream boundary reasoning. Argument only, no OO code | Book only |
| Fundamentals of Data Engineering — Reis & Housley | the undercurrents chapters | Lifecycle vocabulary. No code | Book only |

Closer to the point than any of the above, though not books:
`pyspark.testing.assertDataFrameEqual` (Spark 3.5+) and `chispa` show what the
assertion side looks like once a transform is pure.
