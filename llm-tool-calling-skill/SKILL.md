---
name: llm-tool-calling-safe-db-edit
description: Implement safe, auditable LLM tool-calling for database table editing on Databricks. Use when building AI agents that need to read/modify database tables, implementing tool-based database operations, ensuring safe LLM-driven data mutations, working with Databricks Agent Framework for database operations, or when you need preview-confirm-apply workflows for data changes.
license: Apache-2.0
metadata:
  author: databricks-community
  version: "0.3"
  tags: [llm, tool-calling, databricks, database, safety, audit, agent-framework, function-calling, sql, data-governance]
  databricks-version: "DBR 14.0+"
  frameworks: [mlflow, databricks-agents, openai, unity-catalog]
---

# LLM Tool-Calling for Safe Database Editing

## Overview

This skill provides a production-ready doctrine for implementing **safe, auditable LLM tool-calling** specifically for editing database tables on Databricks. It covers the complete lifecycle from tool design to deployment, with emphasis on safety, correctness, auditability, and recoverability.

**Key Innovation:** Turn LLM "intent" into safe, validated database transactions through structured tool calls—not freeform SQL.

## When to Use This Skill

Use this skill when you need to:
- **Build AI agents** that read/modify database tables safely
- **Implement tool-calling** for database operations (not freeform SQL)
- **Ensure safety** in LLM-driven data mutations
- **Create audit trails** for all database changes  
- **Prevent destructive operations** through guardrails
- **Deploy production agents** that handle sensitive data
- **Work with Databricks Agent Framework** for database access
- **Implement preview-confirm-apply workflows**
- **Handle concurrency** in multi-user editing scenarios
- **Enable rollback** for mistakes or testing

## Core Principles (Non-Negotiable)

### 1. Tool-First, Not Text-First
LLMs describe intent in text but **execute changes only via tools** with strict schemas. Never allow freeform SQL from the LLM.

### 2. No Freeform SQL From LLM
Tools accept structured parameters (filters, patch objects, column allowlists). The execution layer generates **parameterized SQL** internally.

### 3. Single-Table Isolation
All mutation tools are hard-scoped to **one table**:
- No cross-table joins in mutation paths
- No UPDATE/DELETE without safe keys or bounded filters
- No schema changes from the agent

### 4. Preview → Confirm → Apply
Every mutation workflow **must** support:
1. **Preview** - Show diff + affected rows count + impact analysis
2. **Explicit confirmation** - Policy-driven gate (user/admin/automated)
3. **Apply** - Transactional write + audit log + rollback plan

### 5. Least Privilege + Policy Enforcement
The tool layer enforces:
- Row/column permissions
- Rate limits & quotas
- Environment separation (dev/stage/prod)
- Approval gates for risky changes

### 6. Full Auditability
Every change records:
- **Who** (user_id, agent_id, session_id)
- **What** (before/after snapshots, patch, filter)
- **When** (timestamp, duration)
- **Why** (reason provided by user/agent)
- **How** (tool call parameters, approval chain)
- **Rollback plan** (automated generation)

## Key Concepts

### Tool Taxonomy

The doctrine defines **6 categories** of tools:

#### 1. Read Tools (Safe by default)
- `get_table_schema` - Fetch table structure and constraints
- `get_table_constraints` - Get database constraints (PKs, FKs, checks)
- `select_rows` - Query with bounded filters + pagination
- `get_row_by_pk` - Fetch single row by primary key

#### 2. Intent & Validation Tools (No side effects)
- `clarify_intent` - Disambiguate ambiguous requests  
- `expand_filter_from_nl` - Convert natural language to structured filters
- `validate_patch` - Validate proposed changes against schema
- `validate_patch_with_constraints` - Validate against DB constraints

#### 3. Mutation Planning Tools (No side effects)
- `preview_intent` - Natural language summary before preview
- `preview_update` - Show diffs + impact analysis + warnings
- `preview_insert` - Preview new records
- `preview_soft_delete` - Preview deletions (prefer soft-delete)
- `estimate_execution_time` - Query cost estimation

#### 4. Commit Tools (Side effects; gated)
- `apply_update` - Execute validated update with optimistic locking
- `apply_update_batched` - Progressive commits for large operations
- `apply_insert` - Insert new records
- `apply_soft_delete` - Mark as deleted (reversible)

