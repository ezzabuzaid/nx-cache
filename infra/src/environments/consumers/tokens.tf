# One remotecache token per repository and permission, and one read-only token
# per reader machine (consumers.tf). The server has no update, so a change of
# id or permission makes a new token.
resource "restapi_object" "token" {
  for_each = local.tokens

  path         = "/v1/admin/tokens"
  destroy_path = "/v1/admin/tokens/{id}"
  data = jsonencode({
    id         = each.value.id
    permission = each.value.permission
  })
  force_new = ["id", "permission"]

  read_search = {
    results_key  = "tokens"
    search_key   = "id"
    search_value = "{id}"
  }
}

locals {
  token_values = {
    for key, token in restapi_object.token : key => sensitive(jsondecode(token.create_response).value)
  }
}
