output "cache_url" {
  description = "The URL of the cache, as each repository's NX_SELF_HOSTED_REMOTE_CACHE_SERVER variable holds it."
  value       = local.cache_url
}

# Read on the machine itself with `tofu output -json reader_tokens`, and keep
# the token in an owner-only file there (~/.config/nx-cache-local/remote-cache.env,
# mode 600), the same on macOS and Linux; never in a repository.
output "reader_tokens" {
  description = "The read-only token of each machine in local.readers."
  value       = { for reader in local.readers : reader => local.token_values["reader:${reader}"] }
  sensitive   = true
}
