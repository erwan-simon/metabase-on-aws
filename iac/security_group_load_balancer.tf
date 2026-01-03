resource "aws_security_group" "load_balancer" {
  name        = "${local.environment_name}_load_balancer"
  description = "Allow inbound and outbound traffic"
  vpc_id      = data.aws_vpc.main.id

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = local.cidr_to_whitelist
  }

  tags = {
    Name = "${local.environment_name}_load_balancer"
  }
}
