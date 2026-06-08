# FinOps Governance Guide

## Cost Allocation Model

Namespace labels drive Kubecost cost attribution:
- cost-center label: budget owner (finance mapping)
- team label: engineering team responsible for workload
- environment label: prod/staging/dev (environment cost split)

Example namespace labels:
  team: team-a
  cost-center: engineering-a
  environment: prod

## Budget Management

Monthly budget process:
1. Platform team sets namespace resource quotas (CPU/memory limits)
2. Kubecost maps resource consumption to estimated cost
3. Weekly cost report distributed to namespace owners
4. Budget alerts fire at 80% and 95% of monthly limit
5. Monthly reconciliation: Kubecost estimates vs Azure Cost Management actuals

Rightsizing recommendations:
- Kubecost identifies pods with consistently low utilisation
- Recommendation: reduce resource requests to better match actual usage
- Impact: reduces namespace cost allocation and frees cluster capacity
- Process: platform team reviews, team owner approves, manifest updated via GitOps

## Showback vs Chargeback

Current model: Showback (visibility without billing)
- Teams see their namespace cost allocation
- No direct financial charge to team budget
- Encourages cost awareness and optimisation without billing friction

Future model: Chargeback (direct billing)
- Namespace costs charged to team cost center via Azure Cost Management tags
- Requires finance system integration and budget governance process
- Recommended when FinOps maturity is established and teams have budget autonomy

## Cost Optimisation Levers

1. Right-size resource requests: match requests to actual 95th percentile usage
2. Scale down non-production namespaces outside business hours (KEDA cron scaling)
3. Use spot node pools for non-critical, fault-tolerant workloads
4. Enable cluster autoscaler scale-down for underutilised node pools
5. Use Azure Reserved Instances for baseline system node pool capacity
6. Archive or delete unused images from ACR (retention policy: 30 days)
