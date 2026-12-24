# Tech stack and conventions

## Terraform
- Terraform `>= 1.5.0` in `required_version`. CI pins `1.15.0`; keep CI and local versions in sync.
- Providers: `aws ~> 5.0` in `platform`, `aws ~> 6.28` + `kubernetes ~> 2.0` + `helm ~> 2.0` in `addons`. Do not bump majors without checking every module.
- Backend: S3 with `use_lockfile = true` (no DynamoDB lock). The `key` is `placeholder` in code and injected at init:
  `terraform init -backend-config="key=<root>/<env>/terraform.tfstate"`. Never hardcode a real key.
- `.terraform.lock.hcl` is gitignored in this repo; keep it that way unless the team decides otherwise.
- Format and validate before finishing: `terraform fmt -recursive && terraform validate` (run `init -backend=false` for validation without credentials).
- Variables: always set `type` and `description`; mark credentials `sensitive = true`. Prefer variables over literals; add outputs for anything another root module or workflow consumes.
- Use `for_each` over `count` for named collections. Tag resources with project and environment.
- Section headers use the existing `####` comment banner style.

## Secrets and security
- Never commit credentials, `.tfvars` with secrets, tokens or state. Secrets reach Terraform via `TF_VAR_*` from GitHub Actions secrets.
- Runtime secrets are served by External Secrets Operator from AWS; do not put them in Kubernetes manifests or Helm values in plain text.
- Least privilege for IAM: one role/policy per service, scoped to its own queue, table or secret ARN. No `*` resources unless unavoidable and commented.
- Restrict public exposure with `lb_allowed_cidrs`; databases and caches stay in private subnets.
- Encrypt data at rest (RDS, SQS, DynamoDB, S3) by default.

## CI/CD (GitHub Actions)
- Workflows trigger on `main` (single branch, single environment). PRs run `init`, `validate` and `plan` only. `apply` runs only on push or `workflow_dispatch`, using the saved plan artifact.
- Path filters must include every module a workflow depends on (e.g. addons also watch `modules/observability/**`).
- Pin action versions (`@v4`). Keep the plan/apply split and the `tfplan` artifact.

## Observability and reliability
- Stack: kube-prometheus-stack, Loki (logs dos servicos via OTel Collector, sem Promtail), OTel Collector, Alertmanager (Slack, PagerDuty), self-healing Lambda triggering GitHub Actions.
- Alert rules in `modules/observability/rules/`, dashboards in `dashboards/`. Prioritize `donation-service` SLIs (availability, p95/p99 latency, SQS publish errors).
- Self-healing actions must be idempotent and rate-limited.
