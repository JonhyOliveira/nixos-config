# Extra partition on the Kingston SSD (sda4, label "data", ~744 GB).
{ ... }:
{
  fileSystems."/data" = {
    device = "/dev/disk/by-label/data";
    fsType = "ext4";
    options = [ "nofail" ];   # boot even if the partition is missing
  };
  systemd.tmpfiles.rules = [ "d /data/backups 0750 joaooliv users -" ];
}
