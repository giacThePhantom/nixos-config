# Lightweight GUI apps and file associations; AppImages run like on any Linux.
{ config, inputs, ... }:
let
  inherit (config) colors fonts;
in
{
  flake.modules.nixos.apps =
    { pkgs, ... }:
    {
      # AppImages (downloaded apps, often from university or vendor sites):
      # run them directly, `./App.AppImage`, or from Thunar
      programs.appimage = {
        enable = true;
        binfmt = true;
      };

      # Thunar, the GUI file manager (GTK 3, so it wears the palette). Right
      # click > Extract here / Compress (archive plugin with xarchiver); USB
      # drives mount when plugged in (volman). gvfs gives it the trash and
      # mounting without root, tumbler the thumbnails.
      programs.thunar = {
        enable = true;
        plugins = with pkgs; [
          thunar-archive-plugin
          thunar-volman
        ];
      };
      services.gvfs.enable = true;
      services.tumbler.enable = true;
      environment.systemPackages = [ pkgs.xarchiver ];
    };

  flake.modules.homeManager.apps =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      c = colors;
    in
    {
      home.packages = [
        # Upstream v0.8.1 ships a stale pnpm dependency hash; drop this override
        # once a release fixes it.
        (inputs.rencal.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
          pnpmDeps = old.pnpmDeps.overrideAttrs {
            outputHash = "sha256-7A4skNohokIWHI4AjTZJCwWHzL8AYvf3GeqfkQjwwpU=";
          };
        }))
        # Video calls. Its `zoom` command loses to the script of the same name
        # (scripts/zoom.sh), which sets Zoom up for screen sharing; the menu
        # entry runs `zoom` too.
        (lib.lowPrio pkgs.zoom-us)
        # Telegram, the official Qt 6 client (Qt 6 is already in the system)
        pkgs.telegram-desktop
        # Spotify comes from programs.spicetify (theme/apps.nix)
      ];

      programs.mpv = {
        enable = true;
        config = {
          hwdec = "auto-safe";
          vo = "gpu-next";
          profile = "high-quality";
          keep-open = "yes";
          # On-screen display (seek bar, volume...) in the palette
          osd-color = "#${c.text}";
          osd-border-color = "#${c.bg}";
        };
      };

      programs.imv = {
        enable = true;
        settings.options.background = c.bg;
      };

      # Discord, as Vesktop: a Discord client with Vencord built in, which it
      # downloads fresh itself. Vencord patched into the official client
      # (pinned by nixpkgs) broke at startup whenever Discord changed its code;
      # Vesktop also shares the screen with audio on Wayland. Its colours are in
      # theme/apps.nix.
      programs.vesktop = {
        enable = true;
        # Vesktop rewrites the file when settings change in its window
        mutableSettings = true;
        settings = {
          # No tray here: closing the window quits, as for every other app
          tray = false;
          minimizeToTray = false;
          # Updates come with the system's
          checkUpdates = false;
        };
      };

      programs.zathura = {
        enable = true;
        options = {
          font = "${fonts.ui} 11";
          recolor = true;
          selection-clipboard = "clipboard";
          default-bg = "#${c.bg}";
          default-fg = "#${c.text}";
          statusbar-bg = "#${c.bgCard}";
          statusbar-fg = "#${c.text}";
          inputbar-bg = "#${c.bgCard}";
          inputbar-fg = "#${c.text}";
          recolor-lightcolor = "#${c.bg}";
          recolor-darkcolor = "#${c.text}";
          highlight-color = "rgba(0,96,240,0.4)"; # --accent-glow
          highlight-active-color = "rgba(102,212,245,0.5)"; # --accent-light
        };
      };

      xdg = {
        enable = true;
        userDirs = {
          enable = true;
          createDirectories = true;
          # Folders a desktop without icons or file sharing never uses: no
          # Desktop (the XDG way to say so is pointing it at home), Public
          # or Templates. Documents, Downloads, Music, Pictures, Videos stay.
          desktop = config.home.homeDirectory;
          publicShare = null;
          templates = null;
        };
        # Thunar's right-click actions. Its default "Open Terminal Here" goes
        # through exo, which doesn't know foot; these use `term`. Managed here,
        # so Edit > Configure custom actions can't save changes: add them below.
        configFile."Thunar/uca.xml".text = ''
          <?xml version="1.0" encoding="UTF-8"?>
          <actions>
            <action>
              <icon>utilities-terminal</icon>
              <name>Open Terminal Here</name>
              <unique-id>term-here</unique-id>
              <command>term --working-directory=%f</command>
              <description>A terminal in this folder</description>
              <patterns>*</patterns>
              <directories/>
            </action>
            <action>
              <icon>system-file-manager</icon>
              <name>Open in lf</name>
              <unique-id>lf-here</unique-id>
              <command>term --working-directory=%f lf</command>
              <description>This folder in lf, the terminal file manager</description>
              <patterns>*</patterns>
              <directories/>
            </action>
          </actions>
        '';
        mimeApps = {
          enable = true;
          defaultApplications = {
            "x-scheme-handler/rencal" = "renCal.desktop"; # calendar panel event links
            "application/pdf" = "org.pwmt.zathura.desktop";
            "image/png" = "imv.desktop";
            "image/jpeg" = "imv.desktop";
            "image/gif" = "imv.desktop";
            "image/webp" = "imv.desktop";
            "video/mp4" = "mpv.desktop";
            "video/x-matroska" = "mpv.desktop";
            "video/webm" = "mpv.desktop";
            "audio/mpeg" = "mpv.desktop";
            "audio/flac" = "mpv.desktop";
            "text/html" = "firefox.desktop";
            "x-scheme-handler/http" = "firefox.desktop";
            "x-scheme-handler/https" = "firefox.desktop";
            "inode/directory" = "thunar.desktop";
          };
        };
      };
    };
}
