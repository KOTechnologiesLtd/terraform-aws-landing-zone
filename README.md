# terraform-aws-landing-zone

> **Created by [KO Technologies](https://kotechnologies.co.uk)**

## ⚠️ Important Warning

This repository contains the Terraform modules used by **KO Technologies** to manage AWS Landing Zones. These modules can **create, modify, and permanently delete AWS accounts and organisational structures**.

**Use with extreme caution:**
- Creating AWS accounts via `aws-organisation` is **difficult to reverse** — AWS accounts cannot be immediately deleted and require a 90-day waiting period after closure
- Destroying the `aws-organisation-root` module will attempt to delete your AWS Organisation
- Changes to Control Tower configuration can affect **all governed accounts and OUs**
- Always run `terraform plan` and review changes carefully before applying
- It is strongly recommended to use a **separate state backend with state locking** to prevent concurrent modifications

---

## Account Factory

This landing zone is designed to act as an **account factory** — a repeatable, automated pipeline for provisioning new AWS accounts with consistent governance, budgets, and baselines applied from day one.

When a new account is needed, you add it to the `organization_accounts` variable in the `aws-organisation` module. Terraform will:
1. Create the AWS account under the correct OU
2. Attach a budget with alerting
3. Apply Control Tower baselines to the OU automatically

This makes account vending a code change rather than a manual console operation.

---

## Terragrunt

These modules are designed to work seamlessly with [Terragrunt](https://terragrunt.gruntwork.io/) and it is the recommended way to consume them. Terragrunt provides:

- **Dependency management** — pass outputs between modules (e.g. OU ARNs from `aws-organisation` directly into `aws-control-tower`) without manual wiring
- **Remote state** — each module maintains isolated state with a shared backend configuration
- **DRY configuration** — define your AWS provider and backend once, inherit across all modules
- **Account directory generation** — the `aws-organisation` module can optionally generate a Terragrunt directory structure per account, ready for workload deployments

Example dependency wiring in `terragrunt.hcl`:

```hcl
dependency "org" {
  config_path = "../aws-organisation"
}

inputs = {
  control_tower_config = {
    baseline_ous = values(dependency.org.outputs.ou_structure.root)
  }
}
```

---

## Modules

Each submodule has its own README with full input/output documentation.

### [aws-organisation-root](./aws-organisation-root/README.md)

Creates or imports an AWS Organisation root, enables required service access principals, policy types, and optionally enables IAM centralised root access.

> **Run this first.** All other modules depend on an existing Organisation.

```hcl
module "org_root" {
  source = "git::https://github.com/kotechnologies/terraform-aws-landing-zone//aws-organisation-root"

  organization_config = {
    aws_service_access_principals = ["sso.amazonaws.com", "controltower.amazonaws.com"]
    enabled_policy_types          = ["SERVICE_CONTROL_POLICY"]
    feature_set                   = "ALL"
  }
}
```

---

### [aws-organisation](./aws-organisation/README.md)

Creates Organisational Units (OUs) and member accounts within the Organisation, attaches AWS Budgets to each account, and optionally generates a Terragrunt directory structure.

```hcl
module "org" {
  source = "git::https://github.com/kotechnologies/terraform-aws-landing-zone//aws-organisation"

  organization_config = {
    org_root_id = module.org_root.organisation_root_config.roots[0].id
  }

  terragrunt_config = {
    create_terragrunt_structure = false
  }

  organization_accounts = {
    Security = {
      accounts = {
        Audit = {
          accountName = "Audit"
          budget_mrr  = "100"
          budget_type = "COST"
          limit_unit  = "USD"
          time_unit   = "MONTHLY"
          budget_notifications = [{
            comparison_operator = "GREATER_THAN"
            notification_type   = "ACTUAL"
            threshold           = "90"
            threshold_type      = "PERCENTAGE"
          }]
        }
      }
    }
  }
}
```

---

### [aws-control-tower](./aws-control-tower/README.md)

Deploys AWS Control Tower, creates the required IAM service roles, and applies baselines to OUs. Requires the Audit and Log Archive account IDs from the `aws-organisation` module.

```hcl
module "control_tower" {
  source = "git::https://github.com/kotechnologies/terraform-aws-landing-zone//aws-control-tower"

  control_tower_config = {
    version          = "4.0"
    baseline_identifier    = "arn:aws:controltower:eu-west-2::baseline/17BSJV3IGJ2QSGA2"
    baseline_version       = "5.0"
    baseline_ous           = values(module.org.ou_structure.root)
    baseline_id_center_arn = "<IdentityCenterEnabledBaselineArn>"
    baseline_template_variables = {
      governed_regions                      = ["eu-west-1", "eu-west-2"]
      audit_account_id                      = "<audit_account_id>"
      log_archive_account_id                = "<log_archive_account_id>"
      centralized_logging_enabled           = true
      logging_bucket_retention_days         = "365"
      access_logging_bucket_retention_days  = "90"
      security_roles_enabled                = true
      access_management_enabled             = true
      config_enabled                        = true
      backup_enabled                        = false
    }
  }
}
```

> To get the `baseline_id_center_arn`, run:
> ```bash
> aws controltower list-enabled-baselines --region eu-west-2 --output json
> aws controltower list-baselines --region eu-west-2 --query "baselines[?name=='IdentityCenterBaseline'].arn" --output text
> ```

---

### [aws-iam-identity-center](./aws-iam-identity-center/)

Manages AWS IAM Identity Center (SSO) configuration. See the module directory for usage — documentation in progress.

---

## Recommended Deployment Order

1. `aws-organisation-root` — create/import the Organisation
2. `aws-organisation` — create OUs and member accounts
3. `aws-control-tower` — deploy Control Tower and apply baselines
4. `aws-iam-identity-center` — configure SSO

---

## Requirements

| Tool | Version |
|------|---------|
| Terraform | `>= 1.5.0` |
| AWS Provider | `~> 6.74.0` |
| AWS CLI | `>= 2.0` (required for baseline ARN lookups) |

---

## License

Licensed under the [Apache License 2.0](./LICENSE).

© KO Technologies
