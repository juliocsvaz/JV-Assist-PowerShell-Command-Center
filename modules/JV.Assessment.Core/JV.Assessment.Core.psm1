Set-StrictMode -Version Latest

function Resolve-JVFileSystemPath {
    param([Parameter(Mandatory)][string]$Path)
    $provider = $null
    $drive = $null
    $full = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path, [ref]$provider, [ref]$drive)
    if ($provider.Name -ne 'FileSystem') { throw 'Only FileSystem paths are supported.' }
    $full = [System.IO.Path]::GetFullPath($full)
    if ($full.StartsWith('\\')) { throw 'UNC and device paths are not supported.' }
    if ($full.Substring([System.IO.Path]::GetPathRoot($full).Length).Contains(':')) { throw 'Alternate data streams are not supported.' }
    $cursor = $full
    while ($cursor) {
        if (Test-Path -LiteralPath $cursor) {
            $item = Get-Item -LiteralPath $cursor -Force -ErrorAction Stop
            if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { throw 'Reparse points are not supported.' }
        }
        $parent = [System.IO.Path]::GetDirectoryName($cursor)
        if ($parent -eq $cursor) { break }
        $cursor = $parent
    }
    $full
}

function Test-JVUnsafeCsvText {
    param([AllowEmptyString()][string]$Text)
    $normalized = $Text.Normalize([System.Text.NormalizationForm]::FormKC)
    return ($normalized -match '^[\s\p{Cc}\p{Cf}]*[=+@-]' -or $normalized -match '^[\p{Cc}\p{Cf}]')
}


