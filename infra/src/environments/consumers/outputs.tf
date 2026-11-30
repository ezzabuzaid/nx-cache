output "cache_url" {
  description = "The URL of the cache, as each repository's NX_SELF_HOSTED_REMOTE_CACHE_SERVER variable holds it."
  value       = local.cache_url
}

# Read on the machine itself with `tofu output -json reader_tokens`, and keep
# the token in its keychain, never in a file.
output "reader_tokens" {
  description = "The read-only token of each machine in local.readers."
  value       = { for reader in local.readers : reader => local.token_values["reader:${reader}"] }
  sensitive   = true
}
