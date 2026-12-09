# prompt-dir — the directory part of the starship prompt, as PROMPT_DIR.
#
# Inside a repository it is <repo>/<path in repo>, where <repo> is named after
# the main checkout, so a linked worktree (herdr, gtr) shows the repository's
# name instead of its own directory, which is usually the branch name again.
# Elsewhere it is $PWD with ~ abbreviated.
#
# starship's directory module can only start the path at the worktree's own
# top level, hence a variable read by an env_var module
# (home-manager/programs/starship.nix).

[[ -o interactive ]] || return 0

# $PWD -> "<repo>/<path in repo>", or "-" outside a repository. Memoised: only
# the first visit to a directory forks git.
typeset -gA _pdir_of

_pdir_precmd() {
	local entry=$_pdir_of[$PWD]
	if [[ -z $entry ]]; then
		local -a out
		# --path-format applies to the options after it: the common dir is
		# relative otherwise.
		out=(${(f)"$(command git rev-parse --show-toplevel --path-format=absolute --git-common-dir 2>/dev/null)"})
		if (( $#out == 2 )); then
			# <main>/.git for a normal checkout and its worktrees, <repo>.git for
			# worktrees of a bare clone.
			local common=${${out[2]%/}%/.git}
			entry=${${common:t}%.git}${PWD#$out[1]}
		else
			entry=-
		fi
		_pdir_of[$PWD]=$entry
	fi
	if [[ $entry == - ]]; then
		export PROMPT_DIR=${(D)PWD}
	else
		export PROMPT_DIR=$entry
	fi
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _pdir_precmd
