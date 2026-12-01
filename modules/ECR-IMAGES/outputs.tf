output "url" {
    description = "url del repositorio"
    value = aws_ecr_repository.repo.repository_url 
}
output "arn" {
    description = "arn del repositorio"
    value = aws_ecr_repository.repo.arn
}
