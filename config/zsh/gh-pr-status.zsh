# gh-pr-status — this checkout's PR and its CI, in the starship prompt.
#
# Nothing on the prompt path talks to git or to GitHub: precmd reads one small
# cache file, and a detached `gh-pr-status refresh` is what pays for the network.
# TRAPALRM re-reads that file every few seconds, so a check that goes red while
# you sit at the prompt shows up without pressing enter.
#
# The segment reaches starship as an exported GH_PR_STATUS_<colour>, shown by one
# env_var module per colour (home-manager/programs/starship.nix): env_var has a
# fixed style, and reading a variable costs starship no fork.

[[ -o interactive ]] || return 0
[[ -z $GH_PR_STATUS_DISABLE ]] || return 0
zmodload -F zsh/datetime p:EPOCHSECONDS || return 0
zmodload -F zsh/stat b:zstat 2>/dev/null

typeset -g GH_PR_STATUS_BIN=${GH_PR_STATUS_BIN:-$HOME/.local/bin/gh-pr-status}
# Stop asking GitHub about a terminal nobody has typed in for this long.
typeset -g GH_PR_STATUS_IDLE=${GH_PR_STATUS_IDLE:-1200}
# How often to look at the cache. The refresh interval is a separate thing and
# the refresher decides it, from whether anything is still running.
typeset -g GH_PR_STATUS_TICK=${GH_PR_STATUS_TICK:-5}

typeset -g _ghpr_dir=${XDG_CACHE_HOME:-$HOME/.cache}/gh-pr-status
typeset -gA _ghpr_root_of
typeset -g _ghpr_root= _ghpr_file= _ghpr_text= _ghpr_colour=242
typeset -gi _ghpr_next=0 _ghpr_active=0 _ghpr_force=0
# The GH_PR_STATUS_<colour> currently exported, so the next one can unset it.
typeset -g _ghpr_var=

# Repo root of $PWD, memoised: only the first visit to a directory forks git.
# Same name mangling as gh-pr-status, which has to agree on the file name.
_ghpr_locate() {
	local root=$_ghpr_root_of[$PWD]
	if [[ -z $root ]]; then
		root=$(command git rev-parse --show-toplevel 2>/dev/null) || root=-
		[[ -n $root ]] || root=-
		_ghpr_root_of[$PWD]=$root
	fi
	if [[ $root == - ]]; then
		_ghpr_root= _ghpr_file= _ghpr_text= _ghpr_next=0
		return 1
	fi
	_ghpr_root=$root
	_ghpr_file=$_ghpr_dir/${root//\//%}
	return 0
}

# $(<file) is read by zsh itself, no fork.
_ghpr_read() {
	local line= rest
	_ghpr_text= _ghpr_colour=242 _ghpr_next=0
	[[ -n $_ghpr_file && -r $_ghpr_file ]] && line=$(<$_ghpr_file)
	if [[ -n $line ]]; then
		rest=${line#* }
		_ghpr_colour=${rest%% *}
		_ghpr_text=${rest#* }
		[[ ${line%% *} == <-> ]] && _ghpr_next=${line%% *}
	fi
	return 0
}

# Hands the segment to starship. True when what it would draw changed.
_ghpr_export() {
	local prev=$_ghpr_var:${_ghpr_var:+${(P)_ghpr_var}}
	[[ -n $_ghpr_var ]] && unset $_ghpr_var
	_ghpr_var=
	if [[ -n $_ghpr_text ]]; then
		_ghpr_var=GH_PR_STATUS_$_ghpr_colour
		typeset -gx "$_ghpr_var=$_ghpr_text"
	fi
	[[ $_ghpr_var:$_ghpr_text != $prev ]]
}

_ghpr_poll() {
	(( EPOCHSECONDS >= _ghpr_next )) || return 0
	(( EPOCHSECONDS - _ghpr_active < GH_PR_STATUS_IDLE )) || return 0
	[[ -n $_ghpr_root && -x $GH_PR_STATUS_BIN ]] || return 0
	# Another pane in this repo is already asking; its answer lands in the same
	# file. The refresher locks too, this only saves the fork — and only while
	# the lock is young, otherwise a lock left behind by a killed refresher would
	# stop every shell from ever asking again.
	if [[ -d $_ghpr_file.lock ]] && (( $+builtins[zstat] )); then
		local -a lock
		zstat -A lock +mtime $_ghpr_file.lock 2>/dev/null &&
			(( EPOCHSECONDS - lock[1] < 120 )) && return 0
	fi
	$GH_PR_STATUS_BIN refresh $_ghpr_root >/dev/null 2>&1 &!
	# Hold off until it has had time to answer, so a slow request does not get a
	# new spawn on every tick.
	(( _ghpr_next = EPOCHSECONDS + 10 ))
	return 0
}

_ghpr_precmd() {
	local force=$_ghpr_force
	_ghpr_active=$EPOCHSECONDS
	_ghpr_force=0
	if ! _ghpr_locate; then
		_ghpr_export
		return 0
	fi
	# _ghpr_read takes the next poll time from the cache, so the preexec hint has
	# to be re-applied after it.
	_ghpr_read
	_ghpr_export
	(( force )) && _ghpr_next=0
	_ghpr_poll
}

# Commands that can move HEAD or touch the PR shouldn't have to wait for the
# next poll to come round.
_ghpr_preexec() {
	case ${${(z)1}[1]} in
	git | jj | gh | gtr | lazygit) _ghpr_force=1 ;;
	esac
}

# A non-zero return from a TRAP function makes zsh act as if interrupted, so
# every path here ends in a zero status.
TRAPALRM() {
	[[ -n $_ghpr_file ]] || return 0
	_ghpr_read
	# reset-prompt re-runs starship, which picks up the new variable. zle alone
	# tells whether the line editor is active, i.e. we are sitting at the prompt.
	if _ghpr_export && zle; then
		zle reset-prompt
	fi
	_ghpr_poll
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _ghpr_precmd
add-zsh-hook preexec _ghpr_preexec

TMOUT=$GH_PR_STATUS_TICK
