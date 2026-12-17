# ============================================================
# RutaAcademica — Inventario de objetos (RutaAcademica_06_InventarioObjetos.xlsx)
# Lee del catálogo de SQL Server (inventario_objetos.sql) y de MongoDB los objetos
# realmente creados, comprueba que cada nombre aparece en su script de origen y arma
# el libro con Excel: tabla de datos, tablas dinámicas nativas, resumen y guía.
# Uso (desde la raíz del repositorio, después de scripts/sql/ejecutar_todo.ps1 y
# scripts/mongo/ejecutar_todo.ps1):
#   powershell -File entregables\generador\inventario_xlsx.ps1 -Salida <ruta .xlsx>
# ============================================================
param(
    [string]$Salida = "$PSScriptRoot\..\RutaAcademica\RutaAcademica_06_InventarioObjetos.xlsx",
    [string]$Instancia = ".\SQLEXPRESS"
)
$ErrorActionPreference = "Stop"
$raiz = (Resolve-Path "$PSScriptRoot\..\..").Path
$Salida = [IO.Path]::GetFullPath($Salida)

# ---------- 1. Objetos de SQL Server ----------
$tmp = [IO.Path]::Combine($env:TEMP, "inventario_ruta.tsv")
& sqlcmd -S $Instancia -E -C -I -b -f 65001 -W -h -1 -s "`t" -u -i "$PSScriptRoot\inventario_objetos.sql" -o $tmp
if ($LASTEXITCODE -ne 0) { throw "sqlcmd terminó con código $LASTEXITCODE" }
$lineas = [IO.File]::ReadAllLines($tmp, [Text.Encoding]::Unicode) | Where-Object { $_ -and $_ -notlike "Changed database*" }
Remove-Item $tmp

$modulos = [ordered]@{
    "Módulo 1 - Estructura académica"                    = @{ resp = "Eustaquio"; sec = "3.2.1"; m = 1; tablas = "facultad plan_estudio curso plan_curso prerrequisito ciclo_academico turno_matricula" }
    "Módulo 2 - Docentes, secciones y aulas"             = @{ resp = "Gomez";     sec = "3.2.2"; m = 2; tablas = "docente aula seccion horario_seccion demanda_insatisfecha ampliacion_vacantes" }
    "Módulo 3 - Estudiantes y matrícula"                 = @{ resp = "Muñoz";     sec = "3.2.3"; m = 3; tablas = "estudiante reserva_vacante matricula" }
    "Módulo 4 - Evaluación, asistencia y riesgo"         = @{ resp = "Paucar";    sec = "3.2.4"; m = 4; tablas = "evaluacion calificacion sesion_clase asistencia indicador_riesgo alerta_riesgo asignacion_tutor sesion_tutoria" }
    "Transversal - Seguridad, configuración y auditoría" = @{ resp = "Equipo";    sec = "3.2.5"; m = 5; tablas = "usuario parametro_sistema auditoria" }
}
$moduloDeTabla = @{}
foreach ($k in $modulos.Keys) { foreach ($t in $modulos[$k].tablas.Split(" ")) { $moduloDeTabla[$t] = $k } }
$nombreModulo = @{}; foreach ($k in $modulos.Keys) { $nombreModulo[$modulos[$k].m] = $k }

# Objetos de 03_objetos.sql y 06_planes_ejecucion.sql: módulo según la sección del informe que los documenta
$seccionDe = @{}
foreach ($n in 1..4) {
    $md = [IO.File]::ReadAllText("$raiz\4\4.4\4.4.1\4.4.1.$n\4.4.1.$n.md")
    foreach ($m in [regex]::Matches($md, "CREATE (?:OR ALTER (?:PROCEDURE|FUNCTION|TRIGGER|VIEW)|(?:UNIQUE )?NONCLUSTERED (?:COLUMNSTORE )?INDEX) (\w+)")) {
        $seccionDe[$m.Groups[1].Value] = $n
    }
}

# Texto de cada script de origen, para comprobar que el nombre está escrito tal cual
$scripts = @{}
foreach ($s in "01_ddl.sql", "03_objetos.sql", "06_planes_ejecucion.sql") { $scripts[$s] = [IO.File]::ReadAllText("$raiz\scripts\sql\$s") }
$scripts["01_colecciones.js"] = [IO.File]::ReadAllText("$raiz\scripts\mongo\01_colecciones.js")

