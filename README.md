# AWS Three-Tier Architecture with Terraform

A private FastAPI application behind a public load balancer, with a private MySQL database. The server has no public IP, no SSH and no NAT Gateway, and the application logs in to the database with a short-lived IAM token instead of a password.

**Status:** v2 in progress. The application runs on a single EC2 instance, so it is not highly available yet. See the [roadmap](#roadmap).

## Architecture

```mermaid
flowchart LR
    U[Users] -->|HTTP 80| ALB

    subgraph VPC["VPC 10.30.0.0/16, two Availability Zones"]
        subgraph Public["Public subnets"]
            ALB[Application Load Balancer]
        end
        subgraph App["Private app subnets"]
            EC2[EC2: FastAPI on port 8000]
            EP[Interface endpoints: ssm, ssmmessages]
        end
        subgraph Data["Private database subnets"]
            RDS[(RDS MySQL 8.4)]
        end
        GW[S3 gateway endpoint]
    end

    ALB -->|8000| EC2
    EC2 -->|3306, TLS + IAM token| RDS
    EC2 --> GW --> S3[S3: application releases]
    EC2 --> EP --> SSM[Session Manager]
```

| Subnets | CIDR | Internet route |
|---|---|---|
| Public | `10.30.1.0/24`, `10.30.2.0/24` | Internet Gateway |
| Application | `10.30.11.0/24`, `10.30.12.0/24` | None |
| Database | `10.30.21.0/24`, `10.30.22.0/24` | None |

## Design decisions

| Decision | Reason | Trade-off |
|---|---|---|
| VPC endpoints instead of NAT | The server has no path to the internet | Python packages must be shipped with the release |
| Session Manager instead of a bastion | No open SSH port and no keys; access is controlled by IAM | Two interface endpoints are billed hourly |
| IAM database authentication | No database password on the server | Tokens last 15 minutes, so each new connection needs a valid one |
| Server installs itself with `user_data` | A replaced server needs no manual work | First boot takes longer than with a prebuilt AMI |
| Release folder named by content hash | Every version is kept apart; a change builds a new server | Brief downtime while there is only one server |
| Single-AZ RDS by default | Lower cost in development | No automatic failover unless `db_multi_az = true` |

## Security

- Security groups reference each other: internet → ALB → EC2 → RDS.
- The EC2 role can read the release bucket, use Session Manager, and connect as one MySQL user. It cannot read the RDS master secret.
- IMDSv2 is required. EC2 and RDS storage, the S3 buckets and the Terraform state are encrypted.
- The database certificate is verified against the RDS CA bundle.

## Deploy

You need Terraform 1.10+, AWS CLI v2, the Session Manager plugin, and Python 3 with `pip install PyMySQL`.

**1. Create the state bucket (once per AWS account)**

```bash
cd bootstrap
terraform init
terraform apply
cd ..
```

Copy `backend.hcl.example` to `backend.hcl` and enter the bucket name from the output.

**2. Create the infrastructure**

```bash
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

**3. Create the application's database user**

Print the tunnel command, then run it in a second terminal and leave it open:

```bash
terraform output -raw db_tunnel_command
```

In the first terminal:

```bash
python scripts/create_db_user.py
```

**4. Test**

```bash
terraform output -raw alb_url
```

Open `/health` and `/db-health` under that address. `/health` checks only the application, so a database outage does not take servers out of the load balancer.

## Proof

## Proof

![Health check](docs/images/health.png)
![Database login with IAM](docs/images/db-health.png)

## Lesson learned

`/health` worked, but `/db-health` returned 503 even though the MySQL user existed. A custom PyMySQL plugin prepared the IAM token but never sent it, so MySQL rejected the login. PyMySQL already supports `mysql_clear_password`, so removing the plugin fixed it.

## Troubleshooting

Connect with `aws ssm start-session --target <instance_id>`, then:

| Symptom | Check |
|---|---|
| ALB returns 502 or 503 | `sudo cat /var/log/cloud-init-output.log` for the installation |
| Service does not start | `sudo journalctl -u three-tier-app -n 100` |
| `/db-health` returns 503 | Same log; confirm that step 3 was run for this database |

## Clean up

```bash
terraform destroy
```

This deletes the database without a final snapshot. The state bucket is kept.

## Limitations

- One EC2 instance in one Availability Zone
- HTTP only
- No CI pipeline, alarms or central application logs yet

## Roadmap

- [x] Modular network, security, database and load balancer
- [x] Remote state and self-installing server
- [ ] Auto Scaling Group across two Availability Zones
- [ ] Instance-loss and RDS failover tests with measured recovery times
- [ ] GitHub Actions with OIDC: format, validate, security scan, plan
- [ ] CloudWatch alarms with SNS
- [ ] HTTPS with ACM and Route 53

## Author

**Sadık Gök**, AWS Certified Solutions Architect – Associate · [GitHub](https://github.com/sadikgok)
