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
        GeminiMd   = (Join-Path $root ".gemini\GEMINI.md")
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

# -Script apunta a la copia de sync.ps1 de un repo falso (New-FakeRepo); sin él
# corre el del repo real, con sus skills reales.
function Invoke-Sync {
    param($Sandbox, [switch]$DryRun, [switch]$SkipAntigravity, [string]$Script = $SyncScript)
    $params = @{
        TargetRoot                 = $Sandbox.Claude
        AntigravitySkillsJson      = $Sandbox.SkillsJson
        T3AntigravityProvidersDir  = $Sandbox.Providers
        GeminiMd                   = $Sandbox.GeminiMd
        SkipClaudeMd               = $true
    }
    if ($DryRun) { $params.DryRun = $true }
    if ($SkipAntigravity) { $params.SkipAntigravity = $true }
    return @(& $Script @params)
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

# config/CLAUDE.md del repo sin BOM y con finales LF: lo que el bloque de mstack
# tiene que llevar, sea cual sea el core.autocrlf del clon.
function Get-SourceClaudeMd {
    $path = Join-Path (Split-Path -Parent $PSScriptRoot) "config\CLAUDE.md"
    return ([System.IO.File]::ReadAllText($path).TrimStart([char]0xFEFF) -replace "`r`n", "`n")
}

$EngramBlock = "<!-- BEGIN ENGRAM MEMORY PROTOCOL -->`n`n## Engram`n`nUsá mem_save.`n`n<!-- END ENGRAM MEMORY PROTOCOL -->`n"

# Encabezado viejo a propósito: el bloque se reconoce por el prefijo de BEGIN.
$StaleMstackBlock = "<!-- BEGIN MSTACK (v0) -->`n`nviejo`n`n<!-- END MSTACK -->`n"

Describe "sync.ps1: bloque de mstack en el GEMINI.md de Gemini" {

    It "si GEMINI.md no existe, lo crea solo con el bloque de mstack" {
        $sb = New-Sandbox

        $out = Invoke-Sync $sb

        $text = [System.IO.File]::ReadAllText($sb.GeminiMd)
        $text | Should Match '^<!-- BEGIN MSTACK'
        $text | Should Match '<!-- END MSTACK -->\n$'
        $text.Contains((Get-SourceClaudeMd)) | Should Be $true
        $text | Should Match 'mem_\*'
        ($out -match '^ADDED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    It "si GEMINI.md tiene engram y no el bloque, lo agrega al final sin tocar engram" {
        $sb = New-Sandbox
        [System.IO.File]::WriteAllText($sb.GeminiMd, $EngramBlock)

        $out = Invoke-Sync $sb

        $text = [System.IO.File]::ReadAllText($sb.GeminiMd)
        $text.StartsWith($EngramBlock + "`n<!-- BEGIN MSTACK") | Should Be $true
        $text | Should Match '<!-- END MSTACK -->\n$'
        $text.Contains((Get-SourceClaudeMd)) | Should Be $true
        [System.IO.File]::ReadAllText("$($sb.GeminiMd).bak") | Should Be $EngramBlock
        ($out -match '^UPDATED\s+gemini/GEMINI\.md.*GEMINI\.md\.bak') | Should Not BeNullOrEmpty
    }

    It "re-correrlo con el bloque al día reporta UNCHANGED y no escribe" {
        $sb = New-Sandbox
        Invoke-Sync $sb | Out-Null
        $before = Get-Bytes $sb.GeminiMd

        $out = Invoke-Sync $sb

        (Get-Bytes $sb.GeminiMd) | Should Be $before
        (Test-Path -LiteralPath "$($sb.GeminiMd).bak") | Should Be $false
        ($out -match '^UNCHANGED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    It "escribe GEMINI.md en UTF-8 sin BOM" {
        $sb = New-Sandbox
        [System.IO.File]::WriteAllText($sb.GeminiMd, $EngramBlock, (New-Object System.Text.UTF8Encoding $true))

        Invoke-Sync $sb | Out-Null

        $bytes = [System.IO.File]::ReadAllBytes($sb.GeminiMd)
        ($bytes[0..2] -join ',') | Should Not Be '239,187,191'
        [System.IO.File]::ReadAllText($sb.GeminiMd).StartsWith($EngramBlock) | Should Be $true
    }

    It "con -DryRun anuncia el cambio sin escribir GEMINI.md" {
        $sb = New-Sandbox
        [System.IO.File]::WriteAllText($sb.GeminiMd, $EngramBlock)
        $before = Get-Bytes $sb.GeminiMd

        $out = Invoke-Sync $sb -DryRun

        (Get-Bytes $sb.GeminiMd) | Should Be $before
        (Test-Path -LiteralPath "$($sb.GeminiMd).bak") | Should Be $false
        ($out -match '^UPDATED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    It "con -DryRun no crea un GEMINI.md inexistente" {
        $sb = New-Sandbox

        $out = Invoke-Sync $sb -DryRun

        (Test-Path -LiteralPath $sb.GeminiMd) | Should Be $false
        ($out -match '^ADDED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    It "con -SkipAntigravity no toca GEMINI.md y lo reporta SKIPPED" {
        $sb = New-Sandbox
        [System.IO.File]::WriteAllText($sb.GeminiMd, $EngramBlock)
        $before = Get-Bytes $sb.GeminiMd

        $out = Invoke-Sync $sb -SkipAntigravity

        (Get-Bytes $sb.GeminiMd) | Should Be $before
        ($out -match '^SKIPPED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    It "si la carpeta de GEMINI.md no existe, la crea con el bloque" {
        $sb = New-Sandbox
        $sb.GeminiMd = Join-Path $sb.Root "nuevo\.gemini\GEMINI.md"

        $out = Invoke-Sync $sb

        [System.IO.File]::ReadAllText($sb.GeminiMd) | Should Match '^<!-- BEGIN MSTACK'
        ($out -match '^ADDED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    It "acepta una ruta relativa en -GeminiMd" {
        $sb = New-Sandbox
        [System.IO.File]::WriteAllText($sb.GeminiMd, $EngramBlock)
        $absolute = $sb.GeminiMd
        $sb.GeminiMd = ".gemini\GEMINI.md"
        Push-Location -LiteralPath $sb.Root
        try {
            $out = Invoke-Sync $sb
        }
        finally {
            Pop-Location
        }

        [System.IO.File]::ReadAllText($absolute).StartsWith($EngramBlock + "`n<!-- BEGIN MSTACK") | Should Be $true
        ($out -match '^UPDATED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    It "un GEMINI.md con finales CRLF y el bloque al día queda UNCHANGED" {
        $sb = New-Sandbox
        Invoke-Sync $sb | Out-Null
        $crlf = [System.IO.File]::ReadAllText($sb.GeminiMd) -replace "`n", "`r`n"
        [System.IO.File]::WriteAllText($sb.GeminiMd, $crlf)

        $out = Invoke-Sync $sb

        [System.IO.File]::ReadAllText($sb.GeminiMd) | Should Be $crlf
        ($out -match '^UNCHANGED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    It "si el bloque de mstack está desactualizado, reemplaza solo el tramo entre marcadores" {
        $sb = New-Sandbox
        $before = $EngramBlock + "`n## A mano`n`nNo tocar.`n`n"
        $after = "`n## Después`n`nTampoco tocar.`n"
        $stale = $before + $StaleMstackBlock + $after
        [System.IO.File]::WriteAllText($sb.GeminiMd, $stale)

        $out = Invoke-Sync $sb

        $text = [System.IO.File]::ReadAllText($sb.GeminiMd)
        $text.StartsWith($before + "<!-- BEGIN MSTACK — managed by mstack sync.ps1 -->`n") | Should Be $true
        $text.EndsWith("<!-- END MSTACK -->`n" + $after) | Should Be $true
        $text.Contains((Get-SourceClaudeMd)) | Should Be $true
        $text.Contains("viejo") | Should Be $false
        ([regex]::Matches($text, '<!-- BEGIN MSTACK')).Count | Should Be 1
        [System.IO.File]::ReadAllText("$($sb.GeminiMd).bak") | Should Be $stale
        ($out -match '^UPDATED\s+gemini/GEMINI\.md.*GEMINI\.md\.bak') | Should Not BeNullOrEmpty
    }

    It "con finales CRLF, el contenido fuera del bloque queda idéntico al reemplazarlo" {
        $sb = New-Sandbox
        $before = ($EngramBlock + "`n") -replace "`n", "`r`n"
        $after = "`r`n## Después`r`n"
        $stale = $before + ($StaleMstackBlock -replace "`n", "`r`n") + $after
        [System.IO.File]::WriteAllText($sb.GeminiMd, $stale)

        $out = Invoke-Sync $sb

        $text = [System.IO.File]::ReadAllText($sb.GeminiMd)
        $text.StartsWith($before + "<!-- BEGIN MSTACK") | Should Be $true
        $text.EndsWith("<!-- END MSTACK -->`n" + $after) | Should Be $true
        $text.Contains((Get-SourceClaudeMd)) | Should Be $true
        ($out -match '^UPDATED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty

        # La próxima corrida ya lo ve al día.
        $again = Invoke-Sync $sb
        ($again -match '^UNCHANGED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    It "con -DryRun sobre un bloque desactualizado anuncia UPDATED sin escribir" {
        $sb = New-Sandbox
        [System.IO.File]::WriteAllText($sb.GeminiMd, $EngramBlock + "`n" + $StaleMstackBlock)
        $before = Get-Bytes $sb.GeminiMd

        $out = Invoke-Sync $sb -DryRun

        (Get-Bytes $sb.GeminiMd) | Should Be $before
        (Test-Path -LiteralPath "$($sb.GeminiMd).bak") | Should Be $false
        ($out -match '^UPDATED\s+gemini/GEMINI\.md') | Should Not BeNullOrEmpty
    }

    $brokenCases = @(
        @{ Name = "BEGIN sin END"; Text = "<!-- BEGIN MSTACK — managed by mstack sync.ps1 -->`nviejo`n" }
        @{ Name = "END sin BEGIN"; Text = "viejo`n<!-- END MSTACK -->`n" }
        @{ Name = "más de un bloque"; Text = "<!-- BEGIN MSTACK -->`nuno`n<!-- END MSTACK -->`n<!-- BEGIN MSTACK -->`ndos`n<!-- END MSTACK -->`n" }
        @{ Name = "END antes que BEGIN"; Text = "<!-- END MSTACK -->`nviejo`n<!-- BEGIN MSTACK -->`n" }
    )
    It "con el bloque al día y un segundo bloque, avisa en vez de reportar UNCHANGED" {
        $sb = New-Sandbox
        Invoke-Sync $sb | Out-Null
        $broken = [System.IO.File]::ReadAllText($sb.GeminiMd) + "`n" + $StaleMstackBlock
        [System.IO.File]::WriteAllText($sb.GeminiMd, $broken)

        $out = Invoke-Sync $sb

        [System.IO.File]::ReadAllText($sb.GeminiMd) | Should Be $broken
        ($out -match '^WARN\s+gemini: .*GEMINI\.md.*marcadores') | Should Not BeNullOrEmpty
        ($out -match '^UNCHANGED\s+gemini/GEMINI\.md') | Should BeNullOrEmpty
    }

    foreach ($case in $brokenCases) {
        It "con marcadores rotos ($($case.Name)) avisa, no toca GEMINI.md, no deja backup y sigue" {
            $sb = New-Sandbox
            $dest = New-Provider $sb
            $broken = $EngramBlock + "`n" + $case.Text
            [System.IO.File]::WriteAllText($sb.GeminiMd, $broken)
            $before = Get-Bytes $sb.GeminiMd

            $out = Invoke-Sync $sb

            (Get-Bytes $sb.GeminiMd) | Should Be $before
            (Test-Path -LiteralPath "$($sb.GeminiMd).bak") | Should Be $false
            ($out -match '^WARN\s+gemini: .*GEMINI\.md.*marcadores') | Should Not BeNullOrEmpty
            (Test-Path -LiteralPath $dest) | Should Be $true
            ($out -match '^Resumen:') | Should Not BeNullOrEmpty
        }
    }

    It "si GEMINI.md no se puede escribir, avisa y sigue con skills.json" {
        $sb = New-Sandbox
        $dest = New-Provider $sb
        [System.IO.File]::WriteAllText($sb.GeminiMd, $EngramBlock)
        $stream = [System.IO.File]::Open($sb.GeminiMd, 'Open', 'ReadWrite', 'None')
        try {
            $out = Invoke-Sync $sb
        }
        finally {
            $stream.Dispose()
        }

        [System.IO.File]::ReadAllText($sb.GeminiMd) | Should Be $EngramBlock
        ($out -match '^WARN\s+gemini: .*GEMINI\.md') | Should Not BeNullOrEmpty
        (Test-Path -LiteralPath $dest) | Should Be $true
        ($out -match '^Resumen:') | Should Not BeNullOrEmpty
    }
}

# Primer nombre de config/retired-skills.txt: los tests usan la lista real, así
# este archivo no nombra la skill retirada (check-static.sh lo marcaría).
function Get-RetiredSkillName {
    $path = Join-Path (Split-Path -Parent $PSScriptRoot) "config\retired-skills.txt"
    return @(Get-Content -LiteralPath $path | ForEach-Object { $_.Trim() } |
        Where-Object { $_ -and -not $_.StartsWith('#') })[0]
}

# Instala en el sandbox una skill con ese nombre, como la dejó un sync viejo.
function New-InstalledSkill {
    param($Sandbox, [string]$Name)
    $dir = Join-Path $Sandbox.Claude "skills\$Name"
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $dir "SKILL.md"), "---`nname: $Name`n---`n")
    return $dir
}

Describe "sync.ps1: retira las skills que mstack dejó de publicar" {

    It "borra la copia instalada de una skill retirada, lo informa y deja instalada cross-loop" {
        $sb = New-Sandbox
        $retired = Get-RetiredSkillName
        $dir = New-InstalledSkill $sb $retired

        $out = Invoke-Sync $sb

        (Test-Path -LiteralPath $dir) | Should Be $false
        (Test-Path -LiteralPath (Join-Path $sb.Claude "skills\cross-loop\SKILL.md")) | Should Be $true
        ($out -match "^REMOVED\s+skill/$retired$") | Should Not BeNullOrEmpty
    }

    It "si la skill retirada es un junction, saca solo el link y no borra el destino" {
        $sb = New-Sandbox
        $retired = Get-RetiredSkillName
        $target = Join-Path $sb.Root "copia-de-desarrollo"
        New-Item -ItemType Directory -Path $target -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $target "SKILL.md"), "no borrar")
        New-Item -ItemType Directory -Path (Join-Path $sb.Claude "skills") -Force | Out-Null
        $link = Join-Path $sb.Claude "skills\$retired"
        New-Item -ItemType Junction -Path $link -Value $target | Out-Null

        $out = Invoke-Sync $sb

        (Test-Path -LiteralPath $link) | Should Be $false
        [System.IO.File]::ReadAllText((Join-Path $target "SKILL.md")) | Should Be "no borrar"
        ($out -match "^REMOVED\s+skill/$retired$") | Should Not BeNullOrEmpty
    }

    It "si la skill retirada es un junction cuyo destino ya no existe, igual lo saca" {
        $sb = New-Sandbox
        $retired = Get-RetiredSkillName
        $target = Join-Path $sb.Root "copia-borrada"
        New-Item -ItemType Directory -Path $target -Force | Out-Null
        New-Item -ItemType Directory -Path (Join-Path $sb.Claude "skills") -Force | Out-Null
        $link = Join-Path $sb.Claude "skills\$retired"
        New-Item -ItemType Junction -Path $link -Value $target | Out-Null
        Remove-Item -LiteralPath $target -Recurse -Force

        $out = Invoke-Sync $sb

        $left = @(Get-ChildItem -LiteralPath (Join-Path $sb.Claude "skills") -Force | Where-Object { $_.Name -eq $retired })
        $left.Count | Should Be 0
        ($out -match "^REMOVED\s+skill/$retired$") | Should Not BeNullOrEmpty
    }

    It "si la skill retirada no está instalada, no informa nada ni avisa" {
        $sb = New-Sandbox

        $out = Invoke-Sync $sb

        ($out -match '^REMOVED') | Should BeNullOrEmpty
        ($out -match "^WARN.*$(Get-RetiredSkillName)") | Should BeNullOrEmpty
        ($out -match '^Resumen: .* 0 retirados') | Should Not BeNullOrEmpty
    }

    It "la segunda corrida no informa retiros" {
        $sb = New-Sandbox
        New-InstalledSkill $sb (Get-RetiredSkillName) | Out-Null
        Invoke-Sync $sb | Out-Null

        $out = Invoke-Sync $sb

        ($out -match '^REMOVED') | Should BeNullOrEmpty
    }

    It "no toca una skill instalada que no está en la lista, aunque no exista en el repo" {
        $sb = New-Sandbox
        $foreign = New-InstalledSkill $sb "skill-de-otra-fuente"
        $before = Get-Bytes (Join-Path $foreign "SKILL.md")

        $out = Invoke-Sync $sb

        (Get-Bytes (Join-Path $foreign "SKILL.md")) | Should Be $before
        ($out -match 'skill-de-otra-fuente') | Should BeNullOrEmpty
    }

    It "con -DryRun anuncia el retiro sin borrar nada" {
        $sb = New-Sandbox
        $retired = Get-RetiredSkillName
        $dir = New-InstalledSkill $sb $retired

        $out = Invoke-Sync $sb -DryRun

        (Test-Path -LiteralPath (Join-Path $dir "SKILL.md")) | Should Be $true
        ($out -match "^REMOVED\s+skill/$retired$") | Should Not BeNullOrEmpty
    }

    It "saca de skills.json la entrada de la skill retirada, con backup, y T3 recibe la copia sin ella" {
        $sb = New-Sandbox
        $dest = New-Provider $sb
        $retired = Get-RetiredSkillName
        $pluginFwd = $sb.Plugin -replace '\\', '/'
        $retiredFwd = (Join-Path $sb.Claude "skills\$retired") -replace '\\', '/'
        # Misma skill en otra carpeta: no la instaló mstack, se queda.
        $otherFwd = (Join-Path $sb.Root ".agents\skills\$retired") -replace '\\', '/'
        New-Item -ItemType Directory -Path $otherFwd -Force | Out-Null
        $json = "{`"entries`":[{`"path`":`"$pluginFwd`"},{`"path`":`"$retiredFwd/`"},{`"path`":`"$otherFwd`"}]}"
        [System.IO.File]::WriteAllText($sb.SkillsJson, $json)

        $out = Invoke-Sync $sb

        $paths = @(([System.IO.File]::ReadAllText($sb.SkillsJson) | ConvertFrom-Json).entries | ForEach-Object { $_.path })
        ($paths -join '|') | Should Be "$pluginFwd|$otherFwd"
        [System.IO.File]::ReadAllText("$($sb.SkillsJson).bak") | Should Be $json
        (Get-Bytes $dest) | Should Be (Get-Bytes $sb.SkillsJson)
        ($out -match "^REMOVED\s+antigravity/skills\.json: skill/$retired$") | Should Not BeNullOrEmpty
        ($out -match '^WARN.*la ruta no existe') | Should BeNullOrEmpty
    }

    It "si queda una sola entrada, entries sigue siendo una lista y la segunda corrida no lo toca" {
        $sb = New-Sandbox
        $pluginFwd = $sb.Plugin -replace '\\', '/'
        $retiredFwd = (Join-Path $sb.Claude ("skills\" + (Get-RetiredSkillName))) -replace '\\', '/'
        [System.IO.File]::WriteAllText($sb.SkillsJson, "{`"entries`":[{`"path`":`"$pluginFwd`"},{`"path`":`"$retiredFwd`"}]}")
        Invoke-Sync $sb | Out-Null
        $afterFirst = Get-Bytes $sb.SkillsJson

        $out = Invoke-Sync $sb

        [System.IO.File]::ReadAllText($sb.SkillsJson) | Should Match '"entries":\s*\['
        (Get-Bytes $sb.SkillsJson) | Should Be $afterFirst
        ($out -match '^REMOVED') | Should BeNullOrEmpty
        ($out -match '^UNCHANGED\s+antigravity/skills\.json') | Should Not BeNullOrEmpty
    }
}

# Repo falso en TestDrive con la copia de sync.ps1 en scripts\: el script toma
# como origen el skills\ que está al lado. Así cada test arma el árbol que
# necesita sin tocar el repo real. Cada skill va como "categoría/nombre".
function New-FakeRepo {
    param([string[]]$Skills = @(), [string[]]$Retired = @())
    $repo = Join-Path $TestDrive ("repo-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path (Join-Path $repo "scripts") -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $repo "skills") -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $repo "config") -Force | Out-Null
    Copy-Item -LiteralPath $SyncScript -Destination (Join-Path $repo "scripts\sync.ps1")
    [System.IO.File]::WriteAllText((Join-Path $repo "config\retired-skills.txt"), ($Retired -join "`n"))
    [System.IO.File]::WriteAllText((Join-Path $repo "config\CLAUDE.md"), "# CLAUDE.md de prueba`n")
    $fake = @{ Root = $repo; Script = (Join-Path $repo "scripts\sync.ps1") }
    foreach ($skill in $Skills) { New-FakeSkill $fake $skill | Out-Null }
    return $fake
}

# Crea skills\<RelPath>\SKILL.md en el repo falso y devuelve la carpeta.
function New-FakeSkill {
    param($Repo, [string]$RelPath)
    $dir = Join-Path $Repo.Root ("skills\" + ($RelPath -replace '/', '\'))
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $name = Split-Path -Leaf $dir
    [System.IO.File]::WriteAllText((Join-Path $dir "SKILL.md"), "---`nname: $name`n---`n")
    return $dir
}

# Corre el sync del repo falso y devuelve el mensaje con que abortó ($null si no abortó).
function Get-SyncError {
    param($Sandbox, $Repo)
    try {
        Invoke-Sync $Sandbox -Script $Repo.Script | Out-Null
        return $null
    }
    catch {
        return $_.Exception.Message
    }
}

Describe "sync.ps1: skills por categoría en el repo, instaladas planas" {

    It "instala plana cada skill de cada categoría, sin crear carpetas de categoría" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa", "design/beta"

        $out = Invoke-Sync $sb -Script $repo.Script

        $installed = Join-Path $sb.Claude "skills"
        (Get-Bytes (Join-Path $installed "alfa\SKILL.md")) | Should Be (Get-Bytes (Join-Path $repo.Root "skills\workflow\alfa\SKILL.md"))
        (Get-Bytes (Join-Path $installed "beta\SKILL.md")) | Should Be (Get-Bytes (Join-Path $repo.Root "skills\design\beta\SKILL.md"))
        (Test-Path -LiteralPath (Join-Path $installed "workflow")) | Should Be $false
        (Test-Path -LiteralPath (Join-Path $installed "design")) | Should Be $false
        ($out -match '^ADDED\s+skill/alfa$') | Should Not BeNullOrEmpty
        ($out -match '^ADDED\s+skill/beta$') | Should Not BeNullOrEmpty
    }

    It "copia byte a byte los archivos de la skill, subcarpetas incluidas" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "design/beta"
        $refs = Join-Path $repo.Root "skills\design\beta\refs"
        New-Item -ItemType Directory -Path $refs -Force | Out-Null
        # CRLF, BOM y un enlace ../ entre hermanas: nada se reescribe al instalar.
        $bytes = [byte[]](0xEF, 0xBB, 0xBF) + [System.Text.Encoding]::UTF8.GetBytes("Ver [oficio](../../otra/oficio.md) — ñ`r`n")
        [System.IO.File]::WriteAllBytes((Join-Path $refs "nota.md"), $bytes)

        Invoke-Sync $sb -Script $repo.Script | Out-Null

        (Get-Bytes (Join-Path $sb.Claude "skills\beta\refs\nota.md")) | Should Be ($bytes -join ',')
    }

    It "la segunda corrida reporta UNCHANGED y un cambio en el repo reporta UPDATED" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa", "design/beta"
        Invoke-Sync $sb -Script $repo.Script | Out-Null

        $again = Invoke-Sync $sb -Script $repo.Script
        $edited = Join-Path $repo.Root "skills\design\beta\SKILL.md"
        [System.IO.File]::WriteAllText($edited, "---`nname: beta`n---`nnuevo`n")
        $after = Invoke-Sync $sb -Script $repo.Script

        ($again -match '^UNCHANGED\s+skill/alfa$') | Should Not BeNullOrEmpty
        ($again -match '^UNCHANGED\s+skill/beta$') | Should Not BeNullOrEmpty
        ($after -match '^UPDATED\s+skill/beta$') | Should Not BeNullOrEmpty
        ($after -match '^UNCHANGED\s+skill/alfa$') | Should Not BeNullOrEmpty
        (Get-Bytes (Join-Path $sb.Claude "skills\beta\SKILL.md")) | Should Be (Get-Bytes $edited)
    }

    It "ignora los archivos sueltos de una categoría y de skills\ sin avisar" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "design/beta"
        [System.IO.File]::WriteAllText((Join-Path $repo.Root "skills\design\README.md"), "# Diseño`n")
        [System.IO.File]::WriteAllText((Join-Path $repo.Root "skills\LEEME.md"), "# Skills`n")

        $out = Invoke-Sync $sb -Script $repo.Script

        $installed = @(Get-ChildItem -LiteralPath (Join-Path $sb.Claude "skills") -Force | ForEach-Object { $_.Name })
        ($installed -join '|') | Should Be "beta"
        ($out -match 'README|LEEME') | Should BeNullOrEmpty
        ($out -match '^WARN\s+skills/') | Should BeNullOrEmpty
    }

    It "avisa de una carpeta de categoría sin SKILL.md, no la instala y sigue" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "design/beta"
        $draft = Join-Path $repo.Root "skills\design\borradores"
        New-Item -ItemType Directory -Path $draft -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $draft "idea.md"), "idea`n")

        $out = Invoke-Sync $sb -Script $repo.Script

        (Test-Path -LiteralPath (Join-Path $sb.Claude "skills\borradores")) | Should Be $false
        (Test-Path -LiteralPath (Join-Path $sb.Claude "skills\beta\SKILL.md")) | Should Be $true
        ($out -match '^WARN\s+skills/design/borradores: no tiene SKILL\.md; no se instala$') | Should Not BeNullOrEmpty
        ($out -match '^Resumen: .* [1-9]\d* avisos') | Should Not BeNullOrEmpty
    }

    It "retira una skill de la lista que no está en ninguna categoría" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "design/beta" -Retired "vieja"
        $dir = New-InstalledSkill $sb "vieja"

        $out = Invoke-Sync $sb -Script $repo.Script

        (Test-Path -LiteralPath $dir) | Should Be $false
        ($out -match '^REMOVED\s+skill/vieja$') | Should Not BeNullOrEmpty
    }

    It "no retira una skill de la lista que sigue publicada en alguna categoría" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa", "security/vieja" -Retired "vieja"

        $out = Invoke-Sync $sb -Script $repo.Script

        (Test-Path -LiteralPath (Join-Path $sb.Claude "skills\vieja\SKILL.md")) | Should Be $true
        ($out -match "^WARN\s+retired-skills\.txt: 'vieja' sigue en skills/security/vieja; no se retira$") | Should Not BeNullOrEmpty
        ($out -match '^REMOVED') | Should BeNullOrEmpty
    }
}

Describe "sync.ps1: aborta sin tocar el destino si el árbol de skills no es válido" {

    # Cada caso deja el destino como estaba: ni skills\ nueva, ni GEMINI.md, ni
    # skills.json reescrito, y la skill ya instalada intacta.
    $cases = @(
        @{ Name = "nombre repetido entre categorías"; Skills = @("workflow/alfa", "design/alfa"); Expect = "skills/design/alfa.*skills/workflow/alfa" }
        @{ Name = "SKILL.md en la raíz de skills"; Skills = @("workflow/alfa", "."); Expect = "skills/SKILL\.md" }
        @{ Name = "SKILL.md en el nivel 1 (la categoría)"; Skills = @("workflow/alfa", "design"); Expect = "skills/design/SKILL\.md" }
        @{ Name = "SKILL.md en el nivel 3"; Skills = @("workflow/alfa", "design/grupo/gamma"); Expect = "skills/design/grupo/gamma/SKILL\.md" }
        @{ Name = "SKILL.md dentro de una skill válida"; Skills = @("workflow/alfa", "workflow/alfa/sub"); Expect = "skills/workflow/alfa/sub/SKILL\.md" }
    )

    foreach ($case in $cases) {
        It "aborta ante $($case.Name)" {
            $sb = New-Sandbox
            $repo = New-FakeRepo -Skills $case.Skills
            $jsonBefore = Get-Bytes $sb.SkillsJson

            $err = Get-SyncError $sb $repo

            $err | Should Match $case.Expect
            $err | Should Match 'no se tocó'
            (Test-Path -LiteralPath (Join-Path $sb.Claude "skills")) | Should Be $false
            (Test-Path -LiteralPath $sb.GeminiMd) | Should Be $false
            (Get-Bytes $sb.SkillsJson) | Should Be $jsonBefore
        }
    }

    It "deja intacta una skill ya instalada y lista todos los problemas juntos" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa", "design/alfa", "security"
        $installed = New-InstalledSkill $sb "alfa"
        $before = Get-Bytes (Join-Path $installed "SKILL.md")

        $err = Get-SyncError $sb $repo

        $err | Should Match "alfa"
        $err | Should Match "skills/security/SKILL\.md"
        (Get-Bytes (Join-Path $installed "SKILL.md")) | Should Be $before
    }

    It "con -DryRun también aborta" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa", "design/alfa"
        $err = $null

        try { Invoke-Sync $sb -Script $repo.Script -DryRun | Out-Null } catch { $err = $_.Exception.Message }

        $err | Should Match "alfa"
    }
}

