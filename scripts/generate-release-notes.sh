#!/usr/bin/env bash
set -euo pipefail

previous_tag="${1:-}"
release_sha="${2:-HEAD}"
output="${3:-release-notes.md}"
release_ref="${4:-}"

if [ -z "${release_ref}" ]; then
  release_ref="$(git describe --tags --exact-match "${release_sha}" 2>/dev/null || git rev-parse --short "${release_sha}")"
fi

range="${release_sha}"
if [ -n "${previous_tag}" ]; then
  range="${previous_tag}..${release_sha}"
fi

mkdir -p "$(dirname "${output}")"
asset_version="${release_ref#v}"
debian_version="${asset_version/-rc./~rc.}"

{
  printf "## Included Changes\n\n"

  # Only changes a user would notice get a line; dependency bumps are counted instead.
  conventional_regex='^([[:alnum:]][[:alnum:]-]*)(\([^)]+\))?(!)?:[[:space:]]+(.*)$'
  changes=''
  dependency_updates=0
  while IFS=$'\x1f' read -r -d $'\x1e' subject short_sha; do
    subject="${subject#$'\n'}"
    [ -n "${subject}" ] || continue
    if [[ "${subject}" =~ ${conventional_regex} ]]; then
      case "${BASH_REMATCH[1]}" in
        feat | fix | build) ;;
        deps)
          dependency_updates=$((dependency_updates + 1))
          continue
          ;;
        *) [ -n "${BASH_REMATCH[3]}" ] || continue ;;
      esac
    fi
    changes+="- ${subject} (${short_sha})"$'\n'
  done < <(git log --reverse --format='%s%x1f%h%x1e' "${range}")
  if [ "${dependency_updates}" -eq 1 ]; then
    changes+="- Updated a dependency."$'\n'
  elif [ "${dependency_updates}" -gt 1 ]; then
    changes+="- Updated dependencies (${dependency_updates} updates)."$'\n'
  fi
  if [ -n "${changes}" ]; then
    printf "%s\n" "${changes}"
  else
    printf "No user-facing changes in this release.\n\n"
  fi

  printf "## Published Artifacts\n\n"
  printf -- "- \`zquota-%s.tar.gz\`\n" "${asset_version}"
  printf -- "- Debian package \`zquota_%s-1_all.deb\`\n" "${debian_version}"
  printf -- "- Debian source package files\n"
  printf -- "- Signed APT repository metadata on GitHub Pages for stable releases\n"
  printf -- "- \`sha256sums.txt\`\n"
} > "${output}"
