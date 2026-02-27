# ------------------------------------------------------
#  Outputs
# ------------------------------------------------------
output "eks_cluster_name" {
  value = aws_eks_cluster.swarm_cluster.name
}

output "eks_cluster_endpoint" {
  value = aws_eks_cluster.swarm_cluster.endpoint
}

output "iot_core_endpoint" {
  value = data.aws_iot_endpoint.iot_endpoint.endpoint_address
}