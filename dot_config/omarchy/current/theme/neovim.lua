return {
    {
        "bjarneo/aether.nvim",
        branch = "v2",
        name = "aether",
        priority = 1000,
        opts = {
            transparent = false,
            colors = {
                -- Background colors
                bg = "#121212",
                bg_dark = "#121212",
                bg_highlight = "#9e9e9e",

                -- Foreground colors
                -- fg: Object properties, builtin types, builtin variables, member access, default text
                fg = "#ffffff",
                -- fg_dark: Inactive elements, statusline, secondary text
                fg_dark = "#ffffff",
                -- comment: Line highlight, gutter elements, disabled states
                comment = "#9e9e9e",

                -- Accent colors
                -- red: Errors, diagnostics, tags, deletions, breakpoints
                red = "#b9736f",
                -- orange: Constants, numbers, current line number, git modifications
                orange = "#d9adab",
                -- yellow: Types, classes, constructors, warnings, numbers, booleans
                yellow = "#cdab98",
                -- green: Comments, strings, success states, git additions
                green = "#76c4cb",
                -- cyan: Parameters, regex, preprocessor, hints, properties
                cyan = "#8fced6",
                -- blue: Functions, keywords, directories, links, info diagnostics
                blue = "#928dc8",
                -- purple: Storage keywords, special keywords, identifiers, namespaces
                purple = "#cd98bb",
                -- magenta: Function declarations, exception handling, tags
                magenta = "#ecd5e4",
            },
        },
        config = function(_, opts)
            require("aether").setup(opts)
            vim.cmd.colorscheme("aether")

            -- Enable hot reload
            require("aether.hotreload").setup()
        end,
    },
    {
        "LazyVim/LazyVim",
        opts = {
            colorscheme = "aether",
        },
    },
}
