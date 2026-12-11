# Punto 5: El rol del pipeline

## 1. Qué permite hoy

"permisos": [{ "Effect": "Allow", "Action": "*", "Resource": "*" }] equivale a
administrador de la cuenta, es la principal debilidad, pernmite hacer cualquier operacion.

## 2. Quién podría usarlo

La definicion tiene "repo:org-demo/*", sin restringir la rama, el evento, el environment ni el workflow, 
lo que se resume en que cualquiera con permiso de escritura en cualquier repo de la organización puede solicitar un token OIDC.

## 3. Cómo lo acoto

- Crear roles diferentes para terraform apply y terraform plan, de manera de segregar los permisos exactos en cada caso, es el principio del menor privilegio.

- Solo permitir el assume role mediante pull request en el caso del rol de plan, esto evita modificaciones a la infra que no sean creando un PR.

- El rol de apply solo puede asumirse desde el environment "production"

## 4. Permisos propuestos

### Rol terraform-plan: solo lectura

El rol de plan solo tendria lectura sobre toda la infraestructura que gestiona terraform.

### Rol terraform-apply: escritura acotada con prohibiciones explícitas

Mismos permisos que el terraform-plan, pero se agrega permiso de modificar solo lo que
gestiona con Terraform.

Adicionalmente se prohibirian explicitamente operaciones de borrado sobre recursos que deban protegerse como Base de Datos, backups, etc.

**Nota**: Se asume el nombre del repo de infraestructura org-demo/infra, y el environment de GitHub como "production".