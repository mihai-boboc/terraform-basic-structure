resource "aws_security_group" "instance"{ 
    name = "${var.cluster_name}-instance"

    ingress {
        from_port = var.server_port
        to_port = var.server_port
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
}

// - configure the server : OS, type, security group, content, how it will be created

resource "aws_launch_configuration" "example" {
  image_id      = "ami-0c960b947cbb2dd16"
  instance_type = var.instance_type
  security_groups = [aws_security_group.instance.id]

  user_data = data.template_file.user_data.rendered

  lifecycle{
    create_before_destroy = true
  }
}

// - pulling the subnet_ids from AWS 

#directs terraform to look up the default vpc (amazon virtual pivate cloud )in aws acount
data "aws_vpc" "default"{
  default = true
}

#look up the subnets within that vpc
data "aws_subnet_ids" "default"{
  vpc_id = data.aws_vpc.default.id
}

// - configure the cluster of servers basesd on the one configured above- //

resource "aws_autoscaling_group" "example" {
  launch_configuration    = aws_launch_configuration.example.name
  vpc_zone_identifier     = data.aws_subnet_ids.default.ids

  #target groups 
  target_group_arns       = [aws_lb_target_group.asg.arn]
  health_check_type       = "ELB"

  min_size                = var.min_size
  max_size                = var.max_size

  tag {
    key                   = "Name"
    value                 = "${var.cluster_name}-asg"
    propagate_at_launch   = true 
  }

  dynamic "tag" {
    for_each              = var.custom_tags

    content{
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

}

// - configure the loadbalancer - //

resource "aws_alb" "example"{
  name = "${var.cluster_name}-asg"
  load_balancer_type = "application"
  subnets = data.aws_subnet_ids.default.ids
  security_groups = [aws_security_group.alb.id]
}

// - configure the loadbalancer to listen to port 80, use protocol HTTP
// - send a 404 page for requests that don't match the listener rules

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_alb.example.arn
  port = local.http_port
  protocol = "HTTP"
  default_action {
    type = "fixed-response"

    fixed_response{
      content_type = "text/plain"
      message_body = "404: page not found"
      status_code = 404
    }
  }
}

// - security group for the listener to allow incoming requests on port 80 
// - this is how you acces the loadbalancer over http
// - the loadbalancer will now be able to send requests on all ports and perform the healthcheck

resource "aws_security_group" "alb"{
  name = "${var.cluster_name}-alb"
}

#allow inbound HTTP requests
  
resource "aws_security_group_rule" "allow_http_inbound" {
  type              = "ingress"
  security_group_id = aws_security_group.alb.id

  from_port   = local.http_port
  to_port     = local.http_port
  protocol    = local.tcp_protocol
  cidr_blocks = local.all_ips

}

  #allow outbound requests

resource "aws_security_group_rule" "allow_all_outbound" {
  type              = "egress"
  security_group_id = aws_security_group.alb.id

  from_port   = local.any_port
  to_port     = local.any_port
  protocol    = local.any_protocol
  cidr_blocks = local.all_ips

}
// - configure the target group - //

resource "aws_lb_target_group" "asg"{
  name = "terraform-asg-example"
  port = var.server_port
  protocol = "HTTP"
  vpc_id = data.aws_vpc.default.id

  #health check setup

  health_check{
    path = "/"
    protocol = "HTTP"
    matcher = "200"
    interval = 15
    timeout = 3
    healthy_threshold = 2
    unhealthy_threshold = 2
  }
}

// - configure listener -//

resource "aws_lb_listener_rule" "asg"{
  listener_arn = aws_lb_listener.http.arn
  priority = 100

  condition {
    path_pattern {
      values = ["*"]
    }
  }

  action {
    type = "forward"
    target_group_arn = aws_lb_target_group.asg.arn
  }
}

// - output the server dns - //


terraform {
    backend "s3" {
      bucket = var.db_remote_state_bucket
      key = var.db_remote_state_key
      region = "eu-central-1"

      dynamodb_table = "terraform-up-and-running-locks"
      encrypt = "true"
    }
}

data "terraform_remote_state" "db" {
  backend = "s3"
  config = {

    bucket = "terraform-up-and-running-state-bucket-test"
    key = "stage/data-stores/mySQL/terraform.tfstate"
    region = "eu-central-1"
  }
}

data "template_file" "user_data"{
  template = file("${path.module}/user-data.sh")

  vars = {
    server_port = var.server_port
    db_address  = data.terraform_remote_state.db.outputs.address
    db_port     = data.terraform_remote_state.db.outputs.port
  }
}

locals {
  http_port     = 80
  any_port      = 0
  any_protocol  = "-1"
  tcp_protocol  = "tcp"
  all_ips       = ["0.0.0.0/0"]
}