# Crea agents\<Name>.md en el repo falso y devuelve la ruta.
function New-FakeAgent {
    param($Repo, [string]$Name, [string]$Body = "cuerpo")
    $dir = Join-Path $Repo.Root "agents"
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $file = Join-Path $dir "$Name.md"
    [System.IO.File]::WriteAllText($file, "---`nname: $Name`n---`n$Body`n")
    return $file
}

# Deja un agente ya instalado en ~/.claude/agents y devuelve la ruta.
function New-InstalledAgent {
    param($Sandbox, [string]$Name, [string]$Content)
    $dir = Join-Path $Sandbox.Claude "agents"
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $file = Join-Path $dir "$Name.md"
    [System.IO.File]::WriteAllText($file, $Content)
    return $file
}

Describe "sync.ps1: instala los agentes de agents\" {

    It "instala advisor y scout del repo real, byte a byte" {
        $sb = New-Sandbox

        $out = Invoke-Sync $sb

        foreach ($name in "advisor", "scout") {
            $source = Join-Path (Split-Path -Parent $PSScriptRoot) "agents\$name.md"
            (Get-Bytes (Join-Path $sb.Claude "agents\$name.md")) | Should Be (Get-Bytes $source)
            ($out -match "^ADDED\s+agent/$name$") | Should Not BeNullOrEmpty
        }
    }

    It "la segunda corrida reporta UNCHANGED y no deja backup" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa"
        New-FakeAgent $repo "revisor" | Out-Null
        Invoke-Sync $sb -Script $repo.Script | Out-Null

        $out = Invoke-Sync $sb -Script $repo.Script

        ($out -match '^UNCHANGED\s+agent/revisor$') | Should Not BeNullOrEmpty
        (Test-Path -LiteralPath (Join-Path $sb.Claude "agents\revisor.md.bak")) | Should Be $false
    }

    It "reemplaza una versión distinta y guarda la anterior en .md.bak" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa"
        $source = New-FakeAgent $repo "revisor"
        $dest = New-InstalledAgent $sb "revisor" "versión de otra fuente"

        $out = Invoke-Sync $sb -Script $repo.Script

        (Get-Bytes $dest) | Should Be (Get-Bytes $source)
        [System.IO.File]::ReadAllText("$dest.bak") | Should Be "versión de otra fuente"
        ($out -match '^UPDATED\s+agent/revisor \(backup: revisor\.md\.bak\)$') | Should Not BeNullOrEmpty
    }

    It "no toca ni nombra un agente instalado que no está en el repo" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa"
        New-FakeAgent $repo "revisor" | Out-Null
        $foreign = New-InstalledAgent $sb "ajeno" "no tocar"

        $out = Invoke-Sync $sb -Script $repo.Script

        [System.IO.File]::ReadAllText($foreign) | Should Be "no tocar"
        (Test-Path -LiteralPath "$foreign.bak") | Should Be $false
        ($out -match 'ajeno') | Should BeNullOrEmpty
    }

    It "con -DryRun anuncia los cambios sin escribir" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa"
        New-FakeAgent $repo "nuevo" | Out-Null
        New-FakeAgent $repo "revisor" | Out-Null
        $dest = New-InstalledAgent $sb "revisor" "vieja"

        $out = Invoke-Sync $sb -Script $repo.Script -DryRun

        ($out -match '^ADDED\s+agent/nuevo$') | Should Not BeNullOrEmpty
        ($out -match '^UPDATED\s+agent/revisor') | Should Not BeNullOrEmpty
        (Test-Path -LiteralPath (Join-Path $sb.Claude "agents\nuevo.md")) | Should Be $false
        [System.IO.File]::ReadAllText($dest) | Should Be "vieja"
        (Test-Path -LiteralPath "$dest.bak") | Should Be $false
    }

    It "con -DryRun y sin carpeta de agentes instalada, no la crea" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa"
        New-FakeAgent $repo "revisor" | Out-Null

        Invoke-Sync $sb -Script $repo.Script -DryRun | Out-Null

        (Test-Path -LiteralPath (Join-Path $sb.Claude "agents")) | Should Be $false
    }

    It "un repo sin carpeta agents termina el sync y no crea la del destino" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa"

        $out = Invoke-Sync $sb -Script $repo.Script

        ($out -match '^Resumen:') | Should Not BeNullOrEmpty
        (Test-Path -LiteralPath (Join-Path $sb.Claude "agents")) | Should Be $false
    }

    It "si el árbol de skills no es válido, tampoco instala agentes" {
        $sb = New-Sandbox
        $repo = New-FakeRepo -Skills "workflow/alfa", "design/alfa"
        New-FakeAgent $repo "revisor" | Out-Null

        $err = Get-SyncError $sb $repo

        $err | Should Match "alfa"
        (Test-Path -LiteralPath (Join-Path $sb.Claude "agents")) | Should Be $false
    }
}
