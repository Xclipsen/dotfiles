return {
  {
    "bjarneo/aether.nvim",
    branch = "v3",
    name = "aether",
    priority = 1000,
    opts = {
      colors = {
        bg         = "#000003",
        dark_bg    = "#000002",
        darker_bg  = "#000002",
        lighter_bg = "#1a1a1c",

        fg         = "#c7efe3",
        dark_fg    = "#95b3aa",
        light_fg   = "#cff1e7",
        bright_fg  = "#d5f3ea",
        muted      = "#5f6167",

        red        = "#e350f1",
        yellow     = "#fb68ff",
        orange     = "#e76af3",
        green      = "#a38eff",
        cyan       = "#a691ff",
        blue       = "#9b84ff",
        purple     = "#e959f7",
        brown      = "#8b4092",

        bright_red    = "#ff66ff",
        bright_yellow = "#ff78ff",
        bright_green  = "#cbadff",
        bright_cyan   = "#ceb0ff",
        bright_blue   = "#c3a2ff",
        bright_purple = "#ff6fff",

        accent               = "#9b84ff",
        cursor               = "#c7efe3",
        foreground           = "#c7efe3",
        background           = "#000003",
        selection             = "#1a1a1c",
        selection_foreground = "#c7efe3",
        selection_background = "#1a1a1c",
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "aether",
    },
  },
}
