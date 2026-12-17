#!/usr/bin/env bash
set -euo pipefail
k(){ kubectl --context kind-avm -n avm-lab "$@"; }
k rollout status deployment/pulse --timeout=150s
k set env deployment/pulse FAULT=unready
trap 'k rollout undo deployment/pulse' EXIT
if k rollout status deployment/pulse --timeout=30s; then exit 1; fi
test "$(k get deployment pulse -o jsonpath='{.status.availableReplicas}')" -ge 2
k get pods
k rollout undo deployment/pulse
trap - EXIT
k rollout status deployment/pulse --timeout=120s
k port-forward svc/pulse 18080:8080 &
pid=$!
trap 'kill "$pid"' EXIT
curl -fsS --retry 8 --retry-connrefused http://127.0.0.1:18080/ready
