# ALB SG - Allow HTTP from internet
resource "aws_security_group" "alb" {
  name        = "open-project-alb-sg"
  description = "Allow HTTP inbound to ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "open-project-alb-sg"
  }
}

# EC2 SG - Allow port 8080 from ALB only
resource "aws_security_group" "ec2" {
  name        = "open-project-ec2-sg"
  description = "Allow port 8080 from ALB to SSH"
  vpc_id      = aws_vpc.main.id

  # OpenProject Docker runs on port 8080
  ingress {
    description     = "OpenProject from ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # SSH for troubleshooting
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # restrict to your IP in production
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "open-project-ec2-sg"
  }
}
