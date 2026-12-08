-- :Disasm — pipe objdump of the current binary into a scratch buffer.
-- Usage:
--   :Disasm            full .text disassembly, Intel syntax
--   :Disasm main       only that symbol
--   :Disasm main!      symbol + raw bytes (/r)
local function run(cmd)
  local out = vim.fn.systemlist(cmd)
  if vim.v.shell_error ~= 0 then
    vim.notify('Disasm failed: ' .. (out[#out] or cmd), vim.log.levels.ERROR)
    return nil
  end
  return out
end

function _G.__disasm(opts)
  local file = vim.api.nvim_buf_get_name(0)
  if file == '' or vim.fn.filereadable(file) == 0 then
    vim.notify('Disasm: no file on disk in this buffer', vim.log.levels.WARN)
    return
  end
  if vim.fn.executable('objdump') == 0 then
    vim.notify('Disasm: objdump not found', vim.log.levels.ERROR)
    return
  end

  local target = vim.trim(opts.args or '')
  local raw = target:sub(-1) == '!'
  if raw then target = target:sub(1, -2) end

  local args = { 'objdump', '-d', '-M', 'intel' }
  if raw then table.insert(args, '-r') end
  vim.list_extend(args, { '--', file })

  local lines = run(args)
  if not lines then return end

  -- Symbol filter: keep lines under the matching label until the next label.
  if target ~= '' then
    local kept, keep = {}, false
    for _, l in ipairs(lines) do
      if l:match('^%x+ <[^>]+>:') then
        if keep then break end
        if l:find('<' .. target .. '>:', 1, true) then
          keep = true
        end
      elseif keep and l:match('^Disassembly of section') then
        break
      end
      if keep then table.insert(kept, l) end
    end
    if #kept == 0 then      vim.notify('Disasm: symbol not found: ' .. target, vim.log.levels.WARN)
      return
    end
    lines = kept
  end

  vim.cmd('botright new')
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = 'asm'
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  pcall(function() vim.treesitter.start(buf, 'asm') end)
  vim.cmd('normal! gg')
end

vim.api.nvim_create_user_command('Disasm', function(o) _G.__disasm(o) end, {
  nargs = '?',
  complete = 'file',
  desc = 'Disassemble current binary with objdump (optional: symbol, add ! for raw bytes)',
})
