# Kubernetes resources

The live Deployment, Service, Ingress and TargetGroupBinding YAML should be exported from the running cluster. This avoids accidentally publishing guessed or outdated manifests.

From the repository root, run:

```powershell
.\scripts\export-resources.ps1
```

The script writes these files into this directory:

- `namespace.yaml`
- `deployment.yaml`
- `service.yaml`
- `ingress.yaml`
- `targetgroupbinding.yaml` (if present)

Review the files before committing. Exported resources can contain generated metadata such as UIDs, timestamps, resource versions, internal IPs and AWS resource identifiers. These are not usually needed to recreate an object. For a clean reusable deployment, remove generated metadata and keep the intended `apiVersion`, `kind`, `metadata.name`, `metadata.namespace`, labels, annotations and `spec`.

Do not commit Secret objects or credentials. This project does not require publishing Kubernetes Secrets.
