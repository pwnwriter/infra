# RTX 4060 Mobile (AD107M) alongside the Ryzen's Radeon 680M.
{ config, pkgs, ... }:
{
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    nvidia = {
      package = config.boot.kernelPackages.nvidiaPackages.stable;
      modesetting.enable = true;
      # Ada, so the open modules are the supported path
      open = true;
      nvidiaSettings = true;
      powerManagement.enable = false;
      # driver stays resident, so CUDA jobs skip init
      nvidiaPersistenced = true;

      # iGPU drives the desktop; the 4060 is used on demand via `nvidia-offload`
      # and is always fully available to CUDA.
      prime = {
        offload = {
          enable = true;
          enableOffloadCmd = true;
        };
        amdgpuBusId = "PCI:116:0:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };

    nvidia-container-toolkit.enable = true;
  };

  # lets pip-installed wheels (torch, jax) find the system CUDA libs
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    cudaPackages.cudatoolkit
    cudaPackages.cudnn
    nvtop
  ];
}