$ordenTipo = @{ "Tabla" = 1; "Columna" = 2; "Clave primaria" = 3; "Clave foránea" = 4; "Restricción UNIQUE" = 5; "Restricción CHECK" = 6
    "Restricción DEFAULT" = 7; "Índice" = 8; "Vista" = 9; "Función escalar" = 10; "Procedimiento almacenado" = 11; "Disparador" = 12
    "Colección MongoDB" = 13; 'Validador $jsonSchema' = 14; "Índice MongoDB" = 15 }

$filas = New-Object System.Collections.Generic.List[object]
foreach ($l in $lineas) {
    $c = $l.Split("`t")
    $tipo = $c[1]; $nombre = $c[2]; $tabla = $c[3]; $origen = $c[10]
    if ($origen -eq "01_ddl.sql") {
        $mod = $moduloDeTabla[$tabla]
        $ref = "$($modulos[$mod].sec) y 4.3.1"
    } else {
        $n = $seccionDe[$nombre]
        if (-not $n) { throw "Sin sección del informe para $nombre" }
        $mod = $nombreModulo[$n]
        $ref = "4.4.1.$n"
    }
    $filas.Add([pscustomobject]@{
        Modulo = $mod; Responsable = $modulos[$mod].resp; Tipo = $tipo; Nombre = $nombre; Tabla = $tabla
        Columnas = $c[4]; TipoDato = $c[5]; Nulo = $c[6]; TablaRef = $c[7]; ColRef = $c[8]; Definicion = $c[9]
        Origen = $origen; Creado = $c[11]; Referencia = $ref; Motor = "SQL Server 2025"
        EnScript = $(if ($scripts[$origen] -match "\b$([regex]::Escape($nombre))\b") { "Sí" } else { "No" })
        Orden = ("{0}|{1}|{2:D2}|{3}" -f $modulos[$mod].m, $(if ($tabla) { $tabla } else { "~" }), $ordenTipo[$tipo], $nombre)
    })
}

# ---------- 2. Colecciones e índices de MongoDB ----------
$js = 'db.getCollectionInfos().forEach(c=>{const s=c.options.validator.$jsonSchema;print(["COL",c.name,s.required.join(", "),Object.keys(s.properties).length,c.options.validationLevel,c.options.validationAction].join("\t"));db.getCollection(c.name).getIndexes().forEach(i=>print(["IDX",c.name,i.name,Object.keys(i.key).join(", "),i.unique?"unique":""].join("\t")))})'
# PowerShell 5.1 quita las comillas dobles de los argumentos: el código va en un archivo
$jsArchivo = [IO.Path]::Combine($env:TEMP, "inventario_mongo.js")
[IO.File]::WriteAllText($jsArchivo, $js)
$mongo = & mongosh --quiet ruta_academica --file $jsArchivo
Remove-Item $jsArchivo
if ($LASTEXITCODE -ne 0) { throw "mongosh terminó con código $LASTEXITCODE" }
$modMongo = "Base no relacional - MongoDB"
$fechaMongo = (Get-Item "$raiz\scripts\mongo\salidas\01_colecciones.txt").LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")
foreach ($l in $mongo) {
    $c = $l.Split("`t")
    if ($c[0] -eq "COL") {
        $filas.Add([pscustomobject]@{ Modulo = $modMongo; Responsable = "Equipo"; Tipo = "Colección MongoDB"; Nombre = $c[1]; Tabla = $c[1]
            Columnas = ""; TipoDato = "Documento"; Nulo = "No aplica"; TablaRef = ""; ColRef = ""; Definicion = "$($c[3]) campos de primer nivel en el esquema"
            Origen = "01_colecciones.js"; Creado = $fechaMongo; Referencia = "3.4 y 4.3.2"; Motor = "MongoDB 9.0"
            EnScript = $(if ($scripts["01_colecciones.js"] -match "\b$($c[1])\b") { "Sí" } else { "No" }); Orden = "6|$($c[1])|13|$($c[1])" })
        $filas.Add([pscustomobject]@{ Modulo = $modMongo; Responsable = "Equipo"; Tipo = "Validador `$jsonSchema"; Nombre = "validador_$($c[1])"; Tabla = $c[1]
            Columnas = $c[2]; TipoDato = ""; Nulo = "No aplica"; TablaRef = ""; ColRef = ""; Definicion = "Campos obligatorios; validationLevel $($c[4]), validationAction $($c[5])"
            Origen = "01_colecciones.js"; Creado = $fechaMongo; Referencia = "3.4.2 y 4.3.2"; Motor = "MongoDB 9.0"
            EnScript = $(if ($scripts["01_colecciones.js"] -match "jsonSchema") { "Sí" } else { "No" }); Orden = "6|$($c[1])|14|v" })
    } elseif ($c[0] -eq "IDX") {
        $esId = $c[2] -eq "_id_"
        $filas.Add([pscustomobject]@{ Modulo = $modMongo; Responsable = "Equipo"; Tipo = "Índice MongoDB"; Nombre = $c[2]; Tabla = $c[1]
            Columnas = $c[3]; TipoDato = ""; Nulo = "No aplica"; TablaRef = ""; ColRef = ""
            Definicion = $(if ($esId) { "Índice por defecto de _id (lo crea MongoDB)" } elseif ($c[4]) { "Índice único" } else { "Índice simple" })
            Origen = $(if ($esId) { "MongoDB (automático)" } else { "01_colecciones.js" }); Creado = $fechaMongo; Referencia = "4.3.2"; Motor = "MongoDB 9.0"
            EnScript = $(if ($esId) { "No aplica" } elseif ($scripts["01_colecciones.js"] -match "\b$($c[2])\b") { "Sí" } else { "No" }); Orden = "6|$($c[1])|15|$($c[2])" })
    }
}

