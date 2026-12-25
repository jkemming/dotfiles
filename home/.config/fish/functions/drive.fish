function drive --description 'Jump to a mounted external drive under /run/media/$USER'
    set -l root /run/media/$USER

    set -l drives (find $root -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort)
    if test (count $drives) -eq 0
        echo "No drives mounted under $root" >&2
        return 1
    end

    set -l selection (
        printf '%s\n' $drives \
            | fzf --no-select-1 --query "$argv" --preview "ls -lah --color=always $root/{}"
    )
    and cd $root/$selection
end
