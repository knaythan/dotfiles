-- After typing `>` to finish an opening HTML tag, insert `</name>` using layout rules:
--   • Block / structural tags: blank indented line for content, then `</tag>` aligned
--     with the opening line (e.g. html, head, body, div).
--   • Phrasing / compact tags: `</tag>` on the same line as `>` (e.g. title, span, a).
-- Incomplete documents are often parsed under a treesitter `ERROR` node with no `element`
-- wrapper; we still find the innermost `start_tag` at the cursor.
--
-- Works with nvim-ts-autotag `enable_close = false` for `html` so it does not also
-- insert an inline closing tag.

local M = {}

-- Phrasing-style tags: closing tag immediately after `>` on the same line.
local same_line_close = {
  title = true,
  span = true,
  a = true,
  strong = true,
  em = true,
  b = true,
  i = true,
  u = true,
  s = true,
  small = true,
  sub = true,
  sup = true,
  mark = true,
  del = true,
  ins = true,
  cite = true,
  abbr = true,
  q = true,
  dfn = true,
  time = true,
  code = true,
  kbd = true,
  samp = true,
  var = true,
  data = true,
  bdi = true,
  bdo = true,
  ruby = true,
  rt = true,
  rp = true,
  label = true,
  button = true,
  option = true,
  h1 = true,
  h2 = true,
  h3 = true,
  h4 = true,
  h5 = true,
  h6 = true,
}

local void_elements = {
  area = true,
  base = true,
  br = true,
  col = true,
  embed = true,
  hr = true,
  img = true,
  input = true,
  link = true,
  meta = true,
  param = true,
  source = true,
  track = true,
  wbr = true,
}

local function in_forbidden_context(node)
  local n = node
  while n do
    local t = n:type()
    if t == 'script_element' or t == 'style_element' then
      return true
    end
    if t == 'quoted_attribute_value' or t == 'attribute_value' then
      return true
    end
    n = n:parent()
  end
  return false
end

--- Treesitter ranges are half-open [start, end). `byte_col` is 0-based byte index.
local function byte_in_node_range(row0, byte_col, n)
  local sr, sc, er, ec = n:range()
  if row0 < sr or row0 > er then
    return false
  end
  if row0 == sr and byte_col < sc then
    return false
  end
  if row0 == er and byte_col >= ec then
    return false
  end
  return true
end

--- Innermost `start_tag` that contains the cursor (works inside TS `ERROR` recovery nodes).
local function find_start_tag_at_cursor(node, row0, byte_col)
  local cur = node
  while cur do
    if cur:type() == 'start_tag' and byte_in_node_range(row0, byte_col, cur) then
      return cur
    end
    cur = cur:parent()
  end
end

local function find_enclosing_element(start_tag)
  local cur = start_tag:parent()
  while cur do
    if cur:type() == 'element' then
      return cur
    end
    cur = cur:parent()
  end
end

local function element_has_end_tag(element)
  for child in element:iter_children() do
    if child:type() == 'end_tag' then
      return true
    end
  end
  return false
end

local function get_tag_name(start_tag, bufnr)
  for child in start_tag:iter_children() do
    if child:type() == 'tag_name' then
      return vim.treesitter.get_node_text(child, bufnr):lower()
    end
  end
end

local function start_tag_self_closing(start_tag, bufnr)
  local text = vim.treesitter.get_node_text(start_tag, bufnr)
  return text:find('/%s*>') ~= nil or text:find('/>$') ~= nil
end

--- One level of indent from buffer options (spaces or tab).
local function one_shift(bufnr)
  if vim.bo[bufnr].expandtab then
    return string.rep(' ', vim.fn.shiftwidth())
  end
  return '\t'
end

function M.after_gt()
  vim.schedule(M._after_gt_impl)
end

function M._after_gt_impl()
  local bufnr = vim.api.nvim_get_current_buf()
  if vim.bo[bufnr].filetype ~= 'html' then
    return
  end

  -- get_node() needs a parsed tree; highlighting parses async — force sync parse.
  do
    local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
    if ok and parser then
      parser:parse()
    end
  end

  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local row0 = row - 1
  local line = vim.api.nvim_buf_get_lines(bufnr, row0, row0 + 1, false)[1] or ''
  if #line == 0 or line:sub(-1) ~= '>' then
    return
  end

  -- `col` is 0-based byte index of the cursor; it may sit on `>` (#line-1) or just past it (#line).
  if col < #line - 1 then
    return
  end

  local byte_col = math.min(col, #line - 1)
  local node = vim.treesitter.get_node({ bufnr = bufnr, pos = { row0, byte_col } })
  if not node or in_forbidden_context(node) then
    return
  end

  local start_tag = find_start_tag_at_cursor(node, row0, byte_col)
  if not start_tag then
    return
  end

  local element = find_enclosing_element(start_tag)
  if element and element_has_end_tag(element) then
    return
  end

  if start_tag_self_closing(start_tag, bufnr) then
    return
  end

  local name = get_tag_name(start_tag, bufnr)
  if not name or void_elements[name] then
    return
  end

  local indent = line:match('^(%s*)') or ''
  local close = '</' .. name .. '>'

  if same_line_close[name] then
    -- Cursor may be on `>` (col == #line - 1) or just past it; always append after the full open line.
    local after_gt = #line
    vim.api.nvim_buf_set_lines(bufnr, row0, row0 + 1, false, { line .. close })
    vim.api.nvim_win_set_cursor(0, { row, after_gt })
    return
  end

  -- Block-style: opening line, indented blank line for content, closing aligned with open.
  local inner = indent .. one_shift(bufnr)
  vim.api.nvim_buf_set_lines(bufnr, row0, row0 + 1, false, {
    line,
    inner,
    indent .. close,
  })
  vim.api.nvim_win_set_cursor(0, { row + 1, #inner })
end

function M.attach(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  pcall(vim.keymap.del, 'i', '>', { buffer = bufnr })
  vim.keymap.set(
    'i',
    '>',
    '><Cmd>lua require("html_multiline_close").after_gt()<CR>',
    { buffer = bufnr, silent = true }
  )
end

return M
