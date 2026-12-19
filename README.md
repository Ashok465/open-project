# open-project
Open project using Docker

Install openproject using Docker on an AWS EC2 instance
Add ALB in front of EC2
Access openproject url using ALB
Write Terraform code for steps (1,2 and 3)

Ref Link: https://www.openproject.org/

Deploy Steps:
============
cd terraform

# Step 1- Init and apply
terraform init
terraform plan
terraform apply

# Step 2- Get ALB DNS

terraform output openproject_url

# Step 3 - wait for 5 to 10 mins for Docker to pull and start the OpenProject
# OpenProject image is 2 GB takes time on first start

# step 4 - check if OpenProject is running on EC2

ssh ec2-user@<ec2_public_ip>
docker ps # should show openproject running
docker logs openproject # check start up logs

# step 5 - Access via ALB
# Open in browser:
http://<alb_dns_name>

# Default credentials:

username:admin
password:admin
