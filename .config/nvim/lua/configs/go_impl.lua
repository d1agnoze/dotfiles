local null_ls = require "null-ls"

return {
  name = "go_impl",
  method = null_ls.methods.CODE_ACTION,
  filetypes = { "go" },
  generator = {
    fn = function(params)
      if vim.fn.executable "impl" ~= 1 then
        return
      end

      local ok, parser = pcall(vim.treesitter.get_parser, params.bufnr, "go")
      if not ok or not parser then
        return
      end
      parser:parse()

      local node = vim.treesitter.get_node {
        bufnr = params.bufnr,
        lang = "go",
        pos = { params.range.row - 1, params.range.col - 1 },
      }
      while node and node:type() ~= "type_spec" do
        node = node:parent()
      end
      local type_node = node and node:field("type")[1]
      if not type_node or type_node:type() ~= "struct_type" then
        return
      end

      return {
        {
          title = "Implement interface… (Telescope)",
          action = function()
            if vim.api.nvim_get_current_buf() == params.bufnr then
              -- impl reads the receiver and existing methods from disk.
              vim.cmd "silent noautocmd write"
              require("go-impl").open()
            end
          end,
        },
      }
    end,
  },
}
