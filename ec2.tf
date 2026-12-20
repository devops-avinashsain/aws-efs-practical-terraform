resource "aws_instance" "web" {
  for_each = data.aws_subnet.selected

  ami                         = data.aws_ssm_parameter.al2023_ami.value
  instance_type               = var.instance_type
  subnet_id                   = each.value.id
  vpc_security_group_ids      = [aws_security_group.web.id]
  iam_instance_profile        = aws_iam_instance_profile.web.name
  key_name                    = var.key_name
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    efs_id = aws_efs_file_system.web.id
  })
  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  tags = { Name = "Web-Server-${index(var.availability_zones, each.key) + 1}" }

  # Mount targets must exist before the instance tries to mount EFS at boot
  depends_on = [aws_efs_mount_target.web]
}
