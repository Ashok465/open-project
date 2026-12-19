resource "aws_instance" "openproject" {
  ami                    = "ami-04aa9c1183f97d9aa"
  instance_type          = "t3.small" # Open project needs at least 2GB RAM if small is giving slow response to me plese use t3.medium instance
  subnet_id              = aws_subnet.public_az1.id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  availability_zone      = "ap-south-2a"

  # Recreate the instance whenever user_data changes, so the new script runs
  user_data_replace_on_change = true

  # Increase root volume - Open Project Docker image is large
  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  user_data = <<-EOF
      #!/bin/bash
      set -e
      dnf update -y
      dnf install -y docker
      systemctl start docker
      systemctl enable docker
      # Add ec2-user to docker group
      usermod -aG docker ec2-user

      #create persistent data directories for Open Project
      mkdir -p /var/lib/openproject/pgdata
      mkdir -p /var/lib/openproject/assets

      # Generate a secure secret key
      SECRET_KEY=$(openssl rand -hex 64)

      #Run Openproject all-in-one container
      #Port 8080 on host ---> port 80 in container
      #ALB DNS name set as host name

      docker run -d \
        --name openproject \
        --restart always \
        -p 8080:80 \
        -e SECRET_KEY_BASE=$SECRET_KEY \
        -e OPENPROJECT_HOST__NAME="${aws_lb.main.dns_name}" \
        -e OPENPROJECT_HTTPS=false \
        -e OPENPROJECT_DEFAULT__LANGUAGE=en \
        -v /var/lib/openproject/pgdata:/var/openproject/pgdata \
        -v /var/lib/openproject/assets:/var/openproject/assets \
        openproject/openproject:18

    EOF

  tags = {
    Name = "open-project-ec2"
  }
}
