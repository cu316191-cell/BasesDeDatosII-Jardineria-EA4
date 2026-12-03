# Mejoras al Data Mart (retroalimentación de la EA3)

En la revisión de la EA3, la docente pidió tres cosas:

1. **Agregar dim_cliente.** El Data Mart solo tenía dim_producto y dim_tiempo, así que no se podían ver las ventas por cliente ni por vendedor.
2. **Corregir tildes y países.** La transformación solo limpiaba espacios y vacíos.
3. **Mostrar capturas de los resultados.**

Esta carpeta resuelve los puntos 1 y 2. Los scripts no cambian la base `jardineria` (la de la empresa).

## Scripts, en orden

| Script | Qué hace |
|---|---|
| `01_vista_cliente_transformado.sql` | Crea la vista `v_cliente_transformado`: arregla las tildes dañadas, deja un solo nombre por país (los mismos de la tabla oficina: España, EEUU, Francia, Inglaterra y Australia) y agrega el vendedor de cada cliente. |
| `02_crear_dim_cliente.sql` | Crea la tabla `dim_cliente` y agrega la columna `sk_cliente` a `hechos_ventas`. **Se ejecuta una sola vez.** |
| `03_cargar_dim_cliente.sql` | Llena `dim_cliente` y le pone a cada venta su cliente. |
| `04_corregir_tildes_dim_producto.sql` | Arregla las tildes dañadas de dim_producto: "DECÃ“" por "DECÓ" y "diÃ metro" por "diámetro". |
| `05_consultas_por_cliente_y_vendedor.sql` | Consultas que antes no se podían hacer: los 5 mejores clientes, las ventas por país y las ventas por vendedor. |

Si se vuelve a ejecutar `EA3_DataMart/scripts_sql/04_Cargar_DataMart_EA3.sql`, después hay que ejecutar otra vez los scripts 03 y 04 de esta carpeta.

## Resultado

- `dim_cliente` quedó con 36 clientes, y las 285 ventas tienen su cliente: 0 ventas sin cliente.
- Países: 27 clientes de España, 4 de EEUU, 2 de Francia, 2 de Australia y 1 de Inglaterra.
- Tildes: 0 textos dañados en dim_producto y en dim_cliente.
- El cliente que más compró (pedidos entregados) es Jardin de Flores, con 74.108, y el vendedor con más ventas es Julian Bellinelli, con 93.393.

El resultado completo está en `resultados/resultados_mejoras.txt`, y la revisión del Data Mart en `Pruebas_Calidad_Datos/resultados/04_resultados_data_mart.txt`.
