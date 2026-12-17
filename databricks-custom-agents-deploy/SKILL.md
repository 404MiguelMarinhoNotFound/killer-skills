---
name: databricks-custom-agents-deploy
description: Deploy, debug, and troubleshoot Databricks AI agents using agents.deploy(), Mosaic AI Agent Framework, MLflow Model Serving, and RAG pipelines. Use when deploying agents to Databricks, hitting deployment failures, debugging serving endpoint errors, investigating timeouts, fixing dependency or authentication issues, or improving RAG quality on Databricks. Covers the full deploy lifecycle: log → register → deploy → monitor.
---

# Databricks `agents.deploy()` — Deployment Skill

> Covers: Mosaic AI Agent Framework · MLflow ≥ 3.1.3 · `databricks-agents` ≥ 1.1.0  
> For complete reference, see [DOCTRINE.md](DOCTRINE.md)

---

## Mental Model

```
mlflow.log_model()        ← Capture agent code + dependencies
mlflow.register_model()   ← Register in Unity Catalog (required first)
agents.deploy()           ← One call provisions everything:
    ├── REST Endpoint (auto-scaled)
    ├── MLflow Experiment (real-time traces)
    ├── Review App (stakeholder UI)
    ├── Inference Tables (audit log)
    └── Production Monitoring (LLM scorers)
```

**Key rule:** The agent must be in Unity Catalog before `deploy()`. It does not log or register — only deploys an already-registered version.

---

## Prerequisites

```python
%pip install mlflow>=3.1.3 databricks-agents>=1.1.0
dbutils.library.restartPython()
```

For CI/CD or local machine deployments: `databricks-agents >= 1.1.0` + valid Databricks CLI auth.

---

## Register → Deploy Pattern

```python
import mlflow
from databricks import agents

mlflow.set_registry_uri("databricks-uc")
UC_MODEL_NAME = f"{CATALOG}.{SCHEMA}.my_agent"

# Log
with mlflow.start_run():
    model_info = mlflow.langchain.log_model(
        lc_model=agent,
        artifact_path="agent",
        input_example={"messages": [{"role": "user", "content": "hello"}]},
        extra_pip_requirements=[
            f"langchain=={langchain.__version__}",
            "databricks-langchain==0.4.2",
            "mlflow>=3.1.3",
        ]
    )

# Register
uc_model = mlflow.register_model(model_uri=model_info.model_uri, name=UC_MODEL_NAME)

# Deploy
deployment = agents.deploy(
    model_name=UC_MODEL_NAME,
    model_version=uc_model.version,
    scale_to_zero_enabled=True,
    environment_vars={
        "OPENAI_API_KEY": "{{secrets/scope/openai-key}}",  # for external services
    }
)

print(deployment.query_endpoint)   # REST endpoint URL
print(deployment.review_app_url)   # Stakeholder UI
```

### RAG-specific: declare retriever schema

```python
from mlflow.models import set_retriever_schema

set_retriever_schema(
    primary_key="chunk_id",
    text_column="chunk_text",
    doc_uri="doc_uri",
)
```

Required for custom retrievers. Databricks AI Bridge packages (`databricks_langchain.VectorSearchRetrieverTool`) set this automatically.

---

## Git Folder Warning

If notebook is inside a Databricks Repos (Git folder), real-time tracing will NOT work. Fix:

```python
mlflow.set_experiment("/Users/you@company.com/my_agent_experiment")  # workspace path only
deployment = agents.deploy(model_name=UC_MODEL_NAME, model_version=version)
```

---

## Deployment Management

```python
from databricks.agents import list_deployments, get_deployments, delete_deployment

list_deployments()
get_deployments(model_name="catalog.schema.agent", model_version=3)
delete_deployment(model_name="catalog.schema.agent", model_version=3)
```

---

## Top Deployment Failure Fixes

### Missing dependency → `No module named <xyz>`
```python
mlflow.langchain.log_model(..., extra_pip_requirements=[
    f"langchain=={langchain.__version__}",
    "langchain-community==0.3.21",
    "databricks-vectorsearch==0.56",
    "mlflow>=3.1.3",
])
```

### NumPy binary incompatibility → `_ARRAY_API not found`
```python
mlflow.log_model(..., pip_requirements=["numpy<2", "pandas==...", ...])
```

### CLI not configured → `You haven't configured the CLI yet`

Clients initialized at **class/module load time** fail in serving. Always initialize lazily:

```python
# ❌ BAD
class MyAgent(mlflow.pyfunc.PythonModel):
    def load_context(self, context):
        self.vsc = VectorSearchClient()  # fails

# ✅ GOOD
class MyAgent(mlflow.pyfunc.PythonModel):
    def predict(self, context, model_input):
        from databricks.vector_search.client import VectorSearchClient
        vsc = VectorSearchClient(
            workspace_url=os.environ["DATABRICKS_HOST"],
            personal_access_token=os.environ["DATABRICKS_TOKEN"]
        )
```

Pass `DATABRICKS_HOST` and `DATABRICKS_TOKEN` via `environment_vars` in `agents.deploy()`.

### Vector Search permission denied
Grant `SELECT` on the VS index table to the endpoint owner before deploying.

