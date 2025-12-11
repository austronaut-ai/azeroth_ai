#!/bin/bash
# Test runner script for WoW AI Assistant addon

echo "Running WoW AI Assistant Tests..."
echo "=================================="

# Check if busted is installed
if ! command -v busted &> /dev/null
then
    echo "Error: busted is not installed"
    echo "Install with: luarocks install busted"
    exit 1
fi

# Run tests
cd "$(dirname "$0")/.."
busted tests/ --verbose

# Capture exit code
EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo ""
    echo "=================================="
    echo "All tests passed!"
else
    echo ""
    echo "=================================="
    echo "Some tests failed. Exit code: $EXIT_CODE"
fi

exit $EXIT_CODE
