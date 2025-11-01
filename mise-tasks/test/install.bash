#!/usr/bin/env bash
#MISE description="Verify unixODBC installation and core binaries"
set -euo pipefail

mise plugin link --force unixodbc .
mise cache clear
mise install unixodbc@2.3.14

# Test odbcinst -j command
echo "Testing unixODBC installation..."
output=$(mise exec "unixodbc@2.3.14" -- odbcinst -j)
echo "odbcinst -j output:"
echo "$output"

# Verify that odbcinst -j produces expected output
if echo "$output" | grep -q "unixODBC"; then
    echo "✓ Tests passed - odbcinst working correctly"
else
    echo "✗ Test failed: odbcinst -j did not produce expected output"
    exit 1
fi

# Test that isql is available (another key unixODBC tool)
echo "Testing isql availability..."
isql_check=$(mise exec "unixodbc@2.3.14" -- which isql 2>/dev/null || echo "not found")
if [[ "$isql_check" != "not found" ]]; then
    echo "✓ isql binary is available"
else
    echo "✗ isql binary not found"
    exit 1
fi

echo "✓ All unixODBC tests passed"