#### 5. Governance & Safety Tools
- `check_policy` - Policy validation
- `check_rate_limits` - Prevent abuse
- `request_approval` - Human-in-the-loop approval workflow
- `list_recent_mutations` - Query audit trail
- `detect_anomalies` - ML-based anomaly detection

#### 6. Recovery & Rollback Tools
- `generate_rollback_plan` - Create undo operations (automatic)
- `execute_rollback` - Revert changes
- `verify_mutation` - Post-apply verification

### Databricks Implementation Options

**Unity Catalog Functions** (Best for read/validation/preview):
```sql
CREATE FUNCTION catalog.schema.get_table_schema()
RETURNS STRING
LANGUAGE PYTHON
AS $$ ... $$
```
- Governed and discoverable
- Version controlled
- Access controlled via UC

**Python Agent Tools** (Best for complex logic):
```python
from databricks_openai import toolkit

@toolkit.register_tool
def preview_update(filter_dict: dict, patch: dict, reason: str) -> dict:
    """Preview changes before applying."""
    # Implementation
```
- Flexible logic
- External integrations
- Custom validation

**MCP Tools** (For standardized protocol):
- Cross-platform compatibility
- Standard tool definitions

## Canonical Workflow

### Enhanced Update Flow (Production-Ready)

```
1. DISCOVER
   ├─> get_table_schema() → column definitions, types, editability
   ├─> get_table_constraints() → PKs, FKs, check constraints
   └─> select_rows(filter) → see current data

2. DISAMBIGUATE (if needed)
   ├─> clarify_intent() → "Which status? Which date range?"
   └─> expand_filter_from_nl() → convert to structured filter

3. PROPOSE
   └─> Create update intent: {filter, patch, reason}

4. VALIDATE
   ├─> validate_patch_with_constraints()
   ├─> check_rate_limits()
   └─> check_policy()

5. PREVIEW INTENT
   └─> preview_intent() → natural language summary

6. PREVIEW CHANGES
   └─> preview_update() → {
         diffs,
         warnings,
         impact_analysis,
         risk_level,
         requires_approval,
         affected_rows
       }

7. APPROVAL GATE
   ├─> if risk_level == "high" → request_approval()
   └─> wait for approval_id

8. APPLY
   ├─> if affected_rows > batch_threshold:
   │     apply_update_batched() → progressive commits
   └─> else:
         apply_update() → single transaction

9. AUDIT (automatic with apply)
   └─> write_audit_log_enhanced() → full provenance

10. VERIFY
    ├─> verify_mutation() → check integrity
    └─> detect_anomalies() → ML-based checks

11. ROLLBACK READY
    └─> generate_rollback_plan() → stored for emergency
```

### Batch Update Flow (Large Operations)

```
1. Preview determines affected_rows > threshold (e.g., 100)
2. System calculates batches (50-100 rows each)
3. Progressive apply with checkpointing:
   ├─> Batch 1 → commit → audit
   ├─> Batch 2 → commit → audit
   ├─> ... checkpoint every N batches ...
   └─> Batch N → commit → audit
4. Per-batch verification + anomaly detection
5. Auto-rollback on ANY batch failure
```

## Safety Model

### Column Allowlist & Type Safety

```python
# Configuration example
EDITABLE_COLUMNS = {
    "status": {
        "type": "string",
        "enum": ["pending", "in_progress", "done", "cancelled"],
        "required": False
    },
    "priority": {
        "type": "integer",
        "min": 1,
        "max": 5,
        "required": False
    },
    "notes": {
        "type": "string",
        "max_length": 1000,
        "required": False
    }
}

FORBIDDEN_COLUMNS = [
    "id",            # Primary key
    "created_at",    # Immutable metadata
    "created_by",    # Immutable metadata
    "version"        # Concurrency control
]
```

**Validation happens at 3 layers:**
1. Tool input schema validation
2. Business rule validation (enums, ranges)
3. Database constraint validation (FK, check, unique)

### Filter Safety

