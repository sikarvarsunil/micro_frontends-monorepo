# Microfrontend Monorepo Setup Guide

This guide provides step-by-step instructions for setting up a microfrontend monorepo using Webpack 5 Module Federation with React and Angular applications.

## Prerequisites

- Node.js (v16 or higher)
- Yarn package manager
- Basic knowledge of React, Angular, and Webpack
- Docker (for containerization)
- Git (for version control)

## Step 1: Initialize the Monorepo Structure

```bash
# Create the root directory
mkdir microfrontend-monorepo
cd microfrontend-monorepo

# Initialize root package.json
yarn init -y
```

### Root package.json Configuration
```json
{
  "name": "microfrontends-monorepo",
  "version": "1.0.0",
  "main": "index.js",
  "license": "MIT",
  "private": true,
  "workspaces": [
    "packages/*"
  ],
  "scripts": {
    "dev": "concurrently \"yarn workspace host start\" \"yarn workspace remote-react start\" \"yarn workspace remote-angular start\""
  },
  "devDependencies": {
    "concurrently": "^9.2.0"
  }
}
```

## Step 2: Create Package Structure

```bash
# Create package directories
mkdir -p packages/{host,remote-react,remote-angular,shared-ui}
```

## Step 3: Setup Shared UI Package

### Create shared-ui package.json
```json
{
  "name": "shared-ui",
  "version": "1.0.0",
  "main": "src/index.ts",
  "private": true,
  "dependencies": {
    "react": "^18.2.0"
  }
}
```

### Create shared-ui source files
```bash
mkdir -p packages/shared-ui/src
```

**packages/shared-ui/src/Button.tsx:**
```tsx
import React from 'react';

const Button = () => {
  return (
    <button 
      style={{ 
        padding: '10px', 
        backgroundColor: '#007bff', 
        color: 'white', 
        border: 'none', 
        borderRadius: '4px', 
        cursor: 'pointer' 
      }}
    >
      Shared Button
    </button>
  );
};

export default Button;
```

**packages/shared-ui/src/index.ts:**
```typescript
export { default as Button } from './Button';
export { default } from './Button';
```

## Step 4: Setup Host Application (React)

### Create host package.json
```json
{
  "name": "host",
  "version": "1.0.0",
  "main": "index.js",
  "license": "MIT",
  "scripts": {
    "start": "webpack serve",
    "build": "webpack --mode production"
  },
  "dependencies": {
    "html-webpack-plugin": "^5.6.3",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "webpack": "^5.101.0",
    "webpack-cli": "^6.0.1",
    "webpack-dev-server": "^5.2.2",
    "shared-ui": "0.0.8"
  },
  "devDependencies": {
    "@types/react": "^18.2.0",
    "@types/react-dom": "^18.2.0",
    "ts-loader": "^9.5.2",
    "typescript": "^5.9.2"
  }
}
```

### Create host directory structure
```bash
mkdir -p packages/host/{src,public}
```

### Create host public/index.html
```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Microfrontend Host App</title>
</head>
<body>
    <div id="root"></div>
</body>
</html>
```

### Create host TypeScript configuration
**packages/host/tsconfig.json:**
```json
{
  "compilerOptions": {
    "target": "es5",
    "lib": ["dom", "dom.iterable", "es6"],
    "allowJs": true,
    "skipLibCheck": true,
    "esModuleInterop": true,
    "allowSyntheticDefaultImports": true,
    "strict": true,
    "forceConsistentCasingInFileNames": true,
    "noFallthroughCasesInSwitch": true,
    "module": "esnext",
    "moduleResolution": "node",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": false,
    "jsx": "react-jsx"
  },
  "include": ["src"],
  "exclude": ["node_modules"]
}
```

