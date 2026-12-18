# Automatically record manually installed Arch/AUR packages in ~/Repos/dotfiles
if status is-interactive
    function __track_installed_packages --on-event fish_postexec
        set -l last_status $status
        if test $last_status -ne 0
            return
        end

        set -l cmd (string trim -- "$argv[1]")
        if test -z "$cmd"
            return
        end

        set -l tokens (string split -n ' ' -- "$cmd")
        if test (count $tokens) -lt 3
            return
        end

        # Skip leading sudo (and any sudo flags)
        set -l idx 1
        if test "$tokens[$idx]" = sudo
            set idx (math $idx + 1)
            while test $idx -le (count $tokens); and string match -qr '^-' -- "$tokens[$idx]"
                set idx (math $idx + 1)
            end
        end

        if test $idx -gt (count $tokens)
            return
        end

        set -l bin "$tokens[$idx]"
        set -l pkg_file ""
        switch "$bin"
            case pacman pamcan
                set pkg_file "$HOME/Repos/dotfiles/arch-packages.txt"
            case yay
                set pkg_file "$HOME/Repos/dotfiles/aur-packages.txt"
            case '*'
                return
        end

        set idx (math $idx + 1)
        set -l is_sync 0
        set -l skip_next 0
        set -l pkgs

        set -l flags_with_arg --config --root --dbpath --cachedir --hookdir --gpgdir --logfile --arch --ignore --ignoregroup --overwrite --assume-installed --color -b -r

        while test $idx -le (count $tokens)
            set -l tok "$tokens[$idx]"
            set idx (math $idx + 1)

            # Stop at shell control / redirection operators
            if string match -qr '^(;|&&|\|\||\||&|>|>>|<)$' -- "$tok"
                break
            end

            if test $skip_next -eq 1
                set skip_next 0
                continue
            end

            if test "$tok" = --
                continue
            end

            if string match -qr '^-' -- "$tok"
                # Bail out on non-install sync operations
                if contains -- "$tok" --search --info --list --groups --clean --print --downloadonly --help -h
                    return
                end
                if string match -qr '^-[^-]*S' -- "$tok"
                    if string match -qr '^-[^-]*[silgcpwh]' -- "$tok"
                        return
                    end
                    set is_sync 1
                else if test "$tok" = --sync
                    set is_sync 1
                end

                if contains -- "$tok" $flags_with_arg
                    set skip_next 1
                end
                continue
            end

            set -a pkgs "$tok"
        end

        if test $is_sync -ne 1; or test (count $pkgs) -eq 0
            return
        end

        touch "$pkg_file"
        if test -s "$pkg_file"; and test (tail -c 1 "$pkg_file" | wc -l) -eq 0
            printf '\n' >> "$pkg_file"
        end

        for pkg in $pkgs
            if not grep -Fxq -- "$pkg" "$pkg_file"
                printf '%s\n' "$pkg" >> "$pkg_file"
            end
        end
    end
end
