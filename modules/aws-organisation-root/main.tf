locals {
  org  = var.org_id != null ? data.aws_organizations_organization.orgroot[0] : aws_organizations_organization.orgroot[0]
  tags = { aws-apn-id = "pc:49u5rzg46q8sggwpislh436ck", "aws-partner" = "kotechnologies" }
}

data "aws_organizations_organization" "orgroot" {
  count = var.org_id != null ? 1 : 0
}

resource "aws_organizations_organization" "orgroot" {
  count                         = var.org_id == null ? 1 : 0
  aws_service_access_principals = var.organization_config.aws_service_access_principals
  feature_set                   = var.organization_config.feature_set
  enabled_policy_types          = var.organization_config.enabled_policy_types
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_iam_organizations_features" "orgroot" {
  count            = var.organization_config.central_root_access ? 1 : 0
  enabled_features = var.organization_config.central_root_access_enabled_features
}

output "organisation_root_config" {
  value = {
    id                   = local.org.id
    arn                  = local.org.arn
    master_account_id    = local.org.master_account_id
    master_account_email = local.org.master_account_email
    roots                = local.org.roots
  }
}
