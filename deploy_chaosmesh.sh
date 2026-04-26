
echo "Adding chaos-mesh helm repo..."
helm repo add chaos-mesh https://charts.chaos-mesh.org
helm repo update

echo "Creating chaos-mesh namespace..."
kubectl create ns chaos-mesh --dry-run=client -o yaml | kubectl apply -f -

echo "Installing chaos-mesh..."
helm install chaos-mesh chaos-mesh/chaos-mesh -n chaos-mesh --set dashboard.create=true --set chaosDaemon.runtime=containerd  --set chaosDaemon.socketPath=/run/k3s/containerd/containerd.sock

echo "Chaos Mesh deployment script completed."