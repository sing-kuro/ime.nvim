# Cross-Platform IME control for Neovim
ime.nvim is a Neovim plugin that provides input method control across Windows, macOS, and Linux.
It allows you to check if the IME is enabled and set the IME state to enabled or disabled.

This plugin is only tested on switching between English and Japanese. It may or may not work on other languagues.

## Requirements
### Linux
Same as [ime.nvim by Freed-Wu](https://github.com/Freed-Wu/ime.nvim#dependencies)
### Windows
- Neovim that supports LuaJIT


## Configuration
```lua
require("ime").setup({
    -- Across all platforms

    -- Show a warning message on load if the plugin does not support the current platform.
    -- default: true
    warn_on_load = true,
    -- Show a warning message every time `get()` or `set()` is called on unsupported platforms.
    -- default: false
    warn_on_call = false,


    -- Only for macOS

    -- `get()` returns false if the current input method's name matches one of these.
    -- default: {"ABC", "U.S.", "Roman"}
    english_source_name_match = {
        "ABC",
        "U.S.",
        "Roman",
    },
})
```

### For macOS
You may need to set the `english_source_name_match` option in the configuration.  
You can find the input source names by running the following command in the terminal:
```bash
defaults read com.apple.HIToolbox AppleEnabledInputSources
```

## Usage
This plugin does not do anything by itself.  
If you want automatic IME switching, you can use my other plugin [auto-ime.nvim](https://github.com/sing-kuro/auto-ime.nvim) which depends on this plugin, though less flexible.

You can use the following functions in your Neovim configuration:
```lua
local ime = require("ime")
-- Check if the IME is enabled. Returns true if enabled, false if disabled.
ime.get()
-- Set the IME state. Pass true to enable, false to disable.
ime.set(true) -- Enable IME
ime.set(false) -- Disable IME
```

## Special thanks
- [ime.nvim by Freed-Wu](https://github.com/Freed-Wu/ime.nvim) Code for Linux and Android Termux support is based on Freed-Wu's work.
