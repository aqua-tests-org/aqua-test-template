# Aqua Off-boarding Integration Removal Test Guide

## Bug Description
**Issue**: When a customer/user off-boards from Aqua, all integrations are not being properly removed. This prevents the same repository from being added to another user/account.

**Expected Behavior**: When off-boarding, ALL integrations (webhooks, API connections, SCM integrations, etc.) should be completely removed, allowing the repository to be cleanly added to another account.

## Test Scenario

This repository is specifically set up to test the off-boarding procedure for Aqua's Supply Chain Security integrations.

---

## Pre-Test Setup

### 1. Prepare Two Aqua Accounts/Users
- **Account A** (Primary Test Account): Will be used for initial integration
- **Account B** (Secondary Test Account): Will be used to verify clean removal

### 2. Repository Preparation
This repository is ready to use with:
- Backend with vulnerable Node.js dependencies
- Frontend with vulnerable React dependencies
- Multiple package managers (npm/yarn) for comprehensive testing

---

## Testing Procedure

### Phase 1: Initial Integration (Account A)

#### Step 1.1: Connect Repository to Aqua Console
1. Log in to Aqua Console with **Account A**
2. Navigate to **Supply Chain Security** → **Integrations**
3. Click **Add Integration** → **GitHub/GitLab/Bitbucket** (depending on your VCS)
4. Authorize Aqua to access this repository:
   - Repository: `test-aqua-off-boarding`
   - Owner: `<your-username>`

#### Step 1.2: Verify Integration Setup
Check that the following are properly configured:
- [ ] Repository appears in Aqua console
- [ ] Webhooks are created in repository settings
- [ ] Initial scan is triggered and completed
- [ ] Vulnerabilities are detected (should show multiple CVEs)
- [ ] Supply chain policies are applied

#### Step 1.3: Document Integration Details
Before off-boarding, record the following:

```bash
# GitHub Webhook URLs (check repository Settings → Webhooks)
Webhook URL: _______________________________
Webhook Secret: _____________________________
Events: [ ] Push, [ ] Pull Request, [ ] Other: _______

# API Tokens/Integrations (check repository Settings → Integrations)
Integration Type: ___________________________
Status: _____________________________________

# Aqua Console Integration ID
Integration ID: _____________________________
Repository ID: ______________________________
```

---

### Phase 2: Off-boarding Process (Account A)

#### Step 2.1: Initiate Off-boarding
1. In Aqua Console, navigate to **Account Settings** → **Off-boarding**
2. Select the integration/repository to remove
3. Click **Off-board** or **Remove Integration**
4. Confirm the off-boarding action

#### Step 2.2: Verify Removal in Aqua Console
- [ ] Repository no longer appears in Supply Chain Security dashboard
- [ ] Integration status shows as "Removed" or is gone
- [ ] No active scans are running for this repository
- [ ] Historical scan data is archived (or removed per policy)

#### Step 2.3: Verify Removal in Repository Settings
**CRITICAL CHECK** - Go to your VCS repository settings and verify:

**GitHub:**
- [ ] Go to Repository → Settings → Webhooks
- [ ] Aqua webhooks are **completely removed**
- [ ] No Aqua-related webhook URLs remain
- [ ] Go to Repository → Settings → Integrations & services
- [ ] No Aqua integrations remain

**GitLab:**
- [ ] Go to Project → Settings → Webhooks
- [ ] Aqua webhooks are removed
- [ ] Go to Project → Settings → Integrations
- [ ] No Aqua integrations remain

**Bitbucket:**
- [ ] Go to Repository → Settings → Webhooks
- [ ] Aqua webhooks are removed

#### Step 2.4: Verify API Token Revocation
- [ ] Any API tokens created for this integration are revoked
- [ ] OAuth app authorizations are removed
- [ ] SSH keys (if used) are removed

---

### Phase 3: Re-integration Test (Account B)

