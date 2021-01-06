provider "aws" {
    region = "eu-central-1"
}

// - creating an S3 bucket in which to store the main terraform file configuration - //

resource  "aws_s3_bucket" "terraform_state" {
    bucket = "terraform-up-and-running-state-bucket-test"

    force_destroy = true

    # prevent accidental deletion on this S3 bucket
    # lifecycle {
    #     prevent_destroy = true
    # }

    # enable versioning so we can see the full revision history of the state files
    versioning{
        enabled = true
    }

    # enable server-side encryption by default 
    server_side_encryption_configuration {
        rule {
            apply_server_side_encryption_by_default {
                sse_algorithm = "AES256"
            }
        }
    }
}

resource "aws_dynamodb_table" "terraform_locks" {
    name = "terraform-up-and-running-locks"
    billing_mode = "PAY_PER_REQUEST"
    hash_key = "LockID"

    attribute {
        name = "LockID"
        type = "S"
    }
}

# the code above should be run first
# this will create a local state file
# the local state file will be moved by the next block of code

# terraform{
#     backend "s3" {
#         region = "eu-central-1"
#         bucket = "terraform-up-and-running-state-bucket-test"
#         key = "global/s3/terraform.tfstate"


#         dynamodb_table = "terraform-up-and-running-locks"
#         encrypt = "true"
      
#     }
# }

# to destroy the bucket, first you must comment out the backend
# configuration and the terraform destroy
# this way the state files will be moved to local disk first

# resource "aws_instance" "workspaces" {
#     ami = "ami-0c960b947cbb2dd16"
#     instance_type = "t2.micro"
# }
