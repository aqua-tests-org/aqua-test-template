# Backend Investigation Guide - Off-boarding Integration Removal Bug

## Overview

This guide is for Aqua backend developers investigating why integrations are not properly removed during the off-boarding process.

---

## Potential Root Causes

### 1. Database Cleanup Issues

#### Areas to Investigate:

**Missing Cascade Deletions:**
```sql
-- Check if foreign key constraints have ON DELETE CASCADE
SELECT 
    tc.table_name, 
    tc.constraint_name,
    rc.delete_rule
FROM information_schema.table_constraints tc
JOIN information_schema.referential_constraints rc 
    ON tc.constraint_name = rc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY'
    AND tc.table_name IN ('integrations', 'webhooks', 'scans', 'repositories');
```

**Orphaned Records Check:**
```sql
-- Find integrations marked as deleted but still active
SELECT * FROM integrations 
WHERE status IN ('deleted', 'offboarded') 
    AND deleted_at IS NOT NULL 
    AND (
        webhook_id IS NOT NULL 
        OR api_token_id IS NOT NULL
    );

-- Find webhooks that should have been removed
SELECT w.* 
FROM webhooks w
LEFT JOIN integrations i ON w.integration_id = i.id
WHERE i.status = 'deleted' OR i.id IS NULL;

-- Find dangling API tokens
SELECT t.*
FROM api_tokens t
LEFT JOIN integrations i ON t.integration_id = i.id
WHERE i.status = 'deleted' OR i.id IS NULL;
```

**Soft Delete vs Hard Delete:**
- Are we using soft deletes (marking records as deleted)?
- If so, are queries properly filtering deleted records?
- Should we use hard deletes for off-boarding?

---

### 2. External API Cleanup Failures

#### VCS Provider Webhook Removal

**GitHub API:**
```python
# Example: Check if webhook deletion is implemented
def offboard_github_integration(repo_id, integration_id):
    # Get integration details
    integration = db.get_integration(integration_id)
    webhook_id = integration.github_webhook_id
    
    # THIS MUST BE CALLED:
    github_client.delete_webhook(
        repo_id=integration.repo_id,
        webhook_id=webhook_id
    )
    
    # Are we handling errors properly?
    # What if GitHub API is down?
    # What if the webhook was already deleted manually?
```

**Potential Issues:**
- API call to remove webhook is not being made
- API call fails but error is not handled
- Webhook ID is incorrect or missing
- OAuth token has insufficient permissions
- Network timeout or API rate limiting

**Investigation Commands:**
```bash
# Check Aqua backend logs for webhook deletion attempts
grep -i "delete.*webhook" /var/log/aqua/backend.log

# Check for API errors during off-boarding
grep -i "offboard.*error" /var/log/aqua/backend.log
grep -i "webhook.*fail" /var/log/aqua/backend.log

# Check for GitHub API rate limit issues
grep -i "rate limit" /var/log/aqua/backend.log
```

#### OAuth Token Revocation

**Are we revoking OAuth tokens?**
```python
# Example: OAuth token revocation
def revoke_oauth_token(integration_id):
    integration = db.get_integration(integration_id)
    
    # For GitHub:
    github_client.revoke_installation_token(
        installation_id=integration.github_installation_id
    )
    
    # For GitLab:
    gitlab_client.revoke_oauth_token(
        token=integration.gitlab_oauth_token
    )
```

---

### 3. Transaction and Rollback Issues

**Problem:** If off-boarding involves multiple steps and one fails, is there proper cleanup?

```python
# Example: Off-boarding transaction
def offboard_integration(integration_id):
    try:
        with database.transaction():
            # Step 1: Mark integration as deleted
            db.update_integration_status(integration_id, 'deleted')
            
            # Step 2: Remove webhook from VCS provider
            remove_webhook_from_github(integration_id)  # Could fail!
            
            # Step 3: Revoke API tokens
            revoke_tokens(integration_id)  # Could fail!
            
            # Step 4: Delete database records
            db.delete_integration_records(integration_id)
            
    except Exception as e:
        # Is rollback happening properly?
        # Are we leaving the integration in a half-deleted state?
        log.error(f"Off-boarding failed: {e}")
        # Should we retry? Mark for manual cleanup?
```

**Investigation Questions:**
- Is off-boarding wrapped in a transaction?
- What happens if the VCS API call fails mid-transaction?
- Are external API calls inside or outside the transaction?
- Is there a retry mechanism for failed off-boarding?

---

### 4. Async Processing Issues

**Problem:** If off-boarding is done asynchronously, is it completing?

```python
# Example: Async off-boarding
@celery.task
def offboard_integration_task(integration_id):
    # Is this task completing successfully?
    # Is it being retried on failure?
    # Are errors being logged?
    pass
```

**Investigation:**
```bash
# Check Celery/async task logs
celery -A aqua_backend inspect active
celery -A aqua_backend inspect reserved

# Check for failed tasks
celery -A aqua_backend inspect failed

# Check if off-boarding tasks are stuck
SELECT * FROM celery_taskmeta 
WHERE task_name LIKE '%offboard%' 
    AND status IN ('PENDING', 'RETRY');
```

---

### 5. Race Conditions

**Problem:** Could there be a race condition between off-boarding and active scans/webhooks?

