# Pruebas de calidad de los datos

Antes de usar los datos de staging en el modelo estrella hay que estar seguros de que están bien. Para eso se hicieron cinco pruebas en MySQL sobre las bases `jardineria` (la de la empresa) y `staging_jardineria` (la zona de paso del EA2). Las bases se cargaron desde las copias de seguridad que están en `EA2_Staging/copias_de_seguridad`.

## Qué revisa cada prueba

| Script | Pregunta que responde |
|---|---|
| `01_conteos_y_conciliacion.sql` | ¿Pasaron a staging todas las filas y el mismo dinero que hay en la base de la empresa? |
| `02_completitud.sql` | ¿Hay datos vacíos que no deberían faltar? |
| `03_unicidad.sql` | ¿Hay registros repetidos? |
| `04_integridad_referencial.sql` | ¿Cada venta apunta a un producto, un cliente y una fecha que sí existen? |
| `05_validez_y_consistencia.sql` | ¿Los números, las fechas y los textos tienen sentido? |
| `06_correccion_staging.sql` | Arregla en staging lo que se puede arreglar sin cambiar la base de la empresa. |

## Resultados

Los resultados completos están en la carpeta `resultados`: antes de corregir, la corrección y después de corregir.

| Prueba | Resultado | Estado |
|---|---|---|
| Filas y totales (productos, clientes, fechas, ventas, unidades y dinero) | Origen y staging coinciden: 276 productos, 36 clientes, 73 fechas, 285 ventas, 8.037 unidades y 206.523 en dinero | Bien |
| Datos vacíos en staging | 0 | Bien |
| Llaves repetidas en staging | 0 | Bien |
| Ventas con producto, cliente o fecha que no existe | 0 | Bien |
| Cantidades, precios y totales (cantidad × precio) | 0 errores | Bien |
| Fechas de `stg_tiempo` (día, mes, trimestre, año) | 0 errores | Bien |
| Textos con tildes dañadas en staging | 6 (5 clientes con "Sin regiÃ³n" y el producto OR-144) | **Corregido** |
| Países escritos de dos formas (clientes en inglés, oficinas en español) | 34 clientes con "Spain", "USA", "France" o "United Kingdom" | **Corregido** |
| Cliente repetido con dos números (Lasas S.A., id 5 y 11) | 1 | Revisar con la empresa |
| Pedidos sin ningún producto | 13 | Revisar con la empresa |
| Pedidos con fechas que no tienen sentido | 4 con fecha esperada antes del pedido, 3 entregados antes del pedido, 3 "Entregado" sin fecha de entrega | Revisar con la empresa |
| Pedidos "Pendiente" que ya tienen fecha de entrega | 9 | Revisar con la empresa |
| Textos con tildes dañadas en productos de la base de la empresa | 4 | Revisar con la empresa |

## Qué se corrigió

El script `06_correccion_staging.sql` arregla dos problemas, solo en staging:

1. **Tildes dañadas.** Las letras con tilde se guardaron mal: "Sin región" quedó como "Sin regiÃ³n" y "DECÓ" quedó como "DECÃ“". El script vuelve a leer esos textos con la codificación correcta. Para que no vuelva a pasar, el script de carga debe ejecutarse con `SET NAMES utf8mb4;` al inicio.
2. **Países.** Un mismo país estaba escrito de dos formas: en la tabla cliente en inglés y en la tabla oficina en español. Se dejó un solo nombre por país, el que ya usa la tabla oficina: España, EEUU, Francia, Inglaterra y Australia.

Después de la corrección, las pruebas 5.8 y 5.14 dan 0.

## Qué no se corrigió y por qué

Lo demás viene de la base de la empresa, y arreglarlo exige saber el dato real. Por ejemplo, no se sabe qué fecha de entrega es la correcta ni cuál de los dos registros de Lasas S.A. hay que dejar. Por eso no se inventó ningún dato: esos casos quedan anotados para revisarlos con la empresa. Además, el cliente repetido no tiene pedidos con el id 11, así que no cambia los resultados de las ventas.
