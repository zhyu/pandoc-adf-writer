#!/bin/bash
# Test runner for Pandoc ADF Writer
# Converts all Markdown test files to ADF and reports results

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WRITER="../adf-writer.lua"

echo "================================"
echo "Pandoc ADF Writer - Test Suite"
echo "================================"
echo ""

# Count tests
total_tests=$(ls -1 "$SCRIPT_DIR"/*.md 2>/dev/null | wc -l | tr -d ' ')

if [ "$total_tests" -eq 0 ]; then
    echo "No test files found!"
    exit 1
fi

echo "Found $total_tests test files"
echo ""

# Run tests
passed=0
failed=0

for md_file in "$SCRIPT_DIR"/*.md; do
    test_name=$(basename "$md_file" .md)
    json_file="${md_file%.md}.json"

    echo -n "Testing $test_name... "

    if pandoc --to="$WRITER" "$md_file" -o "$json_file" 2>/dev/null; then
        echo "✓ PASS"
        ((passed++))
    else
        echo "✗ FAIL"
        ((failed++))
    fi
done

echo ""
echo "================================"
echo "Results: $passed passed, $failed failed"
echo "================================"

if [ "$failed" -gt 0 ]; then
    exit 1
fi

exit 0
