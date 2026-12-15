"""Law of Demeter: the real problem, the fake fix, and the actual fix.

Run:  python 05_law_of_demeter.py

Companion to references/05-law-of-demeter.md.

The interesting part is the MIDDLE section. Most guidance stops at "don't chain"
and prescribes delegating getters, which distributes the coupling instead of
removing it. Kaminski's point is that the question belongs at the declaration
site, not the use site.
"""

from __future__ import annotations

from dataclasses import dataclass


# ---------------------------------------------------------------------------
# A config tree we do not own -- it is shaped by the platform, and it moves.
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class SparkConfig:
    executor_memory: str
    shuffle_partitions: int


@dataclass(frozen=True)
class ClusterConfig:
    spark: SparkConfig
    node_count: int


@dataclass(frozen=True)
class JobConfig:
    cluster: ClusterConfig
    retries: int


@dataclass(frozen=True)
class Job:
    name: str
    config: JobConfig


# ---------------------------------------------------------------------------
# BAD: reaching through four types to get one string.
# ---------------------------------------------------------------------------


class JobRunnerCoupled:
    """Depends on Job AND JobConfig AND ClusterConfig AND SparkConfig.

    It needs exactly one string. It has taken on four types' worth of coupling,
    and any reshuffle of the config tree breaks it.
    """

    def run(self, job: Job) -> str:
        memory = job.config.cluster.spark.executor_memory
        return f"launched {job.name} with {memory}"


# ---------------------------------------------------------------------------
# THE FAKE FIX: delegating getters at every level. This is WORSE.
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class ClusterConfigWithGetter:
    spark: SparkConfig
    node_count: int

    def executor_memory(self) -> str:            # 1 new permanent public method
        return self.spark.executor_memory


@dataclass(frozen=True)
class JobConfigWithGetter:
    cluster: ClusterConfigWithGetter
    retries: int

    def executor_memory(self) -> str:            # 2
        return self.cluster.executor_memory()


@dataclass(frozen=True)
class JobWithGetter:
    name: str
    config: JobConfigWithGetter

    def executor_memory(self) -> str:            # 3
        return self.config.executor_memory()


class JobRunnerWithGetters:
    def run(self, job: JobWithGetter) -> str:
        return f"launched {job.name} with {job.executor_memory()}"


# Three new public methods to satisfy a rule. `Job`'s API now advertises a Spark
# detail it should never have known about. The coupling did not disappear -- it
# was distributed, made permanent, and made harder to delete.


# ---------------------------------------------------------------------------
# THE ACTUAL FIX: pass the value, not the graph.
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class LaunchSpec:
    """A flat type the runner OWNS. One dependency, no navigation."""

    name: str
    executor_memory: str


class JobRunner:
    def run(self, spec: LaunchSpec) -> str:
        return f"launched {spec.name} with {spec.executor_memory}"


def to_launch_spec(job: Job) -> LaunchSpec:
    """Navigation happens ONCE, at the boundary, by code that legitimately
    knows the config shape."""
    return LaunchSpec(job.name, job.config.cluster.spark.executor_memory)


# ---------------------------------------------------------------------------
# The heuristic: count OWNERSHIP BOUNDARIES crossed, not dots.
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class ChainVerdict:
    expression: str
    boundaries_crossed: int

    @property
    def verdict(self) -> str:
        if self.boundaries_crossed <= 1:
            return "fine -- leave it alone"
        return "pass a flat value or an owned type instead"


def main() -> None:
    job = Job("nightly-sales", JobConfig(ClusterConfig(SparkConfig("8g", 200), 4), 3))

    print("coupled version works, but depends on 4 types:")
    print(f"  {JobRunnerCoupled().run(job)}")

    getter_job = JobWithGetter(
        "nightly-sales",
        JobConfigWithGetter(ClusterConfigWithGetter(SparkConfig("8g", 200), 4), 3),
    )
    print("\nwrapper-bloat 'fix' also works:")
    print(f"  {JobRunnerWithGetters().run(getter_job)}")
    print("  cost: 3 new permanent public methods; Job now exposes a Spark detail")

    spec = to_launch_spec(job)
    print("\nactual fix -- runner depends on ONE flat type it owns:")
    print(f"  {JobRunner().run(spec)}")
    print(f"  and the test is trivial: {JobRunner().run(LaunchSpec('t', '1g'))}")

    # All three reach the same result. The difference is what they depend on to
    # get there, which is why printing alone cannot show the cost.
    assert JobRunner().run(spec) == JobRunnerCoupled().run(job)
    assert JobRunner().run(spec) == JobRunnerWithGetters().run(getter_job)
    # And the clean one needs no config graph at all to be exercised.
    assert JobRunner().run(LaunchSpec("t", "1g")) == "launched t with 1g"

    print("\nwhat survives a config restructure:")
    print("  JobRunnerCoupled      -> breaks")
    print("  JobRunnerWithGetters  -> breaks in 3 classes instead of 1")
    print("  JobRunner             -> untouched; only to_launch_spec changes")

    print("\ncount ownership boundaries, not dots:")
    for verdict in (
        ChainVerdict("df.filter(...).select(...)  # fluent API by design", 0),
        ChainVerdict("config['a']['b']            # plain data you own", 0),
        ChainVerdict("self._store.get(key).value  # one boundary", 1),
        ChainVerdict("job.config.cluster.spark.executor_memory", 3),
    ):
        print(f"  {verdict.expression:<52} -> {verdict.verdict}")

    print(
        "\nonly add a delegating method when it NAMES a concept that belongs "
        "on that class -- never merely to shorten a chain."
    )


if __name__ == "__main__":
    main()
