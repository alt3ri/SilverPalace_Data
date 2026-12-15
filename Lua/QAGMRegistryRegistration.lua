local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Copy = Support.Copy
local Result = Support.Result
local Registration = {}
local Tree = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroTree")
local SCHEMA_VERSION = 1

function Registration.ValidateRoutes(layout, context)
  local hasRouter = type(context) == "table" and type(context.EventRouter) == "function"
  local failure
  Tree.Visit(layout.content, function(node)
    local params = node.params or {}
    if (params.qagmEvent ~= nil or nil ~= params.event) and not hasRouter and type(params.clickcallback) ~= "function" and "function" ~= type(params.onvaluechanged) and "function" ~= type(params.onmousedown) then
      failure = "QAGM event has no router or callback: " .. tostring(node.path)
    end
  end)
  return nil == failure, failure
end

function Registration.GetDeclarations(owner, options)
  options = options or {}
  local result = {}
  for _, ownerId in ipairs(owner.OwnerOrder or {}) do
    for _, key in ipairs(owner.EntryOrderByOwner[ownerId] or {}) do
      local entry = owner.ByOwner[ownerId][key]
      local context = entry.context or {}
      local definition = context.MacroDefinition or {}
      if ownerId ~= options.ExcludeOwnerId and (not options.ExcludeOwnerIds or not options.ExcludeOwnerIds[ownerId]) and (options.IncludeInternal == true or true ~= context.InternalProjection) then
        result[#result + 1] = {
          OwnerId = ownerId,
          GmKey = key,
          GmId = entry.gmId,
          Generation = entry.generation,
          CategoryKey = definition.CategoryKey or definition.CategoryName or ownerId,
          CategoryName = definition.CategoryName or ownerId,
          TabKey = definition.TabKey or definition.TabName or key,
          TabName = definition.TabName or definition.Title or key,
          Layout = Tree.Copy(entry.layout),
          Context = context
        }
      end
    end
  end
  return result
end

