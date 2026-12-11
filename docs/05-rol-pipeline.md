# Punto 5: El rol del pipeline

## 1. Qué permite hoy

`"permisos": [{ "Effect": "Allow", "Action": "*", "Resource": "*" }]` equivale a
administrador de la cuenta, es la principal debilidad.

## 2. Quién podría usarlo

La definicion tiene "repo:org-demo/*", sin restringir la rama, el
evento, el environment ni el workflow, lo que se resume en que cualquiera con permiso de escritura en cualquier repo de la organización puede solicitar un token OIDC.

## 3. Cómo lo acoto

- Crear roles diferentes para terraform apply y terraform plan, de manera de segregar los permisos exactos en cada caso, es el principio del menor privilegio.

- Cambiar el assume role solo mediante pull request, esto evita modificaciones a la infra que no sean creando un PR.