### Create host webpack configuration
**packages/host/webpack.config.js:**
```javascript
const HtmlWebpackPlugin = require("html-webpack-plugin");
const ModuleFederationPlugin = require("webpack/lib/container/ModuleFederationPlugin");
const path = require("path");

module.exports = {
  entry: "./src/index.tsx",
  mode: "development",
  devServer: {
    port: 3000,
    hot: true,
    open: true,
  },
  output: {
    publicPath: "auto",
    clean: true
  },
  resolve: {
    extensions: [".tsx", ".ts", ".js"],
  },
  module: {
    rules: [
      { test: /\.tsx?$/, loader: "ts-loader", exclude: /node_modules/ },
    ],
  },
  plugins: [
    new ModuleFederationPlugin({
      name: "host",
      remotes: {
        remoteReact: "remoteReact@http://localhost:3001/remoteEntry.js",
        remoteAngular: "remoteAngular@http://localhost:4200/remoteEntry.js"
      },
      shared: {
        react: { singleton: true, eager: true, requiredVersion: '^18.2.0' },
        'react-dom': { singleton: true, eager: true, requiredVersion: '^18.2.0' }
      },
    }),
    new HtmlWebpackPlugin({ template: "./public/index.html" }),
  ],
};
```

### Create host type declarations
**packages/host/src/types.d.ts:**
```typescript
declare module 'remoteReact/RemoteComponent' {
  const RemoteComponent: React.ComponentType;
  export default RemoteComponent;
}

declare module 'remoteAngular/RemoteAngularElement' {
  const RemoteAngularElement: React.ComponentType;
  export default RemoteAngularElement;
}
```

### Create host main application
**packages/host/src/index.tsx:**
```tsx
import React from "react";
import { createRoot } from "react-dom/client";
import { Button } from "shared-ui";

// Dynamic imports for remote components
const RemoteReactComponent = React.lazy(() => import("remoteReact/RemoteComponent"));
const RemoteAngularComponent = React.lazy(() => import("remoteAngular/RemoteAngularElement"));

const App = () => (
  <div>
    <h1>Host App</h1>
    <Button />
    <div>
      <React.Suspense fallback={<div>Loading React Remote Component...</div>}>
        <RemoteReactComponent />
      </React.Suspense>
      <React.Suspense fallback={<div>Loading Angular Remote Component...</div>}>
        <RemoteAngularComponent />
      </React.Suspense>
    </div>
  </div>
);

const rootElement = document.getElementById("root");
if (rootElement) {
  const root = createRoot(rootElement);
  root.render(<App />);
}
```

## Step 5: Setup Remote React Application

### Create remote-react package.json
```json
{
  "name": "remote-react",
  "version": "1.0.0",
  "main": "index.js",
  "license": "MIT",
  "scripts": {
    "start": "webpack serve",
    "build": "webpack --mode production"
  },
  "dependencies": {
    "html-webpack-plugin": "^5.6.3",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "webpack": "^5.101.0",
    "webpack-cli": "^6.0.1",
    "webpack-dev-server": "^5.2.2"
  },
  "devDependencies": {
    "@types/react": "^18.2.0",
    "@types/react-dom": "^18.2.0",
    "ts-loader": "^9.5.2",
    "typescript": "^5.9.2"
  }
}
```

### Create remote-react directory structure
```bash
mkdir -p packages/remote-react/{src,public}
```

### Create remote-react public/index.html
```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Remote React App</title>
</head>
<body>
    <div id="root"></div>
</body>
</html>
```

### Create remote-react TypeScript configuration
**packages/remote-react/tsconfig.json:**
```json
{
  "compilerOptions": {
    "target": "es5",
    "lib": ["dom", "dom.iterable", "es6"],
    "allowJs": true,
    "skipLibCheck": true,
    "esModuleInterop": true,
    "allowSyntheticDefaultImports": true,
    "strict": true,
    "forceConsistentCasingInFileNames": true,
    "noFallthroughCasesInSwitch": true,
    "module": "esnext",
    "moduleResolution": "node",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": false,
    "jsx": "react-jsx"
  },
  "include": ["src"]
}
```

