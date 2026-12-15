"""
Fetch build logs and service logs for a Databricks Model Serving endpoint.

Usage:
    python scripts/fetch_logs.py <endpoint-name> <served-model-name> [--type build|service|both]

The served-model-name is formatted as: {model_name}-{version}
Example: my_rag_agent-3

Requirements: databricks-sdk
"""

import argparse
from databricks.sdk import WorkspaceClient


def fetch_logs(endpoint_name: str, served_model_name: str, log_type: str = "both") -> None:
    w = WorkspaceClient()

    if log_type in ("build", "both"):
        print(f"\n{'='*60}")
        print(f"BUILD LOGS — {endpoint_name} / {served_model_name}")
        print(f"{'='*60}")
        print("(Captures: pip installs, model load, dependency resolution)")
        print()
        try:
            result = w.serving_endpoints.build_logs(
                name=endpoint_name,
                served_model_name=served_model_name,
            )
            print(result.logs or "(no build logs available)")
        except Exception as e:
            print(f"Error fetching build logs: {e}")

    if log_type in ("service", "both"):
        print(f"\n{'='*60}")
        print(f"SERVICE LOGS — {endpoint_name} / {served_model_name}")
        print(f"{'='*60}")
        print("(Captures: predict() output, runtime errors, print() statements)")
        print()
        try:
            result = w.serving_endpoints.logs(
                name=endpoint_name,
                served_model_name=served_model_name,
            )
            print(result.logs or "(no service logs available)")
        except Exception as e:
            print(f"Error fetching service logs: {e}")


def get_endpoint_status(endpoint_name: str) -> None:
    w = WorkspaceClient()
    endpoint = w.serving_endpoints.get(name=endpoint_name)
    print(f"\nEndpoint:      {endpoint_name}")
    print(f"Ready state:   {endpoint.state.ready}")
    print(f"Update state:  {endpoint.state.config_update}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Fetch Databricks serving endpoint logs")
    parser.add_argument("endpoint_name", help="Serving endpoint name")
    parser.add_argument("served_model_name", help="Served model name, e.g. my_agent-3")
    parser.add_argument(
        "--type",
        choices=["build", "service", "both"],
        default="both",
        help="Which log type to fetch (default: both)",
    )
    parser.add_argument(
        "--status",
        action="store_true",
        help="Also print endpoint ready/update state",
    )
    args = parser.parse_args()

    if args.status:
        get_endpoint_status(args.endpoint_name)

    fetch_logs(args.endpoint_name, args.served_model_name, args.type)
