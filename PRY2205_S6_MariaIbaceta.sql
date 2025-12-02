-- PRY2205 - Consulta de Bases de Datos
-- Semana 6
-- Alumna: Maria Ibaceta
-- Archivo: PRY2205_S6_MariaIbaceta.sql
-- Desarrollo de los casos solicitados en la actividad sumativa.

SET DEFINE ON
SET PAGESIZE 200
SET LINESIZE 250
SET FEEDBACK ON

PROMPT ==== CASO 1: Reportería de Asesorías ====

/*
   Profesionales con asesorías finalizadas en Banca y Retail.
   Se muestra cantidad y total de honorarios por sector y totales.
*/

COLUMN "ID_PROFESIONAL"      FORMAT 999999
COLUMN "NOMBRE_COMPLETO"     FORMAT A40
COLUMN "NUM_ASESORIAS_BANCA" FORMAT 9999
COLUMN "TOTAL_HON_BANCA"     FORMAT 999999999
COLUMN "NUM_ASESORIAS_RETAIL" FORMAT 9999
COLUMN "TOTAL_HON_RETAIL"    FORMAT 999999999
COLUMN "TOTAL_ASESORIAS"     FORMAT 9999
COLUMN "TOTAL_HONORARIOS"    FORMAT 999999999

SELECT
    p.ID_PROFESIONAL                                               AS "ID_PROFESIONAL",
    INITCAP(
        p.APELLIDO_PATERNO || ' ' ||
        p.APELLIDO_MATERNO || ', ' ||
        p.NOMBRE
    )                                                              AS "NOMBRE_COMPLETO",
    NVL(SUM(CASE WHEN t.SECTOR = 'BANCA'  THEN t.CANTIDAD   ELSE 0 END), 0) AS "NUM_ASESORIAS_BANCA",
    NVL(SUM(CASE WHEN t.SECTOR = 'BANCA'  THEN t.HONORARIOS ELSE 0 END), 0) AS "TOTAL_HON_BANCA",
    NVL(SUM(CASE WHEN t.SECTOR = 'RETAIL" THEN t.CANTIDAD   ELSE 0 END), 0) AS "NUM_ASESORIAS_RETAIL",
    NVL(SUM(CASE WHEN t.SECTOR = 'RETAIL" THEN t.HONORARIOS ELSE 0 END), 0) AS "TOTAL_HON_RETAIL",
    NVL(SUM(t.CANTIDAD),   0)                                      AS "TOTAL_ASESORIAS",
    NVL(SUM(t.HONORARIOS), 0)                                      AS "TOTAL_HONORARIOS"
FROM PROFESIONAL p
JOIN (
        -- Banca
        SELECT
            a.ID_PROFESIONAL              AS ID_PROFESIONAL,
            'BANCA'                       AS SECTOR,
            COUNT(*)                      AS CANTIDAD,
            ROUND(SUM(NVL(a.HONORARIO,0))) AS HONORARIOS
        FROM ASESORIA a
        JOIN SECTOR s
          ON s.ID_SECTOR = a.ID_SECTOR
        WHERE UPPER(s.NOMBRE_SECTOR) = 'BANCA'
          AND UPPER(a.ESTADO) = 'FINALIZADA'
        GROUP BY a.ID_PROFESIONAL

        UNION ALL

        -- Retail
        SELECT
            a.ID_PROFESIONAL              AS ID_PROFESIONAL,
            'RETAIL'                      AS SECTOR,
            COUNT(*)                      AS CANTIDAD,
            ROUND(SUM(NVL(a.HONORARIO,0))) AS HONORARIOS
        FROM ASESORIA a
        JOIN SECTOR s
          ON s.ID_SECTOR = a.ID_SECTOR
        WHERE UPPER(s.NOMBRE_SECTOR) = 'RETAIL'
          AND UPPER(a.ESTADO) = 'FINALIZADA'
        GROUP BY a.ID_PROFESIONAL
     ) t
   ON t.ID_PROFESIONAL = p.ID_PROFESIONAL
GROUP BY
    p.ID_PROFESIONAL,
    INITCAP(
        p.APELLIDO_PATERNO || ' ' ||
        p.APELLIDO_MATERNO || ', ' ||
        p.NOMBRE
    )
ORDER BY "ID_PROFESIONAL" ASC;

PROMPT ==== FIN CASO 1 ====


PROMPT
PROMPT ==== CASO 2: Resumen de Honorarios (REPORTE_MES) ====

/*
   Reporte mensual de honorarios por profesional para abril del año pasado.
   La información se guarda en la tabla REPORTE_MES.
*/

-- Eliminar la tabla si existe
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE REPORTE_MES';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN
            RAISE;
        END IF;
END;
/
-- Crear tabla de reporte
CREATE TABLE REPORTE_MES (
    ID_PROFESIONAL   NUMBER(10),
    NOMBRE_COMPLETO  VARCHAR2(200),
    PROFESION        VARCHAR2(150),
    COMUNA           VARCHAR2(150),
    NUM_ASESORIAS    NUMBER(10),
    TOTAL_HONORARIO  NUMBER(14),
    PROM_HONORARIO   NUMBER(14),
    MIN_HONORARIO    NUMBER(14),
    MAX_HONORARIO    NUMBER(14)
);

-- Insertar datos de abril del año pasado
INSERT INTO REPORTE_MES (
    ID_PROFESIONAL,
    NOMBRE_COMPLETO,
    PROFESION,
    COMUNA,
    NUM_ASESORIAS,
    TOTAL_HONORARIO,
    PROM_HONORARIO,
    MIN_HONORARIO,
    MAX_HONORARIO
)
SELECT
    p.ID_PROFESIONAL                                                   AS ID_PROFESIONAL,
    INITCAP(
        p.APELLIDO_PATERNO || ' ' ||
        p.APELLIDO_MATERNO || ', ' ||
        p.NOMBRE
    )                                                                  AS NOMBRE_COMPLETO,
    INITCAP(pr.NOMBRE_PROFESION)                                       AS PROFESION,
    INITCAP(c.NOMBRE_COMUNA)                                           AS COMUNA,
    COUNT(a.ID_ASESORIA)                                               AS NUM_ASESORIAS,
    ROUND(SUM(NVL(a.HONORARIO, 0)))                                    AS TOTAL_HONORARIO,
    ROUND(AVG(NVL(a.HONORARIO, 0)))                                    AS PROM_HONORARIO,
    ROUND(MIN(NVL(a.HONORARIO, 0)))                                    AS MIN_HONORARIO,
    ROUND(MAX(NVL(a.HONORARIO, 0)))                                    AS MAX_HONORARIO
FROM            PROFESIONAL p
INNER JOIN      ASESORIA   a  ON a.ID_PROFESIONAL = p.ID_PROFESIONAL
INNER JOIN      PROFESION  pr ON pr.ID_PROFESION  = p.ID_PROFESION
INNER JOIN      COMUNA     c  ON c.ID_COMUNA      = p.ID_COMUNA
WHERE
    UPPER(a.ESTADO) = 'FINALIZADA'
    AND a.FECHA_FIN BETWEEN
        TO_DATE(
            '01-04-' ||
            TO_CHAR(ADD_MONTHS(SYSDATE, -12), 'YYYY'),
            'DD-MM-YYYY'
        )
        AND LAST_DAY(
            TO_DATE(
                '01-04-' ||
                TO_CHAR(ADD_MONTHS(SYSDATE, -12), 'YYYY'),
                'DD-MM-YYYY'
            )
        )
GROUP BY
    p.ID_PROFESIONAL,
    INITCAP(
        p.APELLIDO_PATERNO || ' ' ||
        p.APELLIDO_MATERNO || ', ' ||
        p.NOMBRE
    ),
    INITCAP(pr.NOMBRE_PROFESION),
    INITCAP(c.NOMBRE_COMUNA)
ORDER BY
    ID_PROFESIONAL ASC;

COMMIT;

-- Ejemplo de UPDATE sobre el reporte
UPDATE REPORTE_MES
   SET PROM_HONORARIO = ROUND(TOTAL_HONORARIO / NULLIF(NUM_ASESORIAS,0))
 WHERE NUM_ASESORIAS > 0;

-- Ejemplo de DELETE sobre el reporte
DELETE FROM REPORTE_MES
 WHERE NUM_ASESORIAS = 0;

COMMIT;

-- Vista previa de la tabla REPORTE_MES
COLUMN "PROFESION"       FORMAT A25
COLUMN "COMUNA"          FORMAT A25
COLUMN "NUM_ASESORIAS"   FORMAT 9999
COLUMN "TOTAL_HONORARIO" FORMAT 999999999
COLUMN "PROM_HONORARIO"  FORMAT 999999999
COLUMN "MIN_HONORARIO"   FORMAT 999999999
COLUMN "MAX_HONORARIO"   FORMAT 999999999

SELECT
    ID_PROFESIONAL,
    NOMBRE_COMPLETO,
    PROFESION,
    COMUNA,
    NUM_ASESORIAS,
    TOTAL_HONORARIO,
    PROM_HONORARIO,
    MIN_HONORARIO,
    MAX_HONORARIO
FROM REPORTE_MES
ORDER BY ID_PROFESIONAL ASC;

PROMPT ==== FIN CASO 2 ====
