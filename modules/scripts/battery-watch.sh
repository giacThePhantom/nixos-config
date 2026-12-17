# battery-watch: the laptop's battery as notifications, for the whole session
# (hardware/laptop.nix starts it): a warning when it drops to LOW %, an urgent
# one, which stays up, at CRITICAL %, and a short one when the charger is
# plugged in or out. Each replaces the previous one, and plugging in clears
# the warnings. Reads /sys every 15 s: the kernel sends no event for the
# level, and two small files cost nothing. Without a battery it just exits.
shopt -s nullglob
batteries=(/sys/class/power_supply/BAT*)
[ "${#batteries[@]}" -gt 0 ] || exit 0

# Charge in %, over every battery (some laptops have two)
level() {
  local b sum=0 n=0 c
  for b in "${batteries[@]}"; do
    c="$(cat "$b/capacity" 2>/dev/null)" || continue
    sum=$((sum + c)) n=$((n + 1))
  done
  [ "$n" -gt 0 ] && echo $((sum / n))
}

# 1 on the charger: a mains supply says so; without one, a battery that
# isn't discharging (charging, full, or held at a charge limit)
plugged() {
  local s
  for s in /sys/class/power_supply/*; do
    if [ "$(cat "$s/type" 2>/dev/null)" = Mains ]; then
      cat "$s/online" 2>/dev/null && return
    fi
  done
  if grep -qx Discharging "${batteries[@]/%//status}" 2>/dev/null; then echo 0; else echo 1; fi
}

id=0 # the notification on screen, replaced by the next one
notify() {
  id="$(notify-send -p -r "$id" -a battery "$@" || echo 0)"
}

state="" ac="$(plugged)"
while :; do
  sleep 15
  pct="$(level)" || continue
  now="$(plugged)"
  if [ "$now" != "$ac" ]; then
    ac="$now" state=""
    if [ "$ac" = 1 ]; then
      notify -i battery-good-charging "Charging" "Battery at $pct %"
    else
      notify -i battery-good "On battery" "Battery at $pct %"
    fi
  fi
  [ "$ac" = 0 ] || continue
  if [ "$pct" -le "$CRITICAL" ] && [ "$state" != critical ]; then
    state=critical
    notify -u critical -i battery-caution "Battery almost empty: $pct %" \
      "Plug in the charger now, or save your work"
  elif [ "$pct" -le "$LOW" ] && [ "$pct" -gt "$CRITICAL" ] && [ -z "$state" ]; then
    state=low
    notify -i battery-low "Battery low: $pct %" "Time to find the charger"
  fi
done
