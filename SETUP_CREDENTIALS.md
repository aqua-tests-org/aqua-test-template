# Setting Up Aqua Credentials

## 🔐 Your Credentials Are Saved Locally

Your Aqua credentials have been saved to `aqua-credentials.sh` and are **already in .gitignore** (will not be committed).

---

## 🚀 How to Use Your Credentials

### Option 1: Source the credentials file (Recommended)

Every time you open a new terminal, run:

```bash
source aqua-credentials.sh
```

This will set the environment variables:
- `AQUA_KEY`
- `AQUA_SECRET`
- `TRIVY_RUN_AS_PLUGIN`

**Verify it worked:**
```bash
echo $AQUA_KEY
# Should show: WGwWgCws3FAfMpOGLmhM5Y...
```

### Option 2: Use with Trivy directly

Scan this repository:
```bash
source aqua-credentials.sh
trivy fs .
```

Or scan specific directories:
```bash
source aqua-credentials.sh
trivy fs ./backend
trivy fs ./frontend
```

### Option 3: Add to your shell profile (Auto-load)

To automatically load credentials in every new terminal:

**For Zsh (macOS default):**
```bash
echo "source $(pwd)/aqua-credentials.sh" >> ~/.zshrc
```

**For Bash:**
```bash
echo "source $(pwd)/aqua-credentials.sh" >> ~/.bashrc
```

**Note**: Only do this if you work on this project frequently. Otherwise, just source manually.

---

## 🛡️ Security Notes

### ✅ What's Protected

- ✅ `aqua-credentials.sh` is in `.gitignore` (won't be committed)
- ✅ `.env` files are in `.gitignore` (won't be committed)
- ✅ Credentials are only stored locally on your machine

### ⚠️ Important Reminders

- **Never commit** `aqua-credentials.sh` to git
- **Never share** your credentials in chat/email/Slack
- **Don't push** files with credentials to GitHub
- If credentials are compromised, **rotate them immediately** in Aqua Console

### 🔍 Check Before Committing

Before you commit, verify no credentials are staged:
```bash
git status
git diff --staged
```

You should **NOT** see:
- ❌ `aqua-credentials.sh`
- ❌ `.env` files

---

## 📋 Quick Reference

### Your Credentials
```bash
AQUA_KEY:    WGwWgCws3FAfMpOGLmhM5Y
AQUA_SECRET: gjWLI6vNSpKnxBLTMI0dFcPn2hSrBMy2nni
```

### Load Credentials
```bash
source aqua-credentials.sh
```

### Test Trivy Scan
```bash
source aqua-credentials.sh
trivy fs . --scanners vuln
```

### Verify Environment
```bash
env | grep AQUA
```

---

## 🧪 Testing the Setup

### 1. Load credentials:
```bash
source aqua-credentials.sh
```

### 2. Verify they're loaded:
```bash
echo "AQUA_KEY: ${AQUA_KEY:0:10}..."
echo "AQUA_SECRET: ${AQUA_SECRET:0:10}..."
```

### 3. Run a test scan:
```bash
trivy fs ./backend --scanners vuln
```

**Expected output:**
- Should connect to Aqua
- Should scan the backend dependencies
- Should report vulnerabilities (intentionally vulnerable packages)

---

## 🔄 If You Need to Update Credentials

Edit the file:
```bash
nano aqua-credentials.sh
```

Or recreate it:
```bash
cat > aqua-credentials.sh << 'EOF'
#!/bin/bash
export AQUA_KEY="your-new-key"
export AQUA_SECRET="your-new-secret"
export TRIVY_RUN_AS_PLUGIN="aqua"
echo "✓ Aqua credentials loaded"
EOF

chmod +x aqua-credentials.sh
```

---

## 📚 Related Documentation

- **Testing Guide**: See `GET_STARTED.md`
- **Off-boarding Test**: See `OFFBOARDING_TEST_GUIDE.md`
- **Repository README**: See `README.md`

---

## ❓ Troubleshooting

### Problem: "Command not found: trivy"

**Solution**: Install Trivy first:
```bash
brew install aquasecurity/trivy/trivy
```

### Problem: "Authentication failed"

**Solutions**:
1. Verify credentials are loaded: `echo $AQUA_KEY`
2. Check for typos in `aqua-credentials.sh`
3. Verify credentials are valid in Aqua Console
4. Re-source the file: `source aqua-credentials.sh`

### Problem: "Credentials not loading"

**Solution**: Make sure you're sourcing, not executing:
```bash
# ✅ Correct:
source aqua-credentials.sh

# ❌ Wrong:
./aqua-credentials.sh  # This runs in a subshell
```

### Problem: Credentials showing in git status

**Solution**: 
```bash
# Add to gitignore if not already there
echo "aqua-credentials.sh" >> .gitignore
git rm --cached aqua-credentials.sh  # Remove from staging
```

---

## 🎯 You're Ready!

Your credentials are saved and protected. Now you can:

1. **Load credentials**: `source aqua-credentials.sh`
2. **Start testing**: See `GET_STARTED.md`
3. **Run scans**: `trivy fs .`

---

*Credentials saved on: $(date)*  
*Location: aqua-credentials.sh*  
*Protected by: .gitignore*

