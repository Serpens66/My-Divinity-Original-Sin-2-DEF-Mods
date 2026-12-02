[CmdletBinding()]
param(
    [switch]$Preview,
    [switch]$LocalOnly,
    [string]$Mod,
    [string]$ApiKeyPath,
    [string]$DivinePath
)

$ErrorActionPreference = 'Stop'
if (-not (Get-Command Import-PowerShellDataFile -ErrorAction SilentlyContinue)) {
    Import-Module (Join-Path $PSHOME 'Modules\Microsoft.PowerShell.Utility\Microsoft.PowerShell.Utility.psd1')
}
$root = Split-Path -Parent $PSScriptRoot
$config = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'NexusTargets.psd1')

function ConvertTo-NexusVersion {
    param([string]$Text)
    if ($Text.Trim() -notmatch '^v?(\d+(?:\.\d+){0,3})$') {
        throw "Nicht vergleichbare Versionsangabe '$Text'."
    }
    $parts = @($Matches[1].Split('.')) + @('0','0','0')
    return [version]::new([int]$parts[0], [int]$parts[1], [int]$parts[2], [int]$parts[3])
}

function Read-NexusChangelog {
    param([string]$Path, [version]$PakVersion)
    $sections = @{}
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $sections }
    $text = [string](Get-Content -LiteralPath $Path -Raw -Encoding UTF8)
    $headers = [regex]::Matches($text, '(?m)^[ \t]*(v?\d+(?:\.\d+){1,3}):?[ \t]*\r?$')
    for ($i = 0; $i -lt $headers.Count; $i++) {
        $header = $headers[$i]
        $version = ConvertTo-NexusVersion $header.Groups[1].Value
        if ($version -gt $PakVersion) { continue }
        if ($sections.ContainsKey($version)) { throw "Mehrere Changelog-Abschnitte fuer $version in '$Path'." }
        $start = $header.Index + $header.Length
        $end = if ($i + 1 -lt $headers.Count) { $headers[$i + 1].Index } else { $text.Length }
        $sections[$version] = $text.Substring($start, $end - $start).Trim()
    }
    return $sections
}

function Read-NexusRelease {
    param($Target)
    $pak = Get-Item -LiteralPath (Join-Path $root ($Target.Pak + '.pak'))
    $hash = (Get-FileHash -LiteralPath $pak.FullName).Hash
    $entries = @(& $DivinePath -g dos2de -a list-package -s $pak.FullName -x 'Mods/*/meta.lsx')
    if ($LASTEXITCODE -ne 0 -or ($entries -match '\[(ERROR|FATAL)\]')) {
        throw "PAK konnte nicht gelesen werden: $($pak.Name)."
    }
    $manifests = @($entries | ForEach-Object {
        if ($_ -match '^(Mods/[^/]+/meta\.lsx)\t') { $Matches[1] }
    })
    if ($manifests.Count -ne 1) { throw "$($pak.Name) muss genau ein Modulmanifest enthalten." }
    $tempMeta = Join-Path $scratch ($Target.Pak + '.lsx')
    & $DivinePath -g dos2de -a extract-single-file -s $pak.FullName -f $manifests[0] -d $tempMeta | Out-Null
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $tempMeta -PathType Leaf)) {
        throw "Modulmanifest konnte nicht extrahiert werden: $($pak.Name)."
    }
    $packed = [xml](Get-Content -LiteralPath $tempMeta -Raw -Encoding UTF8)
    $source = [xml](Get-Content -LiteralPath (Join-Path (Join-Path $root $Target.Pak) $manifests[0]) -Raw -Encoding UTF8)
    $selector = "//node[@id='ModuleInfo']/attribute"
    foreach ($attribute in 'UUID','Version') {
        $query = "$selector[@id='$attribute']"
        $value = $packed.SelectSingleNode($query).GetAttribute('value')
        if ($value -cne $source.SelectSingleNode($query).GetAttribute('value')) {
            throw "$($pak.Name) und Quellmanifest unterscheiden sich bei $attribute."
        }
    }
    $number = [uint32]$packed.SelectSingleNode("$selector[@id='Version']").GetAttribute('value')
    $version = [version]::new(($number -shr 28), (($number -shr 24) -band 15), (($number -shr 16) -band 255), ($number -band 65535))
    if ((Get-FileHash -LiteralPath $pak.FullName).Hash -cne $hash) { throw "$($pak.Name) wurde beim Auslesen geaendert." }
    return [pscustomobject]@{
        Target = $Target
        Pak = $pak.FullName
        Hash = $hash
        Version = $version
        Changelog = Read-NexusChangelog (Join-Path $root "$($Target.Pak)\changelog.txt") $version
    }
}

