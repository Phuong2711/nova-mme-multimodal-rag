# Permission

# Trust Policy
data "aws_iam_policy_document" "sage_maker_notebook_trust_policy" {
  version = "2012-10-17"
  statement {
    sid = "SageMakerNotebookTrustPolicy"
    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}
# IAM Role
resource "aws_iam_role" "this" {
  name               = "${var.environment}-${var.project}-role-sagemaker-notebook"
  assume_role_policy = data.aws_iam_policy_document.sage_maker_notebook_trust_policy.json
}
# Permission (Policy)
data "aws_iam_policy_document" "sage_maker_notebook_full_access" {
  version = "2012-10-17"
  statement {
    sid       = "SageMakerFullAccess"
    effect    = "Allow"
    actions   = ["*"]
    resources = ["*"]
  }
}
resource "aws_iam_policy" "sage_maker_notebook_full_access" {
  name   = "${var.environment}-${var.project}-full-access"
  policy = data.aws_iam_policy_document.sage_maker_notebook_full_access.json
}
# IAM Policy Attachment

resource "aws_iam_role_policy_attachment" "this" {
  policy_arn = aws_iam_policy.sage_maker_notebook_full_access.arn
  role       = aws_iam_role.this.name
}


# Notebook
resource "aws_sagemaker_notebook_instance" "this" {
  name                = "${var.environment}-${var.project}-notebook-instance"
  role_arn            = aws_iam_role.this.arn
  instance_type       = var.notebook_instance_type
  platform_identifier = var.notebook_platform_indentifier
  region              = var.region
}
