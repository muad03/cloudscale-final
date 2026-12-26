#!/usr/bin/env bash
# Run once, before "terraform init".
# Creates the storage account that keeps the Terraform state file.
set -euo pipefail

LOCATION="${1:-polandcentral}"
RESOURCE_GROUP="muad-aladl-tfstate-rg"
STORAGE_ACCOUNT="tfstatemuad3719"

az group create --name "$RESOURCE_GROUP" --location "$LOCATION" --output table

az storage account create \
  --name "$STORAGE_ACCOUNT" \
  --resource-group "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --sku Standard_LRS \
  --allow-blob-public-access false \
  --output table

KEY=$(az storage account keys list --resource-group "$RESOURCE_GROUP" \
  --account-name "$STORAGE_ACCOUNT" --query "[0].value" --output tsv)

az storage container create --name tfstate \
  --account-name "$STORAGE_ACCOUNT" --account-key "$KEY" --output table
