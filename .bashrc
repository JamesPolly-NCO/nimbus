set -o vi

export PS1="[\[\e[32m\]\u@\h\[\e[m\]:\W]\$ "

# eval needed because dircolors only prints commands to stdout
#eval $(dircolors -b ~/.dircolors)

# module use /apps/ops/para/nco/modulefiles/core

pdy=$(date "+%Y%m%d")
pdym1=$(date "+%Y%m%d" -d "$pdy - 1 day")
pdym2=$(date "+%Y%m%d" -d "$pdy - 2 day")
pdym3=$(date "+%Y%m%d" -d "$pdy - 3 day")
pdym4=$(date "+%Y%m%d" -d "$pdy - 4 day")
pdym5=$(date "+%Y%m%d" -d "$pdy - 5 day")
pdym6=$(date "+%Y%m%d" -d "$pdy - 6 day")
pdym7=$(date "+%Y%m%d" -d "$pdy - 7 day")

alias gd="pushd"
alias pd="popd"
alias dirs="dirs -v"
alias vi="vim"
alias lld="ls -lda"

# Default Slurm output columns (used when -o/-O is not given).
# Field names: sacct --helpformat, squeue --helpFormat
export SACCT_FORMAT="JobID%15,JobName%20,User%22,Partition%14,State%12,ExitCode,Start,End,Elapsed,NNodes,NodeList%60"
export SQUEUE_FORMAT2="JobID:12 ,Partition:14 ,Name:20 ,UserName:22 ,State:10 ,TimeUsed:12 ,NumNodes:6 ,ReasonList:60"

qcd () {
	# accept 1 argument that is a string key, and perform a different
	# "pushd" operation for each key
	case "$1" in
		homec1b)
                        pushd /lfs-c1b/home/james_polly_hpc_noaa_gov
			;;
		paraoutput)
                        pushd /lfs/h1/ops/para/output/$pdy
			;;
		*)
			#supplied arg not supported
			echo "qcd: unknown key '$1'"
			return 1
			;;
	esac
}
complete -W "homec1b" qcd

# TODO: add completion functionality for programs e.g.
# https://www.gnu.org/software/bash/manual/html_node/A-Programmable-Completion-Example.html
export PATH="$HOME/.local/bin:$PATH"
