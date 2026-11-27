# Vector Store Bucket
resource "aws_s3vectors_vector_bucket" "this" {
  vector_bucket_name = "${var.environment}-${var.project}-s3-vector-bucket"
  force_destroy      = true
}

# Vector Database Indexes
resource "aws_s3vectors_index" "this" {
  index_name         = "${var.environment}-${var.project}-s3-vector-index"
  vector_bucket_name = aws_s3vectors_vector_bucket.this.vector_bucket_name
  dimension          = var.index_dimension
  data_type          = var.index_data_type
  distance_metric    = var.index_distance_metric
}
# Multimodal Storage Bucket (Store extracted images from multimodal documents)
resource "aws_s3_bucket" "this" {
  bucket        = "${var.environment}-${var.project}-s3-processed-bucket"
  force_destroy = true
}

# IAM execution role for knowledge base
# Trust Policy
data "aws_iam_policy_document" "iam_bedrock_trust_policy_document" {
  version = "2012-10-17"
  statement {
    sid     = "BedrockAssumeRoleStatement"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["bedrock.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceAccount"
      values   = [var.account_id]
    }
    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:bedrock:${var.region}:${var.account_id}:knowledge-base/*"]
    }

  }
}
# IAM ROLE
resource "aws_iam_role" "bedrock_iam_role" {
  name               = "${var.environment}-${var.project}-role-bedrock-access-kb"
  description        = "IAM Role For Bedrock Agent"
  assume_role_policy = data.aws_iam_policy_document.iam_bedrock_trust_policy_document.json
}
# Permission (Policy)
# Policy 1: Foundation Model Access
data "aws_iam_policy_document" "iam_policy_fm_access" {
  version = "2012-10-17"
  statement {
    sid     = "BedrockInvokeModelStatement"
    effect  = "Allow"
    actions = ["bedrock:InvokeModel"]
    resources = [
      "arn:aws:bedrock:${var.region}::foundation-model/${var.foundation_model_id}",
      "arn:aws:bedrock:${var.region}:${var.account_id}:async-invoke/*"
    ]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceAccount"
      values   = [var.account_id]
    }
  }

  statement {
    sid       = "BedrockGetAsyncInvokeStatement"
    effect    = "Allow"
    actions   = ["bedrock:GetAsyncInvoke"]
    resources = ["arn:aws:bedrock:${var.region}:${var.account_id}:async-invoke/*"]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceAccount"
      values   = [var.account_id]
    }

  }

  statement {
    sid    = "MarketplaceOperationsFromBedrockFor3pModels"
    effect = "Allow"
    actions = [
      "aws-marketplace:Subscribe",
      "aws-marketplace:ViewSubscriptions",
      "aws-marketplace:Unsubscribe"
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:CalledViaLast"
      values   = ["bedrock.amazonaws.com"]
    }
  }
}
resource "aws_iam_policy" "iam_policy_fm_access" {
  name   = "${var.environment}-${var.project}-iam-policy-fm-access"
  policy = data.aws_iam_policy_document.iam_policy_fm_access.json

}

# Policy 2: S3 Bucket Access
data "aws_iam_policy_document" "iam_policy_s3_access" {
  version = "2012-10-17"

  statement {
    sid       = "S3ListBucketStatement"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [var.data_bucket_arn, aws_s3_bucket.this.arn]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceAccount"
      values   = [var.account_id]
    }
  }

  statement {
    sid     = "S3GetObjectStatement"
    effect  = "Allow"
    actions = ["s3:GetObject"]
    resources = [
      var.data_bucket_arn,
      aws_s3_bucket.this.arn,
      "${var.data_bucket_arn}/*",
      "${aws_s3_bucket.this.arn}/*"
    ]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceAccount"
      values   = [var.account_id]
    }
  }

  statement {
    sid       = "S3PutObjectStatement"
    effect    = "Allow"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.this.arn}/*"]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceAccount"
      values   = [var.account_id]
    }
  }
}

resource "aws_iam_policy" "iam_policy_s3_access" {
  name   = "${var.environment}-${var.project}-iam-policy-s3-access"
  policy = data.aws_iam_policy_document.iam_policy_s3_access.json
}

# Policy 3: Cloudwatch Logs Access
data "aws_iam_policy_document" "iam_policy_cw_access" {
  version = "2012-10-17"
  statement {
    sid    = "CloudWatchLogsStatement"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogStreams"
    ]
    resources = ["arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/bedrock/*"]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceAccount"
      values   = [var.account_id]
    }
  }
}

resource "aws_iam_policy" "iam_policy_cw_access" {
  name   = "${var.environment}-${var.project}-iam-policy-cw-access"
  policy = data.aws_iam_policy_document.iam_policy_cw_access.json
}

# Policy 4: S3 Vector Store Access
data "aws_iam_policy_document" "iam_policy_s3_vector_store_access" {
  version = "2012-10-17"
  statement {
    sid    = "S3VectorsPermissions"
    effect = "Allow"
    actions = [
      "s3vectors:GetIndex",
      "s3vectors:QueryVectors",
      "s3vectors:PutVectors",
      "s3vectors:GetVectors",
      "s3vectors:DeleteVectors"
    ]
    resources = ["arn:aws:s3vectors:${var.region}:${var.account_id}:bucket/${aws_s3vectors_vector_bucket.this.vector_bucket_name}/index/${aws_s3vectors_index.this.index_name}"]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceAccount"
      values   = [var.account_id]
    }
  }
}
resource "aws_iam_policy" "iam_policy_s3_vector_store_access" {
  name   = "${var.environment}-${var.project}-iam-policy-s3-vector-store-access"
  policy = data.aws_iam_policy_document.iam_policy_s3_vector_store_access.json
}

# IAM policy attachment
resource "aws_iam_role_policy_attachment" "this" {
  for_each   = local.policy_documents
  role       = aws_iam_role.bedrock_iam_role.name
  policy_arn = each.value.arn
}

# Bedrock KB
resource "aws_bedrockagent_knowledge_base" "this" {
  name        = "${var.environment}-${var.project}-bedrock-kb"
  role_arn    = aws_iam_role.bedrock_iam_role.arn
  description = "This is knowledge base with Amazon Nova Embedings and S3 Vectors"

  knowledge_base_configuration {
    type = var.knowledge_base_type
    vector_knowledge_base_configuration {
      embedding_model_arn = "arn:aws:bedrock:${var.region}::foundation-model/${var.foundation_model_id}"
      embedding_model_configuration {
        bedrock_embedding_model_configuration {
          audio {
            segmentation_configuration {
              fixed_length_duration = 5
            }
          }
          dimensions          = var.index_dimension
          embedding_data_type = "FLOAT32"
          video {
            segmentation_configuration {
              fixed_length_duration = 5
            }
          }
        }
      }
      supplemental_data_storage_configuration {
        storage_location {
          type = "S3"
          s3_location {
            uri = "s3://${aws_s3_bucket.this.bucket}"
          }
        }
      }
    }
  }
  storage_configuration {
    type = "S3_VECTORS"
    s3_vectors_configuration {
      index_arn = "arn:aws:s3vectors:${var.region}:${var.account_id}:bucket/${aws_s3vectors_vector_bucket.this.vector_bucket_name}/index/${aws_s3vectors_index.this.index_name}"
    }
  }


}
# Knowledge base data source
resource "aws_bedrockagent_data_source" "this" {
  knowledge_base_id    = aws_bedrockagent_knowledge_base.this.id
  name                 = "${var.environment}-${var.project}-kb-data-source"
  description          = "Product catalog with images and videos"
  data_deletion_policy = "DELETE"
  data_source_configuration {
    type = "S3"
    s3_configuration {
      bucket_arn = var.data_bucket_arn
    }
  }
  vector_ingestion_configuration {
    chunking_configuration {
      chunking_strategy = "NONE"
    }
  }

}
