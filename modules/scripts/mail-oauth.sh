# mail-oauth: print a fresh OAuth2 access token for your university's Google
# mailbox (settings.nix email), for NeoMutt's IMAP and SMTP logins.
# mail-oauth --authorize: sign in once in the browser (and again if Google
# ever revokes the token). It logs in as Thunderbird, with Thunderbird's
# public client id, which the university already allows; no app of your own
# to register.
# The tokens live GPG-encrypted to your own key in TOKEN_FILE; gpg-agent asks
# its passphrase in a dialog and remembers it for a while.
helper=(python3 "$MUTT_OAUTH2" "$TOKEN_FILE"
  --encryption-pipe "gpg --batch --yes --encrypt --recipient $MAIL_ADDRESS"
  --decryption-pipe "gpg --quiet --decrypt")

if [ "${1:-}" = --authorize ]; then
  if ! gpg --list-secret-keys "$MAIL_ADDRESS" >/dev/null 2>&1; then
    echo "No GPG key for $MAIL_ADDRESS to encrypt the token with. Make one with" >&2
    echo "  gpg --quick-gen-key '$MAIL_ADDRESS' default default never" >&2
    echo "then run mail-oauth --authorize again." >&2
    exit 1
  fi
  mkdir -p "${TOKEN_FILE%/*}"
  rm -f "$TOKEN_FILE" # start over: the helper only asks for a new login without one
  exec "${helper[@]}" --authorize --verbose --authflow localhostauthcode \
    --provider google --email "$MAIL_ADDRESS" \
    --client-id "$CLIENT_ID" --client-secret "$CLIENT_SECRET"
fi

if [ ! -e "$TOKEN_FILE" ]; then
  echo "Not signed in: run mail-oauth --authorize first." >&2
  exit 1
fi
exec "${helper[@]}" "$@"
