# =============================
# Funciones de Archivos y Directorios
# =============================

# Crea uno o varios archivos vacíos si no existen, o actualiza su timestamp si ya existen.
# Equivalente en Linux/Oh My Zsh: `touch`
function Touch-File {
    param(
        [Parameter(Mandatory, ValueFromRemainingArguments)]
        [string[]]$Path
    )
    foreach ($p in $Path) {
        if (Test-Path -LiteralPath $p) {
            (Get-Item -LiteralPath $p -Force).LastWriteTime = Get-Date
        } else {
            # -Path (no -Name) respeta rutas como "src/app.js"
            New-Item -ItemType File -Path $p -Force | Out-Null
        }
    }
}
Set-Alias -Name touch -Value Touch-File

# Elimina archivos o directorios (recursivo). Por defecto los envía a la Papelera de
# reciclaje, así un error se puede deshacer; con -Force se borran definitivamente.
# Equivalente en Linux/Oh My Zsh: `rm -r` (y `rm -rf` con -Force)
# Los alias tienen prioridad sobre las funciones: sin quitar el alias integrado `rm`
# (Remove-Item), esta función nunca se ejecutaría.
Remove-Item -Path Alias:rm -Force -ErrorAction SilentlyContinue
function rm {
    param(
        [Parameter(Mandatory, ValueFromRemainingArguments)]
        [string[]]$Path,
        [switch]$Force
    )
    if (-not $Force) { Add-Type -AssemblyName Microsoft.VisualBasic }
    foreach ($p in $Path) {
        # Se admiten comodines (rm *.log); si no hay coincidencias, se avisa.
        $items = @(Get-Item -Path $p -Force -ErrorAction SilentlyContinue)
        if ($items.Count -eq 0) {
            Write-Host "No existe: $p" -ForegroundColor Yellow
            continue
        }
        foreach ($item in $items) {
            try {
                if ($Force) {
                    Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop
                    Write-Host "Eliminado definitivamente: $($item.FullName)"
                } else {
                    $fs = [Microsoft.VisualBasic.FileIO.FileSystem]
                    $ui = [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs
                    $bin = [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin
                    if ($item.PSIsContainer) { $fs::DeleteDirectory($item.FullName, $ui, $bin) }
                    else { $fs::DeleteFile($item.FullName, $ui, $bin) }
                    Write-Host "Enviado a la Papelera: $($item.FullName)"
                }
            } catch {
                Write-Host "No se pudo eliminar $($item.FullName): $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }
}

# Extrae archivos comprimidos de varios formatos.
# Equivalente en Linux/Oh My Zsh: `tar xvf`, `unzip`, `7z x`, etc.
# El tar.exe de Windows (bsdtar) también abre .zip, .7z y .rar, así que 7z es opcional.
function extract {
    param(
        [Parameter(Mandatory)][string]$File,
        [string]$Destination = "."
    )
    if (-not (Test-Path -LiteralPath $File)) {
        Write-Host "No existe: $File" -ForegroundColor Yellow
        return
    }
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    switch ($File.ToLower()) {
        { $_ -like "*.zip" } { Expand-Archive -LiteralPath $File -DestinationPath $Destination -Force; break }
        { $_ -like "*.7z" -or $_ -like "*.rar" } {
            if (Get-Command 7z -ErrorAction SilentlyContinue) { 7z x $File "-o$Destination" }
            else { tar -xvf $File -C $Destination }
            break
        }
        { $_ -match '\.(tar|tar\.gz|tgz|tar\.bz2|tbz2|tar\.xz|txz)$' } { tar -xvf $File -C $Destination; break }
        default { Write-Host "Formato no soportado: $File" -ForegroundColor Yellow }
    }
}

# Muestra el tamaño total de una carpeta en la unidad más adecuada.
# Equivalente en Linux/Oh My Zsh: `du -sh`
function du {
    param([string]$Path = ".")
    $sum = (Get-ChildItem -LiteralPath $Path -Recurse -File -Force -ErrorAction SilentlyContinue |
        Measure-Object -Property Length -Sum).Sum
    $size = switch ($sum) {
        { $_ -ge 1GB } { "{0:N2} GB" -f ($_ / 1GB); break }
        { $_ -ge 1MB } { "{0:N2} MB" -f ($_ / 1MB); break }
        { $_ -ge 1KB } { "{0:N2} KB" -f ($_ / 1KB); break }
        default        { "{0} B" -f [long]$_ }
    }
    "$size`t$((Resolve-Path -LiteralPath $Path).Path)"
}

# Listados de archivos.
# Con eza (https://eza.rocks, `winget install eza-community.eza`) se obtienen iconos,
# colores y estado de git; si no está instalado se usa Get-ChildItem + Terminal-Icons.
# Nota: con eza, `ls` devuelve texto. Para obtener objetos en scripts o tuberías
# (p. ej. `gci | % FullName`) usa `Get-ChildItem`, `gci` o `dir`.
$global:__hasEza = [bool](Get-Command eza -CommandType Application -ErrorAction SilentlyContinue)
if ($global:__hasEza) {
    Remove-Item -Path Alias:ls -Force -ErrorAction SilentlyContinue
    # Llama a eza con las opciones comunes. Si no se indica ninguna ruta se añade ".",
    # porque eza lee las rutas desde la entrada estándar cuando no es una terminal
    # (scripts, tareas) y entonces no listaría nada.
    function global:Invoke-Eza {
        $ezaArgs = @('--icons=auto', '--group-directories-first') + $args
        if (-not ($args | Where-Object { $_ -notlike '-*' })) { $ezaArgs += '.' }
        eza @ezaArgs
    }

    # Equivalente en Linux/Oh My Zsh: `ls`
    function ls { Invoke-Eza @args }
    # Lista con detalles, ocultos y estado git. Equivalente: `ls -la`
    function ll { Invoke-Eza -la --git --time-style=long-iso @args }
    # Lista todos los archivos, incluidos los ocultos. Equivalente: `la` / `ls -a`
    function la { Invoke-Eza -a @args }
    # Árbol de directorios (ignora .git y node_modules). Equivalente: `tree -L 2`
    function lt {
        param([int]$Level = 2, [string]$Path = ".")
        Invoke-Eza --tree "--level=$Level" -a --ignore-glob ".git|node_modules" $Path
    }
} else {
    # Lista archivos con detalles, incluyendo ocultos. Equivalente: `ls -la`
    function ll {
        param([string]$Path = ".")
        Import-DeferredModules
        Get-ChildItem -LiteralPath $Path -Force | Format-Table Mode, LastWriteTime, Length, Name -AutoSize
    }
    # Lista todos los archivos, incluidos los ocultos. Equivalente: `la` / `ls -a`
    function la { Import-DeferredModules; Get-ChildItem -Force @args }
}

# Sube uno o dos niveles en el directorio actual.
# Equivalente en Linux/Oh My Zsh: `..` y `...`
function .. { Set-Location .. }
function ... { Set-Location ../.. }

# Abre el explorador de archivos (o un archivo con su programa) en la ruta indicada.
# Equivalente en Linux/Oh My Zsh: `xdg-open .` o `open .` (macOS)
function open {
    param([string]$Path = ".")
    Invoke-Item -LiteralPath $Path
}

# =============================
# Funciones de Procesos y Sistema
# =============================

# Busca procesos por nombre (parcial, sin distinguir mayúsculas).
# Equivalente en Linux/Oh My Zsh: `pgrep nombre`
function pgrep {
    param([Parameter(Mandatory)][string]$Name)
    Get-Process -Name "*$Name*" -ErrorAction SilentlyContinue
}

# Mata procesos por nombre (parcial).
# Equivalente en Linux/Oh My Zsh: `pkill nombre`
function pkill {
    param([Parameter(Mandatory)][string]$Name)
    $procs = @(Get-Process -Name "*$Name*" -ErrorAction SilentlyContinue)
    if ($procs.Count -eq 0) {
        Write-Host "No hay procesos que coincidan con: $Name" -ForegroundColor Yellow
        return
    }
    $procs | Stop-Process -Force
    Write-Host "Terminados $($procs.Count) proceso(s): $(($procs.Name | Sort-Object -Unique) -join ', ')"
}

# Muestra la IP pública rápidamente.
# Equivalente en Linux/Oh My Zsh: `curl ifconfig.me`
function myip { (Invoke-RestMethod -Uri "https://ifconfig.me/ip" -TimeoutSec 5).Trim() }

# =============================
# Funciones de Búsqueda y Utilidades
# =============================

# Busca texto en archivos de forma recursiva, o filtra lo que llega por tubería.
# Equivalente en Linux/Oh My Zsh: `grep -r patron ruta` y `comando | grep patron`
function grep {
    param(
        [Parameter(Mandatory, Position = 0)][string]$Pattern,
        [Parameter(Position = 1)][string]$Path = ".",
        [Parameter(ValueFromPipeline)]$InputObject
    )
    begin { $piped = [System.Collections.Generic.List[object]]::new() }
    process { if ($null -ne $InputObject) { $piped.Add($InputObject) } }
    end {
        if ($piped.Count -gt 0) {
            $piped | Out-String -Stream | Select-String -Pattern $Pattern
        } else {
            Get-ChildItem -Path $Path -Recurse -File -ErrorAction SilentlyContinue |
                Select-String -Pattern $Pattern
        }
    }
}

# =============================
# Alias y Atajos
# =============================

# Alias para limpiar la consola. (`cls` y `clear` ya existen en PowerShell)
Set-Alias -Name c -Value Clear-Host

# =============================
# Inicialización de Plugins y Configuración
# =============================

# PSReadLine ya se carga automáticamente; solo se configura.
# try/catch: las predicciones fallan en consolas no interactivas o redirigidas
# (tareas de VS Code, scripts), y así el perfil no muestra errores allí.
try {
    Set-PSReadLineOption -PredictionSource History -PredictionViewStyle ListView -ErrorAction Stop
} catch { }
Set-PSReadLineOption -HistoryNoDuplicates
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
# ↑/↓ buscan en el historial solo los comandos que empiezan por lo ya escrito
# (escribe "git" y pulsa ↑). Ctrl+R (búsqueda interactiva) ya viene por defecto.
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

# Cada herramienta se inicializa solo si está instalada, para que el perfil
# no muestre errores en equipos donde falte alguna.
if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (& starship init powershell)
}

# Carga diferida: Terminal-Icons (~380 ms) y syntax-highlighting (~140 ms) son lo más
# lento del arranque. Se importan cuando la terminal queda libre por primera vez,
# así el prompt aparece antes. Sin eza, ll/la también los cargan si se usan antes de eso.
function global:Import-DeferredModules {
    if ($global:__deferredModulesLoaded) { return }
    $global:__deferredModulesLoaded = $true
    # Con eza los iconos ya los pone eza; Terminal-Icons solo hace falta sin él.
    if (-not $global:__hasEza) {
        Import-Module -Name Terminal-Icons -Global -ErrorAction SilentlyContinue
    }
    Import-Module -Name syntax-highlighting -Global -ErrorAction SilentlyContinue
    # syntax-highlighting reasigna Tab (y las teclas imprimibles) al importarse;
    # se restaura el menú de autocompletado en Tab.
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
}
$null = Register-EngineEvent -SourceIdentifier PowerShell.OnIdle -MaxTriggerCount 1 -Action {
    Import-DeferredModules
}

# Autocompletado de Docker. Generarlo en cada arranque lanza docker.exe y es lento,
# así que se guarda en caché y solo se regenera cuando Docker se actualiza.
$dockerCmd = Get-Command docker -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($dockerCmd) {
    $dockerCompletion = Join-Path $env:LOCALAPPDATA "PowerShell\docker-completion.ps1"
    if (-not (Test-Path $dockerCompletion) -or
        (Get-Item $dockerCompletion).LastWriteTime -lt (Get-Item $dockerCmd.Source).LastWriteTime) {
        New-Item -ItemType Directory -Path (Split-Path $dockerCompletion) -Force | Out-Null
        docker completion powershell | Out-File -FilePath $dockerCompletion -Encoding utf8
    }
    . $dockerCompletion
}
Remove-Variable dockerCmd, dockerCompletion -ErrorAction SilentlyContinue

# Import the Chocolatey Profile that contains the necessary code to enable
# tab-completions to function for `choco`.
# See https://ch0.co/tab-completion for details.
$ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if ($env:ChocolateyInstall -and (Test-Path $ChocolateyProfile)) {
    Import-Module "$ChocolateyProfile"
}

# zoxide debe inicializarse al final (después de starship) porque envuelve el prompt.
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}
