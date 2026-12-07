# NTBTECH | Proxmox Infrastructure Automation & CI/CD

A portfolio of infrastructure engineering examples combining Ansible, Terraform, Jenkins, Azure DevOps and Packer.

## Engineering examples

| Area | Demonstrated capability |
|---|---|
| Ansible provisioning | Proxmox REST API requests, token injection, asynchronous task polling, VM ID checks, Linux and Windows VM creation. |
| Cloud-init templates | Ubuntu cloud-image preparation, checksum verification in the second template example, storage validation and VM cloning. |
| Terraform discovery | Proxmox node discovery using the BPG provider and Azure remote state configuration. |
| Terraform provisioning | Declarative VM clone, CPU, memory, storage, networking, cloud-init, SSH public-key input and lifecycle protection. |
| Jenkins | Repository checkout, AWX API launch, job polling and result-based pipeline gates. |
| Azure DevOps | Agent setup, infrastructure validation, security scanning, Terraform planning and simulated deployment approval. |
| Packer | Validation example, not a complete production image factory. |
| Floci | Local cloud-service emulation deployment examples; not actual AWS or Azure resource provisioning. |

## Repository structure

- Root playbooks: API tests, VM creation, automation tooling, agent setup, backups and health checks.
- `playbooks/`: templates, Jenkins provisioning and cloud emulation.
- `terraform/`: discovery and VM provisioning examples.
- `packer/`: validation configuration.
- `scripts/`: automation and DevSecOps validation helpers.
- `Jenkinsfile` and `azure-pipelines-*.yml`: pipeline definitions.

## Illustrative architecture

```mermaid
flowchart TD
  G[Git repository] --> J[Jenkins]
  G --> D[Azure DevOps]
  J --> A[AWX / Ansible]
  D --> T[Terraform plan]
  A --> P[Example Proxmox cluster]
  T --> P
  T --> S[Azure state backend]
```

## Configuration prerequisites

- Supply `PROXMOX_API_URL`, `PROXMOX_API_USER`, `PROXMOX_API_TOKEN_ID`, `PROXMOX_API_TOKEN_SECRET`, and `PROXMOX_CA_PATH` through a private execution environment for REST API playbooks. The CA path must point to your trusted local CA file; TLS validation remains enabled.
- Terraform expects its provider endpoint and API token through the execution environment. Supply your own Azure backend settings and credentials securely. The backend account name and all infrastructure settings are demonstration values. Provide your own SSH public key using the declared `ssh_public_key` variable privately. Regenerate the Terraform dependency lock file during initialization.
- Configure Jenkins credential IDs, Azure DevOps secret variables, agent pool, repository URL, and AWX job template ID for your isolated test environment. Azure DevOps service principal inputs are environment variables, not committed values.
- Review template IDs, VM IDs, datastore names, bridge names, ISO names and all network examples before running anything. Backup wrappers require separately provisioned scripts and scoped sudo privileges. The deployment approval pipeline is a simulation; no actual deployment follows its approval step.
- Review all privileges and runtime output. The Floci examples mount the Docker socket and require a trusted isolated host. Do not expose the services or treat this as a hardened production deployment.

## Public portfolio safety and validation

This is a sanitized engineering example, not the original private infrastructure configuration. Example addresses use the documentation-only `192.0.2.0/24` network; `example.com` is a reserved example domain. Loopback and wildcard binding addresses are standard protocol values, not private network identifiers. Some conventional service labels and NTBTECH branding are intentionally retained.

Private credentials, certificates, configuration exports and state are not included. Do not use the illustrative network or identifiers for a real deployment. Replace placeholders only in a separate private working copy. Use an explicit inventory and `--limit` for playbooks targeting `all`; review before running any task that changes systems. Never commit execution logs or secrets. These examples were statically reviewed and YAML-parsed after redaction; they were not deployed or integration-tested in the sanitized environment.
