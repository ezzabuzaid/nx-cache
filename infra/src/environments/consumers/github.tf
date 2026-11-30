# Each repository reads the cache with its read-only token on every run, and
# writes with its full token only in the nx-cache environment, which only the
# main branch can use. A job that sets `environment: nx-cache` gets the full
# token under the same secret name, since an environment secret wins over a
# repository secret of the same name.
resource "github_actions_variable" "cache_url" {
  for_each = local.consumers
  provider = github.by_owner[each.value.owner]

  repository    = each.value.name
  variable_name = "NX_SELF_HOSTED_REMOTE_CACHE_SERVER"
  value         = local.cache_url
}

resource "github_actions_secret" "readonly_token" {
  for_each = local.consumers
  provider = github.by_owner[each.value.owner]

  repository  = each.value.name
  secret_name = "NX_SELF_HOSTED_REMOTE_CACHE_ACCESS_TOKEN"
  value       = local.token_values["${each.key}:readonly"]
}

resource "github_repository_environment" "nx_cache" {
  for_each = local.consumers
  provider = github.by_owner[each.value.owner]

  repository  = each.value.name
  environment = "nx-cache"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "main" {
  for_each = local.consumers
  provider = github.by_owner[each.value.owner]

  repository     = each.value.name
  environment    = github_repository_environment.nx_cache[each.key].environment
  branch_pattern = "main"
}

resource "github_actions_environment_secret" "full_token" {
  for_each = local.consumers
  provider = github.by_owner[each.value.owner]

  repository  = each.value.name
  environment = github_repository_environment.nx_cache[each.key].environment
  secret_name = "NX_SELF_HOSTED_REMOTE_CACHE_ACCESS_TOKEN"
  value       = local.token_values["${each.key}:full"]
}
