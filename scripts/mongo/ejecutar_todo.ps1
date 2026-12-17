# Crea la base MongoDB de RutaAcademica, carga los datos proyectados desde
# SQL Server y ejecuta las consultas y pruebas, guardando las salidas.
# Requisitos: SQL Server con la base RutaAcademica cargada (scripts/sql),
# MongoDB en localhost:27017, mongosh y Node.js.
# Uso (desde la carpeta scripts/mongo):  .\ejecutar_todo.ps1 [-Instancia ".\SQLEXPRESS"]
param([string]$Instancia = ".\SQLEXPRESS")

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
New-Item -ItemType Directory -Force salidas | Out-Null

$mongosh = (Get-Command mongosh -ErrorAction SilentlyContinue).Source
if (-not $mongosh) { $mongosh = "$env:LOCALAPPDATA\Programs\mongosh\mongosh.exe" }

Write-Host "Generando 02_datos.js desde SQL Server"
node generar_datos.js $Instancia
if ($LASTEXITCODE -ne 0) { throw "Falló generar_datos.js" }

foreach ($f in "00_reset", "01_colecciones", "02_datos") {
    Write-Host "Ejecutando $f.js"
    & $mongosh --quiet --file "$f.js" | Out-File -Encoding utf8 "salidas\$f.txt"
    if ($LASTEXITCODE -ne 0) { throw "Falló $f.js" }
}

# Las consultas se ejecutan bloque por bloque con --eval, que muestra el
# resultado de la última expresión de cada bloque.
# Las pruebas de validación van primero: ninguna modifica datos y así se
# aplican sobre los documentos tal como se cargaron.
foreach ($f in "04_pruebas_validacion", "03_consultas") {
    Write-Host "Ejecutando $f.js -> salidas\$f.txt"
    $texto = Get-Content -Raw -Encoding UTF8 "$f.js"
    $bloques = [regex]::Split($texto, "(?m)^// @@") | Select-Object -Skip 1
    $salida = foreach ($b in $bloques) {
        $id = ($b -split "`n")[0].Trim()
        "@@$id"
        # Windows PowerShell 5.1 quita las comillas dobles al pasar argumentos a
        # programas externos: se escapan para que lleguen intactas a mongosh.
        & $mongosh ruta_academica --quiet --eval ("// " + $b).Replace([char]34 + "", "\" + [char]34)
        if ($LASTEXITCODE -ne 0) { throw "Falló el bloque $id de $f.js" }
    }
    $salida | Out-File -Encoding utf8 "salidas\$f.txt"
}
Write-Host "Listo."
