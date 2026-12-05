output "github_actions_role_arn" {
  description = "Paste to GitHub Variables as AWS_ROLE_ARN"
  value       = aws_iam_role.github_actions.arn
}

output "ecr_repository_url" {
  description = "Image address prefix for docker push"
  value       = aws_ecr_repository.app.repository_url
}
