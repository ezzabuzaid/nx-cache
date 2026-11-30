output "cache_url" {
  description = "The URL of the cache, as each repository's NX_SELF_HOSTED_REMOTE_CACHE_SERVER variable holds it."
  value       = local.cache_url
}
