function open --description 'Open files in their default app, detached from the terminal'
    if not set -q argv[1]
        echo "open: expected a file or URL" >&2
        return 1
    end
    set -l failed 0
    for i in $argv
        # xdg-open's own errors are hidden once detached.
        if not test -e "$i"; and not string match -qr '^[a-zA-Z][\w+.-]*:' -- $i
            echo "open: $i: no such file" >&2
            set failed 1
            continue
        end
        setsid -f xdg-open $i >/dev/null 2>&1 </dev/null
    end
    return $failed
end
