data "aws_vpc" "default" {
  default = true
}

# Default subnet in each AZ (ap-south-1a, ap-south-1b)
data "aws_subnet" "selected" {
  for_each = toset(var.availability_zones)

  vpc_id            = data.aws_vpc.default.id
  availability_zone = each.value
  default_for_az    = true
}

data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}
