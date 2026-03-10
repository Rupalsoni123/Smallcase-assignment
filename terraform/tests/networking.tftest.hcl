mock_provider "aws" {}

run "networking_module_tests" {
  command = plan

  module {
    source = "./modules/networking"
  }

  variables {
    environment = "test-env"
    network_config = {
      vpc_cidr            = "10.1.0.0/16"
      availability_zones  = ["us-east-1a", "us-east-1b"]
      public_subnet_cidrs = ["10.1.1.0/24", "10.1.2.0/24"]
    }
  }

  # Property 1: VPC creation with CIDR
  assert {
    condition     = aws_vpc.smallcase_vpc.cidr_block == "10.1.0.0/16"
    error_message = "Property 1: VPC CIDR block does not match expected value"
  }

  # Property 2: Subnet distribution across AZs
  assert {
    condition     = length(aws_subnet.smallcase_public_subnet) == 2
    error_message = "Property 2: Subnets were not correctly distributed across specified AZs"
  }

  # Property 3: Internet Gateway dependency (known attributes)
  assert {
    condition     = aws_internet_gateway.smallcase_igw.tags["Environment"] == "test-env"
    error_message = "Property 3: Internet Gateway missing or tags incorrect"
  }

  # Property 4: Route table associations
  assert {
    condition     = length(aws_route_table_association.smallcase_public_rta) == 2
    error_message = "Property 4: Public route table associations not created for all public subnets"
  }
}
