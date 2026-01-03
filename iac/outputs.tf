output "load_balancer_ip_address" {
  value = data.aws_network_interface.load_balancer.association[0].public_ip
}
