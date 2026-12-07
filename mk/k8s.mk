#-- Kubernetes & Connectivity --

ansible-deps: ## Install Ansible dependencies (collections and Python libs)
	@echo "Installing Ansible collections..."
	ansible-galaxy collection install google.cloud community.general ansible.posix
	@echo "Injecting required Python libraries into ansible-core via pipx..."
	pipx inject ansible-core google-auth requests

k8s-install: ansible-deps ## Install Kubernetes on VMs via Ansible
	sleep 20
	cd init/ansible && GCP_PROJECT=$(PROJECT_ID) ansible-playbook playbooks/setup-k8s.yml

kubeconfig: ## Fetch and merge Kubeconfigs (Contexts: paris, amsterdam)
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
	@echo "Patching Amsterdam Gateway Service..."
	kubectl patch svc -n kube-system cilium-gateway-cilium-gateway --context amsterdam --type='json' -p='[{"op": "replace", "path": "/spec/ports/0/nodePort", "value": 30080}, {"op": "replace", "path": "/spec/ports/1/nodePort", "value": 30443}]' || true

gateway-api-install: ## Install Gateway API CRDs (v1.2.0)
	@echo "Installing Gateway API CRDs..."
	kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.2.0/standard-install.yaml --context paris
	kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.2.0/standard-install.yaml --context amsterdam
