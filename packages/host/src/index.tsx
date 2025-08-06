// packages/host/src/index.tsx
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
