$ErrorActionPreference = "Stop"

$Namespace = "game-2048"
$OutputDir = Join-Path $PSScriptRoot "..\kubernetes"

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

Write-Host "Exporting live Kubernetes resources from namespace '$Namespace'..."

kubectl get namespace $Namespace -o yaml | Out-File -Encoding utf8 (Join-Path $OutputDir "namespace.yaml")
if ($LASTEXITCODE -ne 0) { throw "Failed to export namespace." }

kubectl get deployment deployment-2048 -n $Namespace -o yaml | Out-File -Encoding utf8 (Join-Path $OutputDir "deployment.yaml")
if ($LASTEXITCODE -ne 0) { throw "Failed to export Deployment." }

kubectl get service service-2048 -n $Namespace -o yaml | Out-File -Encoding utf8 (Join-Path $OutputDir "service.yaml")
if ($LASTEXITCODE -ne 0) { throw "Failed to export Service." }

kubectl get ingress ingress-2048 -n $Namespace -o yaml | Out-File -Encoding utf8 (Join-Path $OutputDir "ingress.yaml")
if ($LASTEXITCODE -ne 0) { throw "Failed to export Ingress." }

kubectl get targetgroupbinding -n $Namespace -o yaml | Out-File -Encoding utf8 (Join-Path $OutputDir "targetgroupbinding.yaml")
if ($LASTEXITCODE -ne 0) {
    Write-Warning "Could not export TargetGroupBinding. It may not exist or the installed CRDs may differ."
}

Write-Host ""
Write-Host "Export complete. Review the YAML files before committing them to GitHub."
Write-Warning "Do not commit Secrets, credentials, kubeconfig files, private keys or tokens."
