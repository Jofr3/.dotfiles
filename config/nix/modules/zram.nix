# Compressed swap in RAM on every machine. Higher priority than any disk swap,
# which stays as overflow.
{
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };
}
