# Tries the Edge Functions agent-reconcile and agent-dispute on the real
# Supabase project, as the demo jeweller. Run from the repo folder:
#
#   powershell -ExecutionPolicy Bypass -File supabase/scripts/try-agents.ps1
#
# It reads app/env.json (git-ignored) for the project URL, the publishable
# key and the demo login. It never prints the key, the password or the login
# token. Each call to Lyzr uses credits; a repeated call with nothing changed
# should come back "cached" and use none.

$ErrorActionPreference = 'Stop'
# Show Kannada, Hindi and Tamil answers as letters, not "????".
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$cfg = Get-Content -Raw -Encoding UTF8 'app/env.json' | ConvertFrom-Json
$url = $cfg.SUPABASE_URL.TrimEnd('/')

function Show($label, $result) {
  Write-Host ""
  Write-Host "== $label" -ForegroundColor Cyan
  $result | ConvertTo-Json -Depth 6 | Write-Host
}

# Calls a function and returns its answer, or the HTTP status and the
# function's { error } when it fails.
function Call-Agent($name, $body, $headers) {
  try {
    Invoke-RestMethod -Method Post -Uri "$url/functions/v1/$name" `
      -Headers $headers -ContentType 'application/json' `
      -Body ($body | ConvertTo-Json)
  } catch {
    $response = $_.Exception.Response
    $text = $_.ErrorDetails.Message
    # Windows PowerShell 5.1 often leaves ErrorDetails empty: read the body.
    if (-not $text -and $response) {
      try {
        $reader = New-Object System.IO.StreamReader($response.GetResponseStream())
        $text = $reader.ReadToEnd()
      } catch { }
    }
    [pscustomobject]@{
      status = [int]$response.StatusCode
      answer = $text
    }
  }
}

# 1. Log in as the demo jeweller (the same login the app's demo button uses).
$login = Invoke-RestMethod -Method Post `
  -Uri "$url/auth/v1/token?grant_type=password" `
  -Headers @{ apikey = $cfg.SUPABASE_ANON_KEY } `
  -ContentType 'application/json' `
  -Body (@{ email = $cfg.DEMO_JEWELLER_EMAIL; password = $cfg.DEMO_JEWELLER_PASSWORD } | ConvertTo-Json)
$headers = @{
  apikey        = $cfg.SUPABASE_ANON_KEY
  Authorization = "Bearer $($login.access_token)"
}
Write-Host "Logged in as the demo jeweller."

# 2. The live job A-214 (read with the jeweller's own rights).
$jobs = Invoke-RestMethod -Headers $headers `
  -Uri "$url/rest/v1/jobs?code=eq.A-214&archived_at=is.null&select=id,code"
if (-not $jobs) { throw 'No live A-214: press Reset demo in the app first.' }
$jobId = @($jobs)[0].id
Write-Host "A-214 is job $jobId"

# 3. The calls.
Show 'reconcile, English (first time: asks Lyzr, cached = false)' `
  (Call-Agent 'agent-reconcile' @{ jobId = $jobId; language = 'en' } $headers)
Show 'reconcile, English again (nothing changed: cached = true)' `
  (Call-Agent 'agent-reconcile' @{ jobId = $jobId; language = 'en' } $headers)
Show 'reconcile, Kannada' `
  (Call-Agent 'agent-reconcile' @{ jobId = $jobId; language = 'kn' } $headers)
Show 'dispute, English' `
  (Call-Agent 'agent-dispute' @{ jobId = $jobId; language = 'en' } $headers)
# L1.3: Tamil. Status 400 = the functions were not redeployed; 500 = the
# migration was not run (the Tamil note can't be saved); 502 = Lyzr's reply
# was refused (see "error"); 200 with English text = the Lyzr agent's
# instructions don't ask for Tamil yet.
Show 'reconcile, Tamil' `
  (Call-Agent 'agent-reconcile' @{ jobId = $jobId; language = 'ta' } $headers)
Show 'dispute, Tamil' `
  (Call-Agent 'agent-dispute' @{ jobId = $jobId; language = 'ta' } $headers)

# 4. Things that must fail, without calling Lyzr.
Show 'a job that does not exist (expect status 404)' `
  (Call-Agent 'agent-reconcile' @{ jobId = '00000000-0000-0000-0000-000000000000'; language = 'en' } $headers)
Show 'an unknown language (expect status 400)' `
  (Call-Agent 'agent-reconcile' @{ jobId = $jobId; language = 'fr' } $headers)
Show 'no login (expect status 401)' `
  (Call-Agent 'agent-reconcile' @{ jobId = $jobId; language = 'en' } @{ apikey = $cfg.SUPABASE_ANON_KEY })
