#!/bin/bash
# bootstrap-flux.sh -- Bootstrap FluxCD v2 on AKS cluster
# Prerequisites: kubectl configured, flux CLI installed, GitHub PAT available

set -euo pipefail

CLUSTER_NAME="${1:-aks-factory-prod}"
RESOURCE_GROUP="${2:-rg-aks-factory-prod}"
GITHUB_USER="${3:-sergeksfumey}"
GITHUB_REPO="${4:-aks-application-factory}"
GITHUB_BRANCH="${5:-main}"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"; }

log "=== FLUX BOOTSTRAP ==="
log "Cluster: $CLUSTER_NAME | Repo: $GITHUB_USER/$GITHUB_REPO"

# Get AKS credentials
log "Getting AKS credentials"
az aks get-credentials --resource-group "$RESOURCE_GROUP" --name "$CLUSTER_NAME" --overwrite-existing

# Verify flux CLI
flux version --client

# Bootstrap FluxCD
log "Bootstrapping FluxCD v2"
flux bootstrap github \
  --owner="$GITHUB_USER" \
  --repository="$GITHUB_REPO" \
  --branch="$GITHUB_BRANCH" \
  --path="./gitops/clusters/prod" \
  --personal \
  --token-auth

log "Verifying FluxCD installation"
flux check

log "=== FLUX BOOTSTRAP COMPLETE ==="
log "FluxCD is now reconciling from: github.com/$GITHUB_USER/$GITHUB_REPO"
log "Monitor: flux get all -A"
