# charlee-iac

Terraform for all of the owner's personal AWS and Cloudflare projects. See README.md for layout and setup.

- Chinese is for conversation only. Everything saved (code, comments, docs, commit messages) must be in English.
- Credentials live only in the git-ignored `.env`. Never print, read aloud or commit its values.
- Never use `~/.aws` or its profiles; they belong to other projects on this machine.
- Load credentials for non-interactive commands by running `source ./.envrc` from the repo root first.
