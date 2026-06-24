# Production-Ready 3-Tier Architecture on AWS with Terraform

A modular, reusable Infrastructure-as-Code project that deploys a secure **3-tier architecture** on AWS using **Terraform modules**. The entire environment — network, servers, and database — is defined in code and can be created or destroyed with a single command.

---

## Architecture

```
                Internet
                   │
        ┌──────────▼───────────┐  Public subnet
        │   WEB TIER           │  EC2 + Nginx (registration form)
        │   HTTP/HTTPS only    │  reachable from the internet
        └──────────┬───────────┘
                   │
        ┌──────────▼───────────┐  Private subnet
        │   APP TIER           │  EC2 backend, NO public IP
        │   from web tier only │  reachable only from the web tier
        └──────────┬───────────┘
                   │
        ┌──────────▼───────────┐  Private subnet
        │   DATABASE TIER      │  RDS MySQL, not publicly accessible
        │   from app tier only │  reachable only from the app tier
        └──────────────────────┘
```

Each tier is more restricted than the one above it. The database cannot be reached from the internet at all — only the app tier can connect to it, and only the web tier can reach the app tier. That layered isolation is the core of a secure 3-tier design.

## Modules

The infrastructure is split into three reusable Terraform modules:

| Module | Builds |
|--------|--------|
| **vpc** | Custom VPC, 2 public + 2 private subnets across 2 AZs, Internet Gateway, NAT Gateway, route tables and associations |
| **ec2** | Web tier (public Nginx server) and app tier (private server), plus their security groups |
| **rds** | MySQL database, DB subnet group, and a security group locked to the app tier |

The root configuration (`main.tf`) calls all three modules and wires them together — passing the VPC's outputs into the EC2 and RDS modules so the tiers connect.

## Project Structure

```
terraform-3tier/
├── provider.tf            # AWS provider + region
├── variables.tf           # root input variables
├── main.tf                # calls the three modules
├── outputs.tf             # web IP, app private IP, RDS endpoint
├── terraform.tfvars       # secret values (gitignored, NOT committed)
├── .gitignore
└── modules/
    ├── vpc/
    ├── ec2/
    └── rds/
```

## Prerequisites

- Terraform >= 1.5
- AWS CLI v2, configured with credentials (`aws configure`)
- An AWS account

## Deployment Steps

1. **Provide the database password.** Create a `terraform.tfvars` file (never committed) containing:
   ```hcl
   db_password = "YourStrongPassword"
   ```
2. **Initialize** (downloads the AWS provider and registers modules):
   ```bash
   terraform init
   ```
3. **Preview** what will be built (creates nothing, costs nothing):
   ```bash
   terraform plan
   ```
4. **Deploy** the full stack (~5–10 min; billing starts here):
   ```bash
   terraform apply
   ```
   After it completes, Terraform prints the web server's public IP. Open it in a browser to see the registration form.
5. **Destroy** everything the same session to stop charges:
   ```bash
   terraform destroy
   ```

## Security Best Practices Applied

- **Network isolation:** app and database tiers live in private subnets with no inbound internet access.
- **Security group chaining:** each tier only accepts traffic from the tier directly above it (web → app → database), rather than from open IP ranges.
- **Database is not publicly accessible** (`publicly_accessible = false`) and only accepts MySQL connections from the app tier's security group.
- **No hardcoded secrets:** the database password is supplied via `terraform.tfvars`, which is excluded from version control along with Terraform state files (state can contain secrets).
- **Least-exposure web tier:** the web security group opens only HTTP and HTTPS — no SSH.

## Cost Note

This architecture uses a **NAT Gateway** and an **RDS instance**, which bill by the hour from the moment they exist. To keep costs near zero, this project is designed to be deployed, verified, and destroyed in the same session via `terraform destroy`. A single NAT Gateway is used (rather than one per AZ) to reduce cost.

## Challenges Faced

- Understanding how Terraform modules pass data to each other through inputs and outputs.
- Getting the security group chaining right so each tier is reachable only from the correct source.
- Handling the database password securely with `terraform.tfvars` and `.gitignore` instead of hardcoding it.
- Managing the cost discipline of building and destroying real infrastructure in one session.

## Future Improvements

- Use one NAT Gateway per AZ for high availability.
- Wire the web → app → database data flow end to end (the app tier currently runs as an isolated backend placeholder).
- Add an Application Load Balancer and an Auto Scaling Group for the web tier.
- Store Terraform state remotely (S3 + DynamoDB lock) instead of locally.
- Provision the application with Ansible.
```
