# Microfrontend Monorepo

This is a microfrontend monorepo using Webpack 5 Module Federation with React and Angular applications.

## Project Structure

- **host**: Main React application that consumes remote components
- **remote-react**: React microfrontend exposing a remote component
- **remote-angular**: Angular microfrontend exposing a remote component
- **shared-ui**: Shared UI components used across microfrontends

## Prerequisites

- Node.js (v16 or higher)
- Yarn package manager

## Installation

```bash
yarn install
```

## Development

To start all applications in development mode:

```bash
yarn dev
```

This will start:
- Host app on http://localhost:3000
- Remote React app on http://localhost:3001
- Remote Angular app on http://localhost:4200

## Individual Commands

### Host Application
```bash
yarn workspace host start
yarn workspace host build
```

### Remote React Application
```bash
yarn workspace remote-react start
yarn workspace remote-react build
```

### Remote Angular Application
```bash
yarn workspace remote-angular start
yarn workspace remote-angular build
```

## Architecture

- **Module Federation**: Uses Webpack 5 Module Federation for microfrontend architecture
- **Shared Dependencies**: React and React-DOM are shared as singletons
- **Dynamic Loading**: Remote components are loaded dynamically with React.lazy()
- **TypeScript**: All applications use TypeScript for type safety

## Key Features

- ✅ Module Federation configuration
- ✅ Shared dependencies management
- ✅ Dynamic remote component loading
- ✅ TypeScript support
- ✅ Hot module replacement
- ✅ Production builds
- ✅ Monorepo workspace management 