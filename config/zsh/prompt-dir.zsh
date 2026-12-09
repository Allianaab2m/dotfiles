# prompt-dir — the directory and branch part of the starship prompt, as
# PROMPT_DIR and PROMPT_BRANCH.
#
# Inside a repository PROMPT_DIR is <repo>/<path in repo>, where <repo> is named
# after the main checkout, so a linked worktree (herdr, gtr) shows the
# repository's name instead of its own directory, which is usually the branch
# name again. Each directory below it is cut to the first letter of every word:
# my-repo/management-api/foo/bar -> my-repo/m-a/f/b. Elsewhere it is $PWD
# with ~ abbreviated.
#
# starship's directory and git_branch modules can neither start the path at the
# main checkout nor cut a name in the middle, hence variables read by env_var
# modules (home-manager/programs/starship.nix).

[[ -o interactive ]] || return 0

# $PWD -> "<PROMPT_DIR>\t<git dir>", or "-" outside a repository. Memoised:
# only the first visit to a directory forks git.
typeset -gA _pdir_of

# management-api -> m-a, foo_bar.baz -> f_b.b
_pdir_abbrev() {
	setopt local_options extended_glob
	local part
	local -a parts out
	parts=(${(s:/:)1})
	for part in $parts; do
		out+=(${part//(#m)[[:alnum:]]##/${MATCH[1]}})
	done
	REPLY=${(j:/:)out}
}

# feat/ABC-123-add-recovery-codes-to-settings-api
#   -> feat/ABC-123-a…api
# The head keeps everything up to the ticket ID and one letter after it, or the
# first 14 characters when there is no ticket ID. The tail is the last word.
typeset -gi PROMPT_BRANCH_MAX=24
_pdir_short_branch() {
	local b=$1 head tail
	if (( $#b <= PROMPT_BRANCH_MAX )); then
		REPLY=$b
		return
	fi
	if [[ $b =~ '^(.*[A-Za-z]+-[0-9]+[-_/]?.)' ]]; then
		head=$match[1]
	else
		head=${b[1,14]}
	fi
	tail=${b##*[-_/]}
	(( $#tail > 8 )) && tail=${tail[-8,-1]}
	REPLY=$head…$tail
}

_pdir_precmd() {
	local entry=$_pdir_of[$PWD]
	if [[ -z $entry ]]; then
		local -a out
		# --path-format applies to the options after it: the dirs are relative
		# otherwise.
		out=(${(f)"$(command git rev-parse --show-toplevel --path-format=absolute --git-common-dir --git-dir 2>/dev/null)"})
		if (( $#out == 3 )); then
			# <main>/.git for a normal checkout and its worktrees, <repo>.git for
			# worktrees of a bare clone.
			local common=${${out[2]%/}%/.git}
			_pdir_abbrev ${PWD#$out[1]}
			entry=${${common:t}%.git}${REPLY:+/$REPLY}$'\t'${out[3]%/}
		else
			entry=-
		fi
		_pdir_of[$PWD]=$entry
	fi
	if [[ $entry == - ]]; then
		export PROMPT_DIR=${(D)PWD}
		unset PROMPT_BRANCH
		return 0
	fi
	export PROMPT_DIR=${entry%%$'\t'*}
	# HEAD is read on every prompt, since it changes without leaving $PWD.
	local head
	head=$(<${entry#*$'\t'}/HEAD) 2>/dev/null
	if [[ $head == 'ref: refs/heads/'* ]]; then
		_pdir_short_branch ${head#ref: refs/heads/}
		export PROMPT_BRANCH=$REPLY
	elif [[ -n $head ]]; then
		export PROMPT_BRANCH=${head[1,7]}
	else
		unset PROMPT_BRANCH
	fi
	return 0
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _pdir_precmd
