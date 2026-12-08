data "aws_organizations_organization" "org" {}
data "aws_organizations_organizational_units" "root" {
  parent_id = data.aws_organizations_organization.org.roots[0].id
}

locals {
  root_email_parts = split("@", data.aws_organizations_organization.org.master_account_email)

  accounts = flatten([
    for orgk, orgv in var.organization_accounts : [
      for acc, accs in orgv.accounts : {
        account           = lower(acc)
        email             = accs.accountEmail != null ? lower(accs.accountEmail) : lower("${local.root_email_parts[0]}+${acc}@${local.root_email_parts[1]}")
        name              = lower(accs.accountName)
        budget_mrr        = accs.budget_mrr
        budget_type       = accs.budget_type
        limit_unit        = accs.limit_unit
        time_unit         = accs.time_unit
        notifications     = accs.budget_notifications
        role_name         = accs.role_name
        close_on_deletion = accs.close_on_deletion
        org               = orgk
      }
    ]
  ])
  tags = { aws-apn-id = "pc:49u5rzg46q8sggwpislh436ck", "aws-partner" = "kotechnologies" }
}

resource "aws_organizations_organizational_unit" "orgunit" {
  for_each  = var.organization_accounts
  name      = each.key
  parent_id = var.organization_config.org_root_id
  tags      = local.tags
}

resource "aws_organizations_account" "account" {
  for_each          = { for account in local.accounts : account.account => account }
  name              = each.value.name
  email             = each.value.email
  role_name         = each.value.role_name
  close_on_deletion = each.value.close_on_deletion
  parent_id         = aws_organizations_organizational_unit.orgunit[each.value.org].id
  lifecycle {
    ignore_changes = [role_name]
  }
  tags = local.tags
}
resource "aws_budgets_budget" "account" {
  for_each     = { for account in local.accounts : account.account => account }
  name         = "Budget - ${aws_organizations_account.account[each.value.account].name}"
  budget_type  = each.value.budget_type
  limit_amount = each.value.budget_mrr
  limit_unit   = each.value.limit_unit
  time_unit    = each.value.time_unit

  cost_filter {
    name   = "LinkedAccount"
    values = [aws_organizations_account.account[each.value.account].id]
  }
  dynamic "notification" {
    for_each = each.value.notifications
    content {
      comparison_operator        = notification.value.comparison_operator
      notification_type          = notification.value.notification_type
      subscriber_email_addresses = length(notification.value.subscriber_email_addresses) > 0 ? [for e in notification.value.subscriber_email_addresses : lower(e)] : [lower("${local.root_email_parts[0]}+${each.key}-budget@${local.root_email_parts[1]}")]
      subscriber_sns_topic_arns  = notification.value.subscriber_sns_topic_arns
      threshold                  = notification.value.threshold
      threshold_type             = notification.value.threshold_type
    }
  }
  tags = local.tags
}

resource "local_file" "account" {
  for_each = { for account in local.accounts : account.account => account if var.terragrunt_config.create_terragrunt_structure }

  content  = <<EOT
locals {
  aws_account_name = split("_", "$${basename(get_terragrunt_dir())}")[0]
  aws_account_id   = split("_", "$${basename(get_terragrunt_dir())}")[1]
}
EOT
  filename = "${var.terragrunt_config.terragrunt_root}/${replace(aws_organizations_account.account[each.value.account].name, " ", "-")}_${aws_organizations_account.account[each.value.account].id}/account.hcl"
}

resource "local_file" "region" {
  for_each = { for account in local.accounts : account.account => account if var.terragrunt_config.create_terragrunt_structure }

  content    = <<EOT
locals {
  aws_region = "$${basename(get_terragrunt_dir())}"
}
EOT
  filename   = "${var.terragrunt_config.terragrunt_root}/${replace(aws_organizations_account.account[each.value.account].name, " ", "-")}_${aws_organizations_account.account[each.value.account].id}/${var.aws_default_region}/region.hcl"
  depends_on = [var.organization_accounts]
}

output "org" {
  value = data.aws_organizations_organization.org
}

output "memberaccounts" {
  value = aws_organizations_account.account
}
output "ou_structure" {
  value = {
    root = { for ou in data.aws_organizations_organizational_units.root.children : ou.name => ou.arn }
  }
}
