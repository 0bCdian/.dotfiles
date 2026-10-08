# Re-vendor omarchy-shell onto quattro 50d687a1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move the vendored omarchy-shell in `~/.dotfiles` from upstream quattro `30f7a060` (2026-08-16) to `50d687a1` (2026-10-08, 722 commits) and keep every fork keeper working.

**Architecture:** Re-vendor, not merge. Build a pristine trimmed copy of upstream. Replay the mechanical AppText sweep with a script. Then three-way merge only the 10 files that carry real fork patches with `git merge-file --diff3`. Everything happens on branch `chore/revendor-quattro-50d687a1` in worktree `~/.dotfiles-revendor`. Live `~/.dotfiles` (main, stowed) is untouched until Task 7.

**Tech Stack:** Quickshell/QML (quickshell-git 0.3.1, Qt 6.11.2), Hyprland Lua config, bash, GNU stow, git.

**Spec:** No separate spec. The basis is the analysis done this session. The fork tree is byte-identical to `30f7a060` except for 49 files. Replaying the AppText sweep on the baseline reproduces 37 of them exactly. That leaves 10 semantic files (plus 2 that differ only by a redundant `renderType` line).

## Global Constraints

- Paths (every task uses these exact names):
  - `S=/tmp/claude-1000/-home-obsy/8c4de91a-3ea6-40a6-8212-63d31d31fb89/scratchpad`
  - `$S/base` = pristine trimmed `30f7a060` (already built)
  - `$S/swept` = `$S/base` with the AppText sweep (already built)
  - `$S/new` = pristine trimmed `50d687a1` (Task 1)
  - `$S/new-swept` = `$S/new` with the AppText sweep (Task 1)
  - `FORK=~/.dotfiles/omarchy-shell/.local/share/omarchy-shell` (current fork, read-only; never edit `~/.dotfiles` before Task 7)
  - `WT=~/.dotfiles-revendor`, `V=$WT/omarchy-shell/.local/share/omarchy-shell`
- Upstream checkout: `~/omarchy` is already fast-forwarded to `50d687a1`.
- Vendor trim rules: copy `version shell bin themes` whole, plus `config/omarchy` and `default/{omarchy,themed,fonts,hypr}`. Then delete `themes/*/backgrounds`.
- Subagents **do not commit**. They edit only the files their task names and report back. The controller commits per task.
- Do not edit upstream files except the keeper files named in a task.
- Do not install packages. `owe`, `owe-lockfeed`, `omasnap`, `hype` and `monologue` are not in the configured repos. The shell must degrade without them.

## Review Focus

1. **Rich-text injection through AppText.** Upstream now requires `textFormat` on every `Text` (notification HTML hardening). Its scanner `test/shell.d/qml-text-format-scan.py` only recognises the name `Text`, so it skips `AppText`. Task 6 checks a de-swept copy so the guard still bites.
2. **The third-party plugin facade silently starves `obsy.notification-center`.** Commit `1702cf0b` scopes third-party plugins to their own service. The bell would render but show 0 unread forever with no error. Task 4 handles this.
3. **New layer surfaces fall through to the blanket blur/xray rule** in `hypr/.config/hypr/hyprland/rules.lua`. Task 5 handles this.
4. **Missing OWE/omasnap.** Video wallpaper, lock feed and screenshots must fall back cleanly. Task 7 checks the journal for errors from missing binaries.
5. **Weather hero row re-collides** with the stats after the AppText sweep plus upstream's Panel.qml changes. Task 7 checks this visually.

---

### Task 1: Pristine re-vendor + AppText sweep (haiku)

**Files:** Replace the whole tree `$V` (vendored dir only).

