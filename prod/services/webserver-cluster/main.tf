provider "aws" {
  region = "eu-central-1"
}

module "webserver_cluster" {
  # input the path to the folder that contains the module, not to the module itself
  source = "/mnt/e/Terraform/folderStructure/modules/services/webserver-cluster"

  cluster_name = "webservers-prod"
  db_remote_state_bucket = "terraform-up-and-running-state-bucket-test"
  db_remote_state_key = "prod/data-stores/mysql/terraform.tfstate"

  instance_type       = "t2.micro"
  min_size            = 2
  max_size            = 5
  enable_autoscaling  = false

  custom_tags ={
    Owner       = "team foo"
    DeployedBy  = "terraform"
  }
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

resource "aws_autoscaling_schedule" "scale_out_during_business_hours" {
  # count = var.enable_autoscaling ? 1 : 0

  scheduled_action_name = "scale-out-during-business-hours"
  min_size              = 2
  max_size              = 5
  desired_capacity      = 5
  recurrence            = "0 9 * * *"

  autoscaling_group_name = module.webserver_cluster.asg_name
}

resource "aws_autoscaling_schedule" "scale_in_at_night" {
  # count = var.enable_autoscaling ? 1 : 0

  scheduled_action_name = "scale-in-at-night"
  min_size              = 2
  max_size              = 2
  desired_capacity      = 2
  recurrence            = "0 17 * * *"

  autoscaling_group_name = module.webserver_cluster.asg_name
}