BEGIN; -- Iniciamos bloque de reporte

-- 1. ¿Cuál es el departamento con mejor desempeño promedio?
-- Lo que se espera obtener: Una lista de departamentos con notas entre 1.0 y 5.0.
SELECT 
    d.nombre AS departamento,
    ROUND(AVG(fe.calificacion), 2) AS promedio_desempeño
FROM rrhh_dw.hechos_evaluaciones fe
JOIN rrhh_dw.dim_empleado e ON fe.emp_sk = e.emp_sk
JOIN rrhh_dw.dim_departamento d ON e.departamento_id = d.departamento_id
GROUP BY d.nombre
ORDER BY promedio_desempeño DESC;

-- 2. ¿Cuál es el principal motivo de ausentismo en la empresa?
-- Lo que se espera obtener: "Enfermedad", "Injustificada", etc., con la suma de días perdidos.
SELECT 
    tipo_ausencia,
    SUM(dias_totales) as total_dias_perdidos
FROM rrhh_dw.hechos_ausencias
GROUP BY tipo_ausencia
ORDER BY total_dias_perdidos DESC;

-- 3. ¿Qué cursos de capacitación tienen el mejor retorno en notas?
-- Lo que se espera obtener: Nombre del curso y el promedio de calificación de los alumnos.
SELECT 
    c.nombre AS curso,
    ROUND(AVG(hc.calificacion), 2) AS promedio_nota_curso
FROM rrhh_dw.hechos_capacitaciones hc
JOIN rrhh_dw.dim_capacitacion c ON hc.cap_sk = c.cap_sk
GROUP BY c.nombre
ORDER BY promedio_nota_curso DESC;

-- 4. ¿Cuántos empleados se han contratado por año? (Crecimiento)
-- Lo que se espera obtener: El año (2020-2024) y la cantidad de nuevos ingresos.
SELECT 
    t.anio,
    COUNT(*) as nuevos_empleados
FROM rrhh_dw.hechos_movimientos m
JOIN rrhh_dw.dim_tiempo t ON m.fecha = t.fecha
WHERE m.tipo_movimiento = 'Contratación'
GROUP BY t.anio
ORDER BY t.anio;

-- 5. ¿Cuál es el costo total invertido en capacitación por departamento?
-- Lo que se espera obtener: Nombre del departamento y la suma de dinero ($) invertida.
SELECT 
    d.nombre AS departamento,
    SUM(c.costo) as inversion_total_usd
FROM rrhh_dw.hechos_capacitaciones hc
JOIN rrhh_dw.dim_capacitacion c ON hc.cap_sk = c.cap_sk
JOIN rrhh_dw.dim_empleado e ON hc.emp_sk = e.emp_sk
JOIN rrhh_dw.dim_departamento d ON e.departamento_id = d.departamento_id
GROUP BY d.nombre
ORDER BY inversion_total_usd DESC;

-- 6. ¿Existe correlación entre género y desempeño?
-- Lo que se espera obtener: Promedio de notas desglosado por F y M.
SELECT 
    e.genero,
    ROUND(AVG(fe.calificacion), 2) AS desempeño_promedio
FROM rrhh_dw.hechos_evaluaciones fe
JOIN rrhh_dw.dim_empleado e ON fe.emp_sk = e.emp_sk
GROUP BY e.genero;

-- 7. ¿Cuál es el mes del año con más faltas al trabajo? (Estacionalidad)
-- Lo que se espera obtener: Nombre del mes y total de días de ausencia.
SELECT 
    t.nombre_mes,
    SUM(a.dias_totales) as dias_perdidos
FROM rrhh_dw.hechos_ausencias a
JOIN rrhh_dw.dim_tiempo t ON a.fecha = t.fecha
GROUP BY t.mes, t.nombre_mes
ORDER BY t.mes;

-- 8. ¿Qué porcentaje de la plantilla ha sido capacitada?
-- Lo que se espera obtener: Un número que represente la cobertura de entrenamiento.
SELECT 
    (SELECT COUNT(DISTINCT emp_sk) FROM rrhh_dw.hechos_capacitaciones)::float / 
    (SELECT COUNT(*) FROM rrhh_dw.dim_empleado WHERE vigente = true) * 100 as porcentaje_cobertura;