**Scenario:**
1. User initiates off-boarding at 10:00:00
2. Webhook event arrives at 10:00:01
3. Webhook creates new scan at 10:00:02
4. Off-boarding completes at 10:00:03
5. New scan record prevents re-integration

**Investigation:**
- Are active scans cancelled before off-boarding?
- Are webhooks disabled before cleanup begins?
- Is there a grace period after disabling before deletion?

---

### 6. Cache Invalidation

**Problem:** Cached data might prevent clean re-integration

```python
# Are we invalidating caches?
def offboard_integration(integration_id):
    # Delete from database
    db.delete_integration(integration_id)
    
    # MUST invalidate caches:
    cache.delete(f"integration:{integration_id}")
    cache.delete(f"repo:{repo_id}:integrations")
    cache.delete(f"account:{account_id}:integrations")
    
    # Are we invalidating ALL relevant cache keys?
```

**Investigation:**
```bash
# Check Redis cache for stale integration data
redis-cli KEYS "*integration*" | grep "<repo-id>"
redis-cli KEYS "*webhook*" | grep "<repo-id>"
```

---

## Debugging Checklist

### Before Testing:

- [ ] Enable debug logging for off-boarding process
- [ ] Set up monitoring for VCS API calls
- [ ] Prepare database queries to check for orphaned records
- [ ] Review off-boarding code path

### During Test:

- [ ] Tail backend logs during off-boarding
- [ ] Monitor database queries in real-time
- [ ] Check VCS webhook settings before and after
- [ ] Verify async tasks complete successfully

### After Test:

- [ ] Run orphaned records queries
- [ ] Check cache for stale data
- [ ] Attempt re-integration and capture full error stack
- [ ] Review all logs for errors or warnings

---

## Recommended Code Areas to Review

### 1. Off-boarding Controller/Endpoint
```
Location: backend/controllers/offboarding_controller.py (or similar)
Look for: POST /api/offboard or DELETE /api/integrations/:id
```

### 2. Integration Service
```
Location: backend/services/integration_service.py
Methods: 
  - delete_integration()
  - remove_integration_webhooks()
  - cleanup_integration_data()
```

### 3. VCS Provider Clients
```
Location: backend/clients/github_client.py
          backend/clients/gitlab_client.py
Methods:
  - delete_webhook()
  - revoke_token()
```

### 4. Database Models
```
Location: backend/models/integration.py
          backend/models/webhook.py
Check:
  - Foreign key relationships
  - Cascade delete rules
  - Soft delete implementation
```

### 5. Async Tasks
```
Location: backend/tasks/integration_tasks.py
Check:
  - offboard_integration_task()
  - cleanup_orphaned_integrations_task()
```

---

## Fix Implementation Checklist

Once you identify the root cause, ensure the fix includes:

- [ ] Proper webhook deletion from VCS provider
- [ ] API token/OAuth revocation
- [ ] Database cascade deletions or explicit cleanup
- [ ] Transaction handling with proper rollback
- [ ] Retry logic for external API failures
- [ ] Cache invalidation
- [ ] Idempotent off-boarding (can be run multiple times safely)
- [ ] Comprehensive error logging
- [ ] Integration tests covering off-boarding flow
- [ ] Documentation update

---

## Test Data for Investigation

Use this repository for testing:
- **Repository**: test-aqua-off-boarding
- **Contains**: Vulnerable dependencies that will trigger scans
- **Purpose**: Verify complete integration removal

---

## Useful SQL Queries

### Find All Integrations for a Repository
```sql
SELECT 
    i.id,
    i.repository_id,
    i.account_id,
    i.status,
    i.created_at,
    i.deleted_at,
    w.id as webhook_id,
    w.external_id as webhook_external_id,
    t.id as token_id
FROM integrations i
LEFT JOIN webhooks w ON i.id = w.integration_id
LEFT JOIN api_tokens t ON i.id = t.integration_id
WHERE i.repository_id = '<repo-id>';
```

### Find Integrations That Should Be Deleted
```sql
SELECT * FROM integrations
WHERE status = 'deleted'
    AND deleted_at < NOW() - INTERVAL '1 hour'
    AND (
        EXISTS (SELECT 1 FROM webhooks WHERE integration_id = integrations.id)
        OR EXISTS (SELECT 1 FROM api_tokens WHERE integration_id = integrations.id)
    );
```

### Clean Up Orphaned Records (DANGEROUS - Review First!)
```sql
BEGIN;

-- Delete orphaned webhooks
DELETE FROM webhooks 
WHERE integration_id IN (
    SELECT id FROM integrations WHERE status = 'deleted'
);

-- Delete orphaned API tokens
DELETE FROM api_tokens
WHERE integration_id IN (
    SELECT id FROM integrations WHERE status = 'deleted'
);

-- Review the changes before committing
ROLLBACK; -- or COMMIT if you're sure
```

---

## Next Steps

1. Review this investigation guide
2. Follow the test procedure in OFFBOARDING_TEST_GUIDE.md
3. Reproduce the bug
4. Use this guide to investigate the backend code
5. Implement the fix with proper testing
6. Verify fix with re-integration test

---

## Contact

For questions about this investigation guide or the test repository:
- Repository: test-aqua-off-boarding
- Bug: Off-boarding does not remove all integrations
- Tester: [Your Name]

