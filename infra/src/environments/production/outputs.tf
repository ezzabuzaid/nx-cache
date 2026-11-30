output "dokploy_api" {
  description = "Dokploy API base URL; the release job of the deploy workflow calls compose.deploy there."
  value       = local.dokploy_host
}

output "compose_id" {
  description = "Dokploy compose ID of the stack, for API calls such as compose.one and compose.deploy."
  value       = module.stack.compose_id
}

output "host" {
  description = "The public host of remotecache; the release job waits for https://<host>/ready."
  value       = local.host
}

output "admin_token" {
  description = "The ADMIN_TOKEN of remotecache; the consumers stack reads it to manage the tokens."
  value       = random_password.admin_token.result
  sensitive   = true
}
