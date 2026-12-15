"""Where the object model stops in a data pipeline.

Run:  python 08_data_pipeline_boundaries.py

Companion to references/08-data-pipeline-boundaries.md.

Spark is not installed here, so `DataFrame` is a tiny stand-in with the same
shape (immutable, chainable, transformation-returning). The DESIGN is what
transfers -- swap the stand-in for pyspark.sql.DataFrame and nothing else moves.

Dividing line: objects hold state, configuration and resources.
               functions transform data.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Callable, Protocol

Row = dict[str, float | str]


# ---------------------------------------------------------------------------
# Minimal DataFrame stand-in. Pretend this is pyspark.sql.DataFrame.
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class DataFrame:
    rows: tuple[Row, ...]

    def filter(self, predicate: Callable[[Row], bool]) -> DataFrame:
        return DataFrame(tuple(r for r in self.rows if predicate(r)))

    def with_column(self, name: str, compute: Callable[[Row], float]) -> DataFrame:
        return DataFrame(tuple(r | {name: compute(r)} for r in self.rows))

    def drop_duplicates(self, key: str) -> DataFrame:
        seen, out = set(), []
        for row in self.rows:
            if row[key] not in seen:
                seen.add(row[key])
                out.append(row)
        return DataFrame(tuple(out))

    def count(self) -> int:
        return len(self.rows)

    def first(self) -> Row:
        return self.rows[0]


class SparkSession:
    """Stand-in for the real session -- an expensive, stateful resource."""

    def __init__(self, tables: dict[str, DataFrame] | None = None) -> None:
        self._tables = tables or {}
        self.reads = 0
        self.writes = 0

    def read_table(self, name: str) -> DataFrame:
        self.reads += 1
        return self._tables[name]

    def write_table(self, df: DataFrame, name: str) -> None:
        self.writes += 1
        self._tables[name] = df


# ---------------------------------------------------------------------------
# ANTI-PATTERN: the job class that owns everything.
# ---------------------------------------------------------------------------


class SalesETLBad:
    def __init__(self, env: str) -> None:
        # Creates its own session -> cannot be tested, cannot be reused.
        self.spark = SparkSession()
        self.env = env

    def run(self) -> None:
        df = self.spark.read_table(f"{self.env}.bronze.sales")
        df = df.filter(lambda r: float(r["amount"]) > 0)          # business rule
        df = df.with_column("margin", lambda r: float(r["revenue"]) - float(r["cost"]))
        df = df.drop_duplicates("order_id")
        self.spark.write_table(df, f"{self.env}.silver.sales")


# ---------------------------------------------------------------------------
# GOOD 1: transformations are pure functions. No session, no I/O.
# ---------------------------------------------------------------------------


def valid_sales(df: DataFrame) -> DataFrame:
    return df.filter(lambda r: float(r["amount"]) > 0)


def with_margin(df: DataFrame) -> DataFrame:
    return df.with_column("margin", lambda r: float(r["revenue"]) - float(r["cost"]))


def deduplicate_orders(df: DataFrame) -> DataFrame:
    return df.drop_duplicates("order_id")


def transform_sales(df: DataFrame) -> DataFrame:
    """The entire business rule, in one testable place."""
    return deduplicate_orders(with_margin(valid_sales(df)))


# ---------------------------------------------------------------------------
# GOOD 2: objects carry identity, config and resources -- and get injected.
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class TableRef:
    """Wrap the REFERENCE to a table, never the dataframe itself."""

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
    """The ONLY class that knows Spark exists."""

    spark: SparkSession

    def read(self, ref: TableRef) -> DataFrame:
        return self.spark.read_table(str(ref))

    def write(self, df: DataFrame, ref: TableRef) -> None:
        self.spark.write_table(df, str(ref))


@dataclass(frozen=True)
class SalesPipeline:
    io: TableIO
    source: TableRef
    target: TableRef

    def run(self) -> int:
        """Three lines, zero business logic. That is the goal."""
        result = transform_sales(self.io.read(self.source))
        self.io.write(result, self.target)
        return result.count()


class FakeTableIO:
    """Test double for orchestration tests. No cluster required."""

    def __init__(self, tables: dict[str, DataFrame]) -> None:
        self.tables = tables
        self.written: dict[str, DataFrame] = {}

    def read(self, ref: TableRef) -> DataFrame:
        return self.tables[str(ref)]

    def write(self, df: DataFrame, ref: TableRef) -> None:
        self.written[str(ref)] = df


def _sample() -> DataFrame:
    return DataFrame(
        (
            {"order_id": "o1", "revenue": 10.0, "cost": 6.0, "amount": 100.0},
            {"order_id": "o1", "revenue": 10.0, "cost": 6.0, "amount": 100.0},
            {"order_id": "o2", "revenue": 20.0, "cost": 5.0, "amount": 50.0},
            {"order_id": "o3", "revenue": 5.0, "cost": 1.0, "amount": -10.0},
        )
    )


def main() -> None:
    print("business logic tested with no session, no catalog, no cluster")
    result = transform_sales(_sample())
    assert result.count() == 2                      # dupe dropped, refund dropped
    assert result.first()["margin"] == 4.0
    print(f"  rows in -> 4, rows out -> {result.count()}, "
          f"margin -> {result.first()['margin']}")

    print("\norchestration tested with a fake, still no cluster")
    source = TableRef("prod", "bronze", "sales")
    target = TableRef("prod", "silver", "sales")
    fake = FakeTableIO({str(source): _sample()})
    written = SalesPipeline(fake, source, target).run()
    assert str(target) in fake.written
    print(f"  wrote {written} rows to {target}")

    print("\nsame pipeline against the real resource -- one line changes")
    spark = SparkSession({str(source): _sample()})
    rows = SalesPipeline(SparkTableIO(spark), source, target).run()
    print(f"  SparkTableIO: {spark.reads} read, {spark.writes} write, {rows} rows")

    print("\nthe anti-pattern, for contrast")
    print("  SalesETLBad.__init__ calls SparkSession() itself:")
    print("    - business rules unreachable without a cluster")
    print("    - cannot swap the source, cannot reuse the logic")
    print("    - god class: decides, reads, writes, and formats")

    print("\nrules for this domain:")
    for rule in (
        "do not wrap dataframes in your own classes -- wrap table REFERENCES",
        "exactly one class may import SparkSession",
        "never call getOrCreate() inside a job class; inject it",
        "config is a frozen value object, not a mutated dict",
        "a class with only __init__ and run() is a function in a costume",
        "inheritance between job classes is almost always wrong",
    ):
        print(f"  - {rule}")


if __name__ == "__main__":
    main()
