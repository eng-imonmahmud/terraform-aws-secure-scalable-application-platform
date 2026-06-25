locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = "Secure Scalable Application Platform"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
