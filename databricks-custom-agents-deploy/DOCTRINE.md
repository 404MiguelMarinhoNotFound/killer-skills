# Databricks `agents.deploy()` — Deployment Doctrine
>
> **Scope:** Mosaic AI Agent Framework · MLflow 2/3 · Model Serving · RAG GenAI Agents  
> **Last reviewed against:** MLflow ≥ 3.1.3 · `databricks-agents` ≥ 1.1.0  
> **Status:** Reference & Troubleshooting Guide

---

## Table of Contents

1. [Overview & Mental Model](#1-overview--mental-model)
2. [Prerequisites & Version Matrix](#2-prerequisites--version-matrix)
3. [Pre-Deployment: Register Agent in Unity Catalog](#3-pre-deployment-register-agent-in-unity-catalog)
4. [Core API: `agents.deploy()`](#4-core-api-agentsdeploy)
5. [What `deploy()` Does Under the Hood](#6-what-deploy-does-under-the-hood)
6. [Full Deployment Actions Table (MLflow 3 vs 2)](#7-full-deployment-actions-table-mlflow-3-vs-2)
7. [Deployment Management APIs](#8-deployment-management-apis)
8. [Authentication for Dependent Resources](#9-authentication-for-dependent-resources)
9. [Post-Deployment: Querying the Endpoint](#10-post-deployment-querying-the-endpoint)
10. [Tracing & Observability](#11-tracing--observability)
11. [Production Monitoring](#12-production-monitoring)
12. [Databricks Apps vs Model Serving](#13-databricks-apps-vs-model-serving)
13. [Common Issues: Deployment Failures (Root Causes & Fixes)](#14-common-issues-deployment-failures-root-causes--fixes)
14. [Common Issues: RAG GenAI Agent Quality Problems](#15-common-issues-rag-genai-agent-quality-problems)
15. [Common Issues: Runtime & Serving Errors](#16-common-issues-runtime--serving-errors)
16. [Accessing Logs: Build Logs & Service Logs](#17-accessing-logs-build-logs--service-logs)
17. [Timeouts & Timeout Debugging](#18-timeouts--timeout-debugging)
18. [Debugging Checklist](#19-debugging-checklist)
19. [Glossary](#20-glossary)

---

## 1. Overview & Mental Model

`agents.deploy()` is the **one-call production gateway** for Databricks AI agents. It takes a model registered in Unity Catalog and provisions the full production infrastructure stack automatically — serving endpoint, auth, tracing, monitoring, and a Review App for stakeholder feedback.

```
Developer Notebook
       │
       ▼
mlflow.log_model()        ← Capture agent code + dependencies
       │
mlflow.register_model()   ← Register in Unity Catalog (UC)
       │
agents.deploy()           ← Deploy to Mosaic AI Model Serving
       │
       ├── REST API Endpoint (auto-scaled)
       ├── MLflow Experiment (real-time traces)
       ├── Review App (stakeholder UI)
       ├── Inference Tables (audit log)
       └── Production Monitoring (quality scorers)
```

**Key principle:** The agent must live in Unity Catalog before it can be deployed. `deploy()` does not log or register — it only deploys an already-registered version.

---

## 2. Prerequisites & Version Matrix

| Requirement | MLflow 3 (recommended) | MLflow 2.x (legacy) |
|---|---|---|
| `mlflow` version | `≥ 3.1.3` | `≥ 2.13.1` |
| `databricks-agents` (notebook) | `≥ 1.1.0` | `≥ 0.12.0` |
| `databricks-agents` (external/CI) | `≥ 1.1.0` | `≥ 0.12.0` |
| Registry | Unity Catalog only | Unity Catalog only |
| Real-time tracing | ✅ Yes | ❌ No |
| Production Monitoring | ✅ Beta | ❌ No |
| Request/Assessment logs | ⚠️ Deprecated | ⚠️ Deprecated |

### Install

```python
%pip install mlflow>=3.1.3 databricks-agents>=1.1.0
dbutils.library.restartPython()
```

> **Warning:** If deploying from **outside a Databricks notebook** (e.g. CI/CD, local machine), you need `databricks-agents >= 1.1.0` and valid Databricks CLI authentication configured.

---

## 3. Pre-Deployment: Register Agent in Unity Catalog

Before calling `deploy()`, the agent must be logged and registered.

```python
import mlflow

# Point MLflow at the Unity Catalog registry
mlflow.set_registry_uri("databricks-uc")

# Define fully-qualified UC model name
UC_MODEL_NAME = f"{CATALOG}.{SCHEMA}.my_rag_agent"

# Log the agent (example: LangChain / LangGraph)
with mlflow.start_run():
    model_info = mlflow.langchain.log_model(
        lc_model=agent,
        artifact_path="agent",
        input_example={"messages": [{"role": "user", "content": "hello"}]},
    )

# Register to Unity Catalog
uc_registered_model_info = mlflow.register_model(
    model_uri=model_info.model_uri,
    name=UC_MODEL_NAME
)
```

### Retriever Schema (RAG-specific — critical)

For RAG agents, declare the retriever schema so Databricks can surface source links and run retrieval judges:

```python
from mlflow.models import set_retriever_schema

set_retriever_schema(
    primary_key="chunk_id",
    text_column="chunk_text",
    doc_uri="doc_uri",
    other_columns=["title", "source"],
)
```

> If you use Databricks AI Bridge packages like `databricks_langchain.VectorSearchRetrieverTool`, the schema is set automatically. Custom retrievers need `set_retriever_schema` called explicitly.

---

## 4. Core API: `agents.deploy()`

### Minimal call

```python
from databricks import agents

deployment = agents.deploy(
    model_name=UC_MODEL_NAME,         # str: "catalog.schema.model_name"
    model_version=uc_registered_model_info.version   # int: version number
)

# Access the REST endpoint URL
print(deployment.query_endpoint)
```

### Full signature with common options

```python
from databricks import agents

deployment = agents.deploy(
    model_name="catalog.schema.my_rag_agent",
    model_version=3,
    scale_to_zero_enabled=True,       # Reduce costs; increases cold-start latency
    environment_vars={                # Inject secrets for non-Databricks resources
        "OPENAI_API_KEY": "{{secrets/scope/openai-key}}",
        "EXTERNAL_DB_URL": "{{secrets/scope/db-url}}",
    },
)
```

### Return value

The `deployment` object exposes:

| Attribute | Description |
|---|---|
| `deployment.query_endpoint` | Full URL of the serving endpoint for REST calls |
| `deployment.review_app_url` | URL of the stakeholder Review App |

### Git Folder Warning

> **Critical:** If your notebook is inside a **Databricks Git folder (Repos)**, real-time MLflow tracing will NOT work by default. Fix by explicitly setting a non-Git experiment before deploying:

```python
import mlflow

# Must be a workspace path, NOT inside /Repos/...
mlflow.set_experiment("/Users/you@company.com/my_rag_agent_experiment")

deployment = agents.deploy(model_name=UC_MODEL_NAME, model_version=version)
```

---

## 5. Custom Endpoint Configuration: Workload & Concurrency

`agents.deploy()` is the opinionated path — it wraps the underlying Model Serving endpoint API with agent-specific defaults. For situations where you need explicit control over compute sizing, autoscaling bounds, GPU type, traffic splits, or multi-model routing, you can use the lower-level endpoint creation APIs directly (REST, MLflow Deployments SDK, or WorkspaceClient). This section covers those custom config options in full.

---

### 5.1 Workload Size: The Presets

`workload_size` is a convenience shorthand that maps to a predefined autoscaling concurrency range. A single unit of provisioned concurrency can process **one request at a time**.

| `workload_size` | Provisioned Concurrency Range | Requests Handled Simultaneously |
|---|---|---|
| `"Small"` | 4 – 4 | 0–4 (0 if scale_to_zero=True) |
| `"Medium"` | 8 – 16 | 0–16 (0 if scale_to_zero=True) |
| `"Large"` | 16 – 64 | 0–64 (0 if scale_to_zero=True) |

If scale-to-zero is enabled, the lower bound of the provisioned concurrency for each workload size becomes 0.

> **Rule of thumb for sizing:** Target concurrency ≈ QPS × model latency (seconds). A model that takes 2s to run and handles 10 QPS needs at least 20 units of concurrency.

> **Custom sizes:** Additional custom workload sizes beyond Small/Medium/Large may be available depending on workspace configuration. Contact your Databricks account team.

---

### 5.2 Custom Concurrency: `min_provisioned_concurrency` / `max_provisioned_concurrency`

For fine-grained autoscaling control — including the 4–8 range that sits between Small and Medium — skip `workload_size` and use explicit bounds instead.

**Concurrency values must be multiples of 4.** `workload_size` and the custom concurrency fields are **mutually exclusive** — use one or the other, not both.

**REST API:**

```json
POST /api/2.0/serving-endpoints

{
  "name": "my-agent-endpoint",
  "config": {
    "served_entities": [
      {
        "name": "my-agent-entity",
        "entity_name": "catalog.schema.my_rag_agent",
        "entity_version": "3",
        "min_provisioned_concurrency": 4,
        "max_provisioned_concurrency": 8,
        "scale_to_zero_enabled": false
      }
    ]
  }
}
```

**MLflow Deployments SDK:**

```python
import mlflow
from mlflow.deployments import get_deploy_client

mlflow.set_registry_uri("databricks-uc")
client = get_deploy_client("databricks")

endpoint = client.create_endpoint(
    name="my-agent-endpoint",
    config={
        "served_entities": [
            {
                "name": "my-agent-entity",
                "entity_name": "catalog.schema.my_rag_agent",
                "entity_version": "3",
                "min_provisioned_concurrency": 4,   # Always-warm floor
                "max_provisioned_concurrency": 8,   # Burst ceiling
                "scale_to_zero_enabled": False
            }
        ]
    }
)
```

**Databricks WorkspaceClient SDK:**

```python
from databricks.sdk import WorkspaceClient
from databricks.sdk.service.serving import EndpointCoreConfigInput, ServedEntityInput

w = WorkspaceClient()

w.serving_endpoints.create(
    name="my-agent-endpoint",
    config=EndpointCoreConfigInput(
        served_entities=[
            ServedEntityInput(
                name="my-agent-entity",
                entity_name="catalog.schema.my_rag_agent",
                entity_version="3",
                min_provisioned_concurrency=4,
                max_provisioned_concurrency=8,
                scale_to_zero_enabled=False
            )
        ]
    )
)
```

**Concurrency cheat-sheet for common configurations:**

| Use Case | `min` | `max` | Notes |
|---|---|---|---|
| Dev / testing | `0` | `4` | Use `scale_to_zero=True`; cold starts acceptable |
| Low-traffic production | `4` | `4` | Always warm; equivalent to `workload_size="Small"` |
| Medium production | `4` | `8` | Between Small and Medium presets; custom range |
| Bursty production | `4` | `16` | Equivalent to `workload_size="Medium"` with warm floor |
| High-throughput | `8` | `32` | Above Medium; consider route optimization |
| Large scale | `16` | `64` | Equivalent to `workload_size="Large"` |

> **⚠️ Critical:** Values must be **multiples of 4**. `min_provisioned_concurrency=6` will be rejected.

---

### 5.3 GPU Workload Types

| `workload_type` | GPU Instance | GPU Memory |
|---|---|---|
| `"CPU"` | CPU only | — (default) |
| `"GPU_SMALL"` | 1× T4 | 16 GB |
| `"GPU_LARGE"` | 1× A100 | 80 GB |
| `"GPU_LARGE_2"` | 2× A100 | 160 GB |

GPU deployment is compatible with PyTorch 1.13.0–2.0.1, TensorFlow 2.5.0–2.13.0, and MLflow 2.4.0+.

**GPU endpoint example (REST API):**

```json
POST /api/2.0/serving-endpoints

{
  "name": "my-gpu-agent-endpoint",
  "config": {
    "served_entities": [{
      "entity_name": "catalog.schema.my_gpu_model",
      "entity_version": "1",
      "workload_type": "GPU_SMALL",
      "workload_size": "Small",
      "scale_to_zero_enabled": false
    }]
  }
}
```

**GPU endpoint example (MLflow SDK):**

```python
endpoint = client.create_endpoint(
    name="my-gpu-agent-endpoint",
    config={
        "served_entities": [{
            "entity_name": "catalog.schema.my_gpu_model",
            "entity_version": "1",
            "workload_type": "GPU_SMALL",
            "workload_size": "Small",
            "scale_to_zero_enabled": False
        }]
    }
)
```

> **GPU supply note:** GPU resources are region-dependent. If your build fails with `Build could not start due to an internal error`, contact your Databricks account team for regional GPU provisioning.

---

### 5.4 Updating an Existing Endpoint Config

Config updates apply without downtime — the old config continues serving traffic until the new one is ready. Only one update can be in-flight at a time; you can cancel a pending update from the Serving UI.

**REST API update:**

```bash
PUT /api/2.0/serving-endpoints/{name}/config

{
  "served_entities": [
    {
      "entity_name": "catalog.schema.my_rag_agent",
      "entity_version": "4",
      "min_provisioned_concurrency": 8,
      "max_provisioned_concurrency": 16,
      "scale_to_zero_enabled": false
    }
  ],
  "traffic_config": {
    "routes": [
      {"served_model_name": "my_rag_agent-4", "traffic_percentage": 100}
    ]
  }
}
```

**MLflow SDK update:**

```python
endpoint = client.update_endpoint(
    endpoint="my-agent-endpoint",
    config={
        "served_entities": [
            {
                "entity_name": "catalog.schema.my_rag_agent",
                "entity_version": "4",
                "min_provisioned_concurrency": 8,
                "max_provisioned_concurrency": 16,
                "scale_to_zero_enabled": False
            }
        ],
        "traffic_config": {
            "routes": [
                {"served_model_name": "my_rag_agent-4", "traffic_percentage": 100}
            ]
        }
    }
)
```

> After updating, verify success by checking `state.config_update == "NOT_UPDATING"` and `state.ready == "READY"` (see §18 checklist or §17 status reference).

---

### 5.5 Multi-Model Traffic Splitting

A single endpoint can host up to **10 served entities** with traffic split between them. Useful for A/B testing, canary deployments, or blue/green rollouts.

```python
endpoint = client.create_endpoint(
    name="ab-test-endpoint",
    config={
        "served_entities": [
            {
                "name": "production-v3",
                "entity_name": "catalog.schema.my_rag_agent",
                "entity_version": "3",
                "workload_size": "Small",
                "scale_to_zero_enabled": False
            },
            {
                "name": "candidate-v4",
                "entity_name": "catalog.schema.my_rag_agent",
                "entity_version": "4",
                "workload_size": "Small",
                "scale_to_zero_enabled": False
            }
        ],
        "traffic_config": {
            "routes": [
                {"served_model_name": "production-v3", "traffic_percentage": 90},
                {"served_model_name": "candidate-v4",  "traffic_percentage": 10}
            ]
        }
    }
)
```

---

### 5.6 Route Optimization

Route optimization improves the network path for inference requests, resulting in faster, more direct communication between clients and models. It is only available for custom model serving endpoints — Foundation Model APIs and external models do not support it.

When route optimization is enabled, the workspace-level parallel request limit is removed, making it the recommended choice for high-throughput workloads.

> **Auth note:** Route-optimized endpoints require OAuth tokens. Personal Access Tokens (PATs) are not supported.

Enable via REST API at endpoint creation:

```json
POST /api/2.0/serving-endpoints

{
  "name": "my-optimized-endpoint",
  "config": { ... },
  "route_optimized": true
}
```

---

### 5.7 Endpoint Naming Constraints

- Names must be unique within the workspace.
- Can contain alphanumeric characters, dashes (`-`), and underscores (`_`).
- Names cannot use the `databricks-` prefix — this is reserved for Databricks preconfigured endpoints.
- The endpoint owner's identity (the user or service principal who created it) is **immutable** after creation. If the identity needs to change, delete and recreate the endpoint.

---

### 5.8 `workload_size` vs Custom Concurrency — Decision Guide

```
Do you need a specific concurrency range (e.g. 4–8)?
    │
    YES → Use min_provisioned_concurrency + max_provisioned_concurrency
    │       (must be multiples of 4; do NOT also set workload_size)
    │
    NO → Does one of Small / Medium / Large fit your QPS estimate?
            │
            YES → Use workload_size="Small"|"Medium"|"Large"
            │       (simpler; UI-selectable)
            │
            NO → Use custom concurrency; contact Databricks
                    account team for out-of-bounds sizing
```

---

## 6. What `deploy()` Does Under the Hood

When `agents.deploy()` is called, Databricks orchestrates the following in sequence (takes **up to 15 minutes**):

```
agents.deploy()
    │
    ├─ 1. Build container image
    │       └── Resolves pip dependencies from MLflow model artifacts
    │
    ├─ 2. Create Model Serving Endpoint
    │       └── Auto-scaling CPU compute · Load balanced REST API
    │
    ├─ 3. Provision secure authentication
    │       └── Short-lived credentials for Vector Search, UC functions, etc.
    │
    ├─ 4. Enable real-time tracing (MLflow 3 only)
    │       └── All /invocations calls → traces logged to MLflow experiment
    │
    ├─ 5. Enable Review App
    │       └── Web UI for stakeholders to query and give feedback
    │
    ├─ 6. Enable AI Gateway Inference Tables
    │       └── Logs request/response to UC Delta table
    │
    └─ 7. Enable Production Monitoring (MLflow 3 beta)
            └── Runs LLM scorers on production traces automatically
```

---

## 7. Full Deployment Actions Table (MLflow 3 vs 2)

| Action | MLflow 3 | MLflow 2 | Notes |
|---|---|---|---|
| Create Model Serving Endpoint | ✅ | ✅ | Auto-scale + load balance |
| Provision Secure Auth | ✅ | ✅ | Short-lived credentials for Databricks resources |
| Enable Review App | ✅ | ✅ | Web UI for stakeholder feedback |
| Real-time MLflow Tracing | ✅ | ❌ | Traces written to MLflow experiment in real time |
| Production Monitoring (scorers) | ✅ Beta | ❌ | LLM judges on live traffic |
| AI Gateway Inference Tables | ✅ | ✅ | Unified for all agents |
| Request/Assessment Logs | ⚠️ Deprecated | ⚠️ Deprecated | Will be removed; migrate to MLflow 3 tracing |
| Feedback Model | ⚠️ Deprecated | ⚠️ Deprecated | Migrate to `log_feedback` API |

---

## 8. Deployment Management APIs

```python
from databricks.agents import list_deployments, get_deployments, delete_deployment

# List all active deployments
all_deployments = list_deployments()
print(all_deployments)

# Get deployment for a specific model version
deployment = get_deployments(
    model_name="catalog.schema.my_rag_agent",
    model_version=3
)

# Delete a deployment (removes endpoint + associated resources)
delete_deployment(
    model_name="catalog.schema.my_rag_agent",
    model_version=3
)
```

> Deleting a deployment shuts down the serving endpoint. Inference tables and MLflow traces are not deleted.

---

## 9. Authentication for Dependent Resources

### Automatic (Databricks-managed resources)

When the agent accesses **Vector Search indexes**, **Unity Catalog functions**, or **other Databricks-managed resources**, `deploy()` automatically provisions short-lived credentials. No additional config needed.

The endpoint owner must have proper permissions on those resources **before** calling `deploy()`. Databricks verifies this during deployment.

### Manual (External resources)

For non-Databricks services (e.g. OpenAI, external databases, Azure Storage), pass secrets via `environment_vars`:

```python
deployment = agents.deploy(
    model_name=UC_MODEL_NAME,
    model_version=version,
    environment_vars={
        "OPENAI_API_KEY": "{{secrets/my-scope/openai-api-key}}",
        "PINECONE_API_KEY": "{{secrets/my-scope/pinecone-key}}",
    }
)
```

Secrets use the Databricks Secret Manager syntax: `{{secrets/<scope>/<key>}}`.

---

## 10. Post-Deployment: Querying the Endpoint

```python
import requests

headers = {
    "Authorization": f"Bearer {DATABRICKS_TOKEN}",
    "Content-Type": "application/json"
}

payload = {
    "messages": [
        {"role": "user", "content": "What is Databricks Delta Live Tables?"}
    ]
}

response = requests.post(
    deployment.query_endpoint,
    headers=headers,
    json=payload
)

print(response.json())
```

> **Databricks Apps note:** If you deployed via Databricks Apps (not Model Serving), you **must** use a Databricks OAuth token — not a PAT. Using a PAT results in a `302 redirect` error.

---

## 11. Tracing & Observability

MLflow Tracing is automatic for agents deployed via `agents.deploy()`. All calls to `/invocations` are traced with inputs, outputs, and intermediate steps (tool calls, retriever results).

### Accessing traces

In the Databricks UI: navigate to **Experiments → [your experiment] → Traces tab**.

Programmatically:

```python
import mlflow

# Search traces for a specific run
traces = mlflow.search_traces(
    experiment_ids=["<experiment_id>"],
    filter_string="status = 'OK'",
    max_results=50
)
```

### Trace storage

- **Real-time:** Traces written to the active MLflow experiment (set via `mlflow.set_experiment()`)
- **Long-term:** Enable Production Monitoring to persist traces to Delta tables in Unity Catalog
- **Custom location:** Set `artifact_location` on your experiment to a UC Volume for governed access

---

## 12. Production Monitoring

Available in MLflow 3 (beta). Configures automated LLM-judge evaluation on live production traffic.

```python
# Production monitoring is enabled by default with MLflow 3 agents.deploy()
# To view and configure scorers:
# Databricks UI → Serving → [endpoint] → Monitoring tab
```

**Key capabilities:**

- Runs LLM scorers (relevance, groundedness, safety) on sampled production requests
- Stores scored traces in Delta tables for durable long-term analysis
- No trace size limits (unlike MLflow experiment artifact storage)
- Configures automated alerts for quality regressions

---

## 13. Databricks Apps vs Model Serving

As of 2025, Databricks recommends two deployment paths:

| | `agents.deploy()` → Model Serving | Databricks Apps |
|---|---|---|
| Use case | Standard agent APIs | Full control over server config & code |
| Auto-scaling | ✅ Managed | ✅ Configurable |
| Review App | ✅ Built-in | ✅ Built-in |
| MLflow Tracing | ✅ Automatic | ✅ Automatic |
| Custom server config | ❌ Limited | ✅ Full |
| OAuth required | PAT works | OAuth required |
| Recommended for | Most use cases | Advanced / custom deployments |

> **Databricks recommendation (2025):** For new use cases, prefer **Databricks Apps** for full control. Use `agents.deploy()` for standard Model Serving use cases.

---

## 14. Common Issues: Deployment Failures (Root Causes & Fixes)

### 13.1 `No module named <package-name>` at serving time

**Symptom:** Endpoint enters `Not Ready` state. Build logs show `An error occurred while loading the model. No module named 'xyz'`.

**Root cause:** Dependencies declared in the notebook environment are not automatically captured in the serving container. You must explicitly list all non-standard dependencies when logging the model.

**Fix:**

```python
mlflow.langchain.log_model(
    lc_model=agent,
    artifact_path="agent",
    extra_pip_requirements=[
        f"langchain=={langchain.__version__}",
        f"langchain-community==0.3.21",
        f"databricks-langchain==0.4.2",
        f"databricks-vectorsearch==0.56",
        "mlflow>=3.1.3",
    ]
)
```

> Pay special attention to **custom `.whl` files** — they must be included as artifacts in the MLflow run.

---

### 13.2 `_ARRAY_API not found` / NumPy binary incompatibility

**Symptom:** Endpoint fails to load. Stack trace shows `AttributeError: _ARRAY_API not found` inside `pyarrow`.

**Root cause:** NumPy version mismatch. MLflow logs the model without pinning NumPy, allowing NumPy 2.x to install at serving time — which is binary-incompatible with pandas < 2.2.2 and pyarrow.

**Fix:** Explicitly pin NumPy when logging the model:

```python
mlflow.log_model(
    ...,
    pip_requirements=[
        "numpy<2",    # Critical pin
        "pandas==...",
        # other deps
    ]
)
```

---

### 13.3 `Failed to deploy: served entity creation aborted`

**Symptom:** Deployment aborted during container build.

**Common sub-causes:**

| Sub-cause | Fix |
|---|---|
| NumPy / pandas version conflict | Pin `numpy<2` in pip requirements |
| `No space left on device` | Remove extraneous large artifacts logged alongside the model; use slim packaging |
| Custom `.whl` not found | Include `.whl` as MLflow artifact, reference it in `pip_requirements` |
| Azure Firewall blocking UC model serving | Contact Databricks account team |
| GPU supply unavailable | Contact Databricks account team for region provisioning |

---

### 13.4 `You haven't configured the CLI yet` during model load

**Symptom:** Endpoint logs: `An error occurred while loading the model. You haven't configured the CLI yet!`

**Root cause:** Databricks clients (`VectorSearchClient`, embedding models, etc.) are initialized at **module/class load time**, but the serving container doesn't have access to the Databricks CLI config at that point.

**Fix:** Move all client initializations **inside** the function/method where they are used — not at class or module level:

```python
# ❌ BAD — initialized at class load time
class MyAgent(mlflow.pyfunc.PythonModel):
    def load_context(self, context):
        self.vsc = VectorSearchClient()     # Fails in serving
        self.embeddings = DatabricksEmbeddings(endpoint="...")

# ✅ GOOD — initialized lazily, inside predict
class MyAgent(mlflow.pyfunc.PythonModel):
    def predict(self, context, model_input):
        from databricks.vector_search.client import VectorSearchClient
        from langchain_community.embeddings import DatabricksEmbeddings

        vsc = VectorSearchClient(
            workspace_url=os.environ["DATABRICKS_HOST"],
            personal_access_token=os.environ["DATABRICKS_TOKEN"]
        )
        # ... rest of logic
```

Also ensure `DATABRICKS_HOST` and `DATABRICKS_TOKEN` are passed as `environment_vars` to `agents.deploy()`.

---

### 13.5 `Must specify a chain type in config`

**Symptom:** Model loads fine in notebook but fails in serving with `Must specify a chain type in config`.

**Root cause:** LangChain chain objects (especially `RetrievalQA`) lose their deserialization config when saved and re-loaded through MLflow if the chain type is not explicitly specified in the model config.

**Fix:**

- Explicitly pass `chain_type="stuff"` (or appropriate type) when building the chain
- Ensure `mlflow` version used for logging matches serving version
- Prefer `ChatAgent` or `ResponsesAgent` interface over raw LangChain chains for better serialization support

---

### 13.6 `langchain_community` deserialization error (`allow_dangerous_deserialization`)

**Symptom:** Serving fails with errors related to `allow_dangerous_deserialization` in LangChain.

**Root cause:** Breaking change in newer `langchain_community` versions requiring explicit opt-in for deserializing certain objects (e.g. FAISS vector stores).

**Fix:** Pin to a compatible version:

```python
pip_requirements=[
    "langchain_community==0.0.25",  # Pin before the breaking change
    f"langchain=={langchain.__version__}",
    ...
]
```

Or pass `allow_dangerous_deserialization=True` when loading vector stores explicitly.

---

### 13.7 Real-time tracing not working (Git folder)

**Symptom:** Deployment succeeds but no traces appear in MLflow UI.

**Root cause:** Notebook is stored in a Databricks Git folder (Repos). MLflow 3 real-time tracing does not work with Git-associated experiments.

**Fix:**

```python
import mlflow

# Set a workspace experiment (NOT inside /Repos/...)
mlflow.set_experiment("/Users/you@company.com/prod_agent_traces")

# THEN deploy
deployment = agents.deploy(model_name=UC_MODEL_NAME, model_version=version)
```

---

### 13.8 Authentication / permissions errors on Vector Search

**Symptom:** Endpoint is `Ready` but returns errors like `Permission denied` or `Access forbidden` when querying Vector Search.

**Root cause:** The endpoint owner (the user who called `agents.deploy()`) does not have the required permissions on the Vector Search index or the UC table backing it.

**Fix:**

- Grant `SELECT` on the Vector Search index table to the endpoint owner
- For Databricks Apps: declare resources explicitly in `databricks.yml`:

```yaml
resources:
  apps:
    my_agent:
      resources:
        - name: 'my_vector_index'
          uc_securable:
            securable_full_name: 'catalog.schema.vs_index'
            securable_type: 'TABLE'
            permission: 'SELECT'
```

---

### 13.9 `302 Redirect` when querying Apps-deployed agent

**Symptom:** Querying the endpoint returns a 302 redirect.

**Root cause:** Using a Personal Access Token (PAT) to authenticate against a Databricks Apps endpoint.

**Fix:** Use an OAuth token:

```bash
TOKEN=$(databricks auth token | jq -r '.access_token')
curl -X POST <app-url>/invocations \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"input": [{"role": "user", "content": "hello"}]}'
```

---

## 15. Common Issues: RAG GenAI Agent Quality Problems

### 14.1 Slow response times (high latency)

**Root causes & fixes:**

| Cause | Fix |
|---|---|
| Too many tokens in context window | Reduce chunk size; retrieve fewer documents; use summaries |
| High-dimensional embedding model | Use a lower-dimensional model (tradeoff: less context richness) |
| Inefficient vector index algorithm | Switch to HNSW for high-dimensional text data |
| Heavy base LLM | Use a faster/smaller LLM for latency-sensitive queries |
| Client initialization at load time | Move client init inside predict() — see issue 13.4 |

---

### 14.2 Retriever returning irrelevant documents

**Root causes & fixes:**

| Cause | Fix |
|---|---|
| Wrong similarity metric | Try cosine similarity for text embeddings; evaluate Manhattan/Euclidean for structured data |
| Poor chunking strategy | Align chunk size with query length; use semantic chunking; try smaller chunks |
| Domain-specific vocabulary tokenization issues | Use a domain-adapted embedding model or fine-tune tokenizer |
| Missing metadata filters | Add `filters` to vector search queries to pre-filter by category, date, etc. |
| Embedding model mismatch | Use the same embedding model at indexing and query time |

---

### 14.3 Sensitive data leaking to unauthorized users

**Root causes & fixes:**

| Cause | Fix |
|---|---|
| No access control on Vector Search index | Apply UC table-level access controls on the index backing table |
| No row/column-level filtering in retrieval | Add user context / role-based filters to similarity search queries |
| Agent not validating user permissions | Implement pre-retrieval authorization check in agent logic |

---

### 14.4 Cannot update / delete data in Vector Search index

**Root cause:** Vector Search indexes in Databricks are derived from Delta tables. You cannot directly mutate the index — you must update the source Delta table.

**Fix:** Update the source Delta table; the Vector Search index will sync on its defined pipeline trigger (continuous or triggered). For Delta Sync indexes, this is automatic. For managed indexes, re-trigger the pipeline.

---

### 14.5 Low answer quality / hallucinations

**Root causes & fixes:**

| Cause | Fix |
|---|---|
| Retriever not returning relevant context | Fix retrieval quality first (see 14.2) |
| Context window overload | Retrieve fewer chunks; use re-ranking to surface top-K |
| No grounding instructions in prompt | Add explicit grounding instruction: "Answer only based on the provided context. If the answer is not in the context, say 'I don't know'." |
| Wrong LLM for the task | Evaluate different foundation models via Agent Evaluation |
| No evaluation loop | Use `agents.evaluate()` + LLM judges (groundedness, relevance) to quantify quality |

---

### 14.6 No benchmark / can't measure improvement

**Fix:** Establish a baseline before optimizing. Deploy RAG in the simplest configuration first (no tuning), evaluate with:

```python
from databricks.agents.evals import generate_evals_df
import mlflow

evals = generate_evals_df(docs=docs_df[:500], ...)

with mlflow.start_run():
    results = mlflow.evaluate(
        data=evals,
        model=f"runs:/{run_id}/agent",
        model_type="databricks-agent"
    )
```

Then iterate on retrieval, chunking, and prompting — comparing each version against the baseline.

---

## 16. Common Issues: Runtime & Serving Errors

### 15.1 `MlflowException` → 4xx response codes

Databricks maps `MlflowException` errors to `4xx` codes (customer-caused). `5xx` codes indicate Databricks platform errors.

**Debug steps:**

1. Load the model from MLflow in a notebook and call predict() directly — this surfaces predict() errors interactively
2. Check inference tables for the `Response` column to see detailed error output
3. Validate input schema matches `model_signature`

---

### 15.2 Input schema / signature mismatch

**Symptom:** `Encountered an unexpected error while evaluating the model. Verify that the input is compatible with the model for inference.`

**Fix:** Ensure the input passed to the endpoint matches the `ModelSignature` inferred during logging:

```python
from mlflow.models import infer_signature

signature = infer_signature(
    model_input={"messages": [{"role": "user", "content": "hello"}]},
    model_output={"content": "I'm an AI assistant."}
)

mlflow.log_model(..., signature=signature)
```

---

### 15.3 Configuration errors in `databricks.yml` / `app.yaml`

**Symptom:** Deployment fails or agent cannot access workspace resources (Apps deployment).

**Fix:** These YAML files are the most common source of Apps deployment failures. Validate:

```yaml
# databricks.yml - example structure
bundle:
  name: my-rag-agent

resources:
  apps:
    my_agent:
      name: 'agent-app'
      resources:
        - name: 'vector_index'
          uc_securable:
            securable_full_name: 'catalog.schema.index'
            securable_type: 'TABLE'
            permission: 'SELECT'
        - name: 'mlflow_experiment'
          mlflow_experiment:
            name: '/Users/you/prod_traces'
            permission: 'CAN_EDIT'
```

---

### 15.4 `Build could not start due to an internal error` (GPU)

**Root cause:** GPU resource unavailability in your region.

**Fix:** Contact your Databricks account team. They can provision GPU resources in an available region.

---

## 17. Accessing Logs: Build Logs & Service Logs

Two distinct log types are available for every model serving endpoint. Both are accessible from the **Serving UI → [endpoint] → Logs tab**, or programmatically.

### 16.1 Log Types Overview

| Log Type | When Generated | What It Captures | Primary Use |
|---|---|---|---|
| **Build Logs** | During endpoint initialization / container creation | pip install output, dependency resolution, environment setup, model loading errors | Debug why an endpoint fails to start or gets stuck |
| **Service Logs** | At runtime while the endpoint is actively serving | Incoming requests, inference execution, runtime exceptions, `print()`/`logging` output from your model code | Debug prediction failures, query errors, latency issues |

> **Retention:** Databricks retains container build logs for **30 days** and metrics data for **14 days**.

---

### 16.2 Accessing Logs via UI

Navigate to **Databricks UI → Serving → [endpoint name] → Logs tab**.

- Use the **Events** tab to track container build progress. A successful build produces a `SERVED_ENTITY_CONTAINER_EVENT` with message `Container image creation finished successfully`.
- If you see no build event or message after **1 hour**, contact Databricks support.
- Use the **Logs** tab to switch between Build Logs and Service Logs for any served model version.

---

### 16.3 Accessing Logs via REST API

#### Build Logs

```bash
GET /api/2.0/serving-endpoints/{endpoint-name}/served-models/{served-model-name}/build-logs

# Optional: specify config version
{
  "config_version": 1
}
```

#### Service Logs

```bash
GET /api/2.0/serving-endpoints/{endpoint-name}/served-models/{served-model-name}/logs

# Optional: specify config version
{
  "config_version": 1
}
```

---

### 16.4 Accessing Logs via Databricks SDK (Python)

```python
from databricks.sdk import WorkspaceClient

w = WorkspaceClient()

# Build logs
build_logs = w.serving_endpoints.build_logs(
    name="my-agent-endpoint",
    served_model_name="my_rag_agent-3"   # format: {model_name}-{version}
)
print(build_logs.logs)

# Service logs (runtime)
service_logs = w.serving_endpoints.logs(
    name="my-agent-endpoint",
    served_model_name="my_rag_agent-3"
)
print(service_logs.logs)
```

---

### 16.5 Accessing Logs via Databricks CLI

```bash
# Build logs
databricks serving-endpoints build-logs \
  <endpoint-name> \
  <served-model-name>

# Service (runtime) logs
databricks serving-endpoints logs \
  <endpoint-name> \
  <served-model-name>
```

> Requires Databricks CLI version ≥ 0.205. The `served-model-name` is the name of the specific served entity within the endpoint (visible in the endpoint config).

---

### 16.6 What to Look For in Each Log Type

**In Build Logs:**

- `No module named <xyz>` → missing pip dependency (see §13.1)
- `No space left on device` → extraneous artifacts bloating the container (see §13.3)
- `You haven't configured the CLI yet` → client initialized at module load time (see §13.4)
- Version conflict errors → check pinned versions of numpy, pandas, pyarrow
- Successful build marker: `Container image creation finished successfully`

**In Service Logs:**

- `MlflowException` → maps to 4xx; customer-caused error in predict()
- `Timed out while evaluating the model` → predict() exceeds timeout budget (see §17)
- `Permission denied` / `Access forbidden` → auth/permissions issue on Vector Search or UC resources
- Any output from `print()` or `logging` in your model code appears here — use it deliberately for debugging

---

### 16.7 Endpoint Status Reference

When checking endpoint state programmatically:

```python
from databricks.sdk import WorkspaceClient

w = WorkspaceClient()
endpoint = w.serving_endpoints.get(name="my-agent-endpoint")
print(f"Ready state:  {endpoint.state.ready}")
print(f"Update state: {endpoint.state.config_update}")
```

Possible `state.ready` values:

| Status | Meaning |
|---|---|
| `READY` | Endpoint is live and accepting traffic |
| `READY (Update failed)` | Latest update failed, but previous version still serves |
| `NOT_READY (Updating)` | Container build or deployment in progress |
| `NOT_READY (Update failed)` | Deployment failed; no version serving |
| `NOT_READY (Stopped)` | Endpoint was manually stopped; returns 400 on queries |

REST API equivalent:

```bash
GET /api/2.0/serving-endpoints/{name}
```

---

## 18. Timeouts & Timeout Debugging

Timeouts in Databricks Model Serving fall into three categories: **deployment timeouts**, **server-side timeouts**, and **client-side timeouts**. Each has different causes, symptoms, and fixes.

---

### 17.1 Deployment Timeouts

Occur when the container build or post-build deployment phase exceeds the allowed time window.

**Finding deployment timeout messages:**
Navigate to **Serving UI → [endpoint] → Events tab** and search for `"timed out"`.

**Timeout windows by workload type:**

| Workload Type | Deployment Timeout |
|---|---|
| CPU | 30 minutes |
| GPU small / medium | 60 minutes |
| GPU large | 120 minutes |
| Container build | No hard limit — retries up to 3 times |

**What to do:**

1. Go to the **Logs tab** and examine build logs.
2. Look for dependency issues, disk space errors, or config problems.
3. Compare against a previously successful deployment config.
4. For GPU failures, contact your Databricks account team — GPU supply availability is region-dependent.

---

### 17.2 Server-Side Timeouts

The server enforces a hard request timeout regardless of client configuration.

| Endpoint Type | Default Timeout | Configurable? |
|---|---|---|
| CPU serving endpoints | **297 seconds** | ❌ Cannot be increased |
| GPU serving endpoints | **297 seconds** | ❌ Cannot be increased |
| Foundation model endpoints | **297 seconds** | ❌ Cannot be increased |

**Diagnosing server-side timeouts:**

- If requests **consistently fail at ~297 seconds** → server-side timeout; the model's `predict()` is too slow.
- If requests fail **before that limit** → likely client-side config or application error; check service logs.

**Fixes:**

- Optimize `predict()` to complete within 297 seconds.
- For long-running tasks, consider streaming responses (supported via `ResponsesAgent` / OpenAI-compatible streaming).
- Reduce model complexity, chunk size, or number of retrieved documents.

---

### 17.3 Client-Side Timeouts: MLflow Environment Variables

The MLflow client has its **own** timeout window, separate from the server's. The default MLflow HTTP timeout is **120 seconds** — significantly less than the server's 297s limit. This mismatch is a common source of confusion.

**Key MLflow timeout environment variables:**

| Variable | Default | Description |
|---|---|---|
| `MLFLOW_HTTP_REQUEST_TIMEOUT` | 120 seconds | Timeout for individual HTTP requests |
| `MLFLOW_HTTP_REQUEST_MAX_RETRIES` | 7 | Max retries with exponential backoff |
| `MLFLOW_DEPLOYMENT_PREDICT_TIMEOUT` | — | Timeout specifically for predict calls |

**Symptom:** `Timed out while evaluating the model. Verify that the model evaluates within the timeout.`

**Configure via Python (at endpoint creation or update):**

```python
import mlflow.deployments

client = mlflow.deployments.get_deploy_client("databricks")

config = {
    "served_entities": [
        {
            "name": "my-agent-1",
            "entity_name": "catalog.schema.my_rag_agent",
            "entity_version": "3",
            "workload_size": "Small",
            "workload_type": "CPU",
            "scale_to_zero_enabled": True,
            "environment_vars": {
                "MLFLOW_HTTP_REQUEST_TIMEOUT": "300",     # Increase to 300s (max is server limit ~297s)
                "MLFLOW_HTTP_REQUEST_MAX_RETRIES": "3",   # Reduce retries to fail faster if needed
            }
        }
    ],
    "traffic_config": {
        "routes": [{"served_model_name": "my-agent-1", "traffic_percentage": 100}]
    }
}

endpoint = client.create_endpoint(name="my-agent-endpoint", config=config)
```

**Configure via UI:**
Serving UI → [endpoint] → Edit → Entity Details → Advanced configuration → add the environment variable.

> **Note:** The MLflow client-side timeout (default 120s) is shorter than the server-side timeout (297s). Always raise `MLFLOW_HTTP_REQUEST_TIMEOUT` to match expected workload latency if your agent takes more than 2 minutes to respond.

---

### 17.4 Client-Side Timeouts: Third-Party Clients

Third-party SDKs (OpenAI, LangChain, etc.) have their own independent timeout settings that override or supplement MLflow's.

**OpenAI client:**

```python
from openai import OpenAI
import os

client = OpenAI(
    timeout=240,  # seconds before client times out (default is 10 minutes max)
    api_key=os.environ["DATABRICKS_TOKEN"],
    base_url="https://<workspace-url>/serving-endpoints"
)

response = client.chat.completions.create(
    messages=[{"role": "user", "content": "..."}],
    model="my-agent-endpoint",
    max_tokens=1000,
    stream=True  # Streaming bypasses the max timeout window entirely
)
```

> **Tip:** For the OpenAI client, enabling **streaming** (`stream=True`) is the most reliable workaround for long-running requests since the connection stays open and tokens are delivered progressively.

**Databricks SDK (`WorkspaceClient`):**

```python
from databricks.sdk import WorkspaceClient
from databricks.sdk import client as sdk_client

# Set http_timeout_seconds at the Config level
w = WorkspaceClient(config=sdk_client.Config(
    http_timeout_seconds=3600  # 1 hour
))

response = w.serving_endpoints.query(
    name="my-agent-endpoint",
    messages=[{"role": "user", "content": "..."}]
)
```

---

### 17.5 Scale-to-Zero Warmup Timeouts

When `scale_to_zero_enabled=True`, an idle endpoint shuts down after inactivity. The first request after a period of inactivity triggers a **cold start**, which can take 1–5+ minutes depending on model size and dependencies.

**Symptom:** Intermittent timeouts on the first request after a long idle period; subsequent requests are fast.

**Mitigations:**

- Set `scale_to_zero_enabled=False` for latency-sensitive production workloads.
- Implement client-side retry logic with backoff to absorb cold-start time:

```python
import time, requests

def query_with_retry(url, headers, payload, max_retries=3, backoff=30):
    for attempt in range(max_retries):
        response = requests.post(url, headers=headers, json=payload, timeout=300)
        if response.status_code == 200:
            return response.json()
        if response.status_code in (503, 429):  # warming up / overloaded
            print(f"Attempt {attempt+1} failed ({response.status_code}), retrying in {backoff}s...")
            time.sleep(backoff)
            backoff *= 2
    raise Exception(f"Failed after {max_retries} retries")
```

- Raise `MLFLOW_HTTP_REQUEST_TIMEOUT` above the expected warmup time.
- For multi-step pipelines (e.g. calls to Vector Search or provisioned throughput endpoints), **all downstream steps** can also cause cold-start latency, which compounds.

---

### 17.6 Rate Limit Timeouts (429 errors)

Exceeding endpoint rate limits returns 429 errors that can present as timeout-like failures in client code.

| Error Message | Cause | Fix |
|---|---|---|
| `Exceeded max number of parallel requests` | Workspace-level parallel request quota exceeded | Migrate to route-optimized endpoints (removes this limit), or contact Databricks account team |
| `Too many concurrent requests` | Per-endpoint provisioned concurrency exhausted | Enable autoscaling, increase provisioned concurrency, or reduce client concurrency |
| `Workspace exceeded provisioned concurrency quota` | Workspace quota hit | Delete or stop unused endpoints; contact Databricks for quota increase |

> Databricks recommends **route-optimized endpoints** for high-throughput workloads. The parallel request limit does not apply to them.

---

### 17.7 Timeout Diagnosis Flowchart

```
Request fails / times out
        │
        ├─ Fails at ~297s consistently?
        │       └── Server-side timeout → optimize predict(), use streaming
        │
        ├─ Fails at ~120s?
        │       └── MLflow client timeout → increase MLFLOW_HTTP_REQUEST_TIMEOUT
        │
        ├─ Fails only on first request after idle?
        │       └── Scale-to-zero cold start → disable scale_to_zero or add retry logic
        │
        ├─ 429 error?
        │       └── Rate limit → see §17.6
        │
        ├─ Fails at an arbitrary SDK-specific interval?
        │       └── Third-party client timeout → configure SDK timeout param (see §17.4)
        │
        └─ Fails inconsistently / early?
                └── Check Service Logs → likely application error in predict()
```

---

## 19. Debugging Checklist

Use this checklist when `agents.deploy()` produces unexpected results:

```
PRE-DEPLOYMENT
□ Model registered in Unity Catalog (not just logged to MLflow run)
□ mlflow >= 3.1.3 and databricks-agents >= 1.1.0 installed
□ All pip dependencies explicitly listed in log_model (not just notebook env)
□ numpy pinned to <2 if using pandas < 2.2.2
□ VectorSearchClient and embedding clients NOT initialized at load_context level
□ set_retriever_schema() called for RAG agents with custom retriever output
□ Notebook NOT in a Git folder (Repos), OR mlflow.set_experiment() set to workspace path
□ Endpoint owner has SELECT/USE permissions on Vector Search index and UC resources

DEPLOYMENT
□ Check build logs in Databricks UI → Serving → [endpoint] → Build Logs
□ Check Events tab for SERVED_ENTITY_CONTAINER_EVENT — no event after 1hr = contact support
□ If deployment times out: CPU=30min, GPU sm/md=60min, GPU lg=120min — container retries up to 3x
□ Wait up to 15 minutes for full deployment to complete
□ Confirm endpoint state = "Ready" before querying

POST-DEPLOYMENT
□ Traces appearing in MLflow Experiment (not in /Repos/ path)
□ Authentication: using OAuth for Apps, PAT for Model Serving
□ Inference tables enabled — query for error patterns in Response column
□ Test with the Review App before opening to users
□ Evaluate agent quality with mlflow.evaluate() before production traffic
□ If timeouts: check whether server-side (fails ~297s), MLflow client (fails ~120s), or cold-start
□ Raise MLFLOW_HTTP_REQUEST_TIMEOUT if predict() may exceed 120s (see §17.3)
□ Check Service Logs for runtime errors (SDK: w.serving_endpoints.logs(); CLI: serving-endpoints logs)
```

---

## 20. Glossary

| Term | Definition |
|---|---|
| **Mosaic AI Agent Framework** | Databricks' opinionated framework for building, evaluating, and deploying GenAI agents |
| **`agents.deploy()`** | Python function from `databricks.agents` that deploys a UC-registered agent to Model Serving |
| **Unity Catalog (UC)** | Databricks' unified governance layer for data and AI assets |
| **Model Serving Endpoint** | A scalable REST API that serves an MLflow model; created automatically by `deploy()` |
| **Review App** | Web UI created by `deploy()` for stakeholders to interact with and give feedback on the agent |
| **Inference Tables** | Delta tables that log all request/response pairs to a UC table for audit and debugging |
| **Production Monitoring** | MLflow 3 feature that runs LLM scorers on sampled production traffic |
| **ChatAgent** | MLflow interface for agents using chat-style input/output schemas |
| **ResponsesAgent** | Newer MLflow interface (MLflow 3) with streaming support and full message history |
| **MLflow RETRIEVER span** | Special trace span type that captures retriever inputs/outputs; enables source link display and retrieval judges |
| **VectorSearchClient** | Databricks client for Mosaic AI Vector Search — must be initialized lazily (inside predict) in serving |
| **set_retriever_schema** | MLflow function to map custom retriever output columns to Databricks-expected fields |
| **AI Bridge packages** | Databricks-maintained packages (`databricks_langchain`, `databricks_openai`) that provide pre-built retriever tools with correct schema |
| **Scale to Zero** | Model Serving option (`scale_to_zero_enabled=True`) that shuts down idle compute; reduces cost but increases cold-start latency |
| **Build Logs** | Container-build-phase logs capturing dependency installation, environment setup, and model load; retained for 30 days; accessible via UI Logs tab, REST API `/build-logs`, SDK `build_logs()`, or CLI `build-logs` |
| **Service Logs** | Runtime logs generated while the endpoint is actively serving; capture predict() output, errors, and application logging; accessible via UI Logs tab, REST API `/logs`, SDK `logs()`, or CLI `logs` |
| **SERVED_ENTITY_CONTAINER_EVENT** | Event type in the Events tab that signals container build progress; successful build produces message `Container image creation finished successfully` |
| **Server-Side Timeout** | Hard 297-second request limit enforced by Databricks Model Serving; cannot be increased; applies to CPU, GPU, and Foundation Model endpoints |
| **MLFLOW_HTTP_REQUEST_TIMEOUT** | MLflow environment variable controlling client-side HTTP timeout (default: 120 seconds); set via `environment_vars` in `agents.deploy()` or endpoint config |
| **Cold Start** | Latency spike on the first request to a scale-to-zero endpoint after it has been idle; can cause client-side timeouts if warmup exceeds the client's timeout window |
| **Route-Optimized Endpoint** | A Model Serving endpoint variant with the workspace parallel request limit removed; recommended for high-throughput workloads |

---

*Sources: Databricks documentation (AWS/Azure), MLflow documentation, Databricks Community technical blog, Databricks KB articles.*
