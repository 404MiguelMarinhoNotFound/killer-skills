"""
Query a Databricks Model Serving endpoint with cold-start retry logic.

Handles:
- Scale-to-zero warmup (503 responses)
- Rate limits (429 responses)
- Configurable timeout and backoff

Usage:
    python scripts/query_endpoint.py <endpoint-url> "<question>" [--token TOKEN]

Requirements: requests
"""

import argparse
import os
import time
import requests


def query_endpoint(
    endpoint_url: str,
    message: str,
    token: str,
    max_retries: int = 3,
    initial_backoff: int = 30,
    timeout: int = 300,
) -> dict:
    """
    Query a Databricks serving endpoint with exponential backoff for cold starts.

    Returns the JSON response dict.
    Raises Exception after max_retries exhausted.
    """
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }
    payload = {
        "messages": [{"role": "user", "content": message}]
    }

    backoff = initial_backoff

    for attempt in range(1, max_retries + 1):
        print(f"Attempt {attempt}/{max_retries}...")
        try:
            response = requests.post(
                endpoint_url,
                headers=headers,
                json=payload,
                timeout=timeout,
            )
        except requests.exceptions.Timeout:
            print(f"Request timed out after {timeout}s.")
            if attempt < max_retries:
                print(f"Retrying in {backoff}s...")
                time.sleep(backoff)
                backoff *= 2
            continue

        if response.status_code == 200:
            return response.json()

        if response.status_code in (503, 429):
            # 503 = endpoint warming up (scale-to-zero)
            # 429 = rate limit / overloaded
            label = "warming up" if response.status_code == 503 else "rate limited"
            print(f"Endpoint {label} ({response.status_code}). Retrying in {backoff}s...")
            if attempt < max_retries:
                time.sleep(backoff)
                backoff *= 2
            continue

        # Non-retryable error
        response.raise_for_status()

    raise Exception(f"Failed after {max_retries} attempts.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Query a Databricks serving endpoint")
    parser.add_argument("endpoint_url", help="Full endpoint URL (deployment.query_endpoint)")
    parser.add_argument("message", help="User message to send")
    parser.add_argument(
        "--token",
        default=os.environ.get("DATABRICKS_TOKEN"),
        help="Databricks PAT token (defaults to DATABRICKS_TOKEN env var)",
    )
    parser.add_argument("--max-retries", type=int, default=3)
    parser.add_argument("--backoff", type=int, default=30, help="Initial backoff seconds")
    parser.add_argument("--timeout", type=int, default=300, help="Per-request timeout seconds")
    args = parser.parse_args()

    if not args.token:
        raise ValueError("No token provided. Set DATABRICKS_TOKEN or pass --token.")

    result = query_endpoint(
        endpoint_url=args.endpoint_url,
        message=args.message,
        token=args.token,
        max_retries=args.max_retries,
        initial_backoff=args.backoff,
        timeout=args.timeout,
    )
    print("\nResponse:")
    import json
    print(json.dumps(result, indent=2))
