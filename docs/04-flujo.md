# Punto 4: Diseño del flujo

## 1. Diseño del flujo

1. Se abre un PR que modifica terraform.
2. El job plan asume el rol terraform-plan (solo lectura) y ejecuta fmt,
   validate y plan.
3. La compuerta revisa el plan en JSON y falla si contiene alguna acción delete.
4. El plan completo se publica en el resumen del job para la revisión del PR.
5. Con el PR aprobado y el check plan en verde, se hace merge a main.
6. En main se vuelve a ejecutar plan, y el plan se guarda (-out=tfplan) y la compuerta
   se aplica de nuevo.
7. El job apply declara environment: production y se detiene hasta que un revisor
   lo aprueba. Solo entonces GitHub entrega el token que acepta el rol terraform-apply.
8. Se aplica el archivo tfplan, sin -auto-approve.

## 2. Plan en el PR

Cada pull request genera su plan con un rol que solo puede mirar, nunca
modificar, adicionalmente el plan debe pasar por una compuerta automática si propone
destruir cualquier recurso, el PR queda bloqueado, solo que cuando realmente haya que borrar algo,
se hará con un procedimiento manual.

## 3. Aprobación

El environment production solo acepta despliegues que vengan de main, y la rama
main a su vez solo acepta cambios que llegan por un PR aprobado y con el plan en
verde, ademas se require una aprobacion manual en el flujo.

## 4. Aplicación

Al hacer merge a main se genera un plan nuevo, porque otro cambio pudo haberse integrado
entre medio, y ese plan se guarda como artefacto, para posteriormente aplicarlo.

## 5. Estado compartido

El state es el archivo mas importante en terraform, por eso debe vivir en un S3 bucket, cifrado
y con bloqueo para evitar apply simultaneos, ademas de esto es recomendable activar el versionado del
bucket para tener respaldos de operaciones previas.

Nota: Como un primer approach se usaron variables para guardar datos sensibles, que bien podrian ser almacenados
en un secret manager.
