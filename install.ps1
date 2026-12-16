# Instalador de la configuracion de Neovim para Windows 10/11
#
# Uso, en PowerShell (no hace falta ser administrador):
#   irm https://raw.githubusercontent.com/TomasCippi/nvim-config/main/install.ps1 | iex
# o despues de clonar el repo:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1

# 'Continue' porque en PowerShell 5.1 'Stop' corta el script cuando un programa escribe en stderr
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

$RepoUrl   = 'https://github.com/TomasCippi/nvim-config.git'
$ConfigDir = Join-Path $env:LOCALAPPDATA 'nvim'
$DataDir   = Join-Path $env:LOCALAPPDATA 'nvim-data'
$CocDir    = Join-Path $env:LOCALAPPDATA 'coc\extensions'

function Info($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Warn($msg) { Write-Host "[!] $msg" -ForegroundColor Yellow }
function Have($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }
function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User')
}

# ------------------------------------------------------------------
# 1. Programas necesarios (con winget)
# ------------------------------------------------------------------
if (-not (Have 'winget')) {
    throw 'No encontre winget. Instala "App Installer" desde la Microsoft Store y volve a correr el script.'
}

$packages = @(
    @{ Id = 'Git.Git';           Cmd = 'git'     },
    @{ Id = 'Neovim.Neovim';     Cmd = 'nvim'    },
    @{ Id = 'OpenJS.NodeJS.LTS'; Cmd = 'node'    },
    @{ Id = 'Python.Python.3.13'; Cmd = 'py'     },
    @{ Id = 'SQLite.SQLite';     Cmd = 'sqlite3' }
)

foreach ($p in $packages) {
    if (Have $p.Cmd) {
        Info "$($p.Id) ya esta instalado"
        continue
    }
    Info "Instalando $($p.Id)"
    winget install --id $p.Id -e --silent --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -ne 0) { Warn "winget no pudo instalar $($p.Id) (codigo $LASTEXITCODE)" }
    Refresh-Path
}

# Neovim viejo -> actualizar (la config necesita 0.10 o mas)
$nvimVersion = [version]((nvim --version | Select-Object -First 1) -replace '^NVIM v([0-9.]+).*', '$1')
if ($nvimVersion -lt [version]'0.10') {
    Info "Actualizando Neovim $nvimVersion"
    winget upgrade --id Neovim.Neovim -e --silent --accept-source-agreements --accept-package-agreements
    Refresh-Path
}

# Nerd Font para los iconos
Info 'Instalando JetBrainsMono Nerd Font'
winget install --id DEVCOM.JetBrainsMonoNerdFont -e --silent --accept-source-agreements --accept-package-agreements
if ($LASTEXITCODE -ne 0) { Warn 'No se pudo instalar la fuente (puede que ya este instalada)' }

# pynvim para los snippets de UltiSnips
if (Have 'py') {
    Info 'Instalando pynvim (Python para Neovim)'
    py -3 -m pip install --user --upgrade --quiet pynvim
}

foreach ($cmd in 'git', 'nvim', 'node', 'npm') {
    if (-not (Have $cmd)) { throw "Falta '$cmd'. Cerra y abri PowerShell y volve a correr el script." }
}

# ------------------------------------------------------------------
# 2. Poner la configuracion en %LOCALAPPDATA%\nvim
# ------------------------------------------------------------------
$scriptDir = if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'init.vim'))) { $PSScriptRoot } else { $null }
$sameDir = $false
if ($scriptDir -and (Test-Path $ConfigDir)) {
    $item = Get-Item $ConfigDir -Force
    $target = if ($item.LinkType) { [string]$item.Target } else { $item.FullName }
    $sameDir = ((Resolve-Path $scriptDir).Path.TrimEnd('\') -eq $target.TrimEnd('\'))
}

if ($sameDir) {
    Info "La configuracion ya esta en $ConfigDir"
}
elseif (-not $scriptDir -and (Test-Path (Join-Path $ConfigDir '.git')) -and
        ((git -C $ConfigDir remote get-url origin 2>$null) -match 'nvim-config')) {
    Info 'Actualizando la configuracion existente'
    git -C $ConfigDir pull --ff-only
    if ($LASTEXITCODE -ne 0) { Warn 'No pude actualizar (tenes cambios locales?)' }
}
else {
    if (Test-Path $ConfigDir) {
        $backup = "$ConfigDir.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Warn "Ya existia $ConfigDir : la muevo a $backup"
        Move-Item $ConfigDir $backup -ErrorAction Stop
    }
    if ($scriptDir) {
        Info "Enlazando $scriptDir -> $ConfigDir"
        New-Item -ItemType Junction -Path $ConfigDir -Target $scriptDir -ErrorAction Stop | Out-Null
    }
    else {
        Info "Clonando $RepoUrl en $ConfigDir"
        git clone --depth 1 $RepoUrl $ConfigDir
        if ($LASTEXITCODE -ne 0) { throw 'No se pudo clonar el repositorio' }
    }
}

# ------------------------------------------------------------------
# 3. vim-plug, plugins y extensiones de coc
# ------------------------------------------------------------------
Info 'Instalando vim-plug y los plugins'
$plugFile = Join-Path $DataDir 'site\autoload\plug.vim'
New-Item -ItemType Directory -Force -Path (Split-Path $plugFile) | Out-Null
Invoke-WebRequest -UseBasicParsing 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim' -OutFile $plugFile -ErrorAction Stop
nvim --headless '+PlugInstall --sync' +qa

Info 'Instalando extensiones de coc (autocompletado)'
New-Item -ItemType Directory -Force -Path $CocDir | Out-Null
$pkgJson = Join-Path $CocDir 'package.json'
if (-not (Test-Path $pkgJson)) { Set-Content -Path $pkgJson -Value '{"dependencies":{}}' -Encoding ascii }
$exts = Get-Content (Join-Path $ConfigDir 'coc-extensions.txt') | Where-Object { $_ -notmatch '^\s*(#|$)' }
Push-Location $CocDir
try {
    npm install @exts --global-style --ignore-scripts --no-bin-links --no-package-lock --omit=dev --no-audit --no-fund
}
finally { Pop-Location }

if (Have 'rustup') {
    Info 'Agregando rust-analyzer a Rust'
    rustup component add rust-analyzer
}

Write-Host ''
Info 'Listo! Abri Neovim con: nvim'
Warn "Elegi 'JetBrainsMono Nerd Font' como fuente de tu terminal para ver los iconos."
if (-not (Have 'rustup')) { Warn "Rust no esta instalado: si lo instalas despues, corre 'rustup component add rust-analyzer'." }
