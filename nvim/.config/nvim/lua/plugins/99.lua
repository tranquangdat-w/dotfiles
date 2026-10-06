return {
  "ThePrimeagen/99",
  config = function()
    local _99 = require("99")

    local AgyProvider = setmetatable({
      _get_provider_name = function() return "AgyProvider" end,
      _get_default_model = function() return "gemini-3.7-flash-high" end,
      _build_command = function(_, q, ctx)
        local cmd = { "agy", "--dangerously-skip-permissions" }
        if ctx.model and ctx.model ~= "auto" and ctx.model ~= "" then
          vim.list_extend(cmd, { "--model", ctx.model })
        end
        return vim.list_extend(cmd, { "--print", q })
      end,
      fetch_models = function(cb)
        vim.system({ "agy", "models" }, { text = true }, function(res)
          vim.schedule(function()
            local models = {}
            for _, l in ipairs(vim.split(res.stdout or "", "\n", { trimempty = true })) do
              local id = l:match("^(%S+)")
              if id and not id:find("Fetching") then table.insert(models, id) end
            end
            cb(models, nil)
          end)
        end)
      end,
    }, { __index = _99.Providers.BaseProvider })
    _99.Providers.AgyProvider = AgyProvider

    -- For logging that is to a file if you wish to trace through requests
    -- for reporting bugs, i would not rely on this, but instead the provided
    -- logging mechanisms within 99.  This is for more debugging purposes
    local cwd = vim.uv.cwd()
    local basename = vim.fs.basename(cwd)
    _99.setup({
      provider = AgyProvider,
      model = "gemini-3.8-flash-medium",
      logger = {
        level = _99.DEBUG,
        path = "/tmp/" .. basename .. ".99.debug",
        print_on_error = true,
      },
      -- When setting this to something that is not inside the CWD tools
      -- such as claude code or opencode will have permission issues
      -- and generation will fail refer to tool documentation to resolve
      -- https://opencode.ai/docs/permissions/#external-directories
      -- https://code.claude.com/docs/en/permissions#read-and-edit
      tmp_dir = "./tmp",

      --- Completions: #rules and @files in the prompt buffer
      completion = {
        -- I am going to disable these until i understand the
        -- problem better.  Inside of cursor rules there is also
        -- application rules, which means i need to apply these
        -- differently
        -- cursor_rules = "<custom path to cursor rules>"

        --- A list of folders where you have your own SKILL.md
        --- Expected format:
        --- /path/to/dir/<skill_name>/SKILL.md
        ---
        --- Example:
        --- Input Path:
        --- "scratch/custom_rules/"
        ---
        --- Output Rules:
        {path = "printf_debug/SKILL.md", name = "printf_debug"},
        --- ... the other rules in that dir ...
        ---
        custom_rules = {
          "~/.config/nvim/skills",
        },

        --- Configure @file completion (all fields optional, sensible defaults)
        files = {
          -- enabled = true,
          -- max_file_size = 102400,     -- bytes, skip files larger than this
          -- max_files = 5000,            -- cap on total discovered files
          exclude = { ".env", ".env.*", "node_modules", ".git" },
        },

        --- What autocomplete you use.
        source = "cmp",
      },

      --- WARNING: if you change cwd then this is likely broken
      --- ill likely fix this in a later change
      ---
      --- md_files is a list of files to look for and auto add based on the location
      --- of the originating request.  That means if you are at /foo/bar/baz.lua
      --- the system will automagically look for:
      --- /foo/bar/AGENT.md
      --- /foo/AGENT.md
      --- assuming that /foo is project root (based on cwd)
      md_files = {
        "AGENTS.md",
      },
    })

    local function prompt_with_insert(open_prompt)
      open_prompt()
      vim.defer_fn(function()
        if vim.api.nvim_get_mode().mode == "n" then
          vim.cmd("startinsert")
        end
      end, 30)
    end

    vim.keymap.set("v", "9v", function()
      prompt_with_insert(_99.visual)
    end, { desc = "visual selection" })

    vim.keymap.set("n", "9t", function()
      prompt_with_insert(_99.tutorial)
    end, { desc = "AI tutorial" })

    vim.keymap.set("n", "9d", function()
      _99.clear_previous_requests()
    end, { desc = "Clear previous request" })

    vim.keymap.set("n", "9c", function()
      prompt_with_insert(_99.vibe)
    end, { desc = "AI coding only" })

    vim.keymap.set("n", "9s", function()
      prompt_with_insert(_99.search)
    end, { desc = "search" })

    vim.keymap.set("n", "9o", function()
      _99.open()
    end, { desc = "open vibe coding result" })

    vim.keymap.set("n", "9x", function()
      _99.stop_all_requests()
    end, { desc = "stop all requests" })

    vim.keymap.set("n", "9l", function()
      _99.view_logs()
    end, { desc = "view logs" })

    vim.keymap.set("n", "9m", function()
      require("99.extensions.fzf_lua").select_model()
    end, { desc = "select model" })

    vim.keymap.set("n", "9p", function()
      require("99.extensions.fzf_lua").select_provider()
    end, { desc = "select provider" })

    vim.keymap.set("n", "9ww", function()
      _99.Extensions.Worker.set_work()
    end, { desc = "select provider" })

    vim.keymap.set("n", "9ws", function()
      _99.Extensions.Worker.search()
    end, { desc = "select provider" })
  end,
}
