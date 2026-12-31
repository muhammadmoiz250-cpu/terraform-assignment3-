# 1. TERRAFORM SETUP
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# 2. AWS REGION
provider "aws" {
  region = "us-east-1"
}

# 3. DATABASE PASSWORD (typed when you run it)
variable "db_password" {
  type      = string
  sensitive = true
}

# 4. EC2 INSTANCE (virtual computer)
# Finds the latest Amazon Linux 2023 image
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "web" {
  ami           = data.aws_ssm_parameter.al2023.value
  instance_type = "t3.micro"

  tags = {
    Name = "assignment3-ec2"
  }
}

# 5. RDS (MySQL database)
resource "aws_db_instance" "mysql" {
  identifier          = "assignment3-mysql"
  engine              = "mysql"
  engine_version      = "8.4"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  db_name             = "assignmentdb"
  username            = "admin"
  password            = var.db_password
  publicly_accessible = false
  skip_final_snapshot = true
}

# 6. S3 BUCKET (file storage)
resource "aws_s3_bucket" "bucket" {
  bucket_prefix = "s24-250-assignment3-"
}

# 7. OUTPUTS (results shown after apply)
output "ec2_public_ip" {
  value = aws_instance.web.public_ip
}

output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
}

output "s3_bucket_name" {
  value = aws_s3_bucket.bucket.bucket
}
