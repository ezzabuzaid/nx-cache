# The Dokploy API of the limerence-dokploy server.
# sslip.io resolves <name>.<ipv4>.sslip.io to <ipv4>, so host needs no DNS
# record, and Traefik gets a Let's Encrypt certificate for it.
locals {
  dokploy_host = "https://dokploy.limerence.sh/api"
  host         = "nx-cache.${data.hcloud_server.dokploy.ipv4_address}.sslip.io"
}

provider "dokploy" {
  host    = local.dokploy_host
  api_key = var.dokploy_api_key
}

# Authenticates with HCLOUD_TOKEN.
provider "hcloud" {}
