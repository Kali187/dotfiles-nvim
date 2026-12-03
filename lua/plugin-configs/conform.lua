require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    -- Conform will run multiple formatters sequentially
    python = { "isort", "black" },
    -- You can customize some of the format options for the filetype (:help conform.format)
    rust = { "rustfmt", lsp_format = "fallback" },
    -- Swift: format only projects that opt in with a config file.
    -- Without one, a formatter's defaults would rewrite every file in a
    -- project that follows Xcode's own style.
    swift = function(bufnr)
      local file = vim.api.nvim_buf_get_name(bufnr)
      if vim.fs.root(file, { ".swiftformat" }) then
        return { "swiftformat" } -- Nick Lockwood's SwiftFormat (Homebrew)
      elseif vim.fs.root(file, { ".swift-format" }) then
        return { "swift" } -- Apple's swift-format, bundled with the Swift 6 toolchain
      end
      return {}
    end,
    -- Conform will run the first available formatter
    javascript = { "prettierd", "prettier", stop_after_first = true },
    javascriptreact = { "prettierd", "prettier", stop_after_first = true },
    typescript = { "prettierd", "prettier", stop_after_first = true },
    typescriptreact = { "prettierd", "prettier", stop_after_first = true },
    css = { "prettierd", "prettier", stop_after_first = true },
    scss = { "prettierd", "prettier", stop_after_first = true },
    html = { "prettierd", "prettier", stop_after_first = true },
    json = { "prettierd", "prettier", stop_after_first = true },
    yaml = { "prettierd", "prettier", stop_after_first = true },
    markdown = { "prettierd", "prettier", stop_after_first = true },
    graphql = { "prettierd", "prettier", stop_after_first = true },
  },
})


require("conform.formatters.prettier").cwd = require("conform.util").root_file({
  ".custom-config.json",
  -- These are the builtins
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.yml",
  ".prettierrc.yaml",
  ".prettierrc.json5",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.toml",
  "prettier.config.js",
  "prettier.config.cjs",
  "package.json",
})
