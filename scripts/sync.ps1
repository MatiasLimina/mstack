<#
.SYNOPSIS
Sincroniza las skills, los agentes y el CLAUDE.md global de mstack hacia ~/.claude/.

.DESCRIPTION
Copia cada skill de skills\<categoría>\<nombre> a <TargetRoot>\skills\<nombre>,
plana y byte a byte (reemplazando la carpeta de forma limpia sin tocar skills
de terceros), copia cada agents\<nombre>.md a <TargetRoot>\agents\ (backup en
<nombre>.md.bak si el instalado era distinto; los agentes de otras fuentes no
se tocan), y actualiza <TargetRoot>\CLAUDE.md desde config\CLAUDE.md
haciendo backup previo en CLAUDE.md.bak cuando hay cambios.

Antes de escribir nada valida el árbol de skills\ (ADR-0004): si hay un
SKILL.md fuera de skills\<categoría>\<skill>\ o un nombre de skill repetido
entre categorías, aborta con la lista de problemas y no toca el destino. Los
archivos sueltos de una categoría (su README.md) no se instalan; una carpeta de
categoría sin SKILL.md tampoco, y se avisa (WARN).

AVISO: cada skill de mstack instalada en ~/.claude/skills/ se reemplaza entera
en cada sincronización, así que lo que edites a mano ahí se pierde. Las
ediciones van en el repo de mstack. Las skills de otras fuentes no se tocan.

Las skills que mstack dejó de publicar (config\retired-skills.txt) se borran de
<TargetRoot>\skills y del skills.json de Antigravity (REMOVED en la salida).
Solo las de esa lista: una skill instalada que no está en el repo no se toca.

.PARAMETER TargetRoot
Carpeta destino de Claude Code. Por defecto: "$env:USERPROFILE\.claude".

.PARAMETER DryRun
Muestra qué cambiaría sin modificar ningún archivo.

.PARAMETER SkipClaudeMd
Sincroniza las skills y los agentes, y deja intacto el CLAUDE.md global.

.PARAMETER AntigravitySkillsJson
skills.json de Antigravity (donde corre Gemini Neon). Sus entradas del plugin
mattpocock-skills llevan la versión en la ruta y Claude Code borra la versión
vieja al actualizar el plugin: el script las reapunta a la versión instalada más
nueva (backup en skills.json.bak) y avisa de toda entrada cuya ruta no exista.
Por defecto: "$env:USERPROFILE\.gemini\config\skills.json". Si no existe, se omite.

.PARAMETER T3AntigravityProvidersDir
Carpeta donde T3 Code arma un home aislado por cada provider de Antigravity
(<hash>\config\). T3 no lee ~/.gemini/config/skills.json: el script copia ahí
el skills.json ya reapuntado (backup en skills.json.bak si la copia difería).
Por defecto: "$env:USERPROFILE\.t3\userdata\providers\antigravity". Si no
existe o no tiene providers, se omite con un aviso.

.PARAMETER GeminiMd
GEMINI.md global de Gemini. El script mantiene ahí un bloque entre marcadores
BEGIN/END MSTACK con config\CLAUDE.md y un preámbulo para Neon, sin tocar el
resto del archivo (backup en GEMINI.md.bak si cambia). T3 Code lo recopia a su
provider de Antigravity en cada hilo nuevo. Si el bloque está desactualizado,
reemplaza solo el tramo entre marcadores; si los marcadores no cuadran, avisa y
no toca el archivo. Por defecto:
"$env:USERPROFILE\.gemini\GEMINI.md". Si no existe, se crea solo con el bloque.

