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