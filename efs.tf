resource "aws_efs_file_system" "web" {
  creation_token   = "${var.project_name}-web-content"
  encrypted        = true
  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  tags = { Name = "${var.project_name}-shared-web-content" }
}

# One mount target per AZ so each web server mounts locally
resource "aws_efs_mount_target" "web" {
  for_each = data.aws_subnet.selected

  file_system_id  = aws_efs_file_system.web.id
  subnet_id       = each.value.id
  security_groups = [aws_security_group.efs.id]
}
