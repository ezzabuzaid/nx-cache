terraform {
  # Git is the state store: the encrypted state is committed at
  # infra/src/terraform.tfstate, and the apply workflow commits it back.
  backend "local" {
    path = "../../terraform.tfstate"
  }
}
