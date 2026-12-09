# Working agreements for changes in this repo

## Safety (hard-to-reverse actions)
- Never run `terraform apply`, `destroy`, `state rm/mv`, `import`, or `-auto-approve` locally. Applies happen through GitHub Actions. Ask first if the user wants otherwise.
- Local checks allowed: `fmt`, `validate`, and `plan` only when the user confirms the target account and environment (dev vs prod).
- Always confirm the environment before touching `prod.tfvars` or `*-prod.yml`. Default to dev.
- Flag any plan that replaces or destroys stateful resources (RDS, DynamoDB, ElastiCache, SQS, S3 state) and suggest `prevent_lifecycle`/`deletion_protection`/backups for prod.
- AWS account `344258592914` and the state bucket are shared across repos. Do not change them without checking with the user.

## Making changes
- Keep changes minimal and scoped; no unrequested refactors or renames.
- Changing a module's inputs/outputs means updating both root modules that use it, plus `dev.tfvars` and `prod.tfvars`.
- Update `DEPLOYMENT.md` (pt-BR) when the deployment steps, secrets or prerequisites change.
- Cost impact: mention it when adding NAT gateways, larger node types, multi-AZ databases or retention changes.

## Verification before reporting done
1. `terraform fmt -check -recursive`
2. `terraform init -backend=false && terraform validate` in each affected root module
3. Confirm workflow YAML is valid and path filters cover the changed modules
