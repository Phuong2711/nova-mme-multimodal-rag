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

variable "notebook_instance_type" {
  description = "Notebook Instance Type"
  type        = string
  default     = "ml.t3.medium"

  validation {
    condition     = contains(["ml.t3.medium", "ml.t3.large"], var.notebook_instance_type)
    error_message = "Notebook instance type must in list"
  }
}

variable "notebook_platform_indentifier" {
  description = "Notebook Platform Indentifier"
  type        = string
  default     = "notebook-al2023-v1"
}
