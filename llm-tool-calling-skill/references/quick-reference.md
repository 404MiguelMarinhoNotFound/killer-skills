# Quick Reference: Safe Database Editing with LLMs

One-page cheat sheet for implementing safe LLM tool-calling for database operations.

---

## 🎯 Core Principles (The 6 Non-Negotiables)

1. **Tool-First** - LLM executes via structured tools, never freeform SQL
2. **Single-Table** - Each tool scoped to one table only
3. **Preview→Confirm→Apply** - Three-step workflow, always
4. **Least Privilege** - Column allowlists, rate limits, policies
5. **Full Audit** - Who/what/when/why for every change
6. **Optimistic Locking** - Handle concurrency with version columns

---

## 📋 Tool Taxonomy (Quick Lookup)

| Category | Tools | Side Effects | Gating |
|----------|-------|--------------|--------|
| **Read** | get_schema, select_rows, get_constraints | None | Open |
| **Validate** | validate_patch, clarify_intent, expand_filter | None | Open |
| **Preview** | preview_update, preview_insert, preview_delete | None | Open |
| **Commit** | apply_update, apply_insert, apply_delete | YES | Gated |
| **Govern** | check_policy, request_approval, check_rate_limits | None | Open |
| **Recover** | execute_rollback, verify_mutation | YES | Gated |

---

## ⚡ Standard Workflow (Copy-Paste)

```
1. get_table_schema() → understand structure
2. select_rows(filter) → see current data
3. preview_update(filter, patch, reason) → get mutation_id
4. [Show preview to user + wait for confirmation]
5. apply_update(mutation_id) → execute
6. [Report audit_id to user]
```

---

## 🛡️ Safety Checklist

```
□ Column allowlist configured (only editable columns)
□ Forbidden columns blocked (id, created_at, version)
□ Filter required (no UPDATE without WHERE)
□ Rate limits set (per minute, hour, day)
□ Optimistic locking enabled (version column)
□ Audit log schema defined
□ Rollback plans auto-generated
□ Approval gates configured for high-risk
□ PII detection enabled
□ SQL injection prevention tested
```

---

## 🔧 Configuration Template

```python
# Column Configuration
EDITABLE_COLUMNS = {
    "status": {"type": "string", "enum": [...]},
    "priority": {"type": "integer", "min": 1, "max": 5}
}
FORBIDDEN_COLUMNS = ["id", "created_at", "created_by", "version"]

# Limits
MAX_BATCH_SIZE = 100
PREVIEW_TTL_SECONDS = 300  # 5 min

# Rate Limits
RATE_LIMITS = {
    "preview_per_minute": 60,
    "apply_per_hour": 100,
    "total_rows_per_day": 10000
}

# Risk Thresholds
RISK_THRESHOLDS = {
    "rows_high_risk": 50,
    "rows_critical_risk": 100
}
```

---

## 📊 Audit Log Schema (Essential Fields)

```python
{
    "mutation_id": "uuid",
    "timestamp": "datetime",
    "user_id": "string",
    "operation": "update|insert|delete",
    "filter": "json",
    "patch": "json",
    "affected_rows": "int",
    "before_snapshot": "json[]",
    "after_snapshot": "json[]",
    "reason": "string",
    "rollback_plan": "json",
    "approval_id": "string",
    "risk_level": "low|medium|high",
    "execution_time_ms": "int"
}
```

---

## 🤖 System Prompt (Minimal)

```
You are a database assistant with tool-calling capabilities.

WORKFLOW:
1. ALWAYS preview before apply
2. NEVER skip validation
3. ALWAYS provide reason
4. ASK for clarification if ambiguous
5. WARN about high-impact operations

FORBIDDEN:
- Apply without preview
- Update without filters
- Modify forbidden columns (id, created_at, version)
- Bypass approval gates
```

---

## 🚨 Common Errors & Fixes

| Error | Cause | Fix |
|-------|-------|-----|
| `ConcurrencyError` | Row modified between preview/apply | Retry with fresh preview |
| `ValidationError` | Invalid column/type | Check EDITABLE_COLUMNS |
| `RateLimitError` | Too many requests | Wait or use batching |
| `ApprovalRequired` | High-risk operation | Call request_approval() |
| `FilterRequired` | Empty filter | Add at least one filter criteria |

---

## 🔄 Batching Decision Tree

```
IF affected_rows ≤ 100:
    → apply_update()

ELIF 100 < affected_rows ≤ 1000:
    → apply_update_batched(batch_size=50)

ELSE:
    → Warn user, suggest off-hours or manual approach
```

---

## 💊 Quick Fixes

### Preview-Apply Mismatch
```python
# Add version check to filter
filter_with_version = {
    **filter_dict,
    "version": expected_version
}
```

### Slow Previews
```python
# Use approximate counts
estimated_rows = spark.sql(f"SELECT COUNT(*) FROM {table} TABLESAMPLE (10 PERCENT)").first()[0] * 10
```

### Rollback Missing
```python
# Auto-generate in apply
rollback_plan = {
    "rows": [
        {"id": row["id"], "restore_values": before_values}
        for row in before_snapshot
    ]
}
```

---

## 📈 Key Metrics to Monitor

```python
# Performance
- preview_latency_p95: < 500ms
- apply_latency_p95: < 2s

# Safety
- rate_limit_hit_rate: < 5%
- rollback_rate: < 1%
- concurrency_conflict_rate: < 2%

# Volume
- mutations_per_hour: track
- rows_affected_per_day: track
```