-- 9. ¿Cuál es la oficina con mayor rotación de personal?
-- Lo que se espera obtener: Código de oficina y conteo de movimientos.
SELECT 
    d.codigo_oficina,
    COUNT(m.hecho_id) as total_movimientos
FROM rrhh_dw.hechos_movimientos m
JOIN rrhh_dw.dim_empleado e ON m.emp_sk = e.emp_sk
JOIN rrhh_dw.dim_departamento d ON e.departamento_id = d.departamento_id
GROUP BY d.codigo_oficina
ORDER BY total_movimientos DESC;

-- 10. ¿Cuál es el promedio de antigüedad de los empleados actuales?
-- Lo que se espera obtener: Un número en días o años de permanencia.
SELECT 
    ROUND(AVG(CURRENT_DATE - fecha_contratacion), 0) as promedio_dias_antiguedad
FROM rrhh_dw.dim_empleado
WHERE vigente = true;

-- 11. ¿Cuál es el costo promedio de inversión en capacitación por cada curso?
-- Lo que se espera obtener: Identificar la eficiencia del gasto en formación.
SELECT 
    c.nombre AS curso,
    ROUND(AVG(c.costo), 2) as costo_promedio_curso
FROM rrhh_dw.hechos_capacitaciones hc
JOIN rrhh_dw.dim_capacitacion c ON hc.cap_sk = c.cap_sk
GROUP BY c.nombre;

-- 12. Distribución de empleados por rango de antigüedad (Segmentación)
-- Lo que se espera obtener: Ver la madurez de la plantilla (Nuevos vs. Veteranos).
SELECT 
    CASE 
        WHEN (CURRENT_DATE - fecha_contratacion) / 365 < 2 THEN '0-2 años (Junior)'
        WHEN (CURRENT_DATE - fecha_contratacion) / 365 BETWEEN 2 AND 5 THEN '2-5 años (Semi-Senior)'
        ELSE 'Más de 5 años (Senior)'
    END as categoria_antiguedad,
    COUNT(*) as cantidad_empleados
FROM rrhh_dw.dim_empleado
WHERE vigente = true
GROUP BY categoria_antiguedad;

-- 13. Tasa de ausentismo promedio por género
-- Lo que se espera obtener: Analizar si el género influye en la cantidad de días de ausencia.
SELECT 
    e.genero,
    ROUND(AVG(a.dias_totales), 2) as promedio_dias_ausencia
FROM rrhh_dw.hechos_ausencias a
JOIN rrhh_dw.dim_empleado e ON a.emp_sk = e.emp_sk
GROUP BY e.genero;

-- 14. Relación entre desempeño y capacitación (Capacitados vs No Capacitados)
-- Lo que se espera obtener: Validar si la formación impacta en las notas de desempeño.
SELECT 
    CASE WHEN hc.emp_sk IS NOT NULL THEN 'Con Capacitación' ELSE 'Sin Capacitación' END as estado_empleado,
    ROUND(AVG(fe.calificacion), 2) as nota_desempeño_promedio
FROM rrhh_dw.hechos_evaluaciones fe
LEFT JOIN rrhh_dw.hechos_capacitaciones hc ON fe.emp_sk = hc.emp_sk
GROUP BY estado_empleado;

-- 15. Top 3 Departamentos con mayor cantidad de movimientos (Rotación)
-- Lo que se espera obtener: Identificar las áreas con mayor inestabilidad o crecimiento.
SELECT 
    d.nombre AS departamento,
    COUNT(m.hecho_id) as total_movimientos
FROM rrhh_dw.hechos_movimientos m
JOIN rrhh_dw.dim_empleado e ON m.emp_sk = e.emp_sk
JOIN rrhh_dw.dim_departamento d ON e.departamento_id = d.departamento_id
GROUP BY d.nombre
ORDER BY total_movimientos DESC
LIMIT 3;

COMMIT;

-- Validación: ¿Están todos los departamentos en la dimensión?
SELECT nombre, codigo_oficina 
FROM rrhh_dw.dim_departamento;