### Create remote-react webpack configuration
**packages/remote-react/webpack.config.js:**
```javascript
const path = require("path");
const HtmlWebpackPlugin = require("html-webpack-plugin");
const { ModuleFederationPlugin } = require("webpack").container;

module.exports = {
  mode: "development",
  entry: "./src/index.tsx",
  output: {
    publicPath: "auto",
    path: path.resolve(__dirname, "dist"),
    clean: true,
  },
  resolve: {
    extensions: [".tsx", ".ts", ".js"],
  },
  devServer: {
    port: 3001,
    hot: true,
    open: true,
  },
  module: {
    rules: [
      {
        test: /\.tsx?$/,
        loader: "ts-loader",
        exclude: /node_modules/,
      },
    ],
  },
  plugins: [
    new ModuleFederationPlugin({
      name: "remoteReact",
      filename: "remoteEntry.js",
      exposes: {
        "./RemoteComponent": "./src/RemoteComponent",
      },
      shared: {
        react: { singleton: true, eager: true, requiredVersion: '^18.2.0' },
        'react-dom': { singleton: true, eager: true, requiredVersion: '^18.2.0' }
      },
    }),
    new HtmlWebpackPlugin({
      template: "./public/index.html",
    }),
  ],
};
```

### Create remote-react source files
**packages/remote-react/src/RemoteComponent.tsx:**
```tsx
import React from "react";

const RemoteComponent = () => <div>React Remote Component</div>;

export default RemoteComponent;
```

**packages/remote-react/src/App.tsx:**
```tsx
import React from 'react';
import RemoteComponent from './RemoteComponent';

const App = () => (
  <div>
    <h2>Remote React App</h2>
    <RemoteComponent />
  </div>
);

export default App;
```

**packages/remote-react/src/index.tsx:**
```tsx
import React from 'react';
import { createRoot } from 'react-dom/client';
import App from './App';

const rootElement = document.getElementById('root');

if (rootElement) {
  const root = createRoot(rootElement);
  root.render(<App />);
}
```

## Step 6: Setup Remote Angular Application

### Create remote-angular package.json
```json
{
  "name": "remote-angular",
  "version": "0.0.0",
  "scripts": {
    "ng": "ng",
    "start": "ng serve",
    "build": "ng build",
    "watch": "ng build --watch --configuration development",
    "test": "ng test",
    "run:all": "node node_modules/@angular-architects/module-federation/src/server/mf-dev-server.js"
  },
  "prettier": {
    "overrides": [
      {
        "files": "*.html",
        "options": {
          "parser": "angular"
        }
      }
    ]
  },
  "private": true,
  "dependencies": {
    "@angular-architects/module-federation": "^20.0.0",
    "@angular/common": "^20.1.0",
    "@angular/compiler": "^20.1.0",
    "@angular/core": "^20.1.0",
    "@angular/forms": "^20.1.0",
    "@angular/platform-browser": "^20.1.0",
    "@angular/router": "^20.1.0",
    "rxjs": "~7.8.0",
    "tslib": "^2.3.0"
  },
  "devDependencies": {
    "@angular-devkit/build-angular": "^20.1.4",
    "@angular/build": "^20.1.4",
    "@angular/cli": "^20.1.4",
    "@angular/compiler-cli": "^20.1.0",
    "@types/jasmine": "~5.1.0",
    "jasmine-core": "~5.8.0",
    "karma": "~6.4.0",
    "karma-chrome-launcher": "~3.2.0",
    "karma-coverage": "~2.2.0",
    "karma-jasmine": "~5.1.0",
    "karma-jasmine-html-reporter": "~2.1.0",
    "ngx-build-plus": "^20.0.0",
    "typescript": "~5.8.2"
  }
}
```

### Create remote-angular webpack configuration
**packages/remote-angular/webpack.config.js:**
```javascript
const { shareAll, withModuleFederationPlugin } = require('@angular-architects/module-federation/webpack');

module.exports = withModuleFederationPlugin({
  name: 'remote-angular',
  exposes: {
    './RemoteAngularElement': './src/app/app.component.ts',
  },
  shared: {
    ...shareAll({ singleton: true, strictVersion: true, requiredVersion: 'auto' }),
  },
});
```

