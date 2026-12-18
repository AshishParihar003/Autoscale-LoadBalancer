//variables.tf
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Assignment resource group"
  type        = string
  default     = "nimbusretail-1-3-rg"
}

variable "project_name" {
  description = "Project resource naming prefix"
  type        = string
  default     = "nimbusretail"
}

# VM Scale Set configuration
variable "vm_size" {
  description = "Azure VM size selected after availability verification"
  type        = string
  default     = "Standard_B2ts_v2"
}

variable "availability_zone" {
  description = "Availability zone for the VM Scale Set"
  type        = string
  default     = "3"
}

variable "admin_username" {
  description = "Linux VM administrator"
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for Linux VM access"
  type        = string
  sensitive   = true
}

variable "vm_initial_capacity" {
  description = "Initial number of VM instances"
  type        = number
  default     = 2

  validation {
    condition     = var.vm_initial_capacity >= 2 && var.vm_initial_capacity <= 6
    error_message = "Initial VM capacity must be between 2 and 6."
  }
}

variable "vm_min_capacity" {
  description = "Minimum VM instances"
  type        = number
  default     = 2

  validation {
    condition     = var.vm_min_capacity >= 2
    error_message = "Minimum VM capacity must be at least 2."
  }
}

variable "vm_max_capacity" {
  description = "Maximum VM instances"
  type        = number
  default     = 6

  validation {
    condition     = var.vm_max_capacity <= 6 && var.vm_max_capacity >= 2
    error_message = "Maximum VM capacity must be between 2 and 6."
  }
}

# Application Gateway TLS certificate
variable "tls_certificate_path" {
  description = "Path to the Application Gateway PFX certificate"
  type        = string
  default     = ""
}

variable "tls_certificate_password" {
  description = "Password for the Application Gateway PFX certificate"
  type        = string
  sensitive   = true
  default     = ""
}
