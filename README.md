# Proyecto integrador: repositorio de todas las actividades (Jardinería)

- **Asignatura:** Bases de Datos II
- **Programa:** Ingeniería de Software y Datos
- **Estudiante:** Esteban Guevara Estrada
- **Docente:** Carolina Márquez Narváez
- **Institución:** Institución Universitaria Digital de Antioquia

Este repositorio reúne el trabajo hecho con la base de datos **Jardinería**: el diseño del modelo estrella (EA1), la base staging (EA2) y las pruebas que revisan la calidad de los datos (EA4).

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
│   └── copias_de_seguridad/      Copias de las bases jardineria y staging_jardineria
└── Pruebas_Calidad_Datos/        Pruebas de calidad de los datos
    ├── scripts_sql/              Pruebas 01 a 05 y corrección 06
    └── resultados/               Resultados antes y después de corregir
```

## Qué hay en cada carpeta

| Carpeta | Qué contiene |
|---|---|
| `EA1_Modelo_Estrella` | El diseño del Data Mart de ventas: una tabla de hechos (HECHOS_VENTAS) y dos dimensiones (DIM_PRODUCTO y DIM_TIEMPO). Incluye las consultas que responden qué producto se vende más, qué categoría tiene más productos y qué año tuvo más ventas. |
| `EA2_Staging` | La base `staging_jardineria`, una zona de paso donde los datos se copian y se ordenan antes de llegar al modelo estrella. Trae los scripts para crearla y llenarla, y las copias de seguridad de las dos bases. |
| `Pruebas_Calidad_Datos` | Las pruebas que revisan si los datos están completos, sin repetidos, bien conectados y con valores que tienen sentido, y el script que corrige lo encontrado. Ver el [informe de las pruebas](Pruebas_Calidad_Datos/README.md). |

## Cómo usar los archivos (MySQL Workbench)

1. Crear las bases: ejecutar en orden los scripts 01 a 03 de `EA2_Staging/scripts_sql`, o restaurar las copias de `EA2_Staging/copias_de_seguridad` con **Server > Data Import**.
2. Ejecutar las pruebas de `Pruebas_Calidad_Datos/scripts_sql`, de la 01 a la 05.
3. Ejecutar `06_correccion_staging.sql` y volver a correr las pruebas para ver que el problema quedó arreglado.
