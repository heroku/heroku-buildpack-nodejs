#!/usr/bin/env bash

# Enable strict mode for ShellCheck but restore the caller's options at the end of the file
# (see epilogue) so they don't bleed into un-migrated scripts that source this lib. The
# caller's flags are read from `$-` (the current shell); a `$(set +o)` capture runs in a
# command-substitution subshell where bash always forces errexit off, so it would later
# restore errexit as disabled even when the caller had it on. pipefail has no `$-` letter, so
# it is captured separately (it is reported correctly inside command substitution).
# shellcheck disable=SC2034 # both are consumed by the epilogue
__env_saved_flags="$-"
__env_saved_pipefail="$(set +o | grep pipefail)"
set -euo pipefail

# Exports a setting the buildpack owns, silently overriding any value already in the environment
# (matching the CNB).
#
# Usage:
# ```
# utils::env::override "YARN_ENABLE_GLOBAL_CACHE" "false"
# ```
function utils::env::override() {
	export "${1}=${2}"
}

# Restore the sourcing shell's original options (see preamble). errexit/nounset come from the
# saved `$-`; pipefail from its own saved `set +o` line.
case "${__env_saved_flags}" in *e*) set -e ;; *) set +e ;; esac
case "${__env_saved_flags}" in *u*) set -u ;; *) set +u ;; esac
eval "${__env_saved_pipefail}"
unset __env_saved_flags __env_saved_pipefail
