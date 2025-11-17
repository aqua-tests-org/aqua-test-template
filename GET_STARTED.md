# Get Started - Testing Aqua Off-boarding Bug

## 🎯 Your Mission

Test that Aqua properly removes **ALL integrations** when a customer off-boards, so the same repository can be cleanly added to another account.

---

## 📁 What's In This Repository

This test repository has been prepared with:

✅ **Backend** - Node.js/Express with vulnerable dependencies  
✅ **Frontend** - React with vulnerable dependencies  
✅ **Test Documentation** - Comprehensive guides for testing  
✅ **Test Script** - Automated checks for integration remnants  

---

## 🚀 Quick Start (5 minutes)

### Step 0: Set Up Your Credentials (30 seconds)

Your Aqua credentials are saved in `aqua-credentials.sh` and protected by `.gitignore`.

**Load your credentials:**
```bash
source aqua-credentials.sh
```

**Verify they loaded:**
```bash
echo $AQUA_KEY
# Should show: WGwWgCws3FAfMpOGLmhM5Y
```

📖 **Full guide**: See [SETUP_CREDENTIALS.md](./SETUP_CREDENTIALS.md)

---

### Step 1: Read the Documentation

Start with the **quick checklist**:
```bash
open OFFBOARDING_CHECKLIST.md
```

For detailed steps, see the **comprehensive guide**:
```bash
open OFFBOARDING_TEST_GUIDE.md
```

### Step 2: Connect to Aqua Console (First Account)

1. Log in to Aqua Console with **Account A**
2. Navigate to: **Supply Chain Security → Integrations**
3. Click: **Add Integration**
4. Select your VCS provider (GitHub/GitLab/Bitbucket)
5. Add this repository: `test-aqua-off-boarding`

**Expected result**: Repository integrates successfully, scans run, vulnerabilities detected

### Step 3: Verify Integration Setup

Check that these are in place:

✅ Repository appears in Aqua Console  
✅ Webhooks created in repository settings:
```
https://github.com/Aqua-Sec-Test-2/test-aqua-off-boarding/settings/hooks
```
✅ Initial scan completed  
✅ Vulnerabilities shown (multiple CVEs expected)  

### Step 4: Off-board (Account A)

1. In Aqua Console, go to: **Account Settings → Off-boarding**
2. Remove the integration/repository
3. Confirm the action

### Step 5: Verify Complete Removal ⚠️ CRITICAL

**Run the test script:**
```bash
./test-integration.sh
```

**Manually check webhooks** (most important!):
- Go to: `https://github.com/<your-username>/test-aqua-off-boarding/settings/hooks`
- **Expected**: NO Aqua webhooks should remain
- **Bug present if**: Aqua webhooks still exist

**Check Aqua Console:**
- Repository should be completely gone
- No active scans
- No integration records

### Step 6: Re-integrate (Account B) 🎯 BUG TEST

1. Log in to Aqua Console with **Account B** (different account)
2. Navigate to: **Supply Chain Security → Integrations**
3. Try to add the SAME repository: `test-aqua-off-boarding`

**Expected (bug fixed):**
✅ Integration succeeds without errors  
✅ New webhooks created cleanly  
✅ Scans run successfully  

**Actual (bug present):**
❌ Error: "Repository already integrated"  
❌ Error: "Webhook already exists"  
❌ Webhook conflicts in repository  
❌ Integration fails or shows errors  

---

## 📊 Bug Evidence Collection

If the bug is reproduced, collect:

1. **Screenshots**:
   - Error message when adding to Account B
   - Webhook status in repository settings
   - Aqua console error/status

2. **Logs**:
   - Run: `./test-integration.sh` and save output
   - Backend logs during off-boarding
   - API error messages

3. **Database queries** (for backend investigation):
   - See: `BACKEND_INVESTIGATION.md`
   - Check for orphaned integration records
   - Check for webhook records that should be deleted

---

## 🔍 Backend Investigation

For investigating the root cause:

**Read the backend guide:**
```bash
open BACKEND_INVESTIGATION.md
```

**Key areas to check:**
- Database cleanup (orphaned records?)
- VCS API webhook deletion (failing silently?)
- OAuth token revocation (being called?)
- Transaction rollback (leaving partial state?)
- Async task completion (stuck tasks?)
- Cache invalidation (stale data?)

**Quick database check:**
```sql
-- Find integrations that should have been cleaned up
SELECT * FROM integrations 
WHERE repository_id = '<your-repo-id>' 
    AND status = 'deleted';

-- Find orphaned webhooks
SELECT w.* FROM webhooks w
LEFT JOIN integrations i ON w.integration_id = i.id
WHERE i.status = 'deleted' OR i.id IS NULL;
```

---

## 📝 All Documentation Files

| File | Purpose |
|------|---------|
| `GET_STARTED.md` | **← You are here** - Quick start guide |
| `OFFBOARDING_CHECKLIST.md` | Quick checklist for testing |
| `OFFBOARDING_TEST_GUIDE.md` | Comprehensive testing procedure |
| `BACKEND_INVESTIGATION.md` | Backend debugging guide |
| `test-integration.sh` | Automated test utility script |
| `README.md` | General repository information |

---

## ⏱️ Time Estimates

- **Setup & First Integration**: 10 minutes
- **Off-boarding Process**: 5 minutes
- **Verification & Documentation**: 10 minutes
- **Re-integration Test**: 5 minutes
- **Total**: ~30 minutes

---

## ✅ Success Criteria

The off-boarding is working correctly when:

1. ✅ All webhooks removed from repository settings
2. ✅ All integrations removed from Aqua Console
3. ✅ API tokens/OAuth apps revoked
4. ✅ Repository can be added to Account B without errors
5. ✅ No orphaned records in database
6. ✅ Scans run successfully in Account B

---

## 🆘 Need Help?

- **For testing questions**: See `OFFBOARDING_TEST_GUIDE.md`
- **For backend debugging**: See `BACKEND_INVESTIGATION.md`
- **Quick reference**: See `OFFBOARDING_CHECKLIST.md`

---

## 🎬 Next Steps

1. **Right now**: Connect this repo to Aqua Console (Account A)
2. **Then**: Follow the test procedure
3. **Document**: Record your findings
4. **Investigate**: Use backend guide if bug is found
5. **Fix**: Implement the necessary changes
6. **Verify**: Re-test the complete flow

---

## 📍 Current Status

Repository: `https://github.com/Aqua-Sec-Test-2/test-aqua-off-boarding`

- [ ] Not started
- [ ] Connected to Account A
- [ ] Off-boarded from Account A
- [ ] Re-integration tested with Account B
- [ ] Bug reproduced / not reproduced
- [ ] Root cause identified
- [ ] Fix implemented

---

**Ready to start? Connect this repository to Aqua Console now!** 🚀

