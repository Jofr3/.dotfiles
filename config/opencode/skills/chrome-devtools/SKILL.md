---
name: chrome-devtools
description: Use for anything done in Chrome through the chrome-devtools MCP tools (or the chrome-devtools CLI) - browser automation, page inspection, screenshots, console and network debugging, CSS inspection, performance traces and LCP / Core Web Vitals, accessibility audits, cookie / auth / session / consent debugging, memory leaks and heap snapshots, showing things to the user in the DevTools UI or handling DevTools comments, and fixing chrome-devtools MCP connection errors.
---

# Chrome DevTools

Bundles the official skills from https://github.com/ChromeDevTools/chrome-devtools-mcp/tree/main/skills (commit a14ac44, Apache-2.0, see `LICENSE`). This file is the core MCP guide; for a specialised task, read the matching guide below before starting.

## Local setup

- Server config: `~/.config/opencode/opencode.json` -> `mcp.servers` (symlinked from `~/.dotfiles/config/opencode`). There are two servers:
  - **`chrome-laptop`** attaches to the user's **running, everyday Chrome** on the laptop (tailnet host `nixos`) via `--browserUrl=http://$(tailscale ip -4 nixos):9222`. The debug port is set in `~/.dotfiles/config/nix/modules/desktop/browsers.nix` and forwarded onto the tailnet by `modules/hosts/nixos/chrome-debug-tailnet.nix`. It does not launch a browser, so Chrome must be open on the laptop (launched as `chrome-jofre`).
  - **`chrome`** launches its own headless Chrome (`--headless --isolated`, temporary profile) on whatever machine OpenCode runs on. Use it for your own testing, screenshots and anything that needs no logged-in session. Default to this one unless the task needs the user's browser or the user asks for it.
- On `chrome-laptop`, the pages are the user's real tabs with their logged-in sessions. Prefer `new_page` for your own work, don't navigate, close or type into existing tabs unless asked, and use `new_page` with an `isolatedContext` when you need a clean state.
- Optional tool categories (`--categoryExtensions`, `--memoryDebugging`, `--categoryNetworkMocks`, ...) are off. If a guide needs one, tell the user which flag to add to the config; OpenCode must be restarted afterwards.
- In OpenCode Code Mode, call tools as `tools["chrome-laptop"].<tool>({...})` or `tools["chrome"].<tool>({...})` inside `execute`.

## Topic guides (load on demand)

| Task | Read |
| --- | --- |
| Accessibility audit: semantics, labels, focus, contrast, tap targets | `a11y-debugging/GUIDE.md` |
| Cookies, 401/403, auth redirects, sessions, SameSite/CHIPS, consent banners | `cookie-debugging/GUIDE.md` |
| LCP, slow page loads, Core Web Vitals | `debug-optimize-lcp/GUIDE.md` |
| Memory leaks, OOM, heap snapshots (needs `--memoryDebugging`) | `memory-leak-debugging/GUIDE.md` |
| Show a panel/element/request in the DevTools UI, read the user's DevTools selection, handle DevTools comments (Chrome 159+, headed) | `inspect-in-devtools/GUIDE.md` |
| Shell scripts using the `chrome-devtools` CLI instead of MCP tools | `chrome-devtools-cli/GUIDE.md` |
| `list_pages` / `new_page` / `navigate_page` fail, server won't start, tools missing | `troubleshooting/GUIDE.md` (the MCP config to check is the one in "Local setup", not `.mcp.json`) |

Paths in each guide (e.g. `references/...`) are relative to that guide's folder.


## Core Concepts

**Browser lifecycle**: Upstream default is to launch Chrome on the first tool call with a persistent profile; here `chrome` launches a headless one with a temporary profile and `chrome-laptop` attaches to the user's running Chrome (see "Local setup"). Configure via CLI args in the MCP server configuration: `npx chrome-devtools-mcp@latest --help`.
Additional tooling can be enabled by providing the following flags:

