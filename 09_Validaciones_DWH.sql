-- 1. ¿Coincide el total de empleados entre el origen (OLTP) y el destino (DWH)?
SELECT (SELECT COUNT(*) FROM oltp.empleados) as total_oltp, 
       (SELECT COUNT(*) FROM rrhh_dw.dim_empleado WHERE vigente = true) as total_dwh;

-- 2. ¿Hay hechos de ausencias que no tienen una fecha válida en Dim_Tiempo? (Debe ser 0)
SELECT COUNT(*) as errores_fecha_ausencias FROM rrhh_dw.hechos_ausencias a 
LEFT JOIN rrhh_dw.dim_tiempo t ON a.fecha = t.fecha WHERE t.fecha IS NULL;

-- 3. ¿Existen empleados con más de un registro marcado como 'Vigente'?
SELECT empleado_id, COUNT(*) FROM rrhh_dw.dim_empleado WHERE vigente = true 
GROUP BY empleado_id HAVING COUNT(*) > 1;

-- 4. ¿Hay calificaciones de evaluaciones fuera del rango permitido (1-5)?
SELECT COUNT(*) as notas_invalidas FROM rrhh_dw.hechos_evaluaciones WHERE calificacion < 1 OR calificacion > 5;

-- 5. ¿Hay algún departamento en el DWH que no tenga una oficina asignada?
SELECT COUNT(*) as depto_sin_oficina FROM rrhh_dw.dim_departamento WHERE codigo_oficina IS NULL;

-- 6. ¿Se cargaron registros en la tabla de control del ETL en el último proceso?
SELECT * FROM rrhh_dw.etl_control ORDER BY fecha_ejecucion DESC LIMIT 1;

-- 7. ¿Hay hechos de capacitación que apunten a empleados inexistentes en la dimensión?
SELECT COUNT(*) as capacitaciones_huerfanas FROM rrhh_dw.hechos_capacitaciones h 
LEFT JOIN rrhh_dw.dim_empleado e ON h.emp_sk = e.emp_sk WHERE e.emp_sk IS NULL;

-- 8. ¿Existen ausencias con 'días totales' negativos o en cero?
SELECT COUNT(*) as error_dias_ausencia FROM rrhh_dw.hechos_ausencias WHERE dias_totales <= 0;

-- 9. ¿Hay capacitaciones que no tengan un costo registrado en la dimensión?
SELECT COUNT(*) as cap_sin_costo FROM rrhh_dw.dim_capacitacion WHERE costo IS NULL;

-- 10. ¿La dimensión tiempo tiene cargados los días del año actual (2024)?
SELECT COUNT(*) as dias_2024 FROM rrhh_dw.dim_tiempo WHERE anio = 2024;

-- 11. ¿Hay movimientos (contrataciones) con fechas futuras al día de hoy?
SELECT COUNT(*) as fechas_invalidas FROM rrhh_dw.hechos_movimientos WHERE fecha > CURRENT_DATE;

-- 12. Validación de Género: ¿Están todos los empleados clasificados correctamente?
SELECT genero, COUNT(*) FROM rrhh_dw.dim_empleado WHERE vigente = true GROUP BY 1;


