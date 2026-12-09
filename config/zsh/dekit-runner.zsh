# dekit-runner — which worktree of this repository dekit is running from, in
# the starship prompt.
#
# `dekit runner list` takes ~0.7s, too slow for every prompt. Instead this reads
# the files each runner leaves in $TMPDIR/dekit-$UID/<id>.json and checks that
# its pid is alive. Apart from the first visit to a directory (git rev-parse,
# memoised), nothing here forks.
#
# Exported as one of DEKIT_RUNNER_{HERE,ELSEWHERE,STOPPED}, shown by one env_var
# module each (home-manager/programs/starship.nix), since env_var has a fixed
# style. Moving the runner to another worktree is done outside this script.

[[ -o interactive ]] || return 0
zmodload zsh/regex 2>/dev/null || return 0

typeset -g _dkr_dir=${TMPDIR:-/tmp}
_dkr_dir=${_dkr_dir%/}/dekit-$UID

# $PWD -> "<top level>\t<common git dir>", or "-" outside a repository.
typeset -gA _dkr_repo_of

# The common git dir of a checkout, read from its .git without forking.
_dkr_common_of() {
	local root=$1 line
	if [[ -d $root/.git ]]; then
		REPLY=$root/.git
	elif [[ -f $root/.git ]]; then
		line=$(<$root/.git)
		# gitdir: <common>/worktrees/<name>
		REPLY=${${line#gitdir: }:h:h}
	else
		return 1
	fi
}

# The branch checked out at a checkout, or its short commit when detached.
_dkr_branch_of() {
	local root=$1 gitdir head line
	if [[ -d $root/.git ]]; then
		gitdir=$root/.git
	else
		line=$(<$root/.git)
		gitdir=${line#gitdir: }
	fi
	head=$(<$gitdir/HEAD)
	if [[ $head == 'ref: refs/heads/'* ]]; then
		REPLY=${head#ref: refs/heads/}
	else
		REPLY=${head[1,9]}
	fi
}

# A branch name short enough for the prompt: its ticket ID (feat/abc-123-foo ->
# abc-123) when it has one, otherwise the first 16 characters.
_dkr_short_branch() {
	if [[ $1 =~ '(^|/)([A-Za-z]+-[0-9]+)' ]]; then
		REPLY=$match[2]
	elif (( $#1 > 16 )); then
		REPLY=${1[1,15]}…
	else
		REPLY=$1
	fi
}

_dkr_set() {
	unset DEKIT_RUNNER_HERE DEKIT_RUNNER_ELSEWHERE DEKIT_RUNNER_STOPPED
	[[ -n $1 ]] && typeset -gx "$1=$2"
	return 0
}

_dkr_precmd() {
	local entry=$_dkr_repo_of[$PWD]
	if [[ -z $entry ]]; then
		local -a out
		out=(${(f)"$(command git rev-parse --show-toplevel --path-format=absolute --git-common-dir 2>/dev/null)"})
		if (( $#out == 2 )); then
			entry=$out[1]$'\t'${out[2]%/}
		else
			entry=-
		fi
		_dkr_repo_of[$PWD]=$entry
	fi
	# Only repositories that dekit runs from.
	local top=${entry%%$'\t'*} common=${entry#*$'\t'}
	if [[ $entry == - || ! -f $top/dekit.yaml ]]; then
		_dkr_set
		return 0
	fi

	local file json root pid
	for file in $_dkr_dir/*.json(N); do
		json=$(<$file)
		[[ $json =~ '"kind": *"project"' ]] || continue
		[[ $json =~ '"pid": *([0-9]+)' ]] || continue
		pid=$match[1]
		[[ $json =~ '"root": *"([^"]+)"' ]] || continue
		root=$match[1]
		kill -0 $pid 2>/dev/null || continue
		_dkr_common_of $root && [[ $REPLY == $common ]] || continue
		if [[ $root == $top ]]; then
			_dkr_set DEKIT_RUNNER_HERE '▶dk'
		else
			_dkr_branch_of $root
			_dkr_short_branch $REPLY
			_dkr_set DEKIT_RUNNER_ELSEWHERE "⇄dk:$REPLY"
		fi
		return 0
	done
	_dkr_set DEKIT_RUNNER_STOPPED '■dk'
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _dkr_precmd