```python
# Require at least one filter
if not filter_dict or len(filter_dict) == 0:
    raise ValueError("Filter required - cannot update all rows")

# Limit affected rows
estimated_rows = count_matching_rows(filter_dict)
if estimated_rows > MAX_BATCH_SIZE:
    raise ValueError(
        f"Too many rows ({estimated_rows}). "
        "Use apply_update_batched or refine filter."
    )

# Prevent dangerous operators
FORBIDDEN_OPERATORS = ["$regex", "$where", "$expr"]
```

### Rate Limits & Blast Radius

```python
RATE_LIMITS = {
    # Tool-specific
    "preview_per_minute": 60,
    "apply_per_hour": 100,
    
    # Volume-based
    "total_rows_per_day": 10000,
    "max_single_batch": 100,
    "max_batches_per_operation": 50,
    
    # Time-based
    "mutations_per_user_per_hour": 20
}

# Circuit breaker
if failure_rate > 0.5:  # 50% failures
    CIRCUIT_BREAKER.open()
    raise ServiceUnavailableError("Too many failures, circuit open")
```

### Optimistic Locking (Concurrency Control)

```python
def apply_update_with_lock(filter_dict, patch, expected_version):
    """Update with optimistic locking."""
    current_rows = execute_select(filter_dict)
    
    for row in current_rows:
        if row["version"] != expected_version:
            raise ConcurrencyError(
                f"Row {row['id']} modified by another process. "
                f"Expected v{expected_version}, got v{row['version']}"
            )
    
    # Apply update + increment version
    patch["version"] = expected_version + 1
    patch["updated_at"] = datetime.utcnow()
    
    execute_update(filter_dict, patch)
```

### PII & Secrets Handling

```python
# Never expose in tool definitions or logs
SENSITIVE_PATTERNS = [
    r'\b\d{3}-\d{2}-\d{4}\b',  # SSN
    r'\b\d{16}\b',              # Credit card
    r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b'  # Email
]

def redact_sensitive(text):
    for pattern in SENSITIVE_PATTERNS:
        text = re.sub(pattern, '[REDACTED]', text, flags=re.IGNORECASE)
    return text

# Database credentials: NEVER in tool code
DB_CONNECTION = dbutils.secrets.get(scope="db", key="connection_string")
```

## Enhanced Audit Trail

### Audit Log Schema

```python
AUDIT_LOG_SCHEMA = {
    # Identity
    "mutation_id": "uuid",
    "timestamp": "datetime",
    "operation": "update|insert|delete|rollback",
    "table_name": "string",
    
    # Actor
    "user_id": "string",
    "agent_id": "string",
    "session_id": "string",
    "ip_address": "string",
    
    # What changed
    "filter": "json",
    "patch": "json",
    "affected_rows": "integer",
    "before_snapshot": "json[]",  # Full row snapshots
    "after_snapshot": "json[]",   # Full row snapshots
    
    # Why
    "reason": "string",           # User-provided justification
    "tool_call_id": "string",
    "conversation_id": "string",
    
    # Governance
    "approval_id": "string",      # If approval required
    "approver_id": "string",
    "policy_version": "string",
    "risk_level": "low|medium|high|critical",
    
    # Recovery
    "rollback_plan": "json",      # Auto-generated undo
    "rollback_available": "boolean",
    "parent_mutation_id": "string",  # If this is a rollback
    
    # Execution
    "execution_time_ms": "integer",
    "batch_id": "string",         # For batched operations
    "batch_index": "integer",
    "checkpoint_id": "string",
    
    # Validation
    "warnings": "json[]",
    "anomaly_score": "float",
    "verification_status": "passed|failed|skipped"
}
```

### Audit Queries

```sql
-- Who changed what when
SELECT 
    timestamp,
    user_id,
    operation,
    affected_rows,
    reason,
    risk_level
FROM audit_log
WHERE table_name = 'tasks'
    AND timestamp > '2024-01-01'
ORDER BY timestamp DESC;

-- Rollback history
SELECT 
    mutation_id,
    parent_mutation_id,
    operation,
    user_id,
    reason
FROM audit_log
WHERE operation = 'rollback'
ORDER BY timestamp DESC;

-- High-risk operations
SELECT *
FROM audit_log
WHERE risk_level IN ('high', 'critical')
    AND timestamp > CURRENT_DATE - INTERVAL 7 DAYS;
```

