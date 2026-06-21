# ------------------------------------------------------------------------------
# Input variables
# ------------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "eu-central-1"
}

variable "environment" {
  description = "Deployment environment name (e.g. dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Short name used as a prefix for resources."
  type        = string
  default     = "smosint"
}

# --- Networking ---------------------------------------------------------------
variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones to spread subnets across."
  type        = number
  default     = 2
}

# --- Containers ---------------------------------------------------------------
variable "api_image" {
  description = "Container image URI for the API service (ECR). Push it first."
  type        = string
  default     = "" # e.g. 123456789012.dkr.ecr.eu-central-1.amazonaws.com/smosint-api:latest
}

variable "worker_image" {
  description = "Container image URI for the worker/agent (ECR). Push it first."
  type        = string
  default     = "" # e.g. 123456789012.dkr.ecr.eu-central-1.amazonaws.com/smosint-worker:latest
}

variable "api_cpu" {
  description = "Fargate CPU units for the API task (256 = 0.25 vCPU)."
  type        = number
  default     = 512
}

variable "api_memory" {
  description = "Fargate memory (MB) for the API task."
  type        = number
  default     = 1024
}

variable "worker_cpu" {
  description = "Fargate CPU units for each worker task."
  type        = number
  default     = 1024
}

variable "worker_memory" {
  description = "Fargate memory (MB) for each worker task."
  type        = number
  default     = 2048
}

variable "worker_desired_count" {
  description = "Number of worker tasks to run (Phase 1 keeps this small; Phase 3 autoscales on queue depth)."
  type        = number
  default     = 1
}

# --- Storage ------------------------------------------------------------------
variable "artifact_retention_days" {
  description = "Days before downloaded media + ZIP archives are auto-deleted from S3."
  type        = number
  default     = 7
}
