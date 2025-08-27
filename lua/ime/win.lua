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
local warn_on_load = true
local warn_on_call = false

function M.config(opts)
	if opts then
		if opts.warn_on_load ~= nil then
			warn_on_load = opts.warn_on_load
		end
		if opts.warn_on_call ~= nil then
			warn_on_call = opts.warn_on_call
		end
	end
	if not jit and warn_on_load then
		vim.notify("LuaJIT not supported, IME control will not work", vim.log.levels.WARN)
	end
end

if jit then
	local ffi = require("ffi")
	ffi.cdef[[
		typedef int BOOL;
		typedef void* HWND;
		typedef void* HIMC;
		HWND GetForegroundWindow(void);
		HWND ImmGetDefaultIMEWnd(HWND);
		BOOL SendMessageW(HWND, int, int, int);
	]]
	local user32 = ffi.load("user32")
	local imm32 = ffi.load("imm32")

	function M.get()
		local hWnd = imm32.ImmGetDefaultIMEWnd(user32.GetForegroundWindow())
		local mode = user32.SendMessageW(hWnd, 0x283, 0x005, 0x000)
		if mode == 0 then
			return false
		else
			return true
		end
	end
	function M.set(enable)
		local hWnd = imm32.ImmGetDefaultIMEWnd(user32.GetForegroundWindow())
		user32.SendMessageW(hWnd, 0x283, 0x006, enable and 0x001 or 0x000)
	end

else
	function M.get()
		if warn_on_call then
			vim.notify("LuaJIT not supported, returning nil for IME state", vim.log.levels.WARN)
		end
		return nil
	end
	function M.set(_)
		if warn_on_call then
			vim.notify("LuaJIT not supported, bypassing IME control", vim.log.levels.WARN)
		end
	end
end

return M
