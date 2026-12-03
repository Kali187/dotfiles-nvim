-- xcodebuild.nvim: build, run, test and debug iOS / macOS apps from Neovim.
-- Guides:
--   https://wojciechkulik.pl/blog/the-complete-guide-to-ios-macos-development-in-neovim/
--   https://github.com/wojciech-kulik/xcodebuild.nvim/wiki
--
-- First use in a project: open Neovim in the project root and run
-- :XcodebuildSetup (<leader>is). It asks for the project, scheme, config,
-- device and test plan, and writes buildServer.json so sourcekit-lsp
-- understands the Xcode project.
--
-- External tools (Homebrew / pipx): xcode-build-server, xcbeautify, xcp,
-- rg, jq, coreutils, pymobiledevice3. Check them with :checkhealth xcodebuild.

require("xcodebuild").setup({
	test_search = {
		lsp_client = "sourcekit", -- must match lsp/sourcekit.lua
	},
	logs = {
		auto_open_on_failed_build = true,
		auto_close_on_app_launch = true,
	},
	integrations = {
		-- Rewrites buildServer.json when the scheme or project changes
		xcode_build_server = { enabled = true },
		-- Keeps the .xcodeproj in step when files are added, moved or
		-- deleted in oil.nvim (uses the xcp tool)
		oil_nvim = { enabled = true },
		-- Physical devices on iOS 17+ need a trusted tunnel. Starting it needs
		-- sudo once per session; see ":h xcodebuild.remote-debugger" for the
		-- one-time passwordless set-up of the plugin's helper script.
		pymobiledevice = { enabled = true },
	},
})

-- Debugging: Xcode 16+ ships lldb-dap, so no codelldb download is needed.
-- This registers the "lldb-dap" adapter and the iOS app configuration.
require("xcodebuild.integrations.dap").setup()

-- Add the swift.org configurations for plain Swift packages and command-line
-- tools next to the iOS one (https://www.swift.org/documentation/articles/zero-to-swift-nvim.html).
local dap = require("dap")
local dap_utils = require("dap.utils")
vim.list_extend(dap.configurations.swift, {
	{
		name = "Swift: launch program",
		type = "lldb-dap",
		request = "launch",
		program = function()
			return dap_utils.pick_file({ executables = true })
		end,
		cwd = "${workspaceFolder}",
	},
	{
		name = "Swift: launch program with arguments",
		type = "lldb-dap",
		request = "launch",
		program = function()
			return dap_utils.pick_file({ executables = true })
		end,
		cwd = "${workspaceFolder}",
		args = function()
			return dap_utils.splitstr(vim.fn.input("Arguments: "))
		end,
	},
	{
		name = "Swift: attach to process",
		type = "lldb-dap",
		request = "attach",
		pid = dap_utils.pick_process,
	},
})
