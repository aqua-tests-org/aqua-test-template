# Off-boarding Test Checklist

## Quick Checklist for Testing Integration Removal Bug

### Before Off-boarding (Account A)
- [ ] Repository integrated in Aqua Console
- [ ] Webhooks visible in repo settings
- [ ] Initial scan completed
- [ ] Document webhook URLs and integration IDs

### After Off-boarding (Account A)
- [ ] Repository removed from Aqua Console
- [ ] **CRITICAL**: Webhooks removed from repo settings
- [ ] **CRITICAL**: Integrations removed from repo settings
- [ ] API tokens revoked
- [ ] No orphaned data in Aqua database

### Re-integration Test (Account B)
- [ ] **SUCCESS**: Repository adds without errors
- [ ] **SUCCESS**: New webhooks created cleanly
- [ ] **SUCCESS**: Scans run successfully
- [ ] **FAIL**: "Already exists" error → BUG REPRODUCED
- [ ] **FAIL**: Webhook conflicts → BUG REPRODUCED
- [ ] **FAIL**: Scan failures → BUG REPRODUCED

### Evidence Collection (if bug found)
- [ ] Screenshots of errors
- [ ] Webhook/API logs
- [ ] Database query results showing orphaned records
- [ ] Steps to reproduce documented

---

## Bug Status
- [ ] Not Started
- [ ] In Progress
- [ ] Bug Reproduced
- [ ] Bug Not Reproduced
- [ ] Fix Verified

**Date**: _______________  
**Tester**: _______________  
**Notes**: _______________

