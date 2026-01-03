resource "null_resource" "ecr_upload" {
  provisioner "local-exec" {
    working_dir = path.module
    command     = "/bin/sh upload_image_to_ecr.sh metabase/metabase:${local.metabase_docker_image_tag} ${data.aws_caller_identity.current.account_id} ${aws_ecr_repository.main.name}:latest ${data.aws_region.current.name} ${var.role_to_assume_arn}"
  }
  depends_on = [aws_ecr_repository.main]
}
