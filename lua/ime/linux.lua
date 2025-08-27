--[[
Modified by Kuro Amami, 2025-05-27
Original author(s) not specified. See NOTICE.md for details.
--]]

local M = {}
local warn_on_load = true
local warn_on_call = false
local backend = nil

function M.config(opts)
	if opts then
		if opts.warn_on_load ~= nil then
			warn_on_load = opts.warn_on_load
		end
		if opts.warn_on_call ~= nil then
			warn_on_call = opts.warn_on_call
		end
	end
	if vim.env.GI_TYPELIB_PATH == nil then
		local f = io.open("/run/current-system/nixos-version")
		if f then
			f:close()
			f = io.popen("nix eval --impure -f " .. vim.fs.joinpath(
				vim.fs.dirname(debug.getinfo(1).source:match("@?(.*)")),
				"get-GI_TYPELIB_PATH.nix"
			))
			if f then
				loadstring("vim.env.GI_TYPELIB_PATH = " .. f:read())()
				f:close()
			end
		end
	end
	local ok
	for _, name in ipairs({
		"fcitx5",
		"fcitx5-rime",
		"g3kbswitch",
		"gnome-shell",
		"ibus"
	}) do
		ok, backend = pcall(require, "ime." .. name)
		if ok then
			break
		end
	end
	if not ok then
		if warn_on_load then
			vim.notify("No IME backend found, IME control will not work", vim.log.levels.WARN)
		end
	end
end

function M.get()
	if backend ~= nil then
		return not backend.is_ascii()
	elseif warn_on_call then
		vim.notify("No IME backend found, returning nil for IME state", vim.log.levels.WARN)
	end
	return nil
end

function M.set(enable)
	if backend ~= nil then
		if enable then
			backend.disable_ascii()
		else
			backend.enable_ascii()
		end
	elseif warn_on_call then
		vim.notify("No IME backend found, bypassing IME control", vim.log.levels.WARN)
	end
end

return M
