# Tests de sync.ps1 (Pester 3.4+). Correr con:
#   Invoke-Pester -Path .\scripts\sync.Tests.ps1
# Todo corre contra carpetas de TestDrive: nunca toca ~/.claude, ~/.gemini ni ~/.t3.

$SyncScript = Join-Path $PSScriptRoot "sync.ps1"

# Arma en TestDrive un ~/.claude con el plugin de Matt 1.3.2, un ~/.gemini cuyo
# skills.json ya apunta a esa versión y una carpeta de providers de T3 vacía.
function New-Sandbox {
    $root = Join-Path $TestDrive ([guid]::NewGuid().ToString("N"))
    $claude = Join-Path $root ".claude"
    $plugin = Join-Path $claude "plugins\cache\mattpocock\mattpocock-skills\1.3.2\skills\engineering"
    New-Item -ItemType Directory -Path $plugin -Force | Out-Null
    $gemini = Join-Path $root ".gemini\config"
    New-Item -ItemType Directory -Path $gemini -Force | Out-Null
    $providers = Join-Path $root ".t3\userdata\providers\antigravity"
    New-Item -ItemType Directory -Path $providers -Force | Out-Null

    $pluginFwd = $plugin -replace '\\', '/'
    $skillsJson = Join-Path $gemini "skills.json"
    $json = "{`n  `"entries`": [`n    {`n      `"path`": `"$pluginFwd`"`n    }`n  ]`n}"
    [System.IO.File]::WriteAllText($skillsJson, $json, (New-Object System.Text.UTF8Encoding $false))

    return @{
        Root       = $root
        Claude     = $claude
        Plugin     = $plugin
        SkillsJson = $skillsJson
        Providers  = $providers
    }
}

# Deja el skills.json de ~/.gemini apuntando a una versión vieja del plugin
# (lo que pasa cuando Claude Code actualiza el plugin) y devuelve ese contenido.
function Set-StaleSkillsJson {
    param($Sandbox)
    $oldPath = ($Sandbox.Plugin -replace '\\', '/') -replace '/1\.3\.2/', '/1.0.0/'
    $json = "{`"entries`":[{`"path`":`"$oldPath`"}]}"
    [System.IO.File]::WriteAllText($Sandbox.SkillsJson, $json)
    return $json
}

function New-Provider {
    param($Sandbox, [string]$Hash = "abc123")
    $config = Join-Path $Sandbox.Providers "$Hash\config"
    New-Item -ItemType Directory -Path $config -Force | Out-Null
    return (Join-Path $config "skills.json")
}

function Invoke-Sync {
    param($Sandbox, [switch]$DryRun, [switch]$SkipAntigravity)
    $params = @{
        TargetRoot                 = $Sandbox.Claude
        AntigravitySkillsJson      = $Sandbox.SkillsJson
        T3AntigravityProvidersDir  = $Sandbox.Providers
        SkipClaudeMd               = $true
    }
    if ($DryRun) { $params.DryRun = $true }
    if ($SkipAntigravity) { $params.SkipAntigravity = $true }
    return @(& $SyncScript @params)
}

function Get-Bytes { param([string]$Path) [System.IO.File]::ReadAllBytes($Path) -join ',' }

Describe "sync.ps1: skills.json hacia los providers de Antigravity de T3 Code" {

    It "crea skills.json en un provider que no lo tiene, idéntico al de ~/.gemini" {
        $sb = New-Sandbox
        $dest = New-Provider $sb

        $out = Invoke-Sync $sb

        (Test-Path -LiteralPath $dest) | Should Be $true
        (Get-Bytes $dest) | Should Be (Get-Bytes $sb.SkillsJson)
        ($out -match '^ADDED\s+t3/antigravity/abc123/skills\.json') | Should Not BeNullOrEmpty
    }

    It "re-correrlo sin cambios reporta UNCHANGED y no deja backup" {
        $sb = New-Sandbox
        $dest = New-Provider $sb
        Invoke-Sync $sb | Out-Null

        $out = Invoke-Sync $sb

        ($out -match '^UNCHANGED\s+t3/antigravity/abc123/skills\.json') | Should Not BeNullOrEmpty
        (Test-Path -LiteralPath "$dest.bak") | Should Be $false
    }

    It "reemplaza una copia distinta y guarda la vieja en skills.json.bak" {
        $sb = New-Sandbox
        $dest = New-Provider $sb
        $stale = '{"entries":[{"path":"C:/viejo"}]}'
        [System.IO.File]::WriteAllText($dest, $stale)

        $out = Invoke-Sync $sb

        (Get-Bytes $dest) | Should Be (Get-Bytes $sb.SkillsJson)
        [System.IO.File]::ReadAllText("$dest.bak") | Should Be $stale
        ($out -match '^UPDATED\s+t3/antigravity/abc123/skills\.json.*skills\.json\.bak') | Should Not BeNullOrEmpty
    }

    It "reemplaza una copia vacía (0 bytes)" {
        $sb = New-Sandbox
        $dest = New-Provider $sb
        [System.IO.File]::WriteAllBytes($dest, [byte[]]@())

        $out = Invoke-Sync $sb

        (Get-Bytes $dest) | Should Be (Get-Bytes $sb.SkillsJson)
        ($out -match '^UPDATED\s+t3/antigravity/abc123/skills\.json') | Should Not BeNullOrEmpty
    }

    It "lleva a T3 las rutas ya reapuntadas a la versión instalada del plugin" {
        $sb = New-Sandbox
        $dest = New-Provider $sb
        Set-StaleSkillsJson $sb | Out-Null

        Invoke-Sync $sb | Out-Null

        $paths = @(([System.IO.File]::ReadAllText($dest) | ConvertFrom-Json).entries | ForEach-Object { $_.path })
        $paths | Should Be ($sb.Plugin -replace '\\', '/')
    }

    It "sin la carpeta de providers de T3 avisa y termina el sync" {
        $sb = New-Sandbox
        Remove-Item -LiteralPath $sb.Providers -Recurse -Force

        $out = Invoke-Sync $sb

        ($out -match '^WARN\s+t3:') | Should Not BeNullOrEmpty
        ($out -match '^Resumen:') | Should Not BeNullOrEmpty
    }

    It "copia a cada provider de T3 y omite carpetas sin config" {
        $sb = New-Sandbox
        $destA = New-Provider $sb "aaa"
        $destB = New-Provider $sb "bbb"
        New-Item -ItemType Directory -Path (Join-Path $sb.Providers "basura") | Out-Null

        $out = Invoke-Sync $sb

        (Get-Bytes $destA) | Should Be (Get-Bytes $sb.SkillsJson)
        (Get-Bytes $destB) | Should Be (Get-Bytes $sb.SkillsJson)
        ($out -match 't3/antigravity/basura') | Should BeNullOrEmpty
    }

    It "una copia que es hardlink al skills.json de ~/.gemini queda UNCHANGED, aun tras un reapunte" {
        $sb = New-Sandbox
        $dest = New-Provider $sb
        Set-StaleSkillsJson $sb | Out-Null
        New-Item -ItemType HardLink -Path $dest -Value $sb.SkillsJson | Out-Null

        $out = Invoke-Sync $sb

        (Get-Bytes $dest) | Should Be (Get-Bytes $sb.SkillsJson)
        ([System.IO.File]::ReadAllText($dest)) | Should Match '/1\.3\.2/'
        ($out -match '^UNCHANGED\s+t3/antigravity/abc123/skills\.json') | Should Not BeNullOrEmpty
        (Test-Path -LiteralPath "$dest.bak") | Should Be $false
    }

    It "con -DryRun no escribe en T3 pero anuncia la copia" {
        $sb = New-Sandbox
        $dest = New-Provider $sb

        $out = Invoke-Sync $sb -DryRun

        (Test-Path -LiteralPath $dest) | Should Be $false
        ($out -match '^ADDED\s+t3/antigravity/abc123/skills\.json') | Should Not BeNullOrEmpty
    }

    It "con -DryRun anuncia UPDATED si el reapunte pendiente cambiaría la copia de T3" {
        $sb = New-Sandbox
        $dest = New-Provider $sb
        $old = Set-StaleSkillsJson $sb
        [System.IO.File]::WriteAllText($dest, $old)

        $out = Invoke-Sync $sb -DryRun

        [System.IO.File]::ReadAllText($dest) | Should Be $old
        ($out -match '^UPDATED\s+t3/antigravity/abc123/skills\.json') | Should Not BeNullOrEmpty
    }

    It "con -SkipAntigravity no toca T3" {
        $sb = New-Sandbox
        $dest = New-Provider $sb

        $out = Invoke-Sync $sb -SkipAntigravity

        (Test-Path -LiteralPath $dest) | Should Be $false
        ($out -match 't3/antigravity') | Should BeNullOrEmpty
    }

    It "si la copia de un provider falla, avisa y sigue con los demás" {
        $sb = New-Sandbox
        $locked = New-Provider $sb "aaa"
        $destB = New-Provider $sb "bbb"
        [System.IO.File]::WriteAllText($locked, '{"entries":[]}')
        $stream = [System.IO.File]::Open($locked, 'Open', 'ReadWrite', 'None')
        try {
            $out = Invoke-Sync $sb
        }
        finally {
            $stream.Dispose()
        }

        ($out -match '^WARN\s+t3: .*aaa') | Should Not BeNullOrEmpty
        (Get-Bytes $destB) | Should Be (Get-Bytes $sb.SkillsJson)
        ($out -match '^Resumen:') | Should Not BeNullOrEmpty
    }

    It "si el skills.json de ~/.gemini no es válido, no lo copia a T3" {
        $sb = New-Sandbox
        $dest = New-Provider $sb
        [System.IO.File]::WriteAllText($sb.SkillsJson, 'no es json')

        $out = Invoke-Sync $sb

        (Test-Path -LiteralPath $dest) | Should Be $false
        ($out -match '^WARN\s+t3:') | Should Not BeNullOrEmpty
    }

    It "con la carpeta de providers vacía avisa y termina el sync" {
        $sb = New-Sandbox

        $out = Invoke-Sync $sb

        ($out -match '^WARN\s+t3:') | Should Not BeNullOrEmpty
        ($out -match '^Resumen:') | Should Not BeNullOrEmpty
    }
}
