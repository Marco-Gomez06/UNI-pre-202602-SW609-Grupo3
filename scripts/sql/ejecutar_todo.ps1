# Ejecuta todos los scripts de RutaAcademica en orden y guarda la salida de cada uno en salidas\.
# Uso (desde la carpeta scripts/sql):  .\ejecutar_todo.ps1 [-Instancia ".\SQLEXPRESS"]
# Para preparar una demostración en vivo de la concurrencia:
#   .\ejecutar_todo.ps1 -Carpeta salidas_demo -SinConcurrencia   (carga la base sin ejecutar 07 ni 08)
#   .\07_concurrencia.ps1 -Salida salidas_demo\07_concurrencia.txt
param([string]$Instancia = ".\SQLEXPRESS", [string]$Carpeta = "salidas", [switch]$SinConcurrencia)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
New-Item -ItemType Directory -Force $Carpeta | Out-Null

# -I: QUOTED_IDENTIFIER ON (requerido por el índice filtrado)
# -f: los scripts y las salidas están en UTF-8
# -b: detiene el script ante el primer error y devuelve un código distinto de cero
$base = @("-S", $Instancia, "-E", "-C", "-I", "-b", "-f", "i:65001,o:65001", "-W", "-s", "|")

$scripts = "00_reset", "01_ddl", "02_dml", "02b_dml_complementario", "03_objetos",
           "04_consultas_y_pruebas", "05_volumen", "06_planes_ejecucion"
foreach ($f in $scripts) {
    Write-Host "Ejecutando $f.sql -> $Carpeta\$f.txt"
    $inicio = Get-Date
    $salida = & sqlcmd @base -i "$f.sql" 2>&1
    $codigo = $LASTEXITCODE
    $fin = Get-Date
    @("-- Script: $f.sql", "-- Instancia: $Instancia",
      "-- Inicio: $($inicio.ToString('dd/MM/yyyy HH:mm:ss'))  Fin: $($fin.ToString('dd/MM/yyyy HH:mm:ss'))",
      "-- Código de salida de sqlcmd: $codigo (0 = sin errores)", "") + $salida |
        Out-File -Encoding utf8 "$Carpeta\$f.txt"
    if ($codigo -ne 0) { throw "Falló $f.sql (ver $Carpeta\$f.txt)" }
}

if ($SinConcurrencia) { Write-Host "Base lista; falta ejecutar .\07_concurrencia.ps1 -Salida $Carpeta\07_concurrencia.txt"; return }

Write-Host "Prueba de concurrencia -> $Carpeta\07_concurrencia.txt"
& .\07_concurrencia.ps1 -Instancia $Instancia -Salida "$Carpeta\07_concurrencia.txt" | Out-Null

Write-Host "Verificación del catálogo -> $Carpeta\08_verificacion_catalogo.txt"
& sqlcmd @base -i "08_verificacion_catalogo.sql" | Out-File -Encoding utf8 "$Carpeta\08_verificacion_catalogo.txt"
if ($LASTEXITCODE -ne 0) { throw "Falló 08_verificacion_catalogo.sql" }
Write-Host "Listo."