- [ ] **Step 1: Build pristine trimmed upstream**
```bash
S=/tmp/claude-1000/-home-obsy/8c4de91a-3ea6-40a6-8212-63d31d31fb89/scratchpad
rm -rf $S/new && mkdir $S/new
git -C ~/omarchy archive 50d687a1 version shell bin themes config/omarchy default/omarchy default/themed default/fonts default/hypr | tar -x -C $S/new
find $S/new/themes -maxdepth 2 -type d -name backgrounds -exec rm -rf {} +
```
- [ ] **Step 2: Replay the sweep**
```bash
FORK=~/.dotfiles/omarchy-shell/.local/share/omarchy-shell
rm -rf $S/new-swept && cp -r $S/new $S/new-swept && cd $S/new-swept
cp $FORK/shell/Ui/AppText.qml shell/Ui/
grep -qx 'AppText 1.0 AppText.qml' shell/Ui/qmldir || echo 'AppText 1.0 AppText.qml' >> shell/Ui/qmldir
find shell -name '*.qml' ! -name AppText.qml -print0 | xargs -0 sed -i -E 's/(^|[^A-Za-z0-9_.])Text \{/\1AppText {/g'
for f in $(grep -rl 'AppText {' shell --include='*.qml' | grep -v '^shell/Ui/'); do grep -q 'import qs.Ui' $f || sed -i '0,/^import /s//import qs.Ui\nimport /' $f; done
```
- [ ] **Step 3: Verify the sweep is purely mechanical.** Both counts must be equal, and the second command must print nothing:
```bash
cd $S; grep -ro 'textFormat:' new/shell | wc -l; grep -ro 'textFormat:' new-swept/shell | wc -l
diff -r new new-swept | grep '^[<>]' | grep -vE 'AppText \{|Text \{|import qs.Ui' 
```
- [ ] **Step 4: Install into the worktree**
```bash
V=~/.dotfiles-revendor/omarchy-shell/.local/share/omarchy-shell
rsync -a --delete $S/new-swept/ $V/
```
- [ ] **Step 5: Report** the output of `git -C ~/.dotfiles-revendor diff --stat HEAD | tail -1`. Controller commits: `chore(omarchy-shell): re-vendor onto quattro 50d687a1 (pristine + AppText sweep)`.

### Task 2: Merge the small keepers (sonnet)

**Files (modify in `$V`):** `bin/omarchy-capture-region`, `bin/omarchy-theme-set-gnome`, `bin/omarchy-toggle-idle`, `default/themed/shell.toml.tpl`, `shell/plugins/background/Background.qml`, `shell/plugins/panels/weather/Panel.qml`, `shell/plugins/notifications/Service.qml`, `shell/plugins/notifications/components/NotificationCard.qml`.

Keeper intents. Preserve these behaviours, not the old lines verbatim:
- `omarchy-toggle-idle`: hold a `systemd-inhibit` lock for hypridle.
- `omarchy-capture-region`, `omarchy-theme-set-gnome`: fork-local behaviour. Read `diff $S/base/<f> $FORK/<f>` to learn it.
- `shell.toml.tpl`: borderless controls, opaque cards, no scrim.
- `Background.qml`: double-click on the background does nothing.
- `weather/Panel.qml`: the hero row flows after `heroLeft`, and the panel width is 540 (upstream 480).
- `notifications/Service.qml`: popups are gated to the focused monitor via `Hyprland.focusedMonitor`.
- `NotificationCard.qml`: theme font, non-bold summary, close glyph at `Style.space(8)`.

- [ ] **Step 1: For each file, read the fork delta first.** Use `diff -u $S/swept/<f> $FORK/<f>` for QML, or `diff -u $S/base/<f> $FORK/<f>` for bin/tpl. Then read the upstream delta, `diff -u $S/swept/<f> $S/new-swept/<f>` (QML) or `$S/base` → `$S/new` (bin/tpl). **If upstream already delivers the keeper's intent, take upstream and say so.**
- [ ] **Step 2: Three-way merge.** QML uses swept inputs. bin/tpl use unswept inputs:
```bash
git merge-file -p --diff3 $V/<f> $S/swept/<f> $FORK/<f> > /tmp/m && cp /tmp/m $V/<f>   # QML
git merge-file -p --diff3 $V/<f> $S/base/<f>  $FORK/<f> > /tmp/m && cp /tmp/m $V/<f>   # bin/tpl
```
Resolve every `<<<<<<<` by hand so the result keeps upstream's new behaviour plus the keeper intent. In upstream's new code, any newly added `Text {` must already be `AppText {` (the sweep did this), and every `textFormat:` upstream added must survive.
- [ ] **Step 3: Verify.** `grep -c '<<<<<<<\|>>>>>>>' $V/<f>` gives 0 for every file. `bash -n` passes for each bin. `qmlformat $V/<f> >/dev/null` exits 0 for each QML file, unless `qmlformat $S/new/<f>` also fails on pristine upstream (note it). `grep -c textFormat` per QML file is ≥ the count in `$S/new/<f>`.
- [ ] **Step 4: Report**, per file: merged cleanly, conflicts resolved (how), or dropped because upstream covers it. Include the conflict details.

