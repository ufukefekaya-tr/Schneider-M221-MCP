# Türkçe kurulum yardımcısı • Ufuk Efe Kaya • 21 Aralık 2026
# İstemci yapılandırmasına yazmaz, sunucuyu başlatmaz.
[CmdletBinding()]
param(
    [ValidateSet('json','toml')][string]$Bicim = 'json',
    [switch]$Yazma,
    [string]$ArayuzPython
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Require-File([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "Dosya bulunamadı. README'deki kurulum bölümünü izleyin. $Path"
    }
}
$repo = Split-Path -Parent $PSScriptRoot
$id = 'schneider-m221'
$server = [ordered]@{ command = ''; args = @() }

$backend = Join-Path $repo 'backends/schneider'
Require-File (Join-Path $backend 'schneider_mcp/__main__.py')
$server.command = (Get-Command py.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$server.args = @('-3','-m','schneider_mcp')
$server.env = [ordered]@{ PYTHONPATH = $backend }
if ($Yazma) { $server.args += '--allow-write' }
if ($ArayuzPython) {
    Require-File $ArayuzPython
    $server.args += @('--gui-python', (Get-Item -LiteralPath $ArayuzPython).FullName)
}
Require-File $server.command
if ($Bicim -eq 'json') {
    $servers = [ordered]@{}
    $servers[$id] = $server
    [ordered]@{ mcpServers = $servers } | ConvertTo-Json -Depth 8
} else {
    # Windows yollarını TOML temel dizgisi olarak yaz. Boş argüman dizisi de geçerlidir.
    function Quote-Toml([string]$Text) {
        return '"' + $Text.Replace('\','\\').Replace('"','\"') + '"'
    }
    "[mcp_servers.$id]"
    'command = ' + (Quote-Toml $server.command)
    $values = @($server.args | ForEach-Object { Quote-Toml $_ })
    'args = [' + ($values -join ', ') + ']'
    if ($server.Contains('env')) {
        "[mcp_servers.$id.env]"
        foreach ($item in $server.env.GetEnumerator()) { $item.Key + ' = ' + (Quote-Toml $item.Value) }
    }
}
