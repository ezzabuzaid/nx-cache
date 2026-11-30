# zukhruf's dokploy-stack module stores the stack in Dokploy: the project, its
# adopted production environment and the raw compose with its env. It follows
# zukhruf's main, as the actions of the workflows do.
#
# The description is required in practice: the provider writes the API's
# description into state even when it is unset. Keep it stable: a change
# replaces the environment.
#
# Each key of env reaches remotecache through env_file: .env of the compose.
module "stack" {
  source = "git::https://github.com/JanuaryLabs/zukhruf.git//packages/nx/opentofu/dokploy-stack?ref=main"

  name         = "nx-cache"
  description  = "nx-cache at nx-cache.<server ipv4>.sslip.io - managed by OpenTofu"
  app          = "remotecache"
  compose_file = file("${path.module}/../../../compose.dokploy.yml")

  env = {
    PUBLIC_HOST = local.host
    # Manages the tokens and has full cache access. Only OpenTofu uses it: the
    # consumers stack creates a token for each repository with it.
    ADMIN_TOKEN = random_password.admin_token.result
    # Eviction: an entry that nobody reads or writes for 7 days goes, as in the
    # GitHub Actions cache and in Nx's local cache, and the least recently used
    # entries go first when the cache passes 10 GiB.
    CACHE_TTL_HOURS = "168"
    CACHE_MAX_BYTES = tostring(10 * 1024 * 1024 * 1024)
  }
}

# remotecache refuses an ADMIN_TOKEN shorter than 16 characters. A new value
# locks the consumers stack out until the next deploy, so it stays.
resource "random_password" "admin_token" {
  length  = 64
  special = false

  lifecycle {
    prevent_destroy = true
  }
}

# Updating the compose only stores it. The stack does not deploy: the release
# job of the deploy workflow runs zukhruf's dokploy-deploy and wait-for-health
# actions after an apply that changed the stack (tofu-apply's `changed`), and
# after any infra change since the last successful deploy, so a failed rollout
# is retried by the next run.
