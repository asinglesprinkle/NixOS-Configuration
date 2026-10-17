{ ... }: {
  flake.nixosModules.virtualisation = { ... }: {
    # KVM/libvirt for the work VM (Ubuntu). Work's compliance tooling
    # (Kolide, CrowdStrike Falcon, disk encryption) lives inside the VM
    # because Falcon doesn't support NixOS.
    virtualisation.libvirtd.enable = true;
    programs.virt-manager.enable = true;
  };
}
