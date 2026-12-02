output "role_arn" {
  description = "Annotate the service account with eks.amazonaws.com/role-arn = this."
  value       = aws_iam_role.role.arn
}

output "role_name" {
  value = aws_iam_role.role.name
}
