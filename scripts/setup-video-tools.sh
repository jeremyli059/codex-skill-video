#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "$0")/.." && pwd)"
skills_dir="$repo_dir/.agents/skills"
tools_dir="$repo_dir/.video-tools"
mode="${1:-}"
case "$mode" in
  ""|--skills-only) ;;
  *) printf 'Usage: %s [--skills-only]\n' "$0" >&2; exit 2 ;;
esac
mkdir -p "$skills_dir" "$tools_dir"
stage="$(mktemp -d "$tools_dir/setup.XXXXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
export GIT_TERMINAL_PROMPT=0

fetch_source() {
  local name="$1" upstream="$2" revision="$3"
  shift 3
  local checkout="$stage/$name"
  git init -q "$checkout"
  git -C "$checkout" remote add origin "https://github.com/$upstream.git"
  if (( $# )); then
    git -C "$checkout" sparse-checkout set -- "$@"
  fi
  git -C "$checkout" fetch -q --depth=1 --filter=blob:none origin "$revision"
  git -C "$checkout" checkout -q --detach FETCH_HEAD
  test "$(git -C "$checkout" rev-parse HEAD)" = "$revision"
  rm -rf -- "$checkout/.git"
}

install_skill() {
  local source="$1" name="$2"
  test -s "$source/SKILL.md"
  if [[ ! -e "$skills_dir/$name" ]]; then
    mv -- "$source" "$skills_dir/$name"
  fi
  test -s "$skills_dir/$name/SKILL.md"
  printf 'Skill ready: %s\n' "$name"
}

remotion_skills=(
  remotion-best-practices remotion-captions remotion-create remotion-docs
  remotion-elements remotion-interactivity remotion-license remotion-maps
  remotion-markup remotion-multimedia remotion-render remotion-saas
  remotion-studio remotion-upgrade
)
hyperframes_skills=(
  hyperframes hyperframes-cli hyperframes-registry media-use
  reverse-any-video style-sampling
)

# Download each upstream only when at least one of its installed skills is missing.
ensure_skill_set() {
  local name="$1" upstream="$2" revision="$3"
  shift 3
  local skill missing=0 requests=()
  for skill in "$@"; do
    requests+=("skills/$skill")
    if [[ ! -s "$skills_dir/$skill/SKILL.md" ]]; then missing=1; fi
  done
  if (( missing )); then
    fetch_source "$name" "$upstream" "$revision" "${requests[@]}"
  fi
  for skill in "$@"; do
    if [[ -s "$skills_dir/$skill/SKILL.md" ]]; then
      printf 'Skill ready: %s\n' "$skill"
    else
      install_skill "$stage/$name/skills/$skill" "$skill"
    fi
  done
}

if [[ ! -s "$skills_dir/video-shotcraft/SKILL.md" ]]; then
  fetch_source video-shotcraft Vincentwei1021/video-shotcraft 4f1fa2d735fae349f40500d9b77d4d478cc56609
  install_skill "$stage/video-shotcraft" video-shotcraft
fi
if [[ ! -s "$skills_dir/video-use/SKILL.md" ]]; then
  fetch_source video-use browser-use/video-use 43cfc566833548093455c9d4a46bd69913b7e552
  install_skill "$stage/video-use" video-use
fi
ensure_skill_set remotion remotion-dev/skills 10b5cd071dbddba63e0cf14f651a0dea529eae53 "${remotion_skills[@]}"
ensure_skill_set hyperframes heygen-com/hyperframes f1d035389c0073a30467fc56a2d94a91407c19ed "${hyperframes_skills[@]}"
test -s "$skills_dir/openchatcut/SKILL.md"
printf 'Skill ready: openchatcut\n'

if [[ "$mode" = --skills-only ]]; then exit 0; fi
command -v ffmpeg >/dev/null
command -v ffprobe >/dev/null
command -v uv >/dev/null
if [[ ! -x "$tools_dir/venv/bin/python" ]]; then
  uv venv "$tools_dir/venv"
fi
uv pip install --python "$tools_dir/venv/bin/python" --torch-backend cpu \
  --requirements "$skills_dir/video-use/pyproject.toml" 'openai-whisper==20250625'
"$tools_dir/venv/bin/whisper" --help >/dev/null
printf 'Whisper ready: %s\n' "$tools_dir/venv/bin/whisper"
