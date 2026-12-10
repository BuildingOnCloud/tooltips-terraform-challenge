Veo cambios de rango de IP y de nombre de la BD que estan marcados como #force replacement
esto haria que el recurso se destruyera y volviera a generarse, lo cual no queremos.

Adicionalmente hay un updated in-place que corresponde a un cambio de tipo de instancia, esto
hay que chequearlo en la documentacion, para asegurar que no genere un downtime. Dada la Nota
que aparece en el plan.txt, terraform intenta una conciliacon de estado porque observa que en la
nube la instncia es de otro tipo diferente al definido en el archivo hcl.

No aprobaria este PR.
