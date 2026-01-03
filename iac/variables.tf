variable "project_name" {
  type        = string
  description = "Name of the project"
}

variable "git_repository" {
  type        = string
  description = "git respository from which this resource is from"
}

variable "cidr_list_to_whitelist" {
  type        = string
  description = "List of CIDR to whitelist to give access to the metabase server, separated by commas"
}

variable "role_to_assume_arn" {
  type        = string
  description = "IAM role ARN to assume to create this stack"
  default     = ""
}