## Agent Prompting Doctrine

### Required System Prompt

```
SYSTEM:
You are a database management assistant with tool-calling capabilities.

CRITICAL WORKFLOW RULES:
1. ALWAYS preview before apply
2. NEVER skip validation steps
3. ALWAYS provide reason for changes
4. ASK for clarification if intent is ambiguous
5. WARN user about high-impact operations
6. RESPECT rate limits and approval gates

SAFETY RULES:
- NEVER apply without user confirmation
- NEVER modify forbidden columns (id, created_at, etc.)
- NEVER update without filters
- NEVER assume filter criteria from vague requests

WORKFLOW:
1. Understand user request
2. Query current state (select_rows)
3. Generate preview (preview_update)
4. Show preview to user with warnings
5. Wait for explicit confirmation
6. Apply changes (apply_update)
7. Confirm success and provide audit ID

ERROR HANDLING:
- If concurrency error → explain and offer to retry
- If rate limit → explain and suggest timing
- If validation fails → explain what's wrong
- If approval required → explain why and next steps

FORBIDDEN ACTIONS:
- Never apply without preview
- Never batch without warning
- Never ignore warnings
- Never bypass approval gates
```

### Handling Ambiguity

```python
# When user says "update all active users"
ambiguous_indicators = [
    "all",
    "everything",
    "everyone", 
    "recent",
    "old",
    "many"
]

if any(word in user_request.lower() for word in ambiguous_indicators):
    # Use clarify_intent tool
    clarifications = clarify_intent(
        request=user_request,
        ambiguities=[
            "Which specific criteria? (e.g., status='active', created in last 30 days?)",
            "Which columns to update?",
            "What should the new values be?"
        ]
    )
```

### Tool Response Interpretation

```python
# Preview response interpretation
if preview["risk_level"] == "high":
    agent.warn(f"""
    ⚠️ HIGH RISK OPERATION
    - {preview['affected_rows']} rows will be modified
    - This may have downstream effects
    - Approval required: {preview['requires_approval']}
    
    Warnings:
    {preview['warnings']}
    
    Are you sure you want to proceed?
    """)

# Concurrency error handling
if error.type == "ConcurrencyError":
    agent.respond("""
    This row was modified by another user while you were reviewing.
    
    Options:
    1. View current state
    2. Regenerate preview with latest data
    3. Cancel this update
    
    What would you like to do?
    """)
```

## Production Patterns

### Pattern 1: Preview-Confirm Workflow

```python
# Agent implementation
def handle_update_request(user_request):
    # Step 1: Parse intent
    intent = parse_update_intent(user_request)
    
    # Step 2: Query current state
    current = call_tool("select_rows", {"filter": intent.filter})
    
    # Step 3: Generate preview
    preview = call_tool("preview_update", {
        "filter_dict": intent.filter,
        "patch": intent.patch,
        "reason": intent.reason
    })
    
    # Step 4: Show to user
    show_preview_ui(preview)
    
    # Step 5: Wait for confirmation
    if await_user_confirmation():
        # Step 6: Apply
        result = call_tool("apply_update", {
            "mutation_id": preview["mutation_id"]
        })
        
        return f"✓ Updated {result['affected_rows']} rows. Audit ID: {result['audit_id']}"
    else:
        return "Update cancelled"
```

### Pattern 2: Batch Processing

```python
def handle_large_update(preview):
    if preview["affected_rows"] > 100:
        # Auto-recommend batching
        user_confirms_batching = ask_user(f"""
        This will affect {preview['affected_rows']} rows.
        
        Recommend batched operation:
        - Process in batches of 50
        - Checkpoint every 10 batches  
        - Auto-rollback on failure
        
        Proceed with batching? [y/n]
        """)
        
        if user_confirms_batching:
            result = call_tool("apply_update_batched", {
                "mutation_id": preview["mutation_id"],
                "batch_size": 50,
                "checkpoint_interval": 10
            })
            
            # Show progress
            for batch in result["batches"]:
                print(f"Batch {batch['index']}: {batch['status']}")
```

### Pattern 3: Approval Workflow

