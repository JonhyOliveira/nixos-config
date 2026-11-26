# Every 5 minutes, send this machine's public IPv4/IPv6 to myserver (~/nixos-ip.txt there).
# Uses joaooliv's existing SSH key (~/.ssh/id_rsa), same as myserver-backup.
{ pkgs, ... }:
{
  systemd.services.report-public-ip = {
    description = "Report public IP to myserver";
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    path = with pkgs; [ coreutils curl openssh ];
    serviceConfig = {
      Type = "oneshot";
      User = "joaooliv";
    };
    script = ''
      set -eu
      v4=$(curl -4 -fsS --max-time 10 https://ifconfig.me || true)
      v6=$(curl -6 -fsS --max-time 10 https://ifconfig.me || true)
      if [ -z "$v4" ] && [ -z "$v6" ]; then
        echo "could not determine public IP" >&2
        exit 1
      fi
      printf 'ipv4=%s\nipv6=%s\nupdated=%s\n' "$v4" "$v6" "$(date -Is)" \
        | ssh -o BatchMode=yes -o ConnectTimeout=15 joaooliv@ssh.joaooliveira.xyz \
            'cat > ~/nixos-ip.txt.tmp && mv ~/nixos-ip.txt.tmp ~/nixos-ip.txt'
    '';
  };

  systemd.timers.report-public-ip = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*:0/5";  # every 5 minutes
      Persistent = true;
    };
  };
}
