variable "region" {
  type        = string
  description = "AWS Region"
  default     = "ap-northeast-2"
}

variable "project" {
  type        = string
  description = "Project prefix for naming"
  default     = "ueba"
}

variable "env" {
  type        = string
  description = "Environment name"
  default     = "dev"
}

variable "log_retention_days" {
  type        = number
  description = "S3 lifecycle expiration days for CloudTrail logs"
  default     = 14
}
