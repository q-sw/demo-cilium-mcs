include mk/common.mk
include mk/infra.mk
include mk/k8s.mk
include mk/app.mk

.PHONY: help default setup-all infra-init infra-create infra-destroy infra-stop infra-start ansible-deps k8s-install kubeconfig cilium-install certs-generate dns-local gateway-patch gateway-api-install app-build app-deploy-global app-deploy-mcs

help: ## Show this help
	@printf "Available targets:\n"
	@grep -h -E '^[1-9a-zA-Z_-]+:.*?## .*$$|(^#--)' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "\033[32m %-43s\033[0m %s\n", $$1, $$2}' \
		| sed -e 's/\[32m #-- /[33m/'

default: help

#-- All-in-One --

setup-all: infra-create k8s-install dns-local kubeconfig certs-generate gateway-api-install ## Run full setup (Infra -> K8s -> Cilium -> Gateway)
	@echo "Setup complete! You can now deploy the app with 'make app-deploy-global'"
