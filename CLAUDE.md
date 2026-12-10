# nimbus

Personal repo that keeps the user's working environment and tools for a
cloud-based HPC cluster (GCP) used for numerical weather prediction.

## Cluster

- Slurm 25.11 on GCP. Not built with Cloud Cluster Toolkit.
- Nodes are static: no CLOUD/power-save flags. `ReturnToService=2`.
- `jq` and `python3` (3.9) are available on the login node.
- For Slurm parsing, prefer `scontrol ... --json` / `sacctmgr` piped to `jq`
  over scraping text output.

## Layout

| Path | What it is | Deployed to `$HOME`? |
|---|---|---|
| `.bashrc`, `.vimrc` | Shell/editor config | Yes |
| `tools/` | General cluster/admin tools (e.g. `slurm_unavailable_nodes.sh`) | Yes |
| `repo_tools/` | Scripts for maintaining this repo and syncing it to `$HOME` | No |
| `spa_tools/` | Older production-support (SPA) tools, mostly from WCOSS2 | No |
| `benchmarks/` | OSU micro-benchmark builds and latency tests (nimbus vs wcoss2) | No |
| `env/` | Python venvs: `setup_venv.sh <name>` builds `env/<name>_venv` from `env/requirements/<name>.txt` | No |
| `vms/` | Ansible-based GCP VM provisioner | No |

Git ignores large local-only trees: venvs in `env/*_venv/`,
`vms/nimbus-eae-ansible/` (contains a venv) and the OSU benchmark source/build
trees. Don't walk the repo with `find`; use `git ls-files` or target specific
paths.

## Deploying to $HOME

`repo_tools/deploy_list` is the single list of repo paths that get copied into
`$HOME`. Both scripts read it:

- `repo_tools/populate_homedir.sh`: rsyncs the listed paths into `$HOME`. Run it
  from the repo root. It overwrites the home copies and never deletes anything.
- `repo_tools/diff_checks.sh`: diffs the listed paths against `$HOME`, reporting
  files that differ, are missing, or exist only in `$HOME`. Can be run from
  anywhere.

When adding a new tool:

1. Put general-purpose tools in `tools/`. That directory is already in
   `deploy_list`, so nothing else is needed for it to be deployed.
2. If the new file or directory lives anywhere else and should be deployed, add
   it to `repo_tools/deploy_list`. Use a trailing slash for directories.
3. Before running `populate_homedir.sh`, run `diff_checks.sh`. If a home copy
   has changes the repo doesn't (e.g. an installer appended to `~/.bashrc`),
   bring them into the repo first so they aren't overwritten.

## Python venvs

- One venv per file in `env/requirements/<name>.txt`. Its first line is
  `# python: <interpreter>` (e.g. `python3.12`); `env/setup_venv.sh <name>`
  reads it and builds or updates `env/<name>_venv`.
- Pin exact versions. `nimbus_eae` is stuck on Python 3.9 because of its old
  pins; use a recent Python (3.12 is installed) for new venvs.
- `just` comes from the PyPI package `rust-just`. The package named plain
  `just` is unrelated.

## Script conventions

- Bash, with a header comment giving the script name, its purpose and usage.
- Check that required commands exist up front, and give a `-h` usage message for
  anything with options.
- Monitoring/check scripts use exit codes `0` = all good, `1` = found
  something, `2` = error, so they can run from cron.
- Mark new scripts executable (`chmod +x`).

## Working with the user

- When asked for a plan, show it and wait for approval before changing
  anything.
- Commit only when asked. Pushing is a separate step and also needs to be asked
  for. Keep unrelated changes in separate commits.
- When quoting command output, show it in full or say exactly what was left
  out. Never silently cut it short with "...".
- Tags follow `vMAJOR.MINOR` (first tag: `v0.1`).
