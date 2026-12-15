# LLM Tool-Calling for Safe Database Editing

A production-ready Cursor Agent Skill for implementing safe, auditable LLM tool-calling specifically for database table editing on Databricks.

---

## What This Skill Provides

This skill teaches AI coding assistants how to build **safe database editing agents** that:

✅ **Never execute freeform SQL** from LLMs
✅ **Always preview before applying** changes
✅ **Maintain complete audit trails** of all mutations
✅ **Handle concurrency** with optimistic locking
✅ **Support rollback** for mistakes
✅ **Enforce approval gates** for high-risk operations
✅ **Detect anomalies** with ML-based monitoring

**Based on:** 2,800-line production doctrine developed for Databricks implementations.

---

## Installation

### For Cursor

```bash
# Copy to project skills directory (recommended)
cp -r llm-tool-calling-skill /path/to/your/project/.cursor/skills/

# OR copy to global skills directory
cp -r llm-tool-calling-skill ~/.cursor/skills/
```

Requires Cursor Nightly:
1. Settings > Beta
2. Update channel → Nightly
3. Restart Cursor

### For Claude.ai

```bash
# Create zip file
cd llm-tool-calling-skill
zip -r ../llm-tool-calling-skill.zip .
```

Then:
1. Go to Claude.ai → Settings → Features
2. Upload `llm-tool-calling-skill.zip`
3. Enable in conversations

### For GitHub Copilot (VS Code)

```bash
# Copy to project
cp -r llm-tool-calling-skill /path/to/project/.github/skills/

# OR copy to personal
cp -r llm-tool-calling-skill ~/.copilot/skills/
```

Reload VS Code.

---

## Quick Start (15 Minutes)

### Step 1: Understand the Problem

**Bad Approach:**
```python
# DON'T: Let LLM generate freeform SQL
user_request = "Update all pending tasks"
sql = llm.generate_sql(user_request)  # ❌ Dangerous!
execute(sql)  # ❌ No preview, no audit, no rollback
```

**Good Approach (This Skill):**
```python
# DO: Structured tool calls with safety gates
preview = preview_update(
    filter={"status": "pending"},
    patch={"status": "in_progress"},
    reason="User requested bulk update"
)

# Show preview to user
print(f"Will update {preview['affected_rows']} rows")
print(f"Risk level: {preview['risk_level']}")

# User confirms
if user_confirms():
    result = apply_update(mutation_id=preview['mutation_id'])
    print(f"✓ Success! Audit ID: {result['audit_id']}")
```

### Step 2: Choose Your Implementation

Ask your AI assistant:

```
"Using the llm-tool-calling-safe-db-edit skill, help me implement 
safe database editing tools for the 'tasks' table."
```

The AI will:
1. Load the skill automatically
2. Guide you through tool implementation
3. Generate code templates
4. Set up safety configurations
5. Create test cases

### Step 3: Implement Core Tools

Three essential tools to start:

```python
# 1. Read Tool
@toolkit.register_tool
def get_table_schema(table_name: str) -> dict:
    """Get table schema and constraints."""
    # Returns: columns, types, editable_columns, constraints

# 2. Preview Tool
@toolkit.register_tool
def preview_update(filter_dict: dict, patch: dict, reason: str) -> dict:
    """Preview changes before applying."""
    # Returns: mutation_id, affected_rows, diffs, warnings, risk_level

# 3. Apply Tool
@toolkit.register_tool
def apply_update(mutation_id: str, approval_id: str = None) -> dict:
    """Apply previewed changes."""
    # Returns: audit_id, affected_rows, rollback_available
```

Full templates in `templates/tool-implementation.py`

### Step 4: Configure Safety

```python
# Define what can be edited
EDITABLE_COLUMNS = {
    "status": {"type": "string", "enum": ["pending", "done"]},
    "priority": {"type": "integer", "min": 1, "max": 5}
}

# Define what cannot be edited
FORBIDDEN_COLUMNS = ["id", "created_at", "version"]

# Set limits
RATE_LIMITS = {
    "preview_per_minute": 60,
    "apply_per_hour": 100
}
```

### Step 5: Test & Deploy