function New-JVAssessmentRun {
    <#
    .SYNOPSIS
        Create a unique run directory.
    .DESCRIPTION
        Create a unique run directory. Use only trusted local paths and review output before sharing.
    .PARAMETER OutputRoot
        Existing or new filesystem output root.
    .EXAMPLE
        New-JVAssessmentRun -OutputRoot C:\Temp
    #>
    [CmdletBinding(SupportsShouldProcess = $true)]
    param([Parameter(Mandatory)][string]$OutputRoot)
    $id = '{0}-{1}' -f [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ'), [guid]::NewGuid().ToString('N')
    $path = Join-Path (Resolve-JVFileSystemPath -Path $OutputRoot) $id
    if (-not $PSCmdlet.ShouldProcess($path, 'New-JVAssessmentRun')) { return }
    $null = [System.IO.Directory]::CreateDirectory($path)
    [pscustomobject]@{ RunId = $id; Path = $path; StartedUtc = [DateTime]::UtcNow }
}

function Write-JVLog {
    <#
    .SYNOPSIS
        Append a JSON Lines log entry.
    .DESCRIPTION
        Append a JSON Lines log entry. Use only trusted local paths and review output before sharing.
    .PARAMETER Path
        Log file.
    .PARAMETER Message
        Entry text.
    .PARAMETER Level
        Severity.
    .EXAMPLE
        Write-JVLog -Path C:\Temp\run.jsonl -Message sample
    #>
    [CmdletBinding(SupportsShouldProcess = $true)]
    param([Parameter(Mandatory)][string]$Path,
          [Parameter(Mandatory)][string]$Message,
          [ValidateSet('Info','Warning','Error')][string]$Level = 'Info')
    $entry = [ordered]@{ TimestampUtc = [DateTime]::UtcNow.ToString('o'); Level = $Level; Message = $Message }
    $line = ConvertTo-Json -InputObject $entry -Compress
    if (-not $PSCmdlet.ShouldProcess($Path, 'Write-JVLog')) { return }
    $full = Resolve-JVFileSystemPath -Path $Path
    $bytes = [System.Text.UTF8Encoding]::new($false).GetBytes($line + [Environment]::NewLine)
    $stream = [System.IO.File]::Open($full, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write, [System.IO.FileShare]::Read)
    try { $stream.Write($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
}

function Write-JVNewFile {
    param([string]$Path, [AllowEmptyString()][string]$Content, [switch]$WithoutBom)
    $full = Resolve-JVFileSystemPath -Path $Path
    $parent = [System.IO.Path]::GetDirectoryName($full)
    $temp = [System.IO.Path]::Combine($parent, '.jv-' + [guid]::NewGuid().ToString('N') + '.tmp')
    $encoding = [System.Text.UTF8Encoding]::new((-not $WithoutBom), $true)
    $bytes = [byte[]]($encoding.GetPreamble() + $encoding.GetBytes($Content))
    $created = $false
    try {
        $stream = [System.IO.File]::Open($temp, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
        $created = $true
        try { $stream.Write($bytes, 0, $bytes.Length); $stream.Flush($true) } finally { $stream.Dispose() }
        [System.IO.File]::Move($temp, $full)
        $created = $false
    } finally {
        if ($created) { [System.IO.File]::Delete($temp) }
    }
}

function Export-JVCsv {
    <#
    .SYNOPSIS
        Export records with CSV formula mitigation.
    .DESCRIPTION
        Export records with CSV formula mitigation. Use only trusted local paths and review output before sharing.
    .PARAMETER Data
        Records.
    .PARAMETER Path
        New report file.
    .EXAMPLE
        Export-JVCsv -Data @() -Path C:\Temp\report.csv
    #>
    [CmdletBinding(SupportsShouldProcess = $true)]
    param([Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Data,
          [Parameter(Mandatory)][string]$Path)
    if (-not $PSCmdlet.ShouldProcess($Path, 'Export-JVCsv')) { return }
    $safe = foreach ($row in $Data) {
        $fields = [ordered]@{}
        foreach ($p in $row.PSObject.Properties) {
            if (Test-JVUnsafeCsvText -Text $p.Name) { throw 'Unsafe CSV column name.' }
            $value = $p.Value
            if ($null -ne $value) {
                $value = [string]$value
                if (Test-JVUnsafeCsvText -Text $value) { $value = "'" + $value }
            }
            $fields[$p.Name] = $value
        }
        [pscustomobject]$fields
    }
    $text = if ($Data.Count -eq 0) { '' } else { $(if ($PSVersionTable.PSVersion.Major -lt 6) { $safe | ConvertTo-Csv -NoTypeInformation } else { $safe | ConvertTo-Csv }) -join [Environment]::NewLine }
    Write-JVNewFile -Path $Path -Content $text
}

function Export-JVJson {
    <#
    .SYNOPSIS
        Export records as a JSON array.
    .DESCRIPTION
        Export records as a JSON array. Use only trusted local paths and review output before sharing.
    .PARAMETER Data
        Records.
    .PARAMETER Path
        New report file.
    .EXAMPLE
        Export-JVJson -Data @() -Path C:\Temp\report.json
    #>
    [CmdletBinding(SupportsShouldProcess = $true)]
    param([Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Data,
          [Parameter(Mandatory)][string]$Path)
    if (-not $PSCmdlet.ShouldProcess($Path, 'Export-JVJson')) { return }
    $json = ConvertTo-Json -InputObject $Data -Depth 20 -WarningAction Stop -ErrorAction Stop
    Write-JVNewFile -Path $Path -Content $json -WithoutBom
}

function New-JVFinding {
    <#
    .SYNOPSIS
        Create a finding object.
    .DESCRIPTION
        Create a finding object. Use only trusted local paths and review output before sharing.
    .PARAMETER Id
        Identifier.
    .PARAMETER Severity
        Risk level.
    .PARAMETER Message
        Description.
    .PARAMETER Target
        Affected resource.
    .PARAMETER Recommendation
        Suggested action.
    .EXAMPLE
        New-JVFinding -Id T1 -Severity High -Message sample
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Id,
          [Parameter(Mandatory)][ValidateSet('Info','Low','Medium','High','Critical')][string]$Severity,
          [Parameter(Mandatory)][string]$Message,
          [string]$Target = '', [string]$Recommendation = '')
    [pscustomobject]@{ Id=$Id; Severity=$Severity; Target=$Target; Message=$Message; Recommendation=$Recommendation }
}

function New-JVHtmlReport {
    <#
    .SYNOPSIS
        Create an encoded HTML report.
    .DESCRIPTION
        Create an encoded HTML report. Use only trusted local paths and review output before sharing.
    .PARAMETER Title
        Report title.
    .PARAMETER Data
        Records.
    .PARAMETER Path
        New report file.
    .EXAMPLE
        New-JVHtmlReport -Title Sample -Data @() -Path C:\Temp\report.html
    #>
    [CmdletBinding(SupportsShouldProcess = $true)]
    param([Parameter(Mandatory)][string]$Title,
          [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Data,
          [Parameter(Mandatory)][string]$Path)
    if (-not $PSCmdlet.ShouldProcess($Path, 'New-JVHtmlReport')) { return }
    $encoded = [System.Net.WebUtility]::HtmlEncode($Title)
    $table = if ($Data.Count) {
        $columns = @($Data[0].PSObject.Properties.Name)
        $header = ($columns | ForEach-Object { '<th>' + [System.Net.WebUtility]::HtmlEncode($_) + '</th>' }) -join ''
        $rows = foreach ($row in $Data) {
            $cells = foreach ($column in $columns) {
                $property = $row.PSObject.Properties[$column]
                $value = if ($null -ne $property) { [string]$property.Value } else { '' }
                '<td>' + [System.Net.WebUtility]::HtmlEncode($value) + '</td>'
            }
            '<tr>' + ($cells -join '') + '</tr>'
        }
        '<table><thead><tr>' + $header + '</tr></thead><tbody>' + ($rows -join '') + '</tbody></table>'
    } else { '<p>No records.</p>' }
    $html = @"
<!doctype html><html lang="en"><head><meta charset="utf-8"><title>$encoded</title>
<style>body{font:16px system-ui;margin:2rem;color:#17283b}table{border-collapse:collapse}td,th{border:1px solid #aaa;padding:.5rem}th{background:#e5edf5}</style></head><body><h1>$encoded</h1>$table</body></html>
"@
    Write-JVNewFile -Path $Path -Content $html
}

function New-JVModuleResult {
    <#
    .SYNOPSIS
        Create a module result object.
    .DESCRIPTION
        Create a module result object. Use only trusted local paths and review output before sharing.
    .PARAMETER Name
        Component.
    .PARAMETER Status
        Outcome.
    .PARAMETER RecordCount
        Number of records.
    .PARAMETER ErrorMessage
        Failure detail.
    .EXAMPLE
        New-JVModuleResult -Name DNS -Status NoData
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Name,
          [Parameter(Mandatory)][ValidateSet('Success','Partial','Failed','NoData')][string]$Status,
          [ValidateRange(0,2147483647)][int]$RecordCount = 0,
          [string]$ErrorMessage = '')
    if ($Status -eq 'Success' -and $RecordCount -eq 0) { throw 'Use NoData for an empty result.' }
    [pscustomobject]@{ Name=$Name; Status=$Status; RecordCount=$RecordCount; ErrorMessage=$ErrorMessage; TimestampUtc=[DateTime]::UtcNow }
}

Export-ModuleMember -Function New-JVAssessmentRun,Write-JVLog,Export-JVCsv,Export-JVJson,New-JVFinding,New-JVHtmlReport,New-JVModuleResult
