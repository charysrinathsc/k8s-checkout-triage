CLUSTER_NAME := shop-prod-cluster

.PHONY: up down reset status

up:
	@kind get clusters | grep -qx "$(CLUSTER_NAME)" || kind create cluster --name "$(CLUSTER_NAME)" --config kind-config.yaml
	kubectl config use-context "kind-$(CLUSTER_NAME)"
	kubectl apply -f manifests/
	@echo ""
	@echo "Cluster ready. Open Headlamp and select context: kind-$(CLUSTER_NAME) (namespace: shop-prod)"

reset:
	kubectl config use-context "kind-$(CLUSTER_NAME)"
	kubectl delete namespace shop-prod --ignore-not-found --wait=true
	kubectl apply -f manifests/

status:
	kubectl -n shop-prod get pods,svc,endpoints,pdb,networkpolicy,resourcequota

down:
	kind delete cluster --name "$(CLUSTER_NAME)"