- For extension tooling, use the `--categoryExtensions` flag.
- For memory tooling, use the `--memoryDebugging` flag.

**Page targeting**: Page-scoped tools require a `pageId` parameter to target a specific page. Use `list_pages` to see available pages and their IDs (e.g. `pageId: 1`), or use the ID returned when creating a page with `new_page`.
Note: For `evaluate_script`, `pageId` is required when targeting pages. However, when `--categoryExtensions` is enabled, `pageId` is optional so you can pass `serviceWorkerId` instead to evaluate inside an extension background service worker.
**Element interaction**: Use `take_snapshot` to get page structure with element `uid`s. Each element has a unique `uid` for interaction. If an element isn't found, take a fresh snapshot - the element may have been removed or the page changed.

## Workflow Patterns

### Before interacting with a page

1. Navigate: `navigate_page` or `new_page`
2. Wait: `wait_for` to ensure content is loaded if you know what you look for.
3. Snapshot: `take_snapshot` with `pageId` to understand page structure
4. Interact: Use element `uid`s from snapshot for `click`, `fill`, etc., passing the corresponding `pageId`.

### Efficient data retrieval

- Use `filePath` parameter for large outputs (screenshots, snapshots, traces)
- Use pagination (`pageIdx`, `pageSize`) and filtering (`types`) to minimize data
- Set `includeSnapshot: false` on input actions unless you need updated page state

### Tool selection

- **Network mocks**: `mock_network` and `remove_network_mock` require `--categoryNetworkMocks` at server startup.
- **Automation/interaction**: `take_snapshot` (text-based, faster, better for automation)
- **Visual inspection**: `take_screenshot` (when user needs to see visual state)
- **CSS & Styling inspection**: Use `get_css_styles` to inspect computed styles, matched rules, cascade, and CSS variables (pass `computedProperties` for unmatched defaults). Treat the output as authoritative.
- **Additional details**: Use `evaluate_script` for runtime DOM/JS data not available via `get_css_styles` or `take_snapshot`.
- **Runtime values**: Use `set_logpoints` to log expressions at script or source-file lines (source maps supported) instead of editing code; read the output with `list_console_messages`.

### Parallel execution

You can send multiple tool calls in parallel, but maintain correct order: navigate → wait → snapshot → interact.

### Testing an extension

> **Before proceeding**: Extension tools (`install_extension`, `list_extensions`, etc.) are only available when the MCP server is started with the `--categoryExtensions` flag. If these tools are not in your tool list, stop and ask the user to update their MCP server configuration:
>
> ```json
> {
>   "mcpServers": {
>     "chrome-devtools": {
>       "command": "npx",
>       "args": ["chrome-devtools-mcp@latest", "--categoryExtensions"]
>     }
>   }
> }
> ```
>
> After updating, the user must restart the MCP server (or their AI client) for the change to take effect.

1. **Install**: Use `install_extension` with the path to the unpacked extension.
2. **Identify**: Get the extension ID from the response or by calling `list_extensions`.
3. **Trigger Action**: Use `trigger_extension_action` to open the popup or side panel if applicable.
4. **Verify Service Worker**: Use `evaluate_script` with `serviceWorkerId` (omitting `pageId` and `args`) to check extension state or trigger background actions. When evaluating in a page, pass `pageId` (omitting `serviceWorkerId`).
5. **Verify Page Behavior**: Navigate to a page where the extension operates and use `take_snapshot` to check if content scripts injected elements or modified the page correctly.

## Troubleshooting

If `chrome-devtools-mcp` is insufficient, guide users to use Chrome DevTools UI:

- https://developer.chrome.com/docs/devtools
- https://developer.chrome.com/docs/devtools/ai-assistance

If there are errors launching `chrome-devtools-mcp` or Chrome, refer to https://github.com/ChromeDevTools/chrome-devtools-mcp/blob/main/docs/troubleshooting.md.