### Create remote-angular source files
**packages/remote-angular/src/app/app.component.ts:**
```typescript
import { Component } from '@angular/core';

@Component({
  selector: 'app-root',
  template: `<h3>Angular Microfrontend</h3>`,
})
export class AppComponent {}
```

## Step 7: Install Dependencies

```bash
# Install all dependencies
yarn install
```

## Step 8: Test the Setup

### Test individual builds
```bash
# Test host build
yarn workspace host build

# Test remote-react build
yarn workspace remote-react build

# Test remote-angular build
yarn workspace remote-angular build
```

### Start development servers
```bash
# Start all applications
yarn dev

# Or start individually
yarn workspace host start        # http://localhost:3000
yarn workspace remote-react start # http://localhost:3001
yarn workspace remote-angular start # http://localhost:4200
```

## Key Configuration Points

### 1. Module Federation Configuration
- **Host**: Configures remotes to consume other microfrontends
- **Remotes**: Expose components for consumption by host
- **Shared Dependencies**: Ensure singleton instances across microfrontends

### 2. Version Alignment
- Use consistent React versions (18.2.0) across all packages
- Align TypeScript versions
- Use compatible webpack versions

### 3. TypeScript Configuration
- Enable JSX support with `"jsx": "react-jsx"`
- Configure module resolution for remote imports
- Add type declarations for remote modules

### 4. Dynamic Imports
- Use `React.lazy()` for remote component loading
- Wrap with `React.Suspense` for loading states
- Handle potential loading failures gracefully

## Common Issues and Solutions

### Issue: Module not found errors
**Solution**: Ensure proper type declarations in `types.d.ts`

### Issue: Version conflicts
**Solution**: Align all package versions and use singleton shared dependencies

### Issue: Build failures
**Solution**: Check webpack configuration and ensure all required files exist

### Issue: Runtime errors
**Solution**: Verify Module Federation configuration and remote URLs

## Best Practices

1. **Consistent Naming**: Use consistent naming conventions across packages
2. **Shared Dependencies**: Always configure shared dependencies as singletons
3. **Type Safety**: Add proper TypeScript declarations for remote modules
4. **Error Handling**: Implement proper error boundaries and loading states
5. **Development Experience**: Enable hot reload and proper dev server configuration

This setup provides a solid foundation for a microfrontend architecture using Webpack 5 Module Federation! 

## Production-Ready Pipeline with Containerization

### Step 9: Docker Configuration

#### Create Root Dockerfile
**Dockerfile:**
```dockerfile
# Multi-stage build for production
FROM node:18-alpine AS base

# Install dependencies only when needed
FROM base AS deps
WORKDIR /app

# Copy package files
COPY package.json yarn.lock ./
COPY packages/host/package.json ./packages/host/
COPY packages/remote-react/package.json ./packages/remote-react/
COPY packages/remote-angular/package.json ./packages/remote-angular/
COPY packages/shared-ui/package.json ./packages/shared-ui/

# Install dependencies
RUN yarn install --frozen-lockfile

# Build stage
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Build all packages
RUN yarn workspace host build
RUN yarn workspace remote-react build
RUN yarn workspace remote-angular build

# Production stage
FROM nginx:alpine AS production
WORKDIR /usr/share/nginx/html

# Copy built assets
COPY --from=builder /app/packages/host/dist ./host
COPY --from=builder /app/packages/remote-react/dist ./remote-react
COPY --from=builder /app/packages/remote-angular/dist ./remote-angular

# Copy nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

#### Create Nginx Configuration
**nginx.conf:**
```nginx
events {
    worker_connections 1024;
}

