# Provider for_each (OpenTofu 1.9) gives each GitHub owner its own token.
terraform {
  required_version = ">= 1.12.3"

  required_providers {
    restapi = {
      source  = "Mastercard/restapi"
      version = "~> 3.0"
    }
    github = {
      source  = "integrations/github"
      version = "~> 6.13"
    }
  }
}
