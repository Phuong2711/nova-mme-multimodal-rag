output "s3_data_arn" {
  description = "S3 Data Bucket ARN"
  value       = aws_s3_bucket.this.arn
}

output "s3_data_bucket_name" {
  description = "S3 Data Bucket Name"
  value       = aws_s3_bucket.this.bucket
}