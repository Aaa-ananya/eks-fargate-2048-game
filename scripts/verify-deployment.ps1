$ErrorActionPreference = "Continue"
$Namespace = "game-2048"

Write-Host "`n=== Application resources ==="
kubectl get deployment,pods,service,ingress -n $Namespace -o wide

Write-Host "`n=== Controller ==="
kubectl get deployment aws-load-balancer-controller -n kube-system
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller -o wide

Write-Host "`n=== Target group bindings ==="
kubectl get targetgroupbinding -n $Namespace

Write-Host "`n=== Ingress details ==="
kubectl describe ingress ingress-2048 -n $Namespace
