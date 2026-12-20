# Web-Server-SG: HTTP (80) and SSH (22) from anywhere
resource "aws_security_group" "web" {
  name        = "${var.project_name}-web-server-sg"
  description = "Web-Server-SG: HTTP and SSH"
  vpc_id      = data.aws_vpc.default.id

  tags = { Name = "Web-Server-SG" }
}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web.id
  description       = "HTTP from anywhere"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
  security_group_id = aws_security_group.web.id
  description       = "SSH"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = var.ssh_cidr
}

resource "aws_vpc_security_group_egress_rule" "web_all" {
  security_group_id = aws_security_group.web.id
  description       = "All outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Efs-Sg: NFS (2049) only from Web-Server-SG
resource "aws_security_group" "efs" {
  name        = "${var.project_name}-efs-sg"
  description = "Efs-Sg: NFS from Web-Server-SG"
  vpc_id      = data.aws_vpc.default.id

  tags = { Name = "Efs-Sg" }
}

resource "aws_vpc_security_group_ingress_rule" "efs_nfs" {
  security_group_id            = aws_security_group.efs.id
  description                  = "NFS from Web-Server-SG"
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
  referenced_security_group_id = aws_security_group.web.id
}