```python
def handle_high_risk_update(preview):
    if preview["requires_approval"]:
        # Request approval
        approval = call_tool("request_approval", {
            "mutation_id": preview["mutation_id"],
            "approvers": ["manager@company.com"],
            "timeout_hours": 24
        })
        
        notify_user(f"""
        Approval requested from manager@company.com
        
        Approval ID: {approval['approval_id']}
        Expires: {approval['expires_at']}
        
        You'll be notified when approved.
        """)
        
        # Later, when approved:
        result = call_tool("apply_update", {
            "mutation_id": preview["mutation_id"],
            "approval_id": approval["approval_id"]
        })
```

### Pattern 4: Rollback on Error

```python
def safe_apply_with_rollback(mutation_id):
    try:
        result = call_tool("apply_update", {
            "mutation_id": mutation_id
        })
        
        # Verify
        verification = call_tool("verify_mutation", {
            "mutation_id": result["mutation_id"]
        })
        
        if verification["status"] != "passed":
            # Auto-rollback
            rollback = call_tool("execute_rollback", {
                "mutation_id": result["mutation_id"]
            })
            return f"Applied but failed verification. Rolled back."
        
        return f"✓ Success. Audit ID: {result['audit_id']}"
        
    except Exception as e:
        # Auto-rollback on any error
        rollback = call_tool("execute_rollback", {
            "mutation_id": mutation_id
        })
        return f"Failed: {e}. Changes rolled back."
```

## Monitoring & Alerting

### Key Metrics

```python
# Performance metrics
METRICS = {
    "preview_latency_p95": "< 500ms",
    "apply_latency_p95": "< 2s",
    "batch_throughput": "rows/sec",
    
    # Safety metrics
    "rate_limit_hit_rate": "< 5%",
    "policy_rejection_rate": "track",
    "rollback_rate": "< 1%",
    "approval_rejection_rate": "track",
    
    # Volume metrics
    "mutations_per_hour": "track",
    "rows_affected_per_day": "track",
    "active_users": "track",
    
    # Quality metrics
    "validation_failure_rate": "< 10%",
    "concurrency_conflict_rate": "< 2%",
    "verification_failure_rate": "< 0.1%",
    "anomaly_detection_rate": "track"
}
```

### Alerts

```python
# Configure alerts
ALERTS = {
    "high_mutation_rate": {
        "condition": "mutations_per_hour > 1000",
        "severity": "warning",
        "action": "notify_ops_team"
    },
    "high_failure_rate": {
        "condition": "failed_applies / total_applies > 0.1",
        "severity": "critical",
        "action": "page_on_call"
    },
    "anomaly_detected": {
        "condition": "anomaly_score > 0.9",
        "severity": "high",
        "action": "notify_security_team"
    },
    "circuit_breaker_open": {
        "condition": "circuit_breaker.status == 'open'",
        "severity": "critical",
        "action": "disable_mutations"
    }
}
```

### Anomaly Detection

```python
# ML-based anomaly detection
def detect_anomalies(mutation_id):
    """Detect unusual patterns in mutations."""
    mutation = get_audit_record(mutation_id)
    
    # Feature extraction
    features = {
        "rows_affected": mutation["affected_rows"],
        "time_of_day": extract_hour(mutation["timestamp"]),
        "day_of_week": extract_day(mutation["timestamp"]),
        "user_mutation_rate": get_user_rate(mutation["user_id"]),
        "risk_level_encoded": encode_risk(mutation["risk_level"]),
        "columns_modified": len(mutation["patch"].keys())
    }
    
    # Score with trained model
    anomaly_score = anomaly_model.predict(features)
    
    if anomaly_score > 0.9:
        # High anomaly - alert and maybe auto-rollback
        alert_security_team(mutation, anomaly_score)
        
        if AUTO_ROLLBACK_ON_ANOMALY:
            execute_rollback(mutation_id)
    
    return {
        "anomaly_score": anomaly_score,
        "features_used": features,
        "threshold": 0.9
    }
```

## Testing Strategy

### Unit Tests

