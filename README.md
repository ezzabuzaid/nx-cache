# nx-cache

This repo runs an Nx remote cache for other repositories. It deploys [remotecache](https://remotecache.dev) (thilak-rao/remotecache, MIT) to a Dokploy server, and it gives each consumer repository the cache URL and its own tokens.

The commands are in [AGENTS.md](./AGENTS.md).

## What it deploys

- One container: the upstream image `ghcr.io/thilak-rao/remotecache`, pinned by digest in [infra/compose.dokploy.yml](./infra/compose.dokploy.yml).
- One volume that holds the cache entries and the token database.
- An HTTPS host with a Let's Encrypt certificate, through Dokploy's Traefik. Nx's client checks the certificate against the OS trust store, so it must be a real one.
- Eviction: an entry that nobody reads or writes for 7 days goes, and the least recently used entries go first when the cache passes 10 GiB.

## How it deploys

Only CI changes the server. Nobody runs `tofu apply` by hand.

1. A push to `main` runs CI ([ci.yml](./.github/workflows/ci.yml)).
2. A green CI run starts Deploy ([deploy.yml](./.github/workflows/deploy.yml)). It applies the production stack ([infra/src/environments/production](./infra/src/environments/production)) through zukhruf's `dokploy-stack` module, rolls out the compose, and waits until `https://<host>/ready` answers.
3. A successful deploy starts Consumers ([consumers.yml](./.github/workflows/consumers.yml)). It applies the consumers stack ([infra/src/environments/consumers](./infra/src/environments/consumers)).

The consumers stack makes two remotecache tokens for each consumer repository: a read-only one and a full one. It writes them into that repository:

| Where                                | Name                                       | Value               |
| ------------------------------------ | ------------------------------------------ | ------------------- |
| Actions variable                     | `NX_SELF_HOSTED_REMOTE_CACHE_SERVER`       | the cache URL       |
| Actions secret                       | `NX_SELF_HOSTED_REMOTE_CACHE_ACCESS_TOKEN` | the read-only token |
| Secret of the `nx-cache` environment | `NX_SELF_HOSTED_REMOTE_CACHE_ACCESS_TOKEN` | the full token      |

Only the `main` branch can use the `nx-cache` environment. A job that sets `environment: nx-cache` writes to the cache; every other job reads.

The consumers stack also makes one read-only remotecache token for each reader machine in `local.readers` of [consumers.tf](./infra/src/environments/consumers/consumers.tf). The token id is `reader-<name>`. No repository holds a reader token, so you can remove the access of one machine and keep the access of all other machines. To get the token, run `tofu output -json reader_tokens` in the consumers stack on that machine, or, with no passphrase on the machine, run the [Reader token](./.github/workflows/reader-token.yml) workflow with the machine's age public key: it uploads the URL and token as JSON encrypted to that key, an artifact that expires after a day, for the machine to decrypt straight into its store. Keep the URL and the token in that machine's own secret store, under the accounts `NX_SELF_HOSTED_REMOTE_CACHE_SERVER` and `NX_SELF_HOSTED_REMOTE_CACHE_ACCESS_TOKEN`: on macOS the Keychain (service `nx-cache-local`); on Linux systemd encrypted credentials named `nx-cache-local.<account>` in `~/.config/credstore.encrypted` (`systemd-creds --user encrypt --name=nx-cache-local.<account> - <file>`, the value on stdin). Never keep them in a plain file or a repository.

On the reader machine, give Nx the URL and the token as `NX_SELF_HOSTED_REMOTE_CACHE_SERVER` and `NX_SELF_HOSTED_REMOTE_CACHE_ACCESS_TOKEN`, and only while `GET <url>/ready` answers: Nx 24 stops the whole run when a read from the remote cache fails, so a server that is down must mean no cache, not a failed run.

Both states are encrypted and committed to git, at `infra/src/terraform.tfstate` and `infra/src/consumers.tfstate`.

### Apply the consumers stack again

To apply the consumers stack again without a deploy, start a new Consumers run:

```sh
gh workflow run consumers.yml -R ezzabuzaid/nx-cache --ref main
```

Do not rerun an old run. A rerun keeps the commit of its first attempt, and zukhruf's `tofu-apply` stops a run when its commit is not the head of `main` (zukhruf #6727). Before zukhruf added this check, a rerun of run 46443662888 planned from an old state: it tried to create again what existed, got 409 on each variable and token, and left four branch policies outside any state.

## Deploy it for another owner

1. Make a repository from this one.
2. Change the server:
   - `infra/src/environments/production/providers.tf`: the Dokploy API URL.
   - `infra/src/environments/production/dns.tf`: the name of the Hetzner server that runs Dokploy.
3. List the consumer repositories in `infra/src/environments/consumers/consumers.tf`.
4. Add these repository secrets:

   | Secret                     | What it is                                                                                                                                                                                                                                       |
   | -------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
   | `TF_ENCRYPTION_PASSPHRASE` | The key of both states, 16 characters or more. Keep a copy: without it, the states cannot be read.                                                                                                                                               |
   | `DOKPLOY_API_KEY`          | An API key of the Dokploy panel.                                                                                                                                                                                                                 |
   | `HCLOUD_TOKEN`             | A Hetzner Cloud token that can read the server.                                                                                                                                                                                                  |
   | `GH_OWNER_TOKENS`          | A JSON object of owner to GitHub token, such as `{"acme":"github_pat_…"}`. One fine-grained token per owner, on its consumer repositories, with the repository permissions Administration, Environments, Secrets and Variables (read and write). |

5. Push to `main`.

To preview a change on your machine, copy `infra/.env.example` to `infra/.env`, fill it in, and run `npx nx run @nx-cache/infra:preview` (production) or `npx nx run @nx-cache/infra:preview:consumers`.

## Update remotecache

Read the digest of the new tag from GHCR, then replace the tag and the digest in `infra/compose.dokploy.yml`. The next deploy rolls it out.
