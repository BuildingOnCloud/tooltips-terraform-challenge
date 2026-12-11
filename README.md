# Challenge CH-DEVOPS-SR-02: El plan de Terraform quiere reemplazar la base de producción

## Estructura del repositorio

- [terraform/](terraform/): código corregido (main.tf, versions.tf, providers.tf, variables.tf).
- [.github/workflows/infra.yml](.github/workflows/infra.yml): workflow corregido.
- [iam/](iam/): políticas de confianza propuestas y el rol original sin modificar.
- [docs/](docs/): un documento por punto del enunciado, más la evidencia.

El primer commit contiene los materiales tal como se entregaron y lleva el tag
**baseline**, de modo que cada corrección se puede ver comparando contra él.

## Respuestas por punto

### 1. ¿Lo apruebas?

No. La base se reemplaza sin snapshot final y con la protección contra borrado
desactivada, el puerto 5432 queda abierto a 0.0.0.0/0, y el trabajador vuelve a
t3.medium, deshaciendo el arreglo del incidente. Ver [docs/01-check-PR.md](docs/01-check-PR.md).

### 2. Hacer el cambio sin destruir

El objetivo del PR es que la base se llame tienda-prod-db. Como en Terraform ese cambio
obliga a reemplazarla, el renombrado se hace en AWS, donde RDS permite renombrar una
instancia sin perder sus datos:

1. Tomar un snapshot manual de la base.
2. Integrar primero la protección contra borrado (deletion protection, snapshot final y
   prevent_destroy), que ya está en el código.
3. En una ventana de mantenimiento, renombrar la instancia de prod-db a tienda-prod-db
   desde la CLI de AWS (modify-db-instance con new-db-instance-identifier). Hay una
   interrupción breve y el endpoint cambia, así que se coordina con las aplicaciones.
4. Integrar el código con el nuevo nombre y comprobar que el plan no destruya nada.

### 3. Proteger lo irreemplazable

- **En el código:** la base de datos tiene la protección contra borrado activada, un snapshot
  final obligatorio, backups que sobreviven al borrado y prevent_destroy, que hace fallar
  cualquier plan que intente destruirla. Ver [terraform/main.tf](terraform/main.tf).
- **En el pipeline:** una compuerta rechaza cualquier plan que destruya recursos, y nada
  se aplica sin aprobación. Ver [docs/04-flujo.md](docs/04-flujo.md).
- **En la cuenta:** una Service Control Policy en la cuenta de producción niega borrar
  instancias RDS, sus snapshots y sus backups a cualquier identidad, salvo a un rol de
  emergencia auditado. 

### 4. Rediseñar el flujo

Plan con un rol de solo lectura en cada PR, compuerta contra destrucciones, aprobación 
mediante el environment production, aplicación del plan exacto que se aprobó, y
state compartido en S3 cifrado y con bloqueo. Ver [docs/04-flujo.md](docs/04-flujo.md)
y el [workflow](.github/workflows/infra.yml).

### 5. El rol del pipeline

Hoy es administrador de la cuenta y lo puede asumir cualquier workflow de cualquier repo
de org-demo. Lo separe en un rol de plan (solo lectura, solo desde PRs) y uno de apply
(permisos acotados con prohibiciones explícitas, solo desde el environment production).
Ver [docs/05-rol-pipeline.md](docs/05-rol-pipeline.md) y [iam/](iam/).

### 6. Deriva

Una revisión diaria con un plan en modo refresh-only. Hay metodos basados en CloudTrial, 
los detallo en [docs/06-deriva.md](docs/06-deriva.md).


## Supuestos

- El repositorio de infraestructura es org-demo/infra y el environment de GitHub es
  production.
- El main.tf entregado es un fragmento: declaré el security group y el trabajador, que
  el código usaba o el plan mostraba sin estar declarados. 
- El trabajador queda en t3.large en el código: fue un cambio de emergencia y volver
  atrás podría repetir el incidente. Su tamaño definitivo se decidiría con métricas en
  un PR aparte.

## Cómo lo verifiqué (sin cuenta AWS)

- **Terraform:** fmt, validate y tflint con las reglas de AWS, sin errores.
- **Seguridad:** checkov antes y después. La protección contra borrado pasó a cumplirse.
  También sirvió para mostrar sus límites: no detectó la apertura del 5432 ni el
  reemplazo de la base, porque eso solo se ve en un plan real. Evidencia en
  [docs/evidencia/](docs/evidencia/).
- **Workflow:** actionlint, sin errores.
- **Políticas:** jq para validar los JSON y comparar.

## Recomendaciones fuera de alcance

- Sacar la contraseña de la base de Terraform con la gestión de contraseñas de RDS en
  Secrets Manager. Hoy el plan de los PRs necesita el secreto.
- Multi-AZ, logs, Performance Insights e IMDSv2 en el trabajador, entre otras mejoras que
  señaló checkov.

## Uso de IA

Usé Claude (Anthropic) para crear este README y ubicar herramientas para hacer chequeo 
de archivos y configuraciones sin generar costos.