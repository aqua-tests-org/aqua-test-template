#!/bin/bash

# Aqua Off-boarding Integration Test Script
# This script helps verify that integrations are properly set up and can detect remnants

echo "================================================"
echo "  Aqua Off-boarding Integration Test Utility"
echo "================================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check for required tools
echo "Checking for required tools..."
if ! command_exists git; then
    echo -e "${RED}✗ git not found${NC}"
    exit 1
fi
echo -e "${GREEN}✓ git found${NC}"

if ! command_exists curl; then
    echo -e "${YELLOW}⚠ curl not found (optional)${NC}"
else
    echo -e "${GREEN}✓ curl found${NC}"
fi

echo ""
echo "================================================"
echo "  Repository Information"
echo "================================================"

# Get repository info
REPO_URL=$(git config --get remote.origin.url)
BRANCH=$(git branch --show-current)

echo "Repository URL: $REPO_URL"
echo "Current Branch: $BRANCH"
echo ""

# Check for Aqua-related environment variables
echo "================================================"
echo "  Checking for Aqua Environment Variables"
echo "================================================"

AQUA_VARS=$(env | grep -i aqua || echo "None found")
if [ "$AQUA_VARS" == "None found" ]; then
    echo -e "${YELLOW}No Aqua environment variables found${NC}"
else
    echo "$AQUA_VARS"
fi
echo ""

# Check for Aqua-related git config
echo "================================================"
echo "  Checking for Aqua Git Configuration"
echo "================================================"

AQUA_CONFIG=$(git config --list | grep -i aqua || echo "None found")
if [ "$AQUA_CONFIG" == "None found" ]; then
    echo -e "${GREEN}✓ No Aqua git configuration found (expected after clean off-boarding)${NC}"
else
    echo -e "${RED}✗ Aqua git configuration found:${NC}"
    echo "$AQUA_CONFIG"
fi
echo ""

# Check repository hooks
echo "================================================"
echo "  Checking Git Hooks"
echo "================================================"

if [ -d .git/hooks ]; then
    AQUA_HOOKS=$(find .git/hooks -type f -exec grep -l -i "aqua" {} \; 2>/dev/null || echo "")
    if [ -z "$AQUA_HOOKS" ]; then
        echo -e "${GREEN}✓ No Aqua-related hooks found${NC}"
    else
        echo -e "${RED}✗ Aqua-related hooks found:${NC}"
        echo "$AQUA_HOOKS"
    fi
else
    echo "No .git/hooks directory found"
fi
echo ""

# Display GitHub webhook check instructions
echo "================================================"
echo "  Manual Webhook Verification Required"
echo "================================================"
echo ""
echo "Please manually check your repository webhooks:"
echo ""

if [[ $REPO_URL == *"github.com"* ]]; then
    # Extract GitHub repo path
    REPO_PATH=$(echo $REPO_URL | sed -E 's/.*github\.com[:/](.*)\.git/\1/' | sed 's/\.git$//')
    echo "GitHub Repository:"
    echo "  → https://github.com/$REPO_PATH/settings/hooks"
    echo ""
    echo "Look for webhooks containing 'aqua' in the URL"
    
elif [[ $REPO_URL == *"gitlab.com"* ]]; then
    REPO_PATH=$(echo $REPO_URL | sed -E 's/.*gitlab\.com[:/](.*)\.git/\1/' | sed 's/\.git$//')
    echo "GitLab Repository:"
    echo "  → https://gitlab.com/$REPO_PATH/-/hooks"
    echo ""
    echo "Look for webhooks containing 'aqua' in the URL"
    
elif [[ $REPO_URL == *"bitbucket.org"* ]]; then
    REPO_PATH=$(echo $REPO_URL | sed -E 's/.*bitbucket\.org[:/](.*)\.git/\1/' | sed 's/\.git$//')
    echo "Bitbucket Repository:"
    echo "  → https://bitbucket.org/$REPO_PATH/admin/addon/admin/bitbucket-webhooks/bb-webhooks-repo-admin"
    echo ""
    echo "Look for webhooks containing 'aqua' in the URL"
else
    echo "Unknown repository type: $REPO_URL"
    echo "Please check webhooks manually in your repository settings"
fi

echo ""
echo -e "${YELLOW}IMPORTANT:${NC}"
echo "  After off-boarding, there should be NO Aqua webhooks"
echo "  If webhooks remain, this indicates the bug is present"
echo ""

# Test connectivity
echo "================================================"
echo "  Test Git Push (Dry Run)"
echo "================================================"
echo "This will test if you can push to the repository (dry-run only)"
echo ""

if git push --dry-run 2>&1 | grep -q "Everything up-to-date"; then
    echo -e "${GREEN}✓ Git push connectivity verified${NC}"
elif git push --dry-run 2>&1 | grep -q "aqua"; then
    echo -e "${RED}✗ Aqua-related error in git push output${NC}"
    git push --dry-run 2>&1 | grep -i aqua
else
    echo -e "${YELLOW}⚠ Git push test completed (check output above for issues)${NC}"
fi

echo ""
echo "================================================"
echo "  Summary"
echo "================================================"
echo ""
echo "Next steps:"
echo "  1. Review the checklist in OFFBOARDING_CHECKLIST.md"
echo "  2. Verify webhooks manually using the URL above"
echo "  3. Proceed with the test plan in OFFBOARDING_TEST_GUIDE.md"
echo ""
echo "================================================"

