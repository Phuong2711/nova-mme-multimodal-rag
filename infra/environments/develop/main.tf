# Create S3 data bucket
module "s3_data_bucket" {
  source = "../../modules/s3"

  environment = var.environment
  project     = var.project
}

module "s3_knowledge_base" {
  source = "../../modules/knowledge-base"

  account_id            = data.aws_caller_identity.current.id
  region                = var.region
  environment           = var.environment
  project               = var.project
  index_data_type       = var.index_data_type
  index_dimension       = var.index_dimension
  index_distance_metric = var.index_distance_metric
  data_bucket_arn       = module.s3_data_bucket.s3_data_arn
  knowledge_base_type   = var.knowledge_base_type
  foundation_model_id   = var.foundation_model_id
}

module "sage_maker_notebook" {
  source = "../../modules/sagemaker-notebook"

  environment                   = var.environment
  region                        = var.region
  project                       = var.project
  notebook_instance_type        = var.notebook_instance_type
  notebook_platform_indentifier = var.notebook_platform_indentifier
}