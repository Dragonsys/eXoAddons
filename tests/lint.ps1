# Syntax checks for the scripts in this repo. Run from anywhere: powershell -File tests\lint.ps1
# - every .ps1 must parse
# - every goto and call :label in the batch files (.bat and the .nas Setup copies) must name a label in the same file
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$latin1 = [Text.Encoding]::GetEncoding(28591)
$failed = 0

function Get-RepoFiles([string[]]$Patterns) {
	Push-Location $root
	try { git ls-files -- $Patterns | ForEach-Object { Join-Path $root $_ } } finally { Pop-Location }
}

foreach ($f in Get-RepoFiles '*.ps1') {
	$tokens = $null; $errors = $null
	[void][Management.Automation.Language.Parser]::ParseFile($f, [ref]$tokens, [ref]$errors)
	foreach ($e in $errors) {
		Write-Output ("FAIL {0}:{1}: {2}" -f $f.Substring($root.Length + 1), $e.Extent.StartLineNumber, $e.Message)
		$failed++
	}
}

foreach ($f in Get-RepoFiles '*.bat', '*.nas') {
	$lines = [IO.File]::ReadAllText($f, $latin1) -split "\r?\n"
	$labels = @{}
	foreach ($l in $lines) {
		if ($l -match '^\s*:([^\s:+=,;]+)') { $labels[$Matches[1].ToLower()] = $true }
	}
	for ($i = 0; $i -lt $lines.Count; $i++) {
		$l = $lines[$i]
		if ($l -match '^\s*(@?echo[\s.]|rem\s|rem$|::)') { continue }
		foreach ($m in [regex]::Matches($l, '(?i)\b(?:goto\s*:?|call\s+:)([^\s&|)"]+)')) {
			$t = $m.Groups[1].Value
			if ($t -match '%|!' -or $t -ieq 'eof') { continue }
			if (-not $labels.ContainsKey($t.ToLower())) {
				Write-Output ("FAIL {0}:{1}: no label :{2}" -f $f.Substring($root.Length + 1), ($i + 1), $t)
				$failed++
			}
		}
	}
}

if ($failed) { Write-Output "$failed problem(s)"; exit 1 }
Write-Output 'Syntax checks passed'
