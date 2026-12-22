/* Rendered by omarchy-theme-set; zen/omarchy.cfg loads it in Zen, live.
   Sets the colors Zen derives the rest of its interface from. They need
   !important to beat the ones it writes inline for each workspace. */

/* Zen's own window only: the sheet reaches web pages too. */
@-moz-document url("chrome://browser/content/browser.xhtml") {
  :root {
    --zen-primary-color: {{ accent }} !important;
    --zen-branding-bg: {{ background }} !important;
    --zen-branding-bg-reverse: {{ foreground }} !important;
    --toolbox-textcolor: {{ foreground }} !important;
    /* The open address bar's text, otherwise the GTK theme's: black where that
       theme is light or missing. */
    --input-text-color: {{ foreground }} !important;
    --toolbar-field-text-color-focus: {{ foreground }} !important;
    --toolbar-color-scheme: {{ theme_type }} !important;
    --zen-themed-toolbar-bg-transparent: {{ background }} !important;
    --zen-browser-content-background: {{ background }} !important;
    --zen-dialog-background: {{ background }} !important;
    --zen-colors-tertiary: {{ background }} !important;
    --zen-colors-input-bg: {{ mix background foreground 8% }} !important;
    --zen-colors-border: {{ mix background foreground 18% }} !important;
    --zen-input-border-color: {{ mix background foreground 18% }} !important;
    --arrowpanel-background: {{ background }} !important;
    --arrowpanel-color: {{ foreground }} !important;
  }

  /* Zen goes by the workspace's color in some places and the system's in others. */
  :root,
  #browser,
  #navigator-toolbox,
  #urlbar,
  #zen-toast-container,
  panel,
  menupopup {
    color-scheme: {{ theme_type }} !important;
  }

  /* Menus, otherwise in the GTK theme's colors. */
  menupopup {
    --panel-background-color: {{ background }} !important;
    --panel-text-color: {{ foreground }} !important;
    --panel-border-color: {{ mix background foreground 18% }} !important;

    & :is(menu, menuitem) {
      color: {{ foreground }} !important;

      & .menu-accel {
        color: {{ muted }} !important;
      }

      &[_moz-menuactive] {
        background-color: {{ selection }} !important;

        & .menu-accel {
          color: {{ foreground }} !important;
        }
      }

      &[disabled],
      &[disabled] .menu-accel {
        color: {{ dark_foreground }} !important;
      }
    }
  }

  /* The sidebar's labels, otherwise in the GTK theme's color too. */
  zen-workspace,
  .zen-current-workspace-indicator-name,
  .tabbrowser-tab,
  #tabs-newtab-button,
  #vertical-tabs-newtab-button {
    --toolbox-textcolor: {{ foreground }} !important;
    color: {{ foreground }} !important;
  }

  .zen-tab-sublabel {
    opacity: 1 !important;
  }

  #urlbar-input::placeholder {
    color: {{ muted }} !important;
    opacity: 1 !important;
  }

  .zen-toast {
    background: {{ accent }} !important;
    color: {{ background }} !important;

    & .description {
      opacity: 1 !important;
    }
  }

  #zen-little-window-open-in-space {
    --zen-little-window-open-background: {{ mix background foreground 8% }} !important;
    --zen-little-window-open-color: {{ foreground }} !important;
    --zen-little-window-open-muted-color: {{ foreground }} !important;
    --zen-little-window-open-space-color: {{ foreground }} !important;
  }

  /* The workspace's gradient. */
  #zen-browser-background {
    --zen-main-browser-background: {{ background }} !important;
  }

  #zen-toolbar-background {
    --zen-main-browser-background-toolbar: {{ background }} !important;
  }

  #urlbar .urlbar-background {
    --zen-urlbar-background-base: {{ mix background foreground 4% }} !important;
    --zen-urlbar-background-transparent: {{ mix background foreground 4% }} !important;
  }

  /* The highlighted suggestion. */
  #urlbar .urlbarView-row[selected] {
    --zen-selected-bg: {{ accent }} !important;
    --zen-selected-color: {{ accent }} !important;
    --zen-urlbar-selected-favicon-background: {{ background }} !important;

    & *,
    & .urlbarView-title-separator::before {
      color: {{ background }} !important;
    }

    & .urlbarView-shortcutContent {
      color: {{ accent }} !important;
    }
  }
}
