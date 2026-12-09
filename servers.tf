# Resolve the latest Amazon Linux 2023 x86_64 AMI.
data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "app" {
  ami                         = data.aws_ssm_parameter.ami.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.web_b.id #aws_subnet.app_a.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = true
  metadata_options {
    http_tokens = "required"
  }
  root_block_device {
    encrypted = true
  }
  user_data  = <<-EOF
    #!/bin/bash
    set -eux
    dnf install -y httpd
    echo '<h1>Cloud Accelerator - Arlan Terraform App Server</h1>' > /var/www/html/index.html
    systemctl enable --now httpd
  EOF
  #depends_on = [aws_route_table_association.app_a, aws_iam_role_policy_attachment.ssm]
  tags       = { Name = "fundamentals-app" }
}

resource "aws_instance" "db" {
  ami                         = data.aws_ssm_parameter.ami.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.db_a.id
  vpc_security_group_ids      = [aws_security_group.db.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = false
  metadata_options {
    http_tokens = "required"
  }
  root_block_device {
    encrypted = true
  }
  user_data  = <<-EOF
    #!/bin/bash
    set -eux
    dnf install -y mariadb105-server
    systemctl enable --now mariadb
  EOF
  depends_on = [aws_route_table_association.db_a, aws_iam_role_policy_attachment.ssm]
  tags       = { Name = "fundamentals-db" }
}
