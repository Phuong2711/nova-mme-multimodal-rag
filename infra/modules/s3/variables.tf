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
