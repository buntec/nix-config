# Daily `castle backup` (restic) on macOS: to the remote repo, and also to the
# SSD repo when that drive is mounted. It backs up the default store and every
# other castle store in ~/.local/share/castle; those snapshots are also tagged
# with the store's directory name. As the repo holds several stores, restore
# with `castle restore --snapshot ID`, after checking the snapshot's path in
# `restic snapshots --tag castle`. The remote repo's URL and secrets come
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

      # The default store, plus every other castle store beside it (hidden
      # ones too), each tagged with its directory name so restic can list it
      # on its own. Every run names its store with --store, so CASTLE_STORE or
      # the config file can't make the job back up another store in its place.
      base="${config.home.homeDirectory}/.local/share/castle"
      stores=("$base/store")
      shopt -s dotglob nullglob
      for marker in "$base"/*/castle-store.json; do
        dir="$(dirname "$marker")"
        if [ "$dir" != "$base/store" ]; then
          stores+=("$dir")
        fi
      done
      shopt -u dotglob nullglob

      failed=()
      for repo in "''${repos[@]}"; do
        for store in "''${stores[@]}"; do
          if [ "$store" = "$base/store" ]; then
            args=(--store "$store" backup)
          else
            args=(--store "$store" backup -- --tag "$(basename "$store")")
          fi
          echo "== $(date -Iseconds) castle backup of $store to $repo"
          if ! RESTIC_REPOSITORY="$repo" ${castle} "''${args[@]}"; then
            failed+=("$(basename "$store") -> $repo")
          fi
        done
      done
      echo "== $(date -Iseconds) done"

      if [ ''${#failed[@]} -gt 0 ]; then
        # The message goes in as an argument, never into the AppleScript
        # source, so quotes in store names or repo URLs can't break it.
        /usr/bin/osascript \
          -e 'on run argv' \
          -e 'display notification (item 1 of argv) with title "castle backup failed"' \
          -e 'end run' \
          "Failed: ''${failed[*]}. See ~/Library/Logs/castle/backup.log"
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