$filas = @($filas | Sort-Object Orden)
$sinScript = @($filas | Where-Object { $_.EnScript -eq "No" })
if ($sinScript.Count) { throw "Objetos cuyo nombre no aparece en su script: $(($sinScript | ForEach-Object Nombre) -join ', ')" }
"Objetos inventariados: $($filas.Count)"

# ---------- 3. Libro de Excel ----------
$encabezados = "ID", "Módulo", "Responsable", "Motor", "Tipo de objeto", "Nombre del objeto", "Tabla o colección", "Columna(s)",
    "Tipo de dato", "Permite NULL", "Tabla referenciada", "Columna(s) referenciada(s)", "Definición / restricción",
    "Script de origen", "Nombre igual al script", "Estado", "Creado en el SGBD", "Referencia en el informe"
$n = $filas.Count; $m = $encabezados.Count
$datos = New-Object 'object[,]' ($n + 1), $m
for ($j = 0; $j -lt $m; $j++) { $datos[0, $j] = $encabezados[$j] }
for ($i = 0; $i -lt $n; $i++) {
    $f = $filas[$i]
    $v = @(($i + 1), $f.Modulo, $f.Responsable, $f.Motor, $f.Tipo, $f.Nombre, $f.Tabla, $f.Columnas, $f.TipoDato, $f.Nulo,
        $f.TablaRef, $f.ColRef, $f.Definicion, $f.Origen, $f.EnScript, "Creado y verificado", [datetime]::ParseExact($f.Creado, "yyyy-MM-dd HH:mm:ss", $null), $f.Referencia)
    for ($j = 0; $j -lt $m; $j++) { $datos[($i + 1), $j] = $v[$j] }
}

