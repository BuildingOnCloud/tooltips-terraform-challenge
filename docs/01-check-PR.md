# Punto 1: Aprobacion PR

**1. La base de datos de producción se reemplaza sin respaldo (crítico).**

El cambio de identifier de prod-db a tienda-prod-db obliga a destruir la base y crearla
de nuevo (plan.txt, líneas 1 a 3: «forces replacement»), nada impide el borrado y no se 
toma un snapshot final. El resultado sería una base nueva y vacía, con otro endpoint, de modo 
que las aplicaciones quedarían caídas hasta reconfigurarlas.

**2. La Base de Datos queda abierto a internet (crítico).**
La regla del puerto 5432 pasa de 10.0.0.0/16 a 0.0.0.0/0 (plan.txt, líneas 6 a 8). Si la
base es accesible públicamente, es grave, se corrige revirtiendo la regla.

**3. Se deshace el arreglo de un incidente (alto).**
El trabajador pasa de t3.large a t3.medium (plan.txt, líneas 10 a 12). La nota del plan
explica que se subió a mano durante un incidente: decidi agregar en el codigo fuente este
cambio porque esta relacionado a un incidente y podria repetirse de volverse al valor original, es
suceptible de investigacion y toma de decision posterior.

En resumen: No aprobaria este PR.