### Task 3: Merge the lock three-island layout keeper (sonnet)

**Files (modify in `$V`):** `shell/plugins/lock/LockView.qml`, `shell/plugins/lock/Service.qml`.

Keeper intent: the lock screen uses a **three-island layout** (fork delta ~120 lines in LockView, 2 in Service). Upstream added fingerprint enrollment/recovery (`FingerprintModel.js`), a lock feed (`LockFeedSurface.qml`, `poster.sh`), keeping the wallpaper decoded, and dropping key auto-repeat in the password field. All of those must survive.

- [ ] **Step 1:** Read `diff -u $S/swept/<f> $FORK/<f>` (fork intent) and `diff -u $S/swept/<f> $S/new-swept/<f>` (upstream change) for both files.
- [ ] **Step 2:** `git merge-file -p --diff3 $V/<f> $S/swept/<f> $FORK/<f> > /tmp/m && cp /tmp/m $V/<f>`. Resolve conflicts. Place upstream's new fingerprint and lock-feed UI inside the appropriate island instead of dropping it.
- [ ] **Step 3: Verify** as in Task 2 Step 3 (no markers, qmlformat result matches pristine, textFormat count ≥ pristine). Every id and property upstream's `Service.qml`/`FingerprintModel.js` references from LockView must still exist: `grep -oE 'lockView\.[A-Za-z_]+|view\.[A-Za-z_]+' $V/shell/plugins/lock/*.qml $V/shell/plugins/lock/*.js | sort -u`, then check each one.
- [ ] **Step 4: Report** the resolution of each conflict hunk.

### Task 4: Keep obsy.notification-center working under plugin facades (sonnet)

**Files:** `$WT/omarchy-config/.config/omarchy/plugins/notification-center/{Panel.qml,manifest.json,README.md}`. Vendored files only if Step 3 chooses option B.

Background: this third-party plugin reads `service.popupModel` and history JSON at `~/.local/state/omarchy/notifications/history/*.json`. Upstream `1702cf0b`, `094c9130` and `3292c19f` restrict third-party plugins to scoped facades (`$V/shell/services/Plugin*Api.qml`, `$V/shell/Ui/PluginBarApi.qml`, and `docs/omarchy-shell.md` in `~/omarchy`). Upstream also changed notification Service and NotificationLogic (collapsing identical toasts, argv click actions).

- [ ] **Step 1:** Write down every host object/property `Panel.qml` touches.
- [ ] **Step 2:** For each one, find out from the facade code what a third-party bar widget receives at `50d687a1`, and whether that property is still reachable. Also check that the history JSON path and format are unchanged in `$V/shell/plugins/notifications/`.
- [ ] **Step 3:** Fix with the smallest change that works, in this order of preference:
  - **A.** Use whatever the facade legitimately exposes, or IPC (`omarchy-shell notifications <method>` / the `IpcHandler` targets in `$V/shell/plugins/notifications/Service.qml`), keeping the plugin in `omarchy-config`.
  - **B.** Only if A is impossible, report back **without editing**. Moving it into the vendored tree as a new keeper is the controller's call.
- [ ] **Step 4: Verify** that `qmlformat Panel.qml` exits 0 and that `python3 -m json.tool manifest.json` passes. Report what changed and why.

### Task 5: Hyprland layer rules + shell.json widget ids (haiku)

**Files:** `$WT/hypr/.config/hypr/hyprland/rules.lua`, `$WT/omarchy-config/.config/omarchy/shell.json`.

