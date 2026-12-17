# game COMMAND...: run a game inside gamescope (gaming.nix), fullscreen on
# the monitor it starts from and at its resolution, with the cursor held in
# the game: most Proton games only warp the cursor, so without this it slides
# onto the next monitor and focus follows it. Steam launch option:
# `game %command%` (with GameMode: `game gamemoderun %command%`).
if ! command -v gamescope >/dev/null; then
  echo "game: no gamescope; add the gaming feature (modules/hosts/nixos)" >&2
  exit 1
fi

# The focused monitor's current mode, in pixels; the first one's if river
# can't say. gamescope's own default would be 1280x720.
out="$(river-output || true)"
size="$(wlr-randr --json | jq -r --arg o "$out" '
  (map(select(.name == $o)) + .)[0].modes[] | select(.current) | "\(.width) \(.height)"' || true)"
read -r w h <<<"${size:-1920 1080}"

exec gamescope -W "$w" -H "$h" -f --force-grab-cursor -- "$@"
