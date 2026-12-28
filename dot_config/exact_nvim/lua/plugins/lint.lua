---@class LintConfig
---Configuration for nvim-lint (linting)
---@field linters_by_ft table<string, string[]> Linters mapped to filetypes
---@field linters table<string, table|fun(): table> Custom linter configurations

---Linting with nvim-lint
---@type LazyPluginSpec
return {
  "mfussenegger/nvim-lint",
  event = "LazyFile",
  ---@type LintConfig
  opts = {
    -- Event to trigger linters
    events = { "BufWritePost", "BufReadPost", "InsertLeave" },
    linters_by_ft = {
      -- Shell
      sh = { "shellcheck" },
      bash = { "shellcheck" },
      zsh = { "zsh" },
      ["zsh.chezmoitmpl"] = { "zsh" },
      yaml = { "kube_linter" },
      scss = { "stylelint" },
      markdown = { "markdownlint-cli2" },
    },
    linters = {
      terraform_validate = function()
        if require("lib.project_env").terraform_cli() == "tofu" then
          return require("lint.linters.tofu")()
        end
        return require("lint.linters.terraform_validate")()
      end,
      kube_linter = {
        cmd = "kube-linter",
        stdin = false,
        stream = "stdout",
        ignore_exitcode = true,
        args = { "lint", "--format", "sarif" },
        parser = require("lint.parser").for_sarif({
          severity = vim.diagnostic.severity.WARN,
        }),
        -- Projects opt in only genuine, renderable Kubernetes manifests.
        condition = function()
          return vim.b.kube_linter == true
        end,
      },
    },
  },
}
