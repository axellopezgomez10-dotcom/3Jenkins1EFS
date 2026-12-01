#-----------ECR-----------
resource "aws_ecr_repository" "repo" {
  name                 = "agomogme-repository"
  image_tag_mutability = "MUTABLE"
  region               = var.region
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

#-----------COMANDOS-----------
resource "terraform_data" "docker_push" {

  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]

    command = <<-EOT
      set -euo pipefail

      ECR_URL="${aws_ecr_repository.repo.repository_url}"

      echo "Login to ECR..."

      aws ecr get-login-password --region ${var.region} | \
        docker login --username AWS --password-stdin "$ECR_URL"


      # ACTIVAR SOLO SI ES LA PRUIMERA VEZ,
      # ya que luego puede haber cambios de versión que rompan la anterior
      # echo "pulling images..."
      # docker pull jenkins/jenkins:lts
      # docker pull jenkins/jenkins:alpine

      # echo "tagging images..."
      # docker tag jenkins/jenkins:lts "$ECR_URL:latest"
      # docker tag jenkins/jenkins:alpine "$ECR_URL:alpine"

      echo "pushing images..."
      docker push "$ECR_URL:latest"
      docker push "$ECR_URL:alpine"
    EOT
  }

  depends_on = [
    aws_ecr_repository.repo
  ]
}