http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/xml+rss application/json;

    # Host application
    server {
        listen 80;
        server_name localhost;
        
        location / {
            root /usr/share/nginx/html/host;
            try_files $uri $uri/ /index.html;
            
            # Cache static assets
            location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
                expires 1y;
                add_header Cache-Control "public, immutable";
            }
        }

        # Remote React microfrontend
        location /remote-react/ {
            alias /usr/share/nginx/html/remote-react/;
            try_files $uri $uri/ /remote-react/index.html;
        }

        # Remote Angular microfrontend
        location /remote-angular/ {
            alias /usr/share/nginx/html/remote-angular/;
            try_files $uri $uri/ /remote-angular/index.html;
        }

        # Health check endpoint
        location /health {
            access_log off;
            return 200 "healthy\n";
            add_header Content-Type text/plain;
        }
    }
}
```

#### Create Docker Compose for Development
**docker-compose.yml:**
```yaml
version: '3.8'

services:
  # Host application
  host:
    build:
      context: .
      dockerfile: packages/host/Dockerfile
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
    volumes:
      - ./packages/host:/app
      - /app/node_modules
    depends_on:
      - remote-react
      - remote-angular

  # Remote React application
  remote-react:
    build:
      context: .
      dockerfile: packages/remote-react/Dockerfile
    ports:
      - "3001:3001"
    environment:
      - NODE_ENV=development
    volumes:
      - ./packages/remote-react:/app
      - /app/node_modules

  # Remote Angular application
  remote-angular:
    build:
      context: .
      dockerfile: packages/remote-angular/Dockerfile
    ports:
      - "4200:4200"
    environment:
      - NODE_ENV=development
    volumes:
      - ./packages/remote-angular:/app
      - /app/node_modules

  # Production build
  production:
    build:
      context: .
      dockerfile: Dockerfile
    ports:
      - "80:80"
    environment:
      - NODE_ENV=production
```

#### Create Individual Package Dockerfiles

**packages/host/Dockerfile:**
```dockerfile
FROM node:18-alpine

WORKDIR /app

# Copy package files
COPY package.json yarn.lock ./
COPY packages/host/package.json ./packages/host/
COPY packages/shared-ui/package.json ./packages/shared-ui/

# Install dependencies
RUN yarn install --frozen-lockfile

# Copy source code
COPY packages/host ./packages/host
COPY packages/shared-ui ./packages/shared-ui

EXPOSE 3000

CMD ["yarn", "workspace", "host", "start"]
```

**packages/remote-react/Dockerfile:**
```dockerfile
FROM node:18-alpine

WORKDIR /app

# Copy package files
COPY package.json yarn.lock ./
COPY packages/remote-react/package.json ./packages/remote-react/

# Install dependencies
RUN yarn install --frozen-lockfile

# Copy source code
COPY packages/remote-react ./packages/remote-react

EXPOSE 3001

CMD ["yarn", "workspace", "remote-react", "start"]
```

**packages/remote-angular/Dockerfile:**
```dockerfile
FROM node:18-alpine

WORKDIR /app

# Copy package files
COPY package.json yarn.lock ./
COPY packages/remote-angular/package.json ./packages/remote-angular/

# Install dependencies
RUN yarn install --frozen-lockfile

# Copy source code
COPY packages/remote-angular ./packages/remote-angular

EXPOSE 4200

CMD ["yarn", "workspace", "remote-angular", "start"]
```

### Step 10: CI/CD Pipeline Configuration

#### GitHub Actions Workflow
**.github/workflows/ci-cd.yml:**
```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

env:
  REGISTRY: ghcr.io
  IMAGE_NAME: ${{ github.repository }}

