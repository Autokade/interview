#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${PROJECT_DIR}/.env"

# Replace with your desired names (Storage Account name must be globally unique, lowercase, 3-24 chars)
RG_NAME="${AZURE_RESOURCE_GROUP:-devops-interview-isc-rg}"
LOCATION="${AZURE_LOCATION:-indiasouthcentral}"
STORAGE_ACCOUNT="${AZURE_STORAGE_ACCOUNT:-devopsstorage${RANDOM}}"
CONTAINER_NAME="${AZURE_CONTAINER_NAME:-sample-blobs}"
SAMPLE_FILE="/tmp/sample.txt"

echo "Creating Resource Group: ${RG_NAME}..."
az group create --name "${RG_NAME}" --location "${LOCATION}"

echo "Creating Storage Account: ${STORAGE_ACCOUNT}..."
az storage account create \
  --name "${STORAGE_ACCOUNT}" \
  --resource-group "${RG_NAME}" \
  --location "${LOCATION}" \
  --sku Standard_LRS

echo "Creating Blob Container: ${CONTAINER_NAME}..."
az storage container create \
  --name "${CONTAINER_NAME}" \
  --account-name "${STORAGE_ACCOUNT}" \
  --auth-mode key

echo "Hello from Azure Blob Storage!" > "${SAMPLE_FILE}"

echo "Uploading sample.txt..."
az storage blob upload \
  --account-name "${STORAGE_ACCOUNT}" \
  --container-name "${CONTAINER_NAME}" \
  --name "sample.txt" \
  --file "${SAMPLE_FILE}" \
  --overwrite \
  --auth-mode key
rm -f "${SAMPLE_FILE}"

# Upsert Azure vars into .env without overwriting existing keys (e.g. DOCKERHUB_USER)
touch "${ENV_FILE}"
for pair in \
  "AZURE_RESOURCE_GROUP=${RG_NAME}" \
  "AZURE_STORAGE_ACCOUNT=${STORAGE_ACCOUNT}" \
  "AZURE_CONTAINER_NAME=${CONTAINER_NAME}"; do
  key="${pair%%=*}"
  if grep -qE "^${key}=" "${ENV_FILE}"; then
    tmp="$(mktemp)"
    awk -v k="${key}" -v p="${pair}" 'index($0, k "=") == 1 { print p; next } { print }' "${ENV_FILE}" > "${tmp}"
    mv "${tmp}" "${ENV_FILE}"
  else
    printf '%s\n' "${pair}" >> "${ENV_FILE}"
  fi
done
chmod 600 "${ENV_FILE}"
echo "Saved Azure config to ${ENV_FILE}"

echo "Done! To clean up after your interview, run:"
echo "  az group delete --name ${RG_NAME} --yes --no-wait"
