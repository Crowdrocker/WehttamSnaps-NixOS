{ pkgs, ... }:
{
  programs.firefox.enable = true;
  programs.gpu-screen-recorder.enable = true;

  environment.systemPackages = with pkgs; [
    darktable rawtherapee gimp krita inkscape pkgsRocm.blender kdePackages.kdenlive
    imagemagick ffmpeg vlc wf-recorder
    (mpv.override { scripts = [ mpvScripts.mpris ]; })
    thunderbird signal-desktop qbittorrent nautilus yt-dlp translate-shell
    (tesseract.override {
      enableLanguages = [
        "eng" "spa" "rus"
        "jpn" "jpn_vert"
        "chi_sim" "chi_sim_vert"
        "chi_tra" "chi_tra_vert"
      ];
    })
  ];
}
