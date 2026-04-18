#!/bin/bash
set -e

# Test 3: Or this?
if false; then
    echo "It worked"
else
    echo "It failed, but we handled it"
fi
echo "After if"