function Get-NexusKey {
    if (-not $ApiKeyPath) {
        $modsRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $root))
        $sharedKey = Join-Path $modsRoot 'Stronghold Crusader DE\Meine Mods\.nexusmods-api-key.dpapi'
        if (Test-Path -LiteralPath $sharedKey -PathType Leaf) { $ApiKeyPath = $sharedKey }
    }
    if ($ApiKeyPath) {
        try {
            Add-Type -AssemblyName System.Security
            $encrypted = [IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $ApiKeyPath).Path)
            $data = [Security.Cryptography.ProtectedData]::Unprotect($encrypted, $null, 'CurrentUser')
            try { return [Text.Encoding]::UTF8.GetString($data) }
            finally { [Array]::Clear($data, 0, $data.Length) }
        } catch { throw 'Der Windows-DPAPI-Schluessel konnte mit diesem Benutzerkonto nicht gelesen werden.' }
    }
    $secure = Read-Host 'Persoenlicher Nexus-Mods-API-Key' -AsSecureString
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer); $secure.Dispose() }
}

# Endpoints follow Nexus Mods' v3 upload-action and the local Stronghold updater.
function Invoke-NexusApi {
    param([string]$Method, [string]$Path, [hashtable]$Body)
    $request = @{
        Method = $Method
        Uri = "https://api.nexusmods.com/v3$Path"
        Headers = $headers
        MaximumRedirection = 0
        TimeoutSec = 60
    }
    if ($PSBoundParameters.ContainsKey('Body')) {
        $request.ContentType = 'application/json; charset=utf-8'
        $request.Body = [Text.Encoding]::UTF8.GetBytes(($Body | ConvertTo-Json -Compress))
    }
    try { return Invoke-RestMethod @request }
    catch {
        $status = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 'Verbindungsfehler' }
        throw "Nexus API $Method $Path fehlgeschlagen ($status)."
    }
}

function Get-NexusId {
    param($Value)
    $id = [string]$Value
    if ($id -notmatch '^[a-zA-Z0-9_-]+$') { throw 'Nexus hat keine gueltige ID geliefert.' }
    return $id
}

