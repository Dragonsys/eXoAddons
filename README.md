# eXoAddons

My Mods/Addons for the various eXo Projects

This is an unofficial collection of add-ons. It is not part of the eXo projects, and the eXo team does not support it.

The latest release is 1.0.0. The VERSION file holds the version being worked on. What changed in each version is in [CHANGELOG.md](CHANGELOG.md).

To report a problem or ask for a feature, see [CONTRIBUTING.md](CONTRIBUTING.md).

All Setup files here (and the .nas copies in eXoDOS_nasutil) change folders from their own folder and call their tools by path. In the stock Setups one failed cd makes the util cleanup delete the files and folders of the wrong folder. If unzip.exe or CHOICE.EXE cannot be used, Setup now stops with an error instead of looping.

## Project sizes
Measured on the NAS copies in November 2026 (eXoDOS 6.04). Sizes are in GB.
- **Download** is the size of the project folder as it is copied, before Setup. Everything is still zipped.
- **After Setup** adds what Setup extracts from the Content zips (LaunchBox, metadata, images, manuals and game data). Setup keeps the zips, so both are counted. The games themselves stay zipped until each one is installed, and an installed game adds its unzipped size.
- **Lite** leaves the game zips on the NAS. Each game is copied the first time it is installed, so a Lite install grows as games are played. eXoWin3x, eXoDemoScene and eXoIF have no Lite version.

| Project | Regular download | Regular after Setup | Lite download | Lite after Setup |
|---|---:|---:|---:|---:|
| eXoWin3x | 345.8 | 349.7 | - | - |
| eXoDOS | 649.7 | 782.1 | 6.1 | 12.7 |
| eXoDREAMM | 111.3 | 127.2 | 14.9 | 30.8 |
| eXoScummVM | 265.8 | 279.5 | 13.1 | 26.7 |
| eXoDemoScene | 8.5 | 15.7 | - | - |
| eXoIF | 29.8 | 56.0 | - | - |
| eXoWin9x | 262.9 | 277.2 | 15.2 | 29.5 |
| eXoDOS Media Pack | 220.6 | 463.7 | 2.1 | 4.2 |
| **All of the above** | **1,894.4** | **2,351.1** | **51.3** | **103.9** |

The Lite total counts the Lite projects only. Adding full copies of eXoWin3x, eXoDemoScene and eXoIF in a Lite merge adds their Regular sizes. In a merged install Setup extracts only one LaunchBox.zip, so a merge is slightly smaller than the sum of its projects.

## /eXoDOS
Built on the stock eXoDOS v6.04 files.
- Setup eXoDOS.bat - Added NAS support for game download source (eXoDOS Lite)
- eXo/Update/update.bat - Copies update files from the NAS when present, otherwise downloads them. Never offers a version older than the one installed
- eXo/util/install.bat - Added NAS support for game download source (eXoDOS Lite)
- nas.patch - The same changes as a diff against the stock 6.04 files
### Install
1. Copy the contents of this folder over your eXoDOS Lite folder
2. Run Setup eXoDOS.bat and answer Yes to the network share question
3. Enter the path of the full eXoDOS folder on the NAS
### TODO
- If NAS is used
   - run updater after Setup
   - copy LB lincense.xml file if exists
   - make NAS location selectable, if using Mapped Drive
   - make NAS location eXo Root, which can contain all Projects

## /eXoDOS_nasutil
- quick addon used to install & setup NAS support after Setup has already been run
- Supports eXoDOS v6.04 Lite, eXoDREAMM Lite, eXoScummVM Lite, eXoWin9x Lite and eXoWin3x v6 Lite, including merged installs
- Run setup_nasutil.bat from eXo\util\eXoDOS_nasutil

## /eXoDREAMM
Built on the stock eXoDREAMM 4.0.0 files. Games are copied from the full eXoDREAMM folder on the NAS the first time they are installed.
- Setup eXoDREAMM.bat - Added the network share question for Lite copies
- eXo/util/install_drm.bat - Added the NAS copy step and an option to delete the local zip on uninstall
- nas.patch - The same changes as a diff against the stock files

## /eXoScummVM
Built on the stock eXoScummVM files. Games are copied from the full eXoScummVM folder on the NAS the first time they are installed.
- Setup eXoScummVM.bat - Added the network share question for Lite copies
- eXo/util/install_svm.bat - Added the NAS copy step and an option to delete the local zip on uninstall
- nas.patch - The same changes as a diff against the stock files

## /eXoWin9x
Built on the stock eXoWin9x files. Games are copied from the matching year folder of the full eXoWin9x folder on the NAS the first time they are installed.
- Setup eXoWin9x.bat - Added the network share question for Lite copies
- eXo/util/install9x.bat - Added the NAS copy step and an option to delete the local zip on uninstall
- eXo/util/9x*.bat - Launchers no longer try to start a game that was not installed
- nas.patch - The same changes as a diff against the stock files

