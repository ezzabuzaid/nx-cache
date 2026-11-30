variable "github_tokens" {
  description = "A GitHub token for each owner of local.repositories, as a JSON object of owner to token, supplied through TF_VAR_github_tokens."
  type        = map(string)
  sensitive   = true

  # CI renders an unset secret as "".
  validation {
    condition     = length(var.github_tokens) > 0 && alltrue([for token in values(var.github_tokens) : length(token) > 0])
    error_message = "The GitHub tokens are empty: set the GH_OWNER_TOKENS secret."
  }
}