jobs:
  # Lint and Test
  lint-and-test:
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Setup Node.js
      uses: actions/setup-node@v4
      with:
        node-version: '18'
        cache: 'yarn'

    - name: Install dependencies
      run: yarn install --frozen-lockfile

    - name: Lint code
      run: |
        yarn workspace host lint
        yarn workspace remote-react lint
        yarn workspace remote-angular lint

    - name: Run tests
      run: |
        yarn workspace host test
        yarn workspace remote-react test
        yarn workspace remote-angular test

  # Build and Test
  build:
    needs: lint-and-test
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Setup Node.js
      uses: actions/setup-node@v4
      with:
        node-version: '18'
        cache: 'yarn'

    - name: Install dependencies
      run: yarn install --frozen-lockfile

    - name: Build applications
      run: |
        yarn workspace host build
        yarn workspace remote-react build
        yarn workspace remote-angular build

    - name: Upload build artifacts
      uses: actions/upload-artifact@v4
      with:
        name: build-artifacts
        path: |
          packages/host/dist
          packages/remote-react/dist
          packages/remote-angular/dist

  # Security Scan
  security-scan:
    needs: build
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Run security scan
      uses: snyk/actions/node@master
      env:
        SNYK_TOKEN: ${{ secrets.SNYK_TOKEN }}
      with:
        args: --severity-threshold=high

  # Build and Push Docker Image
  docker-build:
    needs: [build, security-scan]
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Download build artifacts
      uses: actions/download-artifact@v4
      with:
        name: build-artifacts
        path: .

    - name: Set up Docker Buildx
      uses: docker/setup-buildx-action@v3

    - name: Log in to Container Registry
      uses: docker/login-action@v3
      with:
        registry: ${{ env.REGISTRY }}
        username: ${{ github.actor }}
        password: ${{ secrets.GITHUB_TOKEN }}

    - name: Extract metadata
      id: meta
      uses: docker/metadata-action@v5
      with:
        images: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}
        tags: |
          type=ref,event=branch
          type=ref,event=pr
          type=semver,pattern={{version}}
          type=semver,pattern={{major}}.{{minor}}
          type=sha

    - name: Build and push Docker image
      uses: docker/build-push-action@v5
      with:
        context: .
        push: true
        tags: ${{ steps.meta.outputs.tags }}
        labels: ${{ steps.meta.outputs.labels }}
        cache-from: type=gha
        cache-to: type=gha,mode=max

  # Deploy to Staging
  deploy-staging:
    needs: docker-build
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/develop'
    environment: staging
    
    steps:
    - name: Deploy to staging
      run: |
        echo "Deploying to staging environment"
        # Add your staging deployment commands here
        # Example: kubectl apply -f k8s/staging/

  # Deploy to Production
  deploy-production:
    needs: docker-build
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    environment: production
    
    steps:
    - name: Deploy to production
      run: |
        echo "Deploying to production environment"
        # Add your production deployment commands here
        # Example: kubectl apply -f k8s/production/
```

#### GitLab CI Pipeline
**.gitlab-ci.yml:**
```yaml
stages:
  - lint
  - test
  - build
  - security
  - docker
  - deploy

variables:
  DOCKER_DRIVER: overlay2
  DOCKER_TLS_CERTDIR: "/certs"

# Lint stage
lint:
  stage: lint
  image: node:18-alpine
  script:
    - yarn install --frozen-lockfile
    - yarn workspace host lint
    - yarn workspace remote-react lint
    - yarn workspace remote-angular lint
  only:
    - merge_requests
    - main
    - develop

# Test stage
test:
  stage: test
  image: node:18-alpine
  script:
    - yarn install --frozen-lockfile
    - yarn workspace host test
    - yarn workspace remote-react test
    - yarn workspace remote-angular test
  coverage: '/All files[^|]*\|[^|]*\s+([\d\.]+)/'
  artifacts:
    reports:
      coverage_report:
        coverage_format: cobertura
        path: coverage/cobertura-coverage.xml
  only:
    - merge_requests
    - main
    - develop

# Build stage
build:
  stage: build
  image: node:18-alpine
  script:
    - yarn install --frozen-lockfile
    - yarn workspace host build
    - yarn workspace remote-react build
    - yarn workspace remote-angular build
  artifacts:
    paths:
      - packages/host/dist/
      - packages/remote-react/dist/
      - packages/remote-angular/dist/
    expire_in: 1 week
  only:
    - main
    - develop

# Security scan
security:
  stage: security
  image: snyk/snyk:node
  script:
    - snyk test --severity-threshold=high
  only:
    - main
    - develop

# Docker build
docker:
  stage: docker
  image: docker:latest
  services:
    - docker:dind
  script:
    - docker build -t $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA .
    - docker push $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
    - |
      if [ "$CI_COMMIT_BRANCH" = "main" ]; then
        docker tag $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA $CI_REGISTRY_IMAGE:latest
        docker push $CI_REGISTRY_IMAGE:latest
      fi
  only:
    - main
    - develop

