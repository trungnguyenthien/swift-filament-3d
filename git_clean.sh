#!/bin/bash
set -e

# ANSI Color Codes
BLUE='\033[1;34m'
GREEN='\033[1;32m'
RED='\033[1;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}==>${NC} Cleaning only git-ignored files (safe clean, preserving untracked source files)..."
# -f (force), -d (directory), -X (remove ONLY ignored files)
git clean -fdX

echo -e "${GREEN}✔${NC} Git repository cleaned successfully!"

echo -e "${BLUE}==>${NC} Re-running setup.rb to restore libraries and recreate project..."
./setup.rb
