return {
  {
    "williamboman/mason.nvim",
    -- NOTE: I comment it to install jdtls (java language server)
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    lazy = false,
    opts = {
      auto_install = true,
      -- jdtls is started by nvim-jdtls (ftplugin/java.lua); keep mason-lspconfig
      -- from enabling a second, root-less client for it.
      automatic_enable = {
        exclude = { "jdtls" },
      },
      ensure_installed = {
        "lua_ls",
        "ts_ls",
        "zls",
        "yamlls",
        "tailwindcss",
        "bashls",
        "gopls",
        "jdtls",
        "html",
        "cssls",
        "sqls",
        "buf_ls",
        "docker_compose_language_service",
        "pylsp",
        "jsonls",
        "dockerls",
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    config = function()
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = require("cmp_nvim_lsp").default_capabilities(capabilities)

      vim.keymap.set('n', '<leader>lt', function()
        local mode = vim.api.nvim_get_mode().mode
        local filetype = vim.bo.filetype
        if mode == 'n' and filetype ~= "oil" and filetype ~= "sql" then
          vim.lsp.buf.format()
        end
      end, { desc = "Format current buffer" })

      -- lua
      vim.lsp.config['lua_ls'] = {
        cmd = { "lua-language-server" },
        capabilities = capabilities,
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = {
              library = vim.api.nvim_get_runtime_file("", true),
              checkThirdParty = false,
            },
            telemetry = { enable = false },
          },
        },
      }

      vim.lsp.config['ts_ls'] = {
        capabilities = capabilities,
        -- settings = {
        --   typescript = {
        --     inlayHints = {
        --       includeInlayParameterNameHints = "all",        -- Hiển thị tên tham số
        --       includeInlayParameterNameHintsWhenArgumentMatchesName = false,
        --       includeInlayFunctionParameterTypeHints = true, -- Hiển thị kiểu tham số hàm
        --       includeInlayVariableTypeHints = true,          -- Hiển thị kiểu biến
        --       includeInlayPropertyDeclarationTypeHints = true,
        --       includeInlayFunctionLikeReturnTypeHints = true,
        --       includeInlayEnumMemberValueHints = true,
        --     },
        --   },
        --   javascript = {
        --     inlayHints = {
        --       includeInlayParameterNameHints = "all",
        --       includeInlayParameterNameHintsWhenArgumentMatchesName = false,
        --       includeInlayFunctionParameterTypeHints = true,
        --       includeInlayVariableTypeHints = true,
        --       includeInlayPropertyDeclarationTypeHints = true,
        --       includeInlayFunctionLikeReturnTypeHints = true,
        --       includeInlayEnumMemberValueHints = true,
        --     },
        --   },
        -- },
      }

      vim.lsp.config['eslint'] = {
        capabilities = capabilities,
      }

      vim.lsp.config['dockerls'] = {
        capabilities = capabilities,
      }


      vim.lsp.config['zls'] = {
        capabilities = capabilities,
      }

      vim.lsp.config['yamlls'] = {
        capabilities = capabilities,
      }

      vim.lsp.config['tailwindcss'] = {
        capabilities = capabilities,
        init_options = {
          userLanguages = {
            typescript = 'typescriptreact',
          },
        }
      }

      vim.lsp.config['gopls'] = {
        capabilities = capabilities,
      }

      -- nix
      vim.lsp.config['rnix'] = {
        capabilities = capabilities,
      }

      -- protocol buffer
      vim.lsp.config['buf_ls'] = {
        capabilities = capabilities,
      }

      -- docker compose
      vim.lsp.config['docker_compose_language_service'] = {
        capabilities = capabilities,
      }

      -- cobol
      vim.lsp.config['cobol_ls'] = {
        capabilities = capabilities,
      }

      -- svelte
      vim.lsp.config['svelte'] = {
        capabilities = capabilities,
      }

      vim.lsp.config['pylsp'] = {
        capabilities = capabilities,
        settings = {
          python = {
            analysis = {
              inlayHints = {
                variableTypes = true,
                functionReturnTypes = true,
                callArgumentNames = "all",
                propertyDeclarationTypes = true,
                parameterTypes = true,
              },
            },
          },
        }
      }

      -- python
      vim.lsp.config['pyright'] = {
        capabilities = capabilities,
        settings = {
          python = {
            analysis = {
              inlayHints = {
                variableTypes = true,
                functionReturnTypes = true,
                callArgumentNames = "all",
                propertyDeclarationTypes = true,
                parameterTypes = true,
              },
            },
          },
        }
      }

      -- bash
      vim.lsp.config['bashls'] = {
        capabilities = capabilities,
      }

      -- protocol buffer (kích hoạt riêng theo filetype)
      vim.lsp.config['buf_language_server'] = {
        capabilities = capabilities,
      }

      vim.lsp.config.lemminx = {
        capabilities = capabilities
      }

      vim.lsp.config.cssls = {
        capabilities = capabilities
      }

      vim.lsp.config.jsonls = {
        capabilities = capabilities
      }

      vim.lsp.config.odoo_ls = {
        cmd = {
          vim.fn.expand('/home/dat.tran5/.local/share/nvim/odoo/odoo_ls_server'),
          '--stdlib',
          '/home/dat.tran5/.local/share/nvim/odoo/typeshed/stdlib',
        },
        filetypes = {'javascript', 'xml', 'python'},
      }

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "proto",
        callback = function()
          vim.lsp.enable('buf_language_server')
        end,
      })
      vim.lsp.enable({
        'lua_ls',
        'ts_ls',
        'eslint',
        'zls',
        'yamlls',
        'tailwindcss',
        'gopls',
        'rnix',
        'buf_ls',
        'docker_compose_language_service',
        'cobol_ls',
        'svelte',
        'pyright',
        'bashls',
        'lemminx',
        "cssls",
        "pylsp",
        "jsonls",
        "odoo_ls",
        "dockerls",
      })

      -- lsp kepmap setting
      vim.keymap.set("n", "K", function() vim.lsp.buf.hover({ border = "rounded" }) end, { desc = "Hover Documentation" })
      -- vim.keymap.set("i", "<C-s>", function() vim.lsp.buf.signature_help({ border = "rounded", anchor_bias = 'above' }) end, { desc = "Lsp signature help" })
      vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { desc = "Go to Implementation" })
      vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to Definition" })
      vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "Go to Declaration" })
      vim.keymap.set("n", "gr", vim.lsp.buf.references, { desc = "Go to References" })
      vim.keymap.set("n", "gy", vim.lsp.buf.type_definition, { desc = "Go to Type Definition" })
      vim.keymap.set("n", "gf", vim.lsp.buf.incoming_calls, { desc = "Go to Incoming Calls" })
      vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename Symbol" })
      vim.keymap.set({ "n", "v" }, "<leader>ca", require("fzf-lua").lsp_code_actions, { desc = "Code Action" })
      vim.keymap.set("n", "<leader>ih", function()
        local enabled = vim.lsp.inlay_hint.is_enabled()
        vim.lsp.inlay_hint.enable(not enabled)
      end, { desc = "Toggle Inlay Hints" })
    end,
  },
}
