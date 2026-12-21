# Changelog

All notable changes to this repo are listed here. Versions follow [Semantic Versioning 2.0.0](https://semver.org/).

## [Unreleased]

## [1.0.0] - 2026-12-21
The first versioned release. It collects the work since the repo started in 2023.

### Added
- eXoDOS: NAS support for eXoDOS Lite, updated for eXoDOS 6.04. Setup, install.bat and update.bat copy games and updates from the full eXoDOS folder on the NAS, with nas.patch as a diff against the stock files.
- eXoDOS_nasutil: sets up NAS support after Setup has already run, for eXoDOS, eXoDREAMM, eXoScummVM, eXoWin9x and eXoWin3x v6 Lite, including merged installs.
- eXoDREAMM, eXoScummVM and eXoWin9x Lite with NAS game copies, and an option to delete the local zip on uninstall.
- eXoWin3x v6: make_win3x_v6.bat builds the stock eXoWin3x v2 on the eXo v6 framework, so it merges with the other v6 projects and has a Lite version.
- eXo_Lite/make_lite.bat: makes a Lite copy of a project without its game zips.
- eXoDOS_MediaLite: a Lite edition of the eXoDOS Media Pack (about 2 GB) that copies each book, magazine, soundtrack or video from the NAS the first time it is opened.
- eXo_Project_Merge/merge_eXo.bat: merges every supported project, Regular or Lite, into one install in a single run, with a /dryrun option.
- The project size table in the README.
- CONTRIBUTING.md on reporting problems, asking for features, security reports and pull requests.
- GitHub Actions checks (syntax, PSScriptAnalyzer, Setup tests) and a SonarQube Cloud scan.

### Changed
- The repo is renamed from eXoDOS to eXoAddons, since it holds add-ons for all the eXo projects.

### Fixed
- Every Setup (and its .nas copy) changes folders from its own folder and calls its tools by path. In the stock Setups one failed cd let the util cleanup delete the files and folders of the wrong folder.
- Setup stops with an error when unzip.exe or CHOICE.EXE cannot be used, instead of looping.
- The eXoDOS scripts handle a blank NAS path.
- Lite launchers no longer try to start a game that was not installed.

[1.0.0]: https://github.com/Dragonsys/eXoAddons/releases/tag/v1.0.0
