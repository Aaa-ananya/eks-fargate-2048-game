# Troubleshooting notes

These are the main issues encountered while building this project and what they taught us.

## 1. Wrong AWS region

**Symptom:** EKS commands failed when pointed at `ap-southeast-1`.

**Cause:** The cluster was created in `ap-southeast-2` (Sydney), not `ap-southeast-1` (Singapore).

**Lesson:** The AWS region is part of the resource identity. Use the same region when updating kubeconfig and when running EKS/eksctl commands.

## 2. IAM policy missing a controller action

**Symptom:** The AWS Load Balancer Controller received `AccessDenied` for `elasticloadbalancing:DescribeListenerAttributes`.

**Cause:** The policy initially downloaded from an older controller release did not include the action required by the installed controller version.

**Resolution used:** The policy was replaced with the matching newer official controller policy, and a new default IAM policy version was created.

**Lesson:** The controller's IAM policy must match the controller version. When upgrading the controller, review the official policy instructions for that release.

## 3. Ingress ADDRESS was initially empty

**Symptom:** `kubectl get ingress` did not initially show an ALB hostname.

**Cause:** The controller had not successfully reconciled the Ingress yet. Controller permissions and webhook readiness were part of the troubleshooting.

**Resolution:** After fixing the IAM permission and confirming the webhook service had endpoints, the controller successfully reconciled the Ingress and target group binding.

**Lesson:** Creating an Ingress object does not instantly create a working ALB. The controller must be healthy, authorized and able to reconcile the resource.

## 4. Browser connection timeout

**Symptom:** The ALB address did not work while the Ingress was still being reconciled.

**Cause:** The load balancer and target configuration were not yet ready.

**Resolution:** Wait for successful reconciliation, confirm the Ingress ADDRESS, inspect target health and then test the hostname.

## Useful inspection commands

```powershell
kubectl describe ingress ingress-2048 -n game-2048
kubectl get events -n game-2048 --sort-by=.lastTimestamp
kubectl get pods -n kube-system -o wide
kubectl get deployment aws-load-balancer-controller -n kube-system
kubectl get endpoints aws-load-balancer-webhook-service -n kube-system
kubectl get targetgroupbinding -n game-2048
```
