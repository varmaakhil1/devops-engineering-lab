# Pulse validation · 17 December 2026

This personal exercise used a disposable single-node Kind cluster under Ubuntu WSL2. Docker Engine 29.1.3, Kind 0.30.0, Kubernetes and kubectl 1.34.0 and 1.34.2 respectively. The container used a local test tag. No cloud services were provisioned.

## What the service check missed

A rollout that cannot become ready left the old replicas serving. A different release became ready while returning errors to users. Only the external request probe detected the second failure. This distinction matters for release gates. Readiness is necessary but does not demonstrate a successful transaction.

| Fault | Measured result | After mitigation |
|---|---|---|
| Unready revision | Rollout timed out after 25 seconds. Two endpoints were ready and one was excluded. | Previous revision restored, probe 1 |
| Exit on start | Two restarts observed on new pod, termination reason Error. Two replicas available. | Rollback completed, probe 1 |
| Memory pressure | 96 MiB allocation under a 64 Mi limit. Two restarts and OOMKilled observed. | Rollback completed, probe 1 |
| Dependency | Loopback connection failure produced HTTP 502. Probe 0. EndpointFailed reached Alertmanager. | Rollback completed, probe 1 |
| Delayed failure | HTTP 503. Blackbox measured 0.353 s and probe 0. EndpointFailed reached Alertmanager. | Rollback completed, probe 1 |
| CPU | Two busy pods sampled at 251 millicores each. HPA observed 502% of request against a 65% target and four replicas became ready. | Removed HPA, rolled back and restored two replicas, probe 1 |

Scaling down after the CPU test was manual. Automatic downscale and multi-node failover were not tested. No external notifications were configured. The monitoring receiver and dashboards were local. Raw metrics are per replica. Rolling rates can remain elevated after the endpoint recovers.

[Recorded graphs and metrics](CASE-STUDY.md) · [Fault instructions](RUNBOOKS.md)

## Repeat the checks

1. Follow the [cluster setup](README.md) using the supplied image. If Kind reports a missing digest for an already pulled multi-platform monitoring image, import only the local architecture. On Linux AMD64 with the default single-node lab, use `docker image save --platform linux/amd64 prom/prometheus:v3.5.0 | docker exec -i avm-control-plane ctr -n k8s.io images import --platform linux/amd64 -`. Substitute the image tag as needed. This workaround is specific to disposable Kind nodes.
2. Wait for all five deployments. Forward the monitoring ports in separate terminals. Verify Prometheus targets pulse, monitor and blackbox are up, then inspect probe_success and lab_requests_total. Open Grafana and select Pulse reliability. Check the rules page for EndpointFailed. Use the runbooks one at a time. For dependency and slow, wait at least 30 seconds after rollout before inspecting Alertmanager. Verify three successful five-second probe samples after each undo.
3. For autoscaling, first enable a working Metrics Server. This local run used v0.8.0 with kubelet certificate verification disabled only inside the disposable lab due to Kind certificates. Do not copy that exception to production. Verify `kubectl --context kind-avm -n avm-lab top pods`. Apply overlays/scaling in place of overlays/kind, inject cpu and watch the HPA and deployment. Allow a full metrics interval. Remove only the test HPA before undo and restore the replica count to two.
4. For GitOps, install Argo CD Core in the isolated cluster and restrict the AppProject to the lab namespace and reviewed source. Preload the image. Point the example at an approved repository containing this overlay. Keep automatic sync disabled while injecting faults. Change the replica count to three, perform a manual sync and confirm two ready replicas and a healthy application. The local run used Core v3.2.3 with a temporary in-cluster Git snapshot of the overlay and base, an ephemeral signing key and a restricted project. The proposed public URL was only server dry-run validated. A manual sync restored two replicas and reported all 19 resources synced. No hosted integration was tested.
5. Stop forwards and remove the disposable cluster as described in the README. Check `kind get clusters` for removal. Keep no lab keys, controller state or snapshots in Git.

## Build provenance

The six drills, screenshots and GitOps exercise used the initial Python slim build. Trivy flagged 60 high-severity package occurrences across 18 vulnerability IDs. The reviewed Dockerfile uses a pinned Python Alpine base and upgrades packages during build. A second scan found no HIGH or CRITICAL findings on that Pulse image. On this updated build the primary readiness drill again blocked the new revision. Both replicas were available after rollback and the synthetic probe returned one. The other five drills were not repeated with the new base. The cluster was removed after testing. Rebuilds can change package versions, so retain the scan gate.