### 302 redirect on Apps endpoint
Apps require **OAuth token**, not PAT:
```bash
TOKEN=$(databricks auth token | jq -r '.access_token')
```

---

## Timeout Quick Reference

| Timeout Type | Default | Fix |
|---|---|---|
| Server-side (hard limit) | **297s** | Optimize `predict()`, use streaming |
| MLflow client | **120s** | Set `MLFLOW_HTTP_REQUEST_TIMEOUT=300` |
| Scale-to-zero cold start | 1–5+ min | Disable `scale_to_zero` or add retry logic |
| Deployment: CPU | 30 min | Check build logs for errors |
| Deployment: GPU sm/md | 60 min | Check build logs; GPU supply may be regional |

**Timeout diagnosis:**
- Fails consistently at ~297s → server-side; optimize `predict()`
- Fails at ~120s → MLflow client; raise `MLFLOW_HTTP_REQUEST_TIMEOUT`
- Fails only on first request after idle → cold start; add retry logic or disable scale-to-zero
- 429 error → rate limit; use route-optimized endpoints

**Increase MLflow client timeout:**
```python
deployment = agents.deploy(
    ...,
    environment_vars={"MLFLOW_HTTP_REQUEST_TIMEOUT": "300"}
)
```

---

## Accessing Logs

```python
from databricks.sdk import WorkspaceClient
w = WorkspaceClient()

# Build logs (dependency errors, model load failures)
build = w.serving_endpoints.build_logs(
    name="my-endpoint",
    served_model_name="my_agent-3"   # format: {model_name}-{version}
)
print(build.logs)

# Service logs (runtime errors, predict() output)
service = w.serving_endpoints.logs(
    name="my-endpoint",
    served_model_name="my_agent-3"
)
print(service.logs)
```

**What to look for:**
- Build logs: `No module named`, `No space left on device`, `CLI not configured`, version conflicts
- Service logs: `MlflowException` (4xx = your code), `Timed out`, `Permission denied`

**Endpoint status:**
```python
endpoint = w.serving_endpoints.get(name="my-endpoint")
print(endpoint.state.ready)   # READY / NOT_READY
```

---

## Debugging Checklist

```
PRE-DEPLOYMENT
□ Model registered in Unity Catalog (not just logged)
□ mlflow >= 3.1.3, databricks-agents >= 1.1.0
□ All pip dependencies in log_model (not just notebook env)
□ numpy<2 pinned if using pandas < 2.2.2
□ VectorSearchClient NOT initialized in load_context
□ set_retriever_schema() called for custom RAG retrievers
□ Notebook NOT in Git folder, OR mlflow.set_experiment() set to workspace path
□ Endpoint owner has SELECT on VS index + UC resources

DEPLOYMENT (wait up to 15 min)
□ Build logs: Serving → [endpoint] → Logs tab
□ Events tab: SERVED_ENTITY_CONTAINER_EVENT = "Container image creation finished successfully"
□ No event after 1 hr → contact support
□ Endpoint state = "Ready" before querying

POST-DEPLOYMENT
□ Traces appearing in MLflow Experiment
□ Auth: OAuth for Apps, PAT for Model Serving
□ Test with Review App before user traffic
□ If timeouts: identify server-side vs client vs cold-start (see timeout table above)
□ Raise MLFLOW_HTTP_REQUEST_TIMEOUT if predict() may exceed 120s
```

---

---

## Utility Scripts & Templates

### Deploy template

`templates/deploy_agent.py` — fill in the ALL-CAPS placeholders and run. Covers log → register → deploy with all common pitfalls pre-handled (NumPy pin, timeout env var, experiment path comment).

```bash
# Copy to your project, fill in CATALOG / SCHEMA / MODEL, then:
python templates/deploy_agent.py
```

### Fetch endpoint logs

`scripts/fetch_logs.py` — pulls build logs and/or service logs for any endpoint via the Databricks SDK. Use this as the first debugging step when an endpoint is `NOT_READY` or returning errors.

```bash
# Both log types (default)
python scripts/fetch_logs.py my-endpoint my_agent-3

# Build logs only (dependency/load failures)
python scripts/fetch_logs.py my-endpoint my_agent-3 --type build

# Service logs only (runtime/predict() errors)
python scripts/fetch_logs.py my-endpoint my_agent-3 --type service

# Also show endpoint ready/update state
python scripts/fetch_logs.py my-endpoint my_agent-3 --status
```

### Query endpoint with retry

`scripts/query_endpoint.py` — sends a message to the endpoint with exponential backoff for scale-to-zero cold starts (503) and rate limits (429).

```bash
# Uses DATABRICKS_TOKEN env var
python scripts/query_endpoint.py https://<workspace>/serving-endpoints/my-endpoint/invocations "What is Delta Live Tables?"

# Explicit token, custom retry settings
python scripts/query_endpoint.py <url> "hello" --token dapi... --max-retries 5 --backoff 60 --timeout 300
```

---

## Full Reference

For complete coverage of all issues, RAG quality problems, production monitoring, inference tables, MLflow 3 vs 2 feature matrix, and deployment management APIs, see [DOCTRINE.md](DOCTRINE.md).
