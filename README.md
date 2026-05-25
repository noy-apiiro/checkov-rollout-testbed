# checkov-rollout-testbed

Synthetic repository of intentional **IaC** and **CI/CD pipeline** misconfigurations, used to exercise Apiiro's Managed Checkov coverage during the [LIM-29277](https://apiiro.atlassian.net/browse/LIM-29277) rollout.

> [!WARNING]
> Every file here is **intentionally insecure**. Do not copy patterns from this repo into real systems. No real credentials are present — all "secrets" are well-known AWS example values or obvious placeholders.

## Why this repo exists

LIM-29277 splits Managed Checkov's output into two separate finding shapes:

- IaC misconfigurations → `ProcessedIaCFinding` (with `IacFindingRiskTriggerSummary`)
- Pipeline misconfigurations → `ProcessedPipelineMisconfigurationFinding` (with `PipelineMisconfigurationFindingRiskTriggerSummary`)

This repo gives the rollout a fixture that exercises both halves at once, across every IaC and pipeline technology Checkov scans, so we can verify:

1. Findings land in the right `ProcessedFinding` subtype based on framework/technology
2. `is of type ProcessedIaCFinding` and `is of type ProcessedPipelineMisconfigurationFinding` ApiiroQL queries each return the expected slice
3. `is of type CodeFinding and provider = ManagedCheckov` returns **zero** rows after the FF flip
4. Risks open under the right risk-trigger collection (`riskTriggers` for IaC, `supplyChainRiskTriggers` for pipeline)
5. UI surfaces (SAST risks page, Supply Chain risks page, pipeline pages) show the correct counts before vs. after `FeatureFlag.CheckovProcessedFindings`

## Coverage matrix

### IaC misconfigurations (→ `ProcessedIaCFinding`)

| Technology | Path | Notable misconfigs |
|---|---|---|
| Terraform AWS | [`terraform/aws/`](terraform/aws/) | Public S3, unencrypted RDS, wide-open security groups, IMDSv1, wildcard IAM, weak password policy, unencrypted EBS, unencrypted SNS/SQS, single-region CloudTrail, plaintext ALB, weak CloudFront TLS, hardcoded creds in user-data, leaky Lambda |
| Terraform Azure | [`terraform/azure/`](terraform/azure/) | Storage TLS1.0 + public blobs, SQL allow-all firewall, weak Key Vault, AKS without RBAC, NSG SSH open, unencrypted Linux VM, weak Postgres, App Service no-HTTPS, Redis non-SSL |
| Terraform GCP | [`terraform/gcp/`](terraform/gcp/) | `allUsers` GCS bucket, allow-all firewall, no shielded VM, public Cloud SQL with no SSL, GKE with legacy ABAC + no shielded nodes |
| Terraform Kubernetes | [`terraform/kubernetes/`](terraform/kubernetes/) | Privileged pod, host namespaces, no resource limits, default SA cluster-admin |
| Terraform OCI | [`terraform/oci/`](terraform/oci/) | Public Object Storage, wide-open security list, no in-transit encryption |
| CloudFormation YAML | [`cloudformation/yaml/`](cloudformation/yaml/) | PublicReadWrite S3, no-encryption DynamoDB, wide-open SG, plaintext SSM param, plain-HTTP ALB, no-auth API Gateway |
| CloudFormation JSON | [`cloudformation/json/`](cloudformation/json/) | Wildcard IAM role, KMS key with `Principal: *` and no rotation |
| Kubernetes manifests | [`kubernetes/`](kubernetes/) | Privileged deployment, latest tags, docker.sock mount, world cluster-admin binding, base64 "secret", no-TLS ingress, NodePort |
| Helm chart | [`helm/myapp/`](helm/myapp/) | `latest` image, privileged container, hostNetwork/hostPID, plain-text creds in `values.yaml`, no resource limits, TLS-less ingress |
| Dockerfile | [`dockerfiles/`](dockerfiles/) | `:latest` base, root user, hardcoded creds in `ENV`, ADD from URL, `curl \| sh`, `HEALTHCHECK NONE`, copied private key, world-open port range |
| ARM template | [`arm/`](arm/) | Storage TLS1.0 + public blobs, weak Key Vault, weak App Service (no HTTPS, TLS1.0, FTPS) |
| Bicep | [`bicep/`](bicep/) | Storage TLS1.0 + public blobs, SQL allow-all firewall, AKS without RBAC |
| Ansible | [`ansible/`](ansible/) | Plaintext password, `chmod 777`, SELinux disabled, `curl -k \| bash`, PermitRootLogin, hardcoded AWS creds copied to disk |
| Serverless Framework | [`serverless/`](serverless/) | IAM `*:*`, plaintext env secrets, public Lambda URL, public S3, tracing/logs disabled, CORS `*` |
| OpenAPI | [`openapi/`](openapi/) | `http://` server, basic-auth scheme, empty global `security`, `/admin/exec` style endpoint |

