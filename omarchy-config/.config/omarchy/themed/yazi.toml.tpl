[mgr]
cwd = { fg = "{{ accent }}" }
find_keyword = { fg = "{{ green }}", italic = true }
find_position = { fg = "{{ orange }}", bg = "reset", italic = true }
marker_copied = { fg = "{{ green }}", bg = "{{ green }}" }
marker_cut = { fg = "{{ red }}", bg = "{{ red }}" }
marker_marked = { fg = "{{ cyan }}", bg = "{{ cyan }}" }
marker_selected = { fg = "{{ yellow }}", bg = "{{ yellow }}" }
count_copied = { fg = "{{ background }}", bg = "{{ green }}" }
count_cut = { fg = "{{ background }}", bg = "{{ red }}" }
count_selected = { fg = "{{ background }}", bg = "{{ yellow }}" }
border_style = { fg = "{{ dark_foreground }}" }

[tabs]
active = { fg = "{{ background }}", bg = "{{ accent }}", bold = true }
inactive = { fg = "{{ light_foreground }}", bg = "{{ lighter_background }}" }

[mode]
normal_main = { fg = "{{ background }}", bg = "{{ accent }}", bold = true }
normal_alt = { fg = "{{ light_foreground }}", bg = "{{ selection }}" }
select_main = { fg = "{{ background }}", bg = "{{ green }}", bold = true }
select_alt = { fg = "{{ light_foreground }}", bg = "{{ selection }}" }
unset_main = { fg = "{{ background }}", bg = "{{ magenta }}", bold = true }
unset_alt = { fg = "{{ light_foreground }}", bg = "{{ selection }}" }

[indicator]
parent = { fg = "{{ foreground }}", bg = "{{ selection }}" }
current = { fg = "{{ background }}", bg = "{{ accent }}" }

[status]
perm_sep = { fg = "{{ dark_foreground }}" }
perm_type = { fg = "{{ blue }}" }
perm_read = { fg = "{{ green }}" }
perm_write = { fg = "{{ red }}" }
perm_exec = { fg = "{{ cyan }}" }
progress_label = { fg = "{{ foreground }}", bold = true }
progress_normal = { fg = "{{ selection }}", bg = "{{ lighter_background }}" }
progress_error = { fg = "{{ red }}", bg = "{{ lighter_background }}" }

[which]
border = { fg = "{{ dark_foreground }}" }
mask = { bg = "{{ lighter_background }}" }
cand = { fg = "{{ blue }}" }
rest = { fg = "{{ muted }}" }
desc = { fg = "{{ orange }}" }
separator_style = { fg = "{{ dark_foreground }}" }

[confirm]
border = { fg = "{{ dark_foreground }}" }
title = { fg = "{{ accent }}" }

[spot]
border = { fg = "{{ dark_foreground }}" }
title = { fg = "{{ accent }}" }
tbl_col = { fg = "{{ blue }}" }
tbl_cell = { fg = "{{ background }}", bg = "{{ accent }}" }

[notify]
title_info = { fg = "{{ green }}" }
title_warn = { fg = "{{ yellow }}" }
title_error = { fg = "{{ red }}" }

[pick]
border = { fg = "{{ dark_foreground }}" }
active = { fg = "{{ orange }}", bold = true }

[input]
border = { fg = "{{ dark_foreground }}" }

[cmp]
border = { fg = "{{ dark_foreground }}" }
active = { fg = "{{ background }}", bg = "{{ accent }}" }

[tasks]
border = { fg = "{{ dark_foreground }}" }
hovered = { fg = "{{ accent }}", bold = true }

[help]
border = { fg = "{{ dark_foreground }}" }
chord = { fg = "{{ orange }}" }
hovered = { bg = "{{ selection }}", bold = true }

[filetype]
rules = [
  { mime = "**/image/*", fg = "{{ yellow }}" },
  { mime = "**/{audio,video}/*", fg = "{{ magenta }}" },
  { mime = "**/application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}", fg = "{{ orange }}" },
  { mime = "**/application/{pdf,doc,rtf}", fg = "{{ cyan }}" },
  { url = "*", is = "orphan", fg = "{{ red }}" },
  { url = "*", is = "exec", fg = "{{ green }}" },
  { url = "*/", fg = "{{ blue }}" },
  { url = "*", fg = "{{ foreground }}" },
]
