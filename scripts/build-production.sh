#!/bin/bash

set -e

echo "🚀 Starting production build..."

# Build all packages
echo "📦 Building packages..."
yarn workspace host build
yarn workspace remote-react build
yarn workspace remote-angular build

# Run security audit
echo "🔒 Running security audit..."
yarn audit --level high

# Build Docker image
echo "🐳 Building Docker image..."
docker build -t microfrontend:latest .

echo "✅ Production build completed!" 