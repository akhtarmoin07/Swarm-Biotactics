# main.tf

# ------------------------------------------------------
# 1. State Management (S3 & DynamoDB)
# ------------------------------------------------------
resource "aws_s3_bucket" "terraform_state" {
  bucket        = "swarm-tfstate-biorobotics-useast1-998877" # Change to something globally unique
  force_destroy = true 
}

resource "aws_s3_bucket_versioning" "terraform_state_versioning" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_dynamodb_table" "terraform_locks" {
  name         = "swarm-terraform-lock"
  billing_mode = "PAY_PER_REQUEST" 
  hash_key     = "LockID"
  attribute {
    name = "LockID"
    type = "S"
  }
}

# ------------------------------------------------------
# 2. Networking (VPC & Multi-AZ Subnets)
# ------------------------------------------------------
resource "aws_vpc" "swarm_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "swarm-vpc" }
}

resource "aws_internet_gateway" "swarm_igw" {
  vpc_id = aws_vpc.swarm_vpc.id
}

# Subnet A (Zone 1a)
resource "aws_subnet" "swarm_public_subnet_a" {
  vpc_id                  = aws_vpc.swarm_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true 
  availability_zone       = "us-east-1a"
}

# Subnet B (Zone 1b) - Required by EKS
resource "aws_subnet" "swarm_public_subnet_b" {
  vpc_id                  = aws_vpc.swarm_vpc.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true 
  availability_zone       = "us-east-1b"
}

resource "aws_route_table" "swarm_public_rt" {
  vpc_id = aws_vpc.swarm_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.swarm_igw.id
  }
}

resource "aws_route_table_association" "swarm_public_assoc_a" {
  subnet_id      = aws_subnet.swarm_public_subnet_a.id
  route_table_id = aws_route_table.swarm_public_rt.id
}

resource "aws_route_table_association" "swarm_public_assoc_b" {
  subnet_id      = aws_subnet.swarm_public_subnet_b.id
  route_table_id = aws_route_table.swarm_public_rt.id
}

# ------------------------------------------------------
# 3. Compute (Managed EKS Cluster & Node Group)
# ------------------------------------------------------
resource "aws_eks_cluster" "swarm_cluster" {
  name     = "swarm-biorobotics-cluster"
  role_arn = aws_iam_role.swarm_eks_cluster_role.arn

  vpc_config {
    subnet_ids = [
      aws_subnet.swarm_public_subnet_a.id, 
      aws_subnet.swarm_public_subnet_b.id
    ]
  }
  depends_on = [aws_iam_role_policy_attachment.eks_cluster_policy]
}

resource "aws_eks_node_group" "swarm_nodes" {
  cluster_name    = aws_eks_cluster.swarm_cluster.name
  node_group_name = "swarm-t3-medium-nodes"
  node_role_arn   = aws_iam_role.swarm_eks_node_role.arn
  subnet_ids      = [aws_subnet.swarm_public_subnet_a.id, aws_subnet.swarm_public_subnet_b.id]

  instance_types = ["t3.medium"]

  # Strict scaling limits to ensure your cost optimization goals are met
  scaling_config {
    desired_size = 1
    max_size     = 1
    min_size     = 1
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.eks_container_registry
  ]
}

# ------------------------------------------------------
# 4. AWS IoT Core (The Ingestion Endpoint)
# ------------------------------------------------------
resource "aws_iot_thing" "biorobot_alpha" {
  name = "biorobot_alpha_unit"
}

data "aws_iot_endpoint" "iot_endpoint" {
  endpoint_type = "iot:Data-ATS"
}

