locals {
  ct_version_key = replace(var.control_tower_config.version, ".", "")
  manifest = templatefile(
    "${path.module}/ct-manifests/ct-manifest-${local.ct_version_key}.json.tftpl",
    var.control_tower_config.baseline_template_variables
  )
  tags = { aws-apn-id = "pc:49u5rzg46q8sggwpislh436ck", "aws-partner" = "kotechnologies" }
}

data "aws_iam_policy_document" "controltower_admin_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["controltower.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "cloudtrail_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "stacksets_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["cloudformation.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "controltower_admin" {
  name                = "AWSControlTowerAdmin"
  path                = "/service-role/"
  assume_role_policy  = data.aws_iam_policy_document.controltower_admin_assume.json
  managed_policy_arns = ["arn:aws:iam::aws:policy/service-role/AWSControlTowerServiceRolePolicy"]
  tags                = local.tags
}

resource "aws_iam_role_policy" "controltower_admin_inline" {
  name = "AWSControlTowerAdminPolicy"
  role = aws_iam_role.controltower_admin.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "ec2:DescribeAvailabilityZones"
      Resource = "*"
    }]
  })
}

resource "aws_iam_role" "controltower_cloudtrail" {
  name                = "AWSControlTowerCloudTrailRole"
  path                = "/service-role/"
  assume_role_policy  = data.aws_iam_policy_document.cloudtrail_assume.json
  managed_policy_arns = ["arn:aws:iam::aws:policy/service-role/AWSControlTowerCloudTrailRolePolicy"]
  tags                = local.tags
}

resource "aws_iam_role" "controltower_stacksets" {
  name               = "AWSControlTowerStackSetRole"
  path               = "/service-role/"
  assume_role_policy = data.aws_iam_policy_document.stacksets_assume.json
  tags               = local.tags
}

resource "aws_iam_role_policy" "controltower_stacksets_inline" {
  name = "AWSControlTowerStackSetRolePolicy"
  role = aws_iam_role.controltower_stacksets.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sts:AssumeRole"
      Resource = "arn:aws:iam::*:role/AWSControlTowerExecution"
    }]
  })
}

resource "aws_controltower_landing_zone" "landingzone" {
  manifest_json     = local.manifest
  version           = var.control_tower_config.version
  remediation_types = ["INHERITANCE_DRIFT"]
  depends_on = [
    aws_iam_role.controltower_admin,
    aws_iam_role.controltower_cloudtrail,
    aws_iam_role.controltower_stacksets,
  ]
  tags = local.tags
}

#The following CLI Commands are required to be invoked. The list should then be compared to find the correct ARN for the IdentityCenterEnabledBaselineArn
#aws controltower list-enabled-baselines --region eu-west-2 --output json --no-paginate
#aws controltower list-baselines --region eu-west-2 --query "baselines[*].{name:name,arn:arn}" --output table
resource "aws_controltower_baseline" "baseline" {
  for_each            = toset(var.control_tower_config.baseline_ous)
  baseline_identifier = var.control_tower_config.baseline_identifier
  baseline_version    = var.control_tower_config.baseline_version
  target_identifier   = each.value
  parameters {
    key   = "IdentityCenterEnabledBaselineArn"
    value = var.control_tower_config.baseline_id_center_arn
  }
  depends_on = [aws_controltower_landing_zone.landingzone]
  tags       = local.tags
}
