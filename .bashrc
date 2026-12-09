# ---------------------------------------------------------------------------
# Environment: applies to every shell, including non-interactive ones
# (e.g. `ssh host cmd`, scp, rsync).
# ---------------------------------------------------------------------------
export PATH="$HOME/.local/bin:$PATH"

# module use /apps/ops/para/nco/modulefiles/core

# Default Slurm output (used when -o/-O is not given).
# Field names: sacct --helpformat, squeue --helpFormat, sinfo --helpformat
export SACCT_FORMAT="JobID%15,JobName%20,User%16,Partition%14,State%12,ExitCode,Start%12,End%12,Elapsed,NNodes,NodeList%40,WorkDir%70"
export SQUEUE_FORMAT2="JobID:12 ,Partition:14 ,Name:20 ,UserName:26 ,State:10 ,TimeUsed:12 ,NumNodes:6 ,ReasonList:60"
export SQUEUE_SORT="P,t"
export SINFO_FORMAT="%20P %.5a %.6D %.12T %N"
export SLURM_TIME_FORMAT="%m/%d %H:%M"

# ---------------------------------------------------------------------------
# Everything below is for interactive shells only.
# ---------------------------------------------------------------------------
[[ $- == *i* ]] || return 0

set -o vi

export PS1="[\[\e[32m\]\u@\h\[\e[m\]:\W]\$ "

# eval needed because dircolors only prints commands to stdout
#eval $(dircolors -b ~/.dircolors)

# History: keep a lot, timestamp it, and don't let concurrent shells
# overwrite each other's history on exit.
shopt -s histappend
export HISTSIZE=50000
export HISTFILESIZE=100000
export HISTTIMEFORMAT="%F %T  "
export HISTCONTROL=ignoreboth

alias gd="pushd"
alias pd="popd"
alias dirs="dirs -v"
alias vi="vim"
alias lld="ls -lda"

# Slurm shortcuts
alias sbad='sinfo -R -o "%30N %12T %20u %19H %E"'   # down/drained nodes: reason, who, when
alias sme='squeue -u $USER'
alias sacct1d='sacct -X -S now-1day'                  # sacct defaults to jobs since midnight

qcd () {
	# accept 1 argument that is a string key, and perform a different
	# "pushd" operation for each key
	case "$1" in
		homec1b)
                        pushd /lfs-c1b/home/james_polly_hpc_noaa_gov
			;;
		paraoutput)
                        pushd /lfs/h1/ops/para/output/$(date "+%Y%m%d")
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
