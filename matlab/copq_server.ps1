# COPQ website server (Windows PowerShell, built into Windows - nothing to install).
# Serves web/index.html and passes every questionnaire to MATLAB through a queue folder:
#   browser  --POST /api/copq-->  this server  --req_<id>.json-->  MATLAB (COPQ_Website)
#   browser  <----results-------  this server  <--res_<id>.json--  MATLAB
# Started and stopped automatically by COPQ_Website.m
param(
    [int]$Port = 8080,
    [string]$Root,
    [string]$Queue
)
$utf8 = New-Object System.Text.UTF8Encoding($false)
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
try {
    $listener.Start()
} catch {
    [System.IO.File]::WriteAllText((Join-Path $Queue 'server.err'), $_.Exception.Message, $utf8)
    exit 1
}
[System.IO.File]::WriteAllText((Join-Path $Queue 'server.pid'), "$PID", $utf8)
$page = [System.IO.File]::ReadAllBytes((Join-Path $Root 'index.html'))

while ($listener.IsListening) {
    try { $ctx = $listener.GetContext() } catch { break }
    $req = $ctx.Request
    $res = $ctx.Response
    try {
        $path = $req.Url.AbsolutePath
        if ($path -eq '/' -or $path -eq '/index.html') {
            $bytes = $page
            $res.ContentType = 'text/html; charset=utf-8'
        }
        elseif ($path -eq '/api/health') {
            $bytes = $utf8.GetBytes('{"ok":true}')
            $res.ContentType = 'application/json; charset=utf-8'
        }
        elseif ($path -eq '/api/copq' -and $req.HttpMethod -eq 'POST') {
            $reader = New-Object System.IO.StreamReader($req.InputStream, $utf8)
            $body = $reader.ReadToEnd()
            $reader.Close()
            $id = [guid]::NewGuid().ToString('N')
            $tmp = Join-Path $Queue "req_$id.tmp"
            [System.IO.File]::WriteAllText($tmp, $body, $utf8)
            Move-Item -LiteralPath $tmp -Destination (Join-Path $Queue "req_$id.json")
            $out = Join-Path $Queue "res_$id.json"
            $t0 = Get-Date
            while (-not (Test-Path -LiteralPath $out) -and ((Get-Date) - $t0).TotalSeconds -lt 180) {
                Start-Sleep -Milliseconds 100
            }
            if (Test-Path -LiteralPath $out) {
                $bytes = [System.IO.File]::ReadAllBytes($out)
                Remove-Item -LiteralPath $out
            } else {
                $bytes = $utf8.GetBytes('{"ok":false,"error":"The analysis service did not answer. Please try again."}')
            }
            $res.ContentType = 'application/json; charset=utf-8'
        }
        else {
            $res.StatusCode = 404
            $bytes = $utf8.GetBytes('Not found')
            $res.ContentType = 'text/plain'
        }
        $res.Headers.Add('Cache-Control', 'no-store')
        $res.ContentLength64 = $bytes.Length
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } catch {
    } finally {
        $res.Close()
    }
}
