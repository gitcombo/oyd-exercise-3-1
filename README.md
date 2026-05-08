# Exercise 3.1 — EC2 Compute Module

Reusable Terraform module that provisions an EC2 instance running a Ruby HTTP server.

## Architecture

- **Instance type:** t3.micro (x86_64)  
- **AMI:** ami-0d43f0bb92e485897 (Amazon Linux 2023, us-west-2)
- **Region:** us-west-2

## Usage

```bash
cd infra
terraform init
terraform apply -var-file=envs/dev/dev.tfvars
```

## Endpoints

| Method | Path    | Response                          |
|--------|---------|-----------------------------------|
| GET    | /health | `{"status":"ok","compute":"ec2"}` |
| POST   | /echo   | `{"msg":"hello","compute":"ec2"}` |

## Evidence

```bash
$ aws ec2 describe-instances \
  --filters Name=tag:Name,Values=oyd-exercise-31-dev \
  --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PublicIpAddress]' \
  --output table \
  --region us-west-2 > ../evidence/instance.txt

------------------------------------------------------
|                  DescribeInstances                 |
+----------------------+----------+------------------+
|  i-06dfbb7a7411957a1 |  running |  54.201.149.207  |
+----------------------+----------+------------------+
```

### curl responses

```bash
$ curl http://54.201.149.207:8080/health
{"status":"ok","compute":"ec2"}

$ curl -X POST http://54.201.149.207:8080/echo \
  -H 'Content-Type: application/json' -d '{"msg":"hello"}'
{"msg":"hello","compute":"ec2"}
```

## CI Pipeline Evidence

Pull Request : https://github.com/gitcombo/oyd-exercise-3-1/pull/1
