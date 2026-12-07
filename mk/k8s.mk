#-- Kubernetes & Connectivity --

k8s-install: ## Install Kubernetes on VMs via Ansible
	sleep 20
	cd init/ansible && ansible-playbook playbooks/setup-k8s.yml

kubeconfig: ## Fetch and merge Kubeconfigs (Contexts: paris, newyork)
	./scripts/fetch_kubeconfigs.sh

cilium-install: ## Install Cilium and connect clusters (Cluster Mesh)
	cd init/cilium && ./install.sh

certs-generate: ## Generate shared CA for Cilium Cluster Mesh
	./scripts/generate_clustermesh_ca.sh

dns-local: ## Update local /etc/hosts with CP Public IPs
	./scripts/update_local_hosts.sh

gateway-patch: ## Patch Gateway services with fixed NodePorts (30080, 30443)
	@echo "Patching Paris Gateway Service..."
	kubectl patch svc -n kube-system cilium-gateway-cilium-gateway --context paris --type='json' -p='[{"op": "replace", "path": "/spec/ports/0/nodePort", "value": 30080}, {"op": "replace", "path": "/spec/ports/1/nodePort", "value": 30443}]' || true
	@echo "Patching New York Gateway Service..."
	kubectl patch svc -n kube-system cilium-gateway-cilium-gateway --context newyork --type='json' -p='[{"op": "replace", "path": "/spec/ports/0/nodePort", "value": 30080}, {"op": "replace", "path": "/spec/ports/1/nodePort", "value": 30443}]' || true

gateway-api-install: ## Install Gateway API CRDs (v1.2.0)
	@echo "Installing Gateway API CRDs..."
	kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.2.0/standard-install.yaml --context paris
	kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.2.0/standard-install.yaml --context newyork
