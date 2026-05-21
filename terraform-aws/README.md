# AWS Infrastructure with Terraform

A production-style AWS infrastructure provisioned entirely with Terraform. This project creates a custom VPC with public and private subnets, an EC2 instance, a security group, an S3 bucket with versioning, and uses remote state management with S3 + DynamoDB locking.

---

## Architecture Diagram

```
                        ┌─────────────┐
                        │   Internet  │
                        └──────┬──────┘
                               │
                        ┌──────▼──────────────┐
                        │  Internet Gateway   │
                        │  aws_internet_gateway│
                        └──────┬──────────────┘
                               │
                        ┌──────▼──────────────┐
                        │    Route Table      │
                        │  0.0.0.0/0 → IGW   │
                        └──────┬──────────────┘
                               │
┌──────────────────────────────▼──────────────────────────────────┐
│                     VPC  (10.0.0.0/16)                          │
│                       aws_vpc.custom_vpc                        │
│                                                                 │
│  ┌─────────────────────────┐   ┌───────────────────────────┐   │
│  │    Public Subnet        │   │     Private Subnet        │   │
│  │    10.0.1.0/24          │   │     10.0.2.0/24           │   │
│  │                         │   │                           │   │
│  │  ┌───────────────────┐  │   │  No public IP assigned    │   │
│  │  │   EC2 Instance    │──┼───┼──► (Future: RDS, cache)   │   │
│  │  │ t2.micro · pub IP │  │   │                           │   │
│  │  └───────────────────┘  │   └───────────────────────────┘   │
│  │  ┌───────────────────┐  │                                    │
│  │  │  Security Group   │  │                                    │
│  │  │  Ports 22,80,443  │  │                                    │
│  │  └───────────────────┘  │                                    │
│  └─────────────────────────┘                                    │
└─────────────────────────────────────────────────────────────────┘
          │
          ▼
  ┌───────────────┐      ┌────────────────────┐
  │   S3 Bucket   │      │  TF Remote State   │
  │  Versioning ✓ │      │  S3 + DynamoDB lock│
  └───────────────┘      └────────────────────┘
```

---

## Resources Created

### VPC (`aws_vpc`)
The Virtual Private Cloud is the foundational network boundary for all resources. It uses a `/16` CIDR block (`10.0.0.0/16`), giving up to 65,536 IP addresses. All other resources live inside this isolated network.

### Subnets (`aws_subnet`)
Two subnets are provisioned using a `for_each` loop over a map variable, making it easy to scale:

| Subnet | CIDR | Public IP | Purpose |
|---|---|---|---|
| `public_subnet` | 10.0.1.0/24 | Yes | EC2, public-facing workloads |
| `private_subnet` | 10.0.2.0/24 | No | Future: databases, caches |

### Internet Gateway (`aws_internet_gateway`)
Attaches to the VPC and allows communication between resources in the public subnet and the internet. Without this, no traffic can flow in or out.

### Route Table (`aws_route_table`) + Association
A custom route table adds a default route (`0.0.0.0/0`) pointing to the Internet Gateway. It is explicitly associated with the public subnet only — the private subnet has no such route, keeping it isolated from the internet.

### EC2 Instance (`aws_instance`)
A `t2.micro` instance (free-tier eligible) deployed in the public subnet. It uses an Amazon Linux AMI and auto-assigns a public IP so it is reachable over the internet.

### Security Group (`aws_security_group`) + Ingress Rules
A security group acts as a virtual firewall for the EC2 instance. Ingress rules are dynamically created using `for_each` over the `ingress_ports` variable:

| Port | Protocol | Purpose |
|---|---|---|
| 22 | TCP | SSH access |
| 80 | TCP | HTTP web traffic |
| 443 | TCP | HTTPS web traffic |

The CIDR source for ingress is scoped to the VPC's own CIDR block for security.

### S3 Bucket (`aws_s3_bucket`) + Versioning
An S3 bucket is created with versioning enabled. Versioning protects against accidental deletion and overwrites by keeping a full history of every object version.