# Deploy staging
deploy-staging:
  stage: deploy
  image: alpine:latest
  script:
    - echo "Deploying to staging"
    # Add staging deployment commands
  environment:
    name: staging
    url: https://staging.example.com
  only:
    - develop

# Deploy production
deploy-production:
  stage: deploy
  image: alpine:latest
  script:
    - echo "Deploying to production"
    # Add production deployment commands
  environment:
    name: production
    url: https://example.com
  only:
    - main
  when: manual
```

### Step 11: Kubernetes Deployment

#### Create Kubernetes Manifests
**k8s/base/kustomization.yaml:**
```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - namespace.yaml
  - deployment.yaml
  - service.yaml
  - ingress.yaml
  - configmap.yaml

commonLabels:
  app: microfrontend
  version: v1
```

**k8s/base/namespace.yaml:**
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: microfrontend
```

**k8s/base/deployment.yaml:**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: microfrontend
  namespace: microfrontend
spec:
  replicas: 3
  selector:
    matchLabels:
      app: microfrontend
  template:
    metadata:
      labels:
        app: microfrontend
    spec:
      containers:
      - name: microfrontend
        image: microfrontend:latest
        ports:
        - containerPort: 80
        resources:
          requests:
            memory: "128Mi"
            cpu: "100m"
          limits:
            memory: "256Mi"
            cpu: "200m"
        livenessProbe:
          httpGet:
            path: /health
            port: 80
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /health
            port: 80
          initialDelaySeconds: 5
          periodSeconds: 5
```

**k8s/base/service.yaml:**
```yaml
apiVersion: v1
kind: Service
metadata:
  name: microfrontend-service
  namespace: microfrontend
spec:
  selector:
    app: microfrontend
  ports:
  - protocol: TCP
    port: 80
    targetPort: 80
  type: ClusterIP
```

**k8s/base/ingress.yaml:**
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: microfrontend-ingress
  namespace: microfrontend
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
spec:
  rules:
  - host: example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: microfrontend-service
            port:
              number: 80
  tls:
  - hosts:
    - example.com
    secretName: microfrontend-tls
```

**k8s/base/configmap.yaml:**
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: microfrontend-config
  namespace: microfrontend
data:
  nginx.conf: |
    events {
        worker_connections 1024;
    }
    
    http {
        include       /etc/nginx/mime.types;
        default_type  application/octet-stream;
        
        gzip on;
        gzip_vary on;
        gzip_min_length 1024;
        gzip_types text/plain text/css text/xml text/javascript application/javascript application/xml+rss application/json;
        
        server {
            listen 80;
            server_name localhost;
            
            location / {
                root /usr/share/nginx/html/host;
                try_files $uri $uri/ /index.html;
                
                location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
                    expires 1y;
                    add_header Cache-Control "public, immutable";
                }
            }
            
            location /remote-react/ {
                alias /usr/share/nginx/html/remote-react/;
                try_files $uri $uri/ /remote-react/index.html;
            }
            
            location /remote-angular/ {
                alias /usr/share/nginx/html/remote-angular/;
                try_files $uri $uri/ /remote-angular/index.html;
            }
            
            location /health {
                access_log off;
                return 200 "healthy\n";
                add_header Content-Type text/plain;
            }
        }
    }
```

#### Create Environment-Specific Overlays
**k8s/overlays/staging/kustomization.yaml:**
```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

namespace: microfrontend-staging

resources:
  - ../../base

patches:
  - path: deployment-patch.yaml
    target:
      kind: Deployment
      name: microfrontend

images:
  - name: microfrontend
    newTag: staging

configMapGenerator:
  - name: microfrontend-config
    behavior: merge
    literals:
      - ENVIRONMENT=staging
```

**k8s/overlays/production/kustomization.yaml:**
```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

namespace: microfrontend-production

resources:
  - ../../base

