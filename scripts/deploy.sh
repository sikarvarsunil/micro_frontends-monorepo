#!/bin/bash

set -e

ENVIRONMENT=${1:-staging}
NAMESPACE="microfrontend-${ENVIRONMENT}"

echo "🚀 Deploying to ${ENVIRONMENT}..."

# Apply Kubernetes manifests
kubectl apply -k k8s/overlays/${ENVIRONMENT}

# Wait for deployment to be ready
kubectl rollout status deployment/microfrontend -n ${NAMESPACE}

echo "✅ Deployment to ${ENVIRONMENT} completed!" 