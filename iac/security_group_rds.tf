resource "aws_security_group" "rds" {
  name        = "${local.environment_name}_rds"
  description = "Allow outbound traffic"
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
    cidr_blocks = [for subnet in data.aws_subnet.publics : subnet.cidr_block]
  }

  tags = {
    Name = "${local.environment_name}_ecs_service"
  }
}
