output "ec2_instance_master" {
  value = module.ec2_instance_master.id
}

output "ec2_instance_master2" {
  value = module.ec2_instance_master2.id
}

output "ec2_instance_worker" {
  value = module.ec2_instance_worker.id
}

output "ec2_instance_worker2" {
  value = module.ec2_instance_worker2.id
}

output "alb-dns" {
  value = aws_lb.front_end.dns_name
}
