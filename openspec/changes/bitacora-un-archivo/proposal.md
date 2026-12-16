## Why

Para revisar un error en el PC de otra persona hay que pedirle la bitácora. Como cada sesión era un archivo aparte, si abría el juego de nuevo había que adivinar cuál mandar.

## What Changes

- Un solo archivo `insect-ops.log`: cada sesión se agrega al final, con fecha y hora en su encabezado.
- Al abrir el juego se recorta: quedan las últimas `SESIONES` (10), contando la nueva.
- Los archivos sueltos con fecha de versiones anteriores se juntan en el archivo y se borran.
- El tope de tamaño es por sesión.

## Impact

- `scripts/bitacora.gd`, `pruebas/probar_bitacora.gd`.
