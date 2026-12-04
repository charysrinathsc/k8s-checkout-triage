# k8s-checkout-triage

Local Kubernetes (`kind`) multi-service checkout cluster (`shop-prod` namespace) with seeded production faults for visual cluster inspection and remediation in **Headlamp** (or Lens / Freelens).

## Prerequisites

- Docker runtime running (`colima start` or Docker Desktop)
- `kind` and `kubectl`: `brew install kind kubectl`
- **Headlamp** desktop app: `brew install --cask headlamp`

## Quick Start

```bash
make up
```

This creates a local `kind` cluster named `shop-prod-cluster` (with kubeconfig context `kind-shop-prod-cluster`) and deploys the `shop-prod` manifests.

Open **Headlamp**, select `kind-shop-prod-cluster`, and filter by namespace **`shop-prod`**.

## Repository Structure

- `docs/outage-ticket.md` — Active outage report, resource quota constraints, and verification criteria.
- `kind-config.yaml` — Multi-node `kind` cluster topology (1 control-plane + 2 worker nodes).
- `manifests/01-namespace-quota.yaml` — Namespace and strict `512Mi` memory `ResourceQuota`.
- `manifests/02-inventory-svc.yaml` — Downstream inventory HTTP service.
- `manifests/03-checkout-api.yaml` — Checkout API Deployment, Service, and misconfigured PDB.
- `manifests/04-worker-reconciler.yaml` — Batch reconciler Deployment & ConfigMap hitting OOMKilled.
- `manifests/05-network-policy.yaml` — Zero-trust NetworkPolicy with label selector drift.

## Reset / Tear Down

```bash
make reset   # Re-apply broken baseline manifests
make down    # Delete the kind cluster
```
