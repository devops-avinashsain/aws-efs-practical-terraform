# aws-efs-practical-terraform
Implement Amazon EFS using Terraform (Infrastructure as Code), including EFS, EC2 instances, IAM roles, security groups, mount targets, and shared storage.

## Architecture (ap-south-1)

```
                Web-Server-SG: HTTP 80 + SSH 22 from 0.0.0.0/0
                 ┌──────────────────────┴──────────────────────┐
   ap-south-1a   Web-Server-1 (t2.micro)          Web-Server-2 (t2.micro)   ap-south-1b
                 └──────────── NFS 2049 ─────┬────── NFS 2049 ─┘
                                   Amazon EFS (mount target per AZ)
                                   Efs-Sg: NFS 2049 from Web-Server-SG only
```

| File | What it creates |
|---|---|
| `security_groups.tf` | `Web-Server-SG` (80, 22) and `Efs-Sg` (2049 from Web-Server-SG) |
| `efs.tf` | Encrypted EFS file system + mount targets in 1a and 1b |
| `iam.tf` | EC2 role/instance profile: EFS client mount/write (IAM auth) + SSM Session Manager |
| `ec2.tf` | Web-Server-1 and Web-Server-2 (Amazon Linux 2023), one per AZ |
| `templates/user_data.sh.tftpl` | Installs httpd + amazon-efs-utils, mounts EFS at `/var/www/html` over TLS |

Uses the account's **default VPC** and its default subnets in ap-south-1a/1b.

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars   # optional: set key_name, ssh_cidr
terraform init
terraform plan
terraform apply
```

Open both `web_server_urls` outputs — both serve the same `index.html` from EFS.
`/servers.txt` lists each server that mounted the share.

Verify shared storage: connect to Web-Server-1 (SSH or Session Manager), edit
`/var/www/html/index.html`, then refresh Web-Server-2's URL — the change appears there too.

```bash
terraform destroy
```
