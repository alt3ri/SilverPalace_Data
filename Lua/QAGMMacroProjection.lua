local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local QAGMMacroProjection = {}
local RUNTIME_ID_KEYS = {
  gmid = true,
  widgetid = true,
  actionid = true,
  generation = true
}
local Copy = Support.Copy

local function CopyDeclaration(value, seen, omit)
  if type(value) ~= "table" then
    return value
  end
  seen = seen or {}
  if nil ~= seen[value] then
    return seen[value]
  end
  local result = {}
  seen[value] = result
  for key, child in pairs(value) do
    local lower = string.lower(tostring(key))
    if (not omit or true ~= omit[lower]) and not RUNTIME_ID_KEYS[lower] then
      result[CopyDeclaration(key, seen)] = CopyDeclaration(child, seen)
    end
  end
  return result
end

local function GetNodeText(node)
  local params = type(node) == "table" and node.params or nil
  if type(params) == "table" and params.context ~= nil then
    return tostring(params.context)
  end
  for i = 1, #(type(node) == "table" and node.childs or {}) do
    local child = node.childs[i]
    if type(child) == "table" and (child.type == "text" or child.type == "richtext") and "table" == type(child.params) and child.params.context ~= nil then
      return tostring(child.params.context)
    end
  end
  return ""
end

local function IsVisibleText(value)
  return type(value) == "string" and string.gsub(value, "%s+", "") ~= ""
end

function QAGMMacroProjection.BuildCard(contentTable)
  if type(contentTable) ~= "table" or "table" ~= type(contentTable.params) or contentTable.type ~= "qagmcard" and contentTable.params.qagmCard ~= true or "table" ~= type(contentTable.params.command) then
    return nil, "qagmcard\231\188\186\229\176\145\229\145\189\228\187\164\230\137\167\232\161\140\229\133\131\230\149\176\230\141\174"
  end
  local params = contentTable.params
  local source = params.command
  local sourceActions = source.DeclaredButtons or source.Buttons or {}
  local item
  if true == source._qagmLightweight then
    item = {}
    for key, value in pairs(source) do
      local lower = string.lower(tostring(key))
      if "buttons" ~= lower and "declaredbuttons" ~= lower and "displayname" ~= lower and "description" ~= lower and "parameterbuttontext" ~= lower then
        item[key] = value
      end
    end
  else
    item = CopyDeclaration(source, nil, {
      buttons = true,
      declaredbuttons = true,
      displayname = true,
      description = true,
      parameterbuttontext = true
    })
  end
  item.DisplayName = ""
  item.Description = ""
  item.ParameterButtonText = ""
  item.Buttons = {}
  item.Continuous = nil
  item.continuous = nil
  item.MacroDriven = true
  item.MacroOwnerId = params._qagmOwnerId
  item.MacroGmId = params._qagmGmId
  item.MacroGeneration = params._qagmGeneration
  item.MacroCardWidgetId = params._qagmWidgetId
  item.MacroParameterButtonDeclared = false
  local customActions = {}
  local roleNodes = {}
  
  local function Collect(nodes)
    for _, node in ipairs(nodes or {}) do
      if node.params and node.params.role then
        roleNodes[#roleNodes + 1] = node
      end
      Collect(node.childs)
    end
  end
  
  Collect(contentTable.childs)
  for i = 1, #roleNodes do
    local node = roleNodes[i]
    local nodeParams = type(node) == "table" and node.params or {}
    local role = nodeParams.role
    if "name" == role and (node.type == "text" or node.type == "richtext") then
      item.DisplayName = GetNodeText(node)
    elseif "description" == role and (node.type == "text" or node.type == "richtext") then
      item.Description = GetNodeText(node)
    elseif "continuous" == role and node.type == "checkbox" then
      local declaration = source.Trigger or source.trigger
      local field = "Trigger"
      if type(declaration) ~= "table" then
        declaration = source.Continuous or source.continuous
        field = "Continuous"
      end
      if type(declaration) == "table" then
        item[field] = CopyDeclaration(declaration)
        item[field].defaultChecked = true == nodeParams.value
      end
    elseif "parameters" == role and node.type == "button" then
      local parameterButtonText = GetNodeText(node)
      if not IsVisibleText(parameterButtonText) then
        return nil, "qagmcard\229\143\130\230\149\176\230\140\137\233\146\174\231\188\186\229\176\145\231\148\177BUTTON\229\174\143\229\163\176\230\152\142\231\154\132\230\150\135\230\156\172"
      end
      item.ParameterButtonText = parameterButtonText
      item.MacroParameterButtonDeclared = true
    elseif "custom_action" == role and node.type == "button" and nodeParams.visibility ~= "collapsed" then
      local slot = tonumber(nodeParams.slot)
      local sourceAction = slot and sourceActions[slot] or nil
      local actionText = GetNodeText(node)
      if not IsVisibleText(actionText) then
        return nil, "qagmcard\232\135\170\229\174\154\228\185\137\230\140\137\233\146\174\231\188\186\229\176\145\231\148\177BUTTON\229\174\143\229\163\176\230\152\142\231\154\132\230\150\135\230\156\172"
      end
      if type(sourceAction) ~= "table" or slot < 1 or slot > 3 then
        return nil, "qagmcard\232\135\170\229\174\154\228\185\137\230\140\137\233\146\174\231\188\186\229\176\145\229\175\185\229\186\148\229\138\168\228\189\156\229\163\176\230\152\142"
      end
      local action = CopyDeclaration(sourceAction)
      action.Text = actionText
      action.ActionPath = node.actionPath
      action.ActionId = node.actionId
      customActions[#customActions + 1] = {Slot = slot, Action = action}
    end
  end
  table.sort(customActions, function(left, right)
    return left.Slot < right.Slot
  end)
  for i = 1, #customActions do
    item.Buttons[i] = customActions[i].Action
  end
  if item.DisplayName == "" then
    return nil, "qagmcard\231\188\186\229\176\145\231\148\177TEXT\229\174\143\229\163\176\230\152\142\231\154\132\229\144\141\231\167\176"
  end
  for index = 1, #item.Buttons do
    if nil == tonumber(item.Buttons[index].ActionId) then
      return nil, "qagmcard\230\140\137\233\146\174\231\188\186\229\176\145Allocator\229\136\134\233\133\141\231\154\132ActionId"
    end
  end
  return item, nil
end

return QAGMMacroProjection
