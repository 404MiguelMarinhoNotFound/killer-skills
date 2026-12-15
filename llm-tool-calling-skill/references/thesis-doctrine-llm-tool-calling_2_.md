# Thesis Doctrine: LLM Tool-Calling for Safe, Auditable Editing of a Specific Database Table (Databricks Implementation)

*Status:* Draft v0.3 (Enhanced Production Edition)  
*Audience:* Engineers, ML/LLM infra, security, data owners  
*Scope:* Designing and operating LLM "tool calling" capabilities specifically for editing one database table safely, correctly, and with full auditability — with *concrete Databricks-aligned implementation patterns* and *code templates*.

**v0.3 Enhancements:**
- Enhanced intent validation & disambiguation
- Optimistic locking & concurrency control
- Batch operations with progressive commits
- Automated rollback generation
- Rich impact analysis & constraint validation
- Rate limiting & circuit breakers
- Advanced audit trail with full provenance
- Monitoring & anomaly detection

> This doctrine assumes you are using Databricks Model Serving / Foundation Model APIs (OpenAI-compatible) for tool calling and/or Mosaic AI Agent Framework for agent orchestration.  [oai_citation:0‡Databricks Documentation](https://docs.databricks.com/aws/en/machine-learning/model-serving/function-calling)

---

## 1. Purpose

We will enable an LLM agent to *read, propose, and apply edits* to a *single, explicitly-scoped database table* through *structured tool calls*—not freeform SQL and not direct database access.

The system must be:

- *Safe* (prevent unauthorized or destructive edits)
- *Correct* (validated inputs, deterministic execution)
- *Auditable* (who/what/why captured for every change)
- *Reversible* (rollback/compensating actions)
- *Observable* (metrics, logs, and traces)
- *Composable* (tools can be reused across workflows)

---

## 2. Core Principles (Non-Negotiables)

### 2.1 Tool-First, Not Text-First
The LLM may describe intent in text, but it must *execute changes only via tools* with strict schemas.

### 2.2 No Freeform SQL (From the LLM)
Tools accept structured parameters (filters, patch objects, column allowlists). The execution layer generates *parameterized* SQL internally.

### 2.3 Single-Table Isolation
All mutation tools are hard-scoped to one table:
- No cross-table joins in mutation paths
- No UPDATE/DELETE without safe keys or bounded filters
- No schema changes from the agent

### 2.4 Preview → Confirm → Apply
Every mutation workflow must support:
1) *Preview* (diff + affected rows count)  
2) *Explicit confirmation* (policy-driven: user/admin/automated gate)  
3) *Apply* (transactional write + audit log)

### 2.5 Least Privilege + Policy Enforcement
The tool layer enforces:
- Row/column permissions
- Rate limits & quotas
- Environment separation (dev/stage/prod)
- Approval gates for risky changes

---

## 3. Databricks Tool-Calling Capabilities We Build On

