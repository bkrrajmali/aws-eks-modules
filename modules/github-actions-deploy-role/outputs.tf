output "role_arn" {
  description = "Set as the AWS_ROLE_ARN variable in the application repo."
  value       = aws_iam_role.deploy.arn
}

output "role_name" {
  value = aws_iam_role.deploy.name
}

output "allowed_subject" {
  description = "The only OIDC subject that can assume the role."
  value       = local.allowed_subject
}
