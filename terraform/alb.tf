resource "aws_lb" "main" {
  name               = "openproject-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]

  # ALB spans all 3 AZs

  subnets = [
    aws_subnet.public_az1.id,
    aws_subnet.public_az2.id,

  ]
  tags = {
    Name = "openproject-alb"
  }
}

# Target Group - Forwards to EC2 port 8080

resource "aws_lb_target_group" "openproject" {
  name     = "openproject-tg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    enabled             = true
    path                = "/health_checks/default"
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 60
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }

  tags = {
    Name = "openproject-tg"
  }

}


# Target group attachments - register EC2

resource "aws_lb_target_group_attachment" "openproject" {
  target_group_arn = aws_lb_target_group.openproject.arn
  target_id        = aws_instance.openproject.id
  port             = 8080

}

# Listener - HTTP port 80  ---> forward to EC2 port 8080

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.openproject.arn
  }

}

  