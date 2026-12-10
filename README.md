# nimbus

Working environment and tools for Nimbus. It keeps shell configuration, Slurm/cluster
tools, benchmarks and provisioning scripts under version control, so the
environment can be rebuilt or synced onto a new home directory.

## Layout

| Path | Contents |
|---|---|
| `.bashrc`, `.vimrc` | Shell and editor configuration |
| `tools/` | General cluster and admin tools (e.g. `slurm_unavailable_nodes.sh`) |
| `repo_tools/` | Scripts for maintaining this repo and syncing it to `$HOME` |
| `spa_tools/` | Production-support tools carried over from WCOSS2 |
| `benchmarks/` | OSU micro-benchmark builds and network latency tests |
| `env/` | Python venv setup (one requirements file per venv) and git config helper |
| `vms/` | Ansible-based GCP VM provisioner (see `vms/README.md`) |

## Deploying to your home directory

Only some of the repo is meant to live in `$HOME`. Those paths are listed in
**`repo_tools/deploy_list`**:

```
.bashrc
.vimrc
tools/
```

Paths are relative to the repo root. A trailing slash means the whole
directory. Blank lines and lines starting with `#` are ignored.

Two scripts read this list, so it is the only place that defines what gets
deployed:

- **`repo_tools/diff_checks.sh`** compares each listed path with its copy in
  `$HOME` and reports files that differ, are missing from `$HOME`, or exist
  only in `$HOME`. It changes nothing and can be run from any directory.
- **`repo_tools/populate_homedir.sh`** copies the listed paths into `$HOME`
  with rsync. It must be run from the repo root. It overwrites the home copies
  but never deletes files.

### Typical workflow

```bash
cd ~/repos/nimbus
./repo_tools/diff_checks.sh       # look for changes made only in $HOME
# ...bring any such changes into the repo and commit them...
./repo_tools/populate_homedir.sh  # deploy
```

Always check first. If something edited a home copy directly (for example, an
installer appending to `~/.bashrc`), populating would overwrite that edit.

### Adding a new tool

- New scripts in `tools/` are deployed automatically, because the whole
  directory is listed.
- To deploy a file or directory from anywhere else, add its path to
  `repo_tools/deploy_list`.

## Python virtual environments

Each venv is defined by one requirements file in `env/requirements/`. The
first line names the Python interpreter to build it with:

| Name | Python | Purpose |
|---|---|---|
| `nimbus_eae` | 3.9 | Plotting and analysis (numpy, pandas, matplotlib) |
| `troubleshoot` | 3.12 | Cluster troubleshooting tools, currently `just` |

Create or update a venv with:

```bash
./env/setup_venv.sh <name>              # builds env/<name>_venv
source env/<name>_venv/bin/activate
```

To add a venv, create `env/requirements/<name>.txt` with a
`# python: <interpreter>` line followed by the packages. Venv directories
(`env/*_venv/`) are git-ignored.
