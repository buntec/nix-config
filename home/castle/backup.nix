# Daily `castle backup` (restic) on macOS: to the remote repo, and also to the
# SSD repo when that drive is mounted. The remote repo's URL and secrets come
# from the login Keychain (service `castle-backup`, accounts
# RESTIC_REPOSITORY, RESTIC_PASSWORD, AWS_ACCESS_KEY_ID,
# AWS_SECRET_ACCESS_KEY), so nothing about it is in this public repo. Logs go to
# ~/Library/Logs/castle/backup.log. Run it by hand with `castle-backup`, or
# `launchctl kickstart gui/$(id -u)/com.castle.backup`.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  castle = lib.getExe config.programs.castle.package;
  logDir = "${config.home.homeDirectory}/Library/Logs/castle";

  castle-backup = pkgs.writeShellApplication {
    name = "castle-backup";
    runtimeInputs = [
      pkgs.restic
      pkgs.coreutils
    ];
    text = ''
      secret() { /usr/bin/security find-generic-password -s castle-backup -a "$1" -w; }
      remote="$(secret RESTIC_REPOSITORY)"
      ssd=/Volumes/RESTIC/restic

      export RESTIC_PASSWORD_COMMAND="/usr/bin/security find-generic-password -s castle-backup -a RESTIC_PASSWORD -w"
      AWS_ACCESS_KEY_ID="$(secret AWS_ACCESS_KEY_ID)"
      AWS_SECRET_ACCESS_KEY="$(secret AWS_SECRET_ACCESS_KEY)"
      export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY

      repos=("$remote")
      if [ -d "$ssd" ]; then
        repos+=("$ssd")
      else
        echo "$ssd not mounted, skipping it"
      fi

      failed=()
      for repo in "''${repos[@]}"; do
        echo "== $(date -Iseconds) castle backup to $repo"
        if ! RESTIC_REPOSITORY="$repo" ${castle} backup; then
          failed+=("$repo")
        fi
      done
      echo "== $(date -Iseconds) done"

      if [ ''${#failed[@]} -gt 0 ]; then
        /usr/bin/osascript -e "display notification \"Failed: ''${failed[*]}. See ~/Library/Logs/castle/backup.log\" with title \"castle backup failed\""
        exit 1
      fi
    '';
  };
in
{
  home.packages = [ castle-backup ];

  launchd.agents.castle-backup = {
    enable = true;
    config = {
      Label = "com.castle.backup";
      ProgramArguments = [ (lib.getExe castle-backup) ];
      # Daily at 13:00; a run missed while asleep starts on wake.
      StartCalendarInterval = [
        {
          Hour = 13;
          Minute = 0;
        }
      ];
      Nice = 10;
      LowPriorityIO = true;
      StandardOutPath = "${logDir}/backup.log";
      StandardErrorPath = "${logDir}/backup.log";
    };
  };

  # launchd does not create the log's directory.
  home.activation.castleBackupLogs =
    lib.hm.dag.entryBetween [ "setupLaunchAgents" ] [ "writeBoundary" ]
      ''
        run mkdir -p ${lib.escapeShellArg logDir}
      '';
}
