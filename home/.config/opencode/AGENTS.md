# Personal instructions

## Directory layout

- `~/Projects` follows the XDG `Projects` directory convention and is the root of the OpenCode project. It is not a git repository itself.
- `~/Projects/Repositories` holds all git repositories, laid out as `Repositories/<host>/<owner>/<repo>` (e.g. `Repositories/github.com/jkemming/<repo>`).
- Each repository is its own git repository. Run git commands inside the repository, not at the `Projects` root.

## Git commits

- Use [Conventional Commits](https://www.conventionalcommits.org/).
- Never add an AI as a co-author (no `Co-authored-by` trailer for an AI, and no "Generated with …" footer). AIs are not natural persons and cannot hold authorship.
- When asked to commit, follow the `commit` skill.
- Commit and push finished changes autonomously, without asking first. A change is finished when it is complete, the repository's checks (e.g. `mise run check`) pass and the docs are up to date. Follow the `commit` skill for each commit and push the branch you are on to its upstream.
- This permission has limits: never force-push, never push to a branch other than the current one, don't push unfinished or failing work, and don't push in a repository that has no remote. It covers git only. The rules under "Infrastructure tooling" still apply, including for changes that deploy on push.

## Documentation

- Document code and changes where reasonable, following the `documentation` skill.

## Infrastructure tooling

- Never run infrastructure tools in a way that touches remote infrastructure, remote state or other machines yourself, unless the user explicitly tells you to run that command in that message. This covers OpenTofu and Terraform (`tofu`, `terraform`), Ansible (`ansible`, `ansible-playbook`, `ansible-pull`, including `--check` runs, which still connect to the hosts), and any similar tool for provisioning, configuration management or deployment (Pulumi, Packer, kubectl, helm, docker/podman against remote hosts, ssh to run changes, and so on), as well as wrappers around them such as `mise run tofu`.
- For OpenTofu and Terraform that includes `init`, `plan`, `validate`, `providers lock`, `apply`, `import` and `state`: they read credentials from KeePassXC, talk to real services or the remote state, and can change real infrastructure.
- An earlier request to set something up is not permission to run these commands.
- Purely local commands that need no credentials, network, state or remote hosts are fine, such as `tofu fmt`, `ansible-playbook --syntax-check`, linters, and the repository's `mise run check`.
- Write the code, tests and docs, then tell the user which command to run (e.g. `mise run tofu default plan`) and wait for the result.

## Dotfiles

- Files under `~/.config/opencode/` (and other config directories) are generated from `~/Projects/Repositories/github.com/jkemming/dotfiles`. Never edit them directly; edit the source in the dotfiles repository instead. See its `docs/` directory.
