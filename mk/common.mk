# Shared Variables
PROJECT_ID ?= $(shell gcloud config get-value project)
IMAGE_NAME ?= europe-west9-docker.pkg.dev/qsw-main/qsw-docker/mcs-demo:latest
TF_DIR     := init/terraform
