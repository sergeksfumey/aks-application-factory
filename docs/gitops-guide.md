# GitOps Operational Guide

## Deployment Workflow

Standard deployment (new image version):
1. Developer pushes code to GitHub feature branch
2. CI pipeline builds, tests, scans container image
3. CI pipeline publishes image to ACR with commit SHA tag
4. CI pipeline updates deployment.yaml in GitOps repo with new image tag
5. FluxCD detects change within 1 minute
6. FluxCD applies updated manifest to correct namespace
7. Kubernetes rolling update completes (zero downtime)
8. Notification Controller alerts team channel on success/failure

Emergency rollback:
1. Identify last known good Git commit: git log gitops/apps/<team>/
2. Revert: git revert <bad-commit-sha>
3. Push: git push origin main
4. FluxCD applies reverted state within 5 minutes
5. Document rollback in incident record

## Manual Override (Break-Glass)

When FluxCD reconciliation must be temporarily suspended:
1. Suspend FluxCD for specific resource: flux suspend kustomization team-a
2. Apply manual change: kubectl apply -f ...
3. Investigate and fix root cause
4. Update GitOps manifest to reflect correct desired state
5. Resume FluxCD: flux resume kustomization team-a
6. Verify reconciliation succeeds: flux get kustomization team-a

IMPORTANT: Manual changes without suspending FluxCD will be overwritten on next reconciliation cycle.

## New Application Onboarding

1. Create namespace manifest: gitops/apps/<team>/namespace.yaml
2. Create deployment manifest: gitops/apps/<team>/deployment.yaml
3. Create HPA manifest: gitops/apps/<team>/hpa.yaml
4. Create service and ingress: gitops/apps/<team>/service.yaml
5. Add Kustomization to: gitops/clusters/prod/apps/<team>.yaml
6. Submit PR -- platform team reviews and merges
7. FluxCD deploys on merge to main

## Drift Detection

If someone applies a manual change:
1. FluxCD detects drift within 5 minutes (next reconciliation)
2. FluxCD reverts manual change to match Git desired state
3. Notification Controller alerts on drift detection
4. Platform team investigates: was this an authorised emergency change?
5. If authorised: update GitOps manifest to persist the change
6. If unauthorised: investigate as potential security event
