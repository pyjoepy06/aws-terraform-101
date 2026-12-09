# AWS Terraform Fundamentals
Cloud Accelerator Experience | Hands-on lab

Build a three-tier VPC using explicit resources. No modules, loops, count, or locals.

| Tier | AZ A | AZ B | Routing |
|---|---|---|---|
| Web | 10.0.1.0/24 | 10.0.2.0/24 | Internet gateway |
| App | 10.0.11.0/24 | 10.0.12.0/24 | NAT gateway |
| DB | 10.0.21.0/24 | 10.0.22.0/24 | NAT gateway |

VPC: 10.0.0.0/16. One Apache app server and one MariaDB server in AZ A. AZ B subnets are ready for expansion. This is not an HA deployment. NAT allows package installation and Systems Manager access. No inbound SSH or public instance IPs.

## Deploy
Install Git, AWS CLI and Terraform. Authenticate to AWS (for example, `aws sso login --profile lab` and set `AWS_PROFILE=lab` in your shell). Your identity needs permissions for VPC, EC2, IAM, SSM parameter reads and passing the EC2 role.

```bash
aws sts get-caller-identity
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform output
```
Defaults use us-east-1. To customize, copy terraform.tfvars.example to terraform.tfvars and edit region and both AZs. Use distinct available AZs. Do not commit state or credentials; commit .terraform.lock.hcl after init.

## Build the ALB manually
1. Create an internet-facing Application Load Balancer in the VPC using both web subnets and the output ALB security group.
2. Create an instance target group, HTTP port 80, health check path `/`.
3. Register the app instance and forward the ALB HTTP listener to the target group.
4. Wait for a healthy target, then open the ALB DNS name in a browser.

## Troubleshooting
Use EC2 > Connect > Session Manager to access either instance. Allow a few minutes for bootstrap and SSM registration. On the app run `sudo systemctl status httpd` and `curl localhost`. On DB run `sudo systemctl status mariadb` and `sudo mariadb -e 'SELECT VERSION();'`. Check `/var/log/cloud-init-output.log` if installation fails. The DB is installed only; no remote database user, schema or application integration is configured. Configure those separately using secure credentials if needed.

## Clean up
Delete the manually created ALB and target group first. Then run `terraform destroy`. NAT gateway, public IPv4, EC2 and storage incur charges; ALB also incurs charges. Do not leave the lab running unnecessarily.
