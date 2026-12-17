# neomutt, in the palette's exact colours where the terminal has them: in
# foot it runs as TERM=foot-direct (the same terminal, announcing 24-bit
# colour, which NeoMutt needs for #rrggbb) and loads COLORS after the
# neomuttrc. Elsewhere (a text console, ssh from another terminal) it keeps
# NeoMutt's default colours.
if [ "${TERM:-}" = foot ]; then
  exec env TERM=foot-direct "$NEOMUTT" -e "source $COLORS" "$@"
fi
exec "$NEOMUTT" "$@"
