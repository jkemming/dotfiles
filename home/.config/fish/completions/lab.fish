# Completion of `lab`, the command of the lab repository. The command is on the PATH only inside
# that repository, but fish loads completions by the name of the command, from here. The script is
# in the repository, next to the code it asks for the candidates; where the repository is not
# checked out, `lab` has no completion (fish offers file names).
set -l script ~/Projects/Repositories/github.com/jkemming/lab/completions/lab.fish
test -f $script; and source $script
