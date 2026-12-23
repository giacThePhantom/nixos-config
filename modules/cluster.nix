# University and cluster life: SSH that asks for the password (or 2FA) once,
# remote directories as local ones, cloud storage, backups, VPN.
{
  flake.modules.nixos.cluster =
    { pkgs, ... }:
    {
      # University VPNs (Cisco AnyConnect, GlobalProtect, Pulse/Ivanti) in
      # NetworkManager: `nmtui`, or Super+Space > Setup > Network
      networking.networkmanager.plugins = [ pkgs.networkmanager-openconnect ];
    };

  flake.modules.homeManager.cluster =
    { pkgs, ... }:
    {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        # Your own hosts go in ~/.ssh/config.d/ (yours to edit), e.g.
        #   Host hpc
        #     HostName login.hpc.example.edu
        #     User yourname
        includes = [ "config.d/*" ];
        settings."*" = {
          # Log in once per host; ssh, scp, rsync and sshfs then reuse that
          # connection, and keep it 10 minutes after the last one closes
          ControlMaster = "auto";
          ControlPath = "~/.ssh/cm-%C";
          ControlPersist = "10m";
          # Keep idle sessions from being dropped by firewalls
          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;
          # Servers rarely know foot's terminfo, and tmux, zellij, vim and
          # less then fail ("missing or unsuitable terminal: foot"). foot
          # speaks xterm, and ssh sends TERM itself (no AcceptEnv needed).
          # A host in config.d/ can keep foot's with `SetEnv TERM=foot` after
          # `infocmp -x foot | ssh HOST -- tic -x -`.
          SetEnv.TERM = "xterm-256color";
        };
      };

      home.packages = with pkgs; [
        sshfs # `sshfs hpc:/scratch/me ~/hpc`: a cluster directory as a local one
        rclone # OneDrive/SharePoint, Google Drive, S3...: `rclone config`, then copy/sync/mount
        restic # encrypted, deduplicated backups, to a disk or any rclone remote
      ];
    };
}
