{
  pkgs,
  lib,
  config,
  host,
  ...
}: let
  inherit (config.xdg) dataHome;
  inherit (config.home) homeDirectory profileDirectory;

  nodejs = pkgs.nodejs_22;
  pnpmHome = "${dataHome}/pnpm";
  corepackHome = "${dataHome}/corepack";
  localBin = "${homeDirectory}/.local/bin";
  ctoPackages = "${dataHome}/cto-packages";
  freebuffPrefix = "${dataHome}/freebuff";
  bailianPrefix = "${dataHome}/bailian";
in
  lib.mkMerge [
    {
      home.packages = [
        nodejs # JavaScript runtime
      ];

      home.sessionVariables = {
        PNPM_HOME = pnpmHome;
        COREPACK_HOME = corepackHome;
        # Node-based CLIs (e.g. bw) fail TLS verification against Let's Encrypt
        # chains unless they trust the Nix CA bundle.
        NODE_EXTRA_CA_CERTS = "/etc/ssl/certs/ca-certificates.crt";
      };

      home.sessionPath = [
        "${profileDirectory}/bin"
        localBin
        pnpmHome
        "${dataHome}/cto/bin"
        "${dataHome}/browse/bin"
        "${freebuffPrefix}/bin"
        "${bailianPrefix}/bin"
      ];

      # Ensure Corepack shims are installed once during activation so `pnpm`
      # resolves the version pinned in project packageManager fields.
      home.activation.corepack-enable-pnpm = lib.hm.dag.entryAfter ["writeBoundary"] ''
        mkdir -p ${pnpmHome} ${corepackHome} ${localBin}
        COREPACK_HOME=${corepackHome} ${nodejs}/bin/corepack enable pnpm \
          --install-directory ${localBin} >/dev/null 2>&1 || true
      '';
    }
    # Agent/dev CLIs installed from npm on every deploy. Workstations only:
    # servers stay lean and don't pay the network + disk cost on each switch.
    {
      home.activation = lib.mkIf (host.profile == "workstation") ({
          # Install claude-token-optimizer globally for cto alias
          "install-cto" = lib.hm.dag.entryAfter ["writeBoundary"] ''
              mkdir -p ${dataHome}/cto
              if [[ ! -d ${dataHome}/cto/lib/node_modules/claude-token-optimizer ]]; then
                ${nodejs}/bin/npm install -g --prefix ${dataHome}/cto claude-token-optimizer \
            || echo "warning: npm install of claude-token-optimizer failed; keeping the previous install" >&2
              fi
          '';

          # Install the Browserbase browse CLI globally
          "install-browse" = lib.hm.dag.entryAfter ["writeBoundary"] ''
              mkdir -p ${dataHome}/browse
              PATH="${nodejs}/bin:$PATH" ${nodejs}/bin/npm install -g --prefix ${dataHome}/browse browse@latest \
            || echo "warning: npm install of browse@latest failed; keeping the previous install" >&2
          '';

          # Install the Freebuff coding agent CLI (npm-only, no nixpkgs package).
          "install-freebuff" = lib.hm.dag.entryAfter ["writeBoundary"] ''
              mkdir -p ${freebuffPrefix}
              PATH="${nodejs}/bin:$PATH" ${nodejs}/bin/npm install -g --prefix ${freebuffPrefix} freebuff@latest \
            || echo "warning: npm install of freebuff@latest failed; keeping the previous install" >&2
          '';

          # Install the Alibaba Cloud Model Studio (Bailian) CLI, `bl`/`bailian` (npm-only,
          # no nixpkgs package). Skills are installed project-scope in the second-brain
          # vault (`bl skill add --scope project`, into `.agents/skills`), NOT user-level.
          "install-bailian-cli" = lib.hm.dag.entryAfter ["writeBoundary"] ''
              mkdir -p ${bailianPrefix}
              PATH="${nodejs}/bin:$PATH" ${nodejs}/bin/npm install -g --prefix ${bailianPrefix} bailian-cli@latest \
            || echo "warning: npm install of bailian-cli@latest failed; keeping the previous install" >&2
          '';
        }
        # Install Playwright MCP and register it with Claude Code (user scope) as a
        # headless browser driving Playwright's bundled Chromium (macOS only). ~/.claude.json
        # is mutable app state, so it's registered via the CLI rather than a managed file.
        // lib.optionalAttrs (host.kind == "darwin") {
          "install-playwright-mcp" = lib.hm.dag.entryAfter ["writeBoundary"] ''
              mkdir -p ${dataHome}/playwright-mcp ${config.xdg.cacheHome}/playwright-claude
              PATH="${nodejs}/bin:$PATH" ${nodejs}/bin/npm install -g --prefix ${dataHome}/playwright-mcp @playwright/mcp@latest \
            || echo "warning: npm install of @playwright/mcp@latest failed; keeping the previous install" >&2
              PATH="${nodejs}/bin:$PATH" ${nodejs}/bin/node ${dataHome}/playwright-mcp/lib/node_modules/@playwright/mcp/node_modules/playwright/cli.js install chromium \
            || echo "warning: playwright chromium install failed" >&2
              if [[ -x /opt/homebrew/bin/claude ]]; then
                /opt/homebrew/bin/claude mcp remove -s user playwright >/dev/null 2>&1 || true
                /opt/homebrew/bin/claude mcp add -s user playwright -- \
                  ${nodejs}/bin/node ${dataHome}/playwright-mcp/lib/node_modules/@playwright/mcp/cli.js \
                  --headless --browser chromium \
                  --user-data-dir ${config.xdg.cacheHome}/playwright-claude
              fi
          '';
        });
    }
  ]
