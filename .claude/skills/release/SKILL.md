---
name: release
description: Release a new version of Codeblood. Use when asked for a version ("släpp en version", "ny release").
---

# Release

`release.sh`, beside this file, does everything but two things, which are yours: whether it is a patch or a minor, and what the news says.

## 1. Look

```
.claude/skills/release/release.sh look
```

`NOTHING TO RELEASE`: say so, and you are done.

Otherwise it lists the pull requests since the last version. Read the diff too wherever a description leaves open what the user notices. Done when you can say for each one what is different for them, or that nothing is.

## 2. Patch or minor

Judge all changes together by what the user notices:

- **minor**: they can do something they couldn't, or something they use works in another way.
- **patch**: the rest, such as fixes, small touches, speed and refactoring.

`major` works the same way, and is only for when the user asks for it.

## 3. Write the news

In a file outside the repository, one point per line, in English, whatever language you speak with the user:

```
- The terminal sits in a tab beside the code
- Half-written notes are kept
```

What the user notices, in their words, the most important first. The app shows the first four, each on one line of at most 50 characters. Several pull requests can be one point. If nothing is noticed, the one point is `- Improvements under the hood`.

## 4. Publish

```
.claude/skills/release/release.sh publish minor FILE
```

It pushes a commit to main that has no files, only the version and the news in its message, and waits until GitHub has built and published the version. That takes about four minutes, and longer when the tests still run on main. Run it in the background, or give it ten minutes.

`RELEASED`: tell the user the version and the news, in a line or two. `NOT RELEASED`: read the log of the run it links to, and tell them what went wrong. Once that is mended, publish again. `STILL WAITING`: GitHub has no Mac free, which can take three quarters of an hour. Look at the run later instead of publishing again.
