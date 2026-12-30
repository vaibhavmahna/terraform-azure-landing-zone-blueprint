# ☁️ Azure Landing Zone Blueprint (Terraform)

[![CI](https://img.shields.io/github/actions/workflow/status/vaibhavmahna/terraform-azure-landing-zone-blueprint/ci.yml?style=flat-square&label=CI)](https://github.com/vaibhavmahna/terraform-azure-landing-zone-blueprint/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](LICENSE)

A modular starting point for a secure Azure workload, built hub-and-spoke: private storage, segmented tiers, central logging, policy guardrails and a managed identity.

## What it builds

| Area | Resources |
| --- | --- |
| Hub and spoke | Hub network for shared services, peered with a workload spoke |
| Segmentation | `web`, `app` and `data` subnets, one NSG each: HTTPS from the tier in front only |
| Private connectivity | Blob private endpoint with a linked private DNS zone |
| Governance | Azure Policy: allowed regions (deny) and secure transfer (audit) |
| Logging | Log Analytics workspace with NSG and blob diagnostic logs |
| Identity | User-assigned managed identity with read access to blobs |
| Storage | TLS 1.2, no public access, versioning, soft delete and lifecycle tiering |

## Architecture

```mermaid
flowchart LR
    Internet -->|443| Web
    subgraph Hub[Hub VNet]
        Shared[shared subnet]
    end
    subgraph Spoke[Spoke VNet]
        Web[web] -->|443| App[app]
        App -->|443| Data[data]
        Data --> PE[Private endpoint]
    end
    Hub <-->|peering| Spoke
    PE --> Blob[(Blob storage)]
    App -.->|managed identity| Blob
    Spoke -.->|NSG and blob logs| Logs[(Log Analytics)]
    Policy[Azure Policy] -.-> Spoke
```

## Use it

You need Terraform 1.7+, the Azure CLI signed in (`az login`), and rights to assign roles and policy (Owner, or Contributor plus User Access Administrator and Resource Policy Contributor).

**1. Create the state storage (once):**

```bash
az group create -n rg-terraform-state -l canadacentral
az storage account create -n <unique-name> -g rg-terraform-state --sku Standard_LRS \
  --min-tls-version TLS1_2 --allow-blob-public-access false
az role assignment create --role "Storage Blob Data Contributor" \
  --assignee "$(az ad signed-in-user show --query id -o tsv)" \
  --scope "$(az storage account show -n <unique-name> -g rg-terraform-state --query id -o tsv)"
az storage container create -n tfstate --account-name <unique-name> --auth-mode login
```

**2. Deploy:**

```bash
cp backend/backend.hcl.example backend/backend.hcl   # set the storage account name
cp terraform.tfvars.example terraform.tfvars
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
terraform init -backend-config=backend/backend.hcl
terraform plan -out=tfplan
terraform apply tfplan
```

## Checks

CI runs on every change:

- `terraform fmt` and `validate`
- `terraform test`: plans the configuration with mocked providers and checks that storage stays private and each tier only accepts the tier in front

These do not prove a deployment succeeds. That needs a real subscription.

## Cost estimate

Approximate US-dollar list prices for a low-traffic deployment. Check the [Azure pricing calculator](https://azure.microsoft.com/pricing/calculator/) for your region and agreement.

| Item | Basis | About per month |
| --- | --- | --- |
| Private endpoint | $0.01 per hour, one endpoint | $7.30 |
| Private DNS zone | $0.50 per zone | $0.50 |
| Data through the endpoint and peering | Per GB | Cents at low volume |
| Log Analytics | Per GB ingested, about $2.30; an allowance is free | $0 to a few dollars |
| Storage (GRS) | Per GB stored and per operation | Depends on data |
| VNets, subnets, NSGs, managed identity, policy | No charge | $0 |

## Scope

One subscription and one workload spoke. Not included: management groups, Azure Firewall or a VPN gateway in the hub (each adds significant cost), and multiple subscriptions.

## Layout

```
modules/network/     Spoke network and subnets
modules/hub/         Hub network and peering
modules/security/    Network security groups
modules/storage/     Storage account, lifecycle, private endpoint and DNS
modules/identity/    Managed identity and role assignment
modules/logging/     Log Analytics and diagnostic settings
modules/governance/  Azure Policy assignments
tests/               Terraform plan tests
backend/             Remote state settings example
```

## Author

[Vaibhav Mahna](https://github.com/vaibhavmahna), Senior Cloud Infrastructure & DevSecOps Engineer. MIT licensed.
