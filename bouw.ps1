# bouw.ps1 — Windows-versie van bouw.sh: bouwt FIRETEAM helemaal opnieuw en maakt fireteam.d64 (Nederlands)
# en fireteam_en.d64 (Engels).
#   .\bouw.ps1          graphics, kaarten, muziek, spel en intro in beide talen, twee diskettes
#   .\bouw.ps1 test     daarnaast game\build\test.prg: het spel met de testspeler (-define AUTOTEST)
#   .\bouw.ps1 test -Start 4   testspeler die bij missie 5 begint (KickAss :start=N, missie N+1)
# Het introplaatje (FLUX) wordt niet opnieuw gemaakt: dat doet intro.py één keer (zie LEESMIJ.md).
# Nodig: Python 3 met Pillow, Java, Kick Assembler en c1541 van VICE. Waar ze staan:
#   $env:KICKASS_JAR = 'C:\pad\naar\KickAss.jar'   anders: PATH-map, C:\Development\C64\kick, C:\C64\kick
#   $env:C1541       = 'C:\pad\naar\c1541.exe'     anders: PATH, C:\Development\C64\vice*\bin
#   $env:C64_SKILL   = 'C:\pad\naar\map'           map met muziek.py; zonder blijven game\muziek.asm en
#                                                  intro\muziek.asm uit de repo staan
#   $env:PYTHON_EXE, $env:JAVA_EXE                 als python of java niet in het PATH staan
# Draai je dit vanuit Verkenner of krijg je "running scripts is disabled": powershell -ExecutionPolicy Bypass -File bouw.ps1
param(
    [string]$Modus = '',
    [int]$Start = -1
)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

function Fout($tekst) { Write-Host "[bouw] FOUT: $tekst" -ForegroundColor Red; exit 1 }
function Melding($tekst) { Write-Host "[bouw] $tekst" }

function Zoek-Bestand([string]$envWaarde, [string]$naam, [string[]]$kandidaten) {
    if ($envWaarde) {
        if (Test-Path -LiteralPath $envWaarde -PathType Leaf) { return (Resolve-Path -LiteralPath $envWaarde).Path }
        Fout "$naam niet gevonden op $envWaarde"
    }
    $cmd = Get-Command $naam -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd -and $cmd.Source) { return $cmd.Source }
    foreach ($patroon in $kandidaten) {
        $hit = Get-ChildItem -Path $patroon -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1
        if ($hit) { return $hit.FullName }
    }
    return $null
}

$env:PYTHONUTF8 = '1'   # tools\*.py schrijven UTF-8 (anders cp1252 op Windows: de — in de kopregels gaat stuk)
$PY = if ($env:PYTHON_EXE) { $env:PYTHON_EXE } else { 'python' }
$JAVA = if ($env:JAVA_EXE) { $env:JAVA_EXE } else { 'java' }
if (-not (Get-Command $PY -ErrorAction SilentlyContinue)) { Fout "Python niet gevonden (zet `$env:PYTHON_EXE)" }
if (-not (Get-Command $JAVA -ErrorAction SilentlyContinue)) { Fout "Java niet gevonden (zet `$env:JAVA_EXE)" }
$JAR = Zoek-Bestand $env:KICKASS_JAR 'KickAss.jar' @('C:\Development\C64\kick\KickAss.jar', 'C:\C64\kick\KickAss.jar', "$env:USERPROFILE\KickAssembler\KickAss.jar")
if (-not $JAR) { Fout "KickAss.jar niet gevonden: zet `$env:KICKASS_JAR = 'C:\pad\naar\KickAss.jar'" }
$C1541 = Zoek-Bestand $env:C1541 'c1541.exe' @('C:\Development\C64\vice-*\bin\c1541.exe', 'C:\Development\C64\vice\bin\c1541.exe', 'C:\C64\vice*\bin\c1541.exe', 'C:\Program Files\GTK3VICE*\bin\c1541.exe')
if (-not $C1541) { Fout "c1541 (VICE) niet gevonden: zet `$env:C1541 = 'C:\pad\naar\c1541.exe'" }
Melding "kickass: $JAR"
Melding "c1541:   $C1541"

function Draai([string]$exe, [string[]]$argumenten) {
    & $exe @argumenten
    if ($LASTEXITCODE -ne 0) { Fout "$exe $($argumenten -join ' ') gaf foutcode $LASTEXITCODE" }
}

