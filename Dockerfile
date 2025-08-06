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