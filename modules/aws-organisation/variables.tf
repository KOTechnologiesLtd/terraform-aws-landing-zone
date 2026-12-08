variable "aws_default_region" {
  type        = string
  default     = "eu-west-2"
  description = "AWS Default Region for terragrunt structure to create"
}

variable "terragrunt_config" {
  type = object({
    terragrunt_root             = optional(string, null)
    create_terragrunt_structure = optional(bool, false)
  })
  description = "Terragrunt Account Structure Configuration"

  validation {
    condition     = !var.terragrunt_config.create_terragrunt_structure || (var.terragrunt_config.terragrunt_root != null && var.terragrunt_config.terragrunt_root != "")
    error_message = "terragrunt_config - terragrunt_root must be a non-empty path when create_terragrunt_structure is true."
  }
}


variable "organization_config" {
  type = object({
    org_root_id = string
  })
  description = "AWS Organization Root Configuration"
}

variable "organization_accounts" {
  type = map(object({
    accounts = map(object({
      accountEmail      = optional(string)
      accountName       = string
      budget_mrr        = string
      budget_type       = string
      limit_unit        = string
      time_unit         = string
      role_name         = optional(string, "OrganizationAccountAccessRole")
      close_on_deletion = optional(bool, false)
      budget_notifications = list(object({
        comparison_operator        = string
        notification_type          = string
        threshold                  = string
        threshold_type             = string
        subscriber_email_addresses = optional(list(string), [])
        subscriber_sns_topic_arns  = optional(list(string), [])
      }))
    }))
  }))
  default = {
    Security = {
      accounts = {
        Audit = {
          accountName = "Audit"
          budget_mrr  = "100"
          budget_type = "COST"
          limit_unit  = "USD"
          time_unit   = "MONTHLY"
          budget_notifications = [
            {
              comparison_operator = "GREATER_THAN"
              notification_type   = "ACTUAL"
              threshold           = "90"
              threshold_type      = "PERCENTAGE"
            },
            {
              comparison_operator = "GREATER_THAN"
              notification_type   = "FORECASTED"
              threshold           = "100"
              threshold_type      = "PERCENTAGE"
            }
          ]
        },
        Logs = {
          accountName = "Log Archive"
          budget_mrr  = "100"
          budget_type = "COST"
          limit_unit  = "USD"
          time_unit   = "MONTHLY"
          budget_notifications = [
            {
              comparison_operator = "GREATER_THAN"
              notification_type   = "ACTUAL"
              threshold           = "90"
              threshold_type      = "PERCENTAGE"
            },
            {
              comparison_operator = "GREATER_THAN"
              notification_type   = "FORECASTED"
              threshold           = "100"
              threshold_type      = "PERCENTAGE"
            }
          ]
        }
      }
    }
    # Sandbox = {
    #   accounts = {
    #     Development = {
    #       accountName       = "Development"
    #       budget_mrr        = "100"
    #       budget_type       = "COST"
    #       limit_unit        = "USD"
    #       time_unit         = "MONTHLY"
    #       close_on_deletion = true
    #       budget_notifications = [
    #         {
    #           comparison_operator = "GREATER_THAN"
    #           notification_type   = "ACTUAL"
    #           threshold           = "90"
    #           threshold_type      = "PERCENTAGE"
    #         },
    #         {
    #           comparison_operator = "GREATER_THAN"
    #           notification_type   = "FORECASTED"
    #           threshold           = "100"
    #           threshold_type      = "PERCENTAGE"
    #         }
    #       ]
    #     },
    #     dev2 = {
    #       accountName       = "dev2"
    #       budget_mrr        = "100"
    #       budget_type       = "COST"
    #       limit_unit        = "USD"
    #       time_unit         = "MONTHLY"
    #       close_on_deletion = true
    #       budget_notifications = [
    #         {
    #           comparison_operator = "GREATER_THAN"
    #           notification_type   = "ACTUAL"
    #           threshold           = "90"
    #           threshold_type      = "PERCENTAGE"
    #         },
    #         {
    #           comparison_operator = "GREATER_THAN"
    #           notification_type   = "FORECASTED"
    #           threshold           = "100"
    #           threshold_type      = "PERCENTAGE"
    #         }
    #       ]
    #     }
    #   }
    # }
  }
}
