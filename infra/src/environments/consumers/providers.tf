# remotecache's admin API. A token's value comes only in the response that
# creates it, which the resource keeps as create_response; a read finds the
# token by its id in the list, so a token that the server lost is made again.
provider "restapi" {
  uri                   = local.cache_url
  bearer_token          = data.terraform_remote_state.production.outputs.admin_token
  id_attribute          = "id"
  create_returns_object = true

  retries {
    max_retries = 5
  }
}

# One configuration for each owner of local.repositories, with that owner's
# token: a fine-grained token reaches the repositories of one owner only.
provider "github" {
  alias    = "by_owner"
  for_each = local.owners

  owner = each.key
  token = var.github_tokens[each.key]
}
