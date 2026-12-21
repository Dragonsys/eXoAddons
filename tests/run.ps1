# Tests for the Setup files. Run from anywhere: powershell -File tests\run.ps1
# In the stock eXo Setups one failed cd made the util cleanup delete the files and folders of the wrong folder.
# These tests make sure every Setup here (and its .nas copy) still avoids that.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$latin1 = [Text.Encoding]::GetEncoding(28591)
$script:failed = 0
$script:passed = 0

$setups = @(
	'eXoDOS/Setup eXoDOS.bat'
	'eXoDREAMM/Setup eXoDREAMM.bat'
	'eXoScummVM/Setup eXoScummVM.bat'
	'eXoWin9x/Setup eXoWin9x.bat'
	'eXoWin3x/Setup eXoWin3x.bat'
	'eXoDOS_nasutil/Setup eXoDOS.nas'
	'eXoDOS_nasutil/Setup eXoDREAMM.nas'
	'eXoDOS_nasutil/Setup eXoScummVM.nas'
	'eXoDOS_nasutil/Setup eXoWin9x.nas'
)

# Returns the rule breaks in one Setup's text, one string each
function Test-SetupText([string]$Text) {
	# rem and :: lines are comments: a commented-out stock block is not run
	$lines = $Text -split "\r?\n" | ForEach-Object { if ($_ -match '^\s*(rem(\s|$)|::)') { '' } else { $_ } }
	$Text = $lines -join "`n"
	$problems = @()
	$first = $lines | Where-Object { $_.Trim() -ne '' -and $_ -notmatch '^\s*:' } | Select-Object -First 1
	if ($first -ne 'cd /d "%~dp0"') { $problems += "the first command is not cd /d ""%~dp0"": $first" }
	for ($i = 0; $i -lt $lines.Count; $i++) {
		$l = $lines[$i].Trim()
		if ($l -match '^(?i)cd([\s.\\/]|$)' -and $l -notmatch '^cd /d "%(var%|~dp0")') {
			$problems += "line $($i + 1): cd not from the Setup folder: $l"
		}
		if ($l -match '^(?i)(if [^\r\n]*? )?(unzip|eXoLBpm)\.exe\s') {
			$problems += "line $($i + 1): tool not called by path: $l"
		}
		if ($l -match '^(?i)(if [^\r\n]*? )?call (theme|merge_parents|merge_platforms|merge_9xfamily|merge_9xall|fix_names|npcap-[\d.]+\.exe)\s*$') {
			$problems += "line $($i + 1): script not called by path: $l"
		}
	}
	if ($Text -match 'findstr /vile ".zip .bat"') {
		if ($Text -notmatch '(?m)^cd /d "%var%\\eXo\\util" \|\| goto skip\s*$') { $problems += 'util cleanup does not skip when its cd fails' }
		if ($Text -notmatch '(?m)^if not exist "%var%\\eXo\\util\\util\*\.zip" goto skip\s*$') { $problems += 'util cleanup does not check for the util zip' }
	}
	if ($Text -match '(?i)unzip\.exe' -and $Text -match 'goto nounzip' -and $Text -notmatch '(?m)^:nounzip\s*$') {
		$problems += 'goto nounzip has no :nounzip label'
	}
	return , $problems
}

function Check([string]$Name, [bool]$Ok, [string[]]$Detail) {
	if ($Ok) { $script:passed++; Write-Output "ok   $Name" }
	else { $script:failed++; Write-Output "FAIL $Name"; $Detail | ForEach-Object { Write-Output "     $_" } }
}

foreach ($s in $setups) {
	$path = Join-Path $root $s
	if (-not (Test-Path -LiteralPath $path)) { Check $s $false 'file is missing'; continue }
	$text = [IO.File]::ReadAllText($path, $latin1)
	$p = Test-SetupText $text
	Check "$s follows the safe folder rules" ($p.Count -eq 0) $p
	$hasUnzip = $text -match '(?i)\.\\unzip\.exe'
	if ($hasUnzip -and $text -match 'findstr /vile ".zip .bat"') {
		Check "$s stops when unzip.exe cannot be used" ($text -match 'goto nounzip' -and $text -match '(?m)^:nounzip\s*$') @('no goto nounzip / :nounzip')
	}
}

# The rules must catch the stock pattern that caused the deletion
$stock = @(
	':main'
	'@set var=%cd%'
	'cd exo\util'
	'unzip.exe -o util.zip'
	'cd ..'
	'cd ..'
	':cleanup'
	'cd exo'
	'cd util'
	'for /f %%F in (''dir /b /a-d ^| findstr /vile ".zip .bat"'') do del "%%F"'
	':end'
) -join "`r`n"
$p = Test-SetupText $stock
Check 'the rules catch the stock Setup pattern' ($p.Count -ge 5) (@("only $($p.Count) problem(s) found:") + $p)

Write-Output "$script:passed passed, $script:failed failed"
if ($script:failed) { exit 1 }
