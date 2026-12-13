#!/usr/bin/env bash
# Install the fundamentals skills into an agent's skills directory.
#
#   ./install.sh -a devin            # from a cloned repo
#   ./install.sh -a claude
#   curl -fsSL <raw-url>/install.sh | bash -s -- -a devin
#
# Links each skills/<name>/ into the agent's skills dir (junctions on
# Windows Git Bash, symlinks elsewhere) so `git pull` updates the skills.
# Falls back to copying when linking is not possible.

set -euo pipefail

AGENT=""
FORCE=0

usage() {
    cat <<'EOF'
Usage: install.sh -a <agent> [-f]

  -a devin    Devin CLI     -> %APPDATA%\devin\skills (Windows) or ~/.config/devin/skills
  -a claude   Claude Code   -> ~/.claude/skills
  -f          replace existing entries (real directories are never removed)

Other agents (Cursor, Copilot, Gemini, ChatGPT): they do not scan a skills
directory - open the SKILL.md you want and paste it into the chat, or wire
it into your tool's rules file. See README.md#Install.
EOF
    exit 1
}

while getopts "a:f" opt; do
    case "$opt" in
        a) AGENT="$OPTARG" ;;
        f) FORCE=1 ;;
        *) usage ;;
    esac
done
[ -z "$AGENT" ] && usage

# --- locate the skills/ source (repo root or downloaded tarball) -------------
SRC=""
if [ -d "skills" ] && [ -d "skills/_shared" ]; then
    SRC="$(pwd)/skills"
else
    # piped/remote run - links must outlive this script, so fetch the repo
    # into a persistent home instead of a temp dir; `git pull` there later
    # refreshes every installed skill
    HOME_SRC="${FUNDAMENTALS_HOME:-$HOME/.local/share/fundamentals}"
    REPO_URL="${FUNDAMENTALS_REPO:-https://github.com/codezaur/fundamentals}"
    if [ -d "$HOME_SRC/.git" ]; then
        git -C "$HOME_SRC" pull --ff-only
    elif command -v git >/dev/null 2>&1; then
        git clone --depth 1 "$REPO_URL" "$HOME_SRC"
    else
        mkdir -p "$HOME_SRC"
        TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
        curl -fsSL "$REPO_URL/archive/refs/heads/main.tar.gz" -o "$TMP/repo.tgz"
        tar -xzf "$TMP/repo.tgz" -C "$HOME_SRC" --strip-components=1
    fi
    SRC="$HOME_SRC/skills"
    [ -d "$SRC/_shared" ] || { echo "error: skills/ not found in $HOME_SRC"; exit 1; }
fi

# --- resolve the agent's skills directory -------------------------------------
case "$AGENT" in
    devin)
        if [ -n "${APPDATA:-}" ]; then
            DEST="$APPDATA/devin/skills"          # Windows Git Bash
        else
            DEST="$HOME/.config/devin/skills"     # Linux/macOS
        fi
        ;;
    claude)
        DEST="$HOME/.claude/skills"
        ;;
    *)
        echo "error: unknown agent '$AGENT'"
        usage
        ;;
esac
mkdir -p "$DEST"

# --- link one entry into $DEST ------------------------------------------------
link_one() {
    local name="$1" target="$2" dest="$DEST/$name"

    if [ -e "$dest" ] || [ -L "$dest" ]; then
        if [ "$FORCE" -eq 0 ]; then
            printf '  skip      %s (exists - use -f to replace)\n' "$name"
            return
        fi
        if [ -L "$dest" ]; then
            rm -f "$dest"
        elif powershell -NoProfile -Command "(Get-Item '$(cygpath -w "$dest" 2>/dev/null)').LinkType -eq 'Junction'" >/dev/null 2>&1; then
            cmd //c "rmdir \"$(cygpath -w "$dest")\"" >/dev/null
        else
            printf '  keep      %s (real directory - refusing to remove)\n' "$name"
            return
        fi
    fi

    if [ -n "${APPDATA:-}" ] && command -v powershell >/dev/null 2>&1; then
        # Windows: junction via PowerShell (no admin needed, dir-safe);
        # cmd mklink mangles absolute paths under Git Bash quoting
        powershell -NoProfile -Command \
            "New-Item -ItemType Junction -Path '$(cygpath -w "$dest")' -Target '$(cygpath -w "$target")' | Out-Null" \
            && printf '  junction  %s\n' "$name" && return
    elif [ -z "${APPDATA:-}" ]; then
        ln -s "$target" "$dest" 2>/dev/null \
            && printf '  symlink   %s\n' "$name" && return
    fi

    cp -r "$target" "$dest" && printf '  copy      %s (link failed)\n' "$name"
}

echo "source: $SRC"
echo "target: $DEST"
for d in "$SRC"/*/; do
    name="$(basename "$d")"
    # every directory ships - skills plus _shared (the output contract
    # is referenced cross-skill as ../_shared/report-format.md)
    link_one "$name" "${d%/}"
done
echo "done - $AGENT sees each skill as /<name>"
