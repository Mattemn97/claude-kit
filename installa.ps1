# Installs the kit in a repo, without overwriting what is already there.
# Usage, from anywhere: powershell -ExecutionPolicy Bypass -File installa.ps1 C:\path\to\repo
param([string]$Repo = (Get-Location).Path)

$ErrorActionPreference = 'Stop'
$kit = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$read = { param($path) [IO.File]::ReadAllText($path, $utf8) }
$write = { param($path, $text) [IO.File]::WriteAllText($path, $text, $utf8) }

if (-not (Test-Path $Repo -PathType Container)) { throw "Cartella non trovata: $Repo" }
if ($Repo -eq $kit) { throw 'Indica la repo di destinazione, non la cartella del kit.' }

# Skills: one by one, an existing skill stays as it is.
$skills = Join-Path $Repo '.claude\skills'
New-Item -ItemType Directory -Force $skills | Out-Null
foreach ($skill in Get-ChildItem (Join-Path $kit '.claude\skills') -Directory) {
  $target = Join-Path $skills $skill.Name
  if (Test-Path $target) { Write-Host "Skill gia presente, lasciata com'e: $($skill.Name)" }
  else { Copy-Item -Recurse $skill.FullName $target; Write-Host "Skill aggiunta: $($skill.Name)" }
}

# Workflow skills: as they are for the other AI tools, and for Claude Code only when typed (/develop),
# so their descriptions cost nothing per session and they don't compete with implementa.
$agentSkills = Join-Path $Repo '.agents\skills'
New-Item -ItemType Directory -Force $agentSkills | Out-Null
foreach ($skill in Get-ChildItem (Join-Path $kit '.agents\skills') -Directory) {
  $shared = Join-Path $agentSkills $skill.Name
  if (-not (Test-Path $shared)) { Copy-Item -Recurse $skill.FullName $shared }
  $target = Join-Path $skills $skill.Name
  if (Test-Path $target) { Write-Host "Skill gia presente, lasciata com'e: $($skill.Name)"; continue }
  Copy-Item -Recurse $skill.FullName $target
  $file = Join-Path $target 'SKILL.md'
  $name = [regex]'(?m)^name:.*$'
  & $write $file ($name.Replace((& $read $file), { param($m) $m.Value.TrimEnd() + "`ndisable-model-invocation: true" }, 1))
  Write-Host "Skill a richiesta aggiunta: /$($skill.Name)"
}
$lock = Join-Path $Repo 'skills-lock.json'
if (-not (Test-Path $lock)) { Copy-Item (Join-Path $kit 'skills-lock.json') $lock }

# AGENTS.md: the whole template, or only the working method if the repo has its own file.
$agents = Join-Path $Repo 'AGENTS.md'
$template = & $read (Join-Path $kit 'AGENTS.md')
if (-not (Test-Path $agents)) {
  & $write $agents $template
  Write-Host 'AGENTS.md creato: compila stack, comandi e regole.'
} elseif ((& $read $agents) -match '(?m)^## Come lavorare') {
  Write-Host "AGENTS.md ha gia la sezione 'Come lavorare'."
} else {
  $method = $template.Substring($template.IndexOf('## Come lavorare'))
  & $write $agents ((& $read $agents).TrimEnd() + "`n`n" + $method)
  Write-Host "AGENTS.md esistente: aggiunta la sezione 'Come lavorare'."
}

# CLAUDE.md: Claude Code reaches AGENTS.md through this import.
$claude = Join-Path $Repo 'CLAUDE.md'
if (-not (Test-Path $claude)) {
  Copy-Item (Join-Path $kit 'CLAUDE.md') $claude
  Write-Host 'CLAUDE.md creato.'
} elseif ((& $read $claude) -notmatch '@AGENTS\.md') {
  & $write $claude ((& $read $claude).TrimEnd() + "`n`n@AGENTS.md`n")
  Write-Host 'CLAUDE.md esistente: aggiunto il collegamento ad AGENTS.md.'
} else {
  Write-Host 'CLAUDE.md porta gia ad AGENTS.md.'
}
