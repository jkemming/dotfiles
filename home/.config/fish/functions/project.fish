function project --description 'Jump to a repository or directory under ~/Projects'
    set -l root ~/Projects

    set -l projects (
        begin
            # Cloned repositories at arbitrary depth, without descending into them
            # (a directory containing .git is printed and pruned, so nested .git dirs in build output are skipped)
            find $root/Repositories -name node_modules -prune -o -type d -exec test -e '{}/.git' \; -print -prune
            # Other top-level directories
            find $root -mindepth 1 -maxdepth 1 -type d ! -name Repositories
        end \
            | string replace $root/ '' \
            | sort
    )
    if test (count $projects) -eq 0
        echo "No projects found under $root" >&2
        return 1
    end

    # No --select-1: always show the menu, even with a single entry
    set -l selection (
        printf '%s\n' $projects \
            | fzf --query "$argv" --preview "ls -lah --color=always $root/{}"
    )
    and cd $root/$selection
end
