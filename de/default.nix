{
  pkgs,
  lib,
  config,
  ...
}: let
  bg = let
    convert = "${pkgs.imagemagick}/bin/convert";
    font = "${pkgs.iosevka}/share/fonts/truetype/Iosevka-ExtendedMediumItalic.ttf";
    drv = pkgs.runCommand "desktop-bg.png" {} ''
      ${convert} -font ${font} \
        -background black \
        -fill white \
        -pointsize 24 \
        -gravity center \
        -size 1920x1080 \
        label:"oh no, not you again!" $out
    '';
  in
    drv.outPath;
  # could this be refactored using xdg terminal?
  terminal = assert config.programs.foot.enable; "foot";
in {
  imports = [
    ./sway
    ./noctalia.nix
    ./umbriel
    ./firefox
  ];
  _module.args = {
    inherit bg terminal;
  };
  home.packages = with pkgs; [
    wl-clipboard
    gnome-calculator
    chromium
    telegram-desktop
    gimp
    vlc
    jabref
    feh
    signal-desktop
    qpwgraph
    audacity
    (
      pkgs.writeShellApplication {
        name = "whatsapp";
        runtimeInputs = with pkgs; [chromium];
        text = ''chromium --ozone-platform-hint=auto --app="https://web.whatsapp.com/"'';
      }
    )
  ];

  # i18n.inputMethod = {
  #   enabled = null;
  #   fcitx5.addons = with pkgs; [
  #     fcitx5-gtk
  #     kdePackages.fcitx5-qt
  #     kdePackages.fcitx5-chinese-addons
  #   ];
  # };

  programs.zathura = {
    enable = true;
    options = {
      adjust-open = "width";
      highlight-active-color = "rgba(0,188,0,0.2)";
      highlight-color = "rgba(159,251,0,0.2)";
      selection-clipboard = "clipboard";
    };
  };

  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "JuliaMono Nerd Font:size=13.5";
        letter-spacing = -1;
        pad = "0x0 center";
        include = "${pkgs.foot.themes}/share/foot/themes/kitty";
      };
      bell.urgent = true;
    };
  };

  systemd.user.startServices = true;

  # systemd.user.sessionVariables = {
  #   GTK_IM_MODULE = "fcitx5";
  #   QT_IM_MODULE = "fcitx5";
  # };

  services.udiskie.enable = true;

  programs.rofi = {
    enable = true;
    theme = "solarized";
    settings.modes = let
      mkMode = {
        name,
        path,
      }: "${name}:${path}";
    in [
      "run"
      "drun"
      "combi"
      "calc"
      (mkMode {
        name = "pm";
        path = lib.getExe pkgs.rofi-power-menu;
      })
      (mkMode {
        name = "bib";
        path = let
          libpath = "/home/mikidep/Documents/JabRef";
          rofi-bib = pkgs.writeShellScript "rofi-bib" ''
            if [ $# -eq 1 ]; then
              coproc (xdg-open "${libpath}/$1")
              exit 0
            else
              ls -1 --quoting-style literal ${libpath} | grep '\.pdf$'
            fi
          '';
        in "${rofi-bib}";
      })
    ];
    plugins = [
      pkgs.rofi-calc
    ];
  };

  xdg = {
    enable = true;

    configFile = {
      "pipewire/pipewire-pulse.conf.d/switch-on-connect.conf".text = ''
        pulse.cmd = [
            { cmd = "load-module" args = "module-switch-on-connect" }
        ]
      '';
    };

    dataFile = {
      "TelegramDesktop/tdata/shortcuts-custom.json".text =
        builtins.toJSON
        (map (l: {
            command = builtins.elemAt l 0;
            keys = builtins.elemAt l 1;
          }) [
            ["next_chat" "ctrl+tab"]
            ["previous_chat" "ctrl+shift+tab"]
            [null "alt+up"]
            [null "alt+down"]
          ]);
    };

    desktopEntries.whatsapp = {
      type = "Application";
      name = "WhatsApp";
      comment = "Launch WhatsApp";
      icon = pkgs.fetchurl {
        url = "https://upload.wikimedia.org/wikipedia/commons/thumb/6/6b/WhatsApp.svg/240px-WhatsApp.svg.png";
        hash = "sha256-ZbTuq5taAsRvdfJqvqw8cqR5z4/Ogpt/nEb1npp/l4U=";
      };
      exec = ''whatsapp'';
      terminal = false;
    };
    desktopEntries.feh = {
      type = "Application";
      name = "Feh";
      comment = "Launch Feh";
      exec = "${lib.getExe pkgs.feh} %U";
      terminal = false;
    };
    desktopEntries.yazi = {
      type = "Application";
      name = "Yazi";
      comment = "Launch Yazi";
      exec =
        assert config.programs.yazi.enable;
        assert config.programs.foot.enable; "foot --hold yazi %U";
      terminal = false;
    };
    mimeApps = {
      enable = true;
      defaultApplications = let
        constVals = ks: v: lib.attrsets.genAttrs ks (lib.trivial.const v);
      in
        {
          "application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";
          "inode/directory" = "yazi.desktop";
        }
        // (constVals [
          "x-scheme-handler/http"
          "x-scheme-handler/https"
          "text/html"
          "application/x-extension-htm"
          "application/x-extension-html"
          "application/x-extension-shtml"
          "application/xhtml+xml"
          "application/x-extension-xhtml"
          "application/x-extension-xht"
        ] "firefox.desktop")
        // (constVals (map (s: "image/" + s) [
          "jpeg"
          "png"
          "gif"
          "tiff"
          "bmp"
        ]) "feh.desktop");
    };
  };
}
