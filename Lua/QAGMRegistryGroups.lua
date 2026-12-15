local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Resources = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Registry/QAGMRegistryResources")
local LayoutParser = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Registry/QAGMLayoutParser")
local Groups = {}

function Groups.Mount(owner, declarations, panelData, host, overrides, mountOptions)
  owner:RetryParserCleanup()
  if not owner.IsActive or nil == host or type(host.AddChild) ~= "function" then
    return Support.Result(false, "InvalidHost", "QAGM declaration host is unavailable")
  end
  local parser = owner:GetParserModule()
  if nil == parser then
    return Support.Result(false, "Unavailable", "WidgetParser is unavailable")
  end
  local group = {
    IsGroup = true,
    Registry = owner,
    Entries = {},
    Candidates = {},
    IsMounted = false,
    ParserResources = {
      Widgets = {},
      Handlers = {}
    },
    MountedHost = host,
    CacheRetained = type(mountOptions) == "table" and true == mountOptions.RetainCache,
    AttachedHost = nil
  }
  
  local function Fail(message)
    for _, candidate in ipairs(group.Candidates) do
      owner:ReleaseParserResources(candidate.Handlers, candidate.Content, candidate.Resources)
    end
    owner:ReleaseParserResources(group.RetBtnHandlers, group.ContentBox, group.ParserResources)
    return Support.Result(false, "MountFailed", tostring(message))
  end
  
  local rootOptions = {}
  for key, value in pairs(panelData or {}) do
    rootOptions[key] = value
  end
  rootOptions.LayoutVersion, rootOptions.RootType = 1, "scrollbox"
  rootOptions.Resources = group.ParserResources
  rootOptions.RootParams = {orientation = "vertical"}
  local ok, handlers, _, content = pcall(LayoutParser.ParseContentBox, parser, {
    name = "QAGM declarations",
    content = {}
  }, rootOptions)
  if not ok or nil == content then
    return Fail(handlers)
  end
  group.ContentBox, group.RetBtnHandlers = content, handlers
  local seen = {}
  for _, declaration in ipairs(declarations or {}) do
    local entry = declaration.Entry or owner:GetByGmId(declaration.GmId)
    local prepared = entry and entry.IsPrepared and entry.Registry == owner
    if nil == entry or seen[entry] or not prepared and not owner:IsCurrent(declaration.OwnerId, declaration.GmId, declaration.Generation) then
      return Fail("Declaration generation expired")
    end
    seen[entry] = true
    entry = overrides and overrides[entry.gmId] or entry
    owner.MountSerial = owner.MountSerial + 1
    local options = {}
    for key, value in pairs(panelData or {}) do
      options[key] = value
    end
    options.RootType, options.RootParams = "verticalbox", {}
    local candidate, failure = Resources.BuildCandidate(owner, parser, entry, options, nil, owner.MountSerial)
    if nil == candidate then
      return Fail(failure and failure.Message)
    end
    candidate.Entry, candidate.MountToken = entry, owner.MountSerial
    group.Candidates[#group.Candidates + 1] = candidate
    local added, slot = pcall(content.AddChild, content, candidate.Content)
    if not added or nil == slot then
      return Fail(slot)
    end
    local configured, slotFailure = Resources.ConfigureMountedSlot(owner, slot)
    if not configured then
      return Fail(slotFailure)
    end
  end
  local mounted, slot = pcall(host.AddChild, host, content)
  if not mounted or nil == slot then
    return Fail(slot)
  end
  local configured, failure = Resources.ConfigureMountedSlot(owner, slot)
  if not configured then
    return Fail(failure)
  end
  local previous = owner.ActiveMounts[host]
  if previous and type(mountOptions) == "table" and true == mountOptions.PreservePrevious then
    local suspended, suspendError = owner:SuspendParserEntry(previous)
    if not suspended then
      return Fail("QAGM\229\189\147\229\137\141\229\184\131\229\177\128\230\151\160\230\179\149\230\140\130\232\181\183: " .. tostring(suspendError))
    end
  elseif previous then
    owner:ReleaseParserEntry(previous)
  end
  for _, candidate in ipairs(group.Candidates) do
    local entry = candidate.Entry
    if nil ~= entry.ContentBox then
      owner:ReleaseParserEntry(entry)
    end
    entry.MountToken, entry.IsMounted = candidate.MountToken, true
    entry.MountedHost, entry.MountedPanelBaseData = host, panelData
    entry.MountedMode = type(mountOptions) == "table" and mountOptions.Mode or nil
    entry.ContentBox, entry.RuntimeLayout, entry.nodes = candidate.Content, candidate.Layout, candidate.Nodes
    entry.UpdateNodeIndex, entry.UpdateEntriesByCommand = nil, nil
    entry.RetBtnHandlers, entry.RetTextWidgetTable = candidate.Handlers, candidate.TextWidgets
    entry.ParserResources = candidate.Resources
    entry.NodeById, entry.NodeByPath = candidate.NodeById, candidate.NodeByPath
    entry.WidgetCount = candidate.WidgetCount
    entry.MountedGroup = group
    Resources.BindInputWidgets(owner, candidate.ParserNodes)
    group.Entries[#group.Entries + 1] = entry
  end
  group.IsMounted, group.Candidates = true, nil
  group.AttachedHost = host
  group.MountedPanelBaseData = panelData
  group.MountedMode = type(mountOptions) == "table" and mountOptions.Mode or nil
  owner.ActiveMounts[host], owner.ActiveMount = group, group
  local result = Support.Result(true, "Mounted", "QAGM declaration group mounted")
  result.Mount = group
  return result
end

function Groups.MountCached(owner, group, panelData, host, mountOptions)
  owner:RetryParserCleanup()
  if not (type(group) == "table" and group.IsGroup == true and group.ContentBox ~= nil and Support.IsWidgetValid(group.ContentBox)) or "table" ~= type(group.ParserResources) or "table" ~= type(group.Entries) then
    return Support.Result(false, "StaleGeneration", "QAGM\229\163\176\230\152\142\231\187\132\231\188\147\229\173\152\228\184\141\229\143\175\231\148\168")
  end
  if nil == host or type(host.AddChild) ~= "function" then
    return Support.Result(false, "InvalidHost", "QAGM\229\163\176\230\152\142\229\174\191\228\184\187\228\184\141\229\143\175\231\148\168")
  end
  local requestedMode = type(mountOptions) == "table" and mountOptions.Mode or nil
  if type(mountOptions) == "table" and true == mountOptions.RetainCache then
    group.CacheRetained = true
  end
  if nil ~= requestedMode and nil ~= group.MountedMode and (type(mountOptions) ~= "table" or true ~= mountOptions.SharedLayout) and requestedMode ~= group.MountedMode then
    return Support.Result(false, "ModeChanged", "QAGM\229\163\176\230\152\142\231\187\132\231\188\147\229\173\152\230\168\161\229\188\143\228\184\141\229\140\185\233\133\141")
  end
  for _, entry in ipairs(group.Entries) do
    if not (entry.ContentBox ~= nil and Support.IsWidgetValid(entry.ContentBox)) or "table" ~= type(entry.ParserResources) or "table" ~= type(entry.ParserResources.Widgets) or "table" ~= type(entry.ParserResources.Handlers) or not owner:IsCurrent(entry.ownerId, entry.gmId, entry.generation) then
      return Support.Result(false, "StaleGeneration", "QAGM\229\163\176\230\152\142\231\187\132\229\173\144\233\161\185\231\188\147\229\173\152\228\184\141\229\143\175\231\148\168")
    end
  end
  if true == group.IsMounted and group.MountedHost == host then
    local result = Support.Result(true, "AlreadyMounted", "QAGM\229\163\176\230\152\142\231\187\132\231\188\147\229\173\152\229\183\178\230\140\130\232\189\189")
    result.Mount = group
    return result
  end
  if true ~= group.IsMounted and true == group.CacheRetained and group.AttachedHost == host and "function" == type(group.ContentBox.SetVisibility) then
    local previous = owner.ActiveMounts[host]
    if nil ~= previous and previous ~= group then
      local suspended = owner:SuspendParserEntry(previous)
      if not suspended then
        return Support.Result(false, "MountFailed", "QAGM\229\189\147\229\137\141\229\184\131\229\177\128\230\151\160\230\179\149\230\140\130\232\181\183")
      end
    end
    group.ContentBox:SetVisibility(UE.ESlateVisibility.Visible)
    for _, entry in ipairs(group.Entries or {}) do
      entry.IsMounted, entry.MountedHost = true, host
      entry.MountedPanelBaseData = panelData
      entry.MountedMode = requestedMode or entry.MountedMode
      entry.MountedGroup = group
    end
    group.IsMounted, group.MountedHost = true, host
    group.MountedPanelBaseData, group.MountedMode = panelData, requestedMode or group.MountedMode
    owner.ActiveMounts[host], owner.ActiveMount = group, group
    local result = Support.Result(true, "MountedCached", "QAGM\229\163\176\230\152\142\231\187\132\231\188\147\229\173\152\229\183\178\230\152\190\231\164\186")
    result.Mount = group
    return result
  end
  local previous = owner.ActiveMounts[host]
  local wasMounted = true == group.IsMounted
  local oldHost = group.MountedHost
  local oldPanelData = group.MountedPanelBaseData
  local oldMode = group.MountedMode
  if nil ~= group.Registry and group.Registry ~= owner then
    return Support.Result(false, "StaleGeneration", "QAGM\229\163\176\230\152\142\231\187\132\228\184\141\229\177\158\228\186\142\229\189\147\229\137\141Registry")
  end
  if wasMounted and (nil == oldHost or owner.ActiveMounts[oldHost] ~= group) then
    return Support.Result(false, "StaleGeneration", "QAGM\229\163\176\230\152\142\231\187\132\230\140\130\232\189\189\231\138\182\230\128\129\229\183\178\229\164\177\230\149\136")
  end
  
  local function RestorePrevious()
    if nil == previous or previous == group or previous.IsMounted ~= false or nil == previous.ContentBox or not Support.IsWidgetValid(previous.ContentBox) then
      return false
    end
    local added, previousSlot = Support.GuardedCall(host.AddChild, host, previous.ContentBox)
    if not added or nil == previousSlot or false == previousSlot then
      return false
    end
    local configured = Resources.ConfigureMountedSlot(owner, previousSlot)
    if not configured then
      Support.GuardedCall(previous.ContentBox.RemoveFromParent, previous.ContentBox)
      return false
    end
    if type(previous.ContentBox.SetVisibility) == "function" then
      previous.ContentBox:SetVisibility(UE.ESlateVisibility.Visible)
    end
    if previous.IsGroup then
      for _, child in ipairs(previous.Entries or {}) do
        child.IsMounted, child.MountedHost = true, host
        child.MountedGroup = previous
      end
    end
    previous.IsMounted, previous.MountedHost = true, host
    owner.ActiveMounts[host], owner.ActiveMount = previous, previous
    return true
  end
  
  local function RestoreGroup()
    if not (wasMounted and nil ~= oldHost and Support.IsWidgetValid(group.ContentBox)) or type(oldHost.AddChild) ~= "function" then
      return false
    end
    if group.IsMounted == true and group.MountedHost == oldHost and owner.ActiveMounts[oldHost] == group then
      return true
    end
    local added, oldSlot = Support.GuardedCall(oldHost.AddChild, oldHost, group.ContentBox)
    if not added or nil == oldSlot or false == oldSlot then
      return false
    end
    local configured = Resources.ConfigureMountedSlot(owner, oldSlot)
    if not configured then
      Support.GuardedCall(group.ContentBox.RemoveFromParent, group.ContentBox)
      return false
    end
    if "function" == type(group.ContentBox.SetVisibility) then
      group.ContentBox:SetVisibility(UE.ESlateVisibility.Visible)
    end
    for _, entry in ipairs(group.Entries or {}) do
      entry.IsMounted, entry.MountedHost = true, oldHost
      entry.MountedPanelBaseData, entry.MountedMode = oldPanelData, oldMode
      entry.MountedGroup = group
    end
    group.IsMounted, group.MountedHost = true, oldHost
    group.MountedPanelBaseData, group.MountedMode = oldPanelData, oldMode
    owner.ActiveMounts[oldHost], owner.ActiveMount = group, group
    return true
  end
  
  local function Rollback(message)
    if group.IsMounted == true and group.MountedHost == host and (not wasMounted or oldHost ~= host) then
      owner:SuspendParserEntry(group)
    end
    local previousRestored = RestorePrevious()
    local groupRestored = RestoreGroup()
    if groupRestored then
      owner.ActiveMount = group
    elseif previousRestored then
      owner.ActiveMount = previous
    elseif owner.ActiveMount == nil and wasMounted then
      owner.ActiveMount = group
    end
    return Support.Result(false, "MountFailed", tostring(message))
  end
  
  if nil ~= previous and previous ~= group then
    local suspended = owner:SuspendParserEntry(previous)
    if not suspended then
      return Support.Result(false, "MountFailed", "QAGM\229\189\147\229\137\141\229\184\131\229\177\128\230\151\160\230\179\149\230\140\130\232\181\183")
    end
  end
  if wasMounted and not owner:SuspendParserEntry(group) then
    RestorePrevious()
    return Support.Result(false, "MountFailed", "QAGM\229\163\176\230\152\142\231\187\132\231\188\147\229\173\152\230\151\160\230\179\149\229\136\135\230\141\162\229\174\191\228\184\187")
  end
  local added, slot = Support.GuardedCall(host.AddChild, host, group.ContentBox)
  if not added or nil == slot or false == slot then
    return Rollback(slot)
  end
  local configured, configureError = Resources.ConfigureMountedSlot(owner, slot)
  if not configured then
    Support.GuardedCall(group.ContentBox.RemoveFromParent, group.ContentBox)
    return Rollback(configureError)
  end
  if type(group.ContentBox.SetVisibility) == "function" then
    group.ContentBox:SetVisibility(UE.ESlateVisibility.Visible)
  end
  for _, entry in ipairs(group.Entries) do
    entry.IsMounted, entry.MountedHost = true, host
    entry.MountedPanelBaseData = panelData
    entry.MountedMode = requestedMode or entry.MountedMode
    entry.MountedGroup = group
  end
  group.IsMounted, group.MountedHost = true, host
  group.AttachedHost = host
  group.MountedPanelBaseData, group.MountedMode = panelData, requestedMode or group.MountedMode
  owner.ActiveMounts[host], owner.ActiveMount = group, group
  local result = Support.Result(true, "MountedCached", "QAGM\229\163\176\230\152\142\231\187\132\231\188\147\229\173\152\229\183\178\230\140\130\232\189\189")
  result.Mount = group
  return result
end

function Groups.Release(owner, group)
  local released = true
  group.IsMounted = false
  if owner.ActiveMounts[group.MountedHost] == group then
    owner.ActiveMounts[group.MountedHost] = nil
  end
  if owner.ActiveMount == group then
    owner.ActiveMount = nil
  end
  for _, entry in ipairs(group.Entries or {}) do
    if entry.MountedGroup == group then
      entry.MountedGroup = nil
      if false == owner:ReleaseParserEntry(entry) then
        released = false
      end
    end
  end
  if false == owner:ReleaseParserResources(group.RetBtnHandlers, group.ContentBox, group.ParserResources) then
    released = false
  end
  group.Entries, group.ContentBox, group.RetBtnHandlers = {}, nil, {}
  group.ParserResources = nil
  group.MountedHost, group.MountedPanelBaseData, group.MountedMode = nil, nil, nil
  group.AttachedHost, group.CacheRetained = nil, nil
  return released
end

return Groups
