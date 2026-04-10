#!/bin/bash
NAMESPACE="locust"

echo "Creating namespace..."
kubectl get ns "$NAMESPACE" >/dev/null 2>&1 || kubectl create ns "$NAMESPACE"

# Restored: Strict parity with your cloud Istio setup
kubectl label ns "$NAMESPACE" istio-injection=enabled --overwrite

echo "Creating ConfigMap from locustfile.py..."
kubectl -n "$NAMESPACE" create configmap locustfile-config \
  --from-file=locustfile.py=./locust/locustfile.py \
  --dry-run=client -o yaml | kubectl apply -f -

echo "Applying Locust Deployment and Service..."
kubectl apply -f ./locust/locust-ui.yaml

echo "Waiting for Locust pod to be ready..."
kubectl -n "$NAMESPACE" rollout status deploy/locust --timeout=300s

echo ""
echo "========================================================"
echo "✅ Locust deployed successfully with Istio!"
echo "Because 'kind' nodes are Docker containers, a NodePort won't bind to localhost automatically."
echo "To access the Locust UI, run this command in a new terminal:"
echo "kubectl port-forward -n locust svc/locust-ui 8089:8089"
echo ""
echo "Then, open your browser to: http://localhost:8089"
echo "========================================================"