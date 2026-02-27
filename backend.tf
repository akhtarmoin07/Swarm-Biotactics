# backend.tf

# Uncomment this block ONLY AFTER your first 'terraform apply' creates the S3 bucket
# terraform {
#   backend "s3" {
#     bucket         = "swarm-tfstate-biorobotics-12345" # Must match the bucket name in main.tf EXACTLY
#     key            = "state/terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "swarm-terraform-lock"
#     encrypt        = true
#   }
# }