- [ ] **Step 1: Namespaces, both directions**
```bash
grep -rhoE 'namespace:\s*"[^"]+"' $V/shell --include='*.qml' | grep -oE '"[^"]+"' | tr -d '"' | sort -u > /tmp/ns-shell
grep -oE 'namespace = "[^"]+"' $WT/hypr/.config/hypr/hyprland/rules.lua | cut -d'"' -f2 | sort -u > /tmp/ns-rules
```
Each rule is a Lua pattern or regex. A shell namespace counts as covered if any rule pattern matches it, not only exact strings. For each shell namespace that no rule covers, add an `hl.layer_rule` next to the existing omarchy block, copying the style of its nearest sibling (no blur, no xray). For each rule pattern that matches no shell namespace and isn't a non-omarchy app (vicinae, gtk4-layer-shell, sideleft/right), delete it.
- [ ] **Step 2:** `luac -p $WT/hypr/.config/hypr/hyprland/rules.lua` passes.
- [ ] **Step 3: Widget ids.** Every `"id"` in `shell.json` must resolve to `"id"` in some `$V/shell/plugins/**/manifest.json` or `$WT/omarchy-config/.config/omarchy/plugins/*/manifest.json`. Report any that don't. **Do not add `omarchy.elsewhen` to the bar.** It is opt-in.
- [ ] **Step 4: Report** the rules added and removed, plus any unresolved ids.

### Task 6: Static verification of the whole tree (controller)

- [ ] **Step 1: Only the expected files differ from pristine-swept.** `diff -rq $S/new-swept $V` must list exactly the keeper files merged in Tasks 2–3, minus any dropped ones.
- [ ] **Step 2: qmlformat failure set equals pristine.**
```bash
cd $S/new && for f in $(find shell -name '*.qml'); do qmlformat $f >/dev/null 2>&1 || echo $f; done | sort > /tmp/qf-new
cd $V && for f in $(find shell -name '*.qml'); do qmlformat $f >/dev/null 2>&1 || echo $f; done | sort > /tmp/qf-fork
diff /tmp/qf-new /tmp/qf-fork   # expect empty
```
- [ ] **Step 3: textFormat scanner on a de-swept copy.** The upstream scanner only sees `Text`:
```bash
rm -rf $S/desweep && cp -r $V $S/desweep && find $S/desweep/shell -name '*.qml' ! -name AppText.qml -print0 | xargs -0 sed -i -E 's/(^|[^A-Za-z0-9_.])AppText \{/\1Text {/g'
cd ~/omarchy && python3 -I test/shell.d/qml-text-format-scan.py --help 2>&1 | head   # learn its CLI, then run it on $S/desweep/shell and on $S/new/shell; findings must match
```
- [ ] **Step 4:** Commit Tasks 2–5 as separate commits, with messages naming the keepers.

### Task 7: Live cutover + visual check (controller)

- [ ] **Step 1:** `git -C ~/.dotfiles merge --ff-only chore/revendor-quattro-50d687a1`. Main's dirty files are untouched by the branch.
- [ ] **Step 2:** `cd ~/.dotfiles && stow -R omarchy-shell omarchy-config hypr`. Then `hyprctl reload`. Then `export OMARCHY_PATH=~/.local/share/omarchy-shell PATH=$OMARCHY_PATH/bin:$PATH; omarchy-restart-shell`.
- [ ] **Step 3:** `journalctl --user --since -2min | grep -iE 'quickshell|omarchy|qml' | grep -vi 'IpcHandler'`. There should be no new errors. Warnings about owe or omasnap being absent are acceptable only if they come from the fallback paths.
- [ ] **Step 4: Screenshots** with `grim -o DP-1`:
  - the bar
  - the weather panel (`omarchy-shell shell toggle omarchy.weather`), checking that the hero row doesn't overlap the stats
  - a notification (`notify-send test body`), confirming it appears on the focused monitor only, with the card styling
  - the notification-center bell, which should count it
- [ ] **Step 5: Rollback** if broken: `git -C ~/.dotfiles reset --hard <pre-merge main sha>` is **not** allowed while main is dirty. Use `git -C ~/.dotfiles revert --no-edit <range>` and restart the shell.
- [ ] **Step 6:** Update memory `dotfiles-omarchy-shell-fork.md` with the new baseline `50d687a1`, keeper changes and notification-center outcome. Remove the worktree.
