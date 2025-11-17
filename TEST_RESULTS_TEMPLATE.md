# Test Results - Off-boarding Integration Removal

## Test Information

**Date**: _________________________  
**Tester**: _________________________  
**Aqua Version**: _________________________  
**Repository**: test-aqua-off-boarding  
**Repository URL**: https://github.com/Aqua-Sec-Test-2/test-aqua-off-boarding

---

## Account Details

**Account A** (Initial Integration):
- Account ID: _________________________
- Account Name: _________________________
- User: _________________________

**Account B** (Re-integration Test):
- Account ID: _________________________
- Account Name: _________________________
- User: _________________________

---

## Phase 1: Initial Integration (Account A)

### Integration Setup

**Date/Time**: _________________________

- [ ] Repository connected to Aqua Console
- [ ] Integration ID: _________________________
- [ ] Webhook created successfully
- [ ] Webhook URL: _________________________
- [ ] Webhook ID: _________________________
- [ ] Initial scan triggered
- [ ] Scan ID: _________________________
- [ ] Vulnerabilities detected: _____ CVEs

**Notes**:
```




```

---

## Phase 2: Off-boarding (Account A)

### Off-boarding Process

**Date/Time**: _________________________

**Method Used**:
- [ ] Via Aqua Console UI
- [ ] Via API call
- [ ] Via CLI tool
- [ ] Other: _________________________

**Steps Taken**:
```




```

### Verification in Aqua Console

- [ ] Repository removed from dashboard
- [ ] Integration status: _________________________
- [ ] No active scans remaining
- [ ] Integration ID no longer appears

### Verification in Repository Settings

**Webhooks Check**:
- [ ] ✅ All Aqua webhooks removed (EXPECTED)
- [ ] ❌ Aqua webhooks still present (BUG!)
  - Number of webhooks remaining: _____
  - Webhook URLs: _________________________

**Integrations Check**:
- [ ] ✅ No Aqua integrations remain
- [ ] ❌ Aqua integrations still present (BUG!)

**API Tokens/OAuth**:
- [ ] ✅ OAuth app authorization revoked
- [ ] ❌ OAuth app still authorized (BUG!)

### Test Script Results

**Command**: `./test-integration.sh`

**Output**:
```




```

**Issues Found by Script**:
- [ ] Aqua environment variables present
- [ ] Aqua git configuration present
- [ ] Aqua git hooks present
- [ ] Other: _________________________

---

## Phase 3: Re-integration Test (Account B)

### Re-integration Attempt

**Date/Time**: _________________________

**Steps Taken**:
```
1. Logged into Aqua Console with Account B
2. Navigated to Supply Chain Security → Integrations
3. Clicked "Add Integration"
4. Selected GitHub/GitLab/Bitbucket
5. Added repository: test-aqua-off-boarding
```

### Result

**Status**:
- [ ] ✅ SUCCESS - Integration completed without errors (BUG NOT PRESENT)
- [ ] ❌ FAILURE - Integration failed with errors (BUG PRESENT)

**If Successful**:
- [ ] New integration ID created: _________________________
- [ ] New webhooks created successfully
- [ ] New webhook URL: _________________________
- [ ] Scan triggered successfully
- [ ] Scan ID: _________________________
- [ ] Vulnerabilities detected: _____ CVEs
- [ ] No conflicts with previous integration

**If Failed** (Bug Reproduced):

**Error Message**:
```




```

**Error Code**: _________________________

**Error Type**:
- [ ] "Repository already integrated"
- [ ] "Webhook already exists"
- [ ] "Integration conflict"
- [ ] "Permission denied"
- [ ] Other: _________________________

**Screenshots**:
- [ ] Screenshot of error message saved
- [ ] Screenshot of webhook status saved
- [ ] Screenshot of Aqua console saved

**Webhook Status** (after failed attempt):
- Number of webhooks: _____
- Webhook URLs: _________________________
- Webhook status: _________________________

---

## Bug Analysis

### Bug Status

- [ ] ✅ Bug NOT reproduced - Off-boarding works correctly
- [ ] ❌ Bug REPRODUCED - Off-boarding does not remove all integrations

### Affected Components

(Check all that apply if bug is present)

- [ ] Webhooks not removed
- [ ] API tokens not revoked
- [ ] OAuth authorizations not removed
- [ ] Database records not deleted
- [ ] Cache not invalidated
- [ ] Integration ID still active
- [ ] Other: _________________________

### Root Cause (Initial Assessment)

```




```

---

## Backend Investigation

(Complete this section if bug is reproduced)

### Database Queries

**Orphaned Integration Records**:
```sql
SELECT * FROM integrations 
WHERE repository_id = '<repo-id>' 
    AND status = 'deleted';

Result:


```

**Orphaned Webhook Records**:
```sql
SELECT w.* FROM webhooks w
LEFT JOIN integrations i ON w.integration_id = i.id
WHERE i.status = 'deleted' OR i.id IS NULL;

Result:


```

**Orphaned API Tokens**:
```sql
SELECT t.* FROM api_tokens t
LEFT JOIN integrations i ON t.integration_id = i.id
WHERE i.status = 'deleted' OR i.id IS NULL;

Result:


```

### Backend Logs

**Off-boarding Logs**:
```




```

**Error Logs**:
```




```

**API Call Logs** (VCS provider):
```




```

### Code Review Findings

**Files Reviewed**:
- [ ] controllers/offboarding_controller.py
- [ ] services/integration_service.py
- [ ] clients/github_client.py (or gitlab/bitbucket)
- [ ] models/integration.py
- [ ] tasks/integration_tasks.py

**Issues Found**:
```




```

---

## Recommendations

### Immediate Actions

1. 


### Fix Implementation

```




```

### Additional Testing Needed

- [ ] Test with multiple integrations
- [ ] Test with different VCS providers (GitHub, GitLab, Bitbucket)
- [ ] Test with active scans during off-boarding
- [ ] Test with webhook delivery failures
- [ ] Test with network failures
- [ ] Other: _________________________

---

## Attachments

- [ ] Screenshots saved to: _________________________
- [ ] Log files saved to: _________________________
- [ ] Database query results saved to: _________________________
- [ ] Video recording (if applicable): _________________________

---

## Sign-off

**Tested by**: _________________________  
**Date**: _________________________  
**Signature**: _________________________  

**Reviewed by**: _________________________  
**Date**: _________________________  
**Signature**: _________________________  

---

## Next Steps

1. [ ] Share results with team
2. [ ] Create bug ticket: _________________________
3. [ ] Implement fix
4. [ ] Re-test after fix
5. [ ] Update documentation
6. [ ] Deploy to production

---

## Additional Notes

```




```

