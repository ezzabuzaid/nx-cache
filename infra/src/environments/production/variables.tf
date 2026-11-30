# CI renders an unset secret as "", so each variable refuses an empty value.
variable "dokploy_api_key" {
  description = "Dokploy API key supplied through TF_VAR_dokploy_api_key."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.dokploy_api_key) > 0
    error_message = "The Dokploy API key is empty: set DOKPLOY_API_KEY."
  }
}
