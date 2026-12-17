> [Inicio](../README.md)

# Conclusiones

## Conclusiones y recomendaciones

### Conclusiones

**Sobre el problema y las hipótesis**

1. Las seis entrevistas (sección 2.1.3) confirmaron los cinco problemas de la matrícula por turnos que motivaron a AcadémicaTech y validaron las tres hipótesis de la propuesta de valor. Estudiantes y personal de gestión identificaron la pérdida de la vacante al confirmar como la principal fuente de frustración (H1). Estudiantes y la comisión de matrícula reconocieron el "campeo" como una distorsión de la demanda (H2). Los docentes coincidieron en que hoy el riesgo académico se detecta tarde (H3).
2. El modelo relacional de 27 tablas en cinco módulos (sección 3.3) cubre los requisitos y las reglas de negocio derivados de las entrevistas. Los cuatro módulos funcionales corresponden a las cuatro áreas de la plataforma y el módulo transversal reúne usuarios, parámetros y auditoría. Cada integrante diseñó, implementó y probó el módulo a su cargo, y los módulos se integran por claves foráneas comunes (`seccion`, `estudiante`, `docente`, `ciclo_academico`).

**Sobre la solución a cada problema**

3. **P1 (saturación) y P2 (vacantes que desaparecen):** el procedimiento `sp_reservar_vacante` descuenta la vacante con una actualización condicional (`vacantes_disponibles > 0`) dentro de una transacción, por lo que dos estudiantes no pueden obtener la última vacante a la vez; la prueba con dos sesiones `sqlcmd` simultáneas lo confirmó: la segunda esperó el bloqueo y quedó registrada como demanda insatisfecha, y una misma reserva no pudo confirmarse dos veces. Los índices propuestos en los planes de ejecución redujeron entre 85 % y 98 % las lecturas lógicas de las consultas más frecuentes (P-01 a P-04), lo que respalda el requisito de rendimiento RNF-02.
4. **P3 ("campeo"):** las reservas tienen un vencimiento configurable (`TIEMPO_RESERVA_MINUTOS`, 15 minutos por defecto) y `sp_liberar_reservas_vencidas` devuelve las vacantes no confirmadas. El disparador T-03 registra cada ampliación con quién la solicitó y quién la aprobó, de modo que el proceso queda auditable.
5. **P4 (armado de la carga):** la validación de prerrequisitos, el cálculo de créditos matriculados y el tope de créditos por turno se ejecutan en la base de datos antes de confirmar la matrícula (`sp_validar_prerrequisitos`, `fn_creditos_matriculados`, `sp_confirmar_matricula`), y no después, como ocurre hoy.
6. **P5 (seguimiento disperso):** los disparadores T-05 y T-06 recalculan el indicador de riesgo cada vez que se registra una nota o una asistencia, y `sp_generar_alertas_riesgo` crea las alertas para el tutor. El riesgo se conoce durante el ciclo, con los umbrales definidos en las entrevistas.

**Sobre el uso de los dos enfoques**

7. El enfoque relacional es el adecuado para la matrícula, porque necesita transacciones, restricciones e integridad entre muchas entidades. El enfoque de documentos es el adecuado para el panel del tutor: las colecciones `sesiones_tutoria` (documento embebido) y `seguimiento_riesgo` (subconjunto) entregan en una sola lectura lo que en SQL Server requiere varias uniones. Esto justifica la arquitectura combinada de la sección 3.4.
8. Para que la combinación sea consistente, SQL Server es la fuente de verdad y MongoDB recibe una proyección de sus datos. La consulta Q-09 copia el indicador calculado por SQL Server en lugar de recalcularlo, y el validador `$jsonSchema` rechaza los documentos que no cumplen la estructura acordada (sección 3.4.2).
9. Todos los scripts del informe se ejecutaron sobre SQL Server 2025 Express y MongoDB 9.0, y los resultados mostrados son las salidas reales de esa ejecución. Ejecutar y medir, en lugar de suponer, permitió detectar y corregir errores de diseño y de datos antes de la entrega.

### Recomendaciones

1. **Pruebas de carga reales.** Las mejoras de rendimiento se midieron con lecturas lógicas sobre datos sintéticos. Antes de una implementación real se recomienda simular cientos de matrículas simultáneas para confirmar los tiempos del RNF-02 y ajustar el nivel de aislamiento de las transacciones.
2. **Sincronización automática con MongoDB.** En este trabajo la proyección de SQL Server a MongoDB se genera con un script. En producción convendría automatizarla con un proceso programado o con la captura de cambios de SQL Server, y vigilar que ambas bases no se desfasen.
3. **Seguridad por rol.** El modelo ya registra el rol de cada usuario. Se recomienda crear inicios de sesión y roles de base de datos por perfil (estudiante, docente, tutor, gestión) y cifrar las conexiones, según los RNF-05 y RNF-06.
4. **Validar los umbrales de riesgo.** Los umbrales de nota y asistencia se tomaron de las entrevistas. Conviene contrastarlos con datos históricos de la facultad antes de usarlos para alertar a los estudiantes.

### Trabajo futuro

- Desarrollar las interfaces de usuario y los servicios que consuman los procedimientos almacenados, fuera del alcance de este curso (sección 1.1.1).
- Aplicar modelos predictivos sobre el historial de notas y asistencia para anticipar el riesgo académico, como los revisados por Setiawan et al. (2026).
- Integrar RutaAcadémica con los sistemas existentes de la universidad para importar planes, docentes y estudiantes.

---

[⬅️ Anterior](../4/4.4/4.4.2/4.4.2.4/4.4.2.4.md) | [🏠 Home](../README.md) | [Siguiente ➡️](../bibliografia/bibliografia.md)
