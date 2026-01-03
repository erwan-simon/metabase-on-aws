resource "aws_iam_role" "ecs_execution" {
  name = "${local.environment_name}_ecs_execution"

  assume_role_policy = data.aws_iam_policy_document.ecs_execution_assume.json
}

data "aws_iam_policy_document" "ecs_execution_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type = "Service"

      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "ecs_execution" {
  name   = "${local.environment_name}_ecs_execution"
  policy = data.aws_iam_policy_document.ecs_execution.json
}

resource "aws_iam_policy_attachment" "ecs_execution" {
  name       = "${local.environment_name}_ecs_execution"
  roles      = [aws_iam_role.ecs_execution.name]
  policy_arn = aws_iam_policy.ecs_execution.arn
}

data "aws_iam_policy_document" "ecs_execution" {
  statement {
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "ecr:GetAuthorizationToken"
    ]
    resources = ["*"]
  }
  statement {
    actions = [
      "ssm:GetParameters",
      "ssm:GetParameter"
    ]
    resources = [aws_ssm_parameter.database_root_password.arn]
  }
  statement {
    actions = [
      "ecr:DescribeRegistry",
      "ecr:DescribeImages",
      "ecr:GetRepositoryPolicy",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer"
    ]
    resources = [aws_ecr_repository.main.arn]
  }
  statement {
    actions = [
      "s3:GetObject",
      "s3:GetObjectTagging",
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = [
      aws_s3_bucket.main.arn,
      "arn:aws:s3:::${aws_s3_bucket.main.id}/*",
    ]
  }
  statement {
    actions = [
      "glue:SearchTables",
      "glue:ListSchemaVersions",
      "glue:GetTableVersions",
      "glue:GetPartitions",
      "glue:GetSchema",
      "glue:GetTableVersion",
      "glue:ListSchemas",
      "glue:GetSchemaByDefinition",
      "glue:GetTables",
      "glue:GetSchemaVersionsDiff",
      "glue:GetDatabases",
      "glue:GetPartitionIndexes",
      "glue:GetTable",
      "glue:GetDatabase",
      "glue:GetPartition",
      "glue:GetSchemaVersion"
    ]
    resources = [
      "arn:aws:glue:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:catalog",
      "arn:aws:glue:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:database/default",
    ]
  }
  statement {
    actions = [
      "s3:PutObject",
      "s3:PutObjectTagging",
      "s3:DeleteObject"
    ]
    resources = [
      "arn:aws:s3:::${aws_s3_bucket.main.id}/*",
    ]
  }
  statement {
    actions = [
      "athena:ListWorkGroups",
      "athena:GetWorkGroup",
      "athena:ListDataCatalogs",
      "athena:ListDatabases",
      "athena:GetQueryResults",
      "athena:GetQueryResultsStream",
      "athena:*PreparedStatement",
      "athena:List*",
      "athena:Get*",
    ]
    resources = [
      "*",
    ]
  }
  statement {
    actions = [
      "athena:*QueryExecution*"
    ]
    resources = [
      aws_athena_workgroup.main.arn,
    ]
  }
}
