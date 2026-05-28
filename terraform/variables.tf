variable "environment" {
  description = "Entorno (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El environment debe ser dev, staging o prod"
  }
}

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "pigbank"
}

variable "aws_region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "tags" {
  description = "Tags comunes para todos los recursos"
  type        = map(string)
  default = {
    Project     = "PigBank"
    ManagedBy   = "Terraform"
  }
}

variable "source_email" {
  description = "Email verificado en SES para enviar notificaciones"
  type        = string
  sensitive   = true
}

variable "lambda_timeout" {
  description = "Timeout en segundos para las funciones Lambda"
  type        = number
  default     = 30
}

variable "lambda_memory_size" {
  description = "Memoria en MB para las funciones Lambda"
  type        = number
  default     = 128
}

variable "log_retention_days" {
  description = "Días de retención de logs en CloudWatch"
  type        = number
  default     = 14
}