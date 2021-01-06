variable "server_port" {
  type        = number
  default     = 8080
  description = "the port the server will use for http requests"
}

variable "cluster_name" {
  description = "the name to use for all the cluster resoureces"
  type = string
}

variable "db_remote_state_bucket" {
  description = "the name of the S3 bucket for the database's remote state"
  type = string
}

variable "db_remote_state_key" {
  description = "the path for the database's remote state in S3"
  type = string
}

variable "instance_type" {
  description = "the type of EC2 instances to run"
  type = string
}

variable "min_size" {
  description = "the minimum EC2 instances to run"
  type = string
}

variable "max_size" {
  description = "the maximum EC2 instances to run"
  type = string
}

variable "custom_tags" {
  type        = map(string)
  default     = {}
  description = "Custom tags to set on the Instances in the ASG"
}

variable "enable_autoscaling"{
  description = "if set to true, enable auto scaling"
  type        = bool
}