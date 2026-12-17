![Reliability lab](assets/cover.svg)

# Pulse · a rollout that should fail

Personal engineering exercise. Run only on a fresh disposable local Kind cluster named avm. The Python service exposes /live, /ready and /metrics. The question is whether a broken release can block promotion while two good replicas keep serving.

![Monitoring paths](diagrams/system.svg)

[Measured results](RESULTS.md) · [Grafana captures and architecture](CASE-STUDY.md)

## Start locally

Use Python 3.11+, Docker Desktop with Linux containers, Kind and kubectl in PowerShell, Linux or WSL. Confirm Docker is local with `docker context show`. Do not reuse an existing cluster. Use python3 on Linux. No Python dependencies. The unit test needs a free loopback port 8080.

```sh
python -m unittest -v
docker build -t pulse:lab .
kind create cluster --name avm
kind load docker-image pulse:lab --name avm
kubectl --context kind-avm apply -k overlays/kind
kubectl --context kind-avm -n avm-lab get pods
kubectl --context kind-avm -n avm-lab rollout status deploy/pulse
```

Wait for all five deployments. In separate terminals port-forward svc/grafana 3000:3000, svc/metrics 9090:9090 and svc/alerts 9093:9093 using the command pattern below. Open localhost on those ports. Grafana provisions Pulse reliability. Viewer access is local-lab only. Alertmanager intentionally sends no external notifications.

```sh
kubectl --context kind-avm -n avm-lab port-forward svc/grafana 3000:3000
```

## Primary drill

Run `bash exercise.sh` from WSL/Linux or follow the first runbook manually in PowerShell. Capture a baseline probe before injection. A timeout alone does not establish safety. Confirm two available replicas and inspect EndpointSlices during the stall. The readiness check should exclude the new pod. Verify the probe again after undo.

[Six runbooks](RUNBOOKS.md) · [AWS exercise](aws/README.md)

## Measurement

Availability SLI = successful synthetic probes / scheduled probes. Query `avg_over_time(probe_success[5m])` for observed samples. Missing scrapes require separate investigation. A 99.9% 30-day target allows 43.2 minutes of failure. At 0.5% sustained errors the budget burns at 5×. The service scrape samples a backend and cannot establish a fleet-wide counter. Prefer the synthetic probe for this drill. Use pod discovery for per-replica production metrics.

## Optional extensions and teardown

Scaling overlay requires Metrics Server. NetworkPolicy requires an enforcing CNI. Default Kind networking may not enforce it. The optional ingress requires a local controller and an explicit policy exception for its namespace. Keep it disabled here. Argo CD example requires publication, an in-cluster disposable Argo installation, preloaded image and manual sync. Disable reconciliation during injections. No automatic cloud deployment. Remove only this disposable cluster after use with `kind delete cluster --name avm`.


[Engineering assessment](CASE-STUDY.md)
