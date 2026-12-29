#!/usr/bin/env bash
set -euo pipefail

: "${HOMEBREW_TAP_GITHUB_TOKEN:?HOMEBREW_TAP_GITHUB_TOKEN is required}"

owner="vrypan"
repo="stash-context"
tap_repo="homebrew-tap"
tap_branch="main"
formula_name="stash-context"
package_name="stash-context"
homepage="https://github.com/${owner}/${repo}"
description="Agent-agnostic skill, helper scripts, and TUI for parking conversation context in stash."
license_name="MIT"
commit_name="Panagiotis Vryonis"
commit_email="58812+vrypan@users.noreply.github.com"

tag="${1:-${GITHUB_REF_NAME:-}}"
if [[ -z "${tag}" ]]; then
  echo "usage: $0 <tag>" >&2
  exit 1
fi
version="${tag#v}"

asset_name() {
  local os="$1"
  local arch="$2"
  local target=""
  case "${os}/${arch}" in
    darwin/arm64) target="aarch64-macos" ;;
    darwin/x86_64) target="x86_64-macos" ;;
    linux/arm64) target="aarch64-linux-gnu" ;;
    linux/x86_64) target="x86_64-linux-gnu" ;;
    *)
      echo "unsupported os/arch: ${os}/${arch}" >&2
      exit 1
      ;;
  esac
  printf "%s-%s.tar.xz" "${package_name}" "${target}"
}

asset_url() {
  local os="$1"
  local arch="$2"
  printf "https://github.com/%s/%s/releases/download/%s/%s" \
    "${owner}" "${repo}" "${tag}" "$(asset_name "${os}" "${arch}")"
}

asset_sha256() {
  local os="$1"
  local arch="$2"
  curl -fsSL "$(asset_url "${os}" "${arch}")" | shasum -a 256 | awk '{print $1}'
}

darwin_amd64_sha="$(asset_sha256 darwin x86_64)"
darwin_arm64_sha="$(asset_sha256 darwin arm64)"
linux_amd64_sha="$(asset_sha256 linux x86_64)"
linux_arm64_sha="$(asset_sha256 linux arm64)"

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

git clone \
  "https://x-access-token:${HOMEBREW_TAP_GITHUB_TOKEN}@github.com/${owner}/${tap_repo}.git" \
  "${tmpdir}/tap"

formula_dir="${tmpdir}/tap/Formula"
mkdir -p "${formula_dir}"
formula_path="${formula_dir}/${formula_name}.rb"

cat >"${formula_path}" <<EOF
class StashContext < Formula
  desc "${description}"
  homepage "${homepage}"
  version "${version}"
  license "${license_name}"

  depends_on "vrypan/tap/stash"
  depends_on "jq"

  on_macos do
    on_arm do
      url "$(asset_url darwin arm64)"
      sha256 "${darwin_arm64_sha}"
    end
    on_intel do
      url "$(asset_url darwin x86_64)"
      sha256 "${darwin_amd64_sha}"
    end
  end

  on_linux do
    on_arm do
      url "$(asset_url linux arm64)"
      sha256 "${linux_arm64_sha}"
    end
    on_intel do
      url "$(asset_url linux x86_64)"
      sha256 "${linux_amd64_sha}"
    end
  end

  def install
    bin.install "stash-context-tui"
    bin.install "stash-ctx"
    bin.install "stash-transcript"
    pkgshare.install "SKILL.md", "INSTALL.md"
  end

  def caveats
    <<~EOS
      stash-context-tui, stash-ctx, and stash-transcript are installed on your PATH.
      To wire up the skill (and optional pre-compaction hook) in your coding agent, paste:

        Read #{opt_pkgshare}/INSTALL.md and install stash-context for this harness.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/stash-context-tui --version")
    ENV["STASH_AGENTS_DIR"] = testpath.to_s
    pipe_output("#{bin}/stash-ctx push --pocket test-proj -a kind=context -a name=brew-test", "hello\n")
    assert_match "brew-test", shell_output("#{bin}/stash-ctx ls --pocket test-proj -a ++name")
  end
end
EOF

git -C "${tmpdir}/tap" config user.name "${commit_name}"
git -C "${tmpdir}/tap" config user.email "${commit_email}"
git -C "${tmpdir}/tap" add "Formula/${formula_name}.rb"

if git -C "${tmpdir}/tap" diff --cached --quiet; then
  echo "Homebrew formula already up to date."
  exit 0
fi

git -C "${tmpdir}/tap" commit -m "Brew formula update for ${formula_name} version ${tag}"
git -C "${tmpdir}/tap" push origin "${tap_branch}"