---

## ✅ Pre-Deployment Checklist

```
CRITICAL:
□ Preview-apply consistency tested
□ Rollback tested end-to-end
□ Approval workflow functional
□ Audit logs verified
□ Rate limits configured
□ Concurrency handling tested

SECURITY:
□ SQL injection tests pass
□ Column allowlist enforced
□ PII detection enabled
□ Secrets in dbutils.secrets

OPERATIONAL:
□ Monitoring dashboard created
□ Alerts configured
□ Runbook documented
□ On-call rotation defined
```

---

## 🎓 Testing Strategy

### Unit Tests
```python
def test_validate_patch():
    assert validate_patch({"status": "done"}) == True
    with pytest.raises(ValueError):
        validate_patch({"id": 123})  # Forbidden column
```

### Integration Tests
```python
def test_preview_apply_consistency():
    preview = preview_update(filter, patch, "test")
    result = apply_update(preview["mutation_id"])
    assert result["affected_rows"] == preview["affected_rows"]
```

### Adversarial Tests
```python
def test_sql_injection():
    malicious = {"name": "'; DROP TABLE users; --"}
    with pytest.raises(ValidationError):
        preview_update(malicious, {}, "test")
```

---

## 🔗 Pattern Library

### Pattern 1: Preview-Confirm
```python
preview = preview_update(filter, patch, reason)
show_to_user(preview)
if user_confirms():
    apply_update(preview["mutation_id"])
```

### Pattern 2: Batch
```python
if preview["affected_rows"] > 100:
    apply_update_batched(
        preview["mutation_id"],
        batch_size=50,
        checkpoint_interval=10
    )
```

### Pattern 3: Approval
```python
if preview["requires_approval"]:
    approval = request_approval(preview["mutation_id"])
    wait_for_approval(approval["approval_id"])
    apply_update(preview["mutation_id"], approval["approval_id"])
```

### Pattern 4: Rollback
```python
recent = list_recent_mutations(user_id, limit=5)
show_to_user(recent)
if user_selects_rollback(mutation_id):
    execute_rollback(mutation_id)
```

---

## 🎯 Decision Matrix

### When to Use What

| Scenario | Tool Flow |
|----------|-----------|
| Simple update (<10 rows) | preview → apply |
| Large update (>100 rows) | preview → apply_batched |
| High-risk operation | preview → request_approval → apply |
| Ambiguous request | clarify_intent → preview → apply |
| Undo mistake | list_recent → execute_rollback |
| Concurrent editing | apply → catch ConcurrencyError → retry |

---

## 📚 File Structure

```
llm-tool-calling-skill/
├── SKILL.md                          # Main doctrine (compressed)
├── README.md                         # Installation & usage
├── templates/
│   ├── tool-implementation.py        # Code templates
│   └── system-prompts.md             # Agent prompts
├── examples/
│   ├── complete-workflows.md         # End-to-end examples
│   └── test-cases.py                 # Test suite
├── references/
│   ├── thesis-doctrine-*.md          # Full 2800-line doctrine
│   └── quick-reference.md            # This file
└── scripts/
    └── tool-validator.py             # Validation script
```

---

## 🚀 Getting Started (5 Minutes)

1. **Read** this quick reference
2. **Copy** configuration template → customize for your table
3. **Implement** 3 core tools: get_schema, preview_update, apply_update
4. **Add** system prompt to your agent
5. **Test** with unit + integration tests
6. **Deploy** with monitoring

---

## 💡 Pro Tips

1. **Always start with read-only tools** - Get schema, select rows
2. **Preview is your friend** - Show users what will happen
3. **Batch intelligently** - Don't batch <50 rows, always batch >100
4. **Log everything** - Audit trail is your debugging tool
5. **Rollback is cheap** - Generate plans automatically
6. **Test adversarially** - SQL injection, empty filters, forbidden columns
7. **Monitor actively** - Rate limits, conflicts, failures

---

## ⚠️ Common Mistakes to Avoid

1. ❌ Skipping preview step
2. ❌ Allowing empty filters
3. ❌ Not handling concurrency
4. ❌ Forgetting to log
5. ❌ Ignoring rate limits
6. ❌ Testing only happy paths
7. ❌ Deploying without rollback capability

---

## 🆘 Emergency Procedures

### Runaway Mutations
```bash
# Disable all mutations immediately
CIRCUIT_BREAKER.open()

# Investigate
SELECT * FROM audit_log WHERE timestamp > NOW() - INTERVAL 1 HOUR;

# Rollback if needed
execute_rollback(mutation_id)
```

### Database Lock
```bash
# Check for long-running transactions
SHOW PROCESSLIST;

# Kill if necessary
KILL <process_id>;
```

### Audit Trail Full
```bash
# Archive old logs
INSERT INTO audit_log_archive SELECT * FROM audit_log WHERE timestamp < NOW() - INTERVAL 365 DAY;
DELETE FROM audit_log WHERE timestamp < NOW() - INTERVAL 365 DAY;
```

---

## 📞 Support Resources

- **Full Doctrine**: `references/thesis-doctrine-llm-tool-calling_2_.md`
- **Code Templates**: `templates/tool-implementation.py`
- **System Prompts**: `templates/system-prompts.md`
- **Workflow Examples**: `examples/complete-workflows.md`
- **Test Suite**: `examples/test-cases.py`

---

*Keep this handy during implementation! 🚀*