function Get-NexusPlan {
    param($Release)
    $target = $Release.Target
    $page = (Invoke-NexusApi Get "/games/$($config.Game)/mods/$($target.Page)").data
    $modId = Get-NexusId $page.id
    $activeFiles = @((Invoke-NexusApi Get "/mods/$modId/files").data.mod_files | Where-Object { $_.is_active })
    $files = $activeFiles
    if ($target.FileId) {
        $files = @($files | Where-Object { [string]$_.id -ceq [string]$target.FileId })
    } elseif ($target.FileNames) {
        $files = @($files | Where-Object { [string]$_.name -in $target.FileNames })
    }
    $matches = @(foreach ($file in $files) {
        $fileId = Get-NexusId $file.id
        $versions = @((Invoke-NexusApi Get "/mod-files/$fileId/versions").data.versions)
        $current = @($versions | Where-Object {
            $_.category -eq 'main' -or (($target.FileId -or $target.FileNames) -and $_.category -eq 'optional')
        })
        if ($current.Count -gt 1) { throw "Mehrere aktive Versionen fuer '$($file.name)'." }
        if ($current.Count -eq 1) {
            [pscustomobject]@{ File = $file; Current = $current[0]; Versions = $versions }
        }
    })
    if ($matches.Count -ne 1) {
        $available = @($activeFiles | ForEach-Object { "$($_.name) [$($_.id)]" }) -join ', '
        throw "Dateikette fuer $($target.Pak) auf Seite $($target.Page) ist nicht eindeutig. Aktive Dateien: $available"
    }
    $match = $matches[0]
    $remote = ConvertTo-NexusVersion ([string]$match.Current.version)
    $newer = $Release.Version -gt $remote
    $changelogAfter = $null
    if ($newer) { $changelogAfter = $remote }
    if ($Release.Version -ge $remote) {
        foreach ($version in $match.Versions) {
            try { $existing = ConvertTo-NexusVersion ([string]$version.version) }
            catch { continue }
            if ($newer -and $existing -eq $Release.Version) {
                throw "Version $($Release.Version) existiert fuer $($target.Pak) bereits im Archiv."
            }
            if (-not $newer -and $version.category -eq 'archived' -and $existing -lt $remote -and
                ($null -eq $changelogAfter -or $existing -gt $changelogAfter)) {
                $changelogAfter = $existing
            }
        }
    }
    return [pscustomobject]@{
        Release = $Release
        ModId = $modId
        FileId = Get-NexusId $match.File.id
        FileName = [string]$match.File.name
        Current = $match.Current
        RemoteVersion = $remote
        ChangelogAfter = $changelogAfter
        Update = $newer
    }
}

function Test-NexusChangelogExists {
    param([string]$ModId, [version]$Version)
    for ($page = 1; ; $page++) {
        $result = Invoke-NexusApi Get "/mods/$ModId/changelogs?page=$page&page_size=100"
        if ($null -eq $result.meta.total_count -or [int]$result.meta.page -ne $page -or [int]$result.meta.page_size -lt 1) {
            throw "Nexus lieferte keine gueltige Changelog-Liste fuer Mod $ModId."
        }
        foreach ($entry in $result.data) {
            if (-not $entry.entries) { continue }
            try { $existing = ConvertTo-NexusVersion ([string]$entry.version) }
            catch { continue }
            if ($existing -eq $Version) { return $true }
        }
        if ($page * [int]$result.meta.page_size -ge [int]$result.meta.total_count) { return $false }
    }
}

function Get-NexusChangelogPlans {
    param($Plans)
    $candidates = foreach ($plan in $Plans) {
        $release = $plan.Release
        if ($release.Version -lt $plan.RemoteVersion) { continue }
        foreach ($section in $release.Changelog.GetEnumerator()) {
            if (-not $section.Value) { continue }
            if ($section.Key -ne $release.Version -and ($null -eq $plan.ChangelogAfter -or $section.Key -le $plan.ChangelogAfter)) { continue }
            $versionText = if ($section.Key -eq $plan.RemoteVersion) { [string]$plan.Current.version } else { $section.Key.ToString() }
            [pscustomobject]@{
                ModId = $plan.ModId
                Name = $release.Target.Pak
                Version = $section.Key
                VersionText = $versionText
                Text = $section.Value
            }
        }
    }
    $groups = $candidates | Group-Object -Property { "$($_.ModId)/$($_.Version)" }
    foreach ($group in ($groups | Sort-Object -Property { $_.Group[0].Version })) {
        $entry = $group.Group[0]
        $texts = @($group.Group.Text | Select-Object -Unique)
        if ($texts.Count -gt 1) { throw "Abweichende Changelogs fuer Nexus-Mod $($entry.ModId), Version $($entry.Version)." }
        if ($entry.Text.Length -gt 65535) { throw "Changelog fuer $($entry.Name) $($entry.Version) ist zu lang." }
        $entry | Add-Member -NotePropertyName Exists -NotePropertyValue (Test-NexusChangelogExists $entry.ModId $entry.Version) -PassThru
    }
}

