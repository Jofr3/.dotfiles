# systemd-oomd runs by default but watches nothing; let it kill the heaviest
# app scope under memory pressure instead of the desktop freezing.
{
  systemd.oomd.enableUserSlices = true;
}
