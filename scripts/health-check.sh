#!/bin/bash

set -e

URL=${1:-http://localhost:3000}

echo "🏥 Checking health at ${URL}..."

# Check if the service is responding
response=$(curl -s -o /dev/null -w "%{http_code}" ${URL}/health)

if [ "$response" = "200" ]; then
    echo "✅ Health check passed!"
    exit 0
else
    echo "❌ Health check failed with status: ${response}"
    exit 1
fi 