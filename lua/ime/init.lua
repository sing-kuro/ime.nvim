--[[
This file is part of ime.nvim
Copyright (c) 2025 Kuro Amami

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <http://www.gnu.org/licenses/>.
--]]
local M = {}

local function detect_os()
	local env = {}
	local uname = vim.loop.os_uname()
	if uname.sysname == "Linux" then
		if vim.fn.has("wsl") == 1 then
			env.is_windows = true
		else
			env.is_linux = true
		end
	elseif uname.sysname == "Windows_NT" then
		env.is_windows = true
	elseif uname.sysname == "Darwin" then
		env.is_mac = true
	end
	return env
end

local function merge(t1, t2)
	for k, v in pairs(t2) do
		if type(v) == "table" and type(t1[k]) == "table" then
			t1[k] = merge(t1[k], v)
		else
			if t1[k] ~= nil then
				vim.notify("Key '" .. k .. "' already exists, overwriting with new value\n This is a bug in the ime.nvim plugin, please report it", vim.log.levels.WARN)
			end
			t1[k] = v
		end
	end
end

function M.setup(opts)
	local env = detect_os()
	if env.is_windows then
		merge(M, require("ime.win"))
	elseif env.is_linux then
		merge(M, require("ime.linux"))
	elseif env.is_mac then
		merge(M, require("ime.macos"))
	else
		vim.notify("Unsupported OS for IME control", vim.log.levels.ERROR)
	end
	M.config(opts)
end

return M
