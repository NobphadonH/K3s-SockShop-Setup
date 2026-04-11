### Deploy SockShop, Victoria TSDB, Agent in local (using http://local-victoriametrics:8428 as tsdb url)

# Deploy Victoria TSDB
```bash
docker-compose up -d --build
```

# Create Kind Cluster
```bash
kind create cluster --name kind-sock-shop-cluster
```
# Deploy SockShop
```bash
bash ./deploy_sockshop.sh
```
# Deploy Victoria TSDB
```bash
bash ./deploy_vmagent.sh
```

# Deploy locust
```bash
bash ./deploy_locust.sh
```

# Run locust load
```bash
kubectl port-forward -n locust svc/locust-ui 8089:8089 > /dev/null 2>&1 & \
sleep 2 && \
curl -sS -X POST "http://localhost:8089/swarm" -d "user_count=100" -d "spawn_rate=5" && \
kill $!
```