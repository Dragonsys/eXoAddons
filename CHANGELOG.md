# Changelog

This file lists the notable changes to this repo in each release. Versions follow [Semantic Versioning 2.0.0](https://semver.org/).

## [Unreleased]

### Changed
- I reworded the README, CONTRIBUTING and the messages the scripts print so they read more clearly. The README now explains each folder in a few sentences instead of clipped notes, and the leftover placeholder TODO sections are gone. How the scripts work is unchanged.

## [1.0.0] - 2026-12-21
This is the first versioned release, and it gathers up everything I've built since the repo started in 2023.

### Added
- NAS support for eXoDOS Lite, brought up to eXoDOS 6.04. Setup, install.bat and update.bat copy games and updates from the full eXoDOS folder on the NAS, and nas.patch holds the changes as a diff against the stock files.
- eXoDOS_nasutil, which sets up NAS support after Setup has already run. It works with eXoDOS, eXoDREAMM, eXoScummVM, eXoWin9x and eXoWin3x v6 Lite, merged installs included.
- Lite versions of eXoDREAMM, eXoScummVM and eXoWin9x that copy games from the NAS, with an option to delete the local zip when you uninstall a game.
- eXoWin3x v6. make_win3x_v6.bat rebuilds the stock eXoWin3x v2 on the eXo v6 framework, so it merges with the other v6 projects and gets a Lite version.
- eXo_Lite/make_lite.bat, which makes a Lite copy of a project without its game zips.
- eXoDOS_MediaLite, a Lite edition of the eXoDOS Media Pack (about 2 GB). It copies each book, magazine, soundtrack or video from the NAS the first time you open it.
- eXo_Project_Merge/merge_eXo.bat, which merges every supported project, Regular or Lite, into one install in a single run. It also has a /dryrun option.
- A table of project sizes in the README.
- CONTRIBUTING.md, covering problem reports, feature requests, security reports and pull requests.
- GitHub Actions checks (syntax, PSScriptAnalyzer and the Setup tests) and a SonarQube Cloud scan.

### Changed
- The repo is now called eXoAddons instead of eXoDOS, since it holds add-ons for all the eXo projects.

### Fixed
- Every Setup, and its .nas copy, now changes folders starting from its own folder and calls its tools by path. In the stock Setups, one failed cd let the util cleanup delete files and folders in the wrong place.
- Setup stops with an error when unzip.exe or CHOICE.EXE can't be used, instead of looping.
- The eXoDOS scripts cope with a blank NAS path.
- Lite launchers no longer try to start a game that isn't installed.

[1.0.0]: https://github.com/Dragonsys/eXoAddons/releases/tag/v1.0.0
