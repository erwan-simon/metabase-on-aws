resource "aws_ecs_task_definition" "main" {
  family = local.environment_name
  # https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task-cpu-memory-error.html
  container_definitions    = <<DEFINITION
    [
      {
        "name": "${aws_ecr_repository.main.name}",
        "image": "${aws_ecr_repository.main.repository_url}:latest",
        "essential": true,
        "cpu": 512,
        "memory": 2048,
        "portMappings": [
            {
               "containerPort": 3000,
               "hostPort": 3000,
               "protocol": "tcp"
            }
        ],
        "environment": [
          { "name" : "AWS_REGION", "value" : "${data.aws_region.current.name}" },
          { "name" : "MB_DB_TYPE", "value" : "postgres" },
          { "name" : "MB_DB_DBNAME", "value" : "${aws_rds_cluster.main.database_name}" },
          { "name" : "MB_DB_PORT", "value" : "5432" },

          { "name" : "MB_DB_HOST", "value" : "${aws_rds_cluster.main.endpoint}" },
          { "name" : "MB_DB_USER", "value" : "${aws_rds_cluster.main.master_username}" }
        ],
        "secrets": [
          { "name": "MB_DB_PASS", "valueFrom": "${aws_ssm_parameter.database_root_password.arn}" }
        ],
        "healthCheck": {
          "command": ["CMD-SHELL", "curl --fail -I http://localhost:3000/api/health || exit 1"],
          "startPeriod": 300
        },
        "logConfiguration": {
          "logDriver": "awslogs",
          "options": {
            "awslogs-group": "${aws_cloudwatch_log_group.main.name}",
            "awslogs-region": "${data.aws_region.current.name}",
            "awslogs-stream-prefix": "ecs"
          }
        }
      }
    ]
    DEFINITION
  cpu                      = 512
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  task_role_arn            = aws_iam_role.ecs_execution.arn
  memory                   = 2048
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }
}
