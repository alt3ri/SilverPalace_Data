local Options = {}

local function Read(option, ...)
  for i = 1, select("#", ...) do
    local key = select(i, ...)
    if nil ~= option[key] then
      return option[key]
    end
  end
end

function Options.Normalize(source)
  if type(source) ~= "table" then
    return nil, nil, "Options\229\191\133\233\161\187\230\152\175table"
  end
  local labels, values, seen, labelCounts = {}, {}, {}, {}
  for index = 1, #source do
    local item = source[index]
    local label, value
    if type(item) == "table" then
      value = Read(item, "Value", "value", "Id", "id")
      label = Read(item, "Label", "label", "DisplayName", "displayName")
      if nil == value then
        value = label
      end
      if nil == label then
        label = value
      end
    else
      value, label = item, item
    end
    if type(value) ~= "string" and type(value) ~= "number" and type(value) ~= "boolean" or nil == label or tostring(label) == "" or type(value) == "number" and (value ~= value or value == math.huge or value == -math.huge) then
      return nil, nil, "Options[" .. tostring(index) .. "]\229\191\133\233\161\187\229\140\133\229\144\171Label\229\146\140String/Number/Boolean\231\177\187\229\158\139\231\154\132Value"
    end
    local valueKey = type(value) .. ":" .. tostring(value)
    if seen[valueKey] then
      return nil, nil, "Options\233\128\137\233\161\185\229\128\188\233\135\141\229\164\141: " .. tostring(value)
    end
    seen[valueKey] = true
    labels[index], values[index] = tostring(label), value
    labelCounts[labels[index]] = (labelCounts[labels[index]] or 0) + 1
  end
  local used = {}
  for index, label in ipairs(labels) do
    if labelCounts[label] > 1 then
      label = label .. " \194\183 " .. tostring(values[index])
    end
    local base, suffix = label, 1
    while used[label] do
      suffix = suffix + 1
      label = base .. " (" .. tostring(suffix) .. ")"
    end
    used[label], labels[index] = true, label
  end
  return labels, values
end

function Options.FindIndex(params, value)
  if nil == value then
    return nil
  end
  for index, optionValue in ipairs(params.optionvalues or {}) do
    if optionValue == value then
      return index
    end
  end
  for index, optionValue in ipairs(params.optionvalues or {}) do
    if tostring(optionValue) == tostring(value) then
      return index
    end
  end
  for index, label in ipairs(params.elements or {}) do
    if label == tostring(value) then
      return index
    end
  end
  if type(value) == "number" and 0 == value % 1 and nil ~= (params.elements or {})[value + 1] then
    return value + 1
  end
end

function Options.ReadSelected(widget, params)
  local selected = widget:GetSelectedOption()
  for index, label in ipairs(params.elements or {}) do
    if label == selected then
      local value = (params.optionvalues or {})[index]
      if nil == value then
        value = label
      end
      return value, index
    end
  end
end

function Options.Populate(widget, params, search)
  params.comboUpdating = true
  widget:ClearOptions()
  widget.SelectedOption = ""
  search = tostring(search or ""):lower()
  local selectedIndex = Options.FindIndex(params, params.value)
  local selectedLabel = selectedIndex and params.elements[selectedIndex]
  local first, selectedVisible
  for index, label in ipairs(params.elements or {}) do
    local value = (params.optionvalues or {})[index]
    if "" == search or label:lower():find(search, 1, true) or tostring(value):lower():find(search, 1, true) then
      widget:AddOption(label)
      first = first or label
      if label == selectedLabel then
        selectedVisible = label
      end
    end
  end
  if nil == first then
    first = "" ~= search and "\230\151\160\229\140\185\233\133\141\233\128\137\233\161\185" or "\230\154\130\230\151\160\229\143\175\233\128\137\233\161\185"
    widget:AddOption(first)
  end
  widget:SetSelectedOption(selectedVisible or first)
  params.comboUpdating = false
end

function Options.Select(widget, params, value)
  local index = Options.FindIndex(params, value)
  if nil == index then
    return false
  end
  params.value = (params.optionvalues or {})[index]
  if nil == params.value then
    params.value = params.elements[index]
  end
  Options.Populate(widget, params)
  return true
end

function Options.Clone(source)
  local labels, values, failure = Options.Normalize(source or {})
  if nil == labels then
    return nil, failure
  end
  local result = {}
  for i = 1, #labels do
    result[i] = {
      Label = labels[i],
      Value = values[i]
    }
  end
  return result
end

return Options