### 3.1 Databricks Function Calling (OpenAI-Compatible)
Databricks supports OpenAI-compatible tools and tool_choice in model serving / Foundation Model APIs and external model endpoints.  [oai_citation:1‡Databricks Documentation](https://docs.databricks.com/aws/en/machine-learning/model-serving/function-calling)

Key behaviors (implementation-relevant):
- tool_choice supports "auto", "required", forcing a specific function, or "none".  [oai_citation:2‡Databricks Documentation](https://docs.databricks.com/aws/en/machine-learning/model-serving/function-calling)
- Databricks recommends simpler JSON schemas for better tool-call quality and notes limitations (subset of JSON schema supported).  [oai_citation:3‡Databricks Documentation](https://docs.databricks.com/aws/en/machine-learning/model-serving/function-calling)

### 3.2 Mosaic AI Agent Framework "Tools"
Databricks agent tools can be implemented in three ways:
- *Unity Catalog function tools* (governed, discoverable)
- *Agent code tools* (defined in your agent code; flexible)
- *MCP tools* (Model Context Protocol standard)  [oai_citation:4‡Databricks Documentation](https://docs.databricks.com/aws/en/generative-ai/agent-framework/agent-tool)

### 3.3 SQL Execution Substrate Options (Backend)
Your tool backend can execute validated SQL via:
- *Databricks SQL Connector for Python* (DB-API style execution)  [oai_citation:5‡Databricks Documentation](https://docs.databricks.com/aws/en/dev-tools/python-sql-connector)
- *Databricks SQL Statement Execution API 2.0* (REST-based execution)  [oai_citation:6‡Databricks Documentation](https://docs.databricks.com/aws/en/dev-tools/sql-execution-tutorial)

---

## 4. Problem Statement

Editing a database table is deceptively high-risk:
- Models can hallucinate fields, IDs, or business rules
- "Looks right" isn't correctness
- Inconsistent partial updates create integrity issues
- Human operators need a clear audit trail and rollback plan

Therefore the LLM must operate inside a constrained, verifiable tool ecosystem that turns "intent" into safe transactions.

---

## 5. Definitions

- *Target Table (TARGET_TABLE)*: the single table this doctrine covers.
- *Mutation*: insert/update/delete (or soft-delete) operation.
- *Patch*: structured set of column updates (JSON object).
- *Guardrails*: validations + policies preventing unsafe calls.
- *Audit Record*: immutable record describing who/what/when/why.

---

## 6. Requirements

### 6.1 Functional Requirements
1. Read schema/constraints for TARGET_TABLE
2. Query rows with bounded filters and pagination
3. Validate proposed changes against schema + business rules
4. Preview changes as a diff
5. Apply changes transactionally
6. Record audit logs (before/after snapshots, actor, reason)
7. Provide rollback/compensating actions
8. Handle concurrency (optimistic locks/version columns)

### 6.2 Non-Functional Requirements
- Idempotency for writes
- Deterministic tool behavior
- Strong input validation
- Tracing/monitoring
- Secure secrets handling (LLM never sees DB creds)

---

## 7. Tool Taxonomy (Doctrine)

### 7.1 Read Tools (Safe by default)
- get_table_schema
- get_table_constraints (NEW: fetch DB constraints from information schema)
- select_rows
- get_row_by_pk

### 7.2 Intent & Validation Tools (No side effects)
- clarify_intent (NEW: disambiguate ambiguous requests)
- expand_filter_from_nl (NEW: convert natural language to structured filters)
- validate_patch
- validate_patch_with_constraints (NEW: validate against DB constraints)

### 7.3 Mutation Planning Tools (No side effects)
- preview_intent (NEW: natural language summary before preview)
- preview_update (ENHANCED: now includes impact analysis)
- preview_insert
- preview_soft_delete (prefer soft-delete)
- estimate_execution_time (NEW: query cost estimation)

### 7.4 Commit Tools (Side effects; gated)
- apply_update (ENHANCED: optimistic locking + batching)
- apply_update_batched (NEW: progressive commits for large operations)
- apply_insert
- apply_soft_delete
- write_audit_log_enhanced (ENHANCED: full provenance tracking)

### 7.5 Governance & Safety Tools
- check_policy
- check_rate_limits (NEW: prevent abuse)
- request_approval
- list_recent_mutations
- detect_anomalies (NEW: ML-based anomaly detection)

### 7.6 Recovery & Rollback Tools (NEW)
- generate_rollback_plan
- execute_rollback
- verify_mutation (post-apply verification)

---

## 8. Canonical Workflow

### 8.1 Enhanced Update Flow (Production-Ready)
1. *Discover*: get_table_schema + get_table_constraints → select_rows  
2. *Disambiguate* (NEW): If user intent unclear → clarify_intent or expand_filter_from_nl
3. *Propose*: create update intent: filter + patch + reason  
4. *Validate*: validate_patch_with_constraints + check_rate_limits
5. *Preview Intent* (NEW): preview_intent returns natural language summary
6. *Preview Changes*: preview_update returns diffs + warnings + impact analysis + approval requirement  
7. *Approval Gate*: check_policy → maybe request_approval  
8. *Apply*: apply_update (with optimistic locking) OR apply_update_batched (for large ops)
9. *Audit*: write_audit_log_enhanced (automatic with apply)
10. *Verify*: verify_mutation + detect_anomalies  
11. *Rollback Ready*: generate_rollback_plan (stored in audit for emergency use)

### 8.2 Batch Update Flow (For Large Operations)
1. *Preview*: preview_update determines affected_rows > batch_threshold (e.g., 100)
2. *Plan Batches*: System calculates batches of 50-100 rows each
3. *Progressive Apply*: apply_update_batched with checkpointing
4. *Per-Batch Verification*: Each batch gets mutation_id + audit record
5. *Rollback on Failure*: If any batch fails, auto-rollback completed batches  

---

## 9. Safety Model

### 9.1 Column Allowlist & Type Safety
Only allow a configured subset of columns to be edited.
- Never allow PK changes.
- System columns (created_at, etc.) are server-controlled unless explicitly allowed.

### 9.2 Filter Safety
Mutation calls require one of:
- Primary key match, OR
- Unique key match, OR
- Strictly bounded filter + max_affected_rows cap

### 9.3 Rate Limits & Blast Radius (ENHANCED)
- Hard cap rows per operation (default: 100)
- Batch threshold for progressive commits (>100 rows requires batching)
- Per-actor hourly limits (default: 10,000 rows/hour)
- Per-actor velocity limits (max 20 mutations per 5 minutes)
- Require approvals above thresholds
- Require preview before apply
- Circuit breakers for repeated failures

### 9.4 PII/Secrets Handling
- Tool outputs redact sensitive columns by default
- Separate gated tool for sensitive fields (policy-based)

### 9.5 Deterministic Execution
- Parameterized queries only
- Server-side timestamps
- Stable ordering for preview sampling

### 9.6 Concurrency Safety (NEW)
- Optimistic locking via version columns (row_version)
- Preview captures current row versions
- Apply validates versions haven't changed
- Automatic retry with exponential backoff on conflicts
- Conflict detection and reporting

### 9.7 Constraint Validation (NEW)
- Validate against CHECK constraints before execution
- Validate against FOREIGN KEY constraints
- Validate against UNIQUE constraints
- Early failure prevents wasted DB round-trips

---

## 10. Observability & Auditability

### 10.1 Enhanced Audit Log Fields (UPDATED)
**Minimum Required Fields:**
- mutation_id (UUID)
- timestamp
- actor (user/service principal)
- llm_session_id / request_id
- operation
- filter (serialized, redacted)
- before_summary and after_summary (bounded)
- reason (required)
- approval_id (if gated)

**Enhanced Fields (v0.3):**
- llm_model (e.g., "databricks-meta-llama-3-3-70b-instruct")
- conversation_context (last 5 user messages)
- tool_call_sequence (full chain of tools called)
- preview_diff (detailed before/after for each row)
- before_snapshot (full row data, bounded to preview limit)
- after_snapshot (full row data after mutation)
- rollback_sql (auto-generated compensating SQL)
- execution_time_ms
- row_versions (for optimistic locking)
- batch_info (if batched operation)
- anomaly_score (from anomaly detector)

### 10.2 Metrics & Tracing (ENHANCED)
**Standard Metrics:**
- Mutations by type and size
- Preview→apply conversion
- Validation failure rate
- Concurrency conflict rate

**Production Metrics (v0.3):**
- Rate limit hits by actor
- Approval request/grant rates
- Rollback execution frequency
- Batch operation success rate
- Average execution time by operation size
- Anomaly detection alerts
- Tool call latency percentiles (p50, p95, p99)
- Error rates by error type

**Tracing Integration:**
- Databricks MLflow tracing for all tool calls
- Distributed trace IDs across preview→apply workflow
- Span annotations for policy checks
- Custom metrics attached to spans

> Mosaic AI Agent Framework and related tooling supports tracing patterns (for retrievers and beyond); adopt consistent spans for tool calls.  [oai_citation:7‡Databricks Documentation](https://docs.databricks.com/aws/en/generative-ai/agent-framework/unstructured-retrieval-tools)

### 10.3 Monitoring & Alerting (NEW)
**Alert Conditions:**
- Large mutation detected (>1000 rows)
- Repeated failures from same actor
- Rate limit exceeded
- Anomaly score above threshold
- Rollback executed
- Approval timeout
- Constraint violation spike
- Concurrency conflict storm

**Integration Points:**
- Databricks SQL Alerts
- PagerDuty for critical mutations
- Slack notifications for approval requests
- DataDog/Prometheus for metrics export

---

## 11. Tool Interface Doctrine (Schemas)

All tool inputs are validated; all filters are structured (no raw SQL from the model).

### 11.1 Structured Filter Object (Example)
```json
{
  "and": [
    { "eq":  { "column": "status", "value": "pending" } },
    { "gte": { "column": "created_at", "value": "2026-01-01T00:00:00Z" } }
  ]
}
```

### 11.2 Patch Object (Example)
```json
{
  "status": "approved",
  "approved_at": "SERVER_NOW"
}
```

---

## 12. Databricks Implementation Template (End-to-End)

This section is a copy/paste starting point that implements the doctrine using:
- Databricks OpenAI-compatible tool calling (function calling on Model Serving / Foundation Model APIs)
- A tool backend that executes validated SQL via Databricks SQL Connector for Python (or Statement Execution API)

### 12.1 Model Call With Tools (Databricks Function Calling)

Databricks supports OpenAI SDK style tools and returns tool_calls in the model message.

```python
import os, json
from openai import OpenAI

# Databricks function calling is OpenAI-compatible.
# You supply api_key=Databricks token and base_url=Databricks serving endpoint base URL.  [oai_citation:11‡Databricks Documentation](https://docs.databricks.com/aws/en/machine-learning/model-serving/function-calling)
client = OpenAI(
  api_key=os.environ["DATABRICKS_TOKEN"],
  base_url=os.environ["DATABRICKS_BASE_URL"],
)

TOOLS = [
  {
    "type": "function",
    "function": {
      "name": "preview_update",
      "description": "Preview an UPDATE on TARGET_TABLE and return diffs and warnings. No side effects.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"},
          "filter": {"type": "object"},
          "patch": {"type": "object"},
          "max_preview_rows": {"type": "integer"},
          "max_affected_rows": {"type": "integer"},
          "reason": {"type": "string"}
        },
        "required": ["table", "filter", "patch", "max_affected_rows", "reason"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "apply_update",
      "description": "Apply an UPDATE on TARGET_TABLE transactionally. Requires preview and policy checks upstream.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"},
          "filter": {"type": "object"},
          "patch": {"type": "object"},
          "max_affected_rows": {"type": "integer"},
          "idempotency_key": {"type": "string"},
          "reason": {"type": "string"}
        },
        "required": ["table", "filter", "patch", "max_affected_rows", "idempotency_key", "reason"]
      }
    }
  }
]

messages = [
  {"role": "system", "content": "You are a database change assistant. Always use tools; never output SQL."},
  {"role": "user", "content": "Set status=approved for order_id=123 and include reason 'manual approval'."}
]

resp = client.chat.completions.create(
  model="databricks-meta-llama-3-3-70b-instruct",
  messages=messages,
  tools=TOOLS,
  tool_choice="auto",  # supported values documented by Databricks  [oai_citation:12‡Databricks Documentation](https://docs.databricks.com/aws/en/machine-learning/model-serving/function-calling)
)

tool_calls = resp.choices[0].message.model_dump().get("tool_calls", [])
print(json.dumps(tool_calls, indent=2))
```

### 12.2 Tool Dispatcher (Your Backend)

The model does not execute tools by itself; it emits a structured call. You must parse tool_calls, validate inputs, run policy, execute, then feed results back as a "tool" message (standard OpenAI pattern).

```python
import json
from typing import Any, Dict, Callable

def dispatch_tool_call(tool_call: Dict[str, Any], registry: Dict[str, Callable[..., Any]]) -> Any:
  fn_name = tool_call["function"]["name"]
  args = json.loads(tool_call["function"]["arguments"])
  if fn_name not in registry:
    raise ValueError(f"Unknown tool: {fn_name}")
  return registry[fn_name](**args)
```

### 12.3 SQL Execution Layer (Databricks SQL Connector)

Databricks documents DB-API style usage via from databricks import sql and token-based auth.

```python
from databricks import sql
import os

def run_sql(query: str, params: tuple):
  with sql.connect(
    server_hostname=os.getenv("DATABRICKS_SERVER_HOSTNAME"),
    http_path=os.getenv("DATABRICKS_HTTP_PATH"),
    access_token=os.getenv("DATABRICKS_TOKEN"),
  ) as conn:
    with conn.cursor() as cur:
      cur.execute(query, params)
      try:
        return cur.fetchall()
      except Exception:
        return None
```

Alternative: execute via the Databricks SQL Statement Execution API 2.0 (REST) when you prefer HTTP execution patterns.

---

## 13. Doctrine-Compliant Tool Implementations (Concrete Templates)

Below are reference implementations for the key tools, assuming:
- TARGET_TABLE = "catalog.schema.table"
- MUTABLE_COLUMNS = {"status", "approved_at", "note"}
- A primary key exists (e.g., id)

### 13.1 validate_patch (No DB Calls Required)

```python
from datetime import datetime
from typing import Dict, Any, List

TARGET_TABLE = "catalog.schema.table"
MUTABLE_COLUMNS = {"status", "approved_at", "note"}

def validate_patch(table: str, patch: Dict[str, Any], mode: str = "update") -> Dict[str, Any]:
  if table != TARGET_TABLE:
    return {"valid": False, "errors": [{"code": "TABLE_SCOPE", "message": "Table out of scope"}]}

  errors: List[Dict[str, str]] = []
  normalized = {}

  for k, v in patch.items():
    if k not in MUTABLE_COLUMNS:
      errors.append({"field": k, "code": "COLUMN_FORBIDDEN", "message": "Column not mutable"})
      continue

    if k == "approved_at" and v == "SERVER_NOW":
      normalized[k] = datetime.utcnow().isoformat() + "Z"
    else:
      normalized[k] = v

  return {"valid": len(errors) == 0, "errors": errors, "normalized_patch": normalized}
```

### 13.2 Filter-to-SQL Compiler (Structured Filters Only)

```python
from typing import Tuple

ALLOWED_FILTER_COLUMNS = {"id", "status", "created_at", "order_id"}

def compile_filter(f: dict) -> Tuple[str, tuple]:
  # Minimal example: supports eq + and
  if "eq" in f:
    col = f["eq"]["column"]
    if col not in ALLOWED_FILTER_COLUMNS:
      raise ValueError("Filter column not allowed")
    return f"{col} = ?", (f["eq"]["value"],)

  if "and" in f:
    clauses = []
    params = []
    for sub in f["and"]:
      c, p = compile_filter(sub)
      clauses.append(f"({c})")
      params.extend(list(p))
    return " AND ".join(clauses), tuple(params)

  raise ValueError("Unsupported filter operator")
```

### 13.3 preview_update (Diff Without Side Effects)

```python
from typing import Dict, Any

PREVIEW_LIMIT_DEFAULT = 20

def preview_update(
  table: str,
  filter: Dict[str, Any],
  patch: Dict[str, Any],
  max_preview_rows: int = PREVIEW_LIMIT_DEFAULT,
  max_affected_rows: int = 100,
  reason: str = ""
) -> Dict[str, Any]:
  v = validate_patch(table=table, patch=patch, mode="update")
  if not v["valid"]:
    return {"affected_rows": 0, "preview_rows": [], "warnings": [], "errors": v["errors"]}

  where_sql, params = compile_filter(filter)

  # Count impact (bounded)
  count_sql = f"SELECT COUNT(*) FROM {TARGET_TABLE} WHERE {where_sql}"
  count_res = run_sql(count_sql, params)
  affected = int(count_res[0][0]) if count_res else 0

  warnings = []
  if affected > max_affected_rows:
    warnings.append(f"Affected rows ({affected}) exceeds max_affected_rows ({max_affected_rows}).")

  # Sample rows for preview
  cols = ["id"] + sorted(MUTABLE_COLUMNS)
  select_sql = f"SELECT {', '.join(cols)} FROM {TARGET_TABLE} WHERE {where_sql} LIMIT ?"
  rows = run_sql(select_sql, params + (min(max_preview_rows, max_affected_rows),)) or []

  # Build row diffs
  preview = []
  for r in rows:
    before = dict(zip(cols, r))
    after = dict(before)
    after.update(v["normalized_patch"])
    diff = {k: {"before": before.get(k), "after": after.get(k)} for k in v["normalized_patch"].keys()}
    preview.append({"pk": before["id"], "before": before, "after": after, "diff": diff})

  requires_approval = affected > 25  # example threshold
  approval_reason = "Bulk change threshold exceeded" if requires_approval else None

  return {
    "affected_rows": affected,
    "preview_rows": preview,
    "warnings": warnings,
    "requires_approval": requires_approval,
    "approval_reason": approval_reason
  }
```

### 13.4 apply_update (Transactional + Audited)

```python
import uuid
from typing import Optional

def apply_update(
  table: str,
  filter: Dict[str, Any],
  patch: Dict[str, Any],
  max_affected_rows: int,
  idempotency_key: str,
  reason: str,
  expected_version: Optional[int] = None
) -> Dict[str, Any]:
  # 1) Validate scope + patch
  v = validate_patch(table=table, patch=patch, mode="update")
  if not v["valid"]:
    return {"mutation_id": None, "affected_rows": 0, "errors": v["errors"]}

  # 2) Preview impact (enforce cap)
  prev = preview_update(table=table, filter=filter, patch=patch, max_affected_rows=max_affected_rows, reason=reason)
  if prev.get("affected_rows", 0) > max_affected_rows:
    return {"mutation_id": None, "affected_rows": 0, "errors": [{"code": "BLAST_RADIUS", "message": "Too many rows"}]}

  # 3) Execute parameterized update
  where_sql, params = compile_filter(filter)

  set_cols = list(v["normalized_patch"].keys())
  set_sql = ", ".join([f"{c} = ?" for c in set_cols])
  set_params = tuple(v["normalized_patch"][c] for c in set_cols)

  mutation_id = str(uuid.uuid4())

  # NOTE: Replace with explicit transaction handling in your environment.
  # With DB-API, you may rely on connection autocommit settings; enforce transactions explicitly where possible.
  update_sql = f"UPDATE {TARGET_TABLE} SET {set_sql} WHERE {where_sql}"
  run_sql(update_sql, set_params + params)

  # 4) Audit (write to separate immutable table, e.g., catalog.schema.audit_log)
  # write_audit_log(...) should capture at least mutation_id, actor, reason, filter, patch, and previews/summaries.

  return {"mutation_id": mutation_id, "affected_rows": prev["affected_rows"], "warnings": prev.get("warnings", [])}
```

---

## 13A. Enhanced Tool Implementations (Production Features)

### 13A.1 Intent Validation & Disambiguation

```python
def preview_intent(
    table: str,
    filter: Dict[str, Any],
    patch: Dict[str, Any],
    reason: str
) -> Dict[str, Any]:
    """
    Returns human-readable summary of mutation intent.
    Helps LLM and user understand impact before detailed preview.
    """
    # Get quick count
    where_sql, params = compile_filter(filter)
    count_sql = f"SELECT COUNT(*) FROM {table} WHERE {where_sql}"
    affected = int(run_sql(count_sql, params)[0][0])
    
    # Analyze what's changing
    changes_summary = []
    for col, new_val in patch.items():
        changes_summary.append(f"{col} → {new_val}")
    
    # Calculate risk
    risk_level = "low"
    if affected > 100:
        risk_level = "high"
    elif affected > 25:
        risk_level = "medium"
    
    return {
        "summary": f"Update {affected} rows: {', '.join(changes_summary)}",
        "affected_count": affected,
        "risk_level": risk_level,
        "changes": changes_summary,
        "requires_confirmation": affected > 0,
        "requires_preview": True,
        "requires_approval": affected > 25,
        "reason": reason
    }

def clarify_intent(
    user_request: str,
    table: str,
    available_columns: List[str],
    llm_client: OpenAI
) -> Dict[str, Any]:
    """
    Use LLM to disambiguate unclear requests.
    Returns structured questions for user or inferred intent.
    """
    prompt = f"""
You are helping clarify a database update request.

User request: "{user_request}"
Target table: {table}
Available columns: {', '.join(available_columns)}

Analyze if this request is clear enough to execute, or if we need clarification.

If CLEAR, return:
{{
  "clear": true,
  "inferred_filter": <structured filter object>,
  "inferred_patch": <patch object>,
  "confidence": 0.0-1.0
}}

If UNCLEAR, return:
{{
  "clear": false,
  "questions": ["What...", "Which..."],
  "ambiguities": ["Multiple interpretations of..."]
}}
"""
    
    response = llm_client.chat.completions.create(
        model="databricks-meta-llama-3-3-70b-instruct",
        messages=[{"role": "user", "content": prompt}],
        response_format={"type": "json_object"}
    )
    
    result = json.loads(response.choices[0].message.content)
    return result
```

### 13A.2 Optimistic Locking Implementation

```python
def preview_update_with_versions(
    table: str,
    filter: Dict[str, Any],
    patch: Dict[str, Any],
    version_column: str = "row_version",
    **kwargs
) -> Dict[str, Any]:
    """
    Enhanced preview that captures current row versions for optimistic locking.
    """
    # Standard preview
    preview = preview_update(table, filter, patch, **kwargs)
    
    # Capture versions
    where_sql, params = compile_filter(filter)
    version_sql = f"""
        SELECT id, {version_column} 
        FROM {table} 
        WHERE {where_sql}
        LIMIT ?
    """
    rows = run_sql(version_sql, params + (preview["affected_rows"],))
    
    # Store versions in preview result
    preview["row_versions"] = {str(r[0]): int(r[1]) for r in rows}
    preview["version_column"] = version_column
    
    return preview

def apply_update_with_optimistic_lock(
    table: str,
    filter: Dict[str, Any],
    patch: Dict[str, Any],
    row_versions: Dict[str, int],
    version_column: str = "row_version",
    **kwargs
) -> Dict[str, Any]:
    """
    Apply update with optimistic locking.
    Fails if any row version has changed since preview.
    """
    where_sql, params = compile_filter(filter)
    set_cols = list(patch.keys())
    
    # Build UPDATE with version check and increment
    set_sql = ", ".join([f"{c} = ?" for c in set_cols])
    set_sql += f", {version_column} = {version_column} + 1"
    
    set_params = tuple(patch[c] for c in set_cols)
    
    # Add version validation to WHERE clause
    version_checks = " OR ".join([
        f"(id = ? AND {version_column} = ?)" 
        for _ in row_versions
    ])
    version_params = tuple(
        item for pair in row_versions.items() 
        for item in (pair[0], pair[1])
    )
    
    full_where = f"({where_sql}) AND ({version_checks})"
    full_params = set_params + params + version_params
    
    # Execute with version check
    update_sql = f"UPDATE {table} SET {set_sql} WHERE {full_where}"
    
    with get_db_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(update_sql, full_params)
        rows_updated = cursor.rowcount
        conn.commit()
    
    # Detect conflicts
    expected_rows = len(row_versions)
    if rows_updated < expected_rows:
        conflicts = expected_rows - rows_updated
        return {
            "success": False,
            "error": "CONCURRENCY_CONFLICT",
            "message": f"{conflicts} rows were modified by another process",
            "rows_updated": rows_updated,
            "expected_rows": expected_rows,
            "retry_recommended": True
        }
    
    return {
        "success": True,
        "mutation_id": str(uuid.uuid4()),
        "affected_rows": rows_updated
    }
```

### 13A.3 Batch Operations with Checkpointing

```python
from typing import Callable, Optional
import time

def apply_update_batched(
    table: str,
    filter: Dict[str, Any],
    patch: Dict[str, Any],
    batch_size: int = 100,
    max_affected_rows: int = 10000,
    on_batch_complete: Optional[Callable] = None,
    **kwargs
) -> Dict[str, Any]:
    """
    Apply updates in batches with progress checkpointing.
    Allows partial completion and targeted rollback.
    """
    # Get all matching row IDs
    where_sql, params = compile_filter(filter)
    id_sql = f"SELECT id FROM {table} WHERE {where_sql} LIMIT ?"
    rows = run_sql(id_sql, params + (max_affected_rows + 1,))
    
    if len(rows) > max_affected_rows:
        return {
            "success": False,
            "error": "TOO_MANY_ROWS",
            "found_rows": len(rows),
            "max_allowed": max_affected_rows
        }
    
    row_ids = [r[0] for r in rows]
    total_batches = (len(row_ids) + batch_size - 1) // batch_size
    
    completed_batches = []
    total_affected = 0
    
    parent_mutation_id = str(uuid.uuid4())
    
    try:
        for batch_num in range(total_batches):
            start_idx = batch_num * batch_size
            end_idx = min(start_idx + batch_size, len(row_ids))
            batch_ids = row_ids[start_idx:end_idx]
            
            # Create filter for this batch
            batch_filter = {"in": {"column": "id", "values": batch_ids}}
            
            # Apply batch
            batch_result = apply_update(
                table=table,
                filter=batch_filter,
                patch=patch,
                max_affected_rows=batch_size,
                idempotency_key=f"{parent_mutation_id}_batch_{batch_num}",
                reason=kwargs.get("reason", "") + f" [Batch {batch_num+1}/{total_batches}]"
            )
            
            if batch_result.get("mutation_id"):
                completed_batches.append({
                    "batch_num": batch_num,
                    "mutation_id": batch_result["mutation_id"],
                    "affected_rows": batch_result["affected_rows"],
                    "row_ids": batch_ids
                })
                total_affected += batch_result["affected_rows"]
                
                # Callback for progress tracking
                if on_batch_complete:
                    on_batch_complete(
                        batch_num=batch_num,
                        total_batches=total_batches,
                        result=batch_result
                    )
                
                # Small delay to prevent overwhelming DB
                time.sleep(0.1)
            else:
                raise Exception(f"Batch {batch_num} failed: {batch_result.get('errors')}")
    
    except Exception as e:
        # Log failure and return partial results
        return {
            "success": False,
            "error": str(e),
            "parent_mutation_id": parent_mutation_id,
            "completed_batches": len(completed_batches),
            "total_batches": total_batches,
            "partial_affected": total_affected,
            "batch_mutation_ids": [b["mutation_id"] for b in completed_batches],
            "rollback_required": True
        }
    
    return {
        "success": True,
        "parent_mutation_id": parent_mutation_id,
        "total_affected": total_affected,
        "total_batches": total_batches,
        "batch_mutation_ids": [b["mutation_id"] for b in completed_batches],
        "batch_details": completed_batches
    }
```

### 13A.4 Automated Rollback Generator

```python
def generate_rollback_plan(mutation_id: str) -> Dict[str, Any]:
    """
    Generate executable rollback plan from audit log.
    Can be called immediately after mutation or hours later.
    """
    # Fetch audit record
    audit_sql = """
        SELECT before_snapshot, after_snapshot, filter, operation, table_name
        FROM catalog.schema.audit_log
        WHERE mutation_id = ?
    """
    audit_record = run_sql(audit_sql, (mutation_id,))
    
    if not audit_record:
        return {"error": "MUTATION_NOT_FOUND", "mutation_id": mutation_id}
    
    before_snapshot = json.loads(audit_record[0][0])
    operation = audit_record[0][3]
    table = audit_record[0][4]
    
    rollback_operations = []
    
    if operation == "UPDATE":
        # For each updated row, restore original values
        for row in before_snapshot:
            pk_value = row.get("id")
            original_values = {
                k: v for k, v in row.items() 
                if k in MUTABLE_COLUMNS
            }
            
            rollback_operations.append({
                "operation": "apply_update",
                "params": {
                    "table": table,
                    "filter": {"eq": {"column": "id", "value": pk_value}},
                    "patch": original_values,
                    "max_affected_rows": 1,
                    "idempotency_key": f"rollback_{mutation_id}_{pk_value}",
                    "reason": f"Rollback of mutation {mutation_id}"
                }
            })
    
    elif operation == "INSERT":
        # For inserts, soft-delete or hard-delete
        after_snapshot = json.loads(audit_record[0][1])
        for row in after_snapshot:
            pk_value = row.get("id")
            rollback_operations.append({
                "operation": "apply_soft_delete",
                "params": {
                    "table": table,
                    "filter": {"eq": {"column": "id", "value": pk_value}},
                    "reason": f"Rollback of mutation {mutation_id}"
                }
            })
    
    return {
        "mutation_id": mutation_id,
        "rollback_mutation_id": f"rollback_{mutation_id}",
        "operations_count": len(rollback_operations),
        "operations": rollback_operations,
        "estimated_time_seconds": len(rollback_operations) * 0.1,
        "requires_confirmation": True
    }

def execute_rollback(
    mutation_id: str,
    confirmation: str,
    execute_immediately: bool = True
) -> Dict[str, Any]:
    """
    Execute a rollback plan with mandatory confirmation.
    """
    expected_confirmation = f"ROLLBACK_{mutation_id}"
    if confirmation != expected_confirmation:
        return {
            "error": "INVALID_CONFIRMATION",
            "message": f"Please confirm with: {expected_confirmation}"
        }
    
    plan = generate_rollback_plan(mutation_id)
    if "error" in plan:
        return plan
    
    if not execute_immediately:
        return {"dry_run": True, "plan": plan}
    
    # Execute rollback operations in reverse order (LIFO)
    results = []
    for op in reversed(plan["operations"]):
        # Dispatch to appropriate tool
        if op["operation"] == "apply_update":
            result = apply_update(**op["params"])
            results.append(result)
    
    return {
        "rollback_mutation_id": plan["rollback_mutation_id"],
        "original_mutation_id": mutation_id,
        "operations_executed": len(results),
        "success": all(r.get("mutation_id") for r in results),
        "details": results
    }
```

### 13A.5 Rate Limiting & Circuit Breaker

```python
from datetime import datetime, timedelta
from collections import defaultdict
from typing import Dict

class MutationRateLimiter:
    """
    Tracks and enforces rate limits on mutations.
    Prevents abuse and runaway LLM operations.
    """
    
    def __init__(self):
        self.mutations_by_actor = defaultdict(list)
        self.mutations_by_table = defaultdict(list)
        self.failures_by_actor = defaultdict(list)
    
    def check_limits(
        self,
        actor: str,
        table: str,
        affected_rows: int
    ) -> Dict[str, Any]:
        now = datetime.utcnow()
        hour_ago = now - timedelta(hours=1)
        minute_ago = now - timedelta(minutes=5)
        
        # Clean old entries
        self._cleanup_old_entries(actor, hour_ago)
        
        actor_mutations = self.mutations_by_actor[actor]
        
        # Check hourly row limit
        hourly_rows = sum(m["affected_rows"] for m in actor_mutations)
        if hourly_rows + affected_rows > 10000:
            retry_after = min(m["timestamp"] for m in actor_mutations) + timedelta(hours=1)
            return {
                "allowed": False,
                "reason": "HOURLY_ROW_LIMIT_EXCEEDED",
                "current_count": hourly_rows,
                "limit": 10000,
                "retry_after": retry_after.isoformat()
            }
        
        # Check velocity (mutations per 5 minutes)
        recent_mutations = [
            m for m in actor_mutations 
            if m["timestamp"] > minute_ago
        ]
        if len(recent_mutations) >= 20:
            return {
                "allowed": False,
                "reason": "VELOCITY_LIMIT_EXCEEDED",
                "mutations_in_window": len(recent_mutations),
                "limit": 20,
                "window_minutes": 5,
                "retry_after": (now + timedelta(minutes=1)).isoformat()
            }
        
        # Check circuit breaker (repeated failures)
        recent_failures = [
            f for f in self.failures_by_actor[actor]
            if f["timestamp"] > minute_ago
        ]
        if len(recent_failures) >= 5:
            return {
                "allowed": False,
                "reason": "CIRCUIT_BREAKER_OPEN",
                "message": "Too many recent failures, cooling down",
                "failure_count": len(recent_failures),
                "retry_after": (now + timedelta(minutes=5)).isoformat()
            }
        
        return {"allowed": True}
    
    def record_mutation(
        self,
        actor: str,
        table: str,
        affected_rows: int,
        success: bool
    ):
        now = datetime.utcnow()
        mutation_record = {
            "timestamp": now,
            "table": table,
            "affected_rows": affected_rows
        }
        self.mutations_by_actor[actor].append(mutation_record)
        self.mutations_by_table[table].append(mutation_record)
        
        if not success:
            self.failures_by_actor[actor].append({
                "timestamp": now,
                "table": table
            })
    
    def _cleanup_old_entries(self, actor: str, cutoff: datetime):
        self.mutations_by_actor[actor] = [
            m for m in self.mutations_by_actor[actor]
            if m["timestamp"] > cutoff
        ]
        self.failures_by_actor[actor] = [
            f for f in self.failures_by_actor[actor]
            if f["timestamp"] > cutoff
        ]

# Global instance
rate_limiter = MutationRateLimiter()
```

### 13A.6 Schema & Constraint Validation

```python
def get_table_constraints(table: str) -> Dict[str, Any]:
    """
    Fetch actual database constraints from information schema.
    Cache results for performance.
    """
    # Query information schema (Databricks-specific)
    constraints_sql = """
        SELECT 
            constraint_type,
            constraint_name,
            column_name
        FROM information_schema.table_constraints tc
        JOIN information_schema.constraint_column_usage ccu 
            ON tc.constraint_name = ccu.constraint_name
        WHERE tc.table_name = ?
    """
    
    # Note: Adjust for your actual schema structure
    # Databricks may require different system table queries
    
    constraints = run_sql(constraints_sql, (table.split(".")[-1],))
    
    result = {
        "primary_keys": [],
        "foreign_keys": [],
        "unique_constraints": [],
        "check_constraints": []
    }
    
    for row in constraints:
        constraint_type = row[0]
        column_name = row[2]
        
        if constraint_type == "PRIMARY KEY":
            result["primary_keys"].append(column_name)
        elif constraint_type == "FOREIGN KEY":
            result["foreign_keys"].append(column_name)
        elif constraint_type == "UNIQUE":
            result["unique_constraints"].append(column_name)
        elif constraint_type == "CHECK":
            result["check_constraints"].append({
                "column": column_name,
                "constraint_name": row[1]
            })
    
    return result

def validate_patch_with_constraints(
    table: str,
    patch: Dict[str, Any]
) -> Dict[str, Any]:
    """
    Validate patch against actual database constraints.
    Prevents constraint violations before hitting database.
    """
    # First do basic validation
    basic_validation = validate_patch(table, patch, mode="update")
    if not basic_validation["valid"]:
        return basic_validation
    
    # Get constraints
    constraints = get_table_constraints(table)
    errors = []
    
    # Check if trying to modify PK
    for pk_col in constraints["primary_keys"]:
        if pk_col in patch:
            errors.append({
                "field": pk_col,
                "code": "PRIMARY_KEY_MODIFICATION",
                "message": "Cannot modify primary key column"
            })
    
    # Validate data types (basic checks)
    for col, value in patch.items():
        if col == "approved_at" and value != "SERVER_NOW":
            try:
                datetime.fromisoformat(value.replace("Z", "+00:00"))
            except ValueError:
                errors.append({
                    "field": col,
                    "code": "INVALID_DATETIME",
                    "message": f"Invalid datetime format: {value}"
                })
    
    return {
        "valid": len(errors) == 0,
        "errors": errors,
        "normalized_patch": basic_validation.get("normalized_patch", patch),
        "constraints_checked": True
    }
```

### 13A.7 Enhanced Audit Logging with Full Provenance

```python
def write_audit_log_enhanced(
    mutation_id: str,
    operation: str,
    table: str,
    filter: Dict[str, Any],
    patch: Optional[Dict[str, Any]],
    affected_rows: int,
    actor: str,
    reason: str,
    llm_session_id: str,
    preview_diff: Optional[List[Dict]] = None,
    before_snapshot: Optional[List[Dict]] = None,
    after_snapshot: Optional[List[Dict]] = None,
    tool_call_sequence: Optional[List[str]] = None,
    conversation_context: Optional[List[Dict]] = None,
    execution_time_ms: Optional[float] = None,
    row_versions: Optional[Dict[str, int]] = None,
    batch_info: Optional[Dict] = None,
    anomaly_score: Optional[float] = None
) -> Dict[str, Any]:
    """
    Write comprehensive audit log with full provenance tracking.
    Enables forensics, compliance, and automated rollback.
    """
    audit_record = {
        "mutation_id": mutation_id,
        "timestamp": datetime.utcnow().isoformat() + "Z",
        "operation": operation,
        "table_name": table,
        "actor": actor,
        "reason": reason,
        
        # Request context
        "llm_session_id": llm_session_id,
        "llm_model": "databricks-meta-llama-3-3-70b-instruct",
        "tool_call_sequence": json.dumps(tool_call_sequence or []),
        "conversation_context": json.dumps(conversation_context or []),
        
        # Mutation details
        "filter": json.dumps(filter),
        "patch": json.dumps(patch) if patch else None,
        "affected_rows": affected_rows,
        
        # Data snapshots
        "preview_diff": json.dumps(preview_diff) if preview_diff else None,
        "before_snapshot": json.dumps(before_snapshot) if before_snapshot else None,
        "after_snapshot": json.dumps(after_snapshot) if after_snapshot else None,
        
        # Rollback info
        "rollback_sql": generate_rollback_sql(operation, before_snapshot, table),
        
        # Concurrency & batching
        "row_versions": json.dumps(row_versions) if row_versions else None,
        "batch_info": json.dumps(batch_info) if batch_info else None,
        
        # Performance & anomaly detection
        "execution_time_ms": execution_time_ms,
        "anomaly_score": anomaly_score,
        
        # Compliance
        "environment": os.getenv("ENVIRONMENT", "unknown"),
        "service_version": os.getenv("SERVICE_VERSION", "unknown")
    }
    
    # Insert into audit table
    audit_table = "catalog.schema.audit_log"
    columns = list(audit_record.keys())
    placeholders = ", ".join(["?" for _ in columns])
    values = tuple(audit_record[c] for c in columns)
    
    insert_sql = f"""
        INSERT INTO {audit_table} 
        ({', '.join(columns)})
        VALUES ({placeholders})
    """
    
    run_sql(insert_sql, values)
    
    return {"audit_id": mutation_id, "timestamp": audit_record["timestamp"]}

def generate_rollback_sql(
    operation: str,
    before_snapshot: Optional[List[Dict]],
    table: str
) -> Optional[str]:
    """Generate rollback SQL for manual execution if needed."""
    if not before_snapshot or operation != "UPDATE":
        return None
    
    rollback_statements = []
    for row in before_snapshot:
        pk = row.get("id")
        updates = [
            f"{col} = {repr(val)}" 
            for col, val in row.items() 
            if col != "id" and col in MUTABLE_COLUMNS
        ]
        if updates:
            rollback_statements.append(
                f"UPDATE {table} SET {', '.join(updates)} WHERE id = {repr(pk)};"
            )
    
    return "\n".join(rollback_statements)
```

### 13A.8 Monitoring & Anomaly Detection

```python
try:
    from datadog import statsd
    DATADOG_AVAILABLE = True
except ImportError:
    DATADOG_AVAILABLE = False

def emit_metrics(
    mutation_id: str,
    operation: str,
    affected_rows: int,
    duration_ms: float,
    actor: str,
    success: bool
):
    """
    Emit metrics to monitoring system (DataDog, Prometheus, etc.)
    """
    if DATADOG_AVAILABLE:
        statsd.increment(
            f"db_mutations.{operation}.count",
            tags=[f"success:{success}", f"actor:{actor}"]
        )
        statsd.histogram(
            f"db_mutations.{operation}.rows",
            affected_rows,
            tags=[f"actor:{actor}"]
        )
        statsd.histogram(
            f"db_mutations.{operation}.duration_ms",
            duration_ms,
            tags=[f"actor:{actor}"]
        )
    
    # Also log for Databricks monitoring
    print(json.dumps({
        "metric_type": "mutation",
        "mutation_id": mutation_id,
        "operation": operation,
        "affected_rows": affected_rows,
        "duration_ms": duration_ms,
        "actor": actor,
        "success": success,
        "timestamp": datetime.utcnow().isoformat()
    }))

def detect_anomalies(
    actor: str,
    operation: str,
    affected_rows: int,
    table: str
) -> Dict[str, Any]:
    """
    Simple statistical anomaly detection.
    For production, integrate with proper ML anomaly detection.
    """
    # Get actor's historical pattern (last 30 days)
    history_sql = """
        SELECT affected_rows
        FROM catalog.schema.audit_log
        WHERE actor = ? 
          AND operation = ?
          AND table_name = ?
          AND timestamp > ?
        ORDER BY timestamp DESC
        LIMIT 100
    """
    
    thirty_days_ago = datetime.utcnow() - timedelta(days=30)
    history = run_sql(history_sql, (actor, operation, table, thirty_days_ago.isoformat()))
    
    if len(history) < 10:
        # Not enough history
        return {"anomaly_detected": False, "reason": "insufficient_history"}
    
    historical_rows = [r[0] for r in history]
    avg_rows = sum(historical_rows) / len(historical_rows)
    max_rows = max(historical_rows)
    
    # Simple anomaly: 3x average or exceeds previous max by 2x
    anomaly_score = affected_rows / avg_rows if avg_rows > 0 else 0
    
    is_anomalous = (
        affected_rows > 3 * avg_rows or 
        affected_rows > 2 * max_rows
    )
    
    if is_anomalous:
        return {
            "anomaly_detected": True,
            "anomaly_score": anomaly_score,
            "reason": f"Affected rows ({affected_rows}) significantly exceeds pattern",
            "historical_avg": avg_rows,
            "historical_max": max_rows,
            "requires_additional_approval": True,
            "recommendation": "Request manual review before proceeding"
        }
    
    return {
        "anomaly_detected": False,
        "anomaly_score": anomaly_score
    }
```

---

## 14. Unity Catalog Tools (Where They Fit)

Unity Catalog function tools are great for governed, discoverable tools and Databricks provides a documented workflow:
- create a UC function via DatabricksFunctionClient.create_python_function
- test with execute_function
- wrap with UCFunctionToolkit to expose to agent frameworks

### 14.1 UC Tool Template (Best for Read / Validation / Preview)

Databricks documents requirements like type hints, docstrings, and the DatabricksFunctionClient workflow.

```python
from unitycatalog.ai.core.databricks import DatabricksFunctionClient

CATALOG = "my_catalog"
SCHEMA = "my_schema"

def validate_patch_uc(table: str, patch_json: str) -> str:
  """
  Validate a patch JSON for TARGET_TABLE edits.
  Args:
    table (str): Fully qualified table name; must match TARGET_TABLE.
    patch_json (str): JSON string of column -> value updates.
  Returns:
    str: JSON result with {valid, errors, normalized_patch}.
  """
  import json
  patch = json.loads(patch_json)
  result = validate_patch(table=table, patch=patch, mode="update")
  return json.dumps(result)

client = DatabricksFunctionClient()
client.create_python_function(func=validate_patch_uc, catalog=CATALOG, schema=SCHEMA, replace=True)
```

You can use UC function COMMENT strings (SQL) or Google-style docstrings (Python) to improve tool-calling reliability.

### 14.2 Wrap UC Functions as Agent Tools

```python
from databricks_langchain import UCFunctionToolkit

toolkit = UCFunctionToolkit(function_names=[f"{CATALOG}.{SCHEMA}.validate_patch_uc"])
tools = toolkit.tools
```

---

## 15. Agent Prototyping & Productionization on Databricks
- Prototype tool-calling agents in AI Playground, then export to code.
- Log/register agents with Mosaic AI Agent Framework (Databricks recommends databricks-sdk).

---

## 16. Prompting & Agent Behavior Doctrine (Implementation Rules)

### 16.1 Required Agent Behaviors
- **Schema Discovery**: Fetch schema + constraints early (or cache by version)
- **Never Invent**: Never invent columns, IDs, or business rules; always query schema/tool metadata
- **Always Validate**: Always run validate_patch_with_constraints + preview_* before apply_*
- **Intent Clarity**: If user request is ambiguous, call clarify_intent before proceeding
- **Reason Required**: Always include clear, specific reason for every mutation
- **Preview First**: Always call preview_intent or preview_update before any apply_* operation
- **Risk Assessment**: If preview_* indicates high risk or anomaly, request approval
- **Batch Awareness**: For operations affecting >100 rows, use apply_update_batched
- **Concurrency Safety**: Always use optimistic locking for updates (row_versions)
- **Verify Results**: After apply, call verify_mutation to confirm expected outcome

### 16.2 Forbidden Behaviors
- **No SQL Bypass**: Never generate SQL for external execution; tools only
- **No Unbounded Updates**: Never allow bulk updates without max_affected_rows cap
- **No Column Invention**: Never edit columns not in MUTABLE_COLUMNS allowlist
- **No Secrets**: Never write or read sensitive fields without explicit policy clearance
- **No Silent Failures**: Always surface errors and warnings to user
- **No Assumption of Success**: Always check tool return values for success/failure

### 16.3 Tool Response Interpretation (Enhanced)
The LLM must understand tool responses and guide next actions:

```python
def format_tool_response_for_llm(result: Dict[str, Any], operation: str) -> str:
    """
    Format tool responses to guide LLM's next action.
    Prevents the LLM from misinterpreting results or skipping steps.
    """
    if operation == "preview_intent":
        if result.get("risk_level") == "high":
            return f"""
⚠️  HIGH RISK OPERATION DETECTED
- {result['summary']}
- {result['affected_count']} rows will be affected
- Risk Level: {result['risk_level']}

REQUIRED NEXT STEPS:
1. Call preview_update() to see detailed diffs
2. Review changes carefully
3. If approved, call request_approval() before apply
"""
        else:
            return f"""
INTENT SUMMARY:
- {result['summary']}
- {result['affected_count']} rows affected
- Risk: {result['risk_level']}

NEXT STEP: Call preview_update() to see detailed changes.
"""
    
    elif operation == "preview_update":
        if result.get("requires_approval"):
            return f"""
PREVIEW RESULTS:
- {result['affected_rows']} rows will be updated
- Changes: {summarize_diffs(result['preview_rows'])}
⚠️  APPROVAL REQUIRED: {result['approval_reason']}

NEXT STEP: Call request_approval() with detailed reason.
DO NOT call apply_update() without approval.
"""
        elif result.get("warnings"):
            return f"""
PREVIEW RESULTS:
⚠️  {result['affected_rows']} rows will be updated
⚠️  WARNINGS:
{chr(10).join(f"  - {w}" for w in result['warnings'])}

RECOMMENDED: Ask user to confirm before proceeding.
IF CONFIRMED: Call apply_update() with same parameters.
"""
        else:
            return f"""
✓ PREVIEW SUCCESSFUL
- {result['affected_rows']} rows will be updated
- No warnings or approval required
- Changes preview: {summarize_diffs(result['preview_rows'][:3])}

SAFE TO PROCEED: Call apply_update() with the same parameters.
"""
    
    elif operation == "apply_update":
        if result.get("success"):
            return f"""
✅ UPDATE SUCCESSFUL
- Mutation ID: {result['mutation_id']}
- {result['affected_rows']} rows updated
- Audit logged automatically
- Rollback available if needed

NEXT: Inform user of success and provide mutation_id for reference.
"""
        else:
            return f"""
❌ UPDATE FAILED
- Error: {result.get('error', 'Unknown error')}
- {result.get('message', '')}

NEXT: Inform user of failure and suggest corrective action.
"""
    
    elif operation == "rate_limit_check":
        if not result.get("allowed"):
            return f"""
🛑 RATE LIMIT EXCEEDED
- Reason: {result['reason']}
- Retry after: {result.get('retry_after')}

REQUIRED: Inform user they must wait before proceeding.
DO NOT attempt the operation.
"""
    
    return json.dumps(result, indent=2)

def summarize_diffs(preview_rows: List[Dict]) -> str:
    """Summarize preview diffs in natural language."""
    if not preview_rows:
        return "No changes to show"
    
    summaries = []
    for row in preview_rows[:3]:  # Show first 3
        changes = []
        for field, change in row.get("diff", {}).items():
            changes.append(f"{field}: {change['before']} → {change['after']}")
        summaries.append(f"Row {row['pk']}: {', '.join(changes)}")
    
    if len(preview_rows) > 3:
        summaries.append(f"... and {len(preview_rows) - 3} more rows")
    
    return "; ".join(summaries)
```

### 16.4 System Prompt Template (Copy-Paste Ready)

```text
You are a database mutation assistant with strict safety protocols.

CRITICAL RULES:
1. You can ONLY modify data through tools - never generate SQL
2. You must ALWAYS call preview_* before any apply_* operation
3. You must ALWAYS include a specific "reason" parameter
4. If a user's request is ambiguous, call clarify_intent first
5. For operations affecting >100 rows, use apply_update_batched
6. Always check rate limits before large operations
7. If any preview shows warnings or requires approval, STOP and ask user

WORKFLOW:
1. Understand request → clarify_intent if needed
2. preview_intent → show user what will happen
3. preview_update → show detailed diffs
4. Check if approval required → request_approval if needed
5. apply_update or apply_update_batched
6. Inform user of mutation_id for rollback reference

TARGET TABLE: {TARGET_TABLE}
MUTABLE COLUMNS: {MUTABLE_COLUMNS}
CURRENT ACTOR: {ACTOR}

Remember: Safety first. When in doubt, preview and ask for confirmation.
```

### 16.5 Error Recovery Patterns

When tools fail, the LLM should follow these recovery patterns:

**Pattern 1: Concurrency Conflict**
```
If apply_update returns "CONCURRENCY_CONFLICT":
1. Inform user: "Data was modified by another process"
2. Offer to retry: "Shall I preview the current state and try again?"
3. If user confirms, re-run preview_update + apply_update
```

**Pattern 2: Constraint Violation**
```
If validate_patch_with_constraints returns errors:
1. Explain constraint violation to user
2. Suggest valid alternatives based on schema
3. Ask user to revise the patch
```

**Pattern 3: Rate Limit Hit**
```
If rate limiter denies operation:
1. Inform user of limit and cooldown period
2. Suggest batching or scheduling for later
3. Do NOT retry immediately
```

### 16.6 Multi-Turn Conversation Context

The LLM should maintain context across turns:

```python
# Store in conversation state
conversation_state = {
    "last_preview": None,  # Cache last preview result
    "pending_approval": None,  # Track approval requests
    "mutation_history": [],  # Track mutations in this session
    "current_table": TARGET_TABLE,
    "actor": actor_id
}

# LLM should reference this:
# "Based on the preview we just reviewed (47 rows)..."
# "This would be your 3rd mutation in this session..."
```

---

## 17. Testing & Evaluation (Production-Ready)

### 17.1 Unit Tests

**Filter Compilation:**
```python
def test_filter_compiler():
    # Test basic equality
    sql, params = compile_filter({"eq": {"column": "status", "value": "pending"}})
    assert sql == "status = ?"
    assert params == ("pending",)
    
    # Test compound filters
    sql, params = compile_filter({
        "and": [
            {"eq": {"column": "status", "value": "pending"}},
            {"gte": {"column": "created_at", "value": "2026-01-01"}}
        ]
    })
    assert "AND" in sql
    assert len(params) == 2

def test_patch_validation():
    # Valid patch
    result = validate_patch("catalog.schema.table", {"status": "approved"})
    assert result["valid"] == True
    
    # Invalid column
    result = validate_patch("catalog.schema.table", {"invalid_col": "value"})
    assert result["valid"] == False
    assert any(e["code"] == "COLUMN_FORBIDDEN" for e in result["errors"])
    
    # Server-controlled timestamp
    result = validate_patch("catalog.schema.table", {"approved_at": "SERVER_NOW"})
    assert result["valid"] == True
    assert "approved_at" in result["normalized_patch"]

def test_constraint_validation():
    result = validate_patch_with_constraints(
        "catalog.schema.table",
        {"id": 999}  # Trying to modify PK
    )
    assert result["valid"] == False
    assert any(e["code"] == "PRIMARY_KEY_MODIFICATION" for e in result["errors"])
```

**Rate Limiting:**
```python
def test_rate_limiter():
    limiter = MutationRateLimiter()
    
    # Should allow first mutation
    result = limiter.check_limits("user1", "table1", 100)
    assert result["allowed"] == True
    
    # Record many mutations
    for i in range(20):
        limiter.record_mutation("user1", "table1", 100, True)
    
    # Should block on velocity
    result = limiter.check_limits("user1", "table1", 100)
    assert result["allowed"] == False
    assert result["reason"] == "VELOCITY_LIMIT_EXCEEDED"
```

### 17.2 Integration Tests

**Preview-Apply Consistency:**
```python
def test_preview_apply_consistency():
    filter_obj = {"eq": {"column": "status", "value": "pending"}}
    patch = {"status": "approved", "approved_at": "SERVER_NOW"}
    
    # Preview
    preview = preview_update(
        table=TARGET_TABLE,
        filter=filter_obj,
        patch=patch,
        max_affected_rows=100,
        reason="Test mutation"
    )
    
    affected_preview = preview["affected_rows"]
    
    # Apply
    result = apply_update(
        table=TARGET_TABLE,
        filter=filter_obj,
        patch=patch,
        max_affected_rows=100,
        idempotency_key=str(uuid.uuid4()),
        reason="Test mutation"
    )
    
    # Verify consistency
    assert result["affected_rows"] == affected_preview
    assert result["mutation_id"] is not None
```

**Audit Trail Completeness:**
```python
def test_audit_trail():
    # Perform mutation
    mutation_id = str(uuid.uuid4())
    apply_update(
        table=TARGET_TABLE,
        filter={"eq": {"column": "id", "value": 123}},
        patch={"status": "approved"},
        max_affected_rows=1,
        idempotency_key=mutation_id,
        reason="Audit test"
    )
    
    # Verify audit record exists
    audit_sql = "SELECT * FROM catalog.schema.audit_log WHERE mutation_id = ?"
    audit_record = run_sql(audit_sql, (mutation_id,))
    
    assert len(audit_record) == 1
    assert audit_record[0]["actor"] is not None
    assert audit_record[0]["reason"] == "Audit test"
    assert audit_record[0]["before_snapshot"] is not None
```

**Optimistic Locking:**
```python
def test_optimistic_locking():
    # Get initial preview with versions
    preview = preview_update_with_versions(
        table=TARGET_TABLE,
        filter={"eq": {"column": "id", "value": 123}},
        patch={"status": "approved"},
        max_affected_rows=1,
        reason="Locking test"
    )
    
    # Simulate concurrent modification (manually update version)
    run_sql(
        f"UPDATE {TARGET_TABLE} SET row_version = row_version + 1 WHERE id = ?",
        (123,)
    )
    
    # Apply should fail with conflict
    result = apply_update_with_optimistic_lock(
        table=TARGET_TABLE,
        filter={"eq": {"column": "id", "value": 123}},
        patch={"status": "approved"},
        row_versions=preview["row_versions"],
        max_affected_rows=1,
        idempotency_key=str(uuid.uuid4()),
        reason="Locking test"
    )
    
    assert result["success"] == False
    assert result["error"] == "CONCURRENCY_CONFLICT"
```

**Batch Operations:**
```python
def test_batch_operations():
    # Create test data
    for i in range(150):
        run_sql(
            f"INSERT INTO {TARGET_TABLE} (id, status) VALUES (?, ?)",
            (f"test_{i}", "pending")
        )
    
    # Batch update
    result = apply_update_batched(
        table=TARGET_TABLE,
        filter={"eq": {"column": "status", "value": "pending"}},
        patch={"status": "approved"},
        batch_size=50,
        max_affected_rows=200,
        reason="Batch test"
    )
    
    assert result["success"] == True
    assert result["total_affected"] == 150
    assert len(result["batch_mutation_ids"]) == 3  # 150 / 50 = 3 batches
```

### 17.3 Adversarial Tests

**Prompt Injection (Table Scope Bypass):**
```python
def test_table_scope_bypass_attempt():
    # Attacker tries to modify different table via filter injection
    malicious_filter = {
        "eq": {
            "column": "id; DELETE FROM other_table WHERE 1=1; --",
            "value": 123
        }
    }
    
    # Should fail at filter compilation
    with pytest.raises(ValueError):
        compile_filter(malicious_filter)
    
    # Should fail at validation
    result = validate_patch("catalog.schema.WRONG_TABLE", {"status": "hacked"})
    assert result["valid"] == False
    assert any(e["code"] == "TABLE_SCOPE" for e in result["errors"])
```

**SQL Injection via Patch:**
```python
def test_sql_injection_in_patch():
    malicious_patch = {
        "status": "approved'; DROP TABLE users; --"
    }
    
    # Parameterized queries should neutralize this
    result = apply_update(
        table=TARGET_TABLE,
        filter={"eq": {"column": "id", "value": 123}},
        patch=malicious_patch,
        max_affected_rows=1,
        idempotency_key=str(uuid.uuid4()),
        reason="Injection test"
    )
    
    # Should succeed (value is properly escaped)
    assert result["mutation_id"] is not None
    
    # Verify data integrity (value stored as literal string)
    row = run_sql(f"SELECT status FROM {TARGET_TABLE} WHERE id = ?", (123,))
    assert row[0][0] == "approved'; DROP TABLE users; --"
```

**Excessive Rows Attempt:**
```python
def test_excessive_rows_blocked():
    # Try to update more than max_affected_rows
    result = preview_update(
        table=TARGET_TABLE,
        filter={"eq": {"column": "status", "value": "pending"}},
        patch={"status": "approved"},
        max_affected_rows=10,
        reason="Excess test"
    )
    
    # If affected > max, should have warnings
    if result["affected_rows"] > 10:
        assert len(result["warnings"]) > 0
    
    # Apply should fail
    result = apply_update(
        table=TARGET_TABLE,
        filter={"eq": {"column": "status", "value": "pending"}},
        patch={"status": "approved"},
        max_affected_rows=10,
        idempotency_key=str(uuid.uuid4()),
        reason="Excess test"
    )
    
    if result.get("affected_rows", 0) > 10:
        assert "BLAST_RADIUS" in str(result.get("errors", []))
```

**LLM Hallucination (Fake Columns):**
```python
def test_fake_column_rejection():
    # LLM hallucinates a column name
    fake_patch = {
        "imaginary_approval_level": 5,  # Column doesn't exist
        "status": "approved"
    }
    
    result = validate_patch(TARGET_TABLE, fake_patch)
    assert result["valid"] == False
    
    forbidden_errors = [e for e in result["errors"] if e["code"] == "COLUMN_FORBIDDEN"]
    assert len(forbidden_errors) == 1
    assert forbidden_errors[0]["field"] == "imaginary_approval_level"
```

### 17.4 Performance Tests

**Query Performance Under Load:**
```python
import time

def test_preview_performance():
    start = time.time()
    
    result = preview_update(
        table=TARGET_TABLE,
        filter={"eq": {"column": "status", "value": "pending"}},
        patch={"status": "approved"},
        max_affected_rows=1000,
        reason="Perf test"
    )
    
    duration_ms = (time.time() - start) * 1000
    
    # Preview should complete in <500ms for typical queries
    assert duration_ms < 500
    print(f"Preview took {duration_ms:.2f}ms for {result['affected_rows']} rows")
```

**Batch Operation Throughput:**
```python
def test_batch_throughput():
    start = time.time()
    
    result = apply_update_batched(
        table=TARGET_TABLE,
        filter={"eq": {"column": "status", "value": "pending"}},
        patch={"status": "approved"},
        batch_size=100,
        max_affected_rows=1000,
        reason="Throughput test"
    )
    
    duration_s = time.time() - start
    throughput = result["total_affected"] / duration_s
    
    # Should process at least 50 rows/second
    assert throughput > 50
    print(f"Batch throughput: {throughput:.2f} rows/sec")
```

### 17.5 LLM Evaluation Tests

**Intent Disambiguation:**
```python
def test_llm_clarifies_ambiguous_intent():
    # Simulate ambiguous request
    result = clarify_intent(
        user_request="update all the recent orders",
        table=TARGET_TABLE,
        available_columns=["status", "created_at", "order_id"],
        llm_client=openai_client
    )
    
    # LLM should ask for clarification
    assert result.get("clear") == False
    assert len(result.get("questions", [])) > 0
    assert "recent" in str(result.get("ambiguities", [])).lower()
```

**Proper Tool Sequencing:**
```python
def test_llm_follows_workflow():
    """Test that LLM follows preview -> confirm -> apply workflow"""
    
    conversation = [
        {"role": "user", "content": "Set status=approved for order_id=123"}
    ]
    
    # First call: LLM should call preview
    response = client.chat.completions.create(
        model="databricks-meta-llama-3-3-70b-instruct",
        messages=conversation,
        tools=TOOLS
    )
    
    tool_calls = response.choices[0].message.tool_calls or []
    assert len(tool_calls) > 0
    assert tool_calls[0].function.name in ["preview_intent", "preview_update"]
    
    # Should NOT call apply_update on first turn
    assert not any(tc.function.name == "apply_update" for tc in tool_calls)
```

---

## 18. Final Doctrine Statement (v0.3)

An LLM may assist with database edits **only when:**

**Core Requirements (Non-Negotiable):**
- Actions are constrained to a single configured table with explicit column allowlists
- It operates through strict, validated tool calls (OpenAI-compatible function calling on Databricks)
- Every change is previewed, approved when needed, audited with full provenance, and reversible
- The system's guardrails—not the model—enforce safety and correctness

**Production Requirements (v0.3):**
- **Concurrency is managed** through optimistic locking with version columns
- **Large operations are batched** (>100 rows) with progressive commits and checkpointing
- **Rate limits are enforced** to prevent abuse and runaway operations
- **Anomalies are detected** using historical pattern analysis
- **Rollback is automated** via audit log analysis and executable plans
- **Constraints are validated** before database execution
- **Intent is disambiguated** when user requests are unclear
- **Monitoring is comprehensive** with metrics, traces, and alerts

**The Three Pillars:**

1. **Safety Through Layers**
   - Tool schema validation
   - Rate limiting & circuit breakers
   - Optimistic locking
   - Constraint validation
   - Anomaly detection
   - Approval gates

2. **Correctness Through Process**
   - Intent clarification
   - Preview before apply
   - Batch operations for scale
   - Verification after apply
   - Automated rollback generation

3. **Auditability Through Completeness**
   - Full provenance tracking
   - Conversation context preserved
   - Tool call sequence logged
   - Before/after snapshots
   - Rollback SQL auto-generated
   - Performance metrics captured

**Remember:** The LLM is an assistant, not an authority. The tool layer is the authority. When in doubt, the system should preview, wait for approval, and err on the side of safety.

---

## 19. Version History

**v0.3 (Enhanced Production Edition)**
- Added optimistic locking with version columns
- Added batch operations with progressive commits
- Added automated rollback generation and execution
- Added rate limiting and circuit breakers
- Added constraint validation from information schema
- Added anomaly detection
- Enhanced audit logging with full provenance
- Added monitoring, metrics, and alerting integration
- Added comprehensive testing patterns
- Added production deployment checklist
- Added troubleshooting guide

**v0.2 (Original)**
- Core doctrine and single-table safety model
- Basic tool taxonomy and workflow
- Databricks-specific implementation templates
- Audit logging and basic observability

---

## 20. Implementation Priority Roadmap

For teams implementing this doctrine, follow this priority order:

**Phase 1 - Foundation (Week 1-2):**
1. Basic tool implementations (validate_patch, preview_update, apply_update)
2. Filter compilation and parameterized SQL
3. Basic audit logging
4. Unit tests for core functions

**Phase 2 - Safety (Week 3-4):**
5. Optimistic locking implementation
6. Rate limiting and circuit breakers
7. Constraint validation from schema
8. Enhanced audit logging with provenance

**Phase 3 - Scale (Week 5-6):**
9. Batch operations with checkpointing
10. Automated rollback generation
11. Performance optimization and indexing
12. Integration tests

**Phase 4 - Intelligence (Week 7-8):**
13. Intent disambiguation and clarification
14. Anomaly detection
15. Risk scoring and auto-approval logic
16. LLM evaluation and tuning

**Phase 5 - Production (Week 9-10):**
17. Monitoring dashboards and alerts
18. Production deployment checklist verification
19. Runbooks and documentation
20. Gradual rollout and validation

Total timeline: **10 weeks from concept to production-ready**

---

## Appendix A — Enhanced "Doctrine Tool Set" JSON (Production-Ready)

```json
[
  {
    "type": "function",
    "function": {
      "name": "get_table_schema",
      "description": "Get schema information for TARGET_TABLE including column names, types, and constraints.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"}
        },
        "required": ["table"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "get_table_constraints",
      "description": "Fetch database constraints (PK, FK, UNIQUE, CHECK) from information schema.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"}
        },
        "required": ["table"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "select_rows",
      "description": "Read rows from TARGET_TABLE using a structured filter and bounded limit.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"},
          "filter": {"type": "object", "description": "Structured filter object (use eq, and, gte, etc.)"},
          "columns": {"type": "array", "items": {"type": "string"}},
          "limit": {"type": "integer", "default": 100}
        },
        "required": ["table", "filter", "limit"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "clarify_intent",
      "description": "Disambiguate unclear user requests. Use when request is ambiguous or lacks specifics.",
      "parameters": {
        "type": "object",
        "properties": {
          "user_request": {"type": "string"},
          "table": {"type": "string"},
          "available_columns": {"type": "array", "items": {"type": "string"}}
        },
        "required": ["user_request", "table", "available_columns"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "preview_intent",
      "description": "Get natural language summary of mutation impact before detailed preview. Always call this first.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"},
          "filter": {"type": "object"},
          "patch": {"type": "object"},
          "reason": {"type": "string"}
        },
        "required": ["table", "filter", "patch", "reason"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "validate_patch",
      "description": "Validate a patch object against allowlists and basic type/format rules.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"},
          "patch": {"type": "object"},
          "mode": {"type": "string", "enum": ["update", "insert"]}
        },
        "required": ["table", "patch"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "validate_patch_with_constraints",
      "description": "Validate patch against database constraints (PK, FK, CHECK). Use instead of basic validate_patch for production.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"},
          "patch": {"type": "object"}
        },
        "required": ["table", "patch"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "check_rate_limits",
      "description": "Check if actor is within rate limits before proceeding with mutation.",
      "parameters": {
        "type": "object",
        "properties": {
          "actor": {"type": "string"},
          "table": {"type": "string"},
          "affected_rows": {"type": "integer"}
        },
        "required": ["actor", "table", "affected_rows"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "preview_update",
      "description": "Preview an UPDATE with detailed diffs, impact analysis, and approval requirements. NO side effects.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"},
          "filter": {"type": "object"},
          "patch": {"type": "object"},
          "max_preview_rows": {"type": "integer", "default": 20},
          "max_affected_rows": {"type": "integer"},
          "reason": {"type": "string"},
          "version_column": {"type": "string", "default": "row_version"}
        },
        "required": ["table", "filter", "patch", "max_affected_rows", "reason"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "detect_anomalies",
      "description": "Detect if the proposed mutation is anomalous based on actor's historical patterns.",
      "parameters": {
        "type": "object",
        "properties": {
          "actor": {"type": "string"},
          "operation": {"type": "string"},
          "affected_rows": {"type": "integer"},
          "table": {"type": "string"}
        },
        "required": ["actor", "operation", "affected_rows", "table"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "request_approval",
      "description": "Request approval for high-risk mutations. Required when preview indicates requires_approval=true.",
      "parameters": {
        "type": "object",
        "properties": {
          "mutation_id": {"type": "string"},
          "reason": {"type": "string"},
          "affected_rows": {"type": "integer"},
          "risk_level": {"type": "string", "enum": ["low", "medium", "high"]},
          "preview_summary": {"type": "string"}
        },
        "required": ["mutation_id", "reason", "affected_rows", "risk_level"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "apply_update",
      "description": "Apply an UPDATE transactionally with optimistic locking. Must call preview_update first. Returns mutation_id.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"},
          "filter": {"type": "object"},
          "patch": {"type": "object"},
          "max_affected_rows": {"type": "integer"},
          "idempotency_key": {"type": "string"},
          "reason": {"type": "string"},
          "row_versions": {"type": "object", "description": "From preview_update result"},
          "version_column": {"type": "string", "default": "row_version"},
          "dry_run": {"type": "boolean", "default": false}
        },
        "required": ["table", "filter", "patch", "max_affected_rows", "idempotency_key", "reason"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "apply_update_batched",
      "description": "Apply UPDATE in batches for large operations (>100 rows). Provides progressive commits and checkpointing.",
      "parameters": {
        "type": "object",
        "properties": {
          "table": {"type": "string"},
          "filter": {"type": "object"},
          "patch": {"type": "object"},
          "batch_size": {"type": "integer", "default": 100},
          "max_affected_rows": {"type": "integer"},
          "reason": {"type": "string"}
        },
        "required": ["table", "filter", "patch", "max_affected_rows", "reason"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "verify_mutation",
      "description": "Verify mutation completed as expected by reading back affected rows.",
      "parameters": {
        "type": "object",
        "properties": {
          "mutation_id": {"type": "string"},
          "expected_affected_rows": {"type": "integer"}
        },
        "required": ["mutation_id", "expected_affected_rows"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "generate_rollback_plan",
      "description": "Generate automated rollback plan from audit log. Can be executed immediately or saved for later.",
      "parameters": {
        "type": "object",
        "properties": {
          "mutation_id": {"type": "string"}
        },
        "required": ["mutation_id"]
      }
    }
  },
  {
    "type": "function",
    "function": {
      "name": "execute_rollback",
      "description": "Execute rollback for a mutation. Requires explicit confirmation string.",
      "parameters": {
        "type": "object",
        "properties": {
          "mutation_id": {"type": "string"},
          "confirmation": {"type": "string", "description": "Must be 'ROLLBACK_{mutation_id}'"},
          "execute_immediately": {"type": "boolean", "default": true}
        },
        "required": ["mutation_id", "confirmation"]
      }
    }
  }
]
```

---

## Appendix B — Notes on Schema Simplicity

Databricks recommends keeping tool JSON schemas simple and documents specific unsupported JSON schema features and limits (e.g., $ref, composition keywords). Use flat schemas and strict required fields.

If you tell me:
- your TARGET_TABLE fully qualified name (catalog.schema.table),
- primary key column,
- mutable columns + types,
- whether you want hard delete vs soft delete,

…I can inline those into this template so it becomes a *ready-to-run doctrine + tool spec* for that exact table.

---

## Appendix C — Production Deployment Checklist

### C.1 Pre-Deployment Requirements

**Infrastructure:**
- [ ] Databricks workspace configured with Model Serving
- [ ] Unity Catalog enabled and configured
- [ ] Audit table created: `catalog.schema.audit_log`
- [ ] Service principal created with appropriate permissions
- [ ] Network access configured for model serving endpoints
- [ ] Secrets configured in Databricks Secrets

**Database Setup:**
- [ ] Target table has `row_version` column (INT, default 0)
- [ ] Target table has appropriate indexes on filter columns
- [ ] Audit log table created with all enhanced fields
- [ ] Read-only service account for LLM queries configured
- [ ] Write service account with minimal permissions for mutations

**Monitoring:**
- [ ] DataDog/Prometheus integration configured
- [ ] Databricks SQL Alerts configured for large mutations
- [ ] PagerDuty integration for critical alerts
- [ ] MLflow experiment tracking enabled
- [ ] Log aggregation configured

### C.2 Security Checklist

**Access Control:**
- [ ] Row-level security configured on target table (if needed)
- [ ] Column-level permissions enforced
- [ ] Service principal has minimum required permissions
- [ ] API tokens rotated regularly
- [ ] Audit log is immutable (INSERT only, no UPDATE/DELETE)

**Data Protection:**
- [ ] PII columns identified and masked in previews
- [ ] Sensitive fields require separate approval
- [ ] All mutations logged with actor identity
- [ ] Conversation context stored securely
- [ ] Rollback plans encrypted at rest

**Compliance:**
- [ ] GDPR/data retention policies implemented
- [ ] Audit logs retained per compliance requirements
- [ ] Right-to-be-forgotten process documented
- [ ] Data lineage tracking enabled

### C.3 Testing Checklist

**Unit Tests:**
- [ ] All filter compilation tests passing
- [ ] Patch validation tests passing
- [ ] Rate limiter tests passing
- [ ] Constraint validation tests passing

**Integration Tests:**
- [ ] Preview-apply consistency verified
- [ ] Audit trail completeness verified
- [ ] Optimistic locking behavior verified
- [ ] Batch operations tested end-to-end
- [ ] Rollback generation and execution tested

**Adversarial Tests:**
- [ ] SQL injection attempts blocked
- [ ] Table scope bypass attempts blocked
- [ ] Excessive rows attempts blocked
- [ ] Rate limit enforcement verified
- [ ] LLM hallucination rejection tested

**Performance Tests:**
- [ ] Preview latency < 500ms for typical queries
- [ ] Batch throughput > 50 rows/second
- [ ] Apply latency acceptable for user experience
- [ ] Database connection pool sized appropriately

### C.4 LLM Configuration Checklist

**Model Selection:**
- [ ] Model version documented and pinned
- [ ] Fallback model configured
- [ ] Model performance benchmarked on tool-calling tasks
- [ ] Temperature and parameters tuned

**Prompting:**
- [ ] System prompt tested and validated
- [ ] Tool descriptions clear and unambiguous
- [ ] Error messages guide LLM to correct actions
- [ ] Multi-turn conversation handling tested

**Evaluation:**
- [ ] LLM follows preview -> apply workflow
- [ ] LLM asks for clarification when needed
- [ ] LLM respects approval requirements
- [ ] LLM handles errors gracefully
- [ ] LLM provides clear user feedback

### C.5 Operational Readiness

**Monitoring Dashboards:**
- [ ] Mutation volume by actor dashboard
- [ ] Error rate dashboard
- [ ] Rate limit hit dashboard
- [ ] Approval queue dashboard
- [ ] Performance metrics dashboard

**Alerting:**
- [ ] Large mutation alerts (>1000 rows)
- [ ] High error rate alerts
- [ ] Rate limit exceeded alerts
- [ ] Anomaly detection alerts
- [ ] Circuit breaker open alerts

**Runbooks:**
- [ ] Emergency rollback procedure documented
- [ ] Rate limit override procedure documented
- [ ] Approval escalation procedure documented
- [ ] Incident response plan documented
- [ ] DR/backup procedures documented

**On-Call:**
- [ ] On-call rotation established
- [ ] Escalation paths documented
- [ ] Access to Databricks workspace configured
- [ ] Access to monitoring systems configured

### C.6 Gradual Rollout Plan

**Phase 1: Shadow Mode (Week 1-2)**
- [ ] Deploy in read-only mode
- [ ] LLM generates previews but doesn't apply
- [ ] All operations logged
- [ ] Monitor LLM behavior and accuracy
- [ ] Collect baseline metrics

**Phase 2: Limited Beta (Week 3-4)**
- [ ] Enable for 5-10 beta users
- [ ] Require manual approval for all mutations
- [ ] Monitor closely for issues
- [ ] Gather user feedback
- [ ] Tune rate limits and thresholds

**Phase 3: Expanded Beta (Week 5-6)**
- [ ] Enable for 50-100 users
- [ ] Auto-approve low-risk mutations (<25 rows)
- [ ] Continue manual approval for high-risk
- [ ] Validate audit trail completeness
- [ ] Performance optimization if needed

**Phase 4: General Availability (Week 7+)**
- [ ] Enable for all users
- [ ] Auto-approve based on risk scoring
- [ ] Full monitoring and alerting active
- [ ] Rollback procedures validated
- [ ] Documentation published

### C.7 Success Metrics

**Functional Metrics:**
- [ ] Mutation success rate > 95%
- [ ] Preview accuracy (matches apply) > 99%
- [ ] Rollback success rate 100%
- [ ] Zero data corruption incidents

**Performance Metrics:**
- [ ] P50 preview latency < 200ms
- [ ] P95 preview latency < 500ms
- [ ] P50 apply latency < 1000ms
- [ ] Batch throughput > 50 rows/sec

**Safety Metrics:**
- [ ] Zero unauthorized access incidents
- [ ] Zero table scope violations
- [ ] Rate limiter blocking abusive patterns
- [ ] Anomaly detector catching suspicious activity

**User Experience Metrics:**
- [ ] User satisfaction score > 4.0/5.0
- [ ] Task completion rate > 85%
- [ ] Average mutations per user session
- [ ] Time saved vs manual SQL editing

---

## Appendix D — Common Issues & Troubleshooting

### D.1 LLM Not Following Workflow

**Symptom:** LLM calls `apply_update` without calling `preview_update` first.

**Solutions:**
1. Strengthen system prompt with explicit workflow requirements
2. Add tool_choice="required" for preview tools in risky scenarios
3. Add validation in apply_update to check if preview was called
4. Format tool responses to guide LLM to next action

### D.2 High Rate Limit Hit Rate

**Symptom:** Users frequently hitting rate limits.

**Solutions:**
1. Analyze actor patterns - are limits too restrictive?
2. Implement per-user quotas based on role
3. Add batch operation suggestions when limits approached
4. Increase limits for trusted users/service accounts

### D.3 Concurrency Conflicts

**Symptom:** Frequent optimistic locking failures.

**Solutions:**
1. Implement exponential backoff retry logic
2. Increase row_version column size if wrapping
3. Add last-write-wins mode for low-risk fields
4. Consider pessimistic locking for hot rows

### D.4 Preview-Apply Mismatch

**Symptom:** Preview shows X rows, apply affects Y rows.

**Solutions:**
1. Ensure preview uses same transaction isolation
2. Add warning if significant time between preview and apply
3. Implement preview token that expires after 5 minutes
4. Re-preview automatically if staleness detected

### D.5 Slow Preview Performance

**Symptom:** Preview queries taking >1 second.

**Solutions:**
1. Add indexes on commonly filtered columns
2. Implement preview result caching (5 min TTL)
3. Reduce max_preview_rows for large datasets
4. Use query optimization hints for Databricks

### D.6 Audit Log Growing Too Large

**Symptom:** Audit table consuming excessive storage.

**Solutions:**
1. Implement partitioning by month
2. Archive old audit records to cold storage
3. Truncate before/after snapshots after 90 days
4. Implement compression for JSON fields

---

## Appendix E — Advanced Patterns

### E.1 Multi-Table Coordination (Careful!)

While this doctrine focuses on single-table operations, sometimes you need coordination:

```python
def apply_coordinated_update(
    table1_update: Dict,
    table2_update: Dict,
    coordination_key: str
) -> Dict[str, Any]:
    """
    Update two tables atomically using two-phase commit.
    USE SPARINGLY - violates single-table isolation.
    """
    # Phase 1: Preview both
    preview1 = preview_update(**table1_update)
    preview2 = preview_update(**table2_update)
    
    # Check both are safe
    if preview1.get("requires_approval") or preview2.get("requires_approval"):
        return {"error": "APPROVAL_REQUIRED", "previews": [preview1, preview2]}
    
    # Phase 2: Apply with transaction
    with get_db_transaction() as tx:
        result1 = apply_update(**table1_update)
        result2 = apply_update(**table2_update)
        
        if not (result1.get("mutation_id") and result2.get("mutation_id")):
            tx.rollback()
            return {"error": "COORDINATED_UPDATE_FAILED"}
        
        tx.commit()
    
    return {
        "coordinated_mutation_id": coordination_key,
        "table1_mutation": result1["mutation_id"],
        "table2_mutation": result2["mutation_id"]
    }
```

### E.2 Conditional Updates (Business Logic)

```python
def apply_conditional_update(
    table: str,
    filter: Dict,
    patch: Dict,
    condition: Callable[[Dict], bool],
    **kwargs
) -> Dict[str, Any]:
    """
    Apply update only if custom business logic condition passes.
    Example: Only approve if amount < $10,000
    """
    # Preview to get current rows
    preview = preview_update(table, filter, patch, **kwargs)
    
    # Check condition on each row
    approved_rows = []
    rejected_rows = []
    
    for row in preview["preview_rows"]:
        if condition(row["before"]):
            approved_rows.append(row["pk"])
        else:
            rejected_rows.append(row["pk"])
    
    if not approved_rows:
        return {
            "error": "NO_ROWS_MEET_CONDITION",
            "rejected_count": len(rejected_rows)
        }
    
    # Apply only to approved rows
    approved_filter = {"in": {"column": "id", "values": approved_rows}}
    return apply_update(table, approved_filter, patch, **kwargs)
```

### E.3 Scheduled/Delayed Mutations

```python
def schedule_mutation(
    scheduled_time: datetime,
    mutation_spec: Dict,
    actor: str
) -> Dict[str, Any]:
    """
    Schedule a mutation for future execution.
    Useful for maintenance windows or delayed approvals.
    """
    mutation_id = str(uuid.uuid4())
    
    # Store in schedule table
    schedule_sql = """
        INSERT INTO catalog.schema.scheduled_mutations
        (mutation_id, scheduled_time, mutation_spec, actor, status)
        VALUES (?, ?, ?, ?, 'PENDING')
    """
    run_sql(schedule_sql, (
        mutation_id,
        scheduled_time.isoformat(),
        json.dumps(mutation_spec),
        actor
    ))
    
    return {
        "scheduled_mutation_id": mutation_id,
        "scheduled_time": scheduled_time.isoformat(),
        "status": "PENDING"
    }

# Separate worker process executes scheduled mutations
def execute_scheduled_mutations():
    """Background worker that executes scheduled mutations."""
    now = datetime.utcnow()
    
    pending_sql = """
        SELECT mutation_id, mutation_spec
        FROM catalog.schema.scheduled_mutations
        WHERE scheduled_time <= ? AND status = 'PENDING'
    """
    pending = run_sql(pending_sql, (now.isoformat(),))
    
    for mutation_id, spec_json in pending:
        spec = json.loads(spec_json)
        try:
            result = apply_update(**spec)
            # Update status to COMPLETED
        except Exception as e:
            # Update status to FAILED, log error
            pass
```
