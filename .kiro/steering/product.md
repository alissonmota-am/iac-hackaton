# Product: iac-hackaton (infrastructure for SolidaryTech)

This repo holds the Terraform and CI/CD that provision the AWS platform for SolidaryTech, the FIAP Hackathon Fase 5 project. The application code lives in the sibling repo `hackathon-DCLT`.

## Naming
The repo is `iac-hackaton`. Resource names use the `solidarytech-<env>` prefix and the Terraform state bucket is `solidarytech-terraform-state-<ACCOUNT_ID>`. No `toggle-master` names remain. Leftovers from the old project: `compose.yaml`, the ArgoCD `applications` and the alert/dashboard regexes still reference `auth-service`, `flag-service` and the other old services. Replace them with `ngo-service`, `donation-service` and `volunteer-service` only when asked.

## Target services (from hackathon-DCLT)
| Service | Data / messaging | Port |
|---|---|---|
| ngo-service | PostgreSQL `ngo_db` | 8081 |
| donation-service (critical hot path) | PostgreSQL `donation_db`, SQS | 8082 |
| volunteer-service | DynamoDB `SolidaryTechVolunteers` | 8083 |

## Principles
- `donation-service` is the most critical. Favor its reliability, latency and data integrity when sizing, alerting and ordering rollouts.
- Services stay independent: separate databases, separate IAM permissions (least privilege per service), no cross-service DB access.
- Educational project: prefer clear, demonstrable solutions over exotic ones. Mind FinOps (dev uses SPOT nodes, small instances).
- Documentation is in pt-BR (see `DEPLOYMENT.md`). Steering files and code comments may follow the language of the surrounding file.
