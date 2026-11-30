# Night City 2077 — fish
if status is-interactive
    # greeting: short RD-OS banner
    function fish_greeting
        set_color -b fcee0a 08080c --bold; echo -n " RD-OS // "(whoami)"@"(hostname)" "; set_color normal
        set_color 964844; echo "  "(date "+%Y.%m.%d %H:%M")"  ::  uptime "(uptime -p | string replace 'up ' '')
        set_color normal
    end

    # colors (syntax highlighting while typing)
    set -g fish_color_command 5ef6ff --bold
    set -g fish_color_param ff6056
    set -g fish_color_quote fcee0a
    set -g fish_color_redirection c83cff
    set -g fish_color_operator fcee0a
    set -g fish_color_end fcee0a
    set -g fish_color_error ff003c --underline
    set -g fish_color_comment 964844
    set -g fish_color_autosuggestion 5a4048
    set -g fish_color_valid_path --underline
    set -g fish_color_search_match --background=3a2a30
    set -g fish_color_selection --background=5ef6ff 08080c
    set -g fish_pager_color_prefix fcee0a --bold
    set -g fish_pager_color_completion ff6056
    set -g fish_pager_color_description 964844
    set -g fish_pager_color_selected_background --background=1a1620

    # tools (each only if installed)
    type -q starship; and starship init fish | source
    type -q zoxide;   and zoxide init fish | source
    type -q fzf;      and fzf --fish | source
    set -gx FZF_DEFAULT_OPTS "--color=bg:#08080c,bg+:#1a1620,fg:#ff6056,fg+:#5ef6ff,hl:#fcee0a,hl+:#fcee0a,prompt:#fcee0a,pointer:#5ef6ff,marker:#ff003c,info:#964844,border:#ff003c,header:#5ef6ff --border=sharp --prompt='> ' --pointer='▌'"

    if type -q eza
        alias ls  "eza --icons --group-directories-first"
        alias ll  "eza -l --icons --git --group-directories-first"
        alias la  "eza -la --icons --git --group-directories-first"
        alias tree "eza --tree --icons"
    end
    # bat is called "batcat" on Debian/Ubuntu
    if type -q bat
        alias cat "bat --paging=never --theme=ansi"
    else if type -q batcat
        alias cat "batcat --paging=never --theme=ansi"
        alias bat "batcat --theme=ansi"
    end
    # system update shortcut for whichever package manager exists
    if type -q apt
        alias update "sudo apt update; and sudo apt upgrade"
    else if type -q pacman
        alias update "sudo pacman -Syu"
    else if type -q dnf
        alias update "sudo dnf upgrade"
    end
end
