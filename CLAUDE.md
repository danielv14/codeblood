# Codeblood

Everything here is written in Blood, a young language that you don't know from your training.

**Read the skill `blood` (`.claude/skills/blood/SKILL.md`) before any work in this repo**, also before a review or a question about the code. Before you write Blood, read its `references/language.md` and `references/traps.md` too. `blood guide <topic>` has more, such as `ui` and `testing`.

## Done

In `app`: `blood test` and `blood check` pass, and `blood lint` says nothing new.

## Where things are

`app` and `site` are two packages of Blood that know nothing of each other, so run `blood` inside the one you work on. `tools` builds and releases the app.

In `app` the folders only sort: a name comes from the `namespace` in the file, never from its path. All of `window` and `draw` is the one namespace `codeblood`, and every other folder with code in it has its own. `window` holds what the window knows and does, and `draw` draws it, with the same folders in both.

`tools/get.sh` stays where it is: the site, the README and people's notes fetch it from main by that address.

## The window

It is opened seldom, so it has to be understood at once, with only the pointer. Everything that can be done is a button in sight where it is done, with a sign (`app/draw/parts/signs.blood`) and, unless the sign is common, words. Only the signs at the left edge have their names in the hint, to leave the room to the code. Keys are only the quick way: they stand in the hint that comes up when the pointer rests (`icon`, `signed` and `tool` take them), in `⌘P` and in `README.md`, and never as what a button is called.

## Releases

A pull request needs no version. When asked for one, use the skill `release` (`.claude/skills/release/SKILL.md`): it writes `RELEASE.md`, and GitHub builds and publishes what stands there. "Run workflow" on GitHub does without the skill.

GitHub's Mac only builds the app for a release. Don't put tests there, of the installation, the update, the pointer or anything else: they failed on the tests and not on the app, and each failure is a mail. The released version is tried by hand on a Mac. What is wrong there is looked into on that Mac, in a remote session, once its owner has agreed.

`test.yml` on Linux has to be green on main before a release, and `release.sh` refuses otherwise. A failed release isn't started again to see whether it helps: find out why first.

## This repository is public

So is every commit, pull request, picture and log, for good. Nothing from a private repository, no names of customers or internal services, and no real paths or addresses in tests and pictures.

## Merging

GitHub writes the private address of the account in every commit that it merges, so never merge with its button or its API. When the checks of a pull request are green, make it one commit by Claude (`noreply@anthropic.com`) on top of main, and push that to the branch and then to main: `git push origin HEAD:main`. GitHub marks the pull request as merged by itself. Look at `git log -1 --format='%ae %ce'` first.

## The skill `blood`

It is Blood's own (MIT, `app/licenses/Blood-LICENSE.txt`), from the version that the project is built with. Only the description is ours. When Blood is updated, take the new one from `share/skill` in its folder, and `references` and `examples` from `skills/blood` at the same tag, and keep the description.
