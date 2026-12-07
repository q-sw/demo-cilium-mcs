#-- Demo Application --

app-build: ## Build and Push Docker image
	cd app && docker build -t $(IMAGE_NAME) . && docker push $(IMAGE_NAME)
	@echo "Image pushed: $(IMAGE_NAME)"

app-deploy-global: ## Deploy app with Global Service (Annotation)
	helm upgrade --install demo-app ./app/chart \
		--kube-context paris \
		--set image.repository=$(shell echo $(IMAGE_NAME) | cut -d: -f1) \
		--set image.tag=$(shell echo $(IMAGE_NAME) | cut -d: -f2) \
		--set clusterName=paris \
		-f ./app/chart/values-global-service.yaml
	helm upgrade --install demo-app ./app/chart \
		--kube-context amsterdam \
		--set image.repository=$(shell echo $(IMAGE_NAME) | cut -d: -f1) \
		--set image.tag=$(shell echo $(IMAGE_NAME) | cut -d: -f2) \
		--set clusterName=amsterdam \
		-f ./app/chart/values-global-service.yaml

app-deploy-mcs: ## Deploy app with MCS API (ServiceExport)
	helm upgrade --install demo-app ./app/chart \
		--kube-context paris \
		--set image.repository=$(shell echo $(IMAGE_NAME) | cut -d: -f1) \
		--set image.tag=$(shell echo $(IMAGE_NAME) | cut -d: -f2) \
		--set clusterName=paris \
		-f ./app/chart/values-mcs.yaml
	helm upgrade --install demo-app ./app/chart \
		--kube-context amsterdam \
		--set image.repository=$(shell echo $(IMAGE_NAME) | cut -d: -f1) \
		--set image.tag=$(shell echo $(IMAGE_NAME) | cut -d: -f2) \
		--set clusterName=amsterdam \
		-f ./app/chart/values-mcs.yaml
