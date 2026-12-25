function branch --description 'Switch to a local or remote git branch selected via fzf'
    if not git rev-parse --is-inside-work-tree >/dev/null 2>&1
        echo "Not inside a git repository" >&2
        return 1
    end

    # Uses the locally known remote branches; run `gf` to refresh them
    # Remote names are stripped and sort -u merges branches present locally and remotely;
    # the pattern drops the symbolic HEAD entry, which git prints as `origin` or `origin/HEAD`
    set -l branches (
        begin
            git branch --format='%(refname:short)'
            git branch --remotes --format='%(refname:short)' \
                | string match --invert --regex -- '/HEAD$|^[^/]+$' \
                | string replace --regex -- '^[^/]+/' ''
        end | sort -u
    )

    if test (count $branches) -eq 0
        echo "No branches found" >&2
        return 1
    end

    # A bare name is only a valid ref for local branches, so resolve it to a commit
    # (local branch first, else any remote) for the preview
    set -l preview 'git log --oneline --color=always -20 $(git for-each-ref --count=1 --format="%(objectname)" "refs/heads/"{} "refs/remotes/*/"{})'

    # git switch creates a local tracking branch if only a remote one exists
    set -l selection (printf '%s\n' $branches | fzf --no-select-1 --query "$argv" --preview $preview)
    and git switch $selection
end
