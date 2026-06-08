# Architecture Notes -- Cloud-Native Application Factory

## AKS Cluster Design

Node pools:
- System pool: 3 nodes (Standard_D4s_v5), availability zones 1/2/3, min 3 max 6
- Workload pool: 2+ nodes (Standard_D8s_v5), availability zones 1/2/3, min 2 max 20

Azure CNI IP planning:
- Max pods per node: 30 (Azure CNI default, configurable to 250)
- With 20 workload nodes at 30 pods each: 600 pod IPs required
- Subnet sizing: /22 minimum for 20-node workload pool (1024 IPs)
- Reserve additional IPs for node pool scaling headroom

Kubernetes version:
- Track N-1 from latest stable release
- Upgrade: blue-green node pool upgrade (surge upgrade)
- Maintenance window: Sunday 02:00 UTC

## FluxCD GitOps Model

Repository structure:
- clusters/prod/: cluster-level Flux configuration and app Kustomizations
- apps/: per-team application manifests (Deployments, Services, HPA, Ingress)
- Separation: platform team owns clusters/, app teams own apps/<team>/

Reconciliation intervals:
- GitRepository: 1 minute (detect new commits quickly)
- Kustomization: 5 minutes (apply changes)
- Health check timeout: 3 minutes

Rollback procedure:
1. git revert <commit-sha> in GitOps repo
2. git push -- FluxCD detects change within 1 minute
3. Kustomization applies reverted state within 5 minutes
4. No kubectl intervention required

## HPA Configuration

Default policy per namespace:
- CPU target: 50% utilisation before scale-out
- Memory target: 70% utilisation before scale-out
- Min replicas: 2 (HA -- one node failure tolerance)
- Max replicas: 10 (cost control ceiling)
- Scale-up: 2 pods per 60 seconds (controlled, not aggressive)
- Scale-down: 1 pod per 120 seconds, 300-second stabilisation window (prevent thrashing)

## Kubecost Configuration

Cost allocation labels:
- Namespace label: cost-center -- maps to budget owner
- Deployment label: team -- maps to engineering team
- Report frequency: daily namespace cost report via Azure DevOps scheduled pipeline

Budget thresholds:
- Warning: 80% of monthly namespace budget
- Alert: 95% of monthly namespace budget
- Notification: Teams webhook via Kubecost alert integration

Kubecost vs Azure Cost Management:
- Kubecost: namespace and workload granularity -- operational decisions
- Azure Cost Management: actual billed amounts -- finance reporting
- Reconcile monthly: Kubecost estimates vs ACM actuals
