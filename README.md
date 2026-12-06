# Deploy 2048 on Amazon EKS using AWS Fargate

A hands-on DevOps project that deploys the 2048 web game to Amazon EKS, runs the application Pods on AWS Fargate, and exposes the game to the internet through an AWS Application Load Balancer (ALB).

> **Project status:** The application was successfully deployed and tested in a browser during the hands-on exercise. The repository is a documentation and configuration record of that implementation. Export the live Kubernetes resources from your cluster before treating the YAML files as the exact deployed configuration.

## Architecture

![Project architecture](docs/architecture.png)

### Request flow (when someone opens the game)

1. A user opens the public DNS name of the Application Load Balancer.
2. The ALB receives the HTTP request.
3. The ALB forwards the request to a healthy target in its target group.
4. The target group uses **IP targets**, so it sends traffic directly to a healthy application Pod IP.
5. The 2048 application container responds, and the response returns to the user's browser.

The Kubernetes Service gives the application a stable in-cluster identity and helps the AWS Load Balancer Controller discover the backend endpoints. With ALB target type `ip`, do not assume that the request is proxied through the Service's NodePort.

### Management flow (how the ALB gets created)

1. A Kubernetes Ingress describes the external access that is wanted.
2. The AWS Load Balancer Controller watches the Ingress.
3. The controller uses AWS permissions provided through IAM Roles for Service Accounts (IRSA).
4. The controller calls AWS APIs to create and configure the ALB, listeners, rules, target group and related resources.
5. The controller keeps the AWS resources aligned with the Kubernetes configuration.

Ingress is configuration; it is not a network hop carrying user traffic.

## Technologies used

- Amazon EKS — managed Kubernetes control plane
- AWS Fargate — serverless compute for Kubernetes Pods
- Kubernetes — Deployment, Pods, Service, Namespace and Ingress
- AWS Application Load Balancer — public entry point
- AWS Load Balancer Controller — connects Kubernetes Ingress resources to AWS load-balancing resources
- IAM, OIDC and IRSA — workload identity and AWS permissions
- Helm — installs and manages the AWS Load Balancer Controller
- PowerShell, AWS CLI, `kubectl` and `eksctl` — command-line tools used during setup

## Environment used

| Setting | Value |
|---|---|
| AWS Region | `ap-southeast-2` (Sydney) |
| EKS cluster | `demo-cluster` |
| Application namespace | `game-2048` |
| Application Deployment | `deployment-2048` |
| Application Service | `service-2048` |
| Ingress | `ingress-2048` |
| Application replicas | 5 |
| Fargate profile for app | `game-2048` |
| Controller namespace | `kube-system` |
| Controller Helm release | `aws-load-balancer-controller` |
| Controller chart version used | `3.7.1` |
| ALB target type | `ip` |

Names and versions above describe the environment used in the exercise. Your own environment may differ.

## Repository layout

```text
eks-fargate-2048-game/
├── README.md
├── .gitignore
├── LICENSE
├── docs/
│   ├── architecture.png
│   └── troubleshooting.md
├── kubernetes/
│   └── README.md
├── iam/
│   └── README.md
├── scripts/
│   ├── export-resources.ps1
│   └── verify-deployment.ps1
└── .github/
    └── workflows/
        └── README.md
```

The live Kubernetes YAML files are intentionally exported from the cluster rather than recreated from memory. Follow `kubernetes/README.md` to save the exact Deployment, Service, Ingress and TargetGroupBinding resources.

## Prerequisites

Install and configure:

- An AWS account with permission to create/manage the required EKS, IAM, EC2 networking and Elastic Load Balancing resources.
- AWS CLI.
- `kubectl`.
- `eksctl`.
- Helm.
- A GitHub account and Git.

Use the correct AWS region in every command. This project used `ap-southeast-2`.

## Connect kubectl to the cluster

Run in Windows PowerShell:

```powershell
aws eks update-kubeconfig --name demo-cluster --region ap-southeast-2
kubectl get nodes
```

The nodes shown for Fargate workloads are Kubernetes representations of Fargate compute; they are not ordinary EC2 worker nodes that you manage.

## Inspect the deployed resources

```powershell
kubectl get namespaces
kubectl get fargateprofiles --cluster demo-cluster --region ap-southeast-2
kubectl get deployments,pods,services,ingress -n game-2048 -o wide
kubectl get pods -n kube-system -o wide
kubectl get targetgroupbinding -n game-2048
```

If your version of `eksctl` does not support the `get fargateprofiles` command shown above, use:

```powershell
eksctl get fargateprofile --cluster demo-cluster --region ap-southeast-2
```

## Export the actual Kubernetes configuration

From the repository root, run:

```powershell
.\scripts\export-resources.ps1
```

This saves the live resources to `kubernetes/`. Review the generated files before committing them. They may contain environment-specific values such as resource identifiers, internal addresses and account-specific ARNs. Do not commit secrets, credentials, private keys or kubeconfig files.

## Verify the application

```powershell
.\scripts\verify-deployment.ps1
```

To get the ALB hostname:

```powershell
kubectl get ingress ingress-2048 -n game-2048
```

Open the ADDRESS value in a browser. The hostname can change if the Ingress/ALB is recreated.

## Key concepts learned

- A container packages an application and its runtime dependencies.
- A Pod is the Kubernetes unit in which one or more containers run.
- A Deployment manages the desired number of application replicas.
- A Service provides a stable way to discover application Pods.
- An Ingress describes external HTTP/HTTPS routing.
- The AWS Load Balancer Controller watches Kubernetes resources and configures AWS load-balancing resources.
- Fargate supplies compute for selected Pods without requiring the user to manage EC2 worker nodes.
- IRSA associates a Kubernetes ServiceAccount with an AWS IAM role so a workload can obtain temporary AWS credentials.
- Helm installs and manages Kubernetes applications using charts and releases.

## Troubleshooting notes

See [docs/troubleshooting.md](docs/troubleshooting.md) for issues encountered during this project, including region mismatch, controller IAM permissions and Ingress reconciliation.

## Security notes

- Never commit AWS access keys, secret keys, passwords, private keys, personal access tokens or your kubeconfig.
- Do not upload the contents of `~/.aws/credentials`.
- The controller IAM policy is not the same thing as the IAM permissions of the human/operator account.
- The Fargate Pod execution role and the controller's IRSA role have different purposes.
- Review all exported YAML and JSON files before making the repository public.
- Use GitHub Actions OIDC rather than long-lived AWS access keys if you later automate deployments from GitHub.

## Future improvements

1. Add a GitHub Actions workflow for validation and deployment.
2. Provision the EKS cluster, Fargate profiles, IAM roles and networking with Terraform.
3. Add monitoring, logging and alerting.
4. Add HTTPS with an ACM certificate and an appropriate DNS name.
5. Document cost controls and cleanup steps.
6. Add a rollback and disaster-recovery procedure.

## Cleanup and cost awareness

AWS resources such as EKS clusters, Application Load Balancers, NAT Gateways and related networking resources can incur charges while they exist. Before deleting anything, inspect dependencies and make sure you no longer need the environment. Delete resources in a planned order and verify the resulting AWS bill.

## Author

Add your name, GitHub profile and LinkedIn profile here if you want them displayed publicly.
