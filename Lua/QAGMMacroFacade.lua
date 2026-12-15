local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local ComboOptions = require("Module/CommonSubModule/SubModule_QAGM/QAGMComboOptions")
local QAGMMacroFacade = {}
local BUILDER_MARK = {}
local HANDLE_MARK = {}
local CONTAINER_TYPES = {
  horizontalbox = true,
  scrollbox = true,
  wrapbox = true,
  qagmcard = true,
  verticalbox = true,
  overlay = true,
  border = true,
  sizebox = true
}
local Copy = Support.Copy
local Result = Support.Result

local function ShallowCopy(value)
  local result = {}
  for key, child in pairs(type(value) == "table" and value or {}) do
    result[key] = child
  end
  return result
end

local Read = Support.Read

local function ResolveRegistry()
  local manager = _SP and _SP.ModuleManager or nil
  local current = manager and manager.CurrentModule or nil
  if nil == current or type(current.GetSubModule) ~= "function" then
    return nil
  end
  local subModule = current:GetSubModule("QAGMSubModule")
  if nil == subModule or "function" ~= type(subModule.GetSubModuleSystem) then
    return nil
  end
  return subModule:GetSubModuleSystem("QAGMMacroRegistry")
end

local function IsBuilder(builder)
  return type(builder) == "table" and builder._qagmBuilderMark == BUILDER_MARK
end

local function IsHandle(handle)
  return type(handle) == "table" and handle._qagmHandleMark == HANDLE_MARK
end

local function GetBuilder(payload)
  if IsBuilder(payload) then
    return payload
  end
  return Read(payload, "builder", "Builder", 1)
end

local function FailBuilder(builder, code, message)
  local result = Result(false, code, message)
  if IsBuilder(builder) and builder.Error == nil then
    builder.Error = result
  end
  return result
end

local function CopyParams(payload)
  local original = Read(payload, "params", "Params") or {}
  local params = Copy(original, nil, function(container, key)
    return container ~= original or "clickobject" ~= key and "callobject" ~= key and "childs" ~= key and "children" ~= key
  end)
  params.clickobject, params.callobject = original.clickobject, original.callobject
  params.childs = nil
  params.children = nil
  return params
end

local function ReserveNodePaths(builder, node)
  local path = tostring(node.path or "")
  if "" == path then
    return false, "QAGM\230\142\167\228\187\182nodePath\228\184\141\232\131\189\228\184\186\231\169\186"
  end
  if builder.NodeByPath[path] ~= nil then
    return false, "QAGM\230\142\167\228\187\182nodePath\233\135\141\229\164\141: " .. path
  end
  builder.NodeByPath[path] = node
  for i = 1, #(node.childs or {}) do
    local accepted, message = ReserveNodePaths(builder, node.childs[i])
    if not accepted then
      return false, message
    end
  end
  return true, nil
end

