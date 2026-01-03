# print app-server ip
output "public-ip" {
  value = aws_instance.public-server.public_ip
}

# print db Server ip
output "private-ip" {
  value = aws_instance.private-server.private_ip
}
