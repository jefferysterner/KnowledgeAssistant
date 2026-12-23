variable "subscription_id" {
  type        = string
  default     = "dc36c9e7-f92b-400c-bc8e-5b73660e19a1"
  description = "Target Azure subscription id."
}

variable "location" {
  type        = string
  default     = "eastus"
  description = "Azure region for all resources."
}

variable "project" {
  type        = string
  default     = "ka"
  description = "Short project code used in resource names."
}

variable "environment" {
  type        = string
  default     = "dev"
  description = "Environment suffix used in resource names."
}

variable "api_image" {
  type        = string
  default     = "mcr.microsoft.com/dotnet/samples:aspnetapp"
  description = "API container image. Defaults to a public placeholder so infrastructure can be created before the first app image exists; the pipeline overrides this with the ACR image."
}

variable "api_min_replicas" {
  type        = number
  default     = 0
  description = "Minimum Container App replicas. 0 enables scale-to-zero (no idle cost)."
}

variable "api_max_replicas" {
  type        = number
  default     = 2
  description = "Maximum Container App replicas."
}

variable "tags" {
  type = map(string)
  default = {
    project     = "knowledge-assistant"
    environment = "dev"
    managed_by  = "terraform"
  }
  description = "Tags applied to all resources."
}
