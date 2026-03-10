output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.smallcase_vpc.id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = [for subnet in aws_subnet.smallcase_public_subnet : subnet.id]
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.smallcase_igw.id
}
