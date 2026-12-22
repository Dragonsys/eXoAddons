# eXoAddons

These are my own add-ons for the eXo projects. They let a Lite install pull its games from a NAS, merge several projects into one install, rebuild eXoWin3x on the eXo v6 framework, and slim the eXoDOS Media Pack down to a Lite edition. This is an unofficial collection: it is not part of the eXo projects, and the eXo team does not support it.

The latest release is 1.0.0. The VERSION file holds the version I'm working on now, and [CHANGELOG.md](CHANGELOG.md) lists what changed in each release. If you want to report a problem or ask for a feature, [CONTRIBUTING.md](CONTRIBUTING.md) explains how.

Every Setup in this repo, including the .nas copies in eXoDOS_nasutil, changes folders starting from its own folder and calls its tools by their full path. That matters because in the stock Setups a single failed cd lets the util cleanup delete files and folders in the wrong place. If unzip.exe or CHOICE.EXE can't be used, Setup now stops with an error instead of looping forever.

## Project sizes
I measured these on the NAS copies in November 2026, with eXoDOS at 6.04. All sizes are in GB.

**Download** is the size of the project folder as you copy it, before Setup, when everything is still zipped. **After Setup** adds what Setup extracts from the Content zips: LaunchBox, metadata, images, manuals and game data. Setup keeps the zips, so both are counted. The games themselves stay zipped until you install them, and each installed game adds its unzipped size on top.

A **Lite** install leaves the game zips on the NAS and copies each game over the first time you install it, so it grows as you play. eXoWin3x, eXoDemoScene and eXoIF have no Lite version.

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

The Lite total only counts the projects that have a Lite version. If you add full copies of eXoWin3x, eXoDemoScene and eXoIF to a Lite merge, add their Regular sizes too. A merged install comes out slightly smaller than the sum of its projects, because Setup only extracts one LaunchBox.zip.

## /eXoDOS
This folder is built on the stock eXoDOS v6.04 files and adds NAS support to eXoDOS Lite.

- **Setup eXoDOS.bat** asks whether the games should come from a network share.
- **eXo/util/install.bat** copies each game from the NAS when you install it.
- **eXo/Update/update.bat** copies updates from the NAS when they are there and downloads them otherwise. It never offers a version older than the one you have installed.
- **nas.patch** holds the same changes as a diff against the stock 6.04 files, and patch_files_info.txt explains where each change goes.

To install it, copy the contents of this folder over your eXoDOS Lite folder, run Setup eXoDOS.bat, answer Yes when it asks about a network share, and enter the path of the full eXoDOS folder on the NAS.

There are a few things I'd still like to add for NAS installs: running the updater straight after Setup, copying the LaunchBox license.xml across when there is one, letting you pick the NAS location when it's on a mapped drive, and allowing the NAS location to be an eXo root folder that holds every project.

## /eXoDOS_nasutil
This is a small add-on that sets up NAS support after Setup has already been run. It works with eXoDOS v6.04 Lite, eXoDREAMM Lite, eXoScummVM Lite, eXoWin9x Lite and eXoWin3x v6 Lite, merged installs included. Run setup_nasutil.bat from eXo\util\eXoDOS_nasutil.

## /eXoDREAMM, /eXoScummVM and /eXoWin9x
These three are built on the stock files of each project (eXoDREAMM 4.0.0) and work the same way: a Lite copy fetches each game from the full project folder on the NAS the first time you install it. For eXoWin9x the game comes from the matching year folder.

In each one, the Setup (Setup eXoDREAMM.bat, Setup eXoScummVM.bat or Setup eXoWin9x.bat) asks the network share question for Lite copies. The install script (eXo/util/install_drm.bat, install_svm.bat or install9x.bat) adds the NAS copy step and offers to delete the local zip when you uninstall a game. In eXoWin9x, the eXo/util/9x*.bat launchers also no longer try to start a game that isn't installed. Each folder has a nas.patch with the same changes as a diff against the stock files.

## /eXoWin3x and /eXoWin3x_v6
eXoWin3x v6 is the stock eXoWin3x v2 (January 2021) moved onto the eXo v6 framework. That lets it merge with eXoDOS, eXoWin9x and the other v6 projects, and gives it a Lite version. The game zips and each game's DOSBox settings are left exactly as they were.

**eXoWin3x_v6/make_win3x_v6.bat** builds the v6 project from the stock eXoWin3x folder. The stock eXoWin9x and eXoDOS folders have to sit next to it, because LaunchBox, the eXo plugin, the DOSBox builds and the tools are taken from them. Add /nogames to build a Lite copy without the game zips. The real work happens in **make_win3x_v6.ps1**: its -Report switch only checks the sources, making sure every launcher has a game zip that holds its launch folder, and -NoZipCheck skips that check, which is slow over a network.

```bat
make_win3x_v6.bat "\\192.168.1.10\Media\Games\eXo\eXoWin3x" "\\192.168.1.10\Media\Games\eXo\eXoWin3x-v6"
```

**eXoWin3x/Setup eXoWin3x.bat** is the eXo v6 Setup taken from eXoWin9x, with the network share question for Lite copies added. It only asks about npcap when eXoWin9x is merged in, and like every Setup here it changes folders starting from its own folder and calls its tools by path.

