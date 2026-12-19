output "instance_id" {
  value = aws_instance.gitea.id
}

output "public_ip" {
  value = aws_instance.gitea.public_ip
}

output "public_url" {
  value = "https://${aws_instance.gitea.public_ip}"
}