## /eXoWin3x and /eXoWin3x_v6
eXoWin3x v6: the stock eXoWin3x v2 (January 2021) moved to the eXo v6 framework, so it merges with eXoDOS, eXoWin9x and the other v6 projects and has a Lite version. The game zips and each game's DOSBox settings are unchanged.
- eXoWin3x_v6/make_win3x_v6.bat - builds the v6 project from the stock eXoWin3x folder. The stock eXoWin9x and eXoDOS folders must sit next to it, because LaunchBox, the eXo plugin, the DOSBox builds and the tools come from them. Add /nogames to build a Lite copy without the game zips
- eXoWin3x_v6/make_win3x_v6.ps1 - does the work. -Report only checks the sources (every launcher must have a game zip holding its launch folder) and -NoZipCheck skips that check, which is slow over a network
- eXoWin3x/Setup eXoWin3x.bat - the eXo v6 Setup (from eXoWin9x), with the network share question for Lite copies. The npcap question only appears when eXoWin9x is merged in. Every folder change starts from the Setup folder and the tools are called by path, because in the stock Setup one failed cd makes the util cleanup delete the files and folders of the wrong folder
- eXoWin3x/eXo/util/launch3x.bat, install3x.bat, altlaunch3x.bat - shared scripts that every game's launcher, install.bat and Alternate Launcher.bat call. They apply the global fullscreen, window size and aspect settings, back up and restore saves on uninstall and reinstall, and copy games from the NAS when eXo\util\nas_eXoWin3x.conf exists
- eXo/util/dosbox3x.txt (made by the build) - the 43 games that do not use DOSBox ECE r4230. Every DOSBox build eXoWin3x v2 used is file-for-file the same as one eXo v6 ships in eXo\emulators\dosbox, except svn_2 (one game), which ships in EXTWin3x.zip inside utilWin3x.zip
- The LaunchBox platform is renamed from "Windows 3x" to "Windows 3.X", the name LaunchBox and eXoWin9x v6 already use for it. LaunchBox and the eXo plugin are the eXoWin9x v6 versions (LaunchBox 13.24 instead of 11.9)
- The old game download links no longer work, so downloads were removed
```bat
make_win3x_v6.bat "\\192.168.1.10\Media\Games\eXo\eXoWin3x" "\\192.168.1.10\Media\Games\eXo\eXoWin3x-v6"
```
merge_eXo.bat, make_lite.bat and setup_nasutil.bat use an eXoWin3x-v6 folder next to the other projects.

## /eXo_Lite
- make_lite.bat - creates a Lite copy of a project without its game zips and adds the NAS scripts from this repo
- Currently supports eXoDREAMM, eXoScummVM, eXoWin9x and eXoWin3x (the v6 build)
### Example
```bat
make_lite.bat eXoDREAMM "\\192.168.1.10\Media\Games\eXo\eXoDREAMM" "D:\eXoDREAMM_Lite"
```
Then run Setup eXoDREAMM.bat in the new folder, answer Yes to the network share question, and enter the full eXoDREAMM folder.

## /eXoDOS_MediaLite
A Lite edition of the eXoDOS Media Pack, about 2 GB instead of about 240 GB. It keeps the LaunchBox images, platform lists and small launch files. The books, catalogs, magazines, soundtracks and videos stay on the NAS, and each one is copied the first time it is opened.
- make_media_lite.bat - makes the Lite zips from the full Media Pack. Put the files from its Content folder in the Content folder of an eXoDOS install and run Setup again, the same as the full Media Pack
- make_media_lite.ps1 - does the work for make_media_lite.bat. Use -Report to only list what would be kept and left on the share
- media_nas.bat - goes in eXo\util. LaunchBox opens every Lite item through it. It copies the item from the Media Pack zips on the share the first time, then opens it. The share folder is asked for on first use and saved in eXo\util\nas_media.conf
- Items are copied whole: a book's or video's folder, one magazine PDF, one cover disc or issue folder, or one soundtrack zip. Big Blue Disk and GameBytes stay local because all their issues share one folder
- Media that no LaunchBox item uses (about 1.6 GB) is left out
- The King's Quest V soundtrack entry in the stock pack points at a file name that is not in the zip, so it is left as it is
```
make_media_lite.bat "\\192.168.1.10\Media\Games\eXo\eXoDOS Media Pack\eXoDOS" "D:\eXoDOS Media Pack Lite"
```

## /eXo_Project_Merge
- OpenFolderBox.exe - used to make source folders selectable with a Windows GUI
- merge_projects.bat - copy all eXo Projects to a single install folder and run the installer which merges them into a single install. Run it from the destination folder
- merge_eXo.bat - merges every supported project into one new folder in a single run. It asks for Regular or Lite, the folder that holds the project folders (for example \\192.168.1.10\Media\Games\eXo) and the destination, then copies the projects, runs Setup once and, for Lite, sets up the NAS game copies for each project. Run it from this repo, since Lite merges use the NAS scripts in the project folders here
  - Regular: full copies of eXoWin3x, eXoDOS, eXoDREAMM, eXoScummVM, eXoDemoScene, eXoIF and eXoWin9x
  - Lite: eXoDOS (the official eXoDOS_Lite folder when present), eXoDREAMM, eXoScummVM, eXoWin9x and eXoWin3x without their games, with optional full copies of the projects that have no Lite version
  - eXoWin3x comes from the eXoWin3x-v6 folder when there is one. The stock eXoWin3x v2 has no Lite version and its games may not start in a merged install
  - Offers the eXoDOS Media Pack when it is found. In Lite mode it offers the Lite Media Pack, Full or None. Lite uses an eXoDOS Media Pack Lite folder next to the projects when there is one, otherwise it makes one in the new install
  - merge_eXo.bat /dryrun lists what would be copied without changing anything
### TODO
- TBD

## To Create
- Nothing planned

## Checks
GitHub Actions (.github/workflows/check.yml) runs on every push to main and dev and on every pull request:
- tests/lint.ps1 - every .ps1 must parse, and every goto and call :label in the batch files must name a label that exists
- PSScriptAnalyzer on the .ps1 scripts (errors fail the check, warnings are shown)
- tests/run.ps1 - every Setup and its .nas copy must change folders from its own folder, call its tools by path, guard the util cleanup and stop when unzip.exe cannot be used
- a SonarQube Cloud scan (sonar-project.properties)

Run the same checks locally with `powershell -File tests\lint.ps1` and `powershell -File tests\run.ps1`.
