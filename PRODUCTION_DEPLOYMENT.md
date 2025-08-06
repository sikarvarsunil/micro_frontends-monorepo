# Production Deployment Guide

This document provides a quick reference for deploying the microfrontend monorepo to production.

## 🚀 Quick Start

### 1. Build Production Image
```bash
# Build all packages and create Docker image
yarn build:prod

# Or build Docker image directly
yarn docker:build
```

### 2. Run Production Container
```bash
# Run production container
yarn docker:run

# Or use docker-compose for development
yarn docker:compose:up
```

### 3. Health Check
```bash
# Check if the application is healthy
yarn health:check
```

## 📋 Production Checklist

### Pre-Deployment
- [ ] All tests passing
- [ ] Security audit completed (`yarn audit --level high`)
- [ ] Build successful (`yarn build:prod`)
- [ ] Docker image builds successfully
- [ ] Environment variables configured
- [ ] SSL certificates ready (for production)

### Deployment
- [ ] Docker image pushed to registry
- [ ] Kubernetes manifests applied
- [ ] Health checks passing
- [ ] Load balancer configured
- [ ] Monitoring alerts set up

### Post-Deployment
- [ ] Smoke tests passing
- [ ] Performance monitoring active
- [ ] Error tracking configured
- [ ] Backup strategy implemented

## 🐳 Docker Commands

### Build Images
```bash
# Build production image
docker build -t microfrontend:latest .

# Build individual services
docker build -f packages/host/Dockerfile -t host:latest .
docker build -f packages/remote-react/Dockerfile -t remote-react:latest .
docker build -f packages/remote-angular/Dockerfile -t remote-angular:latest .
```

### Run Containers
```bash
# Run production container
docker run -p 80:80 microfrontend:latest

# Run development environment
docker-compose up -d

# Stop development environment
docker-compose down
```

### Container Management
```bash
# View running containers
docker ps

# View logs
docker logs <container_id>

# Execute commands in container
docker exec -it <container_id> /bin/sh
```

## 🔧 Environment Configuration

### Development
```bash
# Start all services
yarn dev

# Start individual services
yarn workspace host start
yarn workspace remote-react start
yarn workspace remote-angular start
```

### Production
```bash
# Build and run production
yarn build:prod
yarn docker:run
```

## 📊 Monitoring

### Health Endpoints
- **Host App**: `http://localhost:3000/health`
- **Remote React**: `http://localhost:3001/health`
- **Remote Angular**: `http://localhost:4200/health`

### Performance Monitoring
- Application Performance Monitoring (APM)
- Error tracking (Sentry, LogRocket)
- Resource usage monitoring
- User experience metrics

## 🔒 Security

### Security Audit
```bash
# Run security audit
yarn audit --level high

# Fix vulnerabilities
yarn audit fix
```

### Best Practices
- Use HTTPS in production
- Implement Content Security Policy (CSP)
- Regular dependency updates
- Container security scanning
- Network policies in Kubernetes

## 📈 Scaling

### Horizontal Scaling
```bash
# Scale Kubernetes deployment
kubectl scale deployment microfrontend --replicas=5 -n microfrontend-production
```

### Load Balancing
- Use Kubernetes Ingress for load balancing
- Configure health checks
- Implement circuit breakers
- Use CDN for static assets

## 🚨 Troubleshooting

### Common Issues

#### Build Failures
```bash
# Clear cache and rebuild
yarn cache clean
rm -rf node_modules
yarn install
yarn build:prod
```

#### Container Issues
```bash
# Check container logs
docker logs <container_id>

# Restart container
docker restart <container_id>

# Rebuild image
docker build --no-cache -t microfrontend:latest .
```

#### Module Federation Issues
- Verify remote URLs are accessible
- Check shared dependency versions
- Ensure proper CORS configuration
- Validate webpack configuration

### Debug Commands
```bash
# Check network connectivity
curl -I http://localhost:3000/health

# View webpack bundle analysis
yarn workspace host build --analyze

# Check Kubernetes resources
kubectl get pods -n microfrontend-production
kubectl describe pod <pod_name> -n microfrontend-production
```

## 📚 Additional Resources

### Documentation
- [Webpack Module Federation](https://webpack.js.org/concepts/module-federation/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Kubernetes Deployment](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)

### Tools
- **Container Registry**: Docker Hub, GitHub Container Registry, AWS ECR
- **CI/CD**: GitHub Actions, GitLab CI, Jenkins
- **Monitoring**: Prometheus, Grafana, New Relic, DataDog
- **Logging**: ELK Stack, Fluentd, CloudWatch

## 🎯 Production Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Load Balancer │    │   CDN/Edge      │    │   Monitoring    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Kubernetes    │    │   Static Assets │    │   Error Tracking│
│   Ingress       │    │   (JS/CSS/IMG)  │    │   (Sentry)      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │
         ▼
┌─────────────────┐
│   Microfrontend │
│   Container     │
│   (Nginx + App) │
└─────────────────┘
```

This production setup provides a robust, scalable, and maintainable microfrontend architecture with proper monitoring, security, and deployment strategies. 