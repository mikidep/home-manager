{
  pkgs,
  lib,
  bg,
  terminal,
  ...
}: let
  update-lid =
    pkgs.writeShellScript
    "update-lid"
    ''
      if grep -q open /proc/acpi/button/lid/LID/state; then
          swaymsg output eDP-1 enable
      else
          swaymsg output eDP-1 disable
      fi
    '';
in {
  imports = [
    ./portal.nix # not sure why disabling this breaks dark theme
    ./overlay.nix
  ];

  home.packages = with pkgs; [
    swaybg
    swaynotificationcenter
    sway-contrib.grimshot
  ];

  wayland.windowManager.sway = let
    noctalia-launcher = "noctalia-shell ipc call launcher toggle";
  in {
    enable = true;
    # using system config executable otherwise
    # it comes unwrapped and portals break
    package = null;
    systemd.enable = true;

    config = {
      input."*" = {
        xkb_layout = "it";
        xkb_numlock = "enabled";
        xkb_options = "caps:swapescape";
        tap = "enabled";
        tap_button_map = "lrm";
      };

      input."9114:33012:KMK_Keyboards_PicoDox_Keyboard" = {
        xkb_layout = "us(altgr-intl)";
        xkb_options = "''";
      };

      input."1452:592:Apple_Inc._Apple_Keyboard" = {
        xkb_options = "altwin:swap_lalt_lwin,caps:swapescape";
      };

      keybindings =
        (
          let
            swayws = lib.getExe pkgs.swayws;
            sway-workspace = lib.getExe' pkgs.sway-workspace "sway-workspace";
            movements = {
              left,
              right,
              up,
              down,
            }: {
              "Mod4+${left}" = "focus prev";
              "Mod4+${right}" = "focus next";
              "Mod4+${up}" = "focus parent";
              "Mod4+${down}" = "focus child";
              "Mod4+Shift+${left}" = "move left";
              "Mod4+Shift+${right}" = "move right";
              "Mod4+Shift+${up}" = "move up";
              "Mod4+Shift+${down}" = "move down";
              "Ctrl+Alt+${left}" = "workspace prev_on_output";
              "Ctrl+Alt+${right}" = "workspace next_on_output";
              "Ctrl+Alt+${up}" = "exec ${sway-workspace} prev-output";
              "Ctrl+Alt+${down}" = "exec ${sway-workspace} next-output";
              "Ctrl+Alt+Shift+${left}" = "move container to workspace prev_on_output, workspace prev_on_output;";
              "Ctrl+Alt+Shift+${right}" = "move container to workspace next_on_output, workspace next_on_output;";
              "Ctrl+Alt+Shift+${up}" = "exec ${sway-workspace} --move prev-output";
              "Ctrl+Alt+Shift+${down}" = "exec ${sway-workspace} --move next-output";
              # Does not work, TODO: why?
              "Ctrl+Mod4+Shift+${left}" = "exec ${swayws} swap current prev";
              "Ctrl+Mod4+Shift+${right}" = "exec ${swayws} swap current next";
            };
          in
            (movements {
              left = "H";
              right = "L";
              down = "J";
              up = "K";
            })
            // (movements {
              left = "Left";
              right = "Right";
              down = "Down";
              up = "Up";
            })
        )
        // (
          let
            sway-nw = lib.getExe pkgs.sway-new-workspace;
            unmute = "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0";
            grimshot = lib.getExe pkgs.sway-contrib.grimshot;
            brightnessctl = lib.getExe pkgs.brightnessctl;
          in {
            "Ctrl+Alt+N" = "exec ${sway-nw} open";
            "Ctrl+Alt+Shift+N" = "exec ${sway-nw} move";
            "Mod4+space" = "exec ${noctalia-launcher}";
            "Mod4+V" = "layout toggle all";
            "Mod4+S" = "split toggle";
            "Mod4+Q" = "kill";
            "Mod4+Return" = "exec ${terminal}";
            "Mod4+R" = "mode resize";
            "Mod4+F" = "fullscreen toggle";
            "Shift+Mod4+F" = "floating toggle";

            "Print" = "exec ${grimshot} copy anything";
            "Shift+Print" = "exec ${grimshot} copy output";
            "XF86AudioRaiseVolume" = "exec ${unmute}; exec wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+";
            "XF86AudioLowerVolume" = "exec ${unmute}; exec wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%-";
            "XF86MonBrightnessUp" = "exec ${brightnessctl} s +10%";
            "XF86MonBrightnessDown" = "exec ${brightnessctl} s 10%-";
            "XF86AudioMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          }
        );
      modes.resize = {
        "Escape" = "mode default";
        "L" = "resize grow width 10 px";
        "H" = "resize shrink width 10 px";
      };
      output = {
        "*" = {
          bg = "${bg} center #000000";
        };
        "Dell Inc. DELL P2719HC H5F9QS2" = {
          scale = "1";
        };
        "Dell Inc. DELL S2721D DTNDP43" = {
          scale = "1.25";
        };
        "LG Electronics LG HDR 4K 0x0007B5E8" = {
          scale = "2";
        };
        "eDP-1" = {
          scale = "1.25";
        };
      };

      window.titlebar = false;

      assigns = {
        "20: IM" = [
          {title = "whatsapp";}
          {app_id = "telegram";}
        ];
      };
      menu = noctalia-launcher;
      modifier = "Mod4";

      bars = [];

      gaps = {
        inner = 3;
        smartGaps = true;
        smartBorders = "on";
      };

      focus = {
        followMouse = false;
        newWindow = "urgent";
      };
      startup = [
        {
          command = update-lid.outPath;
          always = true;
        }
        {
          command = let
            src = pkgs.fetchFromGitHub {
              owner = "giuseppe-dandrea";
              repo = "i3-switch-if-workspace-empty";
              rev = "8c033c1";
              hash = "sha256-26AdZPUQA9hZjjoqduBP6i7EtbtKWBTkOwIG2bJlxIc=";
            };
            python-i3ipc = lib.getExe (pkgs.python312.withPackages (p: [p.i3ipc]));
          in "${python-i3ipc} ${src}/i3-switch-if-workspace-empty";
          always = true;
        }
      ];
    };

    extraConfig = ''
      bindswitch lid:on  exec ${update-lid}
      bindswitch lid:off exec ${update-lid}

      bindsym --whole-window BTN_BACK nop
      bindsym --whole-window --release BTN_BACK nop
      bindsym --whole-window BTN_FORWARD nop
      bindsym --whole-window --release BTN_FORWARD nop
      bindsym --whole-window BTN_SIDE nop
      bindsym --whole-window --release BTN_SIDE nop
      bindsym --whole-window BTN_EXTRA nop
      bindsym --whole-window --release BTN_EXTRA nop

      exec noctalia-shell
      workspace 1
      exec firefox
      workspace 2
      exec ${terminal}
      exec XDG_CURRENT_DESKTOP=GNOME Telegram
      exec whatsapp
    '';
  };
}
