{ ... }:

{
  boot.supportedFilesystems = [ "ntfs" ];

  fileSystems."/mnt/LINUXDRIVE" = {
    device = "/dev/disk/by-uuid/2be94340-fe0c-464c-9afc-fde6ddc300cc";
    fsType = "ext4";
    options = [ "defaults" "nofail" "x-gvfs-show" ];
  };

  fileSystems."/mnt/GAMEDRIVE" = {
    device = "/dev/disk/by-uuid/3f996c97-b699-4208-b9fc-1a64bc65b478";
    fsType = "ext4";
    options = [ "defaults" "nofail" "x-gvfs-show" ];
  };

  fileSystems."/mnt/EXTRA1TB" = {
    device = "/dev/disk/by-uuid/d3283959-c9d3-494a-b832-72f961ea7a92";
    fsType = "ext4";
    options = [ "defaults" "nofail" "x-gvfs-show" ];
  };

  fileSystems."/mnt/512GB" = {
    device = "/dev/disk/by-uuid/47780A83503AF675";
    fsType = "ntfs-3g";
    options = [ "rw" "uid=1000" "gid=100" "dmask=022" "fmask=133" "nofail" "x-gvfs-show" ];
  };

  fileSystems."/mnt/WettamSnapsMain" = {
    device = "/dev/disk/by-uuid/2C66D88566D850E6";
    fsType = "ntfs-3g";
    options = [ "rw" "uid=1000" "gid=100" "dmask=022" "fmask=133" "nofail" "x-gvfs-show" ];
  };
}
