function branch --description 'Run git switch for a local or remote branch selected via fzf'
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

    # A bare name is only a valid ref for local branches, so resolve it to a commit
    # (local branch first, else any remote) for the preview
    set -l preview 'git log --oneline --color=always -20 $(git for-each-ref --count=1 --format="%(objectname)" "refs/heads/"{} "refs/remotes/*/"{})'

    set -l selection (printf '%s\n' $branches | fzf --query "$argv" --preview $preview)
    or begin
        commandline --function repaint
        return
    end

    # Execute the command through the commandline instead of running it here, so fish treats it
    # like a typed command: history entry, transient prompt, highlighting, exit status and
    # git's own output. git switch creates a local tracking branch if only a remote one exists.
    commandline --replace "git switch $(string escape -- $selection)"
    commandline --function execute
end
