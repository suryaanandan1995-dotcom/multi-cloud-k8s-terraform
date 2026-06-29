# Cluster Bootstrap (Helm)

After a cluster is provisioned with Terraform and your kubeconfig points at
it, install a small, common baseline of cluster add-ons with Helm. This keeps
every cluster — EKS, GKE, or AKS — consistent regardless of cloud.

The default baseline installs:

- **metrics-server** — powers `kubectl top` and the Horizontal Pod Autoscaler.
- **ingress-nginx** — a portable ingress controller so app manifests are
  identical across clouds (instead of cloud-specific ingress objects).

## Prerequisites

- A working `kubeconfig` (run the `*_kubeconfig_command` output from Terraform).
- `helm` >= 3.12 and `kubectl` installed.

## Install

```bash
# 1. metrics-server
helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/
helm upgrade --install metrics-server metrics-server/metrics-server \
  --namespace kube-system \
  --values values-metrics-server.yaml

# 2. ingress-nginx
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  --values values-ingress-nginx.yaml
```

## Uninstall

```bash
helm uninstall ingress-nginx -n ingress-nginx
helm uninstall metrics-server -n kube-system
```