### Pipeline misconfigurations (→ `ProcessedPipelineMisconfigurationFinding`)

| Technology | Path | Notable misconfigs |
|---|---|---|
| GitHub Actions | [`.github/workflows/`](.github/workflows/) | `pull_request_target` checking out PR head, script injection via `${{ github.event.* }}`, `permissions: write-all`, unpinned `@main` actions, hardcoded AWS keys, `curl \| bash`, `actions/checkout@master`, `workflow_run` re-trigger with secrets |
| GitLab CI | [`.gitlab/`](.gitlab/) | Hardcoded secrets in `variables`, `docker:dind` privileged, `curl -k \| sh`, `StrictHostKeyChecking=no`, `when: always` for prod deploy, `allow_failure: true` on build |
| Jenkins | [`jenkins/`](jenkins/) | Plaintext creds in `environment`, `sh "${userInput}"`, `curl -k \| bash`, `docker login -p`, `chmod 777`, plain `http://` git URL |
| Azure Pipelines | [`azure-pipelines/`](azure-pipelines/) | `persistCredentials: true`, echoing `System.PullRequest.Title`, `curl -k \| bash`, `setvariable` secret leak, role assignment to Owner, ssh `StrictHostKeyChecking=no` |
| CircleCI | [`.circleci/`](.circleci/) | `@volatile` orb, `:latest` Docker image, env-var creds, `curl -k \| bash`, plaintext docker login, ssh `StrictHostKeyChecking=no` |
| Bitbucket Pipelines | [`bitbucket/`](bitbucket/) | Eval of `$BITBUCKET_PR_TITLE`, plaintext docker login, `curl -k \| bash`, ssh `StrictHostKeyChecking=no`, `oidc: false` |
| Argo Workflows | [`argo-workflows/`](argo-workflows/) | Privileged container, host namespaces, docker.sock mount, default SA, `runAsUser: 0`, hardcoded AWS keys |
| Tekton | [`tekton/`](tekton/) | Privileged step, docker.sock mount, `:latest` images, hardcoded AWS keys, ssh `StrictHostKeyChecking=no` |

## Expected explorer-query outcomes after FF flip

| ApiiroQL | Expected |
|---|---|
| `select findings where is of type CodeFinding and provider = ManagedCheckov` | 0 results |
| `select findings where is of type ProcessedIaCFinding` | All Terraform/CFN/K8s/Helm/Dockerfile/ARM/Bicep/Ansible/Serverless/OpenAPI findings from this repo |
| `select findings where is of type ProcessedPipelineMisconfigurationFinding` | All GHA/GitLab/Jenkins/Azure-Pipelines/CircleCI/Bitbucket/Argo/Tekton findings from this repo |
| `select findings where is of type ProcessedIaCFinding and framework = Terraform` | The Terraform-only subset |

## Layout

```
checkov-rollout-testbed/
├── terraform/{aws,azure,gcp,kubernetes,oci}/   # IaC — Terraform
├── cloudformation/{json,yaml}/                  # IaC — CloudFormation
├── kubernetes/                                  # IaC — K8s manifests
├── helm/myapp/                                  # IaC — Helm chart
├── dockerfiles/                                 # IaC — Dockerfile
├── arm/                                         # IaC — ARM template
├── bicep/                                       # IaC — Bicep
├── ansible/                                     # IaC — Ansible
├── serverless/                                  # IaC — Serverless Framework
├── openapi/                                     # IaC — OpenAPI spec
├── .github/workflows/                           # Pipeline — GitHub Actions
├── .gitlab/                                     # Pipeline — GitLab CI
├── jenkins/                                     # Pipeline — Jenkinsfile
├── azure-pipelines/                             # Pipeline — Azure Pipelines
├── .circleci/                                   # Pipeline — CircleCI
├── bitbucket/                                   # Pipeline — Bitbucket Pipelines
├── argo-workflows/                              # Pipeline — Argo Workflows
└── tekton/                                      # Pipeline — Tekton
```

## Related

- LIM-29277 — Split IaC findings from SAST (this rollout)
- LIM-34504 — Create seed policies for IaC findings (blocked by 29277)
- DLV-37 — IaC release blockers (parent deliverable)
