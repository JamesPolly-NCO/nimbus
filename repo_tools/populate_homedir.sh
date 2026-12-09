#!/bin/bash
# populate_homedir.sh: Populate home directory with contents of repository.
# James Polly 20250729
#
# To be executed from root of "nimbus" repo.
# The paths copied are listed in repo_tools/deploy_list.

if [[ "/home/james_polly_hpc_noaa_gov/repos/nimbus" != "$(pwd)" ]]; then
    echo "Execute from root of "nimbus" repo; exiting."
    echo "From root of repo, try: ./repo_tools/populate_homedir.sh"
    exit 0
fi

rsync -avh --files-from=./repo_tools/deploy_list ./ /home/james_polly_hpc_noaa_gov/