```python
# Unit test
def test_validate_patch():
    assert validate_patch({"status": "done"}) == True
    with pytest.raises(ValueError):
        validate_patch({"id": 123})  # Forbidden

# Integration test
def test_preview_apply_consistency():
    preview = preview_update(filter, patch, "test")
    result = apply_update(preview["mutation_id"])
    assert result["affected_rows"] == preview["affected_rows"]
```

---

## Skill Contents

```
llm-tool-calling-skill/
├── SKILL.md                           # Main doctrine (20,000 tokens)
│   ├── Core principles
│   ├── Tool taxonomy (6 categories)
│   ├── Workflows
│   ├── Safety model
│   ├── Audit trail
│   ├── Agent prompting
│   ├── Production patterns
│   ├── Testing strategy
│   └── Troubleshooting
│
├── templates/
│   ├── tool-implementation.py         # Production code templates
│   │   ├── UC Function templates
│   │   ├── Python tool templates
│   │   ├── Preview/Apply logic
│   │   ├── Batch operations
│   │   ├── Rollback tools
│   │   └── Configuration examples
│   │
│   └── system-prompts.md              # Agent prompt templates
│       ├── Base system prompt
│       ├── Stricter variant (high-security)
│       ├── Permissive variant (dev/test)
│       ├── Batch specialist
│       └── Rollback specialist
│
├── examples/
│   ├── complete-workflows.md          # 7 end-to-end workflows
│   │   ├── Simple status update
│   │   ├── Conditional update with clarification
│   │   ├── Batch processing
│   │   ├── Approval workflow
│   │   ├── Rollback after mistake
│   │   ├── Concurrency handling
│   │   └── Anomaly detection
│   │
│   └── test-cases.py                  # Comprehensive test suite
│       ├── Unit tests
│       ├── Integration tests
│       ├── Adversarial tests
│       └── Performance tests
│
├── references/
│   ├── thesis-doctrine-llm-tool-calling_2_.md  # Full 2800-line doctrine
│   └── quick-reference.md              # One-page cheat sheet
│
└── scripts/
    └── tool-validator.py               # Validation script
```

---

## Use Cases

### For Platform Engineers

**Problem:** Need to let data team modify tables via AI assistant safely

**Solution:**
```
"Using llm-tool-calling-safe-db-edit, create tools for the 
'customer_segments' table with approval gates for >50 row updates."
```

AI builds:
- Column allowlist enforcement
- Preview-confirm workflow
- Approval integration
- Complete audit trail

### For MLOps Teams

**Problem:** AI agents need to update experiment tracking tables

**Solution:**
```
"Implement safe mutation tools for the 'ml_experiments' table 
with optimistic locking for concurrent updates."
```

AI implements:
- Version-based concurrency control
- Batch operations for large sweeps
- Rollback for failed experiments

### For Data Governance Teams

**Problem:** Need complete audit trail of all AI-driven data changes

**Solution:**
```
"Set up comprehensive audit logging with before/after snapshots 
and automatic rollback plan generation."
```

AI configures:
- Enhanced audit schema
- Snapshot capture
- Rollback plan generation
- Anomaly detection

### For Security Teams

**Problem:** Prevent destructive AI operations on production data

**Solution:**
```
"Configure maximum safety: all mutations require approval, 
no operations >10 rows, complete PII redaction."
```

AI implements:
- Approval-first workflow
- Row limits
- PII detection & redaction
- Rate limiting

---

## Key Features

### 1. Tool-First Architecture

```python
# LLM calls structured tools
preview = agent.call_tool("preview_update", {
    "filter": {"status": "pending"},
    "patch": {"status": "done"},
    "reason": "Bulk completion"
})

# NOT freeform SQL
sql = "UPDATE tasks SET status='done' WHERE status='pending'"  # ❌
```

### 2. Preview-Confirm-Apply

```
User: "Mark all pending tasks as done"

Agent: [Calls preview_update]
       Shows: "Will update 23 rows: pending → done"
       Asks: "Proceed? [yes/no]"

User: "yes"

Agent: [Calls apply_update]
       Reports: "✓ Updated 23 rows. Audit ID: aud_xyz"
```

### 3. Complete Audit Trail

