
# =============================
# Funciones de Archivos y Directorios
# =============================

# Crea un archivo vacío si no existe, o actualiza su timestamp si ya existe.
# Equivalente en Linux/Oh My Zsh: `touch`
function Touch-File() {
    $fileName = $args[0]
    if (-not(Test-Path $fileName)) {
        New-Item -ItemType File -Name $fileName
    }
    else {
        (Get-ChildItem $fileName).LastWriteTime = Get-Date
    }
}
# Crea un alias para `touch` si no existe, apuntando a Touch-File
if (-not(Test-Path -Path Alias:Touch)) {
    New-Alias -Name Touch Touch-File -Force
}

# Elimina archivos o directorios de forma recursiva.
# Equivalente en Linux/Oh My Zsh: `rm` y `rm -r`
function rm {
    param (
        [Parameter(Mandatory=$true)]
        [string]$Path
    )
    function Remove-Directory($dir) {
        foreach ($item in (Get-ChildItem -Path $dir)) {
            if ($item.PSIsContainer) {
                Remove-Directory($item.FullName)
            } else {
                [System.IO.File]::Delete($item.FullName)
            }
        }
        [System.IO.Directory]::Delete($dir)
    }
    if (Test-Path $Path) {
        $folder = Get-Item -Path $Path
        if ($folder.PSIsContainer) {
            Remove-Directory $folder.FullName
            Write-Host "Se ha eliminado el directorio: $Path y todos sus contenidos"
        } else {
            [System.IO.File]::Delete($Path)
            Write-Host "Se ha eliminado el archivo: $Path"
        }
    } else {
        Write-Host "El archivo o directorio no existe: $Path"
    }
}

# Extrae archivos comprimidos de varios formatos.
# Equivalente en Linux/Oh My Zsh: `tar xvf`, `unzip`, `7z x`, etc.
function extract {
    param([string]$file)
    switch -Wildcard ($file) {
        "*.zip"  { Expand-Archive $file -DestinationPath . }
        "*.tar.gz" { tar -xvzf $file }
        "*.tar"  { tar -xvf $file }
        "*.7z"   { 7z x $file }
        default { Write-Host "Formato no soportado: $file" }
    }
}

# Muestra el tamaño total de los archivos en una carpeta (en MB).
# Equivalente en Linux/Oh My Zsh: `du -sh`
function du { param($path=".") Get-ChildItem $path -Recurse | Measure-Object -Property Length -Sum | % { "{0:N2} MB" -f ($_.Sum / 1MB) } }

# Lista archivos con detalles, incluyendo ocultos.
# Equivalente en Linux/Oh My Zsh: `ls -la`
function ll {
    param([string]$Path = ".")
    Get-ChildItem -Force $Path | Format-Table Mode, LastWriteTime, Length, Name -AutoSize
}
# Lista todos los archivos, incluidos los ocultos.
# Equivalente en Linux/Oh My Zsh: `la` o `ls -a`
function la { ls -Force }
# Sube un nivel en el directorio actual.
# Equivalente en Linux/Oh My Zsh: `..`
function .. { Set-Location .. }
# Sube dos niveles en el directorio actual.
# Equivalente en Linux/Oh My Zsh: `...`
function ... { Set-Location ../.. }

# Abre el explorador de archivos en la carpeta actual.
# Equivalente en Linux/Oh My Zsh: `xdg-open .` o `open .` (macOS)
function open { Start-Process . }

# =============================
# Funciones de Procesos y Sistema
# =============================
# mostrar procesos del sistema
# Equivalente en Linux/Oh My Zsh: `top`
# Para poder salir utilizar la tecla 'q'
function top {
    param(
        [int]$Interval = 2,   # segundos entre actualizaciones
        [int]$Count = 20      # cantidad de procesos a mostrar
    )

    Clear-Host
    Write-Host "Presiona 'q' para salir" -ForegroundColor Yellow

    do {
        $processes = Get-Process |
            Sort-Object CPU -Descending |
            Select-Object -First $Count -Property Id, ProcessName, CPU,
                @{Name="WS_MB";Expression={[math]::Round($_.WS / 1MB, 2)}},
                @{Name="PM_MB";Expression={[math]::Round($_.PM / 1MB, 2)}}

        Clear-Host
        Write-Host "Top $Count procesos - Actualizado cada $Interval segundos (Presiona 'q' para salir)" -ForegroundColor Cyan
        $processes | Format-Table -AutoSize

        $start = Get-Date
        while ((Get-Date) -lt $start.AddSeconds($Interval)) {
            if ($Host.UI.RawUI.KeyAvailable) {
                $key = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
                if ($key.Character -eq 'q') { return }
            }
            Start-Sleep -Milliseconds 100
        }
    } while ($true)
}


# Busca procesos por nombre.
# Equivalente en Linux/Oh My Zsh: `pgrep nombre`
function pgrep { param($name) Get-Process | Where-Object { $_.Name -match $name } }
# Mata procesos por nombre.
# Equivalente en Linux/Oh My Zsh: `pkill nombre`
function pkill { param($name) Get-Process | Where-Object { $_.Name -match $name } | Stop-Process -Force }

# Muestra la IP pública rápidamente.
# Equivalente en Linux/Oh My Zsh: `curl ifconfig.me`
function myip { (Invoke-WebRequest ifconfig.me/ip).Content.Trim() }

# =============================
# Funciones de Búsqueda y Utilidades
# =============================

# Busca texto en archivos de forma recursiva.
# Equivalente en Linux/Oh My Zsh: `grep -r`
function grep { param($pattern, $path=".")
    Get-ChildItem -Recurse $path | Select-String $pattern
}

# =============================
# Alias y Atajos
# =============================

# Alias para limpiar la consola.
# Equivalente en Linux/Oh My Zsh: `clear`, `cls`
Set-Alias c clear
Set-Alias cls clear

# =============================
# Inicialización de Plugins y Configuración
# =============================

# Inicialización de herramientas y módulos para mejorar la experiencia en PowerShell.
# Equivalentes en Linux/Oh My Zsh: plugins de prompt, zoxide, resaltado de sintaxis, autocompletado, etc.
Invoke-Expression (&starship init powershell)
Import-Module -Name Terminal-Icons
Invoke-Expression (& { (zoxide init powershell | Out-String) })
Import-Module syntax-highlighting
Import-Module PSReadLine

Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
