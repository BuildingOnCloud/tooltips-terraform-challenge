resource "aws_db_instance" "principal" {
  identifier        = "tienda-prod-db"
  engine            = "postgres"
  instance_class    = "db.r6g.large"
  allocated_storage = 200
  password          = var.db_password

  # Anti-delete measures
  deletion_protection       = true  # DeleteDBInstance not allowed
  skip_final_snapshot       = false # takes snapshot before delete
  final_snapshot_identifier = "tienda-prod-db-final"
  delete_automated_backups  = false
  backup_retention_period   = 7
  copy_tags_to_snapshot     = true

  lifecycle { prevent_destroy = true } # Prevents deletion
}
# Security Group DB
resource "aws_security_group" "db" {
  name        = "tienda-prod-db-sg"
  description = "Acceso a PostgreSQL de produccion solo desde la VPC"
  vpc_id      = var.vpc_id
}

resource "aws_security_group_rule" "db" {
  type              = "ingress"
  from_port         = 5432
  to_port           = 5432
  protocol          = "tcp"
  cidr_blocks       = [var.vpc_cidr]
  security_group_id = aws_security_group.db.id
}

# Instance reported in plan.txt, Adopt drift
resource "aws_instance" "trabajador" {
  ami           = var.trabajador_ami
  instance_type = "t3.large"
}
