<#
Builds an eXo v6 version of eXoWin3x from the stock eXoWin3x v2 release.

  -Source   the stock eXoWin3x folder (holds Setup eXoWin3x.bat, Content and eXo)
  -Dest     the folder to build the v6 project in
  -Win9x    the eXoWin9x folder (LaunchBox, the eXo plugin, xml scripts and tools come from it)
  -eXoDOS   the eXoDOS folder (the DOSBox builds, MT-32 files and tools come from it)
  -NoGames  build everything except the game zips (a Lite copy)
  -NoZipCheck  skip checking that every game zip holds its launch folder (slow over a network)
  -Report   only check the sources and list what would be built

-Win9x and -eXoDOS default to the eXoWin9x and eXoDOS folders next to -Source.
The game zips and their launch folders are not changed. Each game's launcher, install.bat
and Alternate Launcher.bat are replaced with v6 stubs that call shared scripts in eXo\util,
and the LaunchBox platform is renamed from "Windows 3x" to "Windows 3.X".
#>
param(
	[Parameter(Mandatory = $true)][string]$Source,
	[string]$Dest,
	[string]$Win9x,
	[string]$eXoDOS,
	[switch]$NoGames,
	[switch]$NoZipCheck,
	[switch]$Report
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$repo = Split-Path -Parent $PSScriptRoot
$scripts = Join-Path $repo 'eXoWin3x'
$Source = (Resolve-Path -LiteralPath $Source).ProviderPath.TrimEnd('\')
$parent = Split-Path -Parent $Source
if (-not $Win9x) { $Win9x = Join-Path $parent 'eXoWin9x' }
if (-not $eXoDOS) { $eXoDOS = Join-Path $parent 'eXoDOS' }
if (-not $Report -and -not $Dest) { throw 'Give -Dest, or -Report to only check the sources.' }

function Need($path, $what) {
	if (-not (Test-Path -LiteralPath $path)) { throw "$what was not found: $path" }
}
function FindFile($dir, $pattern) {
	$f = Get-ChildItem -LiteralPath $dir -File -Filter $pattern -ErrorAction SilentlyContinue | Select-Object -First 1
	if (-not $f) { throw "$pattern was not found in $dir" }
	$f.FullName
}

Need "$Source\Setup eXoWin3x.bat" 'The stock eXoWin3x Setup'
$stockMeta = FindFile "$Source\Content" '!Win3Xmetadata.zip'
$stockXO = FindFile "$Source\Content" 'XOWin3xMetadata.zip'
$stockLB = FindFile "$Source\Content" 'LaunchBox.zip'
$stockUtil = FindFile "$Source\eXo\util" 'util3x.zip'
$w9xLB = FindFile "$Win9x\Content" 'LaunchBox.zip'
$w9xXO = FindFile "$Win9x\Content" 'XOWin9xMetadata.zip'
$w9xUtil = FindFile "$Win9x\eXo\util" 'utilWin9x.zip'
$dosUtil = FindFile "$eXoDOS\eXo\util" 'util.zip'
$unzipExe = FindFile "$eXoDOS\eXo\util" 'unzip.exe'
foreach ($f in 'launch3x.bat', 'install3x.bat', 'altlaunch3x.bat') { Need "$scripts\eXo\util\$f" "The repo script $f" }
Need "$scripts\eXo\emulators\dosbox\crt3x.conf" 'The repo file crt3x.conf'
Need "$scripts\Setup eXoWin3x.bat" 'The repo Setup eXoWin3x.bat'
if (-not $Report -and -not $NoGames) { Need "$Source\eXo\eXoWin3x" 'The eXoWin3x games folder' }

# Latin-1 maps every byte to one character, so text passes through byte for byte
# (UTF-8 XML included) and only the ASCII parts that are replaced change.
$enc = [Text.Encoding]::GetEncoding(28591)
$crlf = "`r`n"
$stamp = Get-Date

# DOSBox folders used by eXoWin3x v2 and the identical eXo v6 builds that replace them.
# svn_2 has no v6 equivalent, so it ships in EXTWin3x.zip under its own name.
$buildMap = @{ 'ece' = 'ece4230'; 'svn' = 'daum'; 'x' = 'x'; 'ece_svn' = 'ece_svn'; 'svn_2' = 'svn_2' }
$extFolders = @('ece4230', 'daum', 'x', 'ece_svn', 'glide')
$extFiles = @('options.conf', 'config.bat', 'no_line.conf')

$launcherStub = @(
	'@echo off'
	'..\..\..\util\setconsole.exe /minimize'
	'@set var=%cd%'
	'for %%I in (.) do set GameDir=%%~nxI'
	'for %%f in (*^).bat) do set GameName2=%%f'
	'set GameName=%GameName2:~0,-4%'
	'cd ..'
	'cd ..'
	'cd ..'
	'.\util\launch3x.bat'
) -join $crlf
$installStub = @(
	'@echo off'
	'set FOLDER=%CD%'
	'..\..\..\util\install3x.bat'
	':exit'
) -join $crlf
$altStub = @(
	'@echo off'
	'cd ..'
	'..\..\..\util\setconsole.exe /minimize'
	'@set var=%cd%'
	'for %%I in (.) do set GameDir=%%~nxI'
	'for %%f in (*^).bat) do set GameName2=%%f'
	'set GameName=%GameName2:~0,-4%'
	'cd ..'
	'cd ..'
	'cd ..'
	'.\util\altlaunch3x.bat'
) -join $crlf

function ReadEntryBytes($entry) {
	$s = $entry.Open(); $ms = New-Object IO.MemoryStream
	$s.CopyTo($ms); $s.Dispose(); $ms.ToArray()
}
function ReadEntryText($entry) { $enc.GetString((ReadEntryBytes $entry)) }
function AddBytes($zip, [string]$name, [byte[]]$bytes, $time, $level = [IO.Compression.CompressionLevel]::Optimal) {
	$e = $zip.CreateEntry($name, $level)
	if ($time) { $e.LastWriteTime = $time }
	$s = $e.Open(); $s.Write($bytes, 0, $bytes.Length); $s.Dispose()
}
function AddText($zip, [string]$name, [string]$text, $time) { AddBytes $zip $name ($enc.GetBytes($text)) $time }
function AddEntryCopy($zip, [string]$name, $entry, $level = [IO.Compression.CompressionLevel]::Optimal) {
	if ($name.EndsWith('/')) { $null = $zip.CreateEntry($name); return }
	$e = $zip.CreateEntry($name, $level); $e.LastWriteTime = $entry.LastWriteTime
	$in = $entry.Open(); $out = $e.Open(); $in.CopyTo($out); $out.Dispose(); $in.Dispose()
}
function AddTree($zip, [string]$dir, [string]$prefix) {
	$root = (Resolve-Path -LiteralPath $dir).ProviderPath.TrimEnd('\')
	foreach ($f in Get-ChildItem -LiteralPath $root -Recurse -File) {
		$rel = $f.FullName.Substring($root.Length + 1).Replace('\', '/')
		$e = $zip.CreateEntry("$prefix$rel", [IO.Compression.CompressionLevel]::Optimal)
		$e.LastWriteTime = $f.LastWriteTime
		$in = [IO.File]::OpenRead($f.FullName); $out = $e.Open(); $in.CopyTo($out); $out.Dispose(); $in.Dispose()
	}
}
function NewZip([string]$path) {
	if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
	$fs = [IO.File]::Open($path, 'CreateNew')
	New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
}
function Unzip([string]$zip, [string]$to, [string[]]$what) {
	$args2 = @('-o', '-qq', $zip) + $what + @('-d', $to)
	& $unzipExe @args2
	if ($LASTEXITCODE -ge 2) { throw "unzip failed ($LASTEXITCODE) on $zip" }
}

# "Windows 3x" becomes "Windows 3.X" (the LaunchBox platform name eXoWin9x v6 already uses
# for eXoWin3x), and eXoWin3X paths get the same case as the folder.
function FixPlatform([string]$t) {
	$t = [regex]::Replace($t, '(?<=>)Windows 3x(?=<)', 'Windows 3.X')
	$t = $t.Replace('\Windows 3x\', '\Windows 3.X\')
	[regex]::Replace($t, '(?i)eXo\\eXoWin3x\\', 'eXo\eXoWin3x\')
}
function FixPath([string]$p) {
	($p -split '/' | ForEach-Object { if ($_ -eq 'Windows 3x') { 'Windows 3.X' } else { $_ } }) -join '/'
}
function XmlFragment($nodes) {
	($nodes | ForEach-Object { '  ' + $_.OuterXml }) -join $crlf
}

# ---------------------------------------------------------------- game launchers
Write-Host 'Reading the stock eXoWin3x launchers...'
$games = New-Object Collections.ArrayList
$builds = @{}
$meta = [IO.Compression.ZipFile]::OpenRead($stockMeta)
try {
	$prefix = 'eXo/eXoWin3x/!win3x/'
	foreach ($e in $meta.Entries) {
		$p = $e.FullName
		if (-not $p.StartsWith($prefix, 'OrdinalIgnoreCase')) { continue }
		$rest = $p.Substring($prefix.Length)
		$parts = $rest.Split('/')
		if ($parts.Count -ne 2 -or $parts[1] -notmatch '\)\.bat$') { continue }
		$dir = $parts[0]; $name = $parts[1].Substring(0, $parts[1].Length - 4)
		$text = ReadEntryText $e
		$build = $null
		foreach ($line in $text -split "`r?`n") {
			if ($line -match '^\s*rem\b') { continue }
			if ($line -match '"\.\\dosbox\\([^\\"]+)\\dosbox\.exe"') { $build = $Matches[1]; break }
			if ($line -match '"\.\\eXoWin3x\\([^"]+)\\dosbox\.exe"') { $build = '..\..\eXoWin3x\' + $Matches[1]; break }
		}
		if (-not $build) { throw "No DOSBox command was found in $p" }
		if ($build.StartsWith('..')) { $exe = "$build\dosbox.exe" }
		elseif ($buildMap.ContainsKey($build.ToLower())) { $exe = $buildMap[$build.ToLower()] + '\dosbox.exe' }
		else { throw "$p uses an unknown DOSBox build: $build" }
		$builds[$exe] = 1 + [int]$builds[$exe]
		[void]$games.Add([pscustomobject]@{ Dir = $dir; Name = $name; Exe = $exe })
	}
}
finally { $meta.Dispose() }
Write-Host ("  {0} games" -f $games.Count)
foreach ($k in $builds.Keys | Sort-Object) { Write-Host ("  {0,5}  {1}" -f $builds[$k], $k) }

$dosboxList = ($games | Where-Object { $_.Exe -ne 'ece4230\dosbox.exe' } | Sort-Object Name | ForEach-Object { "$($_.Name):$($_.Exe)" }) -join $crlf
foreach ($g in $games | Where-Object { $_.Exe -ne 'ece4230\dosbox.exe' -and $_.Name -match '[^\x20-\x7E]' }) {
	Write-Warning "$($g.Name) uses $($g.Exe) but its name is not plain ASCII, so dosbox3x.txt may not match it"
}

# ---------------------------------------------------------------- game zips
$gamesDir = "$Source\eXo\eXoWin3x"
$problems = New-Object Collections.ArrayList
if ($NoZipCheck) { Write-Host 'Skipping the game zip check (-NoZipCheck).' }
elseif (Test-Path -LiteralPath $gamesDir) {
	Write-Host 'Checking the game zips...'
	$zips = @{}
	Get-ChildItem -LiteralPath $gamesDir -File -Filter *.zip | ForEach-Object { $zips[$_.BaseName] = $_ }
	$i = 0
	foreach ($g in $games) {
		$i++
		if ($i % 100 -eq 0) { Write-Host "  $i of $($games.Count)" }
		$z = $zips[$g.Name]
		if (-not $z) { [void]$problems.Add("No game zip for $($g.Name)"); continue }
		$a = [IO.Compression.ZipFile]::OpenRead($z.FullName)
		try {
			$tops = @($a.Entries | ForEach-Object { $_.FullName.Split('/')[0] } | Sort-Object -Unique)
		}
		finally { $a.Dispose() }
		if ($tops -notcontains $g.Dir) { [void]$problems.Add("$($g.Name).zip does not hold a $($g.Dir) folder (it holds: $($tops -join ', '))") }
	}
	$used = @{}; $games | ForEach-Object { $used[$_.Name] = 1 }
	$extra = @($zips.Keys | Where-Object { -not $used.ContainsKey($_) })
	Write-Host ("  {0} game zips, {1} not used by any launcher" -f $zips.Count, $extra.Count)
	foreach ($x in $extra) { Write-Host "    unused: $x.zip" }
}
else { Write-Host "No games folder at $gamesDir, so the game zips were not checked." }
foreach ($p in $problems) { Write-Warning $p }

if ($Report) { Write-Host 'Report only, nothing was written.'; return }

# ---------------------------------------------------------------- build
$Dest = [IO.Path]::GetFullPath($Dest).TrimEnd('\')
if ($Dest -eq $Source) { throw 'The destination cannot be the stock eXoWin3x folder.' }
$work = Join-Path ([IO.Path]::GetTempPath()) ('w3x' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $work, "$Dest\Content", "$Dest\eXo\util", "$Dest\eXo\eXoWin3x" | Out-Null
try {
	# Reading zip entries over a network share is very slow (many small reads), so work on local copies
	$t0 = Get-Date
	Write-Host 'Copying the stock Content zips to a local work folder...'
	Copy-Item -LiteralPath $stockMeta "$work\stockmeta.zip"; $stockMeta = "$work\stockmeta.zip"
	Copy-Item -LiteralPath $stockXO "$work\stockxo.zip"; $stockXO = "$work\stockxo.zip"
	Write-Host ("  {0:N0} s" -f ((Get-Date) - $t0).TotalSeconds)

	# !Win3xmetadata.zip: launch folders with v6 stubs
	$t0 = Get-Date
	Write-Host 'Writing Content\!Win3xmetadata.zip...'
	Get-ChildItem -LiteralPath "$Dest\Content" -Filter '!Win3*metadata.zip' | Remove-Item -Force
	$out = NewZip "$Dest\Content\!Win3xmetadata.zip"
	$meta = [IO.Compression.ZipFile]::OpenRead($stockMeta)
	try {
		foreach ($e in $meta.Entries) {
			$p = $e.FullName
			if ($p.StartsWith('eXo/eXoWin3x/!win3x/', 'OrdinalIgnoreCase')) {
				$p = 'eXo/eXoWin3x/!win3x/' + $p.Substring(20)
				$parts = $p.Substring(20).Split('/')
				if ($parts.Count -eq 2 -and $parts[1] -match '\)\.bat$') { AddText $out $p ($launcherStub + $crlf) $e.LastWriteTime; continue }
				if ($parts.Count -eq 2 -and $parts[1] -ieq 'install.bat') { AddText $out $p ($installStub + $crlf) $e.LastWriteTime; continue }
				if ($parts.Count -eq 3 -and $parts[1] -ieq 'Extras' -and $parts[2] -ieq 'Alternate Launcher.bat') { AddText $out $p ($altStub + $crlf) $e.LastWriteTime; continue }
			}
			AddEntryCopy $out $p $e
		}
	}
	finally { $meta.Dispose(); $out.Dispose() }
	Write-Host ("  {0:N0} s" -f ((Get-Date) - $t0).TotalSeconds)

	# XOWin3xMetadata.zip: images, manuals and music under "Windows 3.X", and the v6 xml layout
	$t0 = Get-Date
	Write-Host 'Writing Content\XOWin3xMetadata.zip...'
	Unzip $stockLB "$work\lb" @('Data/Platforms.xml', 'Data/Parents.xml')
	Unzip $w9xXO "$work\9x" @('xml/merge_parents.bat', 'xml/merge_platforms.bat', 'Plugins/eXoPlugin.dll')

	$pdoc = New-Object Xml.XmlDocument; $pdoc.PreserveWhitespace = $true; $pdoc.Load("$work\lb\Data\Platforms.xml")
	$platNodes = @($pdoc.SelectNodes("/LaunchBox/Platform[Name='Windows 3x']")) + @($pdoc.SelectNodes("/LaunchBox/PlatformFolder[Platform='Windows 3x']")) + @($pdoc.SelectNodes("/LaunchBox/PlatformCategory[Name='Computers']"))
	if ($platNodes.Count -lt 2) { throw 'The Windows 3x platform was not found in the stock LaunchBox Data\Platforms.xml' }
	$platforms = FixPlatform (XmlFragment $platNodes)

	$rdoc = New-Object Xml.XmlDocument; $rdoc.PreserveWhitespace = $true; $rdoc.Load("$work\lb\Data\Parents.xml")
	$parentNodes = @($rdoc.SelectNodes("/LaunchBox/Parent[PlatformName='Windows 3x' or ParentPlatformName='Windows 3x' or PlatformCategoryName='Computers']"))
	$parents = FixPlatform (XmlFragment $parentNodes)

	$out = NewZip "$Dest\Content\XOWin3xMetadata.zip"
	$xo = [IO.Compression.ZipFile]::OpenRead($stockXO)
	try {
		foreach ($e in $xo.Entries) {
			$p = $e.FullName
			if ($p -like 'xml/*' -or $p -ieq 'Plugins/eXoplugin.dll') { continue }
			$level = [IO.Compression.CompressionLevel]::Optimal
			if ($p -match '(?i)\.(png|jpe?g|gif|pdf|mp3|mp4|zip)$') { $level = [IO.Compression.CompressionLevel]::NoCompression }
			AddEntryCopy $out (FixPath $p) $e $level
		}
		$playlistParents = New-Object Collections.ArrayList
		foreach ($e in $xo.Entries) {
			$p = $e.FullName
			if ($p -ieq 'xml/Windows 3x.xml') { AddText $out 'xml/all/Windows 3.X.xml' (FixPlatform (ReadEntryText $e)) $stamp }
			elseif ($p -ieq 'xml/WinFAMILY.xml') { AddText $out 'xml/family/Windows 3.X.xml' (FixPlatform (ReadEntryText $e)) $stamp }
			elseif ($p -like 'xml/Playlists/*.xml') {
				$t = FixPlatform (ReadEntryText $e)
				AddText $out $p $t $stamp
				if ($t -match '<PlaylistId>([^<]+)</PlaylistId>') {
					[void]$playlistParents.Add(('  <Parent>' + $crlf + '    <PlatformName />' + $crlf + "    <PlaylistId>$($Matches[1])</PlaylistId>" + $crlf + '    <PlatformCategoryName />' + $crlf + '    <ParentPlatformName>Windows 3.X</ParentPlatformName>' + $crlf + '    <ParentPlaylistId />' + $crlf + '    <ParentPlatformCategoryName />' + $crlf + '  </Parent>'))
				}
			}
		}
		if ($playlistParents.Count) { $parents = $parents + $crlf + ($playlistParents -join $crlf) }
		AddText $out 'xml/parents/windows3x.parent' ($parents + $crlf) $stamp
		AddText $out 'xml/platforms/windows3x.platforms' ($platforms + $crlf) $stamp
		AddTree $out "$work\9x\xml" 'xml/'
		AddTree $out "$work\9x\Plugins" 'Plugins/'
	}
	finally { $xo.Dispose(); $out.Dispose() }
	Write-Host ("  {0:N0} s" -f ((Get-Date) - $t0).TotalSeconds)

	$t0 = Get-Date
	Write-Host 'Copying Content\LaunchBox.zip from eXoWin9x...'
	Copy-Item -LiteralPath $w9xLB "$Dest\Content\LaunchBox.zip" -Force

	# eXo\util\utilWin3x.zip with the scripts, tools and EXTWin3x.zip (DOSBox builds and MT-32)
	Write-Host 'Writing eXo\util\utilWin3x.zip...'
	Unzip $w9xUtil "$work\tools" @('CHOICE.EXE', 'theme.bat', 'SetConsole.exe', 'ssr.exe', 'unzip.exe', 'exodos.ico', 'english-flag.png', 'no-flag.png')
	Unzip $dosUtil "$work\tools" @('zip2.exe', 'eXoLBpm.exe', 'EXTDOS.zip')
	$extPick = @($extFolders | ForEach-Object { "emulators/dosbox/$_/*" }) + @($extFiles | ForEach-Object { "emulators/dosbox/$_" }) + @('mt32/*')
	Unzip "$work\tools\EXTDOS.zip" "$work\ext" $extPick
	Remove-Item -LiteralPath "$work\tools\EXTDOS.zip"
	Unzip $stockUtil "$work\3x" @('dosbox.zip')
	Unzip "$work\3x\dosbox.zip" "$work\3x" @('dosbox/svn_2/*')
	New-Item -ItemType Directory -Force "$work\ext\emulators\dosbox" | Out-Null
	Copy-Item -LiteralPath "$work\3x\dosbox\svn_2" "$work\ext\emulators\dosbox\svn_2" -Recurse -Force
	Copy-Item -LiteralPath "$scripts\eXo\emulators\dosbox\crt3x.conf" "$work\ext\emulators\dosbox\crt3x.conf" -Force

	$ext = NewZip "$work\tools\EXTWin3x.zip"
	try { AddTree $ext "$work\ext" '' } finally { $ext.Dispose() }
	Copy-Item -LiteralPath "$scripts\eXo\util\launch3x.bat", "$scripts\eXo\util\install3x.bat", "$scripts\eXo\util\altlaunch3x.bat" "$work\tools" -Force
	[IO.File]::WriteAllText("$work\tools\dosbox3x.txt", $dosboxList + $crlf, $enc)

	Get-ChildItem -LiteralPath "$Dest\eXo\util" -Filter 'util*.zip' | Remove-Item -Force
	$u = NewZip "$Dest\eXo\util\utilWin3x.zip"
	try { AddTree $u "$work\tools" '' } finally { $u.Dispose() }
	Copy-Item -LiteralPath "$work\tools\unzip.exe" "$Dest\eXo\util\unzip.exe" -Force
	Write-Host ("  {0:N0} s" -f ((Get-Date) - $t0).TotalSeconds)

	# Setup and read me files
	Copy-Item -LiteralPath "$scripts\Setup eXoWin3x.bat" "$Dest\Setup eXoWin3x.bat" -Force
	Get-ChildItem -LiteralPath $Source -File -Filter '*.txt' | Copy-Item -Destination $Dest -Force
	$readme = @(
		'eXoWin3x v6'
		'==========='
		''
		"Built $(Get-Date -Format 'yyyy-MM-dd') by make_win3x_v6.ps1 from the stock eXoWin3x v2 release."
		''
		'This is eXoWin3x moved to the eXo v6 framework, so it can be set up on its own or'
		'merged with eXoDOS, eXoWin9x and the other v6 projects by copying them into one'
		'folder and running any one Setup.'
		''
		'What changed from v2:'
		'- Setup is the eXo v6 Setup, with multi-pack merging, themes and global settings.'
		'- Games run with the DOSBox builds eXo v6 ships in eXo\emulators\dosbox. They are'
		'  the same builds eXoWin3x v2 used. eXo\util\dosbox3x.txt lists the games that do'
		'  not use DOSBox ECE r4230.'
		'- Each game folder in !win3x now holds short stubs that call launch3x.bat,'
		'  install3x.bat and altlaunch3x.bat in eXo\util.'
		'- The global fullscreen, window size and aspect settings apply to Win3x games.'
		'- Uninstalling a game can back up its saves, and installing it again can restore them.'
		'- The LaunchBox platform is now "Windows 3.X", the name LaunchBox and eXoWin9x v6 use.'
		'- LaunchBox and the eXo plugin are the versions from eXoWin9x v6.'
		'- Game downloads were removed (the old download links no longer work). A Lite copy'
		'  can copy each game from the network share the first time it is installed.'
		''
		'The game zips and the DOSBox settings for each game are unchanged.'
	) -join $crlf
	[IO.File]::WriteAllText("$Dest\eXoWin3x v6 ReadMe.txt", $readme + $crlf, $enc)

	# Game zips
	if ($NoGames) { Write-Host 'Skipping the game zips (-NoGames).' }
	else {
		Write-Host "Copying the game zips to $Dest\eXo\eXoWin3x (this takes a long time)..."
		& robocopy $gamesDir "$Dest\eXo\eXoWin3x" *.zip /XO /R:3 /W:5 /NP /NDL /NJH
		if ($LASTEXITCODE -ge 8) { throw "robocopy failed ($LASTEXITCODE) copying the game zips" }
	}
}
finally {
	Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host "eXoWin3x v6 was built in $Dest"
if ($problems.Count) { Write-Host "$($problems.Count) problem(s) were found with the game zips; see the warnings above." }