function Publish-NexusChangelog {
    param($Plan)
    if (Test-NexusChangelogExists $Plan.ModId $Plan.Version) {
        Write-Host "Changelog fuer $($Plan.Name) $($Plan.Version) ist bereits auf Nexus vorhanden."
        return
    }
    $result = Invoke-NexusApi Post "/mods/$($Plan.ModId)/changelogs" @{
        version = $Plan.VersionText
        changelog = $Plan.Text
    }
    if ([string]$result.data.version -cne $Plan.VersionText -or -not $result.data.changelog) {
        throw "Nexus hat den Changelog fuer $($Plan.Name) $($Plan.Version) nicht bestaetigt."
    }
    Write-Host "Changelog fuer $($Plan.Name) $($Plan.Version) veroeffentlicht."
}

function Send-NexusStorage {
    param([string]$Method, [uri]$Url, [string]$ContentType, [byte[]]$Body)
    if (-not $Url.IsAbsoluteUri -or $Url.Scheme -cne 'https' -or $Url.UserInfo) {
        throw 'Nexus lieferte eine ungueltige Speicher-URL.'
    }
    try {
        $request = @{ Uri=$Url; Method=$Method; ContentType=$ContentType; Body=$Body; MaximumRedirection=0; TimeoutSec=120 }
        return Invoke-WebRequest -UseBasicParsing @request
    } catch { throw "Nexus-Speichertransfer ($Method) fehlgeschlagen." }
}

function Send-NexusArchive {
    param([string]$ZipPath)
    $zip = Get-Item -LiteralPath $ZipPath
    $upload = (Invoke-NexusApi Post '/uploads/multipart' @{ filename = $zip.Name; size_bytes = [string]$zip.Length }).data
    $uploadId = Get-NexusId $upload.id
    $partSize = [long]$upload.part_size_bytes
    $urls = @($upload.part_presigned_urls)
    if ($partSize -le 0 -or $urls.Count -ne [Math]::Ceiling($zip.Length / [double]$partSize)) {
        throw 'Nexus lieferte einen unvollstaendigen Multipart-Upload.'
    }
    $parts = [Text.StringBuilder]::new('<CompleteMultipartUpload>')
    $stream = [IO.File]::OpenRead($zip.FullName)
    try {
        for ($i = 0; $i -lt $urls.Count; $i++) {
            $length = [int][Math]::Min($partSize, $stream.Length - $stream.Position)
            $buffer = [byte[]]::new($length)
            for ($offset = 0; $offset -lt $length; $offset += $read) {
                $read = $stream.Read($buffer, $offset, $length - $offset)
                if ($read -eq 0) { throw 'Das ZIP endete vor dem erwarteten Uploadteil.' }
            }
            $reply = Send-NexusStorage Put $urls[$i] 'application/octet-stream' $buffer
            $etag = ([string]($reply.Headers['ETag'] | Select-Object -First 1)).Trim('"')
            if (-not $etag) { throw 'Ein Uploadteil hat keinen ETag geliefert.' }
            $escaped = [Security.SecurityElement]::Escape($etag)
            [void]$parts.Append("<Part><PartNumber>$($i + 1)</PartNumber><ETag>$escaped</ETag></Part>")
        }
    } finally { $stream.Dispose() }
    [void]$parts.Append('</CompleteMultipartUpload>')
    $reply = Send-NexusStorage Post $upload.complete_presigned_url 'application/xml' ([Text.Encoding]::UTF8.GetBytes($parts.ToString()))
    if ($reply.Content -match '<(?:\w+:)?Error\b') { throw 'Nexus-Speicher konnte den Multipart-Upload nicht abschliessen.' }
    [void](Invoke-NexusApi Post "/uploads/$uploadId/finalise")
    for ($i = 0; $i -lt 90; $i++) {
        $state = [string](Invoke-NexusApi Get "/uploads/$uploadId").data.state
        if ($state -eq 'available') { return $uploadId }
        if ($state -in @('failed','rejected','expired','aborted')) { throw "Nexus-Uploadstatus: $state." }
        Start-Sleep -Seconds 2
    }
    throw "Upload $uploadId ist noch nicht verfuegbar. Auf Nexus pruefen."
}

