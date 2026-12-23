###########################################
# Version Requirements - Terraform & Providers
###########################################

terraform {
  required_version = ">= 1.0.0"
  
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = ">= 6.8.0" # image_tag_mutability_exclusion_filter existe desde 6.8.0
      configuration_aliases = [aws.project]
    }
  }
}
