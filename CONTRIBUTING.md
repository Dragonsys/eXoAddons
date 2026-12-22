# Contributing

Thanks for wanting to help. This repo holds my add-ons for the eXo projects: the NAS (Lite) support, the project merge scripts, eXoWin3x v6 and the Lite Media Pack. The eXo projects themselves live elsewhere.

If the problem is in one of my scripts or in a file I've changed here, this is the right place for it. If it's in a stock eXo file, a game or its settings, it belongs with the eXo project instead. Not sure which? Open an issue here and say so, and we'll work it out.

## Before you open an issue
Have a look through the [open and closed issues](https://github.com/Dragonsys/eXoAddons/issues?q=is%3Aissue) first. If one already covers what you're seeing, add what you know there rather than starting a new one. It also helps to read the [README](README.md) section for the folder you're using, since it says which stock version each folder is built on and how to install it. Please keep each issue to one problem or one request, because two things in one issue are easy to lose track of.

## Reporting a problem
A good bug report lets me see what you saw. These details help most:

- **Project and version**, for example eXoDOS 6.04, eXoWin9x or eXoWin3x v6.
- **Regular or Lite**, and whether it's a **merged install** (made with merge_eXo.bat or merge_projects.bat), and if so which projects are in it.
- **Where the games come from**: a local folder, a mapped drive (for example `M:\Games\eXo`) or a network path (for example `\\server\share\eXo`). Feel free to blank out names you'd rather not share, but keep the shape of the path.
- **Which script you ran**, such as `Setup eXoWin9x.bat`, `make_lite.bat` or a game's launcher, and the answers or arguments you gave it.
- **What happened**, and what you expected to happen instead.
- **How to make it happen again**, ideally starting from a fresh copy.
- **The exact error text.** Copy it from the window rather than retyping it; a screenshot helps too.
- **Your Windows version.**

If a script stopped partway through, tell me the last thing it printed. Please don't paste product keys, passwords or any private paths you don't want made public.

## Asking for a feature
The most useful feature requests start with the need rather than the solution. Tell me what you're trying to do and what gets in the way today, and which parts it touches: eXoDOS, eXoDREAMM, eXoScummVM, eXoWin9x, eXoWin3x, the Media Pack or the merge scripts. Then describe how you'd like it to work from your side, what you'd run, what it would ask and what you'd end up with. Mention whether it's for Regular, Lite or both, and whether it matters for merged installs. If you've already tried something, or know another way around the problem, say that too.

I decide what fits this repo. I may close a request if it belongs in the eXo projects themselves or would break the stock layout they rely on.

## Security problems
Please don't report security problems in a public issue. Use [Report a vulnerability](https://github.com/Dragonsys/eXoAddons/security/advisories/new) on the repo's Security tab instead, which sends it to me privately. A script that can delete files outside its own folder, or one that runs files it shouldn't trust, are the kind of thing I mean.

## Pull requests
Open an issue first, or find an existing one, so we can agree on the change before you spend time writing it. Branch from `dev` and open the pull request back into `dev`, because `main` only gets releases. Keep each pull request to one change, and put `Closes #<issue>` in its description.

A few rules keep the batch files safe:

- They must keep Windows (CRLF) line endings and plain ANSI text, or cmd.exe misreads them.
- Every folder change in a Setup or install script has to start from a known folder (`cd /d "%var%\eXo\util"`, not `cd exo`), and tools are called by path (`.\unzip.exe`). A failed `cd` must never let a cleanup step run in the wrong folder.

Run `powershell -File tests\lint.ps1` and `powershell -File tests\run.ps1` before you push. GitHub Actions runs both on every pull request, along with PSScriptAnalyzer and a SonarQube Cloud scan, and they all have to pass. In the pull request, say how you tested the change: which projects, Regular or Lite, and merged or not.

You don't need to touch VERSION or CHANGELOG.md. I keep those up to date when changes are merged.