.PARAMETER SkipAntigravity
No toca el skills.json de Antigravity, sus copias en T3 Code ni el GEMINI.md.
#>
[CmdletBinding()]
param(
    [string]$TargetRoot = (Join-Path $env:USERPROFILE ".claude"),
    [switch]$DryRun,
    [switch]$SkipClaudeMd,
    [string]$AntigravitySkillsJson = (Join-Path $env:USERPROFILE ".gemini\config\skills.json"),
    [string]$T3AntigravityProvidersDir = (Join-Path $env:USERPROFILE ".t3\userdata\providers\antigravity"),
    [string]$GeminiMd = (Join-Path $env:USERPROFILE ".gemini\GEMINI.md"),
    [switch]$SkipAntigravity
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$SourceSkillsDir = Join-Path $RepoRoot "skills"
$SourceAgentsDir = Join-Path $RepoRoot "agents"
$SourceClaudeMd = Join-Path (Join-Path $RepoRoot "config") "CLAUDE.md"
$TargetSkillsDir = Join-Path $TargetRoot "skills"
$TargetAgentsDir = Join-Path $TargetRoot "agents"
$TargetClaudeMd = Join-Path $TargetRoot "CLAUDE.md"
$TargetClaudeBackup = Join-Path $TargetRoot "CLAUDE.md.bak"
$RetiredSkillsFile = Join-Path (Join-Path $RepoRoot "config") "retired-skills.txt"

if (-not (Test-Path -LiteralPath $SourceSkillsDir -PathType Container)) {
    throw "No se encontró la carpeta de skills en: $SourceSkillsDir"
}

if (-not $SkipClaudeMd -and -not (Test-Path -LiteralPath $SourceClaudeMd -PathType Leaf)) {
    throw "No se encontró config\CLAUDE.md en: $SourceClaudeMd"
}

function Get-DirectoryManifest {
    param([Parameter(Mandatory)][string]$RootPath)

    $resolvedRoot = (Resolve-Path -LiteralPath $RootPath).Path.TrimEnd('\', '/')
    $files = @(Get-ChildItem -LiteralPath $resolvedRoot -Recurse -File -Force)
    $manifest = @{}

    foreach ($file in $files) {
        $rel = $file.FullName.Substring($resolvedRoot.Length).TrimStart('\', '/') -replace '\\', '/'
        $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
        $manifest[$rel] = $hash
    }

    return $manifest
}

function Test-DirectoryEqual {
    param(
        [Parameter(Mandatory)][string]$SourceDir,
        [Parameter(Mandatory)][string]$DestDir
    )

    if (-not (Test-Path -LiteralPath $DestDir -PathType Container)) {
        return $false
    }

    $srcManifest = Get-DirectoryManifest -RootPath $SourceDir
    $dstManifest = Get-DirectoryManifest -RootPath $DestDir

    if ($srcManifest.Count -ne $dstManifest.Count) {
        return $false
    }

    foreach ($key in $srcManifest.Keys) {
        if (-not $dstManifest.ContainsKey($key)) {
            return $false
        }
        if ($srcManifest[$key] -ne $dstManifest[$key]) {
            return $false
        }
    }

    return $true
}

function Copy-SkillDirectory {
    param(
        [Parameter(Mandatory)][string]$SourceDir,
        [Parameter(Mandatory)][string]$DestDir
    )

    $parentDir = Split-Path -Parent $DestDir
    $leafName = Split-Path -Leaf $DestDir
    $stagingDir = Join-Path $parentDir ".mstack-sync-tmp-$leafName-$PID"

    if (Test-Path -LiteralPath $stagingDir) {
        Remove-Item -LiteralPath $stagingDir -Recurse -Force
    }

    try {
        Copy-Item -LiteralPath $SourceDir -Destination $stagingDir -Recurse -Force
        if (Test-Path -LiteralPath $DestDir) {
            Remove-Item -LiteralPath $DestDir -Recurse -Force
        }
        Move-Item -LiteralPath $stagingDir -Destination $DestDir
    }
    finally {
        if (Test-Path -LiteralPath $stagingDir) {
            Remove-Item -LiteralPath $stagingDir -Recurse -Force
        }
    }
}

function Get-SourceSkills {
    # Descubre las skills de skills\<categoría>\<skill>\ y valida el árbol entero
    # antes de que el sync escriba algo. Un SKILL.md fuera del nivel 2 o un nombre
    # repetido entre categorías abortan con todos los problemas juntos: instalar
    # medio árbol, o la skill de una categoría pisando a la de otra, rompería la
    # instalación plana. Devuelve Skills (Name, FullName, RelPath, por nombre) y
    # Warnings (carpetas de categoría sin SKILL.md, que no se instalan).
    param(
        [Parameter(Mandatory)][string]$SkillsDir,
        [Parameter(Mandatory)][string]$TargetRoot
    )

    $root = (Resolve-Path -LiteralPath $SkillsDir).ProviderPath.TrimEnd('\', '/')
    $relPath = { param([string]$Path) "skills/" + ($Path.Substring($root.Length).TrimStart('\', '/') -replace '\\', '/') }
    $problems = @()
    $warnings = @()

    foreach ($file in @(Get-ChildItem -LiteralPath $root -Recurse -File -Force -Filter "SKILL.md")) {
        $depth = @($file.FullName.Substring($root.Length).TrimStart('\', '/') -split '[\\/]').Count
        if ($depth -ne 3) {
            $problems += "SKILL.md fuera del nivel 2 (skills/<categoría>/<skill>/): {0}" -f (& $relPath $file.FullName)
        }
    }

    # Nombre -> carpetas que lo usan. Sin distinguir mayúsculas, como el destino en Windows.
    $byName = @{}
    foreach ($category in @(Get-ChildItem -LiteralPath $root -Directory -Force | Sort-Object Name)) {
        foreach ($dir in @(Get-ChildItem -LiteralPath $category.FullName -Directory -Force | Sort-Object Name)) {
            if (-not (Test-Path -LiteralPath (Join-Path $dir.FullName "SKILL.md") -PathType Leaf)) {
                $warnings += "{0}: no tiene SKILL.md; no se instala" -f (& $relPath $dir.FullName)
                continue
            }
            if (-not $byName.ContainsKey($dir.Name)) { $byName[$dir.Name] = @() }
            $byName[$dir.Name] += [pscustomobject]@{
                Name     = $dir.Name
                FullName = $dir.FullName
                RelPath  = (& $relPath $dir.FullName)
            }
        }
    }

    $skills = @()
    foreach ($name in @($byName.Keys | Sort-Object)) {
        $found = @($byName[$name])
        if ($found.Count -gt 1) {
            $problems += "skill '{0}' repetida entre categorías: {1}" -f $name, (($found | ForEach-Object { $_.RelPath }) -join " y ")
        }
        else {
            $skills += $found[0]
        }
    }

    if ($problems.Count -gt 0) {
        throw ("El árbol de skills/ no es válido; no se tocó {0}:`n{1}" -f $TargetRoot, (($problems | ForEach-Object { "  - $_" }) -join "`n"))
    }

    return @{ Skills = $skills; Warnings = $warnings }
}

function Get-RetiredSkills {
    # Nombres de config\retired-skills.txt, uno por línea; las líneas con # se ignoran.
    param([Parameter(Mandatory)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return @()
    }
    return @(Get-Content -LiteralPath $Path -Encoding UTF8 |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ -and -not $_.StartsWith('#') })
}

function Get-LatestPluginVersionDir {
    param([Parameter(Mandatory)][string]$PluginCacheDir)

    if (-not (Test-Path -LiteralPath $PluginCacheDir -PathType Container)) {
        return $null
    }

    $latest = Get-ChildItem -LiteralPath $PluginCacheDir -Directory |
        Where-Object { $_.Name -match '^\d+(\.\d+){1,3}$' } |
        Sort-Object { [version]$_.Name } -Descending |
        Select-Object -First 1

    return $latest
}

function Sync-AntigravitySkillsJson {
    # Reapunta las entradas del plugin de Matt en el skills.json de Antigravity a la
    # versión instalada más nueva y saca las que apuntan a una skill retirada. Nunca
    # agrega entradas ni borra otras, y ante un archivo inesperado avisa y sigue: el
    # resto del sync ya corrió y no debe abortar.
    param(
        [Parameter(Mandatory)][string]$SkillsJsonPath,
        [Parameter(Mandatory)][string]$PluginCacheDir,
        [Parameter(Mandatory)][hashtable]$Counts,
        # Nombre de skill retirada -> ruta absoluta donde la instalaba el sync. Solo
        # sale la entrada que apunta exactamente ahí: la misma skill en otra carpeta
        # no la instaló mstack.
        [hashtable]$RetiredSkillPaths = @{},
        # Lo que necesita la copia hacia T3 Code: Result.Invalid si el archivo no
        # es un JSON con 'entries', y en DryRun Result.PendingJson con el contenido
        # que el reapunte habría escrito.
        [hashtable]$Result = @{},
        [switch]$DryRun
    )

    # Los métodos .NET resuelven rutas relativas contra otro directorio que PowerShell.
    $SkillsJsonPath = (Resolve-Path -LiteralPath $SkillsJsonPath).ProviderPath
    $pluginPathPattern = '(?i)/plugins/cache/mattpocock/mattpocock-skills/[^/]+/skills/([^/]+)/?$'

    try {
        $config = [System.IO.File]::ReadAllText($SkillsJsonPath) | ConvertFrom-Json
    }
    catch {
        $config = $null
    }
    $entriesProperty = if ($null -ne $config) { $config.PSObject.Properties['entries'] } else { $null }
    if ($null -eq $entriesProperty) {
        $Counts.Skipped++
        $Counts.Warnings++
        Write-Output "WARN      antigravity: skills.json no es un JSON con 'entries'; no se tocó ($SkillsJsonPath)"
        $Result.Invalid = $true
        return
    }

    # Solo las entradas con un path de texto no vacío; el resto se avisa y se deja como está.
    $pathEntries = @()
    foreach ($entry in @($entriesProperty.Value)) {
        $pathProperty = if ($entry -is [psobject]) { $entry.PSObject.Properties['path'] } else { $null }
        if ($null -eq $pathProperty -or [string]::IsNullOrWhiteSpace([string]$pathProperty.Value)) {
            $Counts.Warnings++
            Write-Output "WARN      antigravity: entrada sin 'path' en skills.json; se deja como está"
            continue
        }
        $pathEntries += $entry
    }

    # Rutas comparadas con / y sin barra final, sin importar mayúsculas (Windows).
    $pathKey = { param([string]$Path) ($Path -replace '\\', '/').TrimEnd('/').ToLowerInvariant() }
    $retiredByPath = @{}
    foreach ($name in $RetiredSkillPaths.Keys) {
        $retiredByPath[(& $pathKey $RetiredSkillPaths[$name])] = $name
    }
    $keptEntries = @()
    $removedEntries = @()
    foreach ($entry in $pathEntries) {
        $key = & $pathKey $entry.path
        if ($retiredByPath.ContainsKey($key)) {
            $removedEntries += $entry
            $Counts.Removed++
            Write-Output ("REMOVED   antigravity/skills.json: skill/{0}" -f $retiredByPath[$key])
        }
        else {
            $keptEntries += $entry
        }
    }
    if ($removedEntries.Count -gt 0) {
        # Se filtra la lista original para conservar también las entradas sin 'path'.
        # -notcontains compara estos objetos por referencia, no por contenido.
        $config.entries = @(@($entriesProperty.Value) | Where-Object { $removedEntries -notcontains $_ })
    }
    $pathEntries = $keptEntries
    $pathsOnDisk = @($pathEntries | ForEach-Object { [string]$_.path })

    $latestDir = Get-LatestPluginVersionDir -PluginCacheDir $PluginCacheDir
    $repointed = $false

    if ($null -eq $latestDir) {
        $Counts.Skipped++
        $Counts.Warnings++
        Write-Output "WARN      antigravity: el plugin mattpocock-skills no está instalado en $PluginCacheDir"
    }
    else {
        $latestDirFwd = $latestDir.FullName -replace '\\', '/'
        $pluginEntryCount = 0

        foreach ($entry in $pathEntries) {
            $pluginMatch = [regex]::Match([string]$entry.path, $pluginPathPattern)
            if (-not $pluginMatch.Success) { continue }
            $pluginEntryCount++
            $newPath = "$latestDirFwd/skills/$($pluginMatch.Groups[1].Value)"
            if ($entry.path -ne $newPath) {
                $entry.path = $newPath
                $repointed = $true
            }
        }

        if ($pluginEntryCount -eq 0) {
            $Counts.Warnings++
            Write-Output "WARN      antigravity: skills.json no tiene entradas del plugin mattpocock-skills; agregalas a mano si Neon las necesita"
        }
    }

    # Sin plugin no hay reapunte, pero una entrada retirada igual se saca.
    if ($repointed -or $removedEntries.Count -gt 0) {
        $json = $config | ConvertTo-Json -Depth 10
        if ($DryRun) {
            $Result.PendingJson = $json
        }
        else {
            Copy-Item -LiteralPath $SkillsJsonPath -Destination "$SkillsJsonPath.bak" -Force
            [System.IO.File]::WriteAllText($SkillsJsonPath, $json, (New-Object System.Text.UTF8Encoding $false))
        }
        $Counts.Updated++
        if ($repointed) {
            Write-Output ("UPDATED   antigravity/skills.json -> mattpocock-skills {0} (backup: skills.json.bak)" -f $latestDir.Name)
        }
        else {
            Write-Output "UPDATED   antigravity/skills.json (backup: skills.json.bak)"
        }
    }
    elseif ($null -ne $latestDir) {
        $Counts.Unchanged++
        Write-Output "UNCHANGED antigravity/skills.json"
    }

    # En DryRun no se escribió nada: el aviso describe las rutas tal como están hoy.
    $pathsToCheck = if ($DryRun) { $pathsOnDisk } else { @($pathEntries | ForEach-Object { [string]$_.path }) }
    foreach ($path in $pathsToCheck) {
        if (-not (Test-Path -LiteralPath $path -PathType Container)) {
            $Counts.Warnings++
            Write-Output ("WARN      antigravity: la ruta no existe: {0}" -f $path)
        }
    }
}

function Read-FileBytes {
    # Los métodos .NET resuelven rutas relativas contra otro directorio que PowerShell.
    param([Parameter(Mandatory)][string]$Path)
    # La coma evita que PowerShell desenrolle el byte[] (un archivo vacío daría $null).
    return , [System.IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $Path).ProviderPath)
}

function Sync-T3AntigravitySkillsJson {
    # Copia skills.json a la config de cada provider de Antigravity que arma T3 Code,
    # que no lee ~/.gemini/config/skills.json. Como el resto de Antigravity, ante un
    # problema avisa y sigue: un provider que falla no frena a los demás ni al sync.
    param(
        [Parameter(Mandatory)][string]$SourcePath,
        [Parameter(Mandatory)][string]$ProvidersDir,
        [Parameter(Mandatory)][hashtable]$Counts,
        # Contenido que SourcePath tendría tras el reapunte (solo en DryRun, cuando no se escribió).
        [AllowNull()][string]$PendingJson,
        [switch]$DryRun
    )

    # Un provider es una carpeta <hash> con config\ adentro (T3 la crea al arrancar Antigravity).
    $providers = @()
    if (Test-Path -LiteralPath $ProvidersDir -PathType Container) {
        $providers = @(Get-ChildItem -LiteralPath $ProvidersDir -Directory |
            Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName "config") -PathType Container })
    }
    if ($providers.Count -eq 0) {
        $Counts.Skipped++
        $Counts.Warnings++
        Write-Output "WARN      t3: no hay providers de Antigravity con config\ en $ProvidersDir; se omite (abrí Antigravity una vez en T3 Code y volvé a correr el sync)"
        return
    }

    $sourceBytes = if ($PendingJson) {
        (New-Object System.Text.UTF8Encoding $false).GetBytes($PendingJson)
    }
    else {
        Read-FileBytes -Path $SourcePath
    }

    foreach ($provider in $providers) {
        $dest = Join-Path (Join-Path $provider.FullName "config") "skills.json"
        $label = "t3/antigravity/{0}/skills.json" -f $provider.Name
        try {
            if (-not (Test-Path -LiteralPath $dest -PathType Leaf)) {
                if (-not $DryRun) {
                    Copy-Item -LiteralPath $SourcePath -Destination $dest -Force
                }
                $Counts.Added++
                Write-Output ("ADDED     {0}" -f $label)
            }
            elseif ([System.Linq.Enumerable]::SequenceEqual([byte[]](Read-FileBytes -Path $dest), [byte[]]$sourceBytes)) {
                # También cubre una copia que es hardlink al de ~/.gemini: ya ve el reapunte.
                $Counts.Unchanged++
                Write-Output ("UNCHANGED {0}" -f $label)
            }
            else {
                if (-not $DryRun) {
                    Copy-Item -LiteralPath $dest -Destination "$dest.bak" -Force
                    Copy-Item -LiteralPath $SourcePath -Destination $dest -Force
                }
                $Counts.Updated++
                Write-Output ("UPDATED   {0} (backup: skills.json.bak)" -f $label)
            }
        }
        catch {
            $Counts.Skipped++
            $Counts.Warnings++
            Write-Output ("WARN      t3: no se pudo actualizar {0}: {1}" -f $label, $_.Exception.Message)
        }
    }
}

# BEGIN se reconoce por prefijo: tolera que cambie el resto del encabezado.
$MstackBlockBeginPrefix = "<!-- BEGIN MSTACK"
$MstackBlockBegin = "$MstackBlockBeginPrefix — managed by mstack sync.ps1 -->"
$MstackBlockEnd = "<!-- END MSTACK -->"

function Get-MstackBlock {
    # Bloque para GEMINI.md: preámbulo para Neon + config\CLAUDE.md. Va sin BOM y
    # con finales LF, así no depende del core.autocrlf del clon.
    param([Parameter(Mandatory)][string]$ClaudeMdPath)

    $claudeMd = [System.IO.File]::ReadAllText($ClaudeMdPath).TrimStart([char]0xFEFF) -replace "`r`n", "`n"
    $preamble = @(
        "Estas son las instrucciones globales de mstack. Están escritas para Claude Code;"
        "vos sos Gemini (Antigravity). Aplicalas igual, con dos ajustes:"
        ""
        "- Lo que nombre herramientas, agentes o modelos que no tenés (``scout``, ``advisor``,"
        "  el tool ``Agent``, la tabla de modelos y effort) resolvelo vos mismo o ignoralo."
        "- Si no tenés las herramientas ``mem_*`` de engram, salteá la sección"
        "  ""Memoria (engram)"" y el protocolo de engram de este archivo."
    ) -join "`n"

    return "$MstackBlockBegin`n`n$preamble`n`n$($claudeMd.TrimEnd("`n"))`n`n$MstackBlockEnd`n"
}

function Sync-GeminiMd {
    # Mantiene el bloque de mstack en el GEMINI.md global de Gemini. No escribe las
    # copias de T3 Code: T3 las regenera desde este archivo en cada hilo nuevo.
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$ClaudeMdPath,
        [Parameter(Mandatory)][hashtable]$Counts,
        [switch]$DryRun
    )

    # Los métodos .NET resuelven rutas relativas contra otro directorio que PowerShell.
    $Path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
    $label = "gemini/GEMINI.md"
    $block = Get-MstackBlock -ClaudeMdPath $ClaudeMdPath
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        if (-not $DryRun) {
            $dir = Split-Path -Parent $Path
            if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
            }
            [System.IO.File]::WriteAllText($Path, $block, $utf8NoBom)
        }
        $Counts.Added++
        Write-Output ("ADDED     {0}" -f $label)
        return
    }

    $current = [System.IO.File]::ReadAllText($Path)

    $ordinal = [System.StringComparison]::Ordinal
    $beginCount = [regex]::Matches($current, [regex]::Escape($MstackBlockBeginPrefix)).Count
    $endCount = [regex]::Matches($current, [regex]::Escape($MstackBlockEnd)).Count

    if ($beginCount -eq 0 -and $endCount -eq 0) {
        # Sin bloque: va al final, separado del contenido previo por una línea en blanco.
        $separator = if ($current.Length -eq 0) { "" } elseif ($current.EndsWith("`n")) { "`n" } else { "`n`n" }
        $updated = $current + $separator + $block
    }
    else {
        # Se valida antes del UNCHANGED: un bloque al día no tapa un marcador suelto o un segundo bloque.
        $beginIdx = $current.IndexOf($MstackBlockBeginPrefix, $ordinal)
        $endIdx = $current.IndexOf($MstackBlockEnd, $ordinal)
        if ($beginCount -ne 1 -or $endCount -ne 1 -or $endIdx -lt $beginIdx) {
            # Marcadores que no cuadran: adivinar el tramo podría borrar contenido ajeno.
            $Counts.Skipped++
            $Counts.Warnings++
            Write-Output ("WARN      gemini: {0} tiene marcadores BEGIN/END MSTACK rotos; no se toca" -f $Path)
            return
        }

        # El bloque se arma con LF; un editor de Windows puede haber pasado el archivo a CRLF.
        if (($current -replace "`r`n", "`n").Contains($block)) {
            $Counts.Unchanged++
            Write-Output ("UNCHANGED {0}" -f $label)
            return
        }

        # Reemplaza de BEGIN a END inclusive, con el salto de línea que sigue a END.
        # Lo de antes y después queda byte por byte.
        $tail = $endIdx + $MstackBlockEnd.Length
        $rest = $current.Substring($tail)
        if ($rest.StartsWith("`r`n", $ordinal)) { $tail += 2 }
        elseif ($rest.StartsWith("`n", $ordinal)) { $tail += 1 }
        $updated = $current.Substring(0, $beginIdx) + $block + $current.Substring($tail)
    }

    if (-not $DryRun) {
        Copy-Item -LiteralPath $Path -Destination "$Path.bak" -Force
        [System.IO.File]::WriteAllText($Path, $updated, $utf8NoBom)
    }
    $Counts.Updated++
    Write-Output ("UPDATED   {0} (backup: GEMINI.md.bak)" -f $label)
}

$counts = @{
    Added     = 0
    Removed   = 0
    Updated   = 0
    Unchanged = 0
    Skipped   = 0
    Warnings  = 0
}

# Va antes de crear cualquier carpeta del destino: si el árbol no es válido, aborta sin tocarlo.
$sourceSkills = Get-SourceSkills -SkillsDir $SourceSkillsDir -TargetRoot $TargetRoot
$skillDirs = @($sourceSkills.Skills)
$publishedByName = @{}
foreach ($skill in $skillDirs) { $publishedByName[$skill.Name] = $skill }

foreach ($warning in $sourceSkills.Warnings) {
    $counts.Warnings++
    Write-Output ("WARN      {0}" -f $warning)
}

if (-not $DryRun) {
    if (-not (Test-Path -LiteralPath $TargetRoot -PathType Container)) {
        New-Item -ItemType Directory -Path $TargetRoot -Force | Out-Null
    }
    if (-not (Test-Path -LiteralPath $TargetSkillsDir -PathType Container)) {
        New-Item -ItemType Directory -Path $TargetSkillsDir -Force | Out-Null
    }
}

foreach ($skill in $skillDirs) {
    $destSkillDir = Join-Path $TargetSkillsDir $skill.Name

    if (-not (Test-Path -LiteralPath $destSkillDir -PathType Container)) {
        if (-not $DryRun) {
            Copy-SkillDirectory -SourceDir $skill.FullName -DestDir $destSkillDir
        }
        $counts.Added++
        Write-Output ("ADDED     skill/{0}" -f $skill.Name)
    }
    elseif (Test-DirectoryEqual -SourceDir $skill.FullName -DestDir $destSkillDir) {
        $counts.Unchanged++
        Write-Output ("UNCHANGED skill/{0}" -f $skill.Name)
    }
    else {
        if (-not $DryRun) {
            Copy-SkillDirectory -SourceDir $skill.FullName -DestDir $destSkillDir
        }
        $counts.Updated++
        Write-Output ("UPDATED   skill/{0}" -f $skill.Name)
    }
}

# Las skills que mstack dejó de publicar se borran de ~/.claude/skills. Solo las
# de la lista: una skill instalada que no está en el repo puede ser de otra fuente.
$retiredSkills = @()
foreach ($name in (Get-RetiredSkills -Path $RetiredSkillsFile)) {
    # Un nombre con / o .. borraría fuera de skills\; uno que se sigue publicando
    # borraría lo que se acaba de instalar. check-static.sh no deja llegar a esto.
    if ($name -cnotmatch '^[a-z0-9][a-z0-9-]*$') {
        $counts.Warnings++
        Write-Output ("WARN      retired-skills.txt: nombre inválido '{0}'; se ignora" -f $name)
        continue
    }
    if ($publishedByName.ContainsKey($name)) {
        $counts.Warnings++
        Write-Output ("WARN      retired-skills.txt: '{0}' sigue en {1}; no se retira" -f $name, $publishedByName[$name].RelPath)
        continue
    }
    $retiredSkills += $name
}
foreach ($name in $retiredSkills) {
    $installedDir = Join-Path $TargetSkillsDir $name
    if (-not (Test-Path -LiteralPath $installedDir)) { continue }
    if (-not $DryRun) {
        Remove-Item -LiteralPath $installedDir -Recurse -Force
    }
    $counts.Removed++
    Write-Output ("REMOVED   skill/{0}" -f $name)
}

# Cada agente es un archivo suelto. Solo se tocan los que publica mstack; como otra
# fuente puede haber instalado uno con el mismo nombre, el anterior queda en .bak.
$agentFiles = @()
if (Test-Path -LiteralPath $SourceAgentsDir -PathType Container) {
    $agentFiles = @(Get-ChildItem -LiteralPath $SourceAgentsDir -File -Filter "*.md" | Sort-Object Name)
}
if ($agentFiles.Count -gt 0 -and -not $DryRun -and -not (Test-Path -LiteralPath $TargetAgentsDir -PathType Container)) {
    New-Item -ItemType Directory -Path $TargetAgentsDir -Force | Out-Null
}
foreach ($agent in $agentFiles) {
    $destAgent = Join-Path $TargetAgentsDir $agent.Name

    if (-not (Test-Path -LiteralPath $destAgent -PathType Leaf)) {
        if (-not $DryRun) {
            Copy-Item -LiteralPath $agent.FullName -Destination $destAgent -Force
        }
        $counts.Added++
        Write-Output ("ADDED     agent/{0}" -f $agent.BaseName)
    }
    elseif ((Get-FileHash -LiteralPath $agent.FullName -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $destAgent -Algorithm SHA256).Hash) {
        $counts.Unchanged++
        Write-Output ("UNCHANGED agent/{0}" -f $agent.BaseName)
    }
    else {
        if (-not $DryRun) {
            Copy-Item -LiteralPath $destAgent -Destination "$destAgent.bak" -Force
            Copy-Item -LiteralPath $agent.FullName -Destination $destAgent -Force
        }
        $counts.Updated++
        Write-Output ("UPDATED   agent/{0} (backup: {1}.bak)" -f $agent.BaseName, $agent.Name)
    }
}

if ($SkipClaudeMd) {
    $counts.Skipped++
    Write-Output "SKIPPED   CLAUDE.md"
}
elseif (-not (Test-Path -LiteralPath $TargetClaudeMd -PathType Leaf)) {
    if (-not $DryRun) {
        Copy-Item -LiteralPath $SourceClaudeMd -Destination $TargetClaudeMd -Force
    }
    $counts.Added++
    Write-Output "ADDED     CLAUDE.md"
}
else {
    $srcHash = (Get-FileHash -LiteralPath $SourceClaudeMd -Algorithm SHA256).Hash
    $dstHash = (Get-FileHash -LiteralPath $TargetClaudeMd -Algorithm SHA256).Hash

    if ($srcHash -eq $dstHash) {
        $counts.Unchanged++
        Write-Output "UNCHANGED CLAUDE.md"
    }
    else {
        if (-not $DryRun) {
            Copy-Item -LiteralPath $TargetClaudeMd -Destination $TargetClaudeBackup -Force
            Copy-Item -LiteralPath $SourceClaudeMd -Destination $TargetClaudeMd -Force
        }
        $counts.Updated++
        Write-Output "UPDATED   CLAUDE.md (backup: CLAUDE.md.bak)"
    }
}

if ($SkipAntigravity) {
    $counts.Skipped++
    Write-Output "SKIPPED   gemini/GEMINI.md"
}
else {
    # Como el resto de Antigravity: si falla, avisa y el sync sigue.
    try {
        Sync-GeminiMd -Path $GeminiMd -ClaudeMdPath $SourceClaudeMd -Counts $counts -DryRun:$DryRun
    }
    catch {
        $counts.Skipped++
        $counts.Warnings++
        Write-Output ("WARN      gemini: no se pudo actualizar {0}: {1}" -f $GeminiMd, $_.Exception.Message)
    }
}

if ($SkipAntigravity) {
    $counts.Skipped++
    Write-Output "SKIPPED   antigravity/skills.json"
}
elseif (-not (Test-Path -LiteralPath $AntigravitySkillsJson -PathType Leaf)) {
    $counts.Skipped++
    Write-Output "SKIPPED   antigravity/skills.json (no existe: $AntigravitySkillsJson)"
}
else {
    $antigravityResult = @{}
    # Ruta absoluta: skills.json guarda rutas absolutas y -TargetRoot puede ser relativo.
    $targetSkillsFull = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($TargetSkillsDir)
    $retiredSkillPaths = @{}
    foreach ($name in $retiredSkills) {
        $retiredSkillPaths[$name] = Join-Path $targetSkillsFull $name
    }
    Sync-AntigravitySkillsJson `
        -SkillsJsonPath $AntigravitySkillsJson `
        -PluginCacheDir (Join-Path $TargetRoot "plugins\cache\mattpocock\mattpocock-skills") `
        -Counts $counts `
        -RetiredSkillPaths $retiredSkillPaths `
        -Result $antigravityResult `
        -DryRun:$DryRun

    # Va después del reapunte: T3 tiene que recibir las rutas ya corregidas.
    if ($antigravityResult['Invalid']) {
        $counts.Skipped++
        $counts.Warnings++
        Write-Output "WARN      t3: no se copia skills.json a T3 Code porque no es un JSON válido"
    }
    else {
        Sync-T3AntigravitySkillsJson `
            -SourcePath $AntigravitySkillsJson `
            -ProvidersDir $T3AntigravityProvidersDir `
            -Counts $counts `
            -PendingJson $antigravityResult['PendingJson'] `
            -DryRun:$DryRun
    }
}

Write-Output ""
Write-Output ("Resumen: {0} agregados, {1} actualizados, {2} retirados, {3} sin cambios, {4} omitidos, {5} avisos -> {6}" -f `
    $counts.Added, $counts.Updated, $counts.Removed, $counts.Unchanged, $counts.Skipped, $counts.Warnings, $TargetRoot)

if ($DryRun) {
    Write-Output "[DRY RUN] No se modificó ningún archivo."
}
