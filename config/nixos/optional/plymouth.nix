{
  config,
  pkgs,
  ...
}: {
  # Only show plymouth
  boot = {
    consoleLogLevel = 0;
    kernelParams = ["quiet"];

    plymouth = {
      enable = true;
      theme = "fymyte";
      themePackages = [pkgs.plymouth-theme-fymyte];
    };
  };
}
