[CmdletBinding(DefaultParameterSetName='Import')]
param(
    [Parameter(Mandatory,ParameterSetName='Import')][string]$Spec,
    [Parameter(Mandatory,ParameterSetName='Import')][string]$Portrait,
    [Parameter(Mandatory,ParameterSetName='Import')][string]$Sprites,
    [Parameter(Mandatory,ParameterSetName='Rebuild')][switch]$Rebuild
)

$ErrorActionPreference = 'Stop'
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$workshop = Join-Path $project 'workshop'
$assetRoot = Join-Path $workshop 'characters'
$utf8 = [Text.UTF8Encoding]::new($false)

function Check-String($Value,[string]$Name,[int]$Limit) {
    if ($Value -isnot [string] -or [string]::IsNullOrWhiteSpace($Value) -or $Value.Length -gt $Limit -or $Value -match '[\x00-\x1f]') {
        throw "$Name must contain 1 to $Limit characters and fit on one line"
    }
}

function Check-Number($Value,[string]$Name,[double]$Min,[double]$Max,[switch]$Whole) {
    if ($null -eq $Value -or $Value -is [string] -or $Value -is [bool] -or $Value -isnot [ValueType] -or
        [double]::IsNaN($Value) -or $Value -lt $Min -or $Value -gt $Max -or ($Whole -and [Math]::Floor($Value) -ne $Value)) {
        throw "$Name must be a number between $Min and $Max"
    }
}

function Check-Fields($Object,[string[]]$Allowed) {
    foreach ($key in $Object.PSObject.Properties.Name) {
        if ($Allowed -cnotcontains $key) { throw "Unsupported field: $key" }
    }
}

function Validate-Character($Profile) {
    Check-Fields $Profile @('id','name','role','max_health','color','moves')
    if ($Profile.id -cnotmatch '^[a-z][a-z0-9_]{1,27}$') { throw 'Use a short lowercase character id' }
    Check-String $Profile.name 'Character name' 24
    Check-String $Profile.role 'Role' 40
    Check-Number $Profile.max_health 'Max health' 1 500 -Whole
    if ($Profile.color -notmatch '^#[0-9a-fA-F]{6}$') { throw 'Color must be a six-digit hex color' }
    if ($Profile.moves -isnot [array] -or $Profile.moves.Count -ne 4) { throw 'Provide four moves in J / U / I / O order' }
    foreach ($move in $Profile.moves) {
        Check-Fields $move @('name','description','cooldown','actions')
        Check-String $move.name 'Move name' 16
        Check-String $move.description 'Move description' 90
        Check-Number $move.cooldown 'Cooldown' 0.1 120
        if ($move.actions -isnot [array] -or $move.actions.Count -lt 1 -or $move.actions.Count -gt 6) {
            throw 'Each move must contain one to six actions'
        }
        $previousTime = 0.0
        foreach ($action in $move.actions) {
            Check-Number $action.at 'Action delay' $previousTime ([Math]::Min(3.0, $move.cooldown - 0.05))
            $previousTime = [double]$action.at
            $fields = @('kind','at')
            switch -CaseSensitive ($action.kind) {
                'projectile' {
                    $fields += 'reach','speed','homing','damage','slow','slow_duration'
                    Check-Number $action.reach 'Projectile range' 24 720
                    Check-Number $action.speed 'Projectile speed' 25 820
                    if ($action.homing -isnot [bool]) { throw 'Projectile homing must be true or false' }
                }
                'slash' {
                    $fields += 'reach','damage','slow','slow_duration'
                    Check-Number $action.reach 'Slash range' 14 180
                }
                'dash' {
                    $fields += 'reach','damage','slow','slow_duration'
                    Check-Number $action.reach 'Dash range' 8 220
                }
                'burst' {
                    $fields += 'radius','damage','slow','slow_duration'
                    Check-Number $action.radius 'Burst radius' 10 240
                }
                'shield' {
                    $fields += 'amount','duration'
                    Check-Number $action.amount 'Shield value' 1 150 -Whole
                    Check-Number $action.duration 'Shield duration' 0.1 30
                }
                'heal' {
                    $fields += 'amount'
                    Check-Number $action.amount 'Healing value' 1 150 -Whole
                }
                default { throw "Unimplemented action: $($action.kind)" }
            }
            Check-Fields $action $fields
            if ($fields -contains 'damage') {
                Check-Number $action.damage 'Damage' 0 150 -Whole
                if ($null -ne $action.slow) {
                    Check-Number $action.slow 'Slow fraction' 0.05 0.85
                    Check-Number $action.slow_duration 'Slow duration' 0.1 12
                } elseif ($null -ne $action.slow_duration) { throw 'A slow duration requires a slow fraction' }
            }
        }
    }
}

