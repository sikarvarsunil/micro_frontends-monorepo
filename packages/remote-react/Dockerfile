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