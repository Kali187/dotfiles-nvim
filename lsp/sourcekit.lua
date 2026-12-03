-- SourceKit-LSP: Swift (and C-family) language server from the Xcode toolchain.
-- Based on https://www.swift.org/documentation/articles/zero-to-swift-nvim.html
--
-- Swift packages work out of the box (Package.swift). Xcode projects need a
-- buildServer.json at the project root, written by `xcode-build-server config`
-- (xcodebuild.nvim runs it for you when you pick a scheme with :XcodebuildSetup).
-- The file name must stay "sourcekit": xcodebuild.nvim looks the client up by it.

return {
	cmd = { "xcrun", "sourcekit-lsp" },
	filetypes = { "swift" },
	root_markers = {
		"buildServer.json",
		"Package.swift",
		".sourcekit-lsp",
		"compile_commands.json",
		".git",
	},
	get_language_id = function(_, ftype)
		return ftype
	end,
	capabilities = {
		workspace = {
			didChangeWatchedFiles = {
				dynamicRegistration = true,
			},
		},
		textDocument = {
			diagnostic = {
				dynamicRegistration = true,
				relatedDocumentSupport = true,
			},
		},
	},
	on_init = function(client)
		-- Formatting goes through conform.nvim ("swift format"), which only runs
		-- when the project has a .swift-format file. Turning it off here stops the
		-- global `vim.lsp.buf.format()` on save from reformatting other projects.
		client.server_capabilities.documentFormattingProvider = false
		client.server_capabilities.documentRangeFormattingProvider = false
	end,
}
