{ pkgs, ... }: {
  services.ollama = {
    enable = true;

    # Choose only one:
    package = pkgs.ollama-rocm; # AMD
    # package = pkgs.ollama-cuda;  # NVIDIA
    # package = pkgs.ollama-vulkan;
    # package = pkgs.ollama-cpu;

    # Optional:
    # loadModels = [ "llama3.2:3b" ];
  };
}
