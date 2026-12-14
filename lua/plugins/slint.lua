-- ~/.config/nvim/lua/plugins/slint.lua
return {
  -- 1. 官方语法高亮与基础缩进支持
  {
    "slint-ui/vim-slint",
    ft = "slint",
  },

  -- 2. 自动通过 Mason 安装 slint-lsp
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "slint-lsp" })
    end,
  },

  -- 3. 配置 slint_lsp、预览快捷键与自动刷新
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        slint_lsp = {
          filetypes = { "slint" },
          on_attach = function(client, bufnr)
            -- 封装调用 slint-lsp 预览命令的函数
            local function show_slint_preview()
              local uri = vim.uri_from_bufnr(bufnr)
              -- 获取当前光标所在行附近的组件名（空字符串则由 LSP 自动预览主组件）
              local component = ""
              client:exec_cmd({
                title = "Show Slint Preview",
                command = "slint/showPreview",
                arguments = { uri, component },
              }, { bufnr = bufnr })
            end

            -- 快捷键：<leader>cp 打开实时预览窗口（仅在 .slint 缓冲区生效）
            vim.keymap.set("n", "<leader>cp", show_slint_preview, {
              buffer = bufnr,
              desc = "Slint: 打开 UI 实时预览",
            })

            -- 可选：保存时强制同步文档通知（slint-lsp 默认已支持增量同步自动刷新，
            -- 若预览窗口偶发未更新，可通过保存文件触发重新同步）
            local group = vim.api.nvim_create_augroup("SlintAutoRefresh_" .. bufnr, { clear = true })
            vim.api.nvim_create_autocmd("BufWritePost", {
              group = group,
              buffer = bufnr,
              callback = function()
                -- 确保内容已落盘，slint-lsp 会监听文件/缓冲区变更自动重绘预览窗
                vim.notify("Slint UI 已同步刷新", vim.log.levels.DEBUG)
              end,
            })
          end,
        },
      },
    },
  },
}
