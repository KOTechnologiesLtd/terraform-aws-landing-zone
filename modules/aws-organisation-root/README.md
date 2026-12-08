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
| [aws_iam_organizations_features.orgroot](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_organizations_features) | resource |
| [aws_organizations_organization.orgroot](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_organization) | resource |
| [aws_organizations_organization.orgroot](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/organizations_organization) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_org_id"></a> [org\_id](#input\_org\_id) | Existing AWS Organization ID. If provided, the organization will not be created and the data source will be used instead. | `string` | `null` | no |
| <a name="input_organization_config"></a> [organization\_config](#input\_organization\_config) | AWS Organization Configuration | <pre>object({<br/>    aws_service_access_principals        = list(string)<br/>    enabled_policy_types                 = list(string)<br/>    feature_set                          = string<br/>    central_root_access                  = optional(bool, true)<br/>    central_root_access_enabled_features = optional(list(string), ["RootCredentialsManagement", "RootSessions"])<br/>  })</pre> | <pre>{<br/>  "aws_service_access_principals": [<br/>    "sso.amazonaws.com",<br/>    "iam.amazonaws.com",<br/>    "cloudtrail.amazonaws.com",<br/>    "config.amazonaws.com",<br/>    "controltower.amazonaws.com",<br/>    "member.org.stacksets.cloudformation.amazonaws.com"<br/>  ],<br/>  "enabled_policy_types": [<br/>    "SERVICE_CONTROL_POLICY"<br/>  ],<br/>  "feature_set": "ALL"<br/>}</pre> | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_organisation_root_config"></a> [organisation\_root\_config](#output\_organisation\_root\_config) | n/a |
