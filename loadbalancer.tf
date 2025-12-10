#load balancer configurations
resource "aws_lb_target_group" "tg_30008" {
  name     = format("tg-%s-%s-3008", var.app, var.environment)
  port     = 30008
  protocol = "HTTP"
  vpc_id   = module.vpc.vpc_id
}


resource "aws_lb_target_group_attachment" "tg_3008_1" {
  target_group_arn = aws_lb_target_group.tg_30008.arn
  target_id        = module.ec2_instance_worker.id
  port             = 30008
}

resource "aws_lb_target_group_attachment" "tg_3008_2" {
  target_group_arn = aws_lb_target_group.tg_30008.arn
  target_id        = module.ec2_instance_worker2.id
  port             = 30008
}

resource "aws_security_group" "allow_alb" {
  name        = format("%s-%s-alb-sg", var.app, var.environment)
  description = "Allow ALB Security group"
  vpc_id      = module.vpc.vpc_id

  tags = {
    Name = format("sg-%s-%s-alb", var.app, var.environment)
  }
  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
  ingress {
    from_port        = 80
    to_port          = 80
    protocol         = "TCP"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
}

resource "aws_lb" "front_end" {
  name               = format("alb-%s-%s", var.app, var.environment)
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.allow_alb.id]
  subnets            = [module.vpc.public_subnets[0], module.vpc.public_subnets[1]]

  enable_deletion_protection = false
}


resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.front_end.arn
  port              = "80"
  protocol          = "HTTP"
  #ssl_policy        = "ELBSecurityPolicy-2016-08"
  #certificate_arn   = "arn:aws:iam::187416307283:server-certificate/test_cert_rab3wuqwgja25ct3n4jdj2tzu4"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg_30008.arn
  }
}