patches:
  - path: deployment-patch.yaml
    target:
      kind: Deployment
      name: microfrontend

images:
  - name: microfrontend
    newTag: latest

configMapGenerator:
  - name: microfrontend-config
    behavior: merge
    literals:
      - ENVIRONMENT=production
```

### Step 12: Production Scripts

#### Create Production Build Scripts
**scripts/build-production.sh:**
```bash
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
```

**scripts/deploy.sh:**
```bash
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
```

**scripts/health-check.sh:**
```bash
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
```

### Step 13: Environment Configuration

#### Create Environment Files
**.env.production:**
```env
NODE_ENV=production
REACT_APP_API_URL=https://api.example.com
REACT_APP_ENVIRONMENT=production
REACT_APP_VERSION=$npm_package_version
```

**.env.staging:**
```env
NODE_ENV=staging
REACT_APP_API_URL=https://api-staging.example.com
REACT_APP_ENVIRONMENT=staging
REACT_APP_VERSION=$npm_package_version
```

#### Update Package Scripts
Add to root `package.json`:
```json
{
  "scripts": {
    "dev": "concurrently \"yarn workspace host start\" \"yarn workspace remote-react start\" \"yarn workspace remote-angular start\"",
    "build:prod": "./scripts/build-production.sh",
    "deploy:staging": "./scripts/deploy.sh staging",
    "deploy:prod": "./scripts/deploy.sh production",
    "health:check": "./scripts/health-check.sh",
    "docker:build": "docker build -t microfrontend:latest .",
    "docker:run": "docker run -p 80:80 microfrontend:latest",
    "docker:compose:up": "docker-compose up -d",
    "docker:compose:down": "docker-compose down"
  }
}
```

### Step 14: Monitoring and Logging

#### Add Application Monitoring
**packages/host/src/monitoring.ts:**
```typescript
// Application monitoring setup
export const initializeMonitoring = () => {
  // Error boundary for React
  window.addEventListener('error', (event) => {
    console.error('Global error:', event.error);
    // Send to monitoring service (e.g., Sentry, LogRocket)
  });

  // Performance monitoring
  if ('performance' in window) {
    window.addEventListener('load', () => {
      const perfData = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming;
      console.log('Page load time:', perfData.loadEventEnd - perfData.loadEventStart);
    });
  }
};
```

#### Add Health Check Endpoint
**packages/host/src/health.ts:**
```typescript
export const healthCheck = () => {
  return {
    status: 'healthy',
    timestamp: new Date().toISOString(),
    version: process.env.REACT_APP_VERSION || 'unknown',
    environment: process.env.REACT_APP_ENVIRONMENT || 'development'
  };
};
```

## Production Deployment Checklist

### ✅ Pre-Deployment
- [ ] All tests passing
- [ ] Security audit completed
- [ ] Performance benchmarks met
- [ ] Environment variables configured
- [ ] Database migrations applied
- [ ] SSL certificates valid

### ✅ Deployment
- [ ] Docker images built and tagged
- [ ] Kubernetes manifests applied
- [ ] Health checks passing
- [ ] Load balancer configured
- [ ] CDN configured (if applicable)
- [ ] Monitoring alerts set up

### ✅ Post-Deployment
- [ ] Smoke tests passing
- [ ] Performance monitoring active
- [ ] Error tracking configured
- [ ] Backup strategy implemented
- [ ] Rollback plan ready
- [ ] Documentation updated

## Performance Optimization

### Build Optimization
- Enable webpack tree shaking
- Use dynamic imports for code splitting
- Optimize bundle sizes with compression
- Implement caching strategies

### Runtime Optimization
- Enable gzip compression
- Use CDN for static assets
- Implement service workers for caching
- Optimize images and assets

### Monitoring
- Set up application performance monitoring (APM)
- Configure error tracking and alerting
- Monitor resource usage and scaling
- Track user experience metrics

This production-ready setup provides a complete CI/CD pipeline with containerization, Kubernetes deployment, monitoring, and optimization strategies for your microfrontend architecture! 