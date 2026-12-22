# function fish_prompt -d "Write out the prompt"
#     # This shows up as USER@HOST /home/user/ >, with the directory colored
#     # $USER and $hostname are set by fish, so you can just use them
#     # instead of using `whoami` and `hostname`
#     printf '%s@%s %s%s%s > ' $USER $hostname \
#         (set_color $fish_color_cwd) (prompt_pwd) (set_color normal)
# end

if status is-interactive # Commands to run in interactive sessions can go here

    # No greeting
    set fish_greeting

    # Use starship
    # starship init fish | source

    # Aliases
    alias pamcan pacman
    alias duf 'duf --theme ansi'
    alias ls 'eza --icons'
    alias clear "printf '\033[2J\033[3J\033[1;1H'"

end

fish_add_path /home/obsy/.spicetify

if status is-interactive
    atuin init fish | source
end
