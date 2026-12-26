{
  inputs,
  terminal,
  ...
}: {
  imports = [
    inputs.umbriel.homeModules.default
    ./keybinds.nix
  ];

  programs.umbriel.enable = true;
  programs.umbriel.settings = {
    general.autostart = [
      "noctalia"
      "firefox"
      "${terminal}"
      "whatsapp"
      "XDG_CURRENT_DESKTOP=GNOME Telegram"
    ];
    layout = rec {
      mode = "dwindle";
      gap = 4;
      struts = {
        top = -gap;
        bottom = -gap + 2;
        left = -gap;
        right = -gap;
      };
    };
    output.eDP-1 = {
      scale = 1.25;
      workspace_axis = "horizontal";
    };
    input.keyboard = {
      layout = "it";
      options = "caps:swapescape";
      numlock_toggle = true;
    };
    appearance = {
      border_width = 1;
      corner_radius = 4;
    };
    scratchpad = [
      {
        name = "IM";
        layout.mode = "dwindle";
      }
    ];
    window_rule = [
      {
        match.title = "whatsapp";
        default_scratchpad = "IM";
      }
      {
        match.app_id = "telegram";
        default_scratchpad = "IM";
      }
      {
        match.is_maximized = true;
        border_width = 4;
      }
      {
        match.is_only_window = true;
        border_width = 0;
        outer_border_width = 0;
      }
    ];
    events = {
      lid_close = "umbriel msg output-disable eDP-1";
      lid_open = "umbriel msg output-enable eDP-1";
    };
  };
}
