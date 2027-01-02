# Codeblood

A fast, simple text editor and a diff tool for the Mac, for the times when you need to get at the code. It is opinionated, looks and works like VS Code where that helps, and leaves out the rest. It is written in [Blood](https://github.com/anomalyco/blood).

## Install

Needs a Mac with Apple Silicon and macOS 14.4 or later. To read pull requests and issues it also needs GitHub's `gh`, logged in.

```
curl -fsSL https://raw.githubusercontent.com/danielv14/codeblood/main/tools/get.sh | bash
```

It puts Codeblood in Applications and a `codeblood` command in `~/.local/bin`. The app says when there is a new version. `codeblood update` fetches it from a terminal.

## Open something

```
codeblood                     the repository or worktree you stand in
codeblood path/to/repo
codeblood fix-login           a worktree by its name or its branch
codeblood src/cli.ts:120      a file, at a line
codeblood pr 12               a pull request
```

There is no agent in it. Work with yours in another app. It can open code for you here, in the window you already have, if you put this in your `~/.claude/CLAUDE.md`:

```
To show me code, run `codeblood <path of the worktree>` or `codeblood <path>:<line>`. It opens in my editor.
```

## What it does

- **Changes:** all that a branch has done, or only what isn't committed, in groups with the code first.
  Mark files as read, and see what is new since then.
- **Graph:** what uses a place in the code, and what it uses.
  It opens with all files of the repository, folder by folder, whatever you have in front.
  Press a folder to start there, or "Choose a place" to start at any folder or file, at a package or at the changes, and "Whole repo" takes you back to all of it.
  "Graph" over a review starts at its changes.
  What uses it stands to the left and what it uses to the right, folder by folder.
  Each file is a small box, and the arrows point at the files that are used.
  Rest the pointer on a box to see which file it is and what it has to do with, and press it to keep that in sight.
  A folder at the sides can be pressed too, and "Start here" then goes on from it.
  The arrow back at the top goes to where you were.
  "All" also follows those that use it through others, and "Tests" counts the tests too.
  Amber says that two folders use each other.
  "Show in the graph" is also there for what you press with the other button in the list of files.
  It reads TypeScript, JavaScript, Python, C and Blood.
- **Notes:** write on the lines, and copy them as one message for Claude or send them as a review on GitHub.
- **Branches and worktrees:** all in one list, with what Claude Code is doing in each.
  Each keeps its own tabs and terminal.
- **Repositories:** the name at the top left lists those you have had open.
  Give one a star to have it first, or take it off the list.
  Its folder stays where it is.
- **Commit, push and pull:** stage files or single changes, and undo them.
  A push is never forced, and a pull never merges.
  The sign beside the branch at the top turns yellow when the server has new commits, which is looked for every five minutes, and a press there pulls them.
- **GitHub:** read, review and answer pull requests and issues, open or closed, with nothing checked out.
  See what GitHub Actions runs and has run, and for what failed its steps and the end of its log.
  All of it is listed in the panel to the left, and the one you choose is beside it.
  The files of a pull request stand as a tree beside its changes, and "Files" hides them.
- **Files:** all of the project, where the other button of the pointer, or the buttons over the list, make new files and folders, rename them, and move them to the Trash.
  Write `a/b.ts` to make the folder too.
  Pull a file or a folder to another folder to move it there: what is open goes along, one with the same name is asked about first, and "Undo" or `⌘Z` takes it back.
  Pull a file to the code to open it there, at an edge of it to have both side by side, or among the tabs.
  Imports of what is moved are updated in TypeScript and JavaScript.
  Hold `⌘` or `⇧` and press to choose several and move, copy or trash them together, and hold `⌥` while you pull to make a copy.
  The magnifier over the list shows only the files with some words in their path.
  `⌘1` puts the keyboard in the list: arrows, `Space` to look, `Enter` to open, and letters to look for a file.
- **Code:** definitions and references, and editing with many carets.
  Rest the pointer on a name to see its type, where it is imported from and what is written about it.
  Press it with the other button to rename it everywhere: in one file it is a step like any other, and several files are saved at once and go back at once, also with `⌘Z`.
  Lines down through the code show how far in it is, with a clearer one for the block that the caret is in, and the brackets around the caret are marked.
  You can turn the lines off in the settings.
  There you also choose whether the caret is a line or a block, and whether it blinks.
  Beside the numbers you see which lines are new (green), changed (striped yellow) or removed (red) since the branch left main, also before you save.
  Press a mark to see what was there, and to undo that change.
- **Search:** in a file or in the whole project, for words or a regular expression, and only in the folders you choose.
  Replace one place, a file or all of it.
  You see what would change first, and can put it back afterwards.
- **Who and when:** behind the line you are at stands who changed it last, when, and in which commit.
  Rest the pointer there for the whole message, and the way to the commit and to the pull request that it came with.
  "History" over a file lists all commits that changed it, also under the names it had before, and follows you to the next file.
  "Compare with your copy" shows what has become of the file since one of them.
  The sign on another row compares it with the one in front.
  In the settings you can turn the words behind the line off, or make them fainter or clearer.
- **Suggestions while you write**, from the project's own TypeScript: one from another file brings its import along.
  In a call, what it takes is shown over the line.
  You can turn off either of them in the settings, and also the error messages and the marks for changed lines.
  There you also set how strong the colors of errors, of Git changes and of comments are.
- **Saving:** a file is formatted with the project's own Prettier or [oxfmt](https://oxc.rs/docs/guide/usage/formatter), whichever it has settings for, when you save it, unless you turn that off in the settings.
  There you can also have a file saved by itself when you go from it to another tab, the terminal or another app.
  What somebody else has written in the file meanwhile is never replaced that way.
- **Problems:** type errors under the code as you write, and the project's own type check, ESLint, oxlint, Prettier and oxfmt, run on what changed.
  Where something can be done, a bulb stands beside the line with the caret and shows the quick fixes of TypeScript, ESLint and oxlint.
- **Side bar:** drag the icons at the left edge to the order you like, between the large ones at the top and the small ones at the bottom.
  The settings show both as lists, and put them back as they were.
- **Themes:** its own dark one, and the four of [Catppuccin](https://catppuccin.com): Latte, which is light, Frappé, Macchiato and Mocha.
  They colour everything, also the terminal.
  Choose a light or a dark one whatever the Mac is set to, or have it change with the Mac.
- **Terminal, tabs and panes**, and previews of Markdown, SVG and pictures.

The tools and Git hooks of a project can run any code. So they are off in the branches of others that you switch to from GitHub, until you turn them on. A branch that you checked out in another way counts as your own.

## Keys

None is needed: all of it can be done with the pointer. `⌘P` finds files and actions, and shows their keys.

<details>
<summary>All keys</summary>

| | |
| --- | --- |
| `⌘P` | Files and actions, with the files you opened last first. All actions are here, with their keys. "Change theme" shows each theme as you go through them |
| `⌘F`, `⌘G` / `⇧⌘G` | Search on the page, next and previous hit |
| `⌥⌘F` | Replace in this file (`Ctrl H` on Linux) |
| `⇧⌘F` | Search the project, and replace in it. `Enter` or `F4` goes to the next result, with `⇧` to the one before. `↓` goes into the list, where `Delete` takes one out and `⌘Enter` replaces it |
| `⌘T` | Go to a function, a class or a type in the whole project. `#` and a name in `⌘P` does the same |
| `⇧⌘O` / `⌃G` | Go to a name in the file / to a line |
| `⌘E` | Switch worktree |
| `⌘J` | Terminal: open it, go to it, hide it |
| `⌘S` | Save, and format with Prettier or oxfmt in projects that have it |
| `⌘W` | Close the tab. It never closes the window; on a Mac `⇧⌘W` does |
| `⇧⌘T` | Open the tab that was closed last again, where it stood. Once more for the one before it |
| `⌘1` to `⌘6` | Files, changes, branches, pull requests and issues, commits, problems |
| Arrows, `Space`, `Enter` | In the list of the files: to another row or folder, look at the file, open it. With `⇧` several are chosen, and `⌘A` chooses all |
| `⌘C`, `⌘X`, `⌘V`, `F2`, `⌘⌫` | In the same list: copy, cut, put in the folder, rename, move to the Trash |
| `J` / `K`, `N` / `P` | Next and previous change, file |
| `⌥F3` / `⌥⇧F3` | Next and previous change in an open file, with what was there |
| `J` / `K`, arrows, space | Roll a conversation, until you go to the box under it |
| `R` / `U` | Mark as read and go on / only what is new since then |
| `S` | Old and new side by side |
| `C` | Note on the line under the pointer |
| `←` / `→` | Roll long lines sideways in a review, as two fingers or `⇧` and the wheel do everywhere |
| `F8` / `⇧F8` | The next error or warning / the one before |
| `⌘.` | Quick fixes for the line |
| `F2` | Rename a name everywhere |
| `F12` / `⇧F12` | Definition / references. `F4` goes through them |
| `⌃Space` / `⌘I`, `⇧⌘Space` | What could be written here / parameter hints. `↑` / `↓` choose, `Enter` or `Tab` takes it and `Esc` closes |
| `⌘Enter` | Open the panel for commits, and commit in it. Or finish the review of a pull request |
| `⇧⌘Enter` | Commit and push, in that panel |
| `⌥←` / `⌥→`, `⌘←` / `⌘→` | To the next word, to the edge of the line. `⌘↑` / `⌘↓` go to the ends of the file, and with `⇧` what lies between is chosen |
| `⌥⌫` / `⌘⌫` | Delete the word, or back to the beginning of the line |
| `⌘D` / `⇧⌘L` | Choose the next place with the same text / all of them |
| `⌃⇧⌘→` / `⌃⇧⌘←` | Choose what is around / less again |
| `⌘U` | The carets go back to where they were |
| `⌥` and a click, `⌥⌘↑` / `⌥⌘↓` | One more caret: there, above, below. `⇧⌥` and a pull chooses a box |
| `⌘L` | Choose the line, and then the next one too |
| `⌘/`, `⌥↑` / `⌥↓` | Comment lines, move them up or down |
| `⌥⇧↑` / `⌥⇧↓`, `⇧⌘K` | Duplicate lines, delete them |
| `⌃A`, `⌃E`, `⌃K`, `⌃J` and so on | What a Mac knows everywhere: the edges of the line, delete to its end, join with the next |
| `⌘[` / `⌘]` | Back and forward, as the arrows at the top of the window and the buttons at the side of the mouse |
| `⌘\` / `⇧⌘\` | Split right / down |
| `⌘,` | Settings: what is shown, which tabs stay open, where the icons of the side bar stand, what helps in the editor, the theme, fonts, sizes, weight, line height and font smoothing, and updates of the app |

</details>

## Work on it

```
cd app
blood test
blood build -o codeblood codeblood.main && ./codeblood .
```

`tools/install.sh` builds the app on your Mac and installs that. It needs Apple's command line tools, and before macOS 15 also `brew install llvm`, and fetches the right version of Blood by itself. `codeblood update` goes back to the latest version from GitHub.

GitHub builds and releases a new version when main gets a commit that is called `release v1.2.3`, with the news in its message. Ask Claude for it, or press *Run workflow* for [Release](https://github.com/danielv14/codeblood/actions/workflows/release.yml).

It runs on Linux as well, where `tools/linux.sh` fetches what it needs. `tools/shots.sh STEP...` saves pictures of the app without a window, over a made-up project; the steps are in `app/shots.blood`. `tools/check.sh` runs all the tests and checks.

The app is in `app`, its web site in `site`, and what builds and releases the app in `tools`. In `app`:

- `window` holds what the window knows and what each message does, and `draw` draws it. The folders in them are the same.
- `code` reads and edits code: languages, references, the graph, and the checks of a project.
- `git` has Git, GitHub and the changes.
- `show` gets things ready to be looked at: pages, Markdown, pictures, panes and themes.
- `system` is what has to do with the computer: terminals, programs, updates, and what is remembered.

Each folder in the last four is a module of its own, and knows nothing of the window.

What it remembers, also the size of the window, is in `~/Library/Application Support/Codeblood`. Licences of the fonts and other people's work are in `app/licenses`.

## Licence

[MIT](LICENSE). The fonts and the icons in them have licences of their own, in `app/licenses`.
