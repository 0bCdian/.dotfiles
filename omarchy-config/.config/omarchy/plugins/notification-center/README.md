# obsy.notification-center

Bar bell with an unread count, a recent-notification list, and a DND toggle.

## Why this exists

Omarchy's own notification bar widget was removed from core in `fc4caf3c` and
republished as [`omacom.notification-center`](https://github.com/omacom-io/omarchy-notification-center-plugin).
That plugin has not been updated since it was extracted on 2026-07-25, and it
binds to `service.pendingModel` / `service.pastModel`, which `ab57ad65`
(2026-08-12) deleted when notification history moved to the last ten entries on
disk. Installing it against quattro gives a bell whose list never populates.

Since upstream `1702cf0b` (2026-09-01) an installed third-party bar widget gets
a capability-scoped `bar.shell` facade instead of the host. For a `bar-widget`
`firstPartyServiceFor("omarchy.notifications")` returns `null` (only full-bar
`bar` plugins get the narrow proxy, and that proxy has no `popupModel`), so the
bell would render and sit at zero forever. This plugin therefore uses no host
object at all and talks to the service from outside:

| what | where |
|------|-------|
| unread (still on screen) | `~/.local/state/omarchy/notifications/live.json`, array |
| recent history | `~/.local/state/omarchy/notifications/history.json`, array, newest first |
| DND | `omarchy-shell notifications isDnd` / `toggleDnd` |
| dismiss / clear | `omarchy-shell notifications dismiss <summary>` / `dismissAll`; history has no clear call, so archived rows are hidden until the shell restarts |

State is polled (500 ms while the panel is open, 1.5 s otherwise) because the
service emits nothing an outside plugin can subscribe to.

Live rows win the dedupe against their archived copies: a toast still on screen
is already archived too, and the live copy is the one the service can still act
on.

## Behaviour

- **Left click** the bell — open the list. **Right click** — toggle DND.
- The count is notifications *still on screen*. Once a toast expires it stops
  counting but stays in the list, because that is the only "unread" the
  rewritten service still models.
- Clicking a row runs the command its sender attached (`omarchy-notification-send
  --exec`), also from history: screenshots open in tensaku this way. A row without
  one is dismissed instead. Right click always dismisses. A live toast is dismissed
  by summary substring, so a same-titled sibling toast goes with it.

## Settings

`limit` (default 10) — how many recent notifications to list. The service keeps
up to 100 closed notifications for 24 hours.

## Deploying

Stowed with the rest of `omarchy-config`. Because `~/.config/omarchy/plugins`
is a real directory the shell creates at startup, stow folds a symlink for this
folder inside it rather than linking the whole `plugins` dir.

`omarchy-plugin-validate` rejects any plugin folder that is a symlink, so it
will refuse this one. The shell's own loader is fine with it — its scan globs
`*/` and tests `-f "$sub/manifest.json"`, both of which follow symlinks. The
validator's rule guards against symlink escapes in plugins cloned from the
internet, which does not apply to a plugin tracked in this repo.
