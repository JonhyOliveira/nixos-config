# Nightly backup of myserver (home, JUtils data, database dumps) into ~/backups/myserver (restic).
# Scripts: /home/joaooliv/myserver-backup/{run.sh,server.sh}. Password: ~/.config/restic/myserver.pass
{ pkgs, ... }:
{
  systemd.services.myserver-backup = {
    description = "Back up myserver with restic";
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    path = with pkgs; [ bash coreutils gnugrep openssh restic restic-rest-server ];
    serviceConfig = {
      Type = "oneshot";
      User = "joaooliv";
      ExecStart = "/home/joaooliv/myserver-backup/run.sh";
      Nice = 10;
      IOSchedulingClass = "idle";
    };
  };

  systemd.timers.myserver-backup = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 04:00:00";
      Persistent = true;          # if nixos was off at 04:00, run at next boot
      RandomizedDelaySec = "15m";
    };
  };
}
