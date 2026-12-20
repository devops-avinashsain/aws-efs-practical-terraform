data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "web" {
  name               = "${var.project_name}-web-server-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

# Lets instances mount the file system with IAM auth (mount option "iam")
data "aws_iam_policy_document" "efs_client" {
  statement {
    actions = [
      "elasticfilesystem:ClientMount",
      "elasticfilesystem:ClientWrite",
      "elasticfilesystem:ClientRootAccess",
    ]
    resources = [aws_efs_file_system.web.arn]
  }

  statement {
    actions   = ["elasticfilesystem:DescribeMountTargets"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "efs_client" {
  name   = "efs-client-access"
  role   = aws_iam_role.web.id
  policy = data.aws_iam_policy_document.efs_client.json
}

# Shell access without SSH keys via Session Manager
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.web.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "web" {
  name = "${var.project_name}-web-server-profile"
  role = aws_iam_role.web.name
}
