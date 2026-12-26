{bg, ...}: {
  programs.noctalia = {
    enable = true;
    settings = {
      wallpaper = {
        enabled = true;
        default.path = bg;
      };

      shell.animation.enabled = false;
      shell.launcher.providers.session.global = true;

      shell.launcher.dmenu.entry.bib = let
        libpath = "/home/mikidep/Documents/JabRef";
      in {
        global = true;
        command = "ls -1 --quoting-style literal ${libpath} | grep '\.pdf$'";
        exec = ''xdg-open "${libpath}/{selection}"'';
      };

      audio = {
        enable_overdrive = true;
        enable_notification_sounds = false;
      };

      notification = {
        max_visible = 1;
        offset_x = 5;
        offset_y = 5;
        monitors = ["eDP-1"];
      };

      notification.filter.telegram = {
        enabled = true;
        match = "telegram";
        # match_content = ".*"
        override_duration = 3000;
      };

      shell.screenshot = {
        save_to_file = false;
      };

      bar.default = {
        position = "bottom";
        capsule = false;
        radius = 0;
        margin_ends = 0;

        start = ["workspaces"];
        center = ["active_window"];
        end = [
          "mem-mon"
          "disk-mon"
          "tray"
          "bluetooth"
          "network"
          "volume"
          "battery"
          "clock"
          "control-center"
        ];
      };
      widget = {
        mem-mon = {
          type = "sysmon";
          stat = "ram_pct";
        };
        disk-mon = {
          type = "sysmon";
          stat = "disk_used_pct";
        };
        tray.hide_passive = false;
        clock = {
          format = "%a %d %b %H:%M";
          vertical_format = "%H %M";
        };
        volume = {
          mute_color = "primary";
          hide_label_when_muted = true;
        };
        network.show_label = false;
      };
    };
  };
}
