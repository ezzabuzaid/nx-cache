terraform {
  # Git is the state store: the encrypted state is committed at
  # infra/src/consumers.tfstate, and the consumers workflow commits it back.
  backend "local" {
    path = "../../consumers.tfstate"
  }
}
