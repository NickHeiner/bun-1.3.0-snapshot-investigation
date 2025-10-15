#!/usr/bin/env bash

set -e

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== Bun 1.3.0 Snapshot Bug Reproduction ===${NC}\n"

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Create a local bin directory for bun installations
LOCAL_BIN="$SCRIPT_DIR/.local-bin"
mkdir -p "$LOCAL_BIN"

echo -e "${YELLOW}Step 1: Installing bun 1.2.22 (working version) to local directory...${NC}"
# Download and extract bun 1.2.22 locally
if [[ "$OSTYPE" == "darwin"* ]]; then
    BUN_URL="https://github.com/oven-sh/bun/releases/download/bun-v1.2.22/bun-darwin-x64.zip"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    BUN_URL="https://github.com/oven-sh/bun/releases/download/bun-v1.2.22/bun-linux-x64.zip"
else
    echo -e "${RED}Unsupported OS: $OSTYPE${NC}"
    exit 1
fi

curl -fsSL "$BUN_URL" -o "$LOCAL_BIN/bun-1.2.22.zip"
unzip -q -o "$LOCAL_BIN/bun-1.2.22.zip" -d "$LOCAL_BIN/bun-1.2.22"
BUN_1_2_22="$LOCAL_BIN/bun-1.2.22/bun-darwin-x64/bun"
if [[ ! -f "$BUN_1_2_22" ]]; then
    BUN_1_2_22="$LOCAL_BIN/bun-1.2.22/bun-linux-x64/bun"
fi
chmod +x "$BUN_1_2_22"

echo -e "${GREEN}✓ Installed bun 1.2.22${NC}"
"$BUN_1_2_22" --version
echo ""

echo -e "${YELLOW}Step 2: Testing with bun 1.2.22 (should PASS)${NC}"
echo "Running: CI=true GITHUB_ACTIONS=true $BUN_1_2_22 test minimal.test.ts --rerun-each=2"
echo ""

if CI=true GITHUB_ACTIONS=true "$BUN_1_2_22" test minimal.test.ts --rerun-each=2; then
    echo -e "\n${GREEN}✓ SUCCESS: Bun 1.2.22 correctly reuses the same snapshot for both runs${NC}\n"
else
    echo -e "\n${RED}✗ UNEXPECTED: Bun 1.2.22 failed (this should not happen)${NC}\n"
fi

echo "----------------------------------------"
echo ""

echo -e "${YELLOW}Step 3: Installing bun 1.3.0 (broken version) to local directory...${NC}"
# Download and extract bun 1.3.0 locally
if [[ "$OSTYPE" == "darwin"* ]]; then
    BUN_URL="https://github.com/oven-sh/bun/releases/download/bun-v1.3.0/bun-darwin-x64.zip"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    BUN_URL="https://github.com/oven-sh/bun/releases/download/bun-v1.3.0/bun-linux-x64.zip"
fi

curl -fsSL "$BUN_URL" -o "$LOCAL_BIN/bun-1.3.0.zip"
unzip -q -o "$LOCAL_BIN/bun-1.3.0.zip" -d "$LOCAL_BIN/bun-1.3.0"
BUN_1_3_0="$LOCAL_BIN/bun-1.3.0/bun-darwin-x64/bun"
if [[ ! -f "$BUN_1_3_0" ]]; then
    BUN_1_3_0="$LOCAL_BIN/bun-1.3.0/bun-linux-x64/bun"
fi
chmod +x "$BUN_1_3_0"

echo -e "${GREEN}✓ Installed bun 1.3.0${NC}"
"$BUN_1_3_0" --version
echo ""

echo -e "${YELLOW}Step 4: Testing with bun 1.3.0 (should FAIL)${NC}"
echo "Running: CI=true GITHUB_ACTIONS=true $BUN_1_3_0 test minimal.test.ts --rerun-each=2"
echo ""

if CI=true GITHUB_ACTIONS=true "$BUN_1_3_0" test minimal.test.ts --rerun-each=2; then
    echo -e "\n${GREEN}✓ UNEXPECTED: Bun 1.3.0 passed (the bug may be fixed!)${NC}\n"
else
    echo -e "\n${RED}✗ BUG REPRODUCED: Bun 1.3.0 fails because run #2 tries to create a new snapshot${NC}"
    echo -e "${GREEN}  with key ending in '2' instead of reusing the snapshot with key ending in '1'${NC}\n"
fi

echo "----------------------------------------"
echo ""
echo -e "${BLUE}=== Summary ===${NC}"
echo -e "The bug is in bun 1.3.0's handling of --rerun-each with snapshots."
echo -e "Each rerun iteration incorrectly gets a different snapshot key suffix."
echo ""
echo -e "${YELLOW}Note: Local bun installations are in $LOCAL_BIN${NC}"
echo -e "${YELLOW}You can clean up with: rm -rf $LOCAL_BIN${NC}"
