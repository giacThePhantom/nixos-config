# Email: Betterbird (a fine-tuned Thunderbird), the mail, calendar and feed
# client. Its profile lives in ~/.config/thunderbird and its cache in
# ~/.cache/thunderbird: Thunderbird 147 and later follow the XDG folders
# whenever there is no old ~/.thunderbird.
# And NeoMutt, the same university mailbox (Google) in the terminal, straight
# over IMAP: it signs in with OAuth2 as Thunderbird does (`mail-oauth`, in
# scripts/), with the tokens encrypted by GPG.
{ config, ... }:
let
  inherit (config) colors settings;
  hex = c: "#${c}";
in
{
  flake.modules.homeManager.mail =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home.packages = [ (pkgs.callPackage ./_mail/betterbird.nix { }) ];

      # Without notmuch (a mail indexer, for local Maildirs; it pulls in
      # xapian and ruby, ~45 MiB): this NeoMutt reads straight from IMAP.
      # Its neomuttrc is written below: the module only writes one for
      # accounts.email, which can't do OAuth2 logins
      # In foot, `neomutt` runs as foot-direct (24-bit colour) with the
      # palette; only for it: foot-direct makes 256-colour indexes RGB values,
      # which breaks programs that use them
      programs.neomutt = {
        enable = true;
        package =
          let
            neomutt = pkgs.neomutt.override { withNotmuch = false; };
            wrapper = pkgs.writeShellApplication {
              name = "neomutt";
              runtimeEnv = {
                NEOMUTT = lib.getExe neomutt;
                COLORS = "${config.xdg.configHome}/neomutt/colors.rc";
              };
              text = builtins.readFile ./_mail/neomutt.sh;
            };
          in
          # The wrapper's bin/neomutt first; the rest (docs, oauth2 helper) as is
          pkgs.symlinkJoin {
            name = "neomutt-${neomutt.version}";
            paths = [
              wrapper
              neomutt
            ];
          };
      };

      # Email links and .eml files open in it
      xdg.mimeApps.defaultApplications = {
        "x-scheme-handler/mailto" = "betterbird.desktop";
        "message/rfc822" = "betterbird.desktop";
      };

      # GPG, for the token file. Its passphrase dialog is rbw's
      # (pinentry-gnome3); gpg starts its agent by itself when needed, and the
      # agent remembers the passphrase for an hour after its last use
      programs.gpg = {
        enable = true;
        homedir = "${config.xdg.dataHome}/gnupg";
      };
      home.file."${config.programs.gpg.homedir}/gpg-agent.conf".text = ''
        pinentry-program ${pkgs.pinentry-gnome3}/bin/pinentry-gnome3
        default-cache-ttl 3600
        max-cache-ttl 43200
      '';

      # NeoMutt keeps no mail of its own: it reads the server, caching headers
      # and messages in ~/.cache/neomutt
      xdg.cacheFile."neomutt/headers/.keep".text = "";
      xdg.configFile."neomutt/neomuttrc".text = ''
        # The university mailbox, a Google Workspace account
        set real_name = "${settings.user.fullName}"
        set from = "${settings.user.email}"
        set imap_user = "${settings.user.email}"
        set smtp_user = "${settings.user.email}"
        set folder = "imaps://imap.gmail.com/"
        set smtp_url = "smtps://smtp.gmail.com:465/"
        set imap_authenticators = "oauthbearer:xoauth2"
        set smtp_authenticators = "oauthbearer:xoauth2"
        set imap_oauth_refresh_command = "mail-oauth"
        set smtp_oauth_refresh_command = "mail-oauth"
        set ssl_force_tls = yes

        # Gmail's folders; their names follow the account's language: with
        # Gmail in Italian they are "[Gmail]/Bozze", "[Gmail]/Cestino"
        set spool_file = "+INBOX"
        set postponed = "+[Gmail]/Drafts"
        set trash = "+[Gmail]/Trash"
        unset record # Gmail files sent mail by itself
        set imap_check_subscribed = yes
        set imap_keep_alive = 300
        set mail_check = 60

        set header_cache = "${config.xdg.cacheHome}/neomutt/headers/"
        set message_cache_dir = "${config.xdg.cacheHome}/neomutt/messages/"

        # Newest thread first, a sidebar with the folders
        set use_threads = threads
        set sort = reverse-last-date
        set sort_aux = last-date-received
        set sidebar_visible = yes
        set sidebar_short_path = yes
        set sidebar_folder_indent = yes
        set mail_check_stats = yes
        set sidebar_format = "%D%* %?N?%N/?%S"

        # Reading: plain text first, HTML-only mail shown as text
        alternative_order text/plain text/enriched text/html
        auto_view text/html
        set mailcap_path = "${pkgs.writeText "mailcap" ''
          text/html; ${pkgs.w3m}/bin/w3m -dump -T text/html -I %{charset} -O utf-8 %s; copiousoutput; nametemplate=%s.html
        ''}"
        set pager_index_lines = 8
        set pager_stop = yes
        set mime_forward = ask-no
        set fast_reply = yes
        set include = yes
        set forward_quote = yes

        # Vim keys (j/k, gg/G...), as everywhere else here
        source ${config.programs.neomutt.package}/share/doc/neomutt/vim-keys/vim-keys.rc
        # after it: it makes Enter in the index reply to the list
        bind index <return> display-message
        # The sidebar: B shows or hides it, Ctrl+J/K move, Ctrl+O opens
        bind index,pager B sidebar-toggle-visible
        bind index,pager \Cj sidebar-next
        bind index,pager \Ck sidebar-prev
        bind index,pager \Co sidebar-open

      '';

      # The system palette (palette.nix), in exact 24-bit colours, which
      # NeoMutt only takes when the terminal's terminfo says it has them:
      # the wrapper below loads this file in foot, as TERM=foot-direct
      xdg.configFile."neomutt/colors.rc".text = ''
        set color_directcolor = yes
        color normal default default
        color indicator ${hex colors.text} ${hex colors.accent}
        color status ${hex colors.textSecondary} ${hex colors.bgSecondary}
        color tree ${hex colors.textMuted} default
        color index ${hex colors.accentLight} default ~N
        color index ${hex colors.warningText} default ~F
        color index ${hex colors.textMuted} default ~D
        color sidebar_new ${hex colors.accentLight} default
        color sidebar_highlight ${hex colors.text} ${hex colors.bgSecondary}
        color sidebar_divider ${hex colors.borderHeavy} default
        color hdrdefault ${hex colors.textMuted} default
        color header ${hex colors.accentLight} default "^(From|Subject):"
        color quoted ${hex colors.textMutedStrong} default
        color quoted1 ${hex colors.textMuted} default
        color signature ${hex colors.textPlaceholder} default
        color attachment ${hex colors.info} default
        color error ${hex colors.dangerText} default
        color message ${hex colors.textSecondary} default
        color search ${hex colors.bg} ${hex colors.warning}
        color body ${hex colors.accentLight} default "(https?|ftp)://[^ >)]+"
      '';

      # In the launcher (Super+Space), in a terminal
      xdg.desktopEntries.neomutt = {
        name = "NeoMutt";
        genericName = "Email (terminal)";
        exec = "neomutt";
        terminal = true;
        icon = "mail-client";
        categories = [
          "Network"
          "Email"
        ];
      };
    };
}
