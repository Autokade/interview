# Phase 4: Azure Blob Storage (`azure/`)

## What It Does
`setup_storage.sh` provisions an Azure Resource Group, a Storage Account, and a Blob Container, then uploads a sample text file.

## How It Works
1. Sets `RG_NAME="devops-interview-isc-rg"`, `LOCATION="indiasouthcentral"` (overrideable via `AZURE_RESOURCE_GROUP` / `AZURE_LOCATION`), `STORAGE_ACCOUNT="devopsstorage${RANDOM}"`, and `CONTAINER_NAME="sample-blobs"`.
2. Runs `az group create` to create the resource group.
3. Runs `az storage account create` with `Standard_LRS` SKU.
4. Runs `az storage container create` using `--auth-mode key`.
5. Uploads `sample.txt` with `az storage blob upload` and saves the Azure config to `.env` without overwriting existing keys.

## Usage
1. Sign in first:
   ```bash
   az login
   ```
2. Run the script:
   ```bash
   ./azure/setup_storage.sh
   ```
3. Clean up resources when done:
   ```bash
   az group delete --name devops-interview-isc-rg --yes --no-wait
   ```
