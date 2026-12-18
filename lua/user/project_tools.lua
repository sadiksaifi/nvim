local M = {}

local configs = {
  prettier = {
    files = {
      ".prettierrc",
      ".prettierrc.json",
      ".prettierrc.json5",
      ".prettierrc.yaml",
      ".prettierrc.yml",
      ".prettierrc.toml",
      ".prettierrc.js",
      ".prettierrc.cjs",
      ".prettierrc.mjs",
      ".prettierrc.ts",
      ".prettierrc.cts",
      ".prettierrc.mts",
      "prettier.config.js",
      "prettier.config.cjs",
      "prettier.config.mjs",
      "prettier.config.ts",
      "prettier.config.cts",
      "prettier.config.mts",
    },
    package_key = "prettier",
  },
  oxfmt = { files = { ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts", "oxfmt.config.mts" } },
  eslint = {
    files = {
      "eslint.config.js",
      "eslint.config.cjs",
      "eslint.config.mjs",
      "eslint.config.ts",
      "eslint.config.cts",
      "eslint.config.mts",
      ".eslintrc",
      ".eslintrc.js",
      ".eslintrc.cjs",
      ".eslintrc.json",
      ".eslintrc.yaml",
      ".eslintrc.yml",
    },
    package_key = "eslintConfig",
  },
  oxlint = { files = { ".oxlintrc.json", ".oxlintrc.jsonc", "oxlint.config.ts" } },
}

local function has_package_config(path, key)
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    return false
  end
  local decoded, package = pcall(vim.json.decode, table.concat(lines, "\n"))
  return decoded and type(package) == "table" and (type(package[key]) == "table" or type(package[key]) == "string")
end

local function find_config(tool, opts)
  local config = configs[tool]
  return vim.fs.find(function(name, dir)
    local path = vim.fs.joinpath(dir, name)
    if vim.tbl_contains(config.files, name) then
      return vim.fn.filereadable(path) == 1
    end
    return config.package_key and name == "package.json" and has_package_config(path, config.package_key)
  end, opts)[1]
end

local function search_options(filename)
  local dir = vim.fs.dirname(filename)
  local repo = vim.fs.root(dir, ".git")
  return { path = dir, upward = true, stop = repo and vim.fs.dirname(repo) or vim.uv.os_homedir() }
end

local function select_tool(filename, other, fallback)
  if filename == "" then
    return nil
  end
  local opts = search_options(filename)
  local a, b = find_config(other, opts), find_config(fallback, opts)
  if not a then
    return fallback, b
  end
  if not b then
    return other, a
  end

  local a_dir, b_dir = vim.fs.dirname(a), vim.fs.dirname(b)
  if a_dir == b_dir then
    vim.notify_once(
      ("Both %s and %s are configured in %s; selecting neither"):format(other, fallback, a_dir),
      vim.log.levels.WARN
    )
    return nil
  end
  -- Both directories are ancestors of the file, so the longer path is closer.
  if #a_dir > #b_dir then
    return other, a
  end
  return fallback, b
end

function M.workspace(filename)
  local dir = vim.fs.dirname(filename)
  return vim.fs.root(dir, { { "package.json", ".git" } }) or dir
end

function M.formatter(filename)
  return select_tool(filename, "prettier", "oxfmt")
end

function M.has_editorconfig(filename)
  return vim.fs.find(".editorconfig", search_options(filename))[1] ~= nil
end

function M.linter_root(server)
  return function(bufnr, on_dir)
    if vim.bo[bufnr].buftype ~= "" then
      return
    end
    local filename = vim.api.nvim_buf_get_name(bufnr)
    local tool, config = select_tool(filename, "eslint", "oxlint")
    if tool == server then
      on_dir(config and vim.fs.dirname(config) or M.workspace(filename))
    end
  end
end

return M
