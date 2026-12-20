output "efs_id" {
  value = aws_efs_file_system.web.id
}

output "efs_dns_name" {
  value = aws_efs_file_system.web.dns_name
}

output "web_server_public_ips" {
  value = { for az, i in aws_instance.web : i.tags.Name => i.public_ip }
}

output "web_server_urls" {
  value = [for i in aws_instance.web : "http://${i.public_ip}"]
}
