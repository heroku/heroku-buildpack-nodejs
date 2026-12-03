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

# Helpers for the environment the buildpack sets up: utils::env::override changes the build
# environment (this buildpack's later steps), and utils::env::write_export passes variables on to
# the buildpacks that run after this one.

# Exports a setting the buildpack owns to the build environment, silently overriding any value
# already in it (matching the CNB).
#
# Usage:
# ```
# utils::env::override "YARN_ENABLE_GLOBAL_CACHE" "false"
# ```
function utils::env::override() {
	export "${1}=${2}"
}

# Exports the given variables to the buildpacks that run after this one, using the same file as
# environment::write_export. Does nothing if the buildpack directory isn't writable.
#
# Usage:
# ```
# utils::env::write_export "${BP_DIR}" YARN_ENABLE_GLOBAL_CACHE YARN_CACHE_FOLDER
# ```
function utils::env::write_export() {
	local bp_dir="${1}"
	shift

	if [[ -w "${bp_dir}" ]]; then
		local name
		for name in "$@"; do
			printf 'export %s=%q\n' "${name}" "${!name}" >>"${bp_dir}/export"
		done
	fi
}

# Restore the sourcing shell's original options (see preamble). errexit/nounset come from the
# saved `$-`; pipefail from its own saved `set +o` line.
case "${__env_saved_flags}" in *e*) set -e ;; *) set +e ;; esac
case "${__env_saved_flags}" in *u*) set -u ;; *) set +u ;; esac
eval "${__env_saved_pipefail}"
unset __env_saved_flags __env_saved_pipefail
