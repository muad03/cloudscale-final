variable "student_name" {
  description = "Student name, used in resource names and tags"
  type        = string
  default     = "muad-aladl"
}

variable "location" {
  description = "Azure region (must be allowed by the Azure for Students policy)"
  type        = string
  default     = "polandcentral"
}

variable "acr_name" {
  description = "Registry name: letters and numbers only, unique in all of Azure"
  type        = string
  default     = "muadaladl3719acr"
}

variable "node_count" {
  description = "Number of AKS worker nodes"
  type        = number
  default     = 2
}

variable "node_size" {
  description = "VM size of each worker node"
  type        = string
  default     = "Standard_B2s"
}

variable "github_subject_prefix" {
  description = "How GitHub identifies this repository to Azure, for example repo:owner@123/name@456"
  type        = string
}
