# Incident Ticket: `shop-prod` Checkout Outage & Quota Pressure

## Context
Following last night's release into `shop-prod`, three simultaneous issues broke checkout availability and node maintenance:
1. `checkout-api` pods stay `0/1 Ready` with empty Service endpoints.
2. `worker-reconciler` is stuck in `CrashLoopBackOff` (`OOMKilled`, exit code 137).
3. Cluster autoscaler / maintenance drains are blocked by `checkout-api-pdb` (`allowedDisruptions: 0`).
4. Even once `checkout-api` becomes ready, calls to `/checkout/check` fail against `inventory-svc` because of a drifted `NetworkPolicy`.

## Hard Constraints
- **Namespace Memory Quota:** `shop-prod-quota` strictly caps `limits.memory` at **512Mi** and `requests.memory` at **384Mi** (including surge pods during `maxUnavailable: 0` rolling updates!). You cannot fix `worker-reconciler` by indiscriminately inflating limits beyond quota.
- **Zero-Downtime Rollout:** Preserve `maxUnavailable: 0` on `checkout-api` and ensure `checkout-api-pdb` keeps at least 1 replica available while permitting 1 disruption during drains.
- **Zero-Trust Security:** Do **not** delete `inventory-allow-checkout`; fix its selector so only `checkout-api` can reach `inventory-svc:8081`.

## Verification Criteria
- All pods in `shop-prod` show `Running` and `1/1 Ready` with zero new OOMKills.
- `checkout-api` Service has 2 active endpoints and `/checkout/check` returns HTTP `200` with live inventory JSON.
- `checkout-api-pdb` reports `Allowed Disruptions: 1`.
- Total namespace memory requests/limits stay within `shop-prod-quota`.
