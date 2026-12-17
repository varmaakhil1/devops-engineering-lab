# Pulse reliability lab

Personal lab · Reviewed 2026-12-17

Can a rollout fail without interrupting traffic to healthy replicas?

**Stack** · Python · Kind · Kustomize · Prometheus · Grafana

Tested on a disposable Kind cluster. Failed readiness, crashes and memory exhaustion left two replicas available. Dependency and latency drills triggered alerts. CPU demand drove scaling from two to four replicas.

[GitHub repository](https://github.com/varmaakhil1/devops-engineering-lab)

## Recovery exercise

The application uses a rolling update with zero unavailable replicas. A readiness failure stalled the rollout. A dependency fault instead passed readiness and failed the end-to-end probe. Those outcomes call for different alerts.

![Conceptual diagram · Recovery exercise](diagrams/system.svg)

## Application metrics

The local metrics endpoint exposes a request count, an error count and cumulative elapsed seconds. This is one replica at a single instant.

![Local capture · Application metrics](screenshots/metrics.png)

## Failures visible to a client

Grafana shows two probe failures. The closed dependency failed quickly. The delayed 503 took about 350 ms. Kubernetes readiness alone did not catch either failure.

![Local capture · Failures visible to a client](screenshots/incident.png)

## Alert delivery

Alertmanager received EndpointFailed. The local receiver had no external notification integration.

![Local capture · Alert delivery](screenshots/alerts.png)

## After rollback

Probe success returned to one. The rolling error fraction still includes the failed samples. A one-minute rate and a point-in-time probe answer different questions.

![Local capture · After rollback](screenshots/recovery.png)

## Architecture assessment

The following trade-offs are a current engineering assessment. Proposed checks describe future work unless execution is recorded above.

### Requirements

A release must make progress without removing the last healthy endpoint.

### Technology selection

Kind gives the exercise a real scheduler and endpoint controller. A process-only test is faster but cannot demonstrate rollout gating.

### Decision and alternative

A rolling update with zero unavailable replicas trades extra capacity for continuity. A blue/green switch would need two full environments.

### Data consistency

Counters restart with pods. Service-level scraping can switch replicas. Use external probes to measure availability and pod discovery to compare instances.

### Deployment, signals and scaling

Prometheus scraped the application, the Blackbox probe and itself. Grafana displayed four panels. CPU pressure triggered the HPA. A manual Argo CD sync against an isolated Git snapshot corrected replica drift from three to two. The production-style public Git URL is untested.

### Security and recovery

Keep the lab isolated. No production credentials, persistent customer data or external notifications are required. Rebuild disposable state from manifests. Export any evidence before teardown.

### Limits and next steps

Single-node exercise. No multi-zone failure, durable storage recovery, external paging or enforced network isolation was demonstrated. The service scrape is a sample, not a per-pod aggregate.
