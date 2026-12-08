## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.74.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 6.74.0 |
| <a name="provider_local"></a> [local](#provider\_local) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_budgets_budget.account](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/budgets_budget) | resource |
| [aws_organizations_account.account](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_account) | resource |
| [aws_organizations_organizational_unit.orgunit](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_organizational_unit) | resource |
| [local_file.account](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file) | resource |
| [local_file.region](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file) | resource |
| [aws_organizations_organization.org](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/organizations_organization) | data source |
| [aws_organizations_organizational_units.root](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/organizations_organizational_units) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aws_default_region"></a> [aws\_default\_region](#input\_aws\_default\_region) | AWS Default Region for terragrunt structure to create | `string` | `"eu-west-2"` | no |
| <a name="input_organization_accounts"></a> [organization\_accounts](#input\_organization\_accounts) | n/a | <pre>map(object({<br/>    accounts = map(object({<br/>      accountEmail      = optional(string)<br/>      accountName       = string<br/>      budget_mrr        = string<br/>      budget_type       = string<br/>      limit_unit        = string<br/>      time_unit         = string<br/>      role_name         = optional(string, "OrganizationAccountAccessRole")<br/>      close_on_deletion = optional(bool, false)<br/>      budget_notifications = list(object({<br/>        comparison_operator        = string<br/>        notification_type          = string<br/>        threshold                  = string<br/>        threshold_type             = string<br/>        subscriber_email_addresses = optional(list(string), [])<br/>        subscriber_sns_topic_arns  = optional(list(string), [])<br/>      }))<br/>    }))<br/>  }))</pre> | <pre>{<br/>  "Security": {<br/>    "accounts": {<br/>      "Audit": {<br/>        "accountName": "Audit",<br/>        "budget_mrr": "100",<br/>        "budget_notifications": [<br/>          {<br/>            "comparison_operator": "GREATER_THAN",<br/>            "notification_type": "ACTUAL",<br/>            "threshold": "90",<br/>            "threshold_type": "PERCENTAGE"<br/>          },<br/>          {<br/>            "comparison_operator": "GREATER_THAN",<br/>            "notification_type": "FORECASTED",<br/>            "threshold": "100",<br/>            "threshold_type": "PERCENTAGE"<br/>          }<br/>        ],<br/>        "budget_type": "COST",<br/>        "limit_unit": "USD",<br/>        "time_unit": "MONTHLY"<br/>      },<br/>      "Logs": {<br/>        "accountName": "Log Archive",<br/>        "budget_mrr": "100",<br/>        "budget_notifications": [<br/>          {<br/>            "comparison_operator": "GREATER_THAN",<br/>            "notification_type": "ACTUAL",<br/>            "threshold": "90",<br/>            "threshold_type": "PERCENTAGE"<br/>          },<br/>          {<br/>            "comparison_operator": "GREATER_THAN",<br/>            "notification_type": "FORECASTED",<br/>            "threshold": "100",<br/>            "threshold_type": "PERCENTAGE"<br/>          }<br/>        ],<br/>        "budget_type": "COST",<br/>        "limit_unit": "USD",<br/>        "time_unit": "MONTHLY"<br/>      }<br/>    }<br/>  }<br/>}</pre> | no |
| <a name="input_organization_config"></a> [organization\_config](#input\_organization\_config) | AWS Organization Root Configuration | <pre>object({<br/>    org_root_id = string<br/>  })</pre> | n/a | yes |
| <a name="input_terragrunt_config"></a> [terragrunt\_config](#input\_terragrunt\_config) | Terragrunt Account Structure Configuration | <pre>object({<br/>    terragrunt_root             = optional(string, null)<br/>    create_terragrunt_structure = optional(bool, false)<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_memberaccounts"></a> [memberaccounts](#output\_memberaccounts) | n/a |
| <a name="output_org"></a> [org](#output\_org) | n/a |
| <a name="output_ou_structure"></a> [ou\_structure](#output\_ou\_structure) | n/a |
