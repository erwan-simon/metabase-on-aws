resource "aws_lb" "main" {
  name               = replace(local.environment_name, "_", "-")
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.load_balancer.id]
  subnets            = data.aws_subnets.public.ids

  enable_deletion_protection = false

  access_logs {
    bucket  = aws_s3_bucket.main.id
    enabled = true
  }

  tags = {
    Name = local.environment_name
  }
  tags_all = {
    Name = local.environment_name
  }
  depends_on = [
    aws_s3_bucket_policy.main,
    aws_ecs_task_definition.main
  ]
}

resource "aws_lb_listener" "native_port" {
  load_balancer_arn = aws_lb.main.arn
  port              = "3000"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}

resource "aws_lb_listener" "http_port" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}

resource "aws_lb_target_group" "main" {
  name        = replace(local.environment_name, "_", "-")
  port        = 3000
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = data.aws_vpc.main.id
  health_check {
    port                = 3000
    protocol            = "HTTP"
    path                = "/api/health"
    unhealthy_threshold = 10
    timeout             = 120
    interval            = 180
  }
}
