terraform {
  backend "s3" {
    bucket = "tfstate-demo"
    key    = "prod.tfstate"
    region = "us-east-1"
  }
}

resource "aws_db_instance" "principal" {
  identifier          = "tienda-prod-db"
  engine              = "postgres"
  instance_class      = "db.r6g.large"
  allocated_storage   = 200
  skip_final_snapshot = true
  deletion_protection = false
  password            = var.db_password
}

resource "aws_security_group_rule" "db" {
  type              = "ingress"
  from_port         = 5432
  to_port           = 5432
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.db.id
}
