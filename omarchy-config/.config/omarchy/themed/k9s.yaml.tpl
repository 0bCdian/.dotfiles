k9s:
  body: { fgColor: "{{ foreground }}", bgColor: default, logoColor: "{{ accent }}" }
  prompt: { fgColor: "{{ foreground }}", bgColor: default, suggestColor: "{{ muted }}" }
  info: { fgColor: "{{ blue }}", sectionColor: "{{ foreground }}" }
  dialog:
    fgColor: "{{ foreground }}"
    bgColor: default
    buttonFgColor: "{{ foreground }}"
    buttonBgColor: "{{ selection }}"
    buttonFocusFgColor: "{{ background }}"
    buttonFocusBgColor: "{{ accent }}"
    labelFgColor: "{{ orange }}"
    fieldFgColor: "{{ foreground }}"
  frame:
    border: { fgColor: "{{ dark_foreground }}", focusColor: "{{ accent }}" }
    menu: { fgColor: "{{ foreground }}", keyColor: "{{ blue }}", numKeyColor: "{{ magenta }}" }
    crumbs: { fgColor: "{{ background }}", bgColor: "{{ light_foreground }}", activeColor: "{{ accent }}" }
    status:
      newColor: "{{ blue }}"
      modifyColor: "{{ magenta }}"
      addColor: "{{ green }}"
      errorColor: "{{ red }}"
      highlightColor: "{{ orange }}"
      killColor: "{{ muted }}"
      completedColor: "{{ muted }}"
    title: { fgColor: "{{ foreground }}", bgColor: default, highlightColor: "{{ accent }}", counterColor: "{{ magenta }}", filterColor: "{{ green }}" }
  views:
    charts: { bgColor: default, defaultDialColors: ["{{ green }}", "{{ red }}"], defaultChartColors: ["{{ green }}", "{{ red }}"] }
    table:
      fgColor: "{{ foreground }}"
      bgColor: default
      cursorFgColor: "{{ background }}"
      cursorBgColor: "{{ accent }}"
      header: { fgColor: "{{ yellow }}", bgColor: default, sorterColor: "{{ cyan }}" }
    xray: { fgColor: "{{ foreground }}", bgColor: default, cursorColor: "{{ selection }}", graphicColor: "{{ blue }}", showIcons: false }
    yaml: { keyColor: "{{ blue }}", colonColor: "{{ muted }}", valueColor: "{{ foreground }}" }
    logs:
      fgColor: "{{ foreground }}"
      bgColor: default
      indicator: { fgColor: "{{ foreground }}", bgColor: default, toggleOnColor: "{{ green }}", toggleOffColor: "{{ muted }}" }