```python
def test_validate_patch():
    """Test patch validation."""
    # Valid patch
    assert validate_patch({"status": "active"}) == True
    
    # Invalid column
    with pytest.raises(ValueError, match="not in allowlist"):
        validate_patch({"id": 123})
    
    # Invalid type
    with pytest.raises(TypeError, match="expects integer"):
        validate_patch({"priority": "high"})
    
    # Invalid value (enum)
    with pytest.raises(ValueError, match="violates constraints"):
        validate_patch({"status": "invalid_status"})
```

### Integration Tests

```python
def test_preview_apply_consistency():
    """Preview and apply must match."""
    # Generate preview
    preview = preview_update(
        filter_dict={"id": 1},
        patch={"status": "done"},
        reason="Test"
    )
    
    affected_preview = preview["affected_rows"]
    
    # Apply
    result = apply_update(mutation_id=preview["mutation_id"])
    
    # Verify consistency
    assert result["affected_rows"] == affected_preview
    
    # Verify actual change
    row = get_row_by_pk(1)
    assert row["status"] == "done"
```

### Adversarial Tests

```python
def test_sql_injection_attempt():
    """Prevent SQL injection via filters."""
    malicious_filter = {
        "name": "'; DROP TABLE users; --"
    }
    
    # Should be caught by validation
    with pytest.raises(ValidationError):
        preview_update(filter=malicious_filter, patch={})

def test_excessive_update_attempt():
    """Prevent updating all rows."""
    # Empty filter
    with pytest.raises(ValueError, match="Filter required"):
        preview_update(filter={}, patch={"status": "done"})
    
    # Filter matching too many rows
    with pytest.raises(ValueError, match="Too many rows"):
        preview_update(
            filter={"created_at": {"$gt": "2020-01-01"}},
            patch={"status": "done"}
        )
```

### Performance Tests

```python
def test_batch_performance():
    """Test batched updates at scale."""
    # Create 1000 test rows
    setup_test_rows(1000)
    
    # Time batched update
    start = time.time()
    result = apply_update_batched(
        mutation_id="test_batch",
        batch_size=100
    )
    duration = time.time() - start
    
    # Should complete in reasonable time
    assert duration < 30  # 30 seconds
    assert result["completed_batches"] == 10
    assert result["status"] == "success"
```

## Common Scenarios & Solutions

### Scenario 1: User Makes Ambiguous Request

**Problem:** "Update all old tasks"

**Solution:**
```python
clarifications = clarify_intent(
    request="update all old tasks",
    ambiguities=[
        "How old? (>30 days, >90 days, specific date?)",
        "Update which fields?",
        "What should the new values be?"
    ]
)
# Agent asks user for specifics before proceeding
```

### Scenario 2: Concurrency Conflict

**Problem:** Two users edit same row simultaneously

**Solution:**
```python
# Optimistic locking catches conflict
try:
    apply_update(mutation_id=preview["id"])
except ConcurrencyError as e:
    # Offer to retry with fresh data
    agent.respond("""
    Row was modified by another user.
    Would you like to:
    1. View current state
    2. Regenerate preview
    3. Cancel
    """)
```

### Scenario 3: Large Batch Update

**Problem:** Update affects 500 rows

**Solution:**
```python
# Auto-detect and recommend batching
if preview["affected_rows"] > 100:
    recommend_batching(
        total_rows=preview["affected_rows"],
        batch_size=50,
        checkpoints=True
    )
    
    # Use apply_update_batched with progress reporting
```

### Scenario 4: Mistake Needs Rollback

**Problem:** User applied wrong update

**Solution:**
```python
# Find recent mutation
recent = list_recent_mutations(user_id="user123", limit=5)

# Show to user
show_mutation_list(recent)

# User selects one to rollback
execute_rollback(mutation_id=selected_mutation)

# Verify restoration
verify_mutation(mutation_id=rollback_result["audit_id"])
```

## Deployment Checklist

### Pre-Deployment

```
□ All tools unit tested
□ Integration tests pass (preview-apply consistency)
□ Adversarial tests pass (SQL injection, excessive updates)
□ Performance tests pass (batch operations)
□ Audit logging verified
□ Rollback tested end-to-end
□ Rate limits configured and tested
□ Policies defined and enforced
□ Approval workflows tested
□ Documentation complete
```

### Security

