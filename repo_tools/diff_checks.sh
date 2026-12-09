#!/bin/bash
# diff_checks.sh: compare the files in the repo with their "in-use" counterparts.
# James Polly 20250808
#
# Only the paths listed in repo_tools/deploy_list (the same list
# populate_homedir.sh copies) are compared. Directories are compared
# recursively, so files that exist only in $HOME show up as "Only in ...".
# Can be run from anywhere.

repo=$(cd "$(dirname "$0")/.." && pwd)

while read -r path; do
	[[ -z $path || $path == \#* ]] && continue
	path=${path%/}
	echo "$path"
	diff -r "$repo/$path" "$HOME/$path"
done < "$repo/repo_tools/deploy_list"
