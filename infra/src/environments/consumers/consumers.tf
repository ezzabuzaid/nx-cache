# The repositories that use the cache. Each gets its own tokens, so one
# repository can lose its access without the others. Add a repository here,
# and a token of its owner to the GH_OWNER_TOKENS secret.
locals {
  repositories = [
    "JanuaryLabs/zukhruf",
    "JanuaryLabs/deepagents",
    "JanuaryLabs/sdk-it",
    "ezzabuzaid/elt",
  ]

  consumers = {
    for full_name in local.repositories : full_name => {
      owner = split("/", full_name)[0]
      name  = split("/", full_name)[1]
    }
  }

  owners = toset([for consumer in values(local.consumers) : consumer.owner])

  # The machines that only read the cache, such as a developer machine whose
  # agent shells read it (zukhruf #6679). Each gets a read-only token of its
  # own, which no repository holds, so one machine can lose its access alone.
  readers = [
    "ezzabuzaid-mac",
    "devbox",
  ]

  # Only the main branch writes (the environment below); every other run
  # reads. A token id is part of the delete path, so it has no slash.
  consumer_tokens = merge([
    for full_name, consumer in local.consumers : {
      for permission in ["full", "readonly"] : "${full_name}:${permission}" => {
        id         = "${consumer.owner}-${consumer.name}-${permission}"
        permission = permission
      }
    }
  ]...)

  reader_tokens = {
    for reader in local.readers : "reader:${reader}" => {
      id         = "reader-${reader}"
      permission = "readonly"
    }
  }

  tokens = merge(local.consumer_tokens, local.reader_tokens)
}
