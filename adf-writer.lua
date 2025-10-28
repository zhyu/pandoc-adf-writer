-- Pandoc custom writer for Atlassian Document Format (ADF)
-- Usage: pandoc --to=adf-writer.lua input.md -o output.json

-- JSON encoding helper - safe and robust version
local function encode_json(obj, indent)
  indent = indent or 0
  local indent_str = string.rep("  ", indent)
  local next_indent_str = string.rep("  ", indent + 1)

  if obj == nil then
    return "null"
  end

  local obj_type = type(obj)

  if obj_type == "boolean" then
    return obj and "true" or "false"
  elseif obj_type == "number" then
    return tostring(obj)
  elseif obj_type == "string" then
    -- Escape string for JSON
    local escaped = obj:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub('\r', '\\r'):gsub('\t', '\\t')
    return '"' .. escaped .. '"'
  elseif obj_type == "table" then
    -- Check if it's an array (all integer keys from 1 to n)
    local is_array = true
    local max_index = 0
    local count = 0
    for k, v in pairs(obj) do
      count = count + 1
      if type(k) ~= "number" or k < 1 or k ~= math.floor(k) then
        is_array = false
        break
      end
      max_index = math.max(max_index, k)
    end

    if is_array and count > 0 and max_index == count then
      -- Encode as array
      local parts = {}
      for i, v in ipairs(obj) do
        local encoded = encode_json(v, indent + 1)
        table.insert(parts, next_indent_str .. encoded)
      end
      if #parts == 0 then return "[]" end
      return "[\n" .. table.concat(parts, ",\n") .. "\n" .. indent_str .. "]"
    else
      -- Encode as object with preferred key ordering
      local parts = {}
      local keys = {}
      for k in pairs(obj) do
        table.insert(keys, k)
      end

      -- Define preferred key order for ADF nodes
      local key_order = {version = 1, type = 2, attrs = 3, content = 4, text = 5, marks = 6}

      table.sort(keys, function(a, b)
        local order_a = key_order[a] or 99
        local order_b = key_order[b] or 99
        if order_a ~= order_b then
          return order_a < order_b
        end
        return a < b
      end)

      for _, k in ipairs(keys) do
        local v = obj[k]
        local key_str = '"' .. tostring(k) .. '"'
        local val_str = encode_json(v, indent + 1)
        table.insert(parts, next_indent_str .. key_str .. ": " .. val_str)
      end

      if #parts == 0 then return "{}" end
      return "{\n" .. table.concat(parts, ",\n") .. "\n" .. indent_str .. "}"
    end
  else
    return "null"
  end
end

-- Helper function to create ADF node
local function node(type, content, attrs, marks)
  local n = {type = type}
  if attrs then n.attrs = attrs end
  if content then n.content = content end
  if marks and #marks > 0 then n.marks = marks end
  return n
end

-- Helper function to create text node with marks
local function text_node(text, marks)
  local n = {type = "text", text = text}
  if marks and #marks > 0 then
    n.marks = marks
  end
  return n
end

-- Helper function to merge marks from inlines
local function collect_marks(inline)
  local marks = {}

  -- Walk through the inline element to collect marks
  if inline.tag == "Strong" then
    table.insert(marks, {type = "strong"})
  elseif inline.tag == "Emph" then
    table.insert(marks, {type = "em"})
  elseif inline.tag == "Code" then
    table.insert(marks, {type = "code"})
  elseif inline.tag == "Strikeout" then
    table.insert(marks, {type = "strike"})
  elseif inline.tag == "Underline" then
    table.insert(marks, {type = "underline"})
  elseif inline.tag == "Link" then
    table.insert(marks, {type = "link", attrs = {href = inline.target}})
  end

  return marks
end

-- Helper function to check if two mark arrays are equal
local function marks_equal(marks1, marks2)
  if marks1 == nil and marks2 == nil then return true end
  if marks1 == nil or marks2 == nil then return false end
  if #marks1 ~= #marks2 then return false end

  -- For simplicity, we'll do a JSON-style comparison
  -- This works because marks should be in consistent order
  for i, mark1 in ipairs(marks1) do
    local mark2 = marks2[i]
    if mark1.type ~= mark2.type then return false end

    -- Compare attrs if they exist
    if mark1.attrs or mark2.attrs then
      if not mark1.attrs or not mark2.attrs then return false end
      -- For now, just check href (main use case for links)
      if mark1.attrs.href ~= mark2.attrs.href then return false end
    end
  end

  return true
end

-- Helper function to consolidate consecutive text nodes with same marks
local function consolidate_text_nodes(nodes)
  if #nodes <= 1 then return nodes end

  local consolidated = {}
  local i = 1

  while i <= #nodes do
    local current = nodes[i]

    -- If it's a text node, try to merge with following text nodes
    if current.type == "text" then
      local merged_text = current.text
      local current_marks = current.marks
      local j = i + 1

      -- Look ahead for consecutive text nodes with same marks
      while j <= #nodes and nodes[j].type == "text" and marks_equal(current_marks, nodes[j].marks) do
        merged_text = merged_text .. nodes[j].text
        j = j + 1
      end

      -- Create consolidated node
      table.insert(consolidated, text_node(merged_text, current_marks))
      i = j
    else
      -- Non-text node, just add it
      table.insert(consolidated, current)
      i = i + 1
    end
  end

  return consolidated
end

