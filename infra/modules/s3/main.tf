# S3 Bucket to store data which is used to ingest to knowledge base
resource "aws_s3_bucket" "this" {
  bucket        = "${var.environment}-${var.project}-s3-document-source-bucket"
  force_destroy = true
}