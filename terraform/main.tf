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
  cidr_blocks       = [var.vpc_cidr]
  security_group_id = aws_security_group.db.id
}