**eXoWin3x/eXo/util/launch3x.bat, install3x.bat and altlaunch3x.bat** are shared scripts that every game's launcher, install.bat and Alternate Launcher.bat call. They apply the global fullscreen, window size and aspect settings, back up saves on uninstall and restore them on reinstall, and copy games from the NAS when eXo\util\nas_eXoWin3x.conf exists.

The build also writes **eXo/util/dosbox3x.txt**, which lists the 43 games that don't use DOSBox ECE r4230. Every DOSBox build that eXoWin3x v2 used is identical, file for file, to one that eXo v6 already ships in eXo\emulators\dosbox. The one exception is svn_2, used by a single game, which ships in EXTWin3x.zip inside utilWin3x.zip.

A couple of other things change along the way. The LaunchBox platform is renamed from "Windows 3x" to "Windows 3.X", which is the name LaunchBox and eXoWin9x v6 already use. LaunchBox and the eXo plugin are the eXoWin9x v6 versions, so you get LaunchBox 13.24 instead of 11.9. The old game download links no longer work, so the downloads are gone.

merge_eXo.bat, make_lite.bat and setup_nasutil.bat all look for an eXoWin3x-v6 folder next to the other projects.

## /eXo_Lite
make_lite.bat makes a Lite copy of a project without its game zips and adds the NAS scripts from this repo. It currently handles eXoDREAMM, eXoScummVM, eXoWin9x and eXoWin3x (the v6 build). For example:

```bat
make_lite.bat eXoDREAMM "\\192.168.1.10\Media\Games\eXo\eXoDREAMM" "D:\eXoDREAMM_Lite"
```

Then run Setup eXoDREAMM.bat in the new folder, answer Yes to the network share question, and enter the path of the full eXoDREAMM folder.

## /eXoDOS_MediaLite
This is a Lite edition of the eXoDOS Media Pack, about 2 GB instead of about 240 GB. It keeps the LaunchBox images, platform lists and small launch files, while the books, catalogs, magazines, soundtracks and videos stay on the NAS until you open one. The first time you do, it's copied across.

**make_media_lite.bat** makes the Lite zips from the full Media Pack. Put the files from its Content folder into the Content folder of an eXoDOS install and run Setup again, just as you would with the full Media Pack. **make_media_lite.ps1** does the work behind it, and -Report only lists what would be kept and what would stay on the share.

**media_nas.bat** goes in eXo\util, and LaunchBox opens every Lite item through it. The first time you open an item, it copies it from the Media Pack zips on the share and then opens it. It asks for the share folder on first use and saves it in eXo\util\nas_media.conf.

Items are copied whole, whether that's a book's or video's folder, a single magazine PDF, one cover disc or issue folder, or one soundtrack zip. Big Blue Disk and GameBytes stay local, because all of their issues share one folder. About 1.6 GB of media that no LaunchBox item uses is left out. The King's Quest V soundtrack entry in the stock pack points at a file name that isn't in the zip, and I've left it as it is.

```
make_media_lite.bat "\\192.168.1.10\Media\Games\eXo\eXoDOS Media Pack\eXoDOS" "D:\eXoDOS Media Pack Lite"
```

## /eXo_Project_Merge
**merge_eXo.bat** merges every supported project into one new folder in a single run. It asks whether you want Regular or Lite, which folder holds your project folders (for example \\\\192.168.1.10\Media\Games\eXo) and where the new install should go. Then it copies the projects, runs Setup once and, for Lite, sets up the NAS game copies for each project. Run it from this repo, because Lite merges use the NAS scripts in the project folders here.

A Regular merge takes full copies of eXoWin3x, eXoDOS, eXoDREAMM, eXoScummVM, eXoDemoScene, eXoIF and eXoWin9x. A Lite merge takes eXoDOS (the official eXoDOS_Lite folder when there is one), eXoDREAMM, eXoScummVM, eXoWin9x and eXoWin3x without their games, and offers full copies of the projects that have no Lite version. eXoWin3x comes from the eXoWin3x-v6 folder when there is one; the stock eXoWin3x v2 has no Lite version, and its games may not start in a merged install.

When it finds the eXoDOS Media Pack, it offers that too. In Lite mode you can choose the Lite Media Pack, the full one or none. For the Lite one it uses an eXoDOS Media Pack Lite folder next to your projects if there is one, and otherwise makes one in the new install. Run merge_eXo.bat /dryrun to see what would be copied without changing anything.

The folder also has **merge_projects.bat**, which copies all the eXo projects into a single install folder and runs the installer to merge them. Run it from the destination folder. **OpenFolderBox.exe** is the small tool that shows a Windows folder picker, so you can choose the source folders with the mouse.

## Checks
GitHub Actions (.github/workflows/check.yml) runs these on every push to main and dev and on every pull request:

- **tests/lint.ps1** checks that every .ps1 parses and that every goto and call :label in the batch files points at a label that exists.
- **PSScriptAnalyzer** looks over the .ps1 scripts. Errors fail the check, and warnings are shown.
- **tests/run.ps1** checks that every Setup and its .nas copy changes folders from its own folder, calls its tools by path, guards the util cleanup and stops when unzip.exe can't be used.
- A **SonarQube Cloud** scan, set up in sonar-project.properties.

You can run the first and third locally with `powershell -File tests\lint.ps1` and `powershell -File tests\run.ps1`.
