status is-interactive; or return

# Run the commands as if they had been typed, so they show up in history and the transient prompt
# and set the exit status like any other command
bind ctrl-alt-o 'commandline --replace drive; commandline --function execute'
bind ctrl-b 'commandline --replace branch; commandline --function execute'
bind ctrl-o 'commandline --replace project; commandline --function execute'
