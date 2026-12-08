## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.74.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 6.74.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_controltower_baseline.baseline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/controltower_baseline) | resource |
| [aws_controltower_landing_zone.landingzone](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/controltower_landing_zone) | resource |
| [aws_iam_role.controltower_admin](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.controltower_cloudtrail](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.controltower_stacksets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.controltower_admin_inline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.controltower_stacksets_inline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_policy_document.cloudtrail_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.controltower_admin_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.stacksets_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_control_tower_config"></a> [control\_tower\_config](#input\_control\_tower\_config) | Control Tower landing zone configuration. 'version' sets the manifest schema version, 'baseline\_template\_variables' provides all template values for the landing zone manifest. | <pre>object({<br/>    version                     = string<br/>    baseline_template_variables = any<br/>    baseline_identifier = string<br/>    baseline_version = string<br/>    baseline_ous = list(string)<br/>    baseline_id_center_arn = string<br/>  })</pre> | <pre>{<br/>  "baseline_id_center_arn": "arn:aws:controltower:eu-west-2:690731301200:enabledbaseline/XAL6OSXCD9I62VB4U",<br/>  "baseline_identifier": "arn:aws:controltower:eu-west-2::baseline/17BSJV3IGJ2QSGA2",<br/>  "baseline_ous": [<br/>    "AListOfOUsToBaseLine"<br/>  ],<br/>  "baseline_template_variables": {<br/>    "access_logging_bucket_retention_days": "90",<br/>    "access_management_enabled": true,<br/>    "audit_account_id": "000000000000",<br/>    "backup_enabled": false,<br/>    "centralized_logging_enabled": true,<br/>    "config_enabled": true,<br/>    "governed_regions": [<br/>      "eu-west-1",<br/>      "eu-west-2"<br/>    ],<br/>    "log_archive_account_id": "000000000000",<br/>    "logging_bucket_retention_days": "365",<br/>    "security_roles_enabled": true<br/>  },<br/>  "baseline_version": "5.0",<br/>  "version": "4.0"<br/>}</pre> | no |

## Outputs

No outputs.