local function AddNode(builder, payload, node)
  if not IsBuilder(builder) then
    return Result(false, "InvalidBuilder", "QAGM\229\174\143Builder\230\151\160\230\149\136")
  end
  if builder.Committed then
    return FailBuilder(builder, "BuilderCommitted", "QAGM\229\174\143Builder\229\183\178\231\187\143\230\143\144\228\186\164")
  end
  local path = Read(payload, "path", "Path", 2)
  if type(path) ~= "string" or "" == path then
    return FailBuilder(builder, "InvalidNode", "QAGM\230\142\167\228\187\182nodePath\228\184\141\232\131\189\228\184\186\231\169\186")
  end
  node.path = path
  for _, field in ipairs({
    {
      "alignment_h",
      "AlignmentH"
    },
    {
      "alignment_v",
      "AlignmentV"
    },
    {"slotsize", "SlotSize"},
    {"fillweight", "FillWeight"},
    {
      "padding_left",
      "PaddingLeft"
    },
    {
      "padding_right",
      "PaddingRight"
    },
    {
      "padding_top",
      "PaddingTop"
    },
    {
      "padding_bottom",
      "PaddingBottom"
    }
  }) do
    local value = Read(payload, field[1], field[2])
    if nil ~= value then
      node[field[1]] = value
    end
  end
  local accepted, message = ReserveNodePaths(builder, node)
  if not accepted then
    return FailBuilder(builder, "DuplicatePath", message)
  end
  local parentPath = Read(payload, "parentPath", "ParentPath")
  if nil == parentPath or "" == parentPath then
    builder.Content[#builder.Content + 1] = node
  else
    local parent = builder.NodeByPath[tostring(parentPath)]
    if nil == parent then
      return FailBuilder(builder, "MissingParent", "QAGM\231\136\182\232\138\130\231\130\185\228\184\141\229\173\152\229\156\168: " .. tostring(parentPath))
    end
    if not CONTAINER_TYPES[parent.type] then
      return FailBuilder(builder, "InvalidParent", "QAGM\231\136\182\232\138\130\231\130\185\228\184\141\230\152\175\229\174\185\229\153\168: " .. tostring(parentPath))
    end
    parent.childs = parent.childs or {}
    parent.childs[#parent.childs + 1] = node
  end
  return Result(true, "ElementAdded", "QAGM\229\159\186\231\161\128\230\142\167\228\187\182\229\183\178\229\138\160\229\133\165Builder")
end

local function MakeLabel(path, text, style)
  local params = Copy(style or {})
  params.context = tostring(text or "")
  params.visibility = params.visibility or "HitTestInvisible"
  return {
    type = params.richtext == false and "text" or "richtext",
    path = path .. "/label",
    params = params
  }
end

local function BuildHandle(registry, entry)
  local widgetByPath = {}
  
  local function Visit(nodes)
    for i = 1, #(nodes or {}) do
      local node = nodes[i]
      widgetByPath[node.path] = {
        widgetId = node.widgetId,
        type = node.type
      }
      Visit(node.childs)
    end
  end
  
  Visit(entry and entry.nodes or {})
  return {
    _qagmHandleMark = HANDLE_MARK,
    _registry = registry,
    _ownerId = entry.ownerId,
    _gmKey = entry.gmKey,
    _gmId = entry.gmId,
    _generation = entry.generation,
    _widgetByPath = widgetByPath,
    _entry = entry
  }
end

local function ResolveUpdate(payload, expectedTypes)
  local handle = IsHandle(payload) and payload or Read(payload, "handle", "Handle", 1)
  if not IsHandle(handle) then
    return nil, nil, Result(false, "InvalidHandle", "QAGM\230\155\180\230\150\176\233\156\128\232\166\129\231\168\139\229\186\143\232\191\148\229\155\158\231\154\132RegistrationHandle")
  end
  local path = Read(payload, "path", "Path", 2)
  local node = handle._widgetByPath[tostring(path or "")]
  if nil == node then
    return nil, nil, Result(false, "UnknownWidget", "QAGM\233\128\187\232\190\145nodePath\228\184\141\229\173\152\229\156\168: " .. tostring(path))
  end
  if nil ~= expectedTypes and expectedTypes[node.type] ~= true then
    return nil, nil, Result(false, "InvalidUpdateTarget", "QAGM\230\155\180\230\150\176\231\177\187\229\158\139\228\184\142\231\155\174\230\160\135\230\142\167\228\187\182\228\184\141\229\140\185\233\133\141: " .. tostring(path))
  end
  local registry = handle._registry
  if nil == registry or true ~= registry.IsActive or type(registry.Update) ~= "function" then
    return nil, nil, Result(false, "StaleGeneration", "QAGM RegistrationHandle\229\183\178\231\187\143\229\164\177\230\149\136")
  end
  return handle, node, nil
end

function QAGMMacroFacade:Begin(definition)
  if type(definition) ~= "table" then
    return nil, Result(false, "InvalidRegistration", "QAGM\229\174\143\229\174\154\228\185\137\229\191\133\233\161\187\230\152\175table")
  end
  for _, field in ipairs({
    "gmId",
    "GmId",
    "widgetId",
    "WidgetId",
    "actionId",
    "ActionId",
    "generation",
    "Generation"
  }) do
    if nil ~= definition[field] then
      return nil, Result(false, "ExplicitIdRejected", "QAGM\230\149\176\229\128\188ID\229\143\170\232\131\189\231\148\177\231\168\139\229\186\143\229\136\134\233\133\141: " .. field)
    end
  end
  local ownerId = Read(definition, "ownerId", "OwnerId")
  local gmKey = Read(definition, "gmKey", "GmKey")
  if type(ownerId) ~= "string" or "" == ownerId or type(gmKey) ~= "string" or "" == gmKey then
    return nil, Result(false, "InvalidRegistration", "QAGM\229\174\143ownerId\229\146\140gmKey\228\184\141\232\131\189\228\184\186\231\169\186")
  end
  local schemaVersion = tonumber(Read(definition, "schemaVersion", "SchemaVersion") or 1)
  if 1 ~= schemaVersion then
    return nil, Result(false, "UnknownSchema", "QAGM\229\174\143schemaVersion\230\156\170\231\159\165")
  end
  return {
    _qagmBuilderMark = BUILDER_MARK,
    OwnerId = ownerId,
    GmKey = gmKey,
    SchemaVersion = schemaVersion,
    Name = Read(definition, "name", "Name") or gmKey,
    ContentType = Read(definition, "contentType", "ContentType") or "vertical",
    CategoryName = Read(definition, "categoryName", "CategoryName"),
    CategoryKey = Read(definition, "categoryKey", "CategoryKey"),
    TabName = Read(definition, "tabName", "TabName"),
    TabKey = Read(definition, "tabKey", "TabKey"),
    RootType = Read(definition, "rootType", "RootType"),
    RootParams = Read(definition, "rootParams", "RootParams"),
    Title = Read(definition, "title", "Title"),
    Description = Read(definition, "description", "Description"),
    Registry = Read(definition, "registry", "Registry") or ResolveRegistry(),
    Context = Read(definition, "context", "Context") or {},
    Content = {},
    NodeByPath = {},
    Error = nil,
    Committed = false
  }, nil
end

function QAGMMacroFacade:AddText(payload)
  local builder = GetBuilder(payload)
  local path = Read(payload, "path", "Path", 2)
  local params = CopyParams(payload)
  params.context = Read(payload, "text", "Text", 3) or Read(payload, "context", "Context") or params.context or ""
  params.title = Read(payload, "title", "Title") or params.title
  local richText = Read(payload, "richText", "RichText") ~= false
  return AddNode(builder, payload, {
    type = richText and "richtext" or "text",
    path = path,
    params = params
  })
end

function QAGMMacroFacade:AddButton(payload)
  local builder = GetBuilder(payload)
  local path = Read(payload, "path", "Path", 2)
  local params = CopyParams(payload)
  params.qagmEvent = Read(payload, "event", "Event") or params.qagmEvent
  params.clickobject = Read(payload, "object", "Object") or params.clickobject
  params.clickcallback = Read(payload, "callback", "Callback") or params.clickcallback
  params.buttonparamsnum = Read(payload, "paramsNumber", "ParamsNumber") or params.buttonparamsnum or 0
  params.extraparams = Read(payload, "extraParams", "ExtraParams") or params.extraparams
  local node = {
    type = "button",
    path = path,
    actionPath = Read(payload, "actionPath", "ActionPath") or Read(payload, "event", "Event") or path,
    params = params,
    childs = {
      MakeLabel(path, Read(payload, "text", "Text", 3), params.labelparams)
    }
  }
  return AddNode(builder, payload, node)
end

function QAGMMacroFacade:AddComboBox(payload)
  local params = CopyParams(payload)
  local rawOptions = Read(payload, "options", "Options") or Read(payload, "elements", "Elements") or params.options or params.elements or {}
  local labels, values, failure = ComboOptions.Normalize(rawOptions)
  if nil == labels then
    return FailBuilder(GetBuilder(payload), "InvalidOptions", failure)
  end
  params.elements, params.optionvalues = labels, values
  local value = Read(payload, "value", "Value", 4)
  if nil ~= value then
    params.value = value
  end
  params.searchbox = Read(payload, "searchBox", "SearchBox") or params.searchbox
  params.qagmEvent = Read(payload, "event", "Event") or params.qagmEvent
  params.clickobject = Read(payload, "object", "Object") or params.clickobject
  params.clickcallback = Read(payload, "callback", "Callback") or params.clickcallback
  local isGm = Read(payload, "gm", "GM") ~= false
  return AddNode(GetBuilder(payload), payload, {
    type = isGm and "gmcombobox" or "combobox",
    params = params
  })
end

function QAGMMacroFacade:AddGraph(payload)
  local params = CopyParams(payload)
  params.title = Read(payload, "title", "Title") or params.title
  params.axisx = Read(payload, "axisX", "AxisX") or params.axisx
  params.axisy = Read(payload, "axisY", "AxisY") or params.axisy
  params.data = Copy(Read(payload, "data", "Data") or params.data or {})
  params.maxdatanum = Read(payload, "maxDataNumber", "MaxDataNumber") or params.maxdatanum
  return AddNode(GetBuilder(payload), payload, {type = "graph", params = params})
end

function QAGMMacroFacade:AddInputButton(payload)
  local builder = GetBuilder(payload)
  local path = Read(payload, "path", "Path", 2)
  local params = CopyParams(payload)
  params.qagmEvent = Read(payload, "event", "Event") or params.qagmEvent
  params.clickobject = Read(payload, "object", "Object") or params.clickobject
  params.clickcallback = Read(payload, "callback", "Callback") or params.clickcallback
  params.extraparams = Read(payload, "extraParams", "ExtraParams") or params.extraparams
  params.inputwidget = {}
  local children = {
    MakeLabel(path, Read(payload, "text", "Text", 3), params.labelparams)
  }
  local inputs = Read(payload, "inputs", "Inputs", 4) or {}
  if type(inputs) ~= "table" then
    return FailBuilder(builder, "InvalidNode", "QAGM INPUTBUTTON inputs\229\191\133\233\161\187\230\152\175table")
  end
  for index = 1, #inputs do
    local input = inputs[index]
    if type(input) ~= "table" then
      return FailBuilder(builder, "InvalidNode", "QAGM INPUTBUTTON\232\190\147\229\133\165\233\161\185\229\191\133\233\161\187\230\152\175table")
    end
    local inputType = string.lower(tostring(input.type or input.Type or "input"))
    local childPath = input.path or input.Path or path .. "/input/" .. tostring(index)
    if "combobox" == inputType or "gmcombobox" == inputType then
      local optionLabels, optionValues, optionFailure = ComboOptions.Normalize(input.options or input.Options or input.elements or input.Elements or {})
      if nil == optionLabels then
        return FailBuilder(builder, "InvalidOptions", optionFailure)
      end
      children[#children + 1] = {
        type = inputType,
        path = childPath,
        params = {
          elements = optionLabels,
          optionvalues = optionValues,
          value = Read(input, "value", "Value"),
          searchbox = input.searchbox or input.SearchBox,
          qagmEvent = input.event or input.Event
        }
      }
    elseif "input" == inputType then
      children[#children + 1] = {
        type = "input",
        path = childPath,
        params = {
          hinttext = input.hinttext or input.HintText,
          value = Read(input, "value", "Value"),
          multiline = input.multiline ~= false and false ~= input.MultiLine,
          width = input.width or input.Width,
          qagmEvent = input.event or input.Event
        }
      }
    else
      return FailBuilder(builder, "InvalidNode", "QAGM INPUTBUTTON\232\190\147\229\133\165\231\177\187\229\158\139\228\184\141\230\148\175\230\140\129: " .. inputType)
    end
  end
  return AddNode(builder, payload, {
    type = "button",
    actionPath = Read(payload, "actionPath", "ActionPath") or Read(payload, "event", "Event") or path,
    params = params,
    childs = children
  })
end

function QAGMMacroFacade:AddBox(payload)
  local boxType = string.lower(tostring(Read(payload, "boxType", "BoxType", 3) or "horizontalbox"))
  local builder = GetBuilder(payload)
  if not CONTAINER_TYPES[boxType] then
    return FailBuilder(builder, "InvalidNode", "QAGM BOX\231\177\187\229\158\139\228\184\141\230\148\175\230\140\129: " .. boxType)
  end
  local params = CopyParams(payload)
  params.orientation = Read(payload, "orientation", "Orientation") or params.orientation
  local children = {}
  local inputs = Read(payload, "inputs", "Inputs") or {}
  if type(inputs) ~= "table" then
    return FailBuilder(builder, "InvalidNode", "QAGM BOX inputs must be an array")
  end
  for _, input in ipairs(inputs) do
    if type(input) ~= "table" or "string" ~= type(input.Path) or input.Path == "" then
      return FailBuilder(builder, "InvalidNode", "QAGM BOX input requires Path")
    end
    children[#children + 1] = {
      type = "input",
      path = input.Path,
      params = CopyParams(input)
    }
  end
  return AddNode(builder, payload, {
    type = boxType,
    params = params,
    childs = children
  })
end

function QAGMMacroFacade:AddMap(payload)
  local params = CopyParams(payload)
  params.title = Read(payload, "title", "Title") or params.title
  params.points = Copy(Read(payload, "points", "Points") or params.points or {})
  params.qagmEvent = Read(payload, "event", "Event") or params.qagmEvent
  params.callobject = Read(payload, "object", "Object") or params.callobject
  params.onmousedown = Read(payload, "callback", "Callback") or params.onmousedown
  return AddNode(GetBuilder(payload), payload, {type = "map", params = params})
end

function QAGMMacroFacade:AddCheckBox(payload)
  local params = CopyParams(payload)
  params.context = Read(payload, "text", "Text", 3) or Read(payload, "context", "Context") or params.context or ""
  local value = Read(payload, "value", "Value", 4)
  if nil ~= value then
    params.value = true == value
  end
  if params.value == nil then
    params.value = false
  end
  params.qagmEvent = Read(payload, "event", "Event") or params.qagmEvent
  params.clickobject = Read(payload, "object", "Object") or params.clickobject
  params.clickcallback = Read(payload, "callback", "Callback") or params.clickcallback
  return AddNode(GetBuilder(payload), payload, {type = "checkbox", params = params})
end

function QAGMMacroFacade:Commit(builder)
  if not IsBuilder(builder) then
    return Result(false, "InvalidBuilder", "QAGM\229\174\143Builder\230\151\160\230\149\136")
  end
  if builder.Committed then
    return Result(false, "BuilderCommitted", "QAGM\229\174\143Builder\229\183\178\231\187\143\230\143\144\228\186\164")
  end
  builder.Committed = true
  if builder.Error ~= nil then
    return builder.Error
  end
  local registry = builder.Registry or ResolveRegistry()
  if nil == registry or true ~= registry.IsActive or type(registry.Register) ~= "function" then
    return Result(false, "Unavailable", "QAGM\229\174\143\230\179\168\229\134\140\232\161\168\228\184\141\229\143\175\231\148\168")
  end
  local context = ShallowCopy(builder.Context)
  context.MacroDefinition = {
    CategoryName = builder.CategoryName,
    CategoryKey = builder.CategoryKey,
    TabName = builder.TabName,
    TabKey = builder.TabKey,
    Title = builder.Title,
    Description = builder.Description
  }
  local result = registry:Register(builder.OwnerId, builder.GmKey, {
    schemaVersion = builder.SchemaVersion,
    name = builder.Name,
    contenttype = builder.ContentType,
    RootType = builder.RootType,
    RootParams = builder.RootParams,
    content = builder.Content
  }, context)
  if true ~= result.Accepted then
    return result
  end
  local entry = result.Entry or registry:Get(builder.OwnerId, builder.GmKey)
  result.RegistrationHandle = BuildHandle(registry, entry)
  return result
end

function QAGMMacroFacade:SetComboBoxValue(payload)
  local handle, node, errorResult = ResolveUpdate(payload, {combobox = true, gmcombobox = true})
  if nil ~= errorResult then
    return errorResult
  end
  local value = Read(payload, "value", "Value", 3)
  return handle._registry:Update(handle._ownerId, handle._gmId, node.widgetId, handle._generation, "SETCOMBOBOXVALUE", value)
end

function QAGMMacroFacade:UpdateNode(payload)
  local handle, node, errorResult = ResolveUpdate(payload)
  if nil ~= errorResult then
    return errorResult
  end
  return handle._registry:Update(handle._ownerId, handle._gmId, node.widgetId, handle._generation, Read(payload, "updateType", "UpdateType"), Read(payload, "value", "Value", 3))
end

function QAGMMacroFacade:AddGraphData(payload)
  local handle, node, errorResult = ResolveUpdate(payload, {graph = true})
  if nil ~= errorResult then
    return errorResult
  end
  local data = Read(payload, "data", "Data", 3)
  return handle._registry:Update(handle._ownerId, handle._gmId, node.widgetId, handle._generation, "GRAPHDATA", data)
end

function QAGMMacroFacade:EditInputButton(payload)
  local handle, node, errorResult = ResolveUpdate(payload, {button = true})
  if nil ~= errorResult then
    return errorResult
  end
  local updates = Read(payload, "updates", "Updates", 3)
  return handle._registry:Update(handle._ownerId, handle._gmId, node.widgetId, handle._generation, "EDITINPUTBUTTON", {updates = updates})
end

function QAGMMacroFacade:EditMapPoint(payload)
  local handle, node, errorResult = ResolveUpdate(payload, {map = true})
  if nil ~= errorResult then
    return errorResult
  end
  local update = Read(payload, "update", "Update", 3) or Read(payload, "data", "Data", 3)
  return handle._registry:Update(handle._ownerId, handle._gmId, node.widgetId, handle._generation, "MAPDATA", update)
end

function QAGMMacroFacade:Unregister(handle)
  if not IsHandle(handle) then
    handle = Read(handle, "handle", "Handle", 1)
  end
  if not IsHandle(handle) then
    return Result(false, "InvalidHandle", "QAGM\230\179\168\233\148\128\233\156\128\232\166\129\231\168\139\229\186\143\232\191\148\229\155\158\231\154\132RegistrationHandle")
  end
  local registry = handle._registry
  if nil == registry or registry.IsActive ~= true or type(registry.Unregister) ~= "function" then
    return Result(true, "AlreadyUnregistered", "QAGM\230\179\168\229\134\140\229\183\178\231\187\143\229\164\177\230\149\136")
  end
  if not registry:IsCurrent(handle._ownerId, handle._gmId, handle._generation) then
    if handle._entry and handle._entry.IsPrepared then
      registry:DiscardCandidate(handle._entry)
    end
    handle._registry, handle._widgetByPath = nil, {}
    return Result(true, "AlreadyUnregistered", "QAGM\230\151\167\228\187\163\230\179\168\229\134\140\229\183\178\231\187\143\229\164\177\230\149\136")
  end
  local result = registry:Unregister(handle._ownerId, handle._gmKey)
  if true == result.Accepted then
    handle._registry = nil
    handle._widgetByPath = {}
  end
  return result
end

QAGMMacroFacade.AddOrEditText = QAGMMacroFacade.AddText
QAGMMacroFacade.AddOrEditComboBox = QAGMMacroFacade.AddComboBox
QAGMMacroFacade.AddOrEditBox = QAGMMacroFacade.AddBox
return QAGMMacroFacade
