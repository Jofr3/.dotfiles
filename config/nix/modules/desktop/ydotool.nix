# Keyboard mouse control through ydotool on the niri desktops.
# Super+U/I/O/P moves the cursor left/down/up/right, speeding up the longer it
# is held; two keys at once move diagonally, Ctrl moves faster. Super+A is the left button
# and Super+S the right one: tap to click, hold to drag.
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
        import math
        import os
        import socket
        import struct
        import sys
        import time

        EV_SYN, EV_KEY, EV_REL = 0, 1, 2
        REL_X, REL_Y = 0, 1
        KEY_U, KEY_I, KEY_O, KEY_P = 22, 23, 24, 25
        KEY_SUPER = (125, 126)
        # ctrl:nocaps turns CapsLock into Ctrl, so watch it as well.
        KEY_CTRL = (29, 97, 58)
        DIRECTIONS = {KEY_U: (-1, 0), KEY_I: (0, 1), KEY_O: (0, -1), KEY_P: (1, 0)}

        # Glide speed in px/s: starts slow, eases up to the top speed over
        # RAMP seconds of holding, Ctrl multiplies it.
        START_SPEED = 300
        TOP_SPEED = 2400
        RAMP = 1.0
        CTRL_BOOST = 3
        HZ = 120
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


        def held_keys(fds):
            # Union of the pressed-key bitmaps of every input device.
            held = bytearray(KEY_MAX // 8 + 1)
            for fd in fds:
                try:
                    state = fcntl.ioctl(fd, EVIOCGKEY, bytes(len(held)))
                except OSError:
                    continue
                for i, byte in enumerate(state):
                    held[i] |= byte
            return held


        def is_held(held, key):
            return bool(held[key // 8] & (1 << (key % 8)))


        def glide():
            # niri only runs binds on key press, so one bound press starts this
            # loop and it follows the physical keys until they are released.
            # Later presses while it runs find the lock taken and exit.
            runtime = os.environ.get("XDG_RUNTIME_DIR", "/tmp")
            lock = open(os.path.join(runtime, "keyboard-mouse.lock"), "w")
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except OSError:
                return
            fds = open_devices()
            started = time.monotonic()
            last = started
            acc_x = acc_y = 0.0
            while True:
                held = held_keys(fds)
                if not any(is_held(held, k) for k in KEY_SUPER):
                    break
                vx = sum(d[0] for k, d in DIRECTIONS.items() if is_held(held, k))
                vy = sum(d[1] for k, d in DIRECTIONS.items() if is_held(held, k))
                if not any(is_held(held, k) for k in DIRECTIONS):
                    break
                now = time.monotonic()
                dt, last = now - last, now
                ramp = min((now - started) / RAMP, 1.0)
                speed = START_SPEED + (TOP_SPEED - START_SPEED) * ramp * ramp
                if any(is_held(held, k) for k in KEY_CTRL):
                    speed *= CTRL_BOOST
                norm = math.hypot(vx, vy)
                if norm:
                    acc_x += vx / norm * speed * dt
                    acc_y += vy / norm * speed * dt
                    dx, dy = int(acc_x), int(acc_y)
                    acc_x -= dx
                    acc_y -= dy
                    if dx:
                        emit(EV_REL, REL_X, dx)
                    if dy:
                        emit(EV_REL, REL_Y, dy)
                    if dx or dy:
                        syn()
                time.sleep(1 / HZ)


        def press(button, key):
            # niri only runs binds on key press, so hold the button down until
            # the bound key is physically released, read from evdev (the user
            # is in the input group). A tap is a click, a hold is a drag.
            fds = open_devices()
            emit(EV_KEY, BUTTONS[button], 1)
            syn()
            deadline = time.monotonic() + 600
            while is_held(held_keys(fds), key) and time.monotonic() < deadline:
                time.sleep(0.01)
            emit(EV_KEY, BUTTONS[button], 0)
            syn()


        if sys.argv[1] == "glide":
            glide()
        elif sys.argv[1] == "press":
            press(sys.argv[2], int(sys.argv[3]))
      '';
      bin = lib.getExe keyboardMouse;

      # Every direction bind starts the same glide; it reads which keys are
      # held itself, so diagonals and Ctrl need no binds of their own.
      glide = {
        _props.repeat = false;
        spawn = [
          bin
          "glide"
        ];
      };
      # key is the evdev code of the bound letter, watched for release.
      press = button: key: {
        _props.repeat = false;
        spawn = [
          bin
          "press"
          button
          (toString key)
        ];
      };
      directionKeys = [
        "U"
        "I"
        "O"
        "P"
      ];
    in
    {
      wayland.windowManager.niri.settings.input.mod-key = "ISO_Level5_Shift";

      wayland.windowManager.niri.settings.binds =
        lib.genAttrs (map (k: "Super+${k}") directionKeys) (_: glide)
        // lib.genAttrs (map (k: "Super+Ctrl+${k}") directionKeys) (_: glide)
        // {
          # Also with Ctrl, so the buttons work while holding fast mode.
          "Super+A" = press "left" 30; # KEY_A
          "Super+S" = press "right" 31; # KEY_S
          "Super+Ctrl+A" = press "left" 30;
          "Super+Ctrl+S" = press "right" 31;
        };
    };
}
