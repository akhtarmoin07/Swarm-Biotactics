# policy.tf

# ------------------------------------------------------
# EKS Cluster IAM Role
# ------------------------------------------------------
resource "aws_iam_role" "swarm_eks_cluster_role" {
  name = "swarm-eks-cluster-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "eks.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.swarm_eks_cluster_role.name
}

# ------------------------------------------------------
# EKS Worker Node IAM Role
# ------------------------------------------------------
resource "aws_iam_role" "swarm_eks_node_role" {
  name = "swarm-eks-node-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

# The nodes need these three policies to join the cluster and route traffic
resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.swarm_eks_node_role.name
}

resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.swarm_eks_node_role.name
}

resource "aws_iam_role_policy_attachment" "eks_container_registry" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.swarm_eks_node_role.name
}

# ------------------------------------------------------
# AWS IoT Core Policy (The Edge Telemetry)
# ------------------------------------------------------
resource "aws_iot_policy" "biorobot_policy" {
  name = "Biorobot_Telemetry_Policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["iot:Connect", "iot:Publish", "iot:Subscribe", "iot:Receive"]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}