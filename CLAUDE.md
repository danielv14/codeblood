# Codeblood

Everything here is written in Blood, a young language that you don't know from your training.

**Read the skill `blood` (`.claude/skills/blood/SKILL.md`) before any work in this repo**, also before a review or a question about the code. Before you write Blood, read its `references/language.md` and `references/traps.md` too, whatever the skill says of reading them later. Read them with the Read tool, one at a time and to the end: a shell cuts them off at 30,000 characters. `blood guide <topic>` has more, such as `ui` and `testing`.

On Linux, `tools/linux.sh` puts Blood and all it needs in place, in half a minute.

## Done

`tools/check.sh` passes. It is all that GitHub runs for the app, and takes one to two minutes. For the site, `site/build.sh` has to get through, and "Putting it out" in `site/README.md` says how it is published. While you work, run `blood test FOLDER` in `app`, which takes seconds.

What is drawn or pressed is also looked at, with `tools/shots.sh`, in the smallest window (`SIZE=640x420`, `LEAST` in `app/system/own/own.blood`) and with large letters (`size=18,18`) too. Its steps send messages straight to the window, so what the pointer does needs a test with `r.turn(...)` as well, and not with `r.tell(...)`.

## What Blood refuses most often here

- `view_escapes`, and "must be owned": `.clone()` where the value is kept. Of a chain such as `a.split(" ")[0]`, give the first part a name first.
- "expected `std.Vec<T>`, found `[T; 1]`": `let xs: Vec<T> = [...]`.
- "unsupported closure": one that is kept or returned captures nothing. Make it a `fn`, or hand it straight to a call.
- `duplicate_definition`: all of `window`, `draw`, `main.blood` and `shots.blood` is one namespace, where `priv` names clash between files too. Search for the name first.
- `linear_not_consumed` for a `TempDir` in a test: close it on every way out.
- A `$` in a string is written `$$`.
- `blood check` doesn't look at tests, so only `blood test` says whether they compile.

## Where things are

`app` and `site` are two packages of Blood that know nothing of each other, so run `blood` inside the one you work on. `tools` builds and releases the app.

In `app` the folders only sort: a name comes from the `namespace` in the file, never from its path. All of `window` and `draw` is the one namespace `codeblood`, and every other folder with code in it has its own. `window` holds what the window knows and does, and `draw` draws it, with the same folders in both.

`window/on.blood` is the table of which message does what. What takes more than a few lines is a `fn State.…` in the file that it is about, and that is where a new one goes.

No file of code is longer than 600 lines, which `tools/size.sh` checks. Divide one before it gets there, by what changes together. A `priv fn Type.name` is known only in its own file, so it loses its `priv` when the file it is used from becomes another one.

Tests of the window stand in the folder of what they try, such as `window/side/side_tests.blood`, and share the window of `window/rig_tests.blood`. Put a new one beside those it is like, and not last in the file, where that of every other branch goes.

In "What it does" in `README.md` each sentence has a line of its own, so that two branches seldom meet there.

`tools/get.sh` stays where it is: the site, the README and people's notes fetch it from main by that address.

## The window

It is opened seldom, so it has to be understood at once, with only the pointer. Everything that can be done is a button in sight where it is done, with a sign (`app/draw/parts/signs.blood`) and, unless the sign is common, words. Only the signs at the left edge have their names in the hint, to leave the room to the code. Keys are only the quick way: they stand in the hint that comes up when the pointer rests (`icon`, `signed` and `tool` take them), in `⌘P` and in `README.md`, and never as what a button is called.

## Releases

A pull request needs no version. When asked for one, use the skill `release` (`.claude/skills/release/SKILL.md`): it pushes a commit `release v1.2.3` with the news in its message and no files, and GitHub builds and publishes that. The news of every version stand on its release on GitHub, and in no file. "Run workflow" on GitHub does without the skill.

GitHub's Mac only builds the app for a release. Don't put tests there, of the installation, the update, the pointer or anything else: they failed on the tests and not on the app, and each failure is a mail. The released version is tried by hand on a Mac. What is wrong there is looked into on that Mac, in a remote session, once its owner has agreed.

`test.yml` on Linux has to be green for what is on main before a release, and `release.sh` waits for it and refuses otherwise. Nothing that changes `.github/workflows` goes to main while a release is built, since GitHub then refuses to publish it. A failed release isn't started again to see whether it helps: find out why first.

## This repository is public

So is every commit, pull request, picture and log, for good. Nothing from a private repository, no names of customers or internal services, and no real paths or addresses in tests and pictures.

## Merging

GitHub writes the private address of the account in every commit that it merges, so never merge with its button or its API. `tools/land.sh FILE` does it instead, with the message of the commit in FILE: one commit by Claude on top of main, pushed to the branch, and to main when its checks are green. GitHub marks the pull request as merged by itself. Run it once before you open the pull request and once after, and land as soon as it is green, since others build on main.

Don't wait in line behind other pull requests. When more than one is ready, whoever gets there first lands them all with `tools/land.sh 102 103 104`, their own among them: the checks run once for all, and no branch but your own is touched. One that is `LEFT OUT` has a conflict, and its own branch merges main and is landed after. While that runs, the others leave main alone.

Main often moves while you work. Merge it into your branch before you begin on something large and before `tools/check.sh`.

## The skill `blood`

It is Blood's own (MIT, `app/licenses/Blood-LICENSE.txt`), from the version that the project is built with. Only the description is ours. When Blood is updated, take the new one from `share/skill` in its folder, and `references` and `examples` from `skills/blood` at the same tag, and keep the description.
