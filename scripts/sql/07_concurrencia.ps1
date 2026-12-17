# Prueba de concurrencia real: dos sesiones de sqlcmd en paralelo por escenario.
# Uso (desde scripts/sql, después de ejecutar 00 a 06): .\07_concurrencia.ps1 [-Instancia ".\SQLEXPRESS"] [-Salida <archivo>]
# Solo se puede ejecutar una vez por carga de la base: después la reserva de prueba ya está confirmada.
param([string]$Instancia = ".\SQLEXPRESS", [string]$Salida = "salidas\07_concurrencia.txt")
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$base = @("-S", $Instancia, "-E", "-C", "-I", "-b", "-f", "i:65001,o:65001", "-W", "-s", "|")
$salida = $Salida

"@@PREPARAR" | Out-File -Encoding utf8 $salida
& sqlcmd @base -i "07_concurrencia_preparar.sql" | Out-File -Encoding utf8 -Append $salida

foreach ($esc in "CONFIRMAR", "RESERVAR") {
    $trabajos = foreach ($rol in "A", "B") {
        Start-Job -ArgumentList $base, $esc, $rol, $PSScriptRoot -ScriptBlock {
            param($base, $esc, $rol, $dir)
            Set-Location $dir
            & sqlcmd @base -v "ESCENARIO=$esc" "ROL=$rol" -i "07_concurrencia_sesion.sql" 2>&1
        }
    }
    $res = $trabajos | Wait-Job | Receive-Job
    $trabajos | Remove-Job
    "@@$esc" | Out-File -Encoding utf8 -Append $salida
    $res | Out-File -Encoding utf8 -Append $salida
}

"@@VERIFICAR" | Out-File -Encoding utf8 -Append $salida
& sqlcmd @base -i "07_concurrencia_verificar.sql" | Out-File -Encoding utf8 -Append $salida
Get-Content $salida
