{ pkgs, ... }: {
  services.ollama = {
    enable = true;

    # Choose only one:
    package = pkgs.ollama-rocm; # AMD
    # package = pkgs.ollama-cuda;  # NVIDIA
    # package = pkgs.ollama-vulkan;
    # package = pkgs.ollama-cpu;

    environmentVariables = {
      HSA_OVERRIDE_GFX_VERSION = "11.0.0";
    };

    # Optional:
    # loadModels = [ "llama3.2:3b" ];
  };
}
