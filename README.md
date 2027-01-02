# Codeblood

A fast, lightweight Mac app for the times when you need to look at the code that your agents write. It looks and works like VS Code where that helps, and leaves out the rest. It is written in [Blood](https://github.com/anomalyco/blood).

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

It opens in the window you already have, so an agent can use it too. Put this in your `~/.claude/CLAUDE.md`:

```
To show me code, run `codeblood <path of the worktree>` or `codeblood <path>:<line>`. It opens in my editor.
```

## What it does

- **Changes:** all that a branch has done, or only what isn't committed, in groups with the code first. Mark files as read, and see what is new since then.
- **Graph:** the layers of the code. It begins at the root of the project with all folders shut, and each stands in a layer before those that it uses, as the imports tell. Press a folder to open it where it stands, with its own layers in it, and again to close it. Type the name of a file or a folder to have the way to it opened. It goes from the top down or from left to right. Arrows that go against the flow are amber. Drag a folder to another layer if you see it another way, or drag a folder or a file into another folder to try another structure: the arrows follow, nothing is moved on disk, and "Copy as a message for Claude" has the moves as a task for an agent. The arrow back at the top takes back what was done last. Press the sight on a folder, or a file or an arrow, to see only what it has to do with, and `Esc` to see all again and then to close the folder opened last. With "Changes" it shows where in all of it a change is and which links are new or gone. Press a file twice to open it. Pinch, or hold `⌘` and scroll, to zoom, and drag an empty place or scroll to move the map. It reads TypeScript, JavaScript, Python, C and Blood.
- **Notes:** write on the lines, and copy them as one message for Claude or send them as a review on GitHub.
- **Branches and worktrees:** all in one list, with what Claude Code is doing in each. Each keeps its own tabs and terminal.
- **Commit, push and pull:** stage files or single changes, and undo them. A push is never forced, and a pull never merges. The sign beside the branch at the top turns yellow when the server has new commits, which is looked for every five minutes, and a press there pulls them.
- **GitHub:** read, review and answer pull requests and issues, open or closed, with nothing checked out. See what GitHub Actions runs and has run, and for what failed its steps and the end of its log. All of it is listed in the panel to the left, and the one you choose is beside it. The files of a pull request stand as a tree beside its changes, and "Files" hides them.
- **Files:** all of the project, where the other button of the pointer, or the buttons over the list, make new files and folders, rename them, and move them to the Trash. Write `a/b.ts` to make the folder too.
- **Code:** definitions and references, search, and editing with many carets.
- **Problems:** the project's own type check, ESLint and Prettier, run on what changed.
- **Themes:** its own dark one, and the four of [Catppuccin](https://catppuccin.com): Latte, which is light, Frappé, Macchiato and Mocha. They colour everything, also the terminal.
- **Terminal, tabs and panes**, and previews of Markdown, SVG and pictures.

The tools and Git hooks of a project can run any code. So they are off in the branches of others that you switch to from GitHub, until you turn them on. A branch that you checked out in another way counts as your own.

## Keys

None is needed: all of it can be done with the pointer. `⌘P` finds files and actions, and shows their keys.

<details>
<summary>All keys</summary>

| | |
| --- | --- |
| `⌘P` | Files and actions. All actions are here, with their keys |
| `⌘F`, `⌘G` / `⇧⌘G` | Search on the page, next and previous hit |
| `⇧⌘F` | Search the project |
| `⇧⌘O` / `⌃G` | Go to a name in the file / to a line |
| `⌘E` | Switch worktree |
| `⌘J` | Terminal: open it, go to it, hide it |
| `⌘W` | Close the tab. It never closes the window; on a Mac `⇧⌘W` does |
| `⌘1` to `⌘6` | Files, changes, branches, pull requests and issues, commits, problems |
| `J` / `K`, `N` / `P` | Next and previous change, file |
| `J` / `K`, arrows, space | Roll a conversation, until you go to the box under it |
| `R` / `U` | Mark as read and go on / only what is new since then |
| `S` | Old and new side by side |
| `C` | Note on the line under the pointer |
| `←` / `→` | Roll long lines sideways in a review, as two fingers or `⇧` and the wheel do everywhere |
| `F12` / `⇧F12` | Definition / references. `F4` goes through them |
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
| `⌘,` | Settings: what is shown, which tabs stay open, the theme, fonts, sizes, weight and line height, and updates of the app |

</details>

## Work on it

```
cd app
blood test
blood build -o codeblood codeblood.main && ./codeblood .
```

`tools/install.sh` builds the app on your Mac and installs that. It needs Apple's command line tools, and before macOS 15 also `brew install llvm`, and fetches the right version of Blood by itself. `codeblood update` goes back to the latest version from GitHub.

GitHub builds and releases a new version when `RELEASE.md` on main gets one. Ask Claude for it, or press *Run workflow* for [Release](https://github.com/danielv14/codeblood/actions/workflows/release.yml).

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