```json
{
  "mutation_id": "mut_abc123",
  "timestamp": "2024-01-30T10:00:00Z",
  "user_id": "user_123",
  "operation": "update",
  "filter": {"status": "pending"},
  "patch": {"status": "done"},
  "affected_rows": 23,
  "before_snapshot": [...],
  "after_snapshot": [...],
  "reason": "Bulk completion",
  "rollback_plan": {...},
  "audit_id": "aud_xyz"
}
```

### 4. Optimistic Locking

```python
# Detects concurrent modifications
try:
    apply_update(mutation_id)
except ConcurrencyError:
    # Row changed between preview and apply
    # Offer to regenerate preview
```

### 5. Batch Operations

```python
# Automatically batch large operations
if preview["affected_rows"] > 100:
    apply_update_batched(
        mutation_id,
        batch_size=50,
        checkpoint_interval=10  # Checkpoint every 10 batches
    )
```

### 6. Approval Gates

```python
# High-risk operations require approval
if preview["risk_level"] == "high":
    approval = request_approval(
        mutation_id,
        approvers=["manager@company.com"],
        timeout_hours=24
    )
```

### 7. Rollback Support

```python
# Easy undo
recent = list_recent_mutations(user_id, limit=5)
execute_rollback(recent[0]["mutation_id"])
```

---

## Safety Model

### Multi-Layer Validation

```
┌─────────────────────┐
│ 1. Schema Validation│ ← Type checking, required fields
├─────────────────────┤
│ 2. Business Rules   │ ← Enums, ranges, custom logic
├─────────────────────┤
│ 3. DB Constraints   │ ← PKs, FKs, check constraints
├─────────────────────┤
│ 4. Policy Check     │ ← Rate limits, approval gates
├─────────────────────┤
│ 5. Concurrency      │ ← Version checks
└─────────────────────┘
```

### Column Control

```python
# Allowlist approach
EDITABLE = ["status", "priority", "notes"]
FORBIDDEN = ["id", "created_at", "version"]

# Every tool checks:
if column in FORBIDDEN:
    raise ValueError(f"Cannot edit {column}")
```

### Filter Safety

```python
# Require filters
if not filter_dict:
    raise ValueError("Cannot update all rows")

# Limit blast radius
if estimated_rows > 100:
    raise ValueError("Too many rows, use batching")
```

---

## Production Deployment

### Pre-Deployment Checklist

**Critical:**
- [ ] All tools unit tested
- [ ] Preview-apply consistency verified
- [ ] Rollback tested end-to-end
- [ ] Approval workflow functional
- [ ] Audit logs verified
- [ ] Rate limits configured
- [ ] Concurrency handling tested

**Security:**
- [ ] SQL injection tests pass
- [ ] Column allowlist enforced
- [ ] PII detection enabled
- [ ] Secrets in secure storage
- [ ] Row-level security (if applicable)

**Operational:**
- [ ] Monitoring dashboard created
- [ ] Alerts configured
- [ ] Runbook documented
- [ ] On-call rotation defined
- [ ] Capacity planning done

### Monitoring

```python
# Key metrics to track
METRICS = {
    # Performance
    "preview_latency_p95": "< 500ms",
    "apply_latency_p95": "< 2s",
    
    # Safety
    "rate_limit_hit_rate": "< 5%",
    "rollback_rate": "< 1%",
    "concurrency_conflict_rate": "< 2%",
    
    # Volume
    "mutations_per_hour": "track",
    "rows_affected_per_day": "track"
}
```

### Alerts

```python
# Critical alerts
if mutations_per_hour > 1000:
    alert_ops_team("High mutation rate")

if failure_rate > 0.1:
    page_oncall("High failure rate")

if anomaly_score > 0.9:
    alert_security("Anomalous activity detected")
```

---

## Advanced Patterns

### Pattern 1: Multi-Stage Approval

```python
# Different approval levels based on risk
if preview["risk_level"] == "medium":
    approval = request_approval(["team_lead@company.com"])
elif preview["risk_level"] == "high":
    approval = request_approval(["manager@company.com"])
elif preview["risk_level"] == "critical":
    approval = request_approval([
        "manager@company.com",
        "security@company.com"
    ])  # Dual approval
```

