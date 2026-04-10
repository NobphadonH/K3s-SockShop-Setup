#!/bin/bash

NAMESPACE="sock-shop"

echo "Creating namespace..."
kubectl get ns "$NAMESPACE" >/dev/null 2>&1 || kubectl create ns "$NAMESPACE"

echo "Applying sock-shop manifests..."
kubectl apply -n "$NAMESPACE" -f https://raw.githubusercontent.com/microservices-demo/microservices-demo/master/deploy/kubernetes/complete-demo.yaml

echo "Waiting for session-db to patch read-only filesystem bug..."
until kubectl -n "$NAMESPACE" get deploy session-db >/dev/null 2>&1; do
  sleep 1
done
kubectl patch deployment session-db -n "$NAMESPACE" -p '{"spec":{"template":{"spec":{"volumes":[{"name":"data-dir","emptyDir":{}}],"containers":[{"name":"session-db","volumeMounts":[{"name":"data-dir","mountPath":"/data"}]}]}}}}'

echo "Updating MongoDB images for local compatibility..."
until kubectl -n "$NAMESPACE" get deploy carts-db >/dev/null 2>&1; do
  sleep 1
done
kubectl -n "$NAMESPACE" set image deploy/carts-db carts-db=mongo:4.4

until kubectl -n "$NAMESPACE" get deploy orders-db >/dev/null 2>&1; do
  sleep 1
done
kubectl -n "$NAMESPACE" set image deploy/orders-db orders-db=mongo:4.4

echo "Waiting for terminating pods to disappear..."
while kubectl -n "$NAMESPACE" get pods 2>/dev/null | grep -q Terminating; do
  sleep 2
done

echo "Sock-shop deployed to kind cluster successfully!"