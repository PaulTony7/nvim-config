-- Obsidian vault integration.
-- Vault: ~/Notes (see ~/Notes/.obsidian)
-- Commands come from obsidian.nvim (legacy_commands = false), all under :Obsidian.
local vault = vim.fn.expand('~/Notes')

return {
  workspaces = {
    { name = 'notes', path = vault },
  },

  -- Only :Obsidian* commands
  legacy_commands = false,

  -- Keep notes flat (documents are written directly into the vault dir)
  notes_subdir = nil,
  new_notes_location = 'current_dir',

  -- wikilink style, shortest-path display (matches Obsidian's default)
  link = {
    style = 'wiki',
    format = 'shortest',
    auto_update = false,
  },

  -- [[links]] and #tags completion is provided by obsidian-ls (built in, 3.16+)

  -- Selection prompts routed through telescope
  picker = {
    name = 'telescope.nvim',
  },

  search = {
    -- newest first, like Obsidian's search panel
    sort_by = 'modified',
    sort_reversed = true,
    max_lines = 1000,
  },

  -- Daily notes go to Journal/ (matches ~/Notes/.obsidian/daily-notes.json),
  -- file names are YYYY-MM-DD, no tags injected
  daily_notes = {
    enabled = true,
    folder = 'Journal',
    date_format = '%Y-%m-%d',
    default_tags = {},
    workdays_only = false,
  },

  -- Pasted images land in Resources/, markdown image links kept relative
  attachments = {
    folder = 'Resources',
    confirm_img_paste = true,
  },

  -- Keep Obsidian-style YAML frontmatter untouched
  frontmatter = {
    enabled = true,
  },

  -- Render [[links]]/tags via highlighting (conceal) in a lightweight way
  ui = {
    enabled = true,
    external_link_icon = { char = '', hl_group = 'ObsidianExtLinkIcon' },
    reference_text = { hl_group = 'ObsidianRefText' },
    highlight_text = { hl_group = 'ObsidianHighlightText' },
    tags = { hl_group = 'ObsidianTag' },
    block_ids = { hl_group = 'ObsidianBlockID' },
    hl_groups = {
      ObsidianTodo = { bold = true, fg = '#f78c6c' },
      ObsidianDone = { bold = true, fg = '#89ddff' },
      ObsidianRightArrow = { bold = true, fg = '#f78c6c' },
      ObsidianTildeDeletion = { bold = true, fg = '#ff5370' },
      ObsidianRefText = { underline = true, fg = '#c792ea' },
      ObsidianExtLinkIcon = { fg = '#c792ea' },
      ObsidianTag = { italic = true, fg = '#89ddff' },
      ObsidianBlockID = { italic = true, fg = '#89ddff' },
      ObsidianHighlightText = { bg = '#756435' },
    },
  },
}
