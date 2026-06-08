# Cloud-Native Application Factory (AKS + GitOps)

[![Case Study](https://img.shields.io/badge/Live%20Case%20Study-sergeksfumey.com-0A66C2?style=flat&logo=google-chrome&logoColor=white)](https://sergeksfumey.com/projects/cloudnative-application-factory)
[![Architecture](https://img.shields.io/badge/Architecture-AKS%20%2B%20GitOps-7B2D8B?style=flat)]()
[![GitOps](https://img.shields.io/badge/GitOps-FluxCD%20v2-blue?style=flat)]()
[![Compliance](https://img.shields.io/badge/FinOps-Kubecost%20%C2%B7%20Namespace%20Governance-green?style=flat)]()

> **Design Study** -- Independent architecture exercise for enterprise Kubernetes environments. Not associated with a production deployment.

Declarative Git-driven microservice delivery on Azure Kubernetes Service with FluxCD GitOps, NGINX ingress routing, Horizontal Pod Autoscaling, and per-namespace FinOps governance via Kubecost.

---

## Architecture Diagram

```mermaid
flowchart TD
    subgraph CI["Source and CI Layer"]
        Dev["Developer\nPush to GitHub"]
        Pipeline["Azure DevOps CI Pipeline\nBuild · Test · Scan"]
        ACR["Azure Container Registry\nVersioned immutable images"]
    end

    subgraph GitOps["GitOps Control Plane"]
        GitRepo["GitOps Repository\nKubernetes manifests\nSingle source of truth"]
        Flux["FluxCD v2\nSource · Kustomize · Helm\nNotification controllers"]
    end

    subgraph AKS["Azure Kubernetes Service (AKS)"]
        subgraph NS["Namespace Multi-Tenancy"]
            TeamA["team-a namespace\nTeam A workloads"]
            TeamB["team-b namespace\nTeam B workloads"]
            Platform["platform namespace\nShared services"]
        end
        NGINX["NGINX Ingress Controller\nPath and host routing\nTLS termination"]
        HPA["Horizontal Pod Autoscaler\nCPU-based scaling\n2-10 replicas"]
        CA["Cluster Autoscaler\nNode pool elasticity"]
    end

    subgraph Observability["Observability and FinOps"]
        Monitor["Azure Monitor\nContainer Insights"]
        Kubecost["Kubecost\nNamespace cost allocation\nFinOps governance"]
    end

    Dev -->|git push| Pipeline
    Pipeline -->|build and publish| ACR
    Pipeline -->|update manifest| GitRepo
    GitRepo -->|continuous reconciliation| Flux
    Flux -->|apply desired state| AKS
    ACR -->|image pull| AKS
    NGINX --> TeamA
    NGINX --> TeamB
    HPA --> TeamA
    HPA --> TeamB
    CA --> AKS
    AKS --> Monitor
    AKS --> Kubecost
```

---

## Executive Summary

Architected a cloud-native application delivery platform on Microsoft Azure enabling standardised microservices deployment, GitOps-driven operations, automated CI/CD workflows, dynamic workload scaling, and centralised operational governance across multi-team enterprise environments.

The platform combines AKS with Azure CNI, FluxCD v2 GitOps orchestration, Azure DevOps CI pipelines, Azure Container Registry, NGINX Ingress, Kubernetes-native autoscaling, Azure Monitor, and Kubecost FinOps governance.

---

## Architecture Principles

- Declarative infrastructure and deployments -- desired state defined in Git, enforced automatically
- GitOps-driven governance -- Git as the single source of truth for all deployment state
- Automation-first delivery -- manual deployment steps eliminated from the standard path
- Immutable deployment practices -- versioned container images, new versions not modified instances
- Namespace-based workload isolation -- team boundaries enforced through Kubernetes governance
- Separation of CI and CD -- build pipelines and deployment orchestration independently governed
- Centralised observability -- operational and cost visibility unified across all namespaces
- Developer self-service within governed boundaries -- teams control deployments within guardrails
- Security at platform layer -- workload identity, secrets management, network policies built in

---

## Architecture Layers

### 1. Source and CI Layer
Azure DevOps CI pipelines with GitHub source control:
- Automated container image builds on source code commits
- CI validation: unit tests, static analysis, container security scanning
- Immutable image tagging: commit SHA + semantic version
- Image publishing to ACR with RBAC-controlled pull authorisation

CI/CD separation: CI builds and publishes images only -- never deploys to Kubernetes directly. Deployment state governed exclusively by FluxCD via GitOps repository.

### 2. GitOps Control Plane
FluxCD v2 (GitOps Toolkit) for declarative Kubernetes state management:
- Source Controller: monitors GitOps repository for manifest changes
- Kustomize Controller: applies environment-specific manifest overlays
- Helm Controller: manages Helm release lifecycle
- Notification Controller: deployment status alerts to Teams/Slack

Operational model:
- Continuous reconciliation: cluster state matched to Git declared state
- Drift detection: manual changes detected and corrected automatically
- Rollback: revert a Git commit to restore previous deployment state
- Audit trail: every deployment traceable to a specific Git commit

### 3. Kubernetes Platform Layer
AKS configuration:

| Component | Configuration | Rationale |
|---|---|---|
| Network Plugin | Azure CNI | Native VNet integration, pod-level NSG support |
| Node Pools | VM Scale Sets | Dynamic scaling, availability zone distribution |
| Authentication | Azure RBAC + Kubernetes RBAC | Unified identity governance via Entra ID |
| Workload Identity | Azure Workload Identity | Secretless pod authentication to Azure services |
| Private Cluster | Optional | API server private endpoint for production |

Namespace architecture:

| Namespace | Purpose | Access Boundary |
|---|---|---|
| team-a | Team A application workloads | Team A developers only |
| team-b | Team B application workloads | Team B developers only |
| platform | Shared platform services | Platform engineering team |
| monitoring | Observability stack | Platform engineering team |
| flux-system | FluxCD controllers | Platform engineering team only |

Security controls:
- Azure Workload Identity: secretless pod authentication to Key Vault, ACR, Azure APIs
- Kubernetes RBAC: namespace-scoped role bindings, no cross-namespace privilege escalation
- Azure Key Vault CSI: secure secrets injection without environment variable exposure
- Network policies: pod-level east-west traffic control within and between namespaces

### 4. Networking and Access Layer
NGINX Ingress Controller for centralised routing:
- Single Azure Load Balancer public IP for all cluster ingress
- Path-based and host-based routing to backend services
- TLS termination via cert-manager integration
- Rate limiting and connection control
- Internal LoadBalancer for private-facing services (VNet only)
- ClusterIP for microservice-to-microservice internal communication

### 5. Scaling and Performance Layer
Two-tier elasticity model:

HPA (pod scaling):
- CPU utilisation threshold: 50% triggers scale-out
- Minimum replicas: 2 (high availability)
- Maximum replicas: 10 (runaway prevention)
- Custom metrics support via KEDA for event-driven scaling

Cluster Autoscaler (node scaling):
- Adds nodes when pod scheduling blocked by insufficient capacity
- Removes underutilised nodes during low-demand periods
- VM Scale Sets integration for elastic node pool expansion

### 6. Observability and FinOps Layer
Azure Monitor and Container Insights:
- Cluster-level metrics: node CPU, memory, disk, network
- Pod and container performance monitoring across all namespaces
- Centralised log collection from all cluster components
- Alert rules: cluster health, pod restart patterns, resource thresholds

Kubecost FinOps governance:
- Namespace-level cost allocation: financial visibility per team and application
- Showback model: cost visibility without direct chargeback billing friction
- Budget alerts: notify teams approaching namespace cost limits
- Cost efficiency recommendations: oversized workload identification
- Historical trend analysis: capacity planning and FinOps reporting

---

## Design Decisions

### ADR-001 -- GitOps over Traditional Deployment Pipelines
**Decision:** FluxCD declarative reconciliation replacing pipeline-driven Kubernetes deployment
**Rationale:** Traditional pipelines deploying directly to Kubernetes create imperative models with limited auditability and no drift correction. FluxCD makes Git the single source of truth -- every change traced to a commit, drift automatically corrected.
**Trade-off:** Reconciliation latency (1-5 minutes). Mitigated through Notification Controller status alerts to development teams.

### ADR-002 -- Separation of CI and CD
**Decision:** Azure DevOps (CI) and FluxCD (CD) as independent systems with separate audit trails
**Rationale:** Combining build and deployment in a single pipeline creates security risk -- a compromised CI pipeline can directly modify production. Independent systems create separate security boundaries and audit trails for each lifecycle phase.
**Trade-off:** Additional operational complexity. Justified by security and governance improvement.

### ADR-003 -- Azure CNI over Kubenet
**Decision:** Azure CNI with native VNet IP assignment for all pods
**Rationale:** Azure CNI enables pod-level NSG enforcement, direct Azure service integration without NAT, and consistent network policy application. Kubenet masquerades pod traffic -- limiting enterprise network security governance.
**Trade-off:** Higher IP address consumption. Mitigated through careful VNet CIDR planning.

### ADR-004 -- Namespace-Based Multi-Tenancy
**Decision:** Team isolation through Kubernetes namespace governance + scoped RBAC
**Rationale:** Without isolation, teams in a shared cluster can interfere with each other's workloads. Namespace RBAC, resource quotas, and network policies enforce boundaries while preserving shared cluster efficiency.
**Trade-off:** Namespace isolation is a soft security boundary. Hard isolation requires OPA/Gatekeeper or separate clusters.

### ADR-005 -- Azure Workload Identity over Service Principals
**Decision:** Federated workload identity replacing credential-based service principal auth
**Rationale:** Service principal credentials in pods create secret management overhead and credential exposure risk. Workload Identity provides secretless, short-lived token authentication -- eliminating credentials entirely for pod-to-Azure-service authentication.
**Trade-off:** Requires Entra ID federated identity configuration per service account.

### ADR-006 -- Kubecost for FinOps
**Decision:** Kubecost namespace-level cost allocation alongside Azure Monitor
**Rationale:** Azure Monitor provides operational metrics but not workload-level financial attribution. Kubecost creates financial accountability per team and enables optimisation decisions unavailable in traditional VM hosting.
**Trade-off:** Kubecost estimates based on resource requests -- not actual Azure billing. Reconcile against Azure Cost Management for accurate reporting.

---

## Technologies

| Category | Technologies |
|---|---|
| Kubernetes Platform | Azure Kubernetes Service (AKS) · Azure CNI · VM Scale Sets |
| GitOps | FluxCD v2 (Source · Kustomize · Helm · Notification) |
| CI/CD | Azure DevOps · GitHub |
| Container Registry | Azure Container Registry (ACR) |
| Networking | NGINX Ingress Controller · Azure Load Balancer |
| Workload Identity | Azure Workload Identity · Azure Key Vault CSI Driver |
| Scaling | Horizontal Pod Autoscaler · Cluster Autoscaler · Metrics Server |
| Observability | Azure Monitor · Container Insights |
| FinOps | Kubecost |
| Automation | PowerShell · Azure CLI · kubectl · Helm |

---

## Repository Structure
```
aks-application-factory/
├── terraform/
│   ├── modules/
│   │   ├── aks-cluster/
│   │   └── acr/
│   └── environments/
│       └── prod/
├── gitops/
│   ├── clusters/
│   │   └── prod/
│   │       ├── flux-system/
│   │       └── apps/
│   └── apps/
│       ├── team-a/
│       └── team-b/
├── manifests/
│   ├── namespaces/
│   ├── rbac/
│   ├── network-policies/
│   └── hpa/
├── pipelines/
│   ├── ci-pipeline.yml
│   └── gitops-update.yml
├── docs/
│   ├── architecture.md
│   ├── gitops-guide.md
│   └── finops-governance.md
└── scripts/
    ├── bootstrap-flux.sh
    └── onboard-team-namespace.sh
```
---

## Future Evolution

- Service mesh (Istio or Linkerd) for mutual TLS, advanced traffic management, service-level observability
- Progressive delivery via Flagger -- Canary and Blue-Green with automated metric-based rollback
- Policy-as-Code via OPA/Gatekeeper for admission control guardrails
- Defender for Containers for runtime threat detection and image vulnerability scanning
- Multi-cluster federation for geographic distribution and disaster recovery
- AI-assisted scaling via Azure Monitor intelligent alerting and predictive autoscaling

---

*Part of the [sergeksfumey](https://github.com/sergeksfumey) infrastructure architecture portfolio · [sergeksfumey.com](https://sergeksfumey.com)*
