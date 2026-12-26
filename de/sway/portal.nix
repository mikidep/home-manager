{
  lib,
  pkgs,
  config,
  ...
}: {
  nixpkgs.overlays = [
    (_: prev: {
      xdg-desktop-portal-wlr = prev.xdg-desktop-portal-wlr.overrideAttrs (oldAttrs: {
        nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [prev.makeWrapper];
        buildInputs = oldAttrs.buildInputs ++ [prev.wmenu];
        postInstall = ''
          ${oldAttrs.postInstall or ""}
          wrapProgram $out/libexec/xdg-desktop-portal-wlr \
            --prefix PATH : ${lib.makeBinPath [prev.wmenu]}
        '';
      });
    })
  ];
  systemd.user = {
    services = {
      xdg-desktop-portal-wlr = {
        Service = {
          ExecStart = ["" "${pkgs.xdg-desktop-portal-wlr}/libexec/xdg-desktop-portal-wlr -l DEBUG"];
        };
      };
    };
  };
  home.packages = with pkgs; [slurp];
  xdg.portal = assert config.xdg.enable; {
    enable = true;
    config = {
      preferred = {
        default = ["gtk"];
        "org.freedesktop.impl.portal.Screenshot" = ["wlr"];
        "org.freedesktop.impl.portal.ScreenCast" = ["wlr"];
      };
    };
    extraPortals = with pkgs; [
      xdg-desktop-portal-wlr
      xdg-desktop-portal-gtk
    ];
    # TODO: wlr does not find rofi in PATH
    # most likely systemd sandboxing
  };
}
