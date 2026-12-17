# Incident exercises

Use the base overlay. Recover each drill before starting the next. CPU and memory faults belong only inside these resource-limited pods. Run commands in either shell.

## 1. Failed release

Expected: Rollout stalls with two older replicas available. Inspect availableReplicas, probe_success. Cause: Readiness stays false while liveness passes.

```sh
kubectl --context kind-avm -n avm-lab set env deployment/pulse FAULT=unready
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=30s
kubectl --context kind-avm -n avm-lab get deploy,pods,endpointslices
kubectl --context kind-avm -n avm-lab describe pods -l app=pulse
kubectl --context kind-avm -n avm-lab logs -l app=pulse --tail=15
```

Inspect Grafana before mitigation. Undo this single change and confirm the rollout completes, two replicas are ready and probe_success returns to 1 for three samples. If the deployment never changed, do not undo a different revision.

```sh
kubectl --context kind-avm -n avm-lab rollout undo deployment/pulse
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=120s
kubectl --context kind-avm -n avm-lab get pods
```

Prevention: Gate promotion on readiness and a service probe.

## 2. Application crash

Expected: New pod restarts with exit status 1. Inspect restartCount. Cause: Intentional process exit before bind.

```sh
kubectl --context kind-avm -n avm-lab set env deployment/pulse FAULT=crash
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=30s
kubectl --context kind-avm -n avm-lab get deploy,pods,endpointslices
kubectl --context kind-avm -n avm-lab describe pods -l app=pulse
kubectl --context kind-avm -n avm-lab logs -l app=pulse --tail=15
```

Inspect Grafana before mitigation. Undo this single change and confirm the rollout completes, two replicas are ready and probe_success returns to 1 for three samples. If the deployment never changed, do not undo a different revision.

```sh
kubectl --context kind-avm -n avm-lab rollout undo deployment/pulse
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=120s
kubectl --context kind-avm -n avm-lab get pods
```

Prevention: Validate startup configuration in CI.

## 3. CPU saturation

Expected: High CPU usage and possible probe delays. Inspect kubectl top pods with Metrics Server. Cause: A busy loop consumes the CPU quota.

```sh
kubectl --context kind-avm -n avm-lab set env deployment/pulse FAULT=cpu
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=30s
kubectl --context kind-avm -n avm-lab get deploy,pods,endpointslices
kubectl --context kind-avm -n avm-lab describe pods -l app=pulse
kubectl --context kind-avm -n avm-lab logs -l app=pulse --tail=15
```

Inspect Grafana before mitigation. Undo this single change and confirm the rollout completes, two replicas are ready and probe_success returns to 1 for three samples. If the deployment never changed, do not undo a different revision.

```sh
kubectl --context kind-avm -n avm-lab rollout undo deployment/pulse
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=120s
kubectl --context kind-avm -n avm-lab get pods
```

Prevention: Profile work and bound concurrency.

## 4. Memory pressure

Expected: New container shows OOMKilled. Inspect lastState and restartCount. Cause: 96 MiB allocation exceeds the 64 MiB limit.

```sh
kubectl --context kind-avm -n avm-lab set env deployment/pulse FAULT=memory
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=30s
kubectl --context kind-avm -n avm-lab get deploy,pods,endpointslices
kubectl --context kind-avm -n avm-lab describe pods -l app=pulse
kubectl --context kind-avm -n avm-lab logs -l app=pulse --tail=15
```

Inspect Grafana before mitigation. Undo this single change and confirm the rollout completes, two replicas are ready and probe_success returns to 1 for three samples. If the deployment never changed, do not undo a different revision.

```sh
kubectl --context kind-avm -n avm-lab rollout undo deployment/pulse
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=120s
kubectl --context kind-avm -n avm-lab get pods
```

Prevention: Bound allocations and load-test memory headroom.

## 5. Dependency connection failure

Expected: HTTP 502 while probes for readiness pass. Inspect lab_errors_total and probe_success. Cause: Connection to a closed loopback port fails.

```sh
kubectl --context kind-avm -n avm-lab set env deployment/pulse FAULT=dependency
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=30s
kubectl --context kind-avm -n avm-lab get deploy,pods,endpointslices
kubectl --context kind-avm -n avm-lab describe pods -l app=pulse
kubectl --context kind-avm -n avm-lab logs -l app=pulse --tail=15
```

Inspect Grafana before mitigation. Undo this single change and confirm the rollout completes, two replicas are ready and probe_success returns to 1 for three samples. If the deployment never changed, do not undo a different revision.

```sh
kubectl --context kind-avm -n avm-lab rollout undo deployment/pulse
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=120s
kubectl --context kind-avm -n avm-lab get pods
```

Prevention: Set timeouts and monitor dependency outcomes.

## 6. Latency and errors

Expected: HTTP 503 after about 350 ms. Inspect probe_duration_seconds and lab_errors_total. Cause: Injected delay precedes a failed response.

```sh
kubectl --context kind-avm -n avm-lab set env deployment/pulse FAULT=slow
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=30s
kubectl --context kind-avm -n avm-lab get deploy,pods,endpointslices
kubectl --context kind-avm -n avm-lab describe pods -l app=pulse
kubectl --context kind-avm -n avm-lab logs -l app=pulse --tail=15
```

Inspect Grafana before mitigation. Undo this single change and confirm the rollout completes, two replicas are ready and probe_success returns to 1 for three samples. If the deployment never changed, do not undo a different revision.

```sh
kubectl --context kind-avm -n avm-lab rollout undo deployment/pulse
kubectl --context kind-avm -n avm-lab rollout status deployment/pulse --timeout=120s
kubectl --context kind-avm -n avm-lab get pods
```

Prevention: Set a latency budget and alert on sustained errors.
