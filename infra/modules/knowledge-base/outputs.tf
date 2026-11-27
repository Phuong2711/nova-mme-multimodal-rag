output "s3vector_bucket_arn" {
  description = "Vector Bucket ARN"
  value       = aws_s3vectors_vector_bucket.this.vector_bucket_arn
}

output "s3vector_index_arn" {
  description = "Vector Index ARN"
  value       = aws_s3vectors_index.this.index_arn
}

output "data_source_id" {
  description = "Data Source ID"
  value       = aws_bedrockagent_data_source.this.id
}

output "knowledge_base_id" {
  description = "Knowledge Base ID"
  value       = aws_bedrockagent_knowledge_base.this.id
}
