provider "aws" {
  region = "eu-central-1"
}

module "webserver_cluster" {
  # input the path to the folder that contains the module, not to the module itself
  source = "/mnt/e/Terraform/folderStructure/modules/services/webserver-cluster"

  cluster_name = "webservers-stage"
  db_remote_state_bucket = "terraform-up-and-running-state-bucket-test"
  db_remote_state_key = "stage/data-stores/mysql/terraform.tfstate"

  instance_type = "t2.micro"
  min_size = 2
  max_size = 2
}

# how to expose a port from

# resource "aws_security_group_rule" "allow_http_inbound" {
#   type              = "egress"
#   security_group_id = aws_security_group.alb.id

#   from_port   = 12345
#   to_port     = 12345
#   protocol    = "tcp"
#   cidr_blocks = [0.0.0.0/0]

# }