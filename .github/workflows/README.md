# GitHub Actions (future enhancement)

GitHub Actions automation is intentionally not enabled yet.

A safe next step is to add a workflow that validates Kubernetes YAML on pull requests. After that, deployment automation can be added using GitHub's OIDC federation with AWS.

Avoid storing long-lived AWS access keys in the repository. If deployment automation is added, scope its IAM role to only the actions and resources it needs.
