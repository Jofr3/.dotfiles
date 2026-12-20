# One system-wide set of Playwright browsers instead of a download per project.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [ playwright-driver.browsers ];

  environment.sessionVariables = {
    PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
    PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
  };
}
