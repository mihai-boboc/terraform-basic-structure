variable "server_port" {
  type        = number
  default     = 8080
  description = "the port the server will use for http requests"
}

variable "user_names" {
  type        = list(string)
  default     = ["neo","trinity","morpheus"]
  description = "Create IAM users with these names "
}