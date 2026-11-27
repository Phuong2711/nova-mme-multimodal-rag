variable "account_id" {
  description = "Account ID of this account"
  type        = string
}

variable "region" {
  description = "Region to deploy infrastructure"
  type        = string
  default     = "us-east-1"

  validation {
    condition     = contains(["us-east-1"], var.region)
    error_message = "Only allow accepted region"
  }
}

variable "environment" {
  description = "Environment of infrastructure"
  type        = string

  validation {
    condition     = contains(["develop", "staging", "product"], var.environment)
    error_message = "Only accepted develop/staging/product environment"
  }

}

variable "project" {
  description = "Project that infrastructure belong to"
  type        = string
}

variable "index_data_type" {
  description = "Data type of index in vector database"
  type        = string
  default     = "float32"
}

variable "index_dimension" {
  description = "Dimention of vector database"
  type        = number
  default     = 3072

  validation {
    condition     = var.index_dimension >= 1 && var.index_dimension <= 4000
    error_message = "Index Dimenion have to between 1 and 4000"
  }
}

variable "index_distance_metric" {
  description = "Index distance metrics"
  type        = string
  default     = "cosine"

  validation {
    condition     = contains(["cosine", "euclidean"], var.index_distance_metric)
    error_message = "index_distance_metric must is cosine or euclidean"
  }
}

variable "knowledge_base_type" {
  description = "Knowledge base type"
  type        = string
  default     = "VECTOR"

  validation {
    condition     = contains(["VECTOR", "KENDRA", "SQL", "MANAGED"], var.knowledge_base_type)
    error_message = "knowledge_base_type must be VECTOR, KENDRA, SQL or MANAGED"
  }
}

variable "data_bucket_arn" {
  description = "ARN of the S3 data bucket"
  type        = string
}

variable "foundation_model_id" {
    type = string
}
