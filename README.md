# charlee-iac

Terraform for my personal AWS and Cloudflare projects.

## Layout

| Path | Purpose |
| --- | --- |
| `resources/<project>/` | One Terraform root per project, each with its own state |
| `resources/bootstrap/` | Creates the S3 bucket that holds the state of all other projects |
| `resources/_template/` | Starting point for a new project |
| `modules/` | Modules shared between projects |
| `bin/check-credentials` | Checks that the loaded credentials work |

## Credentials

Credentials live in `.env` at the repo root, which is git-ignored. `.envrc` loads them and makes the AWS CLI and
Terraform ignore `~/.aws`, so this repo never touches the AWS profiles of other projects. If a credential is missing,
commands fail instead of falling back to another account.

### 1. Load automatically with direnv

```bash
sudo apt install direnv
echo 'eval "$(direnv hook bash)"' >> ~/.bashrc
exec bash
```

Without direnv, run `source ./.envrc` from the repo root in each new shell. The variables then stay set until that
shell is closed.

### 2. Create the AWS access key

1. In the AWS console, go to **IAM > Users > Create user**. Name it `charlee-iac`, without console access.
2. Attach the `AdministratorAccess` policy, or something narrower if you know what you will manage.
3. Open the user, then **Security credentials > Create access key > Command Line Interface (CLI)**.

Do not create access keys for the root user.

### 3. Create the Cloudflare API token

1. In the Cloudflare dashboard, go to **My Profile > API Tokens > Create Token > Create Custom Token**.
2. Add the permissions you need. For DNS: **Zone / Zone / Read** and **Zone / DNS / Edit**. For
   redirect rules: **Zone / Single Redirect / Edit**. Add others, such as **Account / Workers Scripts / Edit**, when a
   project needs them.
3. Limit the token to your own account and zones.

The account ID is in the dashboard URL: `dash.cloudflare.com/<account-id>`.

### 4. Fill in `.env`

```bash
install -m 600 .env.example .env
"${EDITOR:-nano}" .env
direnv allow            # or: source ./.envrc
bin/check-credentials
```

direnv reloads when `.env` changes. Run `direnv allow` again only after `.envrc` itself changes.

## Create the state bucket (once)

```bash
cd resources/bootstrap
terraform init
terraform apply
```

The bucket is created in `AWS_REGION`. Keep that value unchanged afterwards, because the S3 backend uses it to find the
bucket. To use another region in one project, set `region` in its `provider "aws"` block.

S3 bucket names are globally unique. If `charlee-iac-tfstate` is taken, change it in `resources/bootstrap/main.tf` and
`resources/_template/terraform.tf`.

The bootstrap project keeps its own state locally and git-ignored. If that file is lost, the bucket is unaffected and
can be brought back under management with `terraform import`.

## Add a project

```bash
name=my-project
cp -r resources/_template "resources/$name"
sed -i "s|_template/|$name/|" "resources/$name/terraform.tf"
cd "resources/$name"
terraform init
```

Add resources in `main.tf`, then run `terraform plan` and `terraform apply`. Remove the provider you do not use. Commit
`.terraform.lock.hcl`.
