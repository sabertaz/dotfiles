return {
  {
    "saghen/blink.cmp",
    opts = {
      keymap = {
        ["<Tab>"] = {
          function(cmp)
            if cmp.is_visible() then
              return cmp.select_next()
            end
          end,
          "snippet_forward",
          "fallback",
        },
        ["<S-Tab>"] = { "select_prev", "fallback" },
      },
    },
    dependencies = {
      "saghen/blink.lib",
    },
    build = function()
      require("blink.cmp").build():pwait()

      -- Work around cargo 1.101's new build-dir layout, which leaves the cdylib in
      -- target/release/build/blink-cmp-fuzzy/<hash>/out instead of target/release,
      -- where blink.cmp expects to find it.
      local ok, files = pcall(require, "blink.cmp.fuzzy.download.files")
      if not ok then
        return
      end
      local ext = files.get_lib_extension()
      local out_dir = files.root_dir .. "/target/release/build/blink-cmp-fuzzy"
      local built = {}
      for _, name in ipairs({ "libblink_cmp_fuzzy" .. ext, "blink_cmp_fuzzy" .. ext }) do
        vim.list_extend(built, vim.fn.glob(out_dir .. "/*/out/" .. name, false, true))
      end
      if #built == 0 then
        return
      end
      table.sort(built, function(a, b)
        return vim.fn.getftime(a) > vim.fn.getftime(b)
      end)
      local dest = files.lib_path
      if vim.fn.filereadable(dest) == 1 and vim.fn.getftime(dest) >= vim.fn.getftime(built[1]) then
        return
      end
      vim.fn.mkdir(files.lib_folder, "p")
      local copied, err = vim.uv.fs_copyfile(built[1], dest)
      if not copied then
        vim.notify("Failed to copy blink_cmp_fuzzy library: " .. tostring(err), vim.log.levels.ERROR)
      end
    end,
  },
}