function Publish-NexusPlan {
    param($Plan)
    $release = $Plan.Release
    $pakCopy = Join-Path $scratch ([IO.Path]::GetFileName($release.Pak))
    Copy-Item -LiteralPath $release.Pak -Destination $pakCopy
    if ((Get-FileHash -LiteralPath $pakCopy).Hash -cne $release.Hash) {
        throw "PAK wurde seit der Vorschau geaendert: $($release.Target.Pak)."
    }
    $zip = Join-Path $scratch "$($release.Target.Pak)-$($release.Version).zip"
    if (-not (Get-Command Compress-Archive -ErrorAction SilentlyContinue)) {
        Import-Module (Join-Path $PSHOME 'Modules\Microsoft.PowerShell.Archive\Microsoft.PowerShell.Archive.psd1')
    }
    Compress-Archive -LiteralPath $pakCopy -DestinationPath $zip
    Write-Host "Uebertrage $([IO.Path]::GetFileName($zip)) ..."
    $uploadId = Send-NexusArchive $zip
    $versionsPath = "/mod-files/$($Plan.FileId)/versions"
    $latest = @((Invoke-NexusApi Get $versionsPath).data.versions | Where-Object { $_.category -in @('main','optional') })
    if ($latest.Count -ne 1 -or [string]$latest[0].id -cne [string]$Plan.Current.id) {
        throw "Aktive Nexus-Dateiversion wurde nach der Vorschau geaendert. $($Plan.FileName) erneut pruefen."
    }
    $body = @{
        upload_id = $uploadId
        name = $Plan.FileName
        version = $release.Version.ToString()
        file_category = [string]$Plan.Current.category
        archive_existing_file = $true
        update_mod_version = [bool]($Plan.Current.category -eq 'main' -and
            ((-not $release.Target.FileNames -and -not $release.Target.FileId) -or $Plan.Current.is_primary))
    }
    foreach ($field in @{ is_primary='primary_mod_manager_download'; allow_mod_manager_download='allow_mod_manager_download'; show_requirements_pop_up='show_requirements_pop_up' }.GetEnumerator()) {
        if ($null -ne $Plan.Current.PSObject.Properties[$field.Key]) {
            $body[$field.Value] = [bool]$Plan.Current.($field.Key)
        }
    }
    $created = (Invoke-NexusApi Post $versionsPath $body).data.version
    $newId = Get-NexusId $created.id
    for ($i = 0; $i -lt 15; $i++) {
        $versions = @((Invoke-NexusApi Get $versionsPath).data.versions)
        $new = @($versions | Where-Object { [string]$_.id -ceq $newId -and $_.version -ceq $body.version -and $_.category -ceq $body.file_category })
        $old = @($versions | Where-Object { [string]$_.id -ceq [string]$Plan.Current.id -and $_.category -ceq 'archived' })
        if ($new.Count -eq 1 -and $old.Count -eq 1) {
            Write-Host "$($release.Target.Pak) $($release.Version) ist aktiv. Vorversion archiviert."
            return
        }
        Start-Sleep -Seconds 2
    }
    throw "Version $newId wurde angelegt. Ihre Aktivierung konnte noch nicht verifiziert werden."
}

