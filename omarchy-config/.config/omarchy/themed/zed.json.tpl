{
  "$schema": "https://zed.dev/schema/themes/v0.2.0.json",
  "name": "Omarchy",
  "author": "Omarchy",
  "themes": [
    {
      "name": "Omarchy",
      "appearance": "{{ mode }}",
      "style": {
        "border": "{{ selection }}ff",
        "border.variant": "{{ lighter_background }}ff",
        "border.focused": "{{ accent }}ff",
        "border.selected": "{{ accent }}ff",
        "border.transparent": "#00000000",
        "border.disabled": "{{ lighter_background }}ff",
        "elevated_surface.background": "{{ lighter_background }}ff",
        "surface.background": "{{ dark_background }}ff",
        "background": "{{ dark_background }}ff",
        "element.background": "{{ lighter_background }}ff",
        "element.hover": "{{ selection }}ff",
        "element.active": "{{ selection }}ff",
        "element.selected": "{{ selection }}ff",
        "element.disabled": "{{ lighter_background }}ff",
        "drop_target.background": "{{ accent }}40",
        "ghost_element.background": "#00000000",
        "ghost_element.hover": "{{ lighter_background }}ff",
        "ghost_element.active": "{{ selection }}ff",
        "ghost_element.selected": "{{ selection }}ff",
        "ghost_element.disabled": "#00000000",
        "text": "{{ foreground }}ff",
        "text.muted": "{{ light_foreground }}ff",
        "text.placeholder": "{{ muted }}ff",
        "text.disabled": "{{ dark_foreground }}ff",
        "text.accent": "{{ accent }}ff",
        "icon": "{{ foreground }}ff",
        "icon.muted": "{{ light_foreground }}ff",
        "icon.disabled": "{{ dark_foreground }}ff",
        "icon.placeholder": "{{ muted }}ff",
        "icon.accent": "{{ accent }}ff",
        "status_bar.background": "{{ dark_background }}ff",
        "title_bar.background": "{{ dark_background }}ff",
        "title_bar.inactive_background": "{{ dark_background }}ff",
        "toolbar.background": "{{ background }}ff",
        "tab_bar.background": "{{ dark_background }}ff",
        "tab.inactive_background": "{{ dark_background }}ff",
        "tab.active_background": "{{ background }}ff",
        "search.match_background": "{{ yellow }}50",
        "search.active_match_background": "{{ orange }}80",
        "panel.background": "{{ dark_background }}ff",
        "panel.focused_border": null,
        "pane.focused_border": null,
        "scrollbar.thumb.background": "{{ muted }}50",
        "scrollbar.thumb.hover_background": "{{ muted }}90",
        "scrollbar.thumb.border": "#00000000",
        "scrollbar.track.background": "#00000000",
        "scrollbar.track.border": "#00000000",
        "editor.foreground": "{{ foreground }}ff",
        "editor.background": "{{ background }}ff",
        "editor.gutter.background": "{{ background }}ff",
        "editor.subheader.background": "{{ lighter_background }}ff",
        "editor.active_line.background": "{{ lighter_background }}ff",
        "editor.highlighted_line.background": "{{ selection }}ff",
        "editor.line_number": "{{ muted }}ff",
        "editor.active_line_number": "{{ foreground }}ff",
        "editor.hover_line_number": "{{ light_foreground }}ff",
        "editor.invisible": "{{ selection }}ff",
        "editor.wrap_guide": "{{ lighter_background }}ff",
        "editor.active_wrap_guide": "{{ selection }}ff",
        "editor.document_highlight.read_background": "{{ selection }}a0",
        "editor.document_highlight.write_background": "{{ selection }}a0",
        "link_text.hover": "{{ accent }}ff",
        "terminal.background": "{{ background }}ff",
        "terminal.foreground": "{{ foreground }}ff",
        "terminal.bright_foreground": "{{ bright_foreground }}ff",
        "terminal.dim_foreground": "{{ muted }}ff",
        "terminal.ansi.black": "{{ background }}ff",
        "terminal.ansi.bright_black": "{{ muted }}ff",
        "terminal.ansi.dim_black": "{{ background }}b0",
        "terminal.ansi.white": "{{ foreground }}ff",
        "terminal.ansi.bright_white": "{{ bright_foreground }}ff",
        "terminal.ansi.dim_white": "{{ foreground }}b0",
        "terminal.ansi.red": "{{ red }}ff",
        "terminal.ansi.bright_red": "{{ bright_red }}ff",
        "terminal.ansi.dim_red": "{{ red }}b0",
        "terminal.ansi.green": "{{ green }}ff",
        "terminal.ansi.bright_green": "{{ bright_green }}ff",
        "terminal.ansi.dim_green": "{{ green }}b0",
        "terminal.ansi.yellow": "{{ yellow }}ff",
        "terminal.ansi.bright_yellow": "{{ bright_yellow }}ff",
        "terminal.ansi.dim_yellow": "{{ yellow }}b0",
        "terminal.ansi.blue": "{{ blue }}ff",
        "terminal.ansi.bright_blue": "{{ bright_blue }}ff",
        "terminal.ansi.dim_blue": "{{ blue }}b0",
        "terminal.ansi.magenta": "{{ magenta }}ff",
        "terminal.ansi.bright_magenta": "{{ bright_magenta }}ff",
        "terminal.ansi.dim_magenta": "{{ magenta }}b0",
        "terminal.ansi.cyan": "{{ cyan }}ff",
        "terminal.ansi.bright_cyan": "{{ bright_cyan }}ff",
        "terminal.ansi.dim_cyan": "{{ cyan }}b0",
        "conflict": "{{ orange }}ff",
        "conflict.background": "{{ lighter_background }}ff",
        "conflict.border": "{{ mix background orange 35% }}ff",
        "created": "{{ green }}ff",
        "created.background": "{{ lighter_background }}ff",
        "created.border": "{{ mix background green 35% }}ff",
        "deleted": "{{ red }}ff",
        "deleted.background": "{{ lighter_background }}ff",
        "deleted.border": "{{ mix background red 35% }}ff",
        "error": "{{ red }}ff",
        "error.background": "{{ lighter_background }}ff",
        "error.border": "{{ mix background red 35% }}ff",
        "hidden": "{{ muted }}ff",
        "hidden.background": "{{ lighter_background }}ff",
        "hidden.border": "{{ mix background dark_foreground 35% }}ff",
        "hint": "{{ cyan }}ff",
        "hint.background": "{{ lighter_background }}ff",
        "hint.border": "{{ mix background cyan 35% }}ff",
        "ignored": "{{ muted }}ff",
        "ignored.background": "{{ lighter_background }}ff",
        "ignored.border": "{{ mix background dark_foreground 35% }}ff",
        "info": "{{ blue }}ff",
        "info.background": "{{ lighter_background }}ff",
        "info.border": "{{ mix background blue 35% }}ff",
        "modified": "{{ blue }}ff",
        "modified.background": "{{ lighter_background }}ff",
        "modified.border": "{{ mix background blue 35% }}ff",
        "predictive": "{{ muted }}ff",
        "predictive.background": "{{ lighter_background }}ff",
        "predictive.border": "{{ mix background muted 35% }}ff",
        "renamed": "{{ magenta }}ff",
        "renamed.background": "{{ lighter_background }}ff",
        "renamed.border": "{{ mix background magenta 35% }}ff",
        "success": "{{ green }}ff",
        "success.background": "{{ lighter_background }}ff",
        "success.border": "{{ mix background green 35% }}ff",
        "unreachable": "{{ muted }}ff",
        "unreachable.background": "{{ lighter_background }}ff",
        "unreachable.border": "{{ mix background muted 35% }}ff",
        "warning": "{{ yellow }}ff",
        "warning.background": "{{ lighter_background }}ff",
        "warning.border": "{{ mix background yellow 35% }}ff",
        "version_control.added": "{{ green }}ff",
        "version_control.modified": "{{ blue }}ff",
        "version_control.deleted": "{{ red }}ff",
        "version_control.word_added": "{{ green }}40",
        "version_control.word_deleted": "{{ red }}40",
        "version_control.conflict_marker.ours": "{{ green }}20",
        "version_control.conflict_marker.theirs": "{{ blue }}20",
        "players": [
          {
            "cursor": "{{ accent }}ff",
            "background": "{{ accent }}ff",
            "selection": "{{ selection }}ff"
          },
          {
            "cursor": "{{ magenta }}ff",
            "background": "{{ magenta }}ff",
            "selection": "{{ magenta }}3d"
          },
          {
            "cursor": "{{ orange }}ff",
            "background": "{{ orange }}ff",
            "selection": "{{ orange }}3d"
          },
          {
            "cursor": "{{ blue }}ff",
            "background": "{{ blue }}ff",
            "selection": "{{ blue }}3d"
          },
          {
            "cursor": "{{ cyan }}ff",
            "background": "{{ cyan }}ff",
            "selection": "{{ cyan }}3d"
          },
          {
            "cursor": "{{ red }}ff",
            "background": "{{ red }}ff",
            "selection": "{{ red }}3d"
          },
          {
            "cursor": "{{ yellow }}ff",
            "background": "{{ yellow }}ff",
            "selection": "{{ yellow }}3d"
          },
          {
            "cursor": "{{ green }}ff",
            "background": "{{ green }}ff",
            "selection": "{{ green }}3d"
          }
        ],
        "syntax": {
          "keyword": {
            "color": "{{ red }}ff"
          },
          "diff.minus": {
            "color": "{{ red }}ff"
          },
          "title": {
            "color": "{{ red }}ff",
            "font_weight": 700
          },
          "operator": {
            "color": "{{ orange }}ff"
          },
          "tag": {
            "color": "{{ orange }}ff"
          },
          "label": {
            "color": "{{ orange }}ff"
          },
          "punctuation.list_marker": {
            "color": "{{ orange }}ff"
          },
          "type": {
            "color": "{{ yellow }}ff"
          },
          "enum": {
            "color": "{{ yellow }}ff"
          },
          "string.escape": {
            "color": "{{ yellow }}ff"
          },
          "function": {
            "color": "{{ green }}ff"
          },
          "constructor": {
            "color": "{{ green }}ff"
          },
          "variant": {
            "color": "{{ green }}ff"
          },
          "diff.plus": {
            "color": "{{ green }}ff"
          },
          "string.regex": {
            "color": "{{ green }}ff"
          },
          "string": {
            "color": "{{ cyan }}ff"
          },
          "text.literal": {
            "color": "{{ cyan }}ff"
          },
          "string.special": {
            "color": "{{ cyan }}ff"
          },
          "string.special.symbol": {
            "color": "{{ cyan }}ff"
          },
          "property": {
            "color": "{{ blue }}ff"
          },
          "attribute": {
            "color": "{{ blue }}ff"
          },
          "selector": {
            "color": "{{ blue }}ff"
          },
          "link_text": {
            "color": "{{ blue }}ff"
          },
          "variable.member": {
            "color": "{{ blue }}ff"
          },
          "number": {
            "color": "{{ magenta }}ff"
          },
          "boolean": {
            "color": "{{ magenta }}ff"
          },
          "constant": {
            "color": "{{ magenta }}ff"
          },
          "variable.special": {
            "color": "{{ magenta }}ff"
          },
          "preproc": {
            "color": "{{ magenta }}ff"
          },
          "namespace": {
            "color": "{{ magenta }}ff"
          },
          "selector.pseudo": {
            "color": "{{ magenta }}ff"
          },
          "variable": {
            "color": "{{ foreground }}ff"
          },
          "variable.parameter": {
            "color": "{{ foreground }}ff"
          },
          "primary": {
            "color": "{{ foreground }}ff"
          },
          "embedded": {
            "color": "{{ foreground }}ff"
          },
          "emphasis": {
            "color": "{{ foreground }}ff",
            "font_style": "italic"
          },
          "emphasis.strong": {
            "color": "{{ foreground }}ff",
            "font_weight": 700
          },
          "punctuation": {
            "color": "{{ light_foreground }}ff"
          },
          "punctuation.bracket": {
            "color": "{{ light_foreground }}ff"
          },
          "punctuation.delimiter": {
            "color": "{{ light_foreground }}ff"
          },
          "punctuation.special": {
            "color": "{{ light_foreground }}ff"
          },
          "punctuation.markup": {
            "color": "{{ light_foreground }}ff"
          },
          "comment": {
            "color": "{{ muted }}ff",
            "font_style": "italic"
          },
          "comment.doc": {
            "color": "{{ muted }}ff",
            "font_style": "italic"
          },
          "hint": {
            "color": "{{ muted }}ff"
          },
          "predictive": {
            "color": "{{ muted }}ff"
          },
          "link_uri": {
            "color": "{{ cyan }}ff"
          }
        }
      }
    }
  ]
}