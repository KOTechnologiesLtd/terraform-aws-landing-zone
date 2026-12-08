variable "org_id" {
  type        = string
  default     = null
  description = "Existing AWS Organization ID. If provided, the organization will not be created and the data source will be used instead."
}

variable "organization_config" {
  type = object({
    aws_service_access_principals        = list(string)
    enabled_policy_types                 = list(string)
    feature_set                          = string
    central_root_access                  = optional(bool, true)
    central_root_access_enabled_features = optional(list(string), ["RootCredentialsManagement", "RootSessions"])
  })
  description = "AWS Organization Configuration"
  default = {
    aws_service_access_principals = ["sso.amazonaws.com", "iam.amazonaws.com", "cloudtrail.amazonaws.com", "config.amazonaws.com", "controltower.amazonaws.com", "member.org.stacksets.cloudformation.amazonaws.com"]
    enabled_policy_types          = ["SERVICE_CONTROL_POLICY"]
    feature_set                   = "ALL"
  }
}