# Assembleert $bron in de huidige map naar build\<naam>.prg (zoals game/build.sh: -vicesymbols -showmem).
function Assembleer([string]$bron, [string[]]$extra) {
    $naam = [IO.Path]::GetFileNameWithoutExtension($bron)
    New-Item -ItemType Directory -Force build | Out-Null
    $log = "build\kickass.log"
    $argumenten = @('-jar', $JAR, '-vicesymbols', '-showmem', '-o', "build\$naam.prg", $bron) + $extra
    $vorige = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    & $JAVA @argumenten *> $log
    $rc = $LASTEXITCODE
    $ErrorActionPreference = $vorige
    Get-Content $log | Where-Object { $_ -notmatch '^//-+$|^//\s+Kick Assembler|^//\s*$' }
    if ($rc -ne 0) { Fout "assembleren van $bron $($extra -join ' ') mislukt (zie $(Get-Location)\$log)" }
    Melding "OK: $(Get-Location | Split-Path -Leaf)\build\$naam.prg"
}

# --- graphics, kaarten, helikopterscène, muziek ---
foreach ($t in 'gfx', 'logo', 'maps', 'heli', 'mars') { Draai $PY @("tools\$t.py") }
$S = if ($env:C64_SKILL) { $env:C64_SKILL } else { "$env:USERPROFILE\Development\Tools\SKILLS\c64-kickassembler" }
if (Test-Path -LiteralPath "$S\muziek.py") {   # titel: aanvalsmars (150 bpm), intro: parademars (125 bpm)
    Draai $PY @("$S\muziek.py", 'omzetten', 'muziek\mars.mid', '-o', 'game\muziek.asm', '--melodie', '1', '--bas', '2', '--drums', '3', '--rooster', '5', '--klank1', 'puls')
    Draai $PY @("$S\muziek.py", 'omzetten', 'muziek\parade.mid', '-o', 'intro\muziek.asm', '--melodie', '1', '--bas', '2', '--drums', '3', '--rooster', '6', '--klank1', 'puls')
} else {
    Melding "muziek.py niet gevonden: game\muziek.asm en intro\muziek.asm uit de repo worden gebruikt"
}

# --- spel ---
Push-Location game
try {
    if ($Modus -eq 'test') {
        $testOpties = @('-define', 'AUTOTEST')
        if ($Start -ge 0) { $testOpties += ":start=$Start" }
        Assembleer 'main.asm' $testOpties
        Copy-Item build\main.prg build\test.prg -Force
        Copy-Item build\main.vs build\test.vs -Force
    }
    Assembleer 'main.asm' @('-define', 'ENGLISH')    # Engels eerst: build\main.prg blijft daarna de Nederlandse
    Copy-Item build\main.prg build\main_en.prg -Force
    Copy-Item build\main.vs build\main_en.vs -Force
    Assembleer 'main.asm' @()
} finally { Pop-Location }

# --- intro (helikopterscène, plaatje, lader) ---
Push-Location intro
try {
    Assembleer 'intro_laad.asm' @('-define', 'ENGLISH')
    Copy-Item build\intro_laad.prg build\intro_laad_en.prg -Force
    Assembleer 'intro_laad.asm' @()
} finally { Pop-Location }

# --- diskettes ---
Remove-Item fireteam.d64, fireteam_en.d64 -ErrorAction SilentlyContinue
Draai $C1541 @('-format', 'fireteam,26', 'd64', 'fireteam.d64', '-write', 'intro\build\intro_laad.prg', 'fireteam', '-write', 'game\build\main.prg', 'spel', '-write', 'game\build\data.prg', 'data')
Draai $C1541 @('-format', 'fireteam,en', 'd64', 'fireteam_en.d64', '-write', 'intro\build\intro_laad_en.prg', 'fireteam', '-write', 'game\build\main_en.prg', 'game', '-write', 'game\build\data.prg', 'data')
Draai $C1541 @('-attach', 'fireteam.d64', '-dir')
Draai $C1541 @('-attach', 'fireteam_en.d64', '-dir')
Melding 'klaar: fireteam.d64 (Nederlands) en fireteam_en.d64 (Engels)  (LOAD"FIRETEAM",8 en RUN)'
