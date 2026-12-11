# Punto 6: Deriva

En mi experiencia la deteccion de drift la he visto implementada usando deteccion
diaria de pipeline, donde se ejecuta un plan (refresh-only) y se compara con la infra actual,  
esto envia una alerta al equipo.

Otros colegas me han comentado que se puede hacer la deteccion de drift usando CloudTrail de AWS,
y alertas via SNS, pero yo no lo he implementado.

En el caso del challenge, yo decidi aceptar la deriva del t3.large, por que supuse que se escalo
el recurso por el incidente y esto requiere revision por parte del equipo y los afectados antes de
integrarlo en las fuentes de terraform. Mi sugerencia: para reducir la deriva en origen, convendría 
que el acceso de las personas a la consola de producción fuera de solo lectura, y un rol de emergencia 
(break glass) auditado para los incidentes.