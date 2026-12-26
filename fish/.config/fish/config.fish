set -gx EDITOR /usr/bin/nvim
set -gx AW_SYNC_DIR "/mnt/Magenta Cloud/.aw-sync"

# Commands to run in interactive sessions can go here
if status is-interactive
    # Path
	fish_add_path "/opt/nvim-linux-x86_64/bin"
	fish_add_path "/home/niko/.radicle/bin"

    # No greeting
    set fish_greeting

    # Use Starship when installed; otherwise keep the default prompt.
    if test "$TERM" != "linux"; and command -q starship
        function starship_transient_prompt_func
            starship module character
        end

        starship init fish | source
        if functions -q enable_transience
            enable_transience
        end
    end
    
    # Colors
    if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
        cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    end

	# Abbreviations
    abbr -a ffprobe 'ffprobe -hide_banner'
	if set -q WSL_DISTRO_NAME
		abbr -a cdw 'cd /mnt/c/Users/nikok'
	end

	abbr -a startpostgres 'sudo docker run -d \
  --name postgres-dev \
  -e POSTGRES_USER=niko \
  -e POSTGRES_PASSWORD=niko \
  -e POSTGRES_DB=postgres \
  -p 5432:5432 \
  -v pgdata:/var/lib/postgresql \
  --restart unless-stopped \
  postgres:19'

    # Aliases
    # kitty doesn't clear properly so we need to do this weird printing
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias celar "printf '\033[2J\033[3J\033[1;1H'"
    alias claer "printf '\033[2J\033[3J\033[1;1H'"
    alias pamcan pacman
    alias q 'qs -c ii'
    if test "$TERM" != "linux"
        alias ls 'eza --icons=auto'
    end
    if test "$TERM" = "xterm-kitty"
        alias ssh 'kitten ssh'
    end
end

source ~/.config/fish/auto-Hypr.fish

# Path
fish_add_path "/home/niko/go/bin"
fish_add_path "/home/niko/.pi/agent/bin"

if set -q WSL_DISTRO_NAME
    fish_add_path "/mnt/c/Users/nikok/.pi/agent/bin"
end
