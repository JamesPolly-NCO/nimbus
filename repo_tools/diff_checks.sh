#!/bin/bash
# diff_checks.sh: compare the files in the repo with their "in-use" counterparts.
# James Polly 20250808

for tmpf in $(find $HOME/repos/nimbus -path $HOME/repos/nimbus/.git -prune -o\
	                              -path $HOME/repos/nimbus/repo_tools -prune -o\
				      -type f -print); do
	reltmpf=$(echo $tmpf | sed "s|$HOME\/repos\/nimbus\/||")
	echo $reltmpf
	diff $HOME/repos/nimbus/$reltmpf $HOME/$reltmpf
done
