local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Tree = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroTree")
local QAGMLayoutAdapter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SUPPORTED_TYPES = {
  text = true,
  richtext = true,
  image = true,
  button = true,
  combobox = true,
  gmcombobox = true,
  input = true,
  checkbox = true,
  graph = true,
  map = true,
  horizontalbox = true,
  scrollbox = true,
  wrapbox = true,
  qagmcard = true,
  verticalbox = true,
  overlay = true,
  border = true,
  sizebox = true
}
local Copy = Tree.Copy

local function Warn(message)
  if _SP.Logger ~= nil and type(_SP.Logger.LogWarn) == "function" then
    _SP.Logger.LogWarn("[QAGMLayoutAdapter] " .. tostring(message))
  end
end

local function ValidateQAGMCard(node)
  local params = node.params or {}
  if type(params.command) ~= "table" or params.item ~= nil then
    return false, "qagmcard\229\143\170\232\131\189\230\144\186\229\184\166\229\145\189\228\187\164\229\133\131\230\149\176\230\141\174\239\188\140\228\184\141\232\131\189\230\144\186\229\184\166\233\162\132\229\136\182ViewModel: " .. tostring(node.path)
  end
  local counts = {
    name = 0,
    description = 0,
    continuous = 0,
    trigger_area = 0,
    parameters = 0,
    inline_parameter = 0,
    custom_action = 0
  }
  local customSlots = {}
  for i = 1, #(node.childs or {}) do
    local child = node.childs[i]
    local childParams = child.params or {}
    local role = childParams.role
    local valid = ("name" == role or "description" == role) and (child.type == "text" or child.type == "richtext") or "continuous" == role and child.type == "checkbox" or "trigger_area" == role and child.type == "horizontalbox" or ("parameters" == role or "custom_action" == role) and child.type == "button" or "inline_parameter" == role and (child.type == "combobox" or child.type == "gmcombobox")
    if not valid or nil == counts[role] then
      return false, "qagmcard\229\140\133\229\144\171\230\156\170\229\163\176\230\152\142\231\154\132\229\159\186\231\161\128\230\142\167\228\187\182\232\167\146\232\137\178: " .. tostring(child.path)
    end
    counts[role] = counts[role] + 1
    if "trigger_area" == role then
      for _, nested in ipairs(child.childs or {}) do
        local nestedRole = nested.params and nested.params.role
        local nestedValid = "continuous" == nestedRole and nested.type == "checkbox"
        if not nestedValid then
          return false, "trigger_area\229\140\133\229\144\171\230\156\170\229\163\176\230\152\142\230\142\167\228\187\182: " .. tostring(nested.path)
        end
      end
    end
    if "custom_action" == role then
      local slot = tonumber(childParams.slot)
      if nil == slot or slot < 1 or slot > 3 or 0 ~= slot % 1 or customSlots[slot] then
        return false, "qagmcard\232\135\170\229\174\154\228\185\137\230\140\137\233\146\174\230\167\189\228\189\141\230\151\160\230\149\136: " .. tostring(child.path)
      end
      customSlots[slot] = true
    end
  end
  if 1 ~= counts.name or counts.description > 1 then
    return false, "qagmcard\229\191\133\233\161\187\229\163\176\230\152\142\228\184\128\228\184\170\229\144\141\231\167\176\229\146\140\232\135\179\229\164\154\228\184\128\228\184\170\232\175\180\230\152\142\230\150\135\230\156\172: " .. tostring(node.path)
  end
  if counts.continuous > 1 or counts.trigger_area > 1 or counts.parameters > 1 or counts.custom_action > 3 then
    return false, "qagmcard\229\159\186\231\161\128\230\142\167\228\187\182\230\149\176\233\135\143\232\182\133\229\135\186\229\144\136\229\144\140: " .. tostring(node.path)
  end
  return true, nil
end

function QAGMLayoutAdapter:OnInitialize()
  self.IsActive = true
end

function QAGMLayoutAdapter:OnUnInitialize()
  self.IsActive = false
end

