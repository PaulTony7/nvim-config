-- Align markdown tables on save (buffer-local, only real markdown tables).
-- Pads cells so every column is the same width; preserves alignment markers
-- (:---:, ---:, :---) and leaves rows outside a contiguous table block alone.
local M = {}

local sep_cell = function(cell)
  local s = vim.trim(cell)
  return s:match('^:?%-+$') or s:match('^:?%-+:$')
end

local function is_separator(line)
  if not line:match('|') then return false end
  local cells = vim.split(vim.trim(line):gsub('^|', ''):gsub('|$', ''), '|')
  if #cells < 1 then return false end
  for _, c in ipairs(cells) do
    if not sep_cell(c) then return false end
  end
  return true
end

-- Split a table row into cells, respecting escaped pipes and inline code.
local function split_row(line)
  local trimmed = vim.trim(line)
  if trimmed:sub(1, 1) == '|' then trimmed = trimmed:sub(2) end
  if trimmed:sub(-1) == '|' then trimmed = trimmed:sub(1, -2) end

  local cells, cur, in_code, i = {}, {}, false, 1
  while i <= #trimmed do
    local ch = trimmed:sub(i, i)
    if ch == '\\' and trimmed:sub(i + 1, i + 1) == '|' then
      table.insert(cur, '\\|')
      i = i + 2
    elseif ch == '`' then
      in_code = not in_code
      table.insert(cur, ch)
      i = i + 1
    elseif ch == '|' and not in_code then
      table.insert(cells, table.concat(cur))
      cur = {}
      i = i + 1
    else
      table.insert(cur, ch)
      i = i + 1
    end
  end
  table.insert(cells, table.concat(cur))
  return cells
end

-- Display width: count double-width CJK/emoji as 2 columns.
local function display_width(s)
  local w = 0
  for _, cp in ipairs(vim.fn.str2list(s)) do
    if (cp >= 0x1100 and cp <= 0x115F) or (cp >= 0x2E80 and cp <= 0xA4CF)
      or (cp >= 0xAC00 and cp <= 0xD7A3) or (cp >= 0xF900 and cp <= 0xFAFF)
      or (cp >= 0xFE30 and cp <= 0xFE6F) or (cp >= 0xFF00 and cp <= 0xFF60)
      or (cp >= 0xFFE0 and cp <= 0xFFE6) or (cp >= 0x1F300 and cp <= 0x1FAFF)
    then
      w = w + 2
    else
      w = w + 1
    end
  end
  return w
end

local function pad(s, width, align)
  local padw = math.max(width - display_width(s), 0)
  if align == 'right' then
    return string.rep(' ', padw) .. s
  elseif align == 'center' then
    local l = math.floor(padw / 2)
    return string.rep(' ', l) .. s .. string.rep(' ', padw - l)
  end
  return s .. string.rep(' ', padw)
end

-- Returns formatted lines for a table block, or nil if not a valid table.
function M.format_table(lines)
  if #lines < 2 then return nil end
  local rows = {}
  for _, line in ipairs(lines) do
    rows[#rows + 1] = split_row(line)
  end

  -- Column count = widest row
  local ncols = 0
  for _, r in ipairs(rows) do ncols = math.max(ncols, #r) end

  local aligns = {}
  for c = 1, ncols do
    local sep = (rows[2] or {})[c]
    local s = sep and vim.trim(sep) or ''
    if s:match('^:.*:$') then
      aligns[c] = 'center'
    elseif s:match(':$') then
      aligns[c] = 'right'
    else
      aligns[c] = 'left'
    end
  end

  -- Column width = widest data cell (min 3 for "---"); monospace target
  local widths = {}
  for c = 1, ncols do widths[c] = 3 end
  for ri, r in ipairs(rows) do
    if ri ~= 2 then
      for c = 1, ncols do
        widths[c] = math.max(widths[c], display_width(vim.trim(r[c] or '')))
      end
    end
  end

  local out = {}
  for ri, r in ipairs(rows) do
    local cells = {}
    for c = 1, ncols do
      local w = widths[c]
      local cell
      if ri == 2 then
        -- separator widened/trimmed to the exact column width
        local sep = vim.trim(r[c] or '')
        local lcolon = sep:match('^:') ~= nil
        local rcolon = sep:match(':$') ~= nil
        local inner = math.max(w - (lcolon and 1 or 0) - (rcolon and 1 or 0), 3)
        cell = (lcolon and ':' or '') .. string.rep('-', inner) .. (rcolon and ':' or '')
        cell = pad(cell, w, 'left')
      else
        cell = pad(vim.trim(r[c] or ''), w, aligns[c])
      end
      cells[#cells + 1] = ' ' .. cell
    end
    out[ri] = '|' .. table.concat(cells, ' |') .. ' |'
  end
  return out
end

function M.align_buffer(bufnr)
  bufnr = bufnr or 0
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local i = 1
  local changed = false
  while i < #lines do
    if lines[i]:match('|') and is_separator(lines[i + 1] or '') then
      local stop = i + 1
      while (lines[stop + 1] or ''):match('^%s*|')
        and not (lines[stop + 1] or ''):match('^%s*<!%-%-')
        and not (lines[stop + 1] or ''):match('^\t')
      do
        stop = stop + 1
      end
      local block = {}
      for k = i, stop do block[#block + 1] = lines[k] end
      local formatted = M.format_table(block)
      if formatted then
        for k, line in ipairs(formatted) do
          if line ~= lines[i + k - 1] then
            vim.api.nvim_buf_set_lines(bufnr, i + k - 2, i + k - 1, false, { line })
            changed = true
          end
        end
      end
      i = stop + 1
    else
      i = i + 1
    end
  end
  return changed
end

return M
