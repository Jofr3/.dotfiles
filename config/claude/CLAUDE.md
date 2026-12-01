# Herdr

When `$HC_TERMINAL_ID` is set, you may be running inside the Herdr app. In
that case, before you start, stop, restart or change any project command that
keeps running or takes a while, load the `herdr-app` skill first and follow
it. That covers dev servers, running or installing an app on a device or
emulator, watchers, `npm run <script>`, and anything you would otherwise run
in the background or watch with Monitor. The skill checks whether you are in
the window and runs the command as a Herdr service so it shows in the
Services panel. Outside the window it falls back to a normal background
command.