function QAGMLayoutAdapter:Normalize(layout)
  if not self.IsActive or type(layout) ~= "table" then
    return nil, "layout\229\191\133\233\161\187\230\152\175table"
  end
  local content = layout.content or layout.Content or layout
  if type(content) ~= "table" then
    return nil, "layout.content\229\191\133\233\161\187\230\152\175\232\138\130\231\130\185\230\149\176\231\187\132"
  end
  if content.type ~= nil or nil ~= content.Type then
    content = {content}
  end
  local output = {}
  local paths = {}
  local actionPaths = {}
  local checkedParams = {}
  
  local function HasExplicitId(value, seen, valuePath)
    if type(value) ~= "table" then
      return nil
    end
    seen = seen or {}
    if seen[value] then
      return nil
    end
    seen[value] = true
    valuePath = valuePath or "params"
    for key, child in pairs(value) do
      local keyName = tostring(key)
      local normalizedKey = string.lower(keyName)
      if "gmid" == normalizedKey or "widgetid" == normalizedKey or "actionid" == normalizedKey or "generation" == normalizedKey then
        return valuePath .. "/" .. keyName
      end
      local nested = HasExplicitId(child, seen, valuePath .. "/" .. keyName)
      if nil ~= nested then
        return nested
      end
    end
    return nil
  end
  
  local function Visit(node, index, parentPath, isRoot)
    if type(node) ~= "table" then
      return nil, "\232\138\130\231\130\185\228\184\141\230\152\175table"
    end
    local nodeType = string.lower(tostring(node.type or node.Type or ""))
    if not SUPPORTED_TYPES[nodeType] then
      return nil, "\228\184\141\230\148\175\230\140\129\231\154\132\232\138\130\231\130\185\231\177\187\229\158\139: " .. nodeType
    end
    local declaredParent = node.parentPath or node.ParentPath
    if isRoot and nil ~= declaredParent and tostring(declaredParent) ~= "" then
      return nil, "\230\160\185\232\138\130\231\130\185\228\184\141\232\131\189\229\163\176\230\152\142\231\136\182\232\138\130\231\130\185: " .. tostring(declaredParent)
    end
    if not isRoot and nil ~= declaredParent and tostring(declaredParent) ~= tostring(parentPath) then
      return nil, "\231\136\182\232\138\130\231\130\185\229\188\149\231\148\168\228\184\141\229\173\152\229\156\168: " .. tostring(declaredParent)
    end
    local path = tostring(node.path or node.nodePath or node.Path or tostring(parentPath or "root") .. "/" .. tostring(index))
    if "" == path or paths[path] then
      return nil, "\232\138\130\231\130\185\232\183\175\229\190\132\233\135\141\229\164\141: " .. path
    end
    paths[path] = true
    local explicitId = node.widgetId or node.WidgetId
    if nil ~= explicitId or nil ~= node.actionId or nil ~= node.ActionId then
      return nil, "QAGM\232\138\130\231\130\185ID\229\143\170\232\131\189\231\148\177StableIdAllocator\229\136\134\233\133\141: " .. path
    end
    local nestedId = HasExplicitId(node.params, checkedParams)
    if nil ~= nestedId then
      return nil, "QAGM\232\138\130\231\130\185params\231\166\129\230\173\162\230\152\190\229\188\143ID: " .. path .. "/" .. nestedId
    end
    local normalized = Tree.Copy(node, true)
    normalized.type = nodeType
    normalized.path = path
    normalized.widgetId = nil
    normalized.WidgetId = nil
    normalized.actionId = nil
    normalized.ActionId = nil
    normalized.parentPath = nil
    normalized.ParentPath = nil
    if nil ~= normalized.params and "table" ~= type(normalized.params) then
      return nil, "\232\138\130\231\130\185params\229\191\133\233\161\187\230\152\175table: " .. path
    end
    normalized.params = normalized.params or {}
    if "button" == nodeType then
      local actionPath = normalized.actionPath or normalized.ActionPath or path
      actionPath = tostring(actionPath or "")
      if "" == actionPath then
        return nil, "\230\140\137\233\146\174actionPath\228\184\141\232\131\189\228\184\186\231\169\186: " .. path
      end
      local actionIdentity = tostring(normalized.params.actionGmKey or "") .. "|" .. actionPath
      if actionPaths[actionIdentity] then
        return nil, "\230\140\137\233\146\174actionPath\233\135\141\229\164\141: " .. actionPath
      end
      actionPaths[actionIdentity] = true
      normalized.actionPath = actionPath
      normalized.ActionPath = nil
    end
    for _, callbackName in ipairs({
      "clickcallback",
      "onvaluechanged",
      "onmousedown"
    }) do
      if nil ~= normalized.params[callbackName] and type(normalized.params[callbackName]) ~= "function" then
        return nil, "\232\138\130\231\130\185\229\155\158\232\176\131\229\191\133\233\161\187\230\152\175function: " .. path .. "/" .. callbackName
      end
    end
    if "combobox" == nodeType or "gmcombobox" == nodeType then
      normalized.params.elements = normalized.params.elements or {}
    elseif "graph" == nodeType then
      normalized.params.data = normalized.params.data or {}
      normalized.params.maxdatanum = normalized.params.maxdatanum or 1000
    elseif "map" == nodeType then
      normalized.params.points = normalized.params.points or {}
    elseif "scrollbox" == nodeType then
      normalized.params.orientation = normalized.params.orientation or "vertical"
    elseif "wrapbox" == nodeType then
      normalized.params.innerx = tonumber(normalized.params.innerx) or 0
      normalized.params.innery = tonumber(normalized.params.innery) or 0
    end
    local children = node.childs or node.children
    if nil == children then
      children = node.params and (node.params.childs or node.params.children)
    end
    if nil ~= children then
      if type(children) ~= "table" then
        return nil, "\229\173\144\232\138\130\231\130\185\229\191\133\233\161\187\230\152\175table: " .. path
      end
      normalized.childs = {}
      normalized.children = nil
      for childIndex = 1, #children do
        local child, childError = Visit(children[childIndex], childIndex, path, false)
        if nil == child then
          return nil, childError
        end
        normalized.childs[#normalized.childs + 1] = child
      end
      normalized.params.childs = normalized.childs
      normalized.params.children = nil
    end
    if "qagmcard" == nodeType then
      local validCard, cardError = ValidateQAGMCard(normalized)
      if not validCard then
        return nil, cardError
      end
    end
    if ("border" == nodeType or "sizebox" == nodeType) and #(normalized.childs or {}) > 1 then
      return nil, "\229\141\149\229\173\144\232\138\130\231\130\185\229\174\185\229\153\168\232\182\133\233\135\143: " .. path
    end
    if isRoot then
      output[#output + 1] = normalized
    end
    return normalized, nil
  end
  
  for index = 1, #content do
    local _, errorMessage = Visit(content[index], index, "root", true)
    if nil ~= errorMessage then
      Warn(errorMessage)
      return nil, errorMessage
    end
  end
  local lowered, lowerError = pcall(Tree.LowerCards, output)
  if not lowered then
    return nil, tostring(lowerError)
  end
  return {
    schemaVersion = tonumber(layout.schemaVersion or layout.SchemaVersion) or 1,
    name = layout.name or layout.Name or "QAGM",
    contenttype = layout.contenttype or layout.ContentType or "vertical",
    RootType = layout.RootType or layout.rootType,
    RootParams = Copy(layout.RootParams or layout.rootParams or {}),
    content = output
  }, nil
end

local function MakeText(title, value)
  return {
    type = "horizontalbox",
    title = title,
    params = {
      childs = {
        {
          type = "text",
          params = {
            context = tostring(title or "")
          }
        },
        {
          type = "richtext",
          slotsize = "Fill",
          alignment_h = "Fill",
          params = {
            title = title,
            context = tostring(value or ""),
            wraptext = true
          }
        }
      }
    }
  }
end

function QAGMLayoutAdapter:AdaptLegacyMacro(macroName, args)
  local name = string.upper(tostring(macroName or ""))
  if type(args) ~= "table" then
    return nil, "\230\151\167\229\174\143\229\143\130\230\149\176\229\191\133\233\161\187\230\152\175table"
  end
  local data = args
  if 1 == #args and type(args[1]) == "table" then
    data = args[1]
  end
  if "MARCO_LABEL_LOG_TEXT" == name then
    if #data < 3 then
      return nil, "TEXT\229\143\130\230\149\176\228\184\141\232\182\179"
    end
    return {
      content = {
        MakeText(data[2], data[3])
      }
    }
  elseif "MARCO_LABEL_LOG_BUTTON" == name then
    if #data < 4 then
      return nil, "BUTTON\229\143\130\230\149\176\228\184\141\232\182\179"
    end
    return {
      content = {
        {
          type = "button",
          params = {
            clickobject = data[3],
            clickcallback = data[4],
            buttonparamsnum = tonumber(data[5]) or 0,
            childs = {
              {
                type = "text",
                params = {
                  context = tostring(data[2])
                }
              }
            }
          }
        }
      }
    }
  elseif "MARCO_LABEL_LOG_COMBOBOX" == name then
    if #data < 5 then
      return nil, "COMBOBOX\229\143\130\230\149\176\228\184\141\232\182\179"
    end
    return {
      content = {
        {
          type = "combobox",
          params = {
            elements = data[3],
            clickobject = data[4],
            clickcallback = data[5],
            value = data[6]
          }
        }
      }
    }
  elseif "MARCO_LABEL_LOG_INPUTBUTTON" == name then
    if #data < 5 or type(data[5]) ~= "table" then
      return nil, "INPUTBUTTON\229\143\130\230\149\176\228\184\141\232\182\179"
    end
    local inputs = {}
    for i = 1, #data[5] do
      local input = data[5][i]
      if type(input) == "table" and input.type == "input" then
        inputs[#inputs + 1] = {
          type = "input",
          padding_left = 0,
          params = {
            hinttext = input.hinttext,
            value = input.value,
            width = input.width,
            onvaluechanged = input.onvaluechanged
          }
        }
      elseif type(input) == "table" and input.type == "combobox" then
        inputs[#inputs + 1] = {
          type = "gmcombobox",
          padding_left = 0,
          params = {
            elements = input.elements or {},
            value = input.value,
            searchbox = input.searchbox,
            clickobject = input.object,
            clickcallback = input.callback
          }
        }
      else
        return nil, "INPUTBUTTON\229\140\133\229\144\171\228\184\141\230\148\175\230\140\129\231\154\132\232\190\147\229\133\165\232\138\130\231\130\185"
      end
    end
    local children = {
      {
        type = "text",
        params = {
          context = tostring(data[2])
        }
      }
    }
    for i = 1, #inputs do
      children[#children + 1] = inputs[i]
    end
    return {
      content = {
        {
          type = "button",
          params = {
            clickobject = data[3],
            clickcallback = data[4],
            inputwidget = {},
            extraparams = data[6],
            childs = children
          }
        }
      }
    }
  elseif "MARCO_LABEL_LOG_BOX" == name then
    if #data < 3 or type(data[3]) ~= "table" then
      return nil, "BOX\229\143\130\230\149\176\230\151\160\230\149\136"
    end
    return {
      content = {
        {
          type = "scrollbox",
          params = {
            orientation = "vertical",
            childs = data[3]
          }
        }
      }
    }
  elseif "MARCO_LABEL_LOG_GRAPH" == name then
    if #data < 4 then
      return nil, "GRAPH\229\143\130\230\149\176\228\184\141\232\182\179"
    end
    local params = {
      axisx = data[3],
      axisy = data[4],
      data = data[5] or {},
      maxdatanum = data[6] or 1000,
      title = data[2]
    }
    return {
      content = {
        {type = "graph", params = params}
      }
    }
  elseif "MARCO_LABEL_LOG_MAP" == name then
    if #data < 3 or type(data[3]) ~= "table" then
      return nil, "MAP\229\143\130\230\149\176\230\151\160\230\149\136"
    end
    local params = Copy(data[3])
    params.title = data[2]
    return {
      content = {
        {type = "map", params = params}
      }
    }
  elseif "MARCO_LABEL_LOG_CHECKBOX" == name then
    if #data < 4 then
      return nil, "CHECKBOX\229\143\130\230\149\176\228\184\141\232\182\179"
    end
    return {
      content = {
        {
          type = "checkbox",
          params = {
            context = data[2],
            value = true == data[5],
            clickobject = data[3],
            clickcallback = data[4]
          }
        }
      }
    }
  end
  return nil, "\228\184\141\230\148\175\230\140\129\231\154\132\230\151\167\229\174\143: " .. name
end

function QAGMLayoutAdapter:IsSupportedType(nodeType)
  return SUPPORTED_TYPES[string.lower(tostring(nodeType or ""))] == true
end

return QAGMLayoutAdapter