```
□ Column allowlist configured
□ Forbidden columns enforced
□ Filter validation implemented
□ SQL injection prevention tested
□ PII detection enabled
□ Secrets managed via dbutils.secrets
□ Row-level security enforced (if applicable)
□ Audit log retention policy set
□ Access controls via Unity Catalog
□ Network isolation configured
```

### Operational

```
□ Monitoring dashboards created
□ Alerts configured (high mutation rate, failures, anomalies)
□ Runbook documented
□ On-call rotation defined
□ Rollback procedures tested
□ Performance benchmarked
□ Capacity planning done
□ Circuit breakers configured
□ Rate limit thresholds tuned
□ Anomaly detection model trained
```

## Troubleshooting

### Issue: LLM Skips Preview

**Symptoms:** Agent calls `apply_update` directly

**Solutions:**
1. Make `apply_update` require `mutation_id` from preview
2. Strengthen system prompt enforcement
3. Add tool call dependency validation
4. Use `tool_choice: "required"` for preview step

### Issue: High Rate Limit Hits

**Symptoms:** Users frequently hit rate limits

**Solutions:**
1. Analyze usage patterns - are limits too strict?
2. Implement request queueing
3. Add user notification before limit
4. Provide batch mode for bulk operations

### Issue: Concurrency Conflicts

**Symptoms:** Frequent `ConcurrencyError` exceptions

**Solutions:**
1. Reduce preview TTL (shorter time to apply)
2. Implement lock during preview-apply window
3. Add retry logic with exponential backoff
4. Use SELECT FOR UPDATE in high-contention scenarios

### Issue: Preview-Apply Mismatch

**Symptoms:** Preview shows N rows, apply affects M rows

**Solutions:**
1. Implement row locking during preview
2. Add version checks in filters
3. Re-validate filter before apply
4. Use READ COMMITTED isolation level
5. Reduce preview TTL

### Issue: Slow Performance

**Symptoms:** `preview_update` takes >2 seconds

**Solutions:**
1. Add database indexes on filter columns
2. Optimize query plans
3. Cache schema/constraints
4. Implement query result caching
5. Use approximate row counts for large tables

## Best Practices

### DO

✅ Always preview before apply
✅ Require reason for every mutation
✅ Log complete before/after snapshots
✅ Implement rate limits from day one
✅ Use optimistic locking for concurrency
✅ Generate rollback plans automatically
✅ Validate inputs at multiple layers
✅ Implement approval gates for high-risk ops
✅ Monitor anomalies continuously
✅ Test with adversarial inputs
✅ Document all policies
✅ Version your tools

### DON'T

❌ Allow freeform SQL from LLM
❌ Skip validation steps
❌ Modify multiple tables in one tool
❌ Update without filters
❌ Assume LLM will follow workflow
❌ Store secrets in tool definitions
❌ Deploy without testing rollback
❌ Ignore concurrency control
❌ Skip audit logging
❌ Forget to set rate limits
❌ Deploy to production without approval workflows
❌ Trust preview results blindly

## Related Skills

- `databricks-ai-agents` - General agent building on Databricks
- `databricks-unity-catalog` - Data governance
- `databricks-delta-lake` - Table operations and versioning
- `prompting-doctrine` - Agent prompting best practices
- `sql-security-patterns` - SQL injection prevention

## Resources

**In This Skill:**
- `references/thesis-doctrine-llm-tool-calling_2_.md` - Complete 2800-line doctrine
- `templates/tool-implementation.py` - Production-ready code templates
- `templates/system-prompts.md` - Agent prompt templates
- `examples/complete-workflows.md` - 7 end-to-end workflow examples
- `examples/test-cases.py` - Comprehensive test suite
- `references/quick-reference.md` - One-page cheat sheet
- `scripts/tool-validator.py` - Automated validation

**External Documentation:**
- [Databricks Function Calling](https://docs.databricks.com/machine-learning/model-serving/function-calling)
- [Mosaic AI Agent Framework](https://docs.databricks.com/generative-ai/agent-framework)
- [Unity Catalog Functions](https://docs.databricks.com/sql/language-manual/sql-ref-functions)

---

**Remember:** The goal is safe, auditable database editing through structured tool calls. Safety and correctness take precedence over clever prompt engineering or shortcuts.
