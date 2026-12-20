# Allow the primary user to access USB serial devices such as ESP32 boards.
{
  users.users.jofre.extraGroups = [ "dialout" ];
}