### Pattern 2: Scheduled Mutations

```python
# Schedule for off-hours
if preview["affected_rows"] > 500:
    schedule_mutation(
        mutation_id,
        scheduled_time="2024-01-31T02:00:00Z",  # 2 AM
        notify_on_completion=True
    )
```

### Pattern 3: Conditional Logic

```python
# Business logic in tools
def preview_update_with_logic(filter_dict, patch, reason):
    rows = select_rows(filter_dict)
    
    for row in rows:
        # Conditional updates
        if row["status"] == "final":
            raise ValueError("Cannot modify final records")
        
        if row["amount"] > 10000 and "amount" in patch:
            # High-value changes need extra approval
            patch["requires_dual_approval"] = True
    
    return preview_update(filter_dict, patch, reason)
```

---

## Troubleshooting

### Issue: Agent Skips Preview

**Symptom:** Calls `apply_update` directly without `preview_update`

**Fix:**
1. Make `apply_update` require `mutation_id` from preview
2. Strengthen system prompt: "ALWAYS preview before apply"
3. Add tool dependency validation

### Issue: High Concurrency Conflicts

**Symptom:** Frequent `ConcurrencyError`

**Fix:**
1. Reduce preview TTL (300s → 60s)
2. Implement row locking during preview
3. Add retry logic with backoff

### Issue: Slow Performance

**Symptom:** Preview takes >2 seconds

**Fix:**
1. Add database indexes on filter columns
2. Use approximate counts for large tables
3. Cache schema/constraints
4. Optimize query plans

---

## FAQ

**Q: Does this work with any database?**
A: Primarily designed for Databricks/Spark, but patterns apply to any SQL database.

**Q: Can I use this for multiple tables?**
A: Yes, but create separate tool sets per table for isolation.

**Q: What if I don't use Databricks?**
A: Core patterns (preview-confirm-apply, audit trail) are universal. Adapt tool implementations for your platform.

**Q: How do I handle complex multi-table operations?**
A: See `references/thesis-doctrine-*.md` Appendix E for multi-table coordination patterns.

**Q: What about DELETE operations?**
A: Doctrine recommends soft-delete (set `deleted=true`) over hard DELETE for recoverability.

**Q: Can users undo their own changes?**
A: Yes, `execute_rollback` is available to all users (or can be gated by policy).

---

## Learning Path

### Beginner (Day 1)
1. Read `references/quick-reference.md` (10 min)
2. Understand core principles (15 min)
3. Try example workflow in `examples/` (30 min)

### Intermediate (Week 1)
1. Implement 3 core tools (4 hours)
2. Add safety configuration (2 hours)
3. Write unit tests (2 hours)
4. Test preview-apply workflow (2 hours)

### Advanced (Month 1)
1. Add batch operations
2. Implement approval gates
3. Set up monitoring
4. Deploy to production
5. Tune based on metrics

---

## Contributing

Found an improvement? Issues or edge cases?

1. Test your enhancement
2. Document in appropriate section
3. Add test cases
4. Update this README

---

## License

Apache 2.0 - Use freely, including commercially.

---

## Support Resources

**In This Skill:**
- `SKILL.md` - Complete doctrine (20K tokens)
- `templates/` - Code & prompt templates
- `examples/` - Complete workflows
- `references/quick-reference.md` - Cheat sheet
- `references/thesis-doctrine-*.md` - Full 2800-line source

**External:**
- [Databricks Agent Framework](https://docs.databricks.com/generative-ai/agent-framework)
- [Unity Catalog Functions](https://docs.databricks.com/sql/language-manual/sql-ref-functions)
- [MLflow Model Serving](https://docs.databricks.com/machine-learning/model-serving)

---

## Version History

- **v0.3** (Current) - Enhanced production edition
  - Optimistic locking
  - Batch operations
  - Anomaly detection
  - Advanced audit trail
  
- **v0.2** - Initial production release
  - Core tool taxonomy
  - Preview-confirm-apply
  - Basic audit trail

---

**🚀 Ready to build safe database editing agents? Start with `references/quick-reference.md`!**
