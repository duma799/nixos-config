{ lib, ... }:
{
  system.stateVersion = "26.05";

  aurora = {
    desktop = "kde";

    imageLayout = lib.mkForce {
      rootUUID = "2b1aae23-9bc7-4d5e-9cbd-6d756e65f137";
      bootUUID = "82bb01d5-744c-45ca-a78e-6767b78dd29b";
      efiUUID = "6B27-B71D";
      perInstallDevices = true;
    };
  };
}
