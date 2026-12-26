{
  pkgs,
  lib,
  terminal,
  ...
}: {
  programs.umbriel.settings.keybinds = let
    movements = {
      l,
      r,
      u,
      d,
    }: {
      "Mod+${l}" = "window-focus-left";
      "Mod+${r}" = "window-focus-right";
      "Mod+${u}" = "window-focus-up";
      "Mod+${d}" = "window-focus-down";
      "Mod+Shift+${l}" = "window-swap-left";
      "Mod+Shift+${r}" = "window-swap-right";
      "Mod+Shift+${u}" = "window-swap-up";
      "Mod+Shift+${d}" = "window-swap-down";
      # TODO: make it wrap?
      "Ctrl+Alt+${l}" = "workspace-previous";
      "Ctrl+Alt+${r}" = "workspace-next";
      "Ctrl+Alt+${u}" = "output-focus-next";
      "Ctrl+Alt+${d}" = "output-focus-previous";
      "Ctrl+Alt+Shift+${l}" = "window-move-to-workspace-previous";
      "Ctrl+Alt+Shift+${r}" = "window-move-to-workspace-next";
      "Ctrl+Alt+Shift+${u}" = "window-move-to-output-previous";
      "Ctrl+Alt+Shift+${d}" = "window-move-to-output-next";
      "Ctrl+Mod+Shift+${l}" = "workspace-move-up";
      "Ctrl+Mod+Shift+${r}" = "workspace-move-down";
      "Ctrl+Mod+Shift+${u}" = "workspace-move-to-output-previous";
      "Ctrl+Mod+Shift+${d}" = "workspace-move-to-output-next";
    };
  in
    (movements {
      l = "H";
      r = "L";
      d = "J";
      u = "K";
    })
    // (movements {
      l = "Left";
      r = "Right";
      d = "Down";
      u = "Up";
    })
    // (let
      jq = lib.getExe pkgs.jq;
      get-last = ''umbriel workspaces --json | ${jq} .[-1].index'';
      workspace-new = ''umbriel msg workspace-switch --index `${get-last}`'';
      window-move-to-workspace-new = ''umbriel msg window-move-to-workspace --index `${get-last}`'';
    in {
      "Mod+Return" = "spawn ${terminal}";
      "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
      "Mod+Q" = "window-close";
      "Mod+F" = "window-toggle-maximize";
      "Ctrl+Alt+I" = "scratchpad-toggle IM";
      "Ctrl+Alt+N" = "spawn ${workspace-new}";
      "Ctrl+Alt+Shift+N" = "spawn ${window-move-to-workspace-new}";
      # "Mod+R" = "mode resize";
      "Print" = "spawn noctalia msg screenshot-fullscreen";
      "Mod+Print" = "spawn noctalia msg screenshot-window";
      "Shift+Print" = "spawn noctalia msg screenshot-region";
    })
    // (builtins.mapAttrs (_: action: {
        inherit action;
        allow_when_locked = true;
      }) {
        "XF86AudioRaiseVolume" = "spawn noctalia msg volume-up";
        "XF86AudioLowerVolume" = "spawn noctalia msg volume-down";
        "XF86AudioMute" = "spawn noctalia msg volume-mute";
        "XF86AudioPlay" = "spawn noctalia msg media toggle";
        "XF86AudioNext" = "spawn noctalia msg media next";
        "XF86AudioPrev" = "spawn noctalia msg media previous";
        "XF86MonBrightnessUp" = "spawn noctalia msg brightness-up";
        "XF86MonBrightnessDown" = "spawn noctalia msg brightness-down";
      });
}
