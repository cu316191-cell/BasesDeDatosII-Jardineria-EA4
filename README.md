# Proyecto integrador: repositorio de todas las actividades (Jardinería)

- **Asignatura:** Bases de Datos II
- **Programa:** Ingeniería de Software y Datos
- **Estudiante:** Esteban Guevara Estrada
- **Docente:** Carolina Márquez Narváez
- **Institución:** Institución Universitaria Digital de Antioquia

Este repositorio reúne el trabajo hecho con la base de datos **Jardinería**: el diseño del modelo estrella (EA1), la base staging (EA2), el Data Mart (EA3) y, en la EA4, las pruebas que revisan la calidad de los datos y las mejoras pedidas en la revisión de la EA3.

## Cómo están organizadas las carpetas

```
BasesDeDatosII-Jardineria-EA4/
├── EA1_Modelo_Estrella/          Evidencia 1: diseño del modelo estrella
│   ├── informe/                  Informe en PDF
│   ├── diagramas/                Diagrama del modelo (Draw.io)
│   └── consultas_sql/            Consultas de las tres preguntas
├── EA2_Staging/                  Evidencia 2: base de datos staging
│   ├── informe/                  Informe en Word y PDF
│   ├── scripts_sql/              Scripts 01 a 05, en orden de ejecución
│   └── copias_de_seguridad/      Copias de jardineria y staging_jardineria
├── EA3_DataMart/                 Evidencia 3: transformación y carga del Data Mart
│   ├── informe/                  Informe en PDF
│   ├── scripts_sql/              Scripts 00 a 05, en orden de ejecución
│   └── copias_de_seguridad/      Copias de jardineria, staging_jardineria y dm_jardineria
├── Mejoras_DataMart/             EA4: dim_cliente, tildes y países (revisión de la EA3)
│   ├── scripts_sql/              Scripts 01 a 05
│   └── resultados/               Resultado de las mejoras
└── Pruebas_Calidad_Datos/        EA4: pruebas de calidad de los datos
    ├── scripts_sql/              Pruebas 01 a 05, corrección 06 y prueba del Data Mart 07
    └── resultados/               Resultados antes y después de corregir
```

## Qué hay en cada carpeta

| Carpeta | Qué contiene |
|---|---|
| `EA1_Modelo_Estrella` | El diseño del Data Mart de ventas: una tabla de hechos (HECHOS_VENTAS) y dos dimensiones (DIM_PRODUCTO y DIM_TIEMPO). Incluye las consultas que responden qué producto se vende más, qué categoría tiene más productos y qué año tuvo más ventas. |
| `EA2_Staging` | La base `staging_jardineria`, una zona de paso donde los datos se copian y se ordenan antes de llegar al modelo estrella. Trae los scripts para crearla y llenarla, y las copias de seguridad. |
| `EA3_DataMart` | El proceso que limpia los datos de staging y los carga en el Data Mart `dm_jardineria`, con una tabla de cuarentena para las ventas con errores. Trae el informe, los scripts y las copias de seguridad de las tres bases. |
| `Mejoras_DataMart` | Lo que pidió la docente en la revisión de la EA3: la dimensión de clientes (`dim_cliente`, con el vendedor de cada cliente) y la corrección de tildes y países. Ver [mejoras](Mejoras_DataMart/README.md). |
| `Pruebas_Calidad_Datos` | Las pruebas que revisan si los datos están completos, sin repetidos, bien conectados y con valores que tienen sentido, en staging y en el Data Mart. Ver el [informe de las pruebas](Pruebas_Calidad_Datos/README.md). |

## Cómo usar los archivos (MySQL Workbench)

1. Restaurar las bases desde `EA3_DataMart/copias_de_seguridad` con **Server > Data Import**, o ejecutar en orden los scripts de la EA2 y de la EA3.
2. Ejecutar las pruebas 01 a 05 de `Pruebas_Calidad_Datos/scripts_sql` y luego la corrección 06.
3. Ejecutar en orden los scripts 01 a 05 de `Mejoras_DataMart/scripts_sql`.
4. Ejecutar la prueba `07_pruebas_data_mart.sql` para revisar el Data Mart final.
