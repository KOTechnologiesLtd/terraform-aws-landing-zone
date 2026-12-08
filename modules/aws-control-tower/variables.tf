variable "control_tower_config" {
  description = "Control Tower landing zone configuration. 'version' sets the manifest schema version, 'baseline_template_variables' provides all template values for the landing zone manifest."
  type = object({
    version                     = string
    baseline_template_variables = any
    baseline_identifier = string
    baseline_version = string
    baseline_ous = list(string)
    baseline_id_center_arn = string
  })
  default = {
    version                     = "4.0"
    baseline_template_variables = {
      # Regions enrolled and governed by Control Tower
      "governed_regions" = ["eu-west-1", "eu-west-2"]
      # AWS account ID of the Audit account
      "audit_account_id" = "000000000000"
      # AWS account ID of the Log Archive account
      "log_archive_account_id" = "000000000000"
      # Enable centralized logging to the Log Archive account
      "centralized_logging_enabled" = true
      # Retention in days for the centralized logging bucket
      "logging_bucket_retention_days" = "365"
      # Retention in days for the S3 access logging bucket
      "access_logging_bucket_retention_days" = "90"
      # Enable Security Roles (AWSSecurityAudit) in the Audit account
      "security_roles_enabled" = true
      # Enable IAM Identity Center access management
      "access_management_enabled" = true
      # Enable AWS Config aggregation
      "config_enabled" = true
      # Enable AWS Backup governance
      "backup_enabled" = false
    }
    #Identifier of the baseline to be applied
    baseline_identifier = "arn:aws:controltower:eu-west-2::baseline/17BSJV3IGJ2QSGA2"
    #https://docs.aws.amazon.com/controltower/latest/userguide/table-of-baselines.html
    baseline_version    = "5.0"
    #OU's to be Baselined
    baseline_ous = ["AListOfOUsToBaseLine"]
    #The following CLI Commands are required to be invoked. The list should then be compared to find the correct ARN for the IdentityCenterEnabledBaselineArn
    #aws controltower list-enabled-baselines --region eu-west-2 --output json --no-paginate
    #aws controltower list-baselines --region eu-west-2 --query "baselines[*].{name:name,arn:arn}" --output table
    baseline_id_center_arn = "arn:aws:controltower:eu-west-2:ACCOUNT:enabledbaseline/XAL6OSXCD9I62VB4U"
  }
}