### Remote State Backend (S3 + DynamoDB)
Terraform state is stored remotely in a pre-existing S3 bucket (`mys3-bucket-tfstate`) with encryption enabled. A DynamoDB table (`terraform-state-lock`) provides state locking, preventing concurrent `terraform apply` operations from corrupting the state file.

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) v1.0+
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) configured with valid credentials
- An AWS account with IAM permissions for VPC, EC2, S3, and DynamoDB
- A pre-created S3 bucket named `mys3-bucket-tfstate` for remote state
- A pre-created DynamoDB table named `terraform-state-lock` with `LockID` as the partition key

---

## Project Structure

```
.
├── main.tf              # All resource definitions (VPC, subnets, EC2, S3, etc.)
├── variables.tf         # Input variable declarations
├── terraform.tfvars     # Variable values (subnets, ports)
├── provider.tf          # AWS provider configuration (region: us-east-1)
├── outputs.tf           # Output values
└── README.md            # This file
```

---

## Variables

| Variable | Type | Default | Description |
|---|---|---|---|
| `vpc_cidr` | string | `10.0.0.0/16` | CIDR block for the VPC |
| `vpc_name` | string | `custom-vpc` | Name tag for the VPC |
| `subnet` | map(object) | — | Map of subnet configs (CIDR + public flag) |
| `ig_name` | string | `ig` | Name of the Internet Gateway |
| `rt_name` | string | `routing-table` | Name of the Route Table |
| `rt_cidr` | string | `0.0.0.0/0` | CIDR for the default route |
| `ami` | string | `ami-091138d0f0d41ff90` | AMI ID for the EC2 instance |
| `instance_type` | string | `t2.micro` | EC2 instance type |
| `ec2_name` | string | `Terraform project` | Name tag for EC2 |
| `sg_name` | string | `allow_tls` | Name of the security group |
| `ingress_ports` | list(number) | — | Ports to allow inbound |
| `bucketname` | string | `myninad-bucket-2026-dev` | S3 bucket name |

---

## How to Run

### 1. Clone the repository
```bash
git clone <your-repo-url>
cd <repo-folder>
```

### 2. Configure AWS credentials
```bash
aws configure
# Enter: Access Key, Secret Key, Region (us-east-1), Output format (json)
```

### 3. Set up remote state prerequisites
Create the S3 bucket for state (one-time setup):
```bash
aws s3api create-bucket --bucket mys3-bucket-tfstate --region us-east-1
aws s3api put-bucket-versioning \
  --bucket mys3-bucket-tfstate \
  --versioning-configuration Status=Enabled
```

Create the DynamoDB table for state locking (one-time setup):
```bash
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

### 4. Initialize Terraform
```bash
terraform init
```

### 5. Preview the execution plan
```bash
terraform plan
```

### 6. Apply the configuration
```bash
terraform apply
```
Type `yes` when prompted to confirm.

### 7. Destroy resources (when done)
```bash
terraform destroy
```

---

## Outputs

After a successful `terraform apply`, the following values are displayed:

| Output | Description |
|---|---|
| `vpc-name` | Name tag of the created VPC |
| `public-subnet-name` | Name of the public subnet |
| `private-subnet-name` | Name of the private subnet |
| `ig-name` | Name of the Internet Gateway |
| `rt-name` | Name of the Route Table |
| `ec2-name` | Name of the EC2 instance |
| `s3-name` | Name of the S3 bucket |

---

## Key Design Decisions

**`for_each` for subnets and security group rules** — Instead of hardcoding individual resources, `for_each` loops over input maps and lists. This makes it easy to add more subnets or open new ports by simply updating `terraform.tfvars`, without changing any resource logic.

**Remote state with locking** — State is stored in S3 (not locally) so the configuration can be safely shared across a team. DynamoDB locking ensures only one person can apply changes at a time, preventing state corruption.

**Public/private subnet separation** — The EC2 instance lives in the public subnet with an internet-routable IP. The private subnet has no route to the Internet Gateway, making it suitable for sensitive workloads like databases in future iterations.

**Versioning on S3** — Enabling versioning on the application bucket protects against accidental data loss and supports compliance requirements.

---

## Day 9 — Learning Progress

This project is part of a 30-day Terraform learning challenge. By Day 9, this infrastructure covers:

- Custom VPC with CIDR planning
- Multi-subnet architecture (public + private)
- Internet Gateway and Route Table association
- Dynamic resource creation with `for_each`
- EC2 provisioning with security groups
- S3 with versioning
- Remote state management with locking

---

## Author

Ninad · Terraform 30-Day Challenge
