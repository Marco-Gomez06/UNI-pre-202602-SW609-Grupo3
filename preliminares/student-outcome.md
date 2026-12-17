> [Inicio](../README.md)

# Student Outcome

En Ingeniería de Software, el logro del curso contribuye a alcanzar el:

**ABET - EAC - Student Outcome 7**

**Criterio:** La capacidad de adquirir y aplicar nuevos conocimientos según sea necesario, utilizando estrategias de aprendizaje apropiadas.

En el siguiente cuadro se describen las acciones realizadas y los enunciados de conclusiones por parte del grupo, que permiten sustentar el haber alcanzado el logro del ABET - EAC - Student Outcome 7. Las acciones se registran por integrante y por entrega (TP1 y TF1); las conclusiones son grupales y acumulativas.

<table>
<thead>
<tr>
<th width="18%">Criterio específico</th>
<th width="52%">Acciones realizadas</th>
<th width="30%">Conclusiones</th>
</tr>
</thead>
<tbody>
<tr>
<td valign="top"><strong>7.c1.</strong> Actualiza conceptos y conocimientos necesarios para su desarrollo profesional y en especial para su proyecto en soluciones de ingeniería de software.</td>
<td valign="top">
<p><strong>Luis Gabriel Eustaquio Avila</strong></p>
<p><em>TP1</em></p>
<ul>
<li>Coordinación del equipo como Team Leader y revisión de la estructura del informe.</li>
<li>Conducción de las entrevistas E1, D1 y G1 como entrevistador principal.</li>
<li>Entidades, atributos y diagramas lógico y físico del Módulo 1 (estructura académica): planes, cursos, prerrequisitos, ciclos y turnos.</li>
</ul>
<p><em>TF1</em></p>
<ul>
<li>Consultas C-01 a C-05 y procedimientos de reporte y con cursor (C-21 y C-22) en T-SQL.</li>
<li>Disparador T-01 que impide prerrequisitos circulares, investigando el recorrido recursivo con CTE.</li>
<li>Análisis del plan de ejecución de C-04 (P-01): con un índice columnar las lecturas lógicas bajaron de 334 a 49 (−85 %).</li>
<li>Consultas MQL Q-01 a Q-03 sobre la colección <code>sesiones_tutoria</code>.</li>
</ul>
<p><strong>Marco Sebastian Gomez Felix</strong></p>
<p><em>TP1</em></p>
<ul>
<li>Creación del repositorio en GitHub, su estructura en Markdown y la regla de flujo de trabajo <code>dev</code> → <code>main</code>.</li>
<li>Redacción del Capítulo I, el diseño de entrevistas y los requisitos funcionales y no funcionales.</li>
<li>Conducción de la entrevista D2 y registro de notas en E1 y G1.</li>
<li>Entidades, atributos y diagramas del Módulo 2 (docentes, secciones y aulas).</li>
</ul>
<p><em>TF1</em></p>
<ul>
<li>Instalación y configuración de SQL Server 2025 Express y MongoDB 9.0, y automatización de la ejecución de los scripts con PowerShell.</li>
<li>Consultas C-06 a C-10, procedimientos C-23 y C-24, y disparadores T-02 (aforo del aula) y T-03 (bitácora de ampliaciones).</li>
<li>Análisis del plan de ejecución de C-24 (P-02): las lecturas lógicas bajaron de 12 228 a 1 829 (−85 %).</li>
<li>Consultas MQL Q-04 a Q-06 sobre <code>seguimiento_riesgo</code>.</li>
<li>Diagramas físicos en la extensión ERD Editor de VS Code y modelos de documentos en Hackolade.</li>
</ul>
<p><strong>Pablo Antonio Muñoz Bolaños</strong></p>
<p><em>TP1</em></p>
<ul>
<li>Conducción de las entrevistas E2 y G2 y registro de notas en D2.</li>
<li>Entidades, atributos y diagramas del Módulo 3 (estudiantes y matrícula), con las reglas de turnos, créditos y reservas.</li>
</ul>
<p><em>TF1</em></p>
<ul>
<li>Consultas C-11 a C-15, procedimiento de confirmación de matrícula con validación de reglas y procedimientos C-25 y C-26 (liberación de reservas vencidas con cursor).</li>
<li>Disparador histórico T-04 (bitácora de matrículas).</li>
<li>Análisis del plan de ejecución de C-13 (P-03): las lecturas lógicas bajaron de 849 a 50 (−94 %).</li>
<li>Consultas MQL Q-07 a Q-09, incluida la sincronización del indicador de riesgo desde SQL Server con <code>$push</code>, <code>$sort</code> y <code>$slice</code>.</li>
</ul>
<p><strong>Luis Antonio Paucar Ventura</strong></p>
<p><em>TP1</em></p>
<ul>
<li>Registro de notas en las entrevistas E2, D1 y G2.</li>
<li>Entidades, atributos y diagramas del Módulo 4 (evaluación, asistencia y riesgo), con los umbrales de riesgo académico.</li>
</ul>
<p><em>TF1</em></p>
<ul>
<li>Consultas C-16 a C-20 y procedimientos C-27 y C-28 (generación de alertas con cursor).</li>
<li>Disparadores T-05 y T-06 que recalculan el riesgo al registrar notas y asistencia.</li>
<li>Análisis del plan de ejecución de C-17 (P-04): las lecturas lógicas bajaron de 1 280 a 22 (−98 %).</li>
<li>Consultas MQL Q-10 a Q-12 (estadística de riesgo y actualización de tutorías y alertas).</li>
</ul>
</td>
<td valign="top">
<p><em>TP1</em></p>
<p>El desarrollo de RutaAcadémica permitió al equipo aplicar el diseño de bases de datos a un problema que vive cada ciclo: la matrícula por turnos de la UNI. Las entrevistas a estudiantes, docentes y personal de gestión confirmaron los cinco problemas planteados y sirvieron de base para los requisitos, las reglas de negocio y el modelo de 27 entidades. Para diseñarlo, el equipo tuvo que actualizar conceptos de normalización, integridad referencial y control de concurrencia, y comparar tres gestores relacionales con criterios ponderados antes de elegir SQL Server.</p>
<p><em>TF1</em></p>
<p>En el trabajo final el equipo adquirió conocimientos que no dominaba al inicio: el modelado de documentos en MongoDB, la validación con <code>$jsonSchema</code>, los patrones de modelo (documento embebido y subconjunto) y el lenguaje de agregación. También aprendió a escribir procedimientos, cursores y disparadores en T-SQL, y a leer planes de ejecución para proponer índices y medir su efecto en lecturas lógicas, en lugar de suponerlo. Cada decisión se verificó ejecutando los scripts y comparando los resultados reales con lo esperado.</p>
</td>
</tr>
<tr>
<td valign="top"><strong>7.c2.</strong> Reconoce la necesidad del aprendizaje permanente para el desempeño profesional y el desarrollo de proyectos en soluciones de tecnologías de ingeniería de software.</td>
<td valign="top">
<p><strong>Luis Gabriel Eustaquio Avila</strong></p>
<p><em>TP1</em></p>
<ul>
<li>Reconoció que coordinar un equipo exige aprender prácticas de control de versiones y revisión colaborativa.</li>
</ul>
<p><em>TF1</em></p>
<ul>
<li>Identificó como área de crecimiento la arquitectura de software y el diseño de sistemas centrados en datos.</li>
<li>Plan: profundizar en modelado de datos y optimización de consultas, y liderar proyectos que integren bases relacionales y no relacionales.</li>
</ul>
<p><strong>Marco Sebastian Gomez Felix</strong></p>
<p><em>TP1</em></p>
<ul>
<li>Reconoció la necesidad de dominar herramientas de documentación técnica en Markdown y GitHub para trabajar en equipo.</li>
</ul>
<p><em>TF1</em></p>
<ul>
<li>Identificó como área de crecimiento la administración de bases de datos y la automatización de su despliegue y pruebas.</li>
<li>Plan: seguir practicando la instalación, el monitoreo y el ajuste de rendimiento de SQL Server y MongoDB en proyectos propios.</li>
</ul>
<p><strong>Pablo Antonio Muñoz Bolaños</strong></p>
<p><em>TP1</em></p>
<ul>
<li>Reconoció que las reglas de negocio de la matrícula requieren estudiar el control de concurrencia y la integridad transaccional.</li>
</ul>
<p><em>TF1</em></p>
<ul>
<li>Identificó como área de crecimiento el diseño de sistemas transaccionales de alta demanda.</li>
<li>Plan: profundizar en niveles de aislamiento, bloqueos y diseño de algoritmos eficientes sobre grandes volúmenes de datos.</li>
</ul>
<p><strong>Luis Antonio Paucar Ventura</strong></p>
<p><em>TP1</em></p>
<ul>
<li>Reconoció que detectar el riesgo académico requiere conocimientos de análisis de datos además del modelado.</li>
</ul>
<p><em>TF1</em></p>
<ul>
<li>Identificó como áreas de crecimiento el análisis de datos y la inteligencia artificial aplicada a la predicción del riesgo académico.</li>
<li>Plan: aprender técnicas de análisis y modelos predictivos que usen los datos de notas y asistencia que hoy registra RutaAcadémica.</li>
</ul>
</td>
<td valign="top">
<p><em>TP1</em></p>
<p>El proyecto mostró al equipo que el aprendizaje continuo es necesario para resolver problemas reales: varios conceptos del diseño relacional tuvieron que investigarse y practicarse durante el propio proyecto. El trabajo colaborativo en un repositorio también exigió aprender herramientas y prácticas que no forman parte del contenido del curso.</p>
<p><em>TF1</em></p>
<p>La combinación de SQL Server y MongoDB hizo evidente que ningún gestor resuelve todos los casos y que el profesional debe actualizarse para elegir la tecnología adecuada a cada necesidad. Las versiones de las herramientas cambiaron durante el ciclo (SQL Server 2025, MongoDB 9.0), lo que obligó a consultar la documentación oficial en lugar de depender de lo aprendido antes. A partir de esta experiencia, cada integrante identificó un área en la que quiere seguir formándose y un plan concreto para hacerlo.</p>
</td>
</tr>
</tbody>
</table>

---

[⬅️ Anterior](./registro-versiones.md) | [🏠 Home](../README.md) | [Siguiente ➡️](../1/1.md)
