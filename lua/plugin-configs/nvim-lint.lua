-- nvim-lint: linters that don't speak LSP.
-- SwiftLint runs only in projects with a .swiftlint.yml, so projects that
-- don't use it aren't flooded with warnings from its default rules.

local lint = require("lint")

lint.linters_by_ft = {
	swift = { "swiftlint" },
}

local function should_lint(bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr)
	if vim.bo[bufnr].filetype ~= "swift" or vim.endswith(name, "swiftinterface") then
		return false
	end
	return vim.fs.root(name, { ".swiftlint.yml" }) ~= nil
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
	group = vim.api.nvim_create_augroup("nvim-lint", { clear = true }),
	callback = function(args)
		if should_lint(args.buf) then
			lint.try_lint()
		end
	end,
})

-- The plugin loads during the first buffer's BufReadPost, before its
-- filetype is set, so lint that buffer once the event loop has caught up.
vim.schedule(function()
	if should_lint(0) then
		lint.try_lint()
	end
end)
