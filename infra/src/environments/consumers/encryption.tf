variable "tf_encryption_passphrase" {
  description = "Passphrase for the Git-tracked encrypted state and saved plans."
  type        = string
  sensitive   = true

  # CI renders an unset secret as "".
  validation {
    condition     = length(var.tf_encryption_passphrase) > 0
    error_message = "The passphrase is empty: set TF_ENCRYPTION_PASSPHRASE."
  }
}

# The names match production/encryption.tf: the encrypted production state
# names its key provider, so terraform_remote_state decrypts it with the same
# passphrase.
terraform {
  encryption {
    key_provider "pbkdf2" "nx_cache" {
      passphrase = var.tf_encryption_passphrase
    }
    method "aes_gcm" "nx_cache" {
      keys = key_provider.pbkdf2.nx_cache
    }
    state {
      method   = method.aes_gcm.nx_cache
      enforced = true
    }
    plan {
      method   = method.aes_gcm.nx_cache
      enforced = true
    }
    remote_state_data_sources {
      default {
        method = method.aes_gcm.nx_cache
      }
    }
  }
}
