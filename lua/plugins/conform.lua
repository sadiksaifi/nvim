local project_tools = require("user.project_tools")
local defaults = vim.fn.stdpath("config") .. "/defaults/formatters/prettier-oxfmt.json"

local function use_defaults(filename, tool, config)
  return tool ~= nil and config == nil and not project_tools.has_editorconfig(filename)
end

local function project_formatter(bufnr)
  local tool = project_tools.formatter(vim.api.nvim_buf_get_name(bufnr))
  return { tool == "prettier" and "prettierd" or tool, lsp_format = "never" }
end

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "gff",
        function()
          require("conform").format()
        end,
        desc = "Format with Conform",
      },
    },
    opts = {
      notify_on_error = false,
      default_format_opts = {
        async = true,
        lsp_format = "fallback",
      },
      format_on_save = {
        timeout_ms = 2000,
        lsp_format = "never",
      },
      formatters_by_ft = {
        go = { "golangci-lint" },
        astro = project_formatter,
        javascript = project_formatter,
        javascriptreact = project_formatter,
        typescript = project_formatter,
        typescriptreact = project_formatter,
        json = project_formatter,
        jsonc = project_formatter,
        svelte = project_formatter,
        swift = { "swiftformat" },
        lua = { "stylua" },
      },
      formatters = {
        ["golangci-lint"] = {
          cwd = function(self, ctx)
            return require("conform.util").root_file({ ".golangci.yml", ".golangci.yaml", "go.mod" })(self, ctx)
          end,
        },
        oxfmt = {
          cwd = function(_, ctx)
            local tool, config = project_tools.formatter(ctx.filename)
            return tool == "oxfmt" and config and vim.fs.dirname(config) or project_tools.workspace(ctx.filename)
          end,
          prepend_args = function(_, ctx)
            local tool, config = project_tools.formatter(ctx.filename)
            if tool == "oxfmt" and config then
              return { "--config", config }
            end
            if use_defaults(ctx.filename, tool, config) then
              return { "--config", defaults }
            end
            return {}
          end,
        },
        prettierd = {
          env = function(_, ctx)
            local tool, config = project_tools.formatter(ctx.filename)
            return { PRETTIERD_DEFAULT_CONFIG = use_defaults(ctx.filename, tool, config) and defaults or "" }
          end,
        },
      },
    },
  },
}
