# Repository structure

```
.
├── platform/      Root module 1: VPC, IAM, EKS, ECR (+ RDS, ElastiCache, SQS, DynamoDB when wired)
├── addons/        Root module 2: in-cluster Helm addons (ingress-nginx, metrics-server, ArgoCD,
│                  External Secrets, observability, self-healing). Reads platform state via remote state.
├── modules/       Reusable modules, one folder per concern: main.tf, variables.tf, outputs.tf
├── k8s-base/      Cluster-level manifests applied outside Helm (e.g. ClusterSecretStore)
├── scripts/       Helper shell scripts
├── .github/workflows/  terraform-{dev,prod}.yml (platform), addons-{dev,prod}.yml, self-healing.yml
├── compose.yaml   Local stack
└── DEPLOYMENT.md  Deployment guide (pt-BR)
```

## Rules
- `platform/` and `addons/` are separate root modules with separate state. `addons` depends on `platform` outputs, never the reverse. Apply `platform` first.
- Logic goes in `modules/<name>/`; root modules only wire modules together and pass variables.
- `addons/` has a single environment: its values live in `addons/terraform.tfvars` (loaded automatically, no `-var-file`). `platform/` still takes `-var-file=environments/dev.tfvars`. Do not hardcode environment values in modules.
- Every module has `main.tf`, `variables.tf`, `outputs.tf` (`versions.tf` only when it needs extra providers).
- Module folder names use snake_case (`external_secrets`). Resource names derive from `var.project_name`.
- Application manifests belong to the service/GitOps repos, not here. ArgoCD `applications` are passed as variables.
- Docs about SLO, runbook, DR and architecture go in `docs/` (create it if missing).
