"""
Full register → deploy template for Databricks AI agents.
Fill in the ALL-CAPS placeholders before running.

Requirements: mlflow>=3.1.3, databricks-agents>=1.1.0
"""

import os
import mlflow
from databricks import agents

# ── Configuration ─────────────────────────────────────────────────────────────

CATALOG = "my_catalog"
SCHEMA  = "my_schema"
MODEL   = "my_agent"
UC_MODEL_NAME = f"{CATALOG}.{SCHEMA}.{MODEL}"

# Workspace experiment path (must NOT be inside /Repos/...)
EXPERIMENT_PATH = f"/Users/YOU@company.com/{MODEL}_experiment"

# Secrets for external (non-Databricks) services — remove if not needed
ENVIRONMENT_VARS = {
    # "OPENAI_API_KEY": "{{secrets/MY_SCOPE/openai-api-key}}",
}

# ── Point MLflow at Unity Catalog ──────────────────────────────────────────────

mlflow.set_registry_uri("databricks-uc")
mlflow.set_experiment(EXPERIMENT_PATH)  # required if notebook is in a Git folder

# ── Build your agent ──────────────────────────────────────────────────────────
#
# Replace this section with your actual agent construction.
# agent = build_my_agent()

# ── Log ───────────────────────────────────────────────────────────────────────

with mlflow.start_run():
    model_info = mlflow.langchain.log_model(
        lc_model=agent,
        artifact_path="agent",
        input_example={"messages": [{"role": "user", "content": "hello"}]},
        extra_pip_requirements=[
            # Pin every non-standard dependency explicitly.
            # The serving container does NOT inherit the notebook environment.
            "numpy<2",                              # prevent NumPy 2.x binary incompatibility
            f"langchain=={langchain.__version__}",
            "langchain-community==0.3.21",
            "databricks-langchain==0.4.2",
            "databricks-vectorsearch==0.56",
            "mlflow>=3.1.3",
            # "my_package.whl",                    # custom .whl must be an MLflow artifact too
        ],
    )

# ── Register to Unity Catalog ─────────────────────────────────────────────────

uc_model = mlflow.register_model(
    model_uri=model_info.model_uri,
    name=UC_MODEL_NAME,
)
print(f"Registered version: {uc_model.version}")

# ── (RAG only) Declare retriever schema ───────────────────────────────────────
# Skip if using databricks_langchain.VectorSearchRetrieverTool — it sets this automatically.

# from mlflow.models import set_retriever_schema
# set_retriever_schema(
#     primary_key="chunk_id",
#     text_column="chunk_text",
#     doc_uri="doc_uri",
# )

# ── Deploy ────────────────────────────────────────────────────────────────────

deployment = agents.deploy(
    model_name=UC_MODEL_NAME,
    model_version=uc_model.version,
    scale_to_zero_enabled=True,     # set False for latency-sensitive production workloads
    environment_vars={
        # Raise MLflow client timeout if predict() may take > 120s
        "MLFLOW_HTTP_REQUEST_TIMEOUT": "300",
        **ENVIRONMENT_VARS,
    },
)

print(f"Query endpoint : {deployment.query_endpoint}")
print(f"Review App URL : {deployment.review_app_url}")