$xl = New-Object -ComObject Excel.Application
$xl.Visible = $false; $xl.DisplayAlerts = $false
try {
    $wb = $xl.Workbooks.Add()
    while ($wb.Worksheets.Count -lt 4) { $wb.Worksheets.Add([Type]::Missing, $wb.Worksheets.Item($wb.Worksheets.Count)) | Out-Null }
    $wsRes = $wb.Worksheets.Item(1); $wsRes.Name = "Resumen"
    $wsInv = $wb.Worksheets.Item(2); $wsInv.Name = "Inventario"
    $wsDin = $wb.Worksheets.Item(3); $wsDin.Name = "Tabla dinámica"
    $wsGuia = $wb.Worksheets.Item(4); $wsGuia.Name = "Guía"
    $azul = 0x5E3A1F   # BGR de 1F3A5E
    $fecha = Get-Date -Format "dd/MM/yyyy HH:mm"

    # --- Inventario ---
    $wsInv.Cells.Item(1, 1).Value2 = "Inventario de objetos de base de datos - RutaAcademica"
    $wsInv.Cells.Item(1, 1).Font.Size = 14; $wsInv.Cells.Item(1, 1).Font.Bold = $true
    $wsInv.Cells.Item(2, 1).Value2 = "Fuente: catálogo de SQL Server (sys.objects, sys.columns, sys.foreign_keys, sys.indexes) y de MongoDB (getCollectionInfos, getIndexes), leído el $fecha después de ejecutar scripts/sql/ejecutar_todo.ps1 y scripts/mongo/ejecutar_todo.ps1. Los nombres se comprobaron contra el texto de cada script de origen."
    $wsInv.Cells.Item(3, 1).Value2 = "Estado «Creado y verificado»: el objeto existe en el SGBD con ese nombre. Las salidas de la ejecución están en scripts/sql/salidas/ (01_ddl.txt a 08_verificacion_catalogo.txt)."
    $rango = $wsInv.Range($wsInv.Cells.Item(5, 1), $wsInv.Cells.Item(5 + $n, $m))
    $rango.Value2 = $datos
    $lo = $wsInv.ListObjects.Add(1, $rango, $null, 1)
    $lo.Name = "InventarioObjetos"; $lo.TableStyle = "TableStyleMedium2"
    $wsInv.Range($wsInv.Cells.Item(6, 17), $wsInv.Cells.Item(5 + $n, 17)).NumberFormat = "dd/mm/yyyy hh:mm:ss"
    $anchos = 6, 34, 12, 15, 22, 36, 22, 28, 15, 11, 20, 26, 60, 22, 12, 18, 19, 16
    for ($j = 0; $j -lt $m; $j++) { $wsInv.Columns.Item($j + 1).ColumnWidth = $anchos[$j] }
    $wsInv.Range("A5").EntireRow.WrapText = $true
    $wsInv.Activate(); $xl.ActiveWindow.SplitRow = 5; $xl.ActiveWindow.SplitColumn = 0; $xl.ActiveWindow.FreezePanes = $true

    # --- Tablas dinámicas nativas ---
    $wsDin.Cells.Item(1, 1).Value2 = "Tablas dinámicas del inventario"
    $wsDin.Cells.Item(1, 1).Font.Size = 14; $wsDin.Cells.Item(1, 1).Font.Bold = $true
    $wsDin.Cells.Item(2, 1).Value2 = "Tablas dinámicas nativas de Excel sobre la tabla InventarioObjetos. Si cambia el inventario: Datos > Actualizar todo. Use los filtros de Responsable, Motor y Script de origen."
    $cache = $wb.PivotCaches().Create(1, "InventarioObjetos", 6)
    $pt = $cache.CreatePivotTable("'Tabla dinámica'!R7C1", "DinamicaModuloTipo", $true, 6)
    $pt.PivotFields("Responsable").Orientation = 3
    $pt.PivotFields("Motor").Orientation = 3
    $pt.PivotFields("Script de origen").Orientation = 3
    $pt.PivotFields("Módulo").Orientation = 1
    $pt.PivotFields("Tipo de objeto").Orientation = 2
    $df = $pt.AddDataField($pt.PivotFields("ID"), "Cantidad de objetos", -4112)
    $pt.RowAxisLayout(1)    # tabular
    $pt.TableStyle2 = "PivotStyleMedium2"
    $pt.GrandTotalName = "Total general"
    $pt.PivotCache().Refresh() | Out-Null
    $fila2 = $pt.TableRange2.Row + $pt.TableRange2.Rows.Count + 3
    $wsDin.Cells.Item($fila2 - 1, 1).Value2 = "Objetos por script de origen y estado"
    $wsDin.Cells.Item($fila2 - 1, 1).Font.Bold = $true
    $pt2 = $wb.PivotCaches().Create(1, "InventarioObjetos", 6).CreatePivotTable("'Tabla dinámica'!R$($fila2 + 1)C1", "DinamicaScriptEstado", $true, 6)
    $pt2.PivotFields("Script de origen").Orientation = 1
    $pt2.PivotFields("Tipo de objeto").Orientation = 1
    $pt2.PivotFields("Estado").Orientation = 2
    $pt2.AddDataField($pt2.PivotFields("ID"), "Cantidad de objetos", -4112) | Out-Null
    $pt2.RowAxisLayout(1)
    $pt2.TableStyle2 = "PivotStyleLight16"
    $pt2.GrandTotalName = "Total general"
    $wsDin.Columns.Item(1).ColumnWidth = 48
    $wsDin.Columns.Item(2).ColumnWidth = 26

    # --- Resumen (fórmulas sobre la tabla) ---
    $wsRes.Cells.Item(1, 1).Value2 = "Inventario de base de datos - RutaAcademica"
    $wsRes.Cells.Item(1, 1).Font.Size = 16; $wsRes.Cells.Item(1, 1).Font.Bold = $true
    $wsRes.Cells.Item(2, 1).Value2 = "Proyecto AcadémicaTech | SQL Server 2025 Express (17.0.1000.7) y MongoDB 9.0 | TF1 | Generado el $fecha"
    $wsRes.Cells.Item(4, 1).Value2 = "Indicador"; $wsRes.Cells.Item(4, 2).Value2 = "Cantidad"; $wsRes.Cells.Item(4, 3).Value2 = "Origen"
    $kpis = @(
        @("Tablas", "Tabla", "01_ddl.sql"), @("Columnas", "Columna", "01_ddl.sql"), @("Claves primarias", "Clave primaria", "01_ddl.sql"),
        @("Claves foráneas (4 compuestas por sección)", "Clave foránea", "01_ddl.sql"), @("Restricciones UNIQUE", "Restricción UNIQUE", "01_ddl.sql"),
        @("Restricciones CHECK", "Restricción CHECK", "01_ddl.sql"), @("Restricciones DEFAULT", "Restricción DEFAULT", "01_ddl.sql"),
        @("Índices adicionales", "Índice", "01_ddl.sql y 06_planes_ejecucion.sql"), @("Vistas", "Vista", "03_objetos.sql"),
        @("Funciones", "Función escalar", "03_objetos.sql"), @("Procedimientos almacenados", "Procedimiento almacenado", "03_objetos.sql"),
        @("Disparadores", "Disparador", "03_objetos.sql"), @("Colecciones MongoDB", "Colección MongoDB", "01_colecciones.js"),
        @("Índices MongoDB", "Índice MongoDB", "01_colecciones.js"))
    $r = 5
    foreach ($k in $kpis) {
        $wsRes.Cells.Item($r, 1).Value2 = $k[0]
        $wsRes.Cells.Item($r, 2).Formula = "=COUNTIFS(InventarioObjetos[Tipo de objeto],""$($k[1])"")"
        $wsRes.Cells.Item($r, 3).Value2 = $k[2]
        $r++
    }
    $wsRes.Cells.Item($r, 1).Value2 = "Total de objetos"; $wsRes.Cells.Item($r, 1).Font.Bold = $true
    $wsRes.Cells.Item($r, 2).Formula = "=ROWS(InventarioObjetos[ID])"; $wsRes.Cells.Item($r, 2).Font.Bold = $true
    $wsRes.Cells.Item($r + 1, 1).Value2 = "Objetos cuyo nombre no coincide con su script"
    $wsRes.Cells.Item($r + 1, 2).Formula = "=COUNTIFS(InventarioObjetos[Nombre igual al script],""No"")"
    $finKpi = $r + 1
    $hdr = $wsRes.Range("A4:C4"); $hdr.Font.Bold = $true; $hdr.Font.Color = 0xFFFFFF; $hdr.Interior.Color = $azul

    $r = $finKpi + 3
    $wsRes.Cells.Item($r, 1).Value2 = "Objetos por módulo"; $wsRes.Cells.Item($r, 1).Font.Bold = $true; $wsRes.Cells.Item($r, 1).Font.Size = 12
    $r++
    $wsRes.Cells.Item($r, 1).Value2 = "Módulo"; $wsRes.Cells.Item($r, 2).Value2 = "Responsable"; $wsRes.Cells.Item($r, 3).Value2 = "Total de objetos"
    $h2 = $wsRes.Range($wsRes.Cells.Item($r, 1), $wsRes.Cells.Item($r, 3)); $h2.Font.Bold = $true; $h2.Font.Color = 0xFFFFFF; $h2.Interior.Color = $azul
    $r++
    foreach ($k in @($modulos.Keys) + $modMongo) {
        $wsRes.Cells.Item($r, 1).Value2 = $k
        $wsRes.Cells.Item($r, 2).Value2 = $(if ($modulos.Contains($k)) { $modulos[$k].resp } else { "Equipo" })
        $wsRes.Cells.Item($r, 3).Formula = "=COUNTIFS(InventarioObjetos[Módulo],A$r)"
        $r++
    }
    $r += 2
    $wsRes.Cells.Item($r, 1).Value2 = "Estado"; $wsRes.Cells.Item($r, 2).Value2 = "Descripción"
    $h3 = $wsRes.Range($wsRes.Cells.Item($r, 1), $wsRes.Cells.Item($r, 2)); $h3.Font.Bold = $true; $h3.Font.Color = 0xFFFFFF; $h3.Interior.Color = $azul
    $wsRes.Cells.Item($r + 1, 1).Value2 = "Creado y verificado"
    $wsRes.Cells.Item($r + 1, 2).Value2 = "El objeto existe en el SGBD (leído del catálogo tras ejecutar los scripts) y su nombre está escrito igual en el script de origen."
    $wsRes.Columns.Item(1).ColumnWidth = 50; $wsRes.Columns.Item(2).ColumnWidth = 16; $wsRes.Columns.Item(3).ColumnWidth = 36
    $wsRes.Range("B5:B$finKpi").HorizontalAlignment = -4152

    # --- Guía ---
    $guia = @(
        @("Paso", "Acción"),
        @("1", "Ejecute scripts/sql/ejecutar_todo.ps1 y scripts/mongo/ejecutar_todo.ps1 para crear y cargar ambas bases."),
        @("2", "Ejecute entregables/generador/inventario_xlsx.ps1: lee el catálogo y vuelve a generar este libro."),
        @("3", "Revise la hoja Inventario con los filtros de la tabla (por módulo, tipo de objeto o script de origen)."),
        @("4", "La hoja Tabla dinámica resume los objetos por módulo y tipo, y por script de origen; use sus filtros de Responsable, Motor y Script."),
        @("5", "El Resumen se calcula con fórmulas sobre la tabla InventarioObjetos; «Objetos cuyo nombre no coincide con su script» debe ser 0."),
        @("6", "La evidencia de la ejecución está en scripts/sql/salidas/ (08_verificacion_catalogo.txt) y en RutaAcademica_07_Evidencias.docx."))
    for ($i = 0; $i -lt $guia.Count; $i++) { $wsGuia.Cells.Item($i + 1, 1).Value2 = $guia[$i][0]; $wsGuia.Cells.Item($i + 1, 2).Value2 = $guia[$i][1] }
    $h4 = $wsGuia.Range("A1:B1"); $h4.Font.Bold = $true; $h4.Font.Color = 0xFFFFFF; $h4.Interior.Color = $azul
    $wsGuia.Columns.Item(1).ColumnWidth = 8; $wsGuia.Columns.Item(2).ColumnWidth = 120

    $wb.RefreshAll()
    $wsRes.Activate(); $wsRes.Range("A1").Select() | Out-Null
    if (Test-Path $Salida) { Remove-Item $Salida }
    $wb.SaveAs($Salida, 51)
    "Pivots: $($wsDin.PivotTables().Count)  Total: $($wsRes.Cells.Item($finKpi - 1, 2).Text)  No coincide: $($wsRes.Cells.Item($finKpi, 2).Text)"
    $wb.Close($false)
} finally {
    $xl.Quit()
    [Runtime.InteropServices.Marshal]::ReleaseComObject($xl) | Out-Null
}
"Generado: $Salida"