function Registration.GetCategories(owner, options)
  local result, byKey = {}, {}
  for _, declaration in ipairs(Registration.GetDeclarations(owner, options)) do
    local category = byKey[declaration.CategoryKey]
    if nil == category then
      category = {
        Key = declaration.CategoryKey,
        DisplayName = declaration.CategoryName,
        Tabs = {},
        TabByKey = {}
      }
      byKey[category.Key] = category
      result[#result + 1] = category
    end
    local tab = category.TabByKey[declaration.TabKey]
    if nil == tab then
      tab = {
        Key = declaration.TabKey,
        DisplayName = declaration.TabName,
        Declarations = {}
      }
      category.TabByKey[tab.Key] = tab
      category.Tabs[#category.Tabs + 1] = tab
    end
    tab.Declarations[#tab.Declarations + 1] = declaration
  end
  return result, byKey
end

function Registration.NormalizeAndAllocate(owner, ownerId, gmKey, layout)
  local adapter = owner:GetAdapter()
  local allocator = owner:GetAllocator()
  if nil == adapter or type(adapter.Normalize) ~= "function" then
    return nil, Result(false, "Unavailable", "QAGM\229\184\131\229\177\128\233\128\130\233\133\141\229\153\168\228\184\141\229\143\175\231\148\168")
  end
  if nil == allocator or "function" ~= type(allocator.Allocate) then
    return nil, Result(false, "Unavailable", "QAGM\231\168\179\229\174\154ID\229\136\134\233\133\141\229\153\168\228\184\141\229\143\175\231\148\168")
  end
  local normalized, errorMessage = adapter:Normalize(layout)
  if nil == normalized then
    return nil, Result(false, "InvalidLayout", errorMessage)
  end
  if tonumber(normalized.schemaVersion) ~= SCHEMA_VERSION then
    return nil, Result(false, "UnknownSchema", "QAGM\229\174\143schemaVersion\230\156\170\231\159\165")
  end
  local nodes = {}
  local allocationError
  
  local function Assign(node)
    local path = tostring(node.path)
    node.widgetId = allocator:Allocate(ownerId, "widget/" .. gmKey .. "/" .. path)
    if node.widgetId == nil then
      allocationError = "Widget ID allocation failed: " .. path
    end
    if node.type == "button" then
      local actionGmKey = node.params and node.params.actionGmKey or gmKey
      node.actionId = allocator:Allocate(ownerId, "action/" .. tostring(actionGmKey) .. "/" .. tostring(node.actionPath or path))
      if nil == node.actionId then
        allocationError = "Action ID allocation failed: " .. path
      end
    end
    nodes[#nodes + 1] = node
    for i = 1, #(node.childs or {}) do
      Assign(node.childs[i])
    end
  end
  
  for i = 1, #(normalized.content or {}) do
    Assign(normalized.content[i])
  end
  if allocationError then
    return nil, Result(false, "Unavailable", allocationError)
  end
  return normalized, nil
end

function Registration.GetProjectedItems(owner)
  local items = {}
  for ownerIndex = 1, #(owner.OwnerOrder or {}) do
    local ownerId = owner.OwnerOrder[ownerIndex]
    local entries = owner.ByOwner and owner.ByOwner[ownerId] or nil
    local entryOrder = owner.EntryOrderByOwner and owner.EntryOrderByOwner[ownerId] or nil
    for entryIndex = 1, #(entryOrder or {}) do
      local entry = entries and entries[entryOrder[entryIndex]] or nil
      local projectedItems = entry and entry.context and entry.context.ProjectedItems or nil
      if type(projectedItems) == "table" then
        for projectedIndex = 1, #projectedItems do
          local item = Copy(projectedItems[projectedIndex])
          item.MacroDriven = true
          item.MacroOwnerId = entry.ownerId
          item.MacroGmId = entry.gmId
          item.MacroGeneration = entry.generation
          items[#items + 1] = item
        end
      end
    end
  end
  return items
end

function Registration.RegisterLegacyMacro(owner, ownerId, gmKey, macroName, args, context)
  local adapter = owner:GetAdapter()
  if nil == adapter or type(adapter.AdaptLegacyMacro) ~= "function" then
    return Result(false, "Unavailable", "QAGM\230\151\167\229\174\143\233\128\130\233\133\141\229\153\168\228\184\141\229\143\175\231\148\168")
  end
  local layout, errorMessage = adapter:AdaptLegacyMacro(macroName, args)
  if nil == layout then
    return Result(false, "InvalidLegacyMacro", errorMessage)
  end
  return owner:Register(ownerId, gmKey, layout, context)
end

function Registration.Prepare(owner, ownerId, gmKey, layout)
  if not owner.IsActive then
    return nil, nil, Result(false, "Unavailable", "QAGM\229\174\143\230\179\168\229\134\140\232\161\168\230\156\170\230\191\128\230\180\187")
  end
  if type(ownerId) ~= "string" or "" == ownerId or type(gmKey) ~= "string" or "" == gmKey then
    return nil, nil, Result(false, "InvalidRegistration", "ownerId\229\146\140gmKey\228\184\141\232\131\189\228\184\186\231\169\186")
  end
  local conflict = owner.ByGmKey[gmKey]
  if nil ~= conflict and conflict.ownerId ~= ownerId then
    owner:AddDiagnostic("\232\183\168owner\230\179\168\229\134\140\229\134\178\231\170\129 gmKey=" .. gmKey .. " owner=" .. tostring(ownerId))
    return nil, nil, Result(false, "Conflict", "gmKey\229\183\178\232\162\171\229\133\182\228\187\150owner\230\179\168\229\134\140")
  end
  local normalized, errorResult = owner:NormalizeAndAllocate(ownerId, gmKey, layout)
  if nil == normalized then
    owner:AddDiagnostic(errorResult.Message)
    return nil, nil, errorResult
  end
  local allocator = owner:GetAllocator()
  local gmId = allocator:Allocate(ownerId, "gm/" .. gmKey)
  if nil == gmId then
    return nil, nil, Result(false, "InvalidRegistration", "gmId\229\136\134\233\133\141\229\164\177\232\180\165")
  end
  return normalized, gmId, nil
end

function Registration.Publish(owner, entry, previous, entries)
  local ownerId, gmKey, gmId = entry.ownerId, entry.gmKey, entry.gmId
  if nil == entries then
    entries = {}
    owner.ByOwner[ownerId] = entries
    owner.OwnerOrder[#owner.OwnerOrder + 1] = ownerId
  end
  local entryOrder = owner.EntryOrderByOwner[ownerId]
  if nil == entryOrder then
    entryOrder = {}
    owner.EntryOrderByOwner[ownerId] = entryOrder
  end
  if nil == previous then
    entryOrder[#entryOrder + 1] = gmKey
  end
  entries[gmKey] = entry
  owner.ByOwner[ownerId] = entries
  owner.ByGmId[gmId] = entry
  owner.ByGmKey[gmKey] = entry
end

return Registration
