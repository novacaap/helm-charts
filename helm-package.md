# Helm package and Index novacaap

```
helm package novacaap
mv novacaap-* docs
helm repo index docs --url https://novacaap.github.io/helm-charts/
```

# Add Helm Repo

```
helm repo add novacaap https://novacaap.github.io/helm-charts/
helm search repo novacaap
```