#### Step 3.1: Attempt to Add Repository to Account B
1. Log in to Aqua Console with **Account B**
2. Navigate to **Supply Chain Security** → **Integrations**
3. Click **Add Integration**
4. Try to add the same repository (`test-aqua-off-boarding`)

#### Step 3.2: Expected Results (PASS)
If off-boarding works correctly:
- [ ] Repository integrates successfully without errors
- [ ] New webhooks are created cleanly
- [ ] Scans run successfully
- [ ] No conflicts or "already exists" errors
- [ ] No residual data from Account A appears

#### Step 3.3: Actual Results (BUG REPRODUCTION)
If the bug exists, you may see:
- [ ] Error: "Repository already integrated"
- [ ] Error: "Webhook already exists"
- [ ] Error: "Integration conflict"
- [ ] Old integration data appearing in Account B
- [ ] Scan failures due to permission conflicts
- [ ] Webhooks not being created properly

---

## Bug Reproduction Evidence

### If Bug is Reproduced:

#### 1. Screenshot Documentation
- [ ] Screenshot of error message when adding to Account B
- [ ] Screenshot of webhook status in repository
- [ ] Screenshot of Aqua console error/integration status

#### 2. API/Webhook Logs
```bash
# Check webhook delivery logs in repository settings
# Document any failed deliveries or stale endpoints
```

#### 3. Database/Backend Investigation
As an Aqua backend dev, check:
- [ ] Database records for the integration
- [ ] Are integration records properly deleted on off-boarding?
- [ ] Are foreign key relationships properly cleaned up?
- [ ] Are webhook registrations removed from the VCS provider?

#### 4. Relevant Queries/Commands
```sql
-- Example: Check for orphaned integration records
SELECT * FROM integrations WHERE repository_id = '<repo-id>' AND status = 'active';

-- Example: Check for webhook records
SELECT * FROM webhooks WHERE integration_id IN (
  SELECT id FROM integrations WHERE repository_id = '<repo-id>'
);
```

---

## Expected Backend Fix Areas

Based on the bug description, the fix likely needs to address:

1. **Integration Cleanup on Off-boarding:**
   - Ensure all database records are properly deleted/marked as deleted
   - Cascade deletion to related tables (webhooks, scans, policies)

2. **Webhook Removal:**
   - Make API calls to VCS provider to remove webhooks
   - Handle webhook removal failures gracefully

3. **API Token/OAuth Revocation:**
   - Revoke OAuth tokens with the VCS provider
   - Remove stored credentials from Aqua's database

4. **Idempotent Off-boarding:**
   - Allow off-boarding to be run multiple times safely
   - Handle partial failures and retry logic

---

## Success Criteria

The off-boarding procedure is working correctly when:
- ✅ All integrations are removed from Aqua console
- ✅ All webhooks are removed from repository settings
- ✅ API tokens/OAuth apps are revoked
- ✅ Repository can be added to Account B without any errors
- ✅ Account B can run scans successfully
- ✅ No residual data from Account A exists

---

## Test Results

### Test Run: [Date/Time]
- **Tester**: _______________________________
- **Account A**: ____________________________
- **Account B**: ____________________________
- **Result**: [ ] PASS [ ] FAIL

### Findings:
```
[Document your findings here]
```

### Bug Reproduction Steps (if applicable):
```
1. 
2. 
3. 
```

### Additional Notes:
```
[Any additional observations or notes]
```

---

## Quick Command Reference

### Check Git Remote (if using SSH keys)
```bash
git remote -v
git config --list | grep aqua
```

### Trigger a Manual Scan (to test integration)
```bash
# Push a dummy commit to trigger webhook
git commit --allow-empty -m "Test Aqua webhook trigger"
git push origin main
```

### Check for Aqua Environment Variables
```bash
env | grep -i aqua
```

---

## Contact Information

**Bug Tracker**: [Add your bug tracking system reference]  
**Aqua Backend Team**: [Add team contact]  
**Documentation**: [Add relevant docs]

