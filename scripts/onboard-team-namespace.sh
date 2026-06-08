#!/bin/bash
# onboard-team-namespace.sh -- Onboard a new team namespace with RBAC and network policies
# Usage: ./onboard-team-namespace.sh <team-name> <cost-center> <entra-group-id>

set -euo pipefail

TEAM_NAME="${1:?Team name required}"
COST_CENTER="${2:?Cost center required}"
ENTRA_GROUP="${3:?Entra ID group object ID required}"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"; }

log "=== TEAM NAMESPACE ONBOARDING: $TEAM_NAME ==="

# Create namespace
kubectl create namespace "$TEAM_NAME" --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace "$TEAM_NAME" team="$TEAM_NAME" cost-center="$COST_CENTER" --overwrite

# Apply resource quota
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: ResourceQuota
metadata:
  name: ${TEAM_NAME}-quota
  namespace: ${TEAM_NAME}
spec:
  hard:
    requests.cpu: "8"
    requests.memory: 16Gi
    limits.cpu: "16"
    limits.memory: 32Gi
    pods: "50"
    services: "10"
    persistentvolumeclaims: "10"
EOF

# Apply default network policy (deny-all)
cat <<EOF | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: ${TEAM_NAME}
spec:
  podSelector: {}
  policyTypes:
    - Ingress
    - Egress
EOF

# Create RBAC role and binding
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: ${TEAM_NAME}-developer
  namespace: ${TEAM_NAME}
rules:
  - apiGroups: ["", "apps", "autoscaling", "networking.k8s.io"]
    resources: ["deployments", "services", "ingresses", "horizontalpodautoscalers",
                "configmaps", "pods", "pods/log"]
    verbs: ["get", "list", "watch", "create", "update", "patch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: ${TEAM_NAME}-developers
  namespace: ${TEAM_NAME}
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: ${TEAM_NAME}-developer
subjects:
  - kind: Group
    name: ${ENTRA_GROUP}
    apiGroup: rbac.authorization.k8s.io
EOF

log "Namespace $TEAM_NAME onboarded successfully"
log "Resource quota, network policy, and RBAC applied"
log "Next: Create GitOps app manifest in gitops/apps/$TEAM_NAME/"
