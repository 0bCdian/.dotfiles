# Rendered by omarchy-theme-set; installed by hooks/theme-set.d/vicinae.
[meta]
version = 1
name = "Omarchy"
description = "Follows the current Omarchy theme"
variant = "{{ theme_type }}"
inherits = "vicinae-{{ theme_type }}"

[colors.core]
background = "{{ background }}"
foreground = "{{ foreground }}"
secondary_background = "{{ mix background foreground 4% }}"
border = "{{ mix background foreground 18% }}"
accent = "{{ accent }}"
accent_foreground = "{{ background }}"

[colors.main_window]
border = "{{ mix background foreground 18% }}"

[colors.settings_window]
border = "{{ mix background foreground 18% }}"

[colors.accents]
blue = "{{ blue }}"
green = "{{ green }}"
magenta = "{{ magenta }}"
orange = "{{ orange }}"
purple = "{{ bright_magenta }}"
red = "{{ red }}"
yellow = "{{ yellow }}"
cyan = "{{ cyan }}"

[colors.text]
default = "{{ foreground }}"
muted = "{{ mix foreground background 34% }}"
danger = "{{ red }}"
success = "{{ green }}"
placeholder = "{{ mix background foreground 40% }}"
selection = { background = "{{ accent }}", foreground = "{{ background }}" }

[colors.text.links]
default = "{{ blue }}"
visited = "{{ magenta }}"

[colors.input]
border = "{{ mix background foreground 18% }}"
border_focus = "{{ accent }}"
border_error = "{{ red }}"

[colors.button.primary]
background = "{{ mix background foreground 10% }}"
foreground = "{{ foreground }}"
hover = { background = "{{ mix background foreground 18% }}" }
focus = { outline = "{{ accent }}" }

[colors.list.item.hover]
background = "{{ mix background foreground 6% }}"
foreground = "{{ foreground }}"
secondary_foreground = "{{ foreground }}"

[colors.list.item.selection]
background = "{{ mix background foreground 12% }}"
foreground = "{{ foreground }}"
secondary_background = "{{ mix background foreground 18% }}"
secondary_foreground = "{{ foreground }}"

[colors.grid.item]
background = "{{ mix background foreground 6% }}"
hover = { outline = "{{ foreground }}" }
selection = { outline = "{{ accent }}" }

[colors.scrollbars]
background = "{{ mix background foreground 25% }}"

[colors.loading]
bar = "{{ accent }}"
spinner = "{{ foreground }}"
