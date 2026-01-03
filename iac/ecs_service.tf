resource "aws_ecs_service" "main" {
  name                    = local.environment_name
  cluster                 = aws_ecs_cluster.main.id
  task_definition         = aws_ecs_task_definition.main.arn
  desired_count           = 1
  launch_type             = "FARGATE"
  enable_ecs_managed_tags = true
  propagate_tags          = "SERVICE"
  enable_execute_command  = true
  network_configuration {
    subnets          = toset(data.aws_subnets.public.ids)
    security_groups  = [aws_security_group.ecs_service.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.main.arn
    container_name   = local.environment_name
    container_port   = 3000
  }

  depends_on = [
    aws_iam_policy_attachment.ecs_service,
    aws_iam_policy_attachment.ecs_execution,
    time_sleep.wait_for_rds_init,
    aws_lb_listener.native_port,
    aws_lb_listener.http_port
  ]
  tags_all = { "Name" : local.environment_name }
}