function Encode($Value) {
    ConvertTo-Json -InputObject $Value -Depth 12 -Compress
}

function Build-Entry($Profile) {
    $assets = 'res://workshop/characters/' + $Profile.id
    $id = Encode ('workshop_' + $Profile.id)
    $name = Encode $Profile.name
    $role = Encode $Profile.role
    $color = Encode $Profile.color
    $moves = Encode $Profile.moves
    $hp = Encode $Profile.max_health
    "    {""id"": &$id, ""name"": $name, ""role"": $role, ""body"": preload(""$assets/body.png""), ""portrait"": preload(""$assets/portrait.png""), ""accent"": Color($color), ""frame_size"": Vector2(32, 40), ""directional"": true, ""max_health"": $hp, ""moves"": $moves},"
}

if (!$Rebuild) {
    $config = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $Spec).Path) | ConvertFrom-Json
    Validate-Character $config
    $destination = Join-Path $assetRoot $config.id
    if (Test-Path -LiteralPath $destination) { throw "Character id already exists: $($config.id)" }
}
$entries = @()
if (Test-Path -LiteralPath $assetRoot) {
    foreach ($record in (Get-ChildItem -LiteralPath $assetRoot -Directory | Sort-Object Name)) {
        $previous = [IO.File]::ReadAllText((Join-Path $record.FullName 'spec.json')) | ConvertFrom-Json
        Validate-Character $previous
        if ($record.Name -cne $previous.id) { throw 'A previous package folder does not match its id' }
        $entries += Build-Entry $previous
    }
}
if (!$Rebuild) { $entries += Build-Entry $config }
$catalog = "extends RefCounted`n`nconst ENTRIES := [`n$($entries -join "`n")`n]`n"

if (!$Rebuild) {
    $portraitFile = (Resolve-Path -LiteralPath $Portrait).Path
    $spritesFile = (Resolve-Path -LiteralPath $Sprites).Path
    Add-Type -ReferencedAssemblies System.Drawing -Path (Join-Path $PSScriptRoot 'WorkshopSpriteSheet.cs')
    $work = (New-Item -ItemType Directory -Path (Join-Path $workshop ('.build-' + [guid]::NewGuid().ToString('N')))).FullName
    $sourceArt = [Drawing.Bitmap]::new($portraitFile)
    try {
        if ($sourceArt.Width -lt 180 -or $sourceArt.Height -lt 240) { throw 'Portrait needs at least 180 x 240 pixels' }
        $sourceArt.Save((Join-Path $work 'portrait.png'), [Drawing.Imaging.ImageFormat]::Png)
    } finally { $sourceArt.Dispose() }
    $poses = [WorkshopSpriteSheet]::Measure($spritesFile)
    if ($poses.Count -ne 5) { throw "Expected five separated transparent poses, detected $($poses.Count)" }
    $cuts = [Collections.Generic.List[int]]::new()
    foreach ($pose in $poses) {
        if ($pose -notmatch '^x=(\d+) y=\d+ width=(\d+) height=\d+$') { throw "Invalid pose bounds: $pose" }
        $cuts.Add([int]$Matches[1])
        $cuts.Add([int]$Matches[1] + [int]$Matches[2])
    }
    [WorkshopSpriteSheet]::Save($spritesFile, (Join-Path $work 'body.png'), $cuts.ToArray(), [int[]](-3,-2,1,2,3,4,5,-4), 35, 26)
    [IO.File]::WriteAllText((Join-Path $work 'spec.json'), (ConvertTo-Json -InputObject $config -Depth 12), $utf8)
    [void][IO.Directory]::CreateDirectory($assetRoot)
    [IO.Directory]::Move($work, $destination)
}
$catalogPath = Join-Path $workshop 'catalog.gd'
$pendingCatalog = Join-Path $workshop ('.catalog-' + [guid]::NewGuid().ToString('N'))
$backupCatalog = $pendingCatalog + '.bak'
[IO.File]::WriteAllText($pendingCatalog, $catalog, $utf8)
[IO.File]::Replace($pendingCatalog, $catalogPath, $backupCatalog)
[IO.File]::Delete($backupCatalog)
"Workshop catalog contains $($entries.Count) characters."
