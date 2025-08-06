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