$scratch = $null
try {
    $targets = @($config.Targets | Where-Object { -not $Mod -or $_.Pak -eq $Mod })
    if ($targets.Count -eq 0) { throw "Kein Eintrag fuer '$Mod' in NexusTargets.psd1." }
    if (-not $DivinePath) { $DivinePath = Join-Path $root '..\..\ExportTool-latest\ExportTool-v1.20.3\Tools\Divine.exe' }
    $DivinePath = (Resolve-Path -LiteralPath $DivinePath).Path
    $scratch = Join-Path ([IO.Path]::GetTempPath()) ('dos2-nexus-' + [Guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($scratch)
    $releases = @($targets | ForEach-Object { Read-NexusRelease $_ })
    if ($LocalOnly) {
        $releases | Select-Object @{n='Mod';e={$_.Target.Pak}}, Version, @{n='Nexus-Seite';e={$_.Target.Page}},
            @{n='Changelog';e={if ($_.Changelog[$_.Version]) {'Vorhanden'} else {'Kein Abschnitt'}}} | Format-Table -AutoSize
        return
    }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $apiKey = Get-NexusKey
    if ([string]::IsNullOrWhiteSpace($apiKey)) { throw 'API-Key fehlt.' }
    $headers = @{ apikey=$apiKey; Accept='application/json'; 'Application-Name'='Serpens66 DOS2 DE Nexus Uploader' }
    $issues = @()
    $plans = @(foreach ($release in $releases) {
        try { Get-NexusPlan $release }
        catch { $issues += "$($release.Target.Pak) - $($_.Exception.Message)" }
    })
    $plans | Select-Object @{n='Mod';e={$_.Release.Target.Pak}}, FileName, @{n='Lokal';e={$_.Release.Version}},
        @{n='Nexus';e={$_.Current.version}}, @{n='Aktion';e={if ($_.Update) {'UPDATE'} else {'Aktuell oder neuer'}}} | Format-Table -AutoSize
    foreach ($issue in $issues) { Write-Warning $issue }
    if ($issues.Count) { throw 'Ungeklaerte Ziele. Eine eindeutige Mod-Auswahl ist mit -Mod moeglich.' }
    $pending = @($plans | Where-Object Update)
    foreach ($plan in ($pending | Where-Object { -not $_.Release.Changelog[$_.Release.Version] })) {
        Write-Warning "Kein lokaler Changelog-Abschnitt fuer $($plan.Release.Target.Pak) $($plan.Release.Version)."
    }
    $changelogPlans = @(Get-NexusChangelogPlans $plans)
    foreach ($plan in $changelogPlans) {
        if ($plan.Exists) {
            Write-Host "Changelog fuer $($plan.Name) $($plan.Version) ist bereits auf Nexus vorhanden."
        } else {
            Write-Host "Changelog fuer $($plan.Name) $($plan.Version):"
            Write-Host $plan.Text
        }
    }
    $pendingChangelogs = @($changelogPlans | Where-Object { -not $_.Exists })
    if ($Preview -or (-not $pending.Count -and -not $pendingChangelogs.Count)) { return }
    if ((Read-Host "UPDATE bestaetigt $($pending.Count) Dateiupdates und $($pendingChangelogs.Count) Changelogs") -cne 'UPDATE') { return }
    foreach ($plan in $pending) { Publish-NexusPlan $plan }
    foreach ($plan in $pendingChangelogs) {
        try { Publish-NexusChangelog $plan }
        catch {
            throw "Changelog fuer $($plan.Name) $($plan.Version) konnte nicht bestaetigt werden. Erneut starten, um den Stand zu pruefen. $($_.Exception.Message)"
        }
    }
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
} finally {
    $apiKey = $null
    $headers = $null
    if ($scratch -and (Test-Path -LiteralPath $scratch -PathType Container)) {
        $temporaryRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
        $resolvedScratch = (Resolve-Path -LiteralPath $scratch).Path
        if ((Split-Path -Parent $resolvedScratch).TrimEnd('\') -eq $temporaryRoot -and (Split-Path -Leaf $resolvedScratch) -match '^dos2-nexus-[a-f0-9]{32}$') {
            Remove-Item -LiteralPath $resolvedScratch -Recurse -Force
        }
    }
}
