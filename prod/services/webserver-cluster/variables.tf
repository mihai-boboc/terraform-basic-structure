variable "server_port" {
  type        = number
  default     = 8080
  description = "the port the server will use for http requests"
}

variable "custom_tags" {
  type        = map(string)
  default     = {}
  description = "Custom tags to set on the Instances in the ASG"
}