# Pruebas de calidad de los datos

Antes de usar los datos en el modelo estrella hay que estar seguros de que están bien. Para eso se hicieron pruebas en MySQL sobre las tres bases del proyecto: `jardineria` (la de la empresa), `staging_jardineria` (la zona de paso) y `dm_jardineria` (el Data Mart). Las bases se cargaron desde las copias de seguridad más recientes, las de `EA3_DataMart/copias_de_seguridad`.

## Qué revisa cada prueba

| Script | Pregunta que responde |
|---|---|
| `01_conteos_y_conciliacion.sql` | ¿Pasaron a staging todas las filas y el mismo dinero que hay en la base de la empresa? |
| `02_completitud.sql` | ¿Hay datos vacíos que no deberían faltar? |
| `03_unicidad.sql` | ¿Hay registros repetidos? |
| `04_integridad_referencial.sql` | ¿Cada venta apunta a un producto, un cliente y una fecha que sí existen? |
| `05_validez_y_consistencia.sql` | ¿Los números, las fechas y los textos tienen sentido? |
| `06_correccion_staging.sql` | Arregla en staging lo que se puede arreglar sin cambiar la base de la empresa. |
| `07_pruebas_data_mart.sql` | ¿El Data Mart tiene los mismos datos que staging, sin ventas sueltas, repetidas ni con tildes dañadas? (se ejecuta después de las mejoras de la carpeta `Mejoras_DataMart`) |

## Resultados

Los resultados completos están en la carpeta `resultados`: antes de corregir, la corrección, después de corregir y la prueba del Data Mart.

| Prueba | Resultado | Estado |
|---|---|---|
| Filas y totales (productos, clientes, fechas, ventas, unidades y dinero) | Origen y staging coinciden: 276 productos, 36 clientes, 73 fechas, 285 ventas, 8.037 unidades y 206.523 en dinero | Bien |
| Datos vacíos en staging | 0 | Bien |
| Llaves repetidas en staging | 0 | Bien |
| Ventas con producto, cliente o fecha que no existe | 0 | Bien |
| Cantidades, precios y totales (cantidad × precio) | 0 errores | Bien |
| Fechas de `stg_tiempo` (día, mes, trimestre, año) | 0 errores | Bien |
| Textos con tildes dañadas en staging | 1 (el producto OR-144, "DECÃ“") | **Corregido** |
| Países escritos de dos formas (clientes en inglés, oficinas en español) | 34 clientes con "Spain", "USA", "France" o "United Kingdom" | **Corregido** |
| Cliente repetido con dos números (Lasas S.A., id 5 y 11) | 1 | Revisar con la empresa |
| Pedidos sin ningún producto | 13 | Revisar con la empresa |
| Pedidos con fechas que no tienen sentido | 4 con fecha esperada antes del pedido, 3 entregados antes del pedido, 3 "Entregado" sin fecha de entrega | Revisar con la empresa |
| Pedidos "Pendiente" que ya tienen fecha de entrega | 9 | Revisar con la empresa |
| Textos con tildes dañadas en productos de la base de la empresa | 4 (OR-127, OR-128, OR-129 y OR-144) | Corregido en el Data Mart; en la base de la empresa queda para revisar |
| Data Mart: conteos y dinero contra staging (prueba 07) | Coinciden: 276 productos, 36 clientes, 285 ventas, 8.037 unidades y 206.523 en dinero | Bien |
| Data Mart: ventas sin producto, fecha o cliente, repetidas, mal calculadas, días faltantes, tildes y países (prueba 07) | 0 en todas | Bien |

## Qué se corrigió

El script `06_correccion_staging.sql` arregla dos problemas, solo en staging:

1. **Tildes dañadas.** Algunas letras con tilde se guardaron mal: "DECÓ" quedó como "DECÃ“". El script cambia cada letra dañada por la correcta. En la copia del EA2 también aparecía "Sin regiÃ³n" en 5 clientes; en la copia del EA3 ya estaba bien. Para que no vuelva a pasar, los scripts de carga deben ejecutarse con `SET NAMES utf8mb4;` al inicio.
2. **Países.** Un mismo país estaba escrito de dos formas: en la tabla cliente en inglés y en la tabla oficina en español. Se dejó un solo nombre por país, el que ya usa la tabla oficina: España, EEUU, Francia, Inglaterra y Australia.

Después de la corrección, las pruebas 5.8 y 5.14 dan 0. En el Data Mart, las tildes y los países se corrigen con los scripts de la carpeta `Mejoras_DataMart`.

## Qué no se corrigió y por qué

Lo demás viene de la base de la empresa, y arreglarlo exige saber el dato real. Por ejemplo, no se sabe qué fecha de entrega es la correcta ni cuál de los dos registros de Lasas S.A. hay que dejar. Por eso no se inventó ningún dato: esos casos quedan anotados para revisarlos con la empresa. Además, el cliente repetido no tiene pedidos con el id 11, así que no cambia los resultados de las ventas.
