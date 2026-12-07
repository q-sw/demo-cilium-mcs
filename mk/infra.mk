#-- Infrastructure (Terraform) --

infra-init: ## Initialize Terraform
	cd $(TF_DIR) && terraform init

infra-create: infra-init ## Create GCP infrastructure (VPC, VMs)
	cd $(TF_DIR) && terraform apply -var="project_id=$(PROJECT_ID)" -auto-approve

infra-destroy: ## Destroy GCP infrastructure
	cd $(TF_DIR) && terraform destroy -var="project_id=$(PROJECT_ID)" -auto-approve

infra-stop: ## Stop all K8s VMs to save costs
	@echo "Stopping instances with tag 'k8s-node'..."
	gcloud compute instances stop $$(gcloud compute instances list --filter="tags.items=k8s-node" --format="value(name,zone)" | awk '{print $$1 " --zone=" $$2}') --project $(PROJECT_ID)

infra-start: ## Start all K8s VMs
	@echo "Starting instances with tag 'k8s-node'..."
	gcloud compute instances start $$(gcloud compute instances list --filter="tags.items=k8s-node" --format="value(name,zone)" | awk '{print $$1 " --zone=" $$2}') --project $(PROJECT_ID)
