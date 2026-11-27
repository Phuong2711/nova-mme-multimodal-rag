output "notebook_url" {
  description = "Notebook URL"
  value       = aws_sagemaker_notebook_instance.this.url
}