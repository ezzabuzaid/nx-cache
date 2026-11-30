terraform {
  required_version = ">= 1.12.3"

  required_providers {
    dokploy = {
      source  = "registry.terraform.io/ahmedali6/dokploy"
      version = "~> 0.8"
    }
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.70"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}
