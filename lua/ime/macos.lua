--[[
This file is part of ime.nvim.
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
local english_source_name_match = {
	"ABC",
	"U.S.",
	"Roman",
}

local function run_script(script)
	local handle = io.popen(script)
	if handle then 
		local result = handle:read("*a")
		handle:close()
		return result
	end
	return nil
end

local function run_osascript(script)
	local result = run_script("osascript -e '" .. script .. "'")
	return result and result:gsub("%s+$", "")
end

function M.config(opts)
	if opts then
		if opts.warn_on_load ~= nil then
			warn_on_load = opts.warn_on_load
		end
		if opts.warn_on_call ~= nil then
			warn_on_call = opts.warn_on_call
		end
		if opts.english_source_name_match then
			english_source_name_match = opts.english_source_name_match
		end
	end
end

function M.get(test)
	local result = run_script([[
		defaults read ~/Library/Preferences/com.apple.HIToolbox AppleSelectedInputSources | grep '"Input Mode"' | awk -F'"' '{print $4}'
	]])
	if not result then
		if warn_on_call or test then
			vim.notify("Failed to get current input source, returning nil", vim.log.levels.WARN)
		end
		return nil
	end
	for _, match in ipairs(english_source_name_match) do
		if result:find(match) then
			return false
		end
	end
	return true
end

function M.set(enable, test)
	local target = enable and im_source or english_source
	local key = enable and 104 or 102
	local script = string.format([[
		tell application "System Events" to key code %d
	]], key)
	local ok = run_osascript(script)
	if not ok and (warn_on_call or test) then
		vim.notify("Failed to set input source to " .. target, vim.log.levels.WARN)
	end
end

if warn_on_load then
	M.set(M.get(true), true)
end

return M
