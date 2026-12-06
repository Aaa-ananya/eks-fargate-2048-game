# IAM, OIDC and IRSA

The AWS Load Balancer Controller needs permission to call AWS APIs so it can create and update load-balancing resources.

In this project, the controller ran using a Kubernetes ServiceAccount in `kube-system`, associated with the IAM role:

`AWSEKSLoadBalancerControllerRole`

The ServiceAccount-to-IAM-role association was configured using IRSA (IAM Roles for Service Accounts), backed by the cluster's OIDC identity provider.

## Important distinction

- **Fargate Pod execution role:** Used by the Fargate infrastructure for Pod execution tasks.
- **Controller IRSA role:** Used by the AWS Load Balancer Controller Pod to call the AWS APIs allowed by its attached IAM policy.
- **Your operator IAM identity:** The identity used when you run AWS CLI commands. It is separate from the controller's workload role.

## Policy version compatibility

Use the official AWS Load Balancer Controller installation instructions and IAM policy for the exact controller version you install. Do not blindly reuse an old policy with a newer controller.

Official documentation:
https://docs.aws.amazon.com/eks/latest/userguide/lbc-helm.html

Never put access keys, secret keys or other credentials in this repository.
