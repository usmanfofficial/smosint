# smosint — Phase 1 Infrastructure (Terraform)

Infrastructure-as-code for the **Phase 1 MVP**: a single-region AWS deployment
that runs the smosint archival pipeline end-to-end.

## What this provisions

| Layer | Resource | File |
|-------|----------|------|
| Networking | VPC, public/private subnets, NAT, security groups | `network.tf` |
| Frontend | S3 (static site) + CloudFront CDN | `storage.tf`, `cdn.tf` |
| API | ECS Fargate service behind an Application Load Balancer | `ecs.tf` |
| Workers ("agents") | ECS Fargate service polling SQS | `ecs.tf` |
| Queue | SQS jobs queue + dead-letter queue | `queue.tf` |
| State | DynamoDB jobs table (+ `byUser` GSI, TTL) | `storage.tf` |
| Artifacts | S3 bucket (encrypted, auto-expiring ZIPs) | `storage.tf` |
| Registry | ECR repos for API + worker images | `ecr.tf` |
| IAM | Least-privilege task roles | `iam.tf` |
| Observability | CloudWatch log groups, Container Insights | `ecs.tf` |

> Phase 3 upgrades (Fargate **Spot**, autoscaling workers on **SQS queue
> depth**, HTTPS/ACM, WAF) are included as commented-out blocks so you can see
> exactly where they slot in.

## Prerequisites

- Terraform >= 1.6, AWS CLI configured (`aws configure`)
- Docker (to build/push the API + worker images)
- (Optional) A pre-created S3 bucket + DynamoDB table for remote state — see
  `versions.tf`. For a first local run you can comment out the `backend` block.

## Deploy

```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars

# 1) First apply: create ECR repos (leave api_image/worker_image empty)
terraform init
terraform apply

# 2) Build & push images to the ECR URLs from the outputs
#    (terraform output ecr_api_repo / ecr_worker_repo)
#    ... docker build / docker push ...

# 3) Set api_image + worker_image in terraform.tfvars, then re-apply
terraform apply

# 4) Upload the built frontend to the site bucket
aws s3 sync ../../frontend/dist "s3://$(terraform output -raw site_bucket)"
```

Then open the `cloudfront_domain` output in your browser.

## Cost notes (MVP, low traffic)

- **NAT Gateway** and the **ALB** are the main always-on costs (~$30–40/mo
  combined). For a pure demo you can drop the ALB and expose the API via API
  Gateway + Lambda, or remove NAT by using VPC endpoints.
- Fargate, SQS, DynamoDB (on-demand), S3, and CloudFront are pay-per-use and
  near-zero at low volume.
- Switching workers to **Fargate Spot** (Phase 3 block) cuts worker compute by
  ~70%.

## Teardown

```bash
terraform destroy
```

> S3 buckets must be empty to destroy. Empty the site + artifacts buckets first
> (or add `force_destroy = true` to the bucket resources for dev).
