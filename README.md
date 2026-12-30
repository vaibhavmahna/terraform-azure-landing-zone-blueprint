# ☁️ Azure Landing Zone Blueprint (Terraform)

[![CI](https://img.shields.io/github/actions/workflow/status/vaibhavmahna/terraform-azure-landing-zone-blueprint/ci.yml?style=flat-square&label=CI)](https://github.com/vaibhavmahna/terraform-azure-landing-zone-blueprint/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](LICENSE)

A small, modular starting point for a secure Azure workload: a tiered network, locked-down traffic and storage that is reachable only privately.

## What it builds

| Area | Resources |
| --- | --- |
| Network | One virtual network with `web`, `app` and `data` subnets |
| Segmentation | One NSG per tier: HTTPS from the tier in front, all other inbound denied |
| Private connectivity | Blob private endpoint with a linked private DNS zone |
| Storage | TLS 1.2, no public access, versioning and soft delete |
| Cost control | `archives/` blobs move to Cool at 30 days, Archive at 90 and are deleted at 365 |

## Architecture

```mermaid
flowchart LR
    Internet -->|443| Web[web subnet]
    Web -->|443| App[app subnet]
    App -->|443| Data[data subnet]
    subgraph VNet
        Web
        App
        Data --> PE[Private endpoint]
    end
    PE --> Blob[(Blob storage)]
    DNS[Private DNS zone] -.-> PE
```

## Use it

Needs Terraform 1.5 or newer and an authenticated Azure CLI (`az login`).

```bash
cp terraform.tfvars.example terraform.tfvars
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

For remote state, copy `backend/backend.tf.example` to `backend.tf` and fill in your values.

## Checks

CI runs `terraform fmt`, `init` and `validate` on every change.

## Scope

This is a single-subscription workload blueprint. It does not set up management groups, Azure Policy or a hub-and-spoke network.

## Layout

```
modules/network/    Virtual network and subnets
modules/security/   Network security groups
modules/storage/    Storage account, lifecycle policy, private endpoint and DNS
backend/            Remote state example
```

## Author

[Vaibhav Mahna](https://github.com/vaibhavmahna), Senior Cloud Infrastructure & DevSecOps Engineer. MIT licensed.
