# The production stack owns the server: its host and its ADMIN_TOKEN. This
# stack runs after the deploy workflow has rolled the server out, so the
# server answers when the tokens are made.
data "terraform_remote_state" "production" {
  backend = "local"

  config = {
    path = "${path.module}/../../terraform.tfstate"
  }
}

locals {
  cache_url = "https://${data.terraform_remote_state.production.outputs.host}"
}
