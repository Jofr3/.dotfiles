# Keyboard mouse buttons through ydotool on the niri desktops. Super+A is the
# left button and Super+S the right one: tap to click, hold to drag.
#
# niri turns Mod+click into an interactive window move/resize. Releasing Super
# from the virtual device cannot undo that (libinput only reports the last
# release across the seat), so the mouse modifier is moved to ISO Level 5
# Shift, which neither layout has. Keybindings are written as Super+, not
# Mod+, so they are unaffected.
{
  flake.modules.nixos.desktop = {
    programs.ydotool.enable = true;
    users.users.jofre.extraGroups = [ "ydotool" ];
  };

  flake.modules.homeManager.desktop =
    { pkgs, lib, ... }:
    let
      # Talks to ydotoold's socket directly (raw input_event datagrams), which
      # is what the ydotool client does, so one process can send a sequence.
      keyboardMouse = pkgs.writers.writePython3Bin "keyboard-mouse" { } ''
        import fcntl
        import glob
        import os
        import socket
        import struct
        import sys
        import time

        EV_SYN, EV_KEY = 0, 1
        BUTTONS = {"left": 0x110, "right": 0x111}
        KEY_MAX = 0x2FF
        EVIOCGKEY = (2 << 30) | ((KEY_MAX // 8 + 1) << 16) | (ord("E") << 8) | 0x18

        sock = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
        sock.connect("/run/ydotoold/socket")


        def emit(type_, code, value):
            sock.send(struct.pack("llHHi", 0, 0, type_, code, value))


        def syn():
            emit(EV_SYN, 0, 0)


        def open_devices():
            fds = []
            for path in glob.glob("/dev/input/event*"):
                try:
                    fds.append(os.open(path, os.O_RDONLY | os.O_NONBLOCK))
                except OSError:
                    pass
            return fds


        def is_held(fds, key):
            # Whether key is down on any input device.
            size = KEY_MAX // 8 + 1
            for fd in fds:
                try:
                    state = fcntl.ioctl(fd, EVIOCGKEY, bytes(size))
                except OSError:
                    continue
                if state[key // 8] & (1 << (key % 8)):
                    return True
            return False


        def press(button, key):
            # niri only runs binds on key press, so hold the button down until
            # the bound key is physically released, read from evdev (the user
            # is in the input group). A tap is a click, a hold is a drag.
            fds = open_devices()
            emit(EV_KEY, BUTTONS[button], 1)
            syn()
            deadline = time.monotonic() + 600
            while is_held(fds, key) and time.monotonic() < deadline:
                time.sleep(0.01)
            emit(EV_KEY, BUTTONS[button], 0)
            syn()


        press(sys.argv[1], int(sys.argv[2]))
      '';

      # key is the evdev code of the bound letter, watched for release.
      press = button: key: {
        _props.repeat = false;
        spawn = [
          (lib.getExe keyboardMouse)
          button
          (toString key)
        ];
      };
    in
    {
      wayland.windowManager.niri.settings.input.mod-key = "ISO_Level5_Shift";

      wayland.windowManager.niri.settings.binds = {
        "Super+A" = press "left" 30; # KEY_A
        "Super+S" = press "right" 31; # KEY_S
      };
    };
}