-- Helper function to flatten inline content into text nodes with marks
local function process_inlines(inlines, accumulated_marks)
  accumulated_marks = accumulated_marks or {}
  local result = {}

  for _, inline in ipairs(inlines) do
    if inline.tag == "Str" then
      table.insert(result, text_node(inline.text, accumulated_marks))
    elseif inline.tag == "Space" then
      table.insert(result, text_node(" ", accumulated_marks))
    elseif inline.tag == "SoftBreak" then
      table.insert(result, text_node(" ", accumulated_marks))
    elseif inline.tag == "LineBreak" then
      table.insert(result, node("hardBreak"))
    elseif inline.tag == "Strong" or inline.tag == "Emph" or inline.tag == "Strikeout" or inline.tag == "Underline" then
      -- Add mark to accumulated marks and process children
      local new_marks = {}
      for _, m in ipairs(accumulated_marks) do
        table.insert(new_marks, m)
      end

      if inline.tag == "Strong" then
        table.insert(new_marks, {type = "strong"})
      elseif inline.tag == "Emph" then
        table.insert(new_marks, {type = "em"})
      elseif inline.tag == "Strikeout" then
        table.insert(new_marks, {type = "strike"})
      elseif inline.tag == "Underline" then
        table.insert(new_marks, {type = "underline"})
      end

      local children = process_inlines(inline.content, new_marks)
      for _, child in ipairs(children) do
        table.insert(result, child)
      end
    elseif inline.tag == "Code" then
      -- Code is a mark in ADF
      local new_marks = {}
      for _, m in ipairs(accumulated_marks) do
        table.insert(new_marks, m)
      end
      table.insert(new_marks, {type = "code"})
      table.insert(result, text_node(inline.text, new_marks))
    elseif inline.tag == "Link" then
      -- Link is a mark in ADF
      local new_marks = {}
      for _, m in ipairs(accumulated_marks) do
        table.insert(new_marks, m)
      end
      table.insert(new_marks, {type = "link", attrs = {href = inline.target}})

      local children = process_inlines(inline.content, new_marks)
      for _, child in ipairs(children) do
        table.insert(result, child)
      end
    else
      -- For other inline types, try to process as text
      if inline.content then
        local children = process_inlines(inline.content, accumulated_marks)
        for _, child in ipairs(children) do
          table.insert(result, child)
        end
      end
    end
  end

  -- Consolidate consecutive text nodes before returning
  return consolidate_text_nodes(result)
end

-- Process block elements
local function process_block(block)
  if block.tag == "Para" then
    return node("paragraph", process_inlines(block.content))

  elseif block.tag == "Header" then
    return node("heading", process_inlines(block.content), {level = block.level})

  elseif block.tag == "CodeBlock" then
    local lang = nil
    if block.classes and #block.classes > 0 then
      lang = block.classes[1]
    end
    return node("codeBlock", {text_node(block.text, nil)}, lang and {language = lang} or nil)

  elseif block.tag == "BlockQuote" then
    local content = {}
    for _, b in ipairs(block.content) do
      table.insert(content, process_block(b))
    end
    return node("blockquote", content)

  elseif block.tag == "BulletList" then
    local items = {}
    for _, item in ipairs(block.content) do
      local item_content = {}
      for _, b in ipairs(item) do
        table.insert(item_content, process_block(b))
      end
      table.insert(items, node("listItem", item_content))
    end
    return node("bulletList", items)

  elseif block.tag == "OrderedList" then
    local items = {}
    for _, item in ipairs(block.content) do
      local item_content = {}
      for _, b in ipairs(item) do
        table.insert(item_content, process_block(b))
      end
      table.insert(items, node("listItem", item_content))
    end
    -- Extract the starting number from listAttributes
    local order = 1
    if block.listAttributes and block.listAttributes[1] then
      order = block.listAttributes[1]
    elseif block.start then
      order = block.start
    end
    return node("orderedList", items, {order = order})

  elseif block.tag == "HorizontalRule" then
    return node("rule")

  elseif block.tag == "Table" then
    local rows = {}

    -- Process header row if it exists
    if block.head and block.head.rows and #block.head.rows > 0 then
      for _, row in ipairs(block.head.rows) do
        local cells = {}
        for _, cell in ipairs(row.cells) do
          local cell_content = {}
          for _, b in ipairs(cell.contents) do
            table.insert(cell_content, process_block(b))
          end
          -- Ensure at least one paragraph in cell
          if #cell_content == 0 then
            cell_content = {node("paragraph", {})}
          end
          table.insert(cells, node("tableHeader", cell_content, {}))
        end
        table.insert(rows, node("tableRow", cells))
      end
    end

    -- Process body rows
    if block.bodies and #block.bodies > 0 then
      for _, body in ipairs(block.bodies) do
        if body.body and #body.body > 0 then
          for _, row in ipairs(body.body) do
            local cells = {}
            for _, cell in ipairs(row.cells) do
              local cell_content = {}
              for _, b in ipairs(cell.contents) do
                table.insert(cell_content, process_block(b))
              end
              -- Ensure at least one paragraph in cell
              if #cell_content == 0 then
                cell_content = {node("paragraph", {})}
              end
              table.insert(cells, node("tableCell", cell_content, {}))
            end
            table.insert(rows, node("tableRow", cells))
          end
        end
      end
    end

    return node("table", rows, {isNumberColumnEnabled = false, layout = "default"})

  elseif block.tag == "Plain" then
    -- Plain text blocks should become paragraphs
    return node("paragraph", process_inlines(block.content))

  else
    -- For unsupported block types, return empty paragraph
    return node("paragraph", {})
  end
end

-- Main Writer function
function Writer(doc, opts)
  local blocks = {}

  -- Process all blocks in the document
  for _, block in ipairs(doc.blocks) do
    table.insert(blocks, process_block(block))
  end

  -- Create ADF document structure
  local adf_doc = {
    version = 1,
    type = "doc",
    content = blocks
  }

  -- Convert to JSON and return
  return encode_json(adf_doc)
end

-- Template function - return empty string for non-standalone output
function Template()
  return "$body$"
end
