# Contributing

Thanks for helping. This repo holds my add-ons for the eXo projects: the NAS (Lite) support, the project merge scripts, eXoWin3x v6 and the Lite Media Pack. It does not hold the eXo projects themselves.

- A problem with one of my scripts or one of the files changed here belongs in this repo.
- A problem with a stock eXo file, a game or its settings belongs with the eXo project. If you are not sure which it is, open an issue here and say so.

## Before you open an issue
- Search the [open and closed issues](https://github.com/Dragonsys/eXoAddons/issues?q=is%3Aissue). If one already covers it, add what you know there instead of opening a new one.
- Read the section of the [README](README.md) for the folder you are using. It says which stock version each folder is built on and how to install it.
- Keep to one problem or one request per issue. Two problems in one issue are easy to lose track of.

## Reporting a problem
A good bug report lets me repeat what you saw. Please include:

- **Project and version**: for example eXoDOS 6.04, eXoWin9x, eXoWin3x v6.
- **Regular or Lite**, and whether it is a **merged install** (merge_eXo.bat or merge_projects.bat) and which projects are in it.
- **Where the games come from**: a local folder, a mapped drive (for example `M:\Games\eXo`) or a network path (for example `\\server\share\eXo`). You can blank out names you do not want to share, but keep the shape of the path.
- **Which script** you ran, for example `Setup eXoWin9x.bat`, `make_lite.bat` or a game's launcher, and with which answers or arguments.
- **What happened** and **what you expected** to happen.
- **Steps** to make it happen again, starting from a fresh copy if you can.
- **The exact error text**. Copy it from the window rather than retyping it. A screenshot helps too.
- **Windows version**.

If a script stopped part way, say what it printed last. Please do not paste product keys, passwords or private paths you do not want public.

## Asking for a feature
A good feature request explains the need before the solution. Please include:

- **The problem**: what you are trying to do and what gets in the way today.
- **Which projects** it touches: eXoDOS, eXoDREAMM, eXoScummVM, eXoWin9x, eXoWin3x, the Media Pack or the merge scripts.
- **How it should work** from your side: what you would run, what it would ask, and what you would end up with.
- **Regular, Lite or both**, and whether it matters for merged installs.
- **Anything you tried** or other ways around it you know of.

I decide what fits this repo. A request may be closed if it belongs in the eXo projects themselves or would break the stock layout they expect.

## Security problems
Do not report security problems in a public issue. Use [Report a vulnerability](https://github.com/Dragonsys/eXoAddons/security/advisories/new) on the repo's Security tab, which sends it to me privately. Examples are a script that can delete files outside its own folder, or one that runs files it should not trust.

## Pull requests
- Open or find an issue first, so we agree on the change before you write it.
- Branch from `dev` and open the pull request into `dev`. `main` only gets releases.
- Keep one change per pull request, and say `Closes #<issue>` in its description.
- Batch files must keep Windows (CRLF) line endings and plain ANSI text, or cmd.exe misreads them.
- Every folder change in a Setup or install script must start from a known folder (`cd /d "%var%\eXo\util"`, not `cd exo`), and tools must be called by path (`.\unzip.exe`). A failed `cd` must never let a cleanup step run in the wrong folder.
- Run `powershell -File tests\lint.ps1` and `powershell -File tests\run.ps1` before you push. GitHub Actions runs them on every pull request, along with PSScriptAnalyzer and a SonarQube Cloud scan, and all of them must pass.
- Say how you tested it: which projects, Regular or Lite, merged or not.
- I keep VERSION and CHANGELOG.md up to date when changes are merged, so you do not need to change them.
