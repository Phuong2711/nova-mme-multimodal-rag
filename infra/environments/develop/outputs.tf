output "s3_data_source_url" {
  description = "S3 Data source bucket"
  value       = "https://${var.region}.console.aws.amazon.com/s3/buckets/${module.s3_data_bucket.s3_data_bucket_name}?region=${var.region}&tab=objects"
}
output "knowledge_base_id" {
  description = "Knowledge Base ID"
  value       = module.s3_knowledge_base.knowledge_base_id
}

output "data_source_id" {
  description = "Data Source ID (Terraform auto comine data_source_id,kb_id)"
  value       = module.s3_knowledge_base.data_source_id
}

output "sagemaker_notebook_url" {
  description = "SageMaker Notebook URL"
  value       = "${module.sage_maker_notebook.notebook_url}/lab"
}

output "region" {
  description = "Infrastrucure Region"
  value       = var.region
}
