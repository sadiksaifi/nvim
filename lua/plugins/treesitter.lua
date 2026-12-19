return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local languages = {
      "bash",
      "lua",
      "vim",
      "go",
      "rust",
      "swift",
      "sql",
      "html",
      "css",
      "javascript",
      "typescript",
      "tsx",
      "svelte",
      "astro",
      "markdown",
      "markdown_inline",
      "json",
      "yaml",
    }

    if vim.fn.executable("tree-sitter") == 1 then
      require("nvim-treesitter").install(languages)
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
      callback = function(event)
        local lang = vim.treesitter.language.get_lang(event.match)
        if not vim.tbl_contains(languages, lang) or not vim.treesitter.language.add(lang) then
          return
        end
        vim.treesitter.start(event.buf, lang)
        if vim.treesitter.query.get(lang, "indents") then
          vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
