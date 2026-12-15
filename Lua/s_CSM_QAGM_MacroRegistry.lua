local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Copy = Support.Copy
local Result = Support.Result
local Registration = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Registry/QAGMRegistryRegistration")
local Resources = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Registry/QAGMRegistryResources")
local Updates = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Registry/QAGMRegistryUpdates")
local Groups = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Registry/QAGMRegistryGroups")
local QAGMMacroRegistry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SCHEMA_VERSION = 1

local function HasParserResources(entry)
  local resources = entry and entry.ParserResources or nil
  return type(resources) == "table" and "table" == type(resources.Widgets) and "table" == type(resources.Handlers)
end

local function Warn(message)
  if _SP.Logger ~= nil and type(_SP.Logger.LogWarn) == "function" then
    _SP.Logger.LogWarn("[QAGMMacroRegistry] " .. tostring(message))
  end
end

function QAGMMacroRegistry:OnInitialize()
  self.IsActive = true
  self.Generation = self.Generation or 0
  self.MountSerial = self.MountSerial or 0
  self.ByOwner = {}
  self.OwnerOrder = {}
  self.EntryOrderByOwner = {}
  self.ByGmId = {}
  self.ByGmKey = {}
  self.ActiveMount = nil
  self.ActiveMounts = {}
  self.Revision = 0
  self.ListenerSerial = 0
  self.ChangeListeners = {}
  self.PendingReleases = self.PendingReleases or {}
  self.Diagnostics = {}
  self:RetryParserCleanup()
end

function QAGMMacroRegistry:OnUnInitialize()
  self.ChangeListeners = {}
  local mounts = {}
  for _, mount in pairs(self.ActiveMounts or {}) do
    mounts[#mounts + 1] = mount
  end
  for _, mount in ipairs(mounts) do
    self:ReleaseParserEntry(mount)
  end
  local owners = {}
  for ownerId in pairs(self.ByOwner or {}) do
    owners[#owners + 1] = ownerId
  end
  for i = 1, #owners do
    self:UnregisterOwner(owners[i])
  end
  self:RetryParserCleanup()
  self.IsActive = false
  self.ByOwner = nil
  self.OwnerOrder = nil
  self.EntryOrderByOwner = nil
  self.ByGmId = nil
  self.ByGmKey = nil
  self.ActiveMount = nil
  self.ActiveMounts = nil
  self.ChangeListeners = nil
  self.Diagnostics = nil
end

function QAGMMacroRegistry:AddDiagnostic(message)
  if self.Diagnostics ~= nil then
    self.Diagnostics[#self.Diagnostics + 1] = tostring(message)
  end
  Warn(message)
end

function QAGMMacroRegistry:GetAllocator()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMStableIdAllocator") or nil
end

function QAGMMacroRegistry:GetAdapter()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMLayoutAdapter") or nil
end

function QAGMMacroRegistry:GetParserModule()
  if self.ParentSubModule == nil or type(self.ParentSubModule.GetOtherSubModule) ~= "function" then
    return nil
  end
  return self.ParentSubModule:GetOtherSubModule("WidgetParser")
end

function QAGMMacroRegistry:ReleaseParserResources(retBtnHandlers, content, acquired)
  local released, remaining = Resources.ReleaseParserResources(self, retBtnHandlers, content, acquired)
  if not released then
    self.PendingReleases = self.PendingReleases or {}
    self.PendingReleases[#self.PendingReleases + 1] = remaining
  end
  return released
end

function QAGMMacroRegistry:RetryParserCleanup()
  local pending = self.PendingReleases or {}
  self.PendingReleases = {}
  for _, acquired in ipairs(pending) do
    local released, remaining = Resources.ReleaseParserResources(self, nil, nil, acquired)
    if not released then
      self.PendingReleases[#self.PendingReleases + 1] = remaining
    end
  end
  return 0 == #self.PendingReleases
end

function QAGMMacroRegistry:ReleaseParserEntry(entry)
  if nil == entry then
    return true
  end
  if entry.IsGroup then
    return Groups.Release(self, entry)
  end
  local previousGroup = entry.MountedGroup
  entry.MountToken = (tonumber(entry.MountToken) or 0) + 1
  entry.IsMounted = false
  if self.ActiveMounts and self.ActiveMounts[entry.MountedHost] == entry then
    self.ActiveMounts[entry.MountedHost] = nil
  end
  entry.MountedHost = nil
  entry.AttachedHost = nil
  entry.CacheRetained = nil
  entry.MountedGroup = nil
  local released = self:ReleaseParserResources(entry.RetBtnHandlers, entry.ContentBox, entry.ParserResources)
  entry.ParserResources = nil
  entry.NodeById, entry.NodeByPath = nil, nil
  entry.UpdateNodeIndex, entry.TemplateNodeIndex = nil, nil
  entry.UpdateEntriesByCommand = nil
  entry.WidgetCount = 0
  entry.RetBtnHandlers = {}
  entry.RetTextWidgetTable = {}
  entry.ContentBox = nil
  local runtimeNodes = entry.RuntimeLayout and entry.RuntimeLayout.content or entry.nodes
  
  local function ClearWidgets(nodes)
    for i = 1, #(nodes or {}) do
      nodes[i].widget = nil
      ClearWidgets(nodes[i].childs)
    end
  end
  
  ClearWidgets(runtimeNodes)
  entry.RuntimeLayout = nil
  entry.nodes = entry.layout and entry.layout.content or entry.nodes
  entry._QAGMCallbacksNodes = nil
  if self.ActiveMount == entry then
    self.ActiveMount = nil
  end
  if previousGroup and previousGroup.IsMounted then
    local occupied = false
    for _, sibling in ipairs(previousGroup.Entries) do
      if sibling.IsMounted and sibling.MountedGroup == previousGroup then
        occupied = true
      end
    end
    if not occupied then
      Groups.Release(self, previousGroup)
    end
  end
  return released
end

function QAGMMacroRegistry:NormalizeAndAllocate(ownerId, gmKey, layout)
  return Registration.NormalizeAndAllocate(self, ownerId, gmKey, layout)
end

function QAGMMacroRegistry:BuildEvent(entry, node, eventName)
  return Updates.BuildEvent(self, entry, node, eventName)
end

function QAGMMacroRegistry:DispatchNodeEvent(entry, node, eventName, mountToken, ...)
  return Updates.DispatchNodeEvent(self, entry, node, eventName, mountToken, ...)
end

function QAGMMacroRegistry:PrepareNodeCallbacks(entry, nodes, mountToken)
  return Updates.PrepareNodeCallbacks(self, entry, nodes, mountToken)
end

function QAGMMacroRegistry:PrepareParserLayout(runtimeLayout, panelBaseData, mountOptions)
  return Resources.PrepareParserLayout(self, runtimeLayout, panelBaseData, mountOptions)
end

function QAGMMacroRegistry:BeginTransaction(ownerId)
  if not self.IsActive or type(ownerId) ~= "string" or "" == ownerId then
    return nil, Result(false, "InvalidTransaction", "QAGM transaction owner\230\151\160\230\149\136")
  end
  self.TransactionSerial = (self.TransactionSerial or 0) + 1
  return {
    Registry = self,
    OwnerId = ownerId,
    Generation = self.TransactionSerial,
    Entries = {},
    Keys = {},
    Closed = false
  }, nil
end

function QAGMMacroRegistry:CommitTransaction(transaction)
  if type(transaction) ~= "table" or transaction.Registry ~= self or transaction.Closed == true then
    return Result(false, "InvalidTransaction", "QAGM transaction\230\151\160\230\149\136")
  end
  for _, entry in ipairs(transaction.Entries) do
    local owner = self.ByOwner[entry.ownerId]
    if (owner and owner[entry.gmKey] or nil) ~= entry.PreviousEntry then
      self:RollbackTransaction(transaction)
      return Result(false, "StaleGeneration", "QAGM transaction\230\156\159\233\151\180\229\163\176\230\152\142\229\183\178\229\143\152\229\140\150")
    end
  end
  local published = {}
  for _, entry in ipairs(transaction.Entries) do
    local owner = self.ByOwner[entry.ownerId]
    local previous = owner and owner[entry.gmKey] or nil
    if nil ~= previous then
      self:ReleaseParserEntry(previous)
    end
    Registration.Publish(self, entry, previous, owner)
    entry.IsPrepared, entry.PreviousEntry, entry.Transaction = false, nil, nil
    published[#published + 1] = entry
  end
  transaction.Closed = true
  for _, entry in ipairs(published) do
    self:NotifyChanged("registered", entry)
  end
  return Result(true, "Committed", "QAGM transaction\229\183\178\230\143\144\228\186\164")
end

function QAGMMacroRegistry:RollbackTransaction(transaction)
  if type(transaction) ~= "table" or transaction.Registry ~= self or transaction.Closed == true then
    return Result(false, "InvalidTransaction", "QAGM transaction\230\151\160\230\149\136")
  end
  for index = #transaction.Entries, 1, -1 do
    local entry = transaction.Entries[index]
    if entry.IsPrepared then
      self:DiscardCandidate(entry)
    end
  end
  transaction.Closed = true
  return Result(true, "RolledBack", "QAGM transaction\229\183\178\229\155\158\230\187\154")
end

function QAGMMacroRegistry:Register(ownerId, gmKey, layout, context)
  local normalized, gmId, errorResult = Registration.Prepare(self, ownerId, gmKey, layout)
  if nil == normalized then
    return errorResult
  end
  local routesAccepted, routesError = Registration.ValidateRoutes(normalized, context)
  if not routesAccepted then
    return Result(false, "MissingEventHandler", routesError)
  end
  local owner = self.ByOwner[ownerId]
  local previous = owner and owner[gmKey] or nil
  self.Generation = self.Generation + 1
  local entry = {
    schemaVersion = SCHEMA_VERSION,
    ownerId = ownerId,
    gmKey = gmKey,
    gmId = gmId,
    generation = self.Generation,
    context = context,
    layout = normalized,
    nodes = normalized.content,
    RuntimeLayout = nil,
    RetBtnHandlers = {},
    RetTextWidgetTable = {},
    ContentBox = nil,
    IsMounted = false,
    MountToken = 0,
    MountedHost = nil
  }
  local transaction = context and context.Transaction or nil
  if context and (context.DeferPublish == true or nil ~= transaction) then
    if nil ~= transaction and (transaction.Registry ~= self or transaction.OwnerId ~= ownerId or true == transaction.Closed) then
      return Result(false, "InvalidTransaction", "QAGM transaction owner\230\151\160\230\149\136")
    end
    if nil ~= transaction then
      transaction.Keys = transaction.Keys or {}
      if nil ~= transaction.Keys[gmKey] then
        return Result(false, "DuplicateDeclaration", "QAGM transaction\229\134\133\233\135\141\229\164\141\229\163\176\230\152\142GM\233\148\174: " .. tostring(gmKey))
      end
      transaction.Keys[gmKey] = entry
    end
    entry.IsPrepared, entry.Registry, entry.PreviousEntry = true, self, previous
    entry.Transaction = transaction
    if nil ~= transaction then
      transaction.Entries[#transaction.Entries + 1] = entry
    end
    return {
      Accepted = true,
      Code = "Prepared",
      OwnerId = ownerId,
      GmId = gmId,
      Generation = entry.generation,
      Entry = entry
    }
  end
  local mounted = false
  local candidateHost = type(context) == "table" and context.ContentHost or nil
  local candidatePanelData = type(context) == "table" and context.PanelBaseData or nil
  if nil == candidateHost and previous and previous.IsMounted and not previous.MountedGroup then
    candidateHost, candidatePanelData = previous.MountedHost, previous.MountedPanelBaseData
  end
  if nil ~= candidateHost then
    local mountResult = self:MountEntry(entry, candidatePanelData, candidateHost)
    if true ~= mountResult.Accepted then
      return mountResult
    end
    mounted = true
  elseif previous and previous.IsMounted and previous.MountedGroup then
    local group, declarations = previous.MountedGroup, {}
    for _, sibling in ipairs(group.Entries) do
      if sibling.IsMounted then
        declarations[#declarations + 1] = {
          OwnerId = sibling.ownerId,
          GmId = sibling.gmId,
          Generation = sibling.generation
        }
      end
    end
    local result = Groups.Mount(self, declarations, previous.MountedPanelBaseData, group.MountedHost, {
      [previous.gmId] = entry
    })
    if true ~= result.Accepted then
      return result
    end
    mounted = true
  end
  if nil ~= previous then
    self:ReleaseParserEntry(previous)
    self.ByGmId[previous.gmId] = nil
  end
  Registration.Publish(self, entry, previous, owner)
  self:NotifyChanged("registered", entry)
  return {
    Accepted = true,
    Code = nil == previous and "Registered" or "Updated",
    OwnerId = ownerId,
    GmId = gmId,
    Generation = entry.generation,
    Mounted = mounted
  }
end

function QAGMMacroRegistry:PublishCandidate(entry)
  if nil == entry or entry.Registry ~= self or entry.IsPrepared ~= true then
    return Result(false, "InvalidCandidate", "QAGM candidate is not owned by this Registry")
  end
  local entries = self.ByOwner[entry.ownerId]
  local previous = entries and entries[entry.gmKey]
  if previous ~= entry.PreviousEntry then
    return Result(false, "StaleGeneration", "QAGM declaration changed during preparation")
  end
  if previous then
    self:ReleaseParserEntry(previous)
  end
  Registration.Publish(self, entry, previous, entries)
  entry.IsPrepared, entry.PreviousEntry = false, nil
  self:NotifyChanged("registered", entry)
  return Result(true, "Registered", "QAGM candidate published")
end

function QAGMMacroRegistry:DiscardCandidate(entry)
  if entry and entry.Registry == self and entry.IsPrepared == true then
    self:ReleaseParserEntry(entry)
    entry.IsPrepared, entry.PreviousEntry = false, nil
  end
end

function QAGMMacroRegistry:SuspendParserEntry(entry)
  if nil == entry or entry.IsMounted ~= true then
    return true
  end
  local host = entry.MountedHost
  local ok, failure = Support.GuardedCall(function()
    if entry.CacheRetained == true and entry.ContentBox ~= nil and Support.IsWidgetValid(entry.ContentBox) and type(entry.ContentBox.SetVisibility) == "function" then
      entry.ContentBox:SetVisibility(UE.ESlateVisibility.Collapsed)
      entry.AttachedHost = host
      if entry.IsGroup then
        for _, child in ipairs(entry.Entries or {}) do
          child.IsMounted = false
          child.MountedHost = nil
          child.AttachedHost = host
        end
      end
    elseif entry.IsGroup then
      local groupContent = entry.ContentBox
      if nil ~= groupContent and Support.IsWidgetValid(groupContent) and "function" == type(groupContent.RemoveFromParent) then
        groupContent:RemoveFromParent()
      end
      for _, child in ipairs(entry.Entries or {}) do
        child.IsMounted = false
        child.MountedHost = nil
      end
    else
      local content = entry.ContentBox
      if nil ~= content and Support.IsWidgetValid(content) and "function" == type(content.RemoveFromParent) then
        content:RemoveFromParent()
      end
      entry.IsMounted = false
      entry.MountedHost = nil
    end
  end)
  if not ok then
    self:AddDiagnostic("QAGM\230\140\130\232\181\183\229\138\168\230\128\129\229\184\131\229\177\128\229\164\177\232\180\165: " .. tostring(failure))
    return false, failure
  end
  entry.IsMounted = false
  if self.ActiveMounts and nil ~= host and self.ActiveMounts[host] == entry then
    self.ActiveMounts[host] = nil
  end
  if self.ActiveMount == entry then
    self.ActiveMount = nil
  end
  entry.MountedHost = nil
  if entry.CacheRetained ~= true then
    entry.AttachedHost = nil
  end
  return true
end

local function DetachCachedGroup(owner, entry)
  local group = entry and entry.MountedGroup or nil
  if nil == group or group.IsMounted == true then
    return
  end
  local siblings = {}
  for _, sibling in ipairs(group.Entries or {}) do
    if sibling ~= entry then
      siblings[#siblings + 1] = sibling
    end
  end
  for _, sibling in ipairs(siblings) do
    owner:ReleaseParserEntry(sibling)
  end
  owner:ReleaseParserResources(group.RetBtnHandlers, group.ContentBox, group.ParserResources)
  group.Entries, group.ContentBox, group.RetBtnHandlers = {}, nil, {}
  group.ParserResources = nil
  entry.MountedGroup = nil
end

function QAGMMacroRegistry:MountCachedEntry(entry, panelBaseData, host, mountOptions)
  if not (nil ~= entry and entry.Registry == self and Support.IsWidgetValid(entry.ContentBox) and HasParserResources(entry)) or not self:IsCurrent(entry.ownerId, entry.gmId, entry.generation) then
    return Result(false, "StaleGeneration", "QAGM\231\188\147\229\173\152\229\184\131\229\177\128\228\184\141\229\143\175\231\148\168")
  end
  local requestedMode = type(mountOptions) == "table" and mountOptions.Mode or nil
  if nil ~= requestedMode and nil ~= entry.MountedMode and (type(mountOptions) ~= "table" or mountOptions.SharedLayout ~= true) and requestedMode ~= entry.MountedMode then
    return Result(false, "ModeChanged", "QAGM\231\188\147\229\173\152\229\184\131\229\177\128\230\168\161\229\188\143\228\184\141\229\140\185\233\133\141")
  end
  if nil == host or type(host.AddChild) ~= "function" then
    return Result(false, "InvalidHost", "QAGMParserContentHost\228\184\141\229\143\175\231\148\168")
  end
  if true ~= entry.IsMounted and true == entry.CacheRetained and entry.AttachedHost == host and "function" == type(entry.ContentBox.SetVisibility) then
    local previous = self.ActiveMounts[host]
    if nil ~= previous and previous ~= entry then
      local suspended = self:SuspendParserEntry(previous)
      if not suspended then
        return Result(false, "MountFailed", "QAGM\229\189\147\229\137\141\229\184\131\229\177\128\230\151\160\230\179\149\230\140\130\232\181\183")
      end
    end
    entry.ContentBox:SetVisibility(UE.ESlateVisibility.Visible)
    entry.IsMounted, entry.MountedHost = true, host
    entry.MountedPanelBaseData = panelBaseData
    entry.MountedMode = requestedMode or entry.MountedMode
    self.ActiveMount = entry
    self.ActiveMounts[host] = entry
    return Result(true, "MountedCached", "QAGM\231\188\147\229\173\152\229\184\131\229\177\128\229\183\178\230\152\190\231\164\186")
  end
  DetachCachedGroup(self, entry)
  self:RetryParserCleanup()
  if true == entry.IsMounted and entry.MountedHost == host then
    return Result(true, "AlreadyMounted", "QAGM\231\188\147\229\173\152\229\184\131\229\177\128\229\183\178\230\140\130\232\189\189")
  end
  local previousMount = self.ActiveMounts[host]
  local activeBefore = self.ActiveMount
  local entryWasMounted = true == entry.IsMounted
  local entryHost = entry.MountedHost
  local entryPanelData = entry.MountedPanelBaseData
  local entryMode = entry.MountedMode
  
  local function Restore(target, targetHost, targetPanelData, targetMode)
    if nil == target or nil == target.ContentBox or nil == targetHost then
      return false
    end
    local addOk, slotOrError = Support.GuardedCall(targetHost.AddChild, targetHost, target.ContentBox)
    if not addOk or nil == slotOrError or false == slotOrError then
      return false
    end
    local configured = Resources.ConfigureMountedSlot(self, slotOrError)
    if not configured then
      Support.GuardedCall(target.ContentBox.RemoveFromParent, target.ContentBox)
      return false
    end
    if type(target.ContentBox.SetVisibility) == "function" then
      target.ContentBox:SetVisibility(UE.ESlateVisibility.Visible)
    end
    if target.IsGroup then
      for _, child in ipairs(target.Entries or {}) do
        child.IsMounted, child.MountedHost = true, targetHost
        child.MountedGroup = target
      end
    end
    target.IsMounted = true
    target.MountedHost = targetHost
    target.MountedPanelBaseData = targetPanelData
    target.MountedMode = targetMode
    self.ActiveMounts[targetHost] = target
    return true
  end
  
  local function Rollback(message)
    if entry.IsMounted == true and entry.MountedHost == host and (not entryWasMounted or entryHost ~= host) then
      self:SuspendParserEntry(entry)
    end
    local previousRestored = Restore(previousMount, host, previousMount and previousMount.MountedPanelBaseData or nil, previousMount and previousMount.MountedMode or nil)
    local entryRestored = true
    if entryWasMounted and entry ~= previousMount then
      entryRestored = Restore(entry, entryHost, entryPanelData, entryMode)
    end
    if nil ~= activeBefore and activeBefore.IsMounted == true then
      self.ActiveMount = activeBefore
    elseif previousRestored then
      self.ActiveMount = previousMount
    elseif entryRestored and entryWasMounted then
      self.ActiveMount = entry
    end
    return Result(false, "MountFailed", tostring(message))
  end
  
  if entry.IsMounted == true and not self:SuspendParserEntry(entry) then
    return Result(false, "MountFailed", "QAGM\231\188\147\229\173\152\229\184\131\229\177\128\230\151\160\230\179\149\229\136\135\230\141\162\229\174\191\228\184\187")
  end
  if nil ~= previousMount and previousMount ~= entry then
    local suspended, suspendError = self:SuspendParserEntry(previousMount)
    if not suspended then
      if entryWasMounted and entry ~= previousMount and entry.IsMounted ~= true then
        Restore(entry, entryHost, entryPanelData, entryMode)
        if nil ~= activeBefore and activeBefore.IsMounted == true then
          self.ActiveMount = activeBefore
        end
      end
      return Result(false, "MountFailed", "QAGM\229\189\147\229\137\141\229\184\131\229\177\128\230\151\160\230\179\149\230\140\130\232\181\183: " .. tostring(suspendError))
    end
  end
  local addOk, slotOrError = Support.GuardedCall(host.AddChild, host, entry.ContentBox)
  if not addOk or nil == slotOrError or false == slotOrError then
    return Rollback(slotOrError)
  end
  local slotConfigured, slotError = Resources.ConfigureMountedSlot(self, slotOrError)
  if not slotConfigured then
    Support.GuardedCall(entry.ContentBox.RemoveFromParent, entry.ContentBox)
    return Rollback(slotError)
  end
  if type(entry.ContentBox.SetVisibility) == "function" then
    entry.ContentBox:SetVisibility(UE.ESlateVisibility.Visible)
  end
  entry.IsMounted = true
  entry.MountedHost = host
  entry.MountedPanelBaseData = panelBaseData
  entry.MountedMode = requestedMode or entry.MountedMode
  self.ActiveMount = entry
  self.ActiveMounts[host] = entry
  return Result(true, "MountedCached", "QAGM\231\188\147\229\173\152\229\184\131\229\177\128\229\183\178\230\140\130\232\189\189")
end

function QAGMMacroRegistry:MountEntry(entry, panelBaseData, host, mountOptions)
  self:RetryParserCleanup()
  if nil == entry then
    return Result(false, "StaleGeneration", "QAGM\229\174\143generation\229\183\178\229\164\177\230\149\136")
  end
  local parser = self:GetParserModule()
  if nil == parser or type(parser.ParseContentBox) ~= "function" then
    return Result(false, "Unavailable", "WidgetParser\230\168\161\229\157\151\228\184\141\229\143\175\231\148\168")
  end
  if nil == host or "function" ~= type(host.AddChild) then
    return Result(false, "InvalidHost", "QAGMParserContentHost\228\184\141\229\143\175\231\148\168")
  end
  DetachCachedGroup(self, entry)
  self.MountSerial = self.MountSerial + 1
  local mountToken = self.MountSerial
  local candidate, errorResult = Resources.BuildCandidate(self, parser, entry, panelBaseData, mountOptions, mountToken)
  if nil == candidate then
    return errorResult
  end
  local runtimeLayout, runtimeNodes = candidate.Layout, candidate.Nodes
  local handlers, textWidgets, content = candidate.Handlers, candidate.TextWidgets, candidate.Content
  local previousMount = self.ActiveMounts[host]
  local addOk, slotOrError = Support.GuardedCall(host.AddChild, host, content)
  if not addOk or nil == slotOrError or false == slotOrError then
    self:AddDiagnostic("QAGM\229\138\168\230\128\129\229\174\191\228\184\187\230\140\130\232\189\189\229\164\177\232\180\165: " .. tostring(slotOrError))
    self:ReleaseParserResources(handlers, content, candidate.Resources)
    return Result(false, "MountFailed", tostring(slotOrError))
  end
  local slotConfigured, slotError = Resources.ConfigureMountedSlot(self, slotOrError)
  if not slotConfigured then
    self:AddDiagnostic("QAGM\229\138\168\230\128\129\229\174\191\228\184\187\230\167\189\228\189\141\233\133\141\231\189\174\229\164\177\232\180\165: " .. tostring(slotError))
    self:ReleaseParserResources(handlers, content, candidate.Resources)
    return Result(false, "MountFailed", tostring(slotError))
  end
  Resources.BindInputWidgets(self, candidate.ParserNodes)
  if nil ~= previousMount then
    if type(mountOptions) == "table" and mountOptions.PreservePrevious == true and previousMount ~= entry then
      local suspended, suspendError = self:SuspendParserEntry(previousMount)
      if not suspended then
        self:ReleaseParserResources(handlers, content, candidate.Resources)
        return Result(false, "MountFailed", "QAGM\229\189\147\229\137\141\229\184\131\229\177\128\230\151\160\230\179\149\230\140\130\232\181\183: " .. tostring(suspendError))
      end
    else
      self:ReleaseParserEntry(previousMount)
    end
  end
  if nil ~= entry.ContentBox then
    self:ReleaseParserEntry(entry)
  end
  entry.MountToken = mountToken
  entry.RetBtnHandlers = handlers or {}
  entry.RetTextWidgetTable = textWidgets or {}
  entry.ContentBox = content
  entry.ParserResources = candidate.Resources
  entry.NodeById, entry.NodeByPath = candidate.NodeById, candidate.NodeByPath
  entry.WidgetCount = candidate.WidgetCount
  entry.RuntimeLayout = runtimeLayout
  entry.nodes = runtimeNodes
  entry.UpdateNodeIndex, entry.UpdateEntriesByCommand = nil, nil
  entry.IsMounted = true
  entry.MountedHost = host
  entry.MountedPanelBaseData = panelBaseData
  entry.MountedMode = type(mountOptions) == "table" and mountOptions.Mode or nil
  entry.CacheRetained = type(mountOptions) == "table" and true == mountOptions.RetainCache
  entry.AttachedHost = host
  self.ActiveMount = entry
  self.ActiveMounts[host] = entry
  local result = Result(true, "Mounted", "QAGM\229\138\168\230\128\129\229\184\131\229\177\128\229\183\178\230\140\130\232\189\189")
  result.OwnerId = entry.ownerId
  result.GmId = entry.gmId
  result.Generation = entry.generation
  result.PreviousReleased = nil ~= previousMount
  result.Restored = type(mountOptions) == "table" and mountOptions.Role == "restore"
  return result
end

function QAGMMacroRegistry:Mount(ownerId, gmId, generation, panelBaseData, host, mountOptions)
  local entry = self.ByGmId[tonumber(gmId)]
  if nil == entry or entry.ownerId ~= ownerId or entry.generation ~= tonumber(generation) then
    return Result(false, "StaleGeneration", "QAGM\229\174\143generation\229\183\178\229\164\177\230\149\136")
  end
  return self:MountEntry(entry, panelBaseData, host, mountOptions)
end

function QAGMMacroRegistry:Unmount(ownerId, gmId, generation)
  local entry = self.ByGmId and self.ByGmId[tonumber(gmId)] or nil
  if nil == entry or entry.ownerId ~= ownerId or entry.generation ~= tonumber(generation) then
    return Result(false, "StaleGeneration", "QAGM\229\174\143generation\229\183\178\229\164\177\230\149\136")
  end
  if entry.IsMounted ~= true then
    return Result(true, "AlreadyUnmounted", "QAGM\229\138\168\230\128\129\229\184\131\229\177\128\230\156\170\230\140\130\232\189\189")
  end
  self:ReleaseParserEntry(entry)
  return Result(true, "Unmounted", "QAGM\229\138\168\230\128\129\229\184\131\229\177\128\229\183\178\233\135\138\230\148\190")
end

function QAGMMacroRegistry:GetMountedContentBox(host)
  local mount = nil ~= host and self.ActiveMounts[host] or self.ActiveMount
  if nil == mount or mount.IsMounted ~= true then
    return nil
  end
  return mount.ContentBox
end

function QAGMMacroRegistry:GetMountedNodes(host)
  local mount = host and self.ActiveMounts[host] or self.ActiveMount
  if nil == mount or not mount.IsMounted then
    return {}
  end
  if not mount.IsGroup then
    return mount.nodes
  end
  local nodes = {}
  for _, entry in ipairs(mount.Entries) do
    if entry.IsMounted and entry.MountedGroup == mount then
      for _, node in ipairs(entry.nodes) do
        nodes[#nodes + 1] = node
      end
    end
  end
  return nodes
end

function QAGMMacroRegistry:ApplyItemState(command, host)
  return Updates.ApplyItemState(self, command, host)
end

QAGMMacroRegistry.UpdateCommandState = QAGMMacroRegistry.ApplyItemState

function QAGMMacroRegistry:MountDeclarations(declarations, panelData, host, mountOptions)
  return Groups.Mount(self, declarations, panelData, host, nil, mountOptions)
end

function QAGMMacroRegistry:MountCachedGroup(group, panelData, host, mountOptions)
  return Groups.MountCached(self, group, panelData, host, mountOptions)
end

function QAGMMacroRegistry:UnmountHost(host)
  local released = self:RetryParserCleanup()
  local mount = self.ActiveMounts and self.ActiveMounts[host]
  if mount and self:ReleaseParserEntry(mount) == false then
    released = false
  end
  return Result(released, released and "Unmounted" or "CleanupFailed", released and "QAGM host released" or "QAGM host cleanup pending")
end

function QAGMMacroRegistry:GetMountedLayoutSpacing()
  local mount = self.ActiveMount
  if nil == mount or mount.IsMounted ~= true then
    return 0, 0
  end
  local layout = mount.RuntimeLayout or mount.layout
  local root = layout and layout.content and layout.content[1] or nil
  local params = root and root.params or nil
  if type(params) ~= "table" then
    return 0, 0
  end
  local innerX = tonumber(params.innerx) or 0
  local innerY = tonumber(params.innery) or 0
  if innerX < 0 then
    innerX = 0
  end
  if innerY < 0 then
    innerY = 0
  end
  return innerX, innerY
end

function QAGMMacroRegistry:GetProjectedItems()
  return Registration.GetProjectedItems(self)
end

function QAGMMacroRegistry:GetDeclarations(options)
  return Registration.GetDeclarations(self, options)
end

function QAGMMacroRegistry:GetCategories(options)
  return Registration.GetCategories(self, options)
end

function QAGMMacroRegistry:GetRevision()
  return self.Revision or 0
end

function QAGMMacroRegistry:AddChangeListener(listenerOwner, callback)
  if not self.IsActive or type(callback) ~= "function" then
    return nil
  end
  self.ListenerSerial = self.ListenerSerial + 1
  self.ChangeListeners[self.ListenerSerial] = {Owner = listenerOwner, Callback = callback}
  return self.ListenerSerial
end

function QAGMMacroRegistry:RemoveChangeListener(token)
  if self.ChangeListeners ~= nil then
    self.ChangeListeners[token] = nil
  end
end

function QAGMMacroRegistry:NotifyChanged(kind, entry)
  self.Revision = self.Revision + 1
  local listeners = {}
  for token, listener in pairs(self.ChangeListeners or {}) do
    listeners[#listeners + 1] = {Token = token, Listener = listener}
  end
  for _, item in ipairs(listeners) do
    local listener = item.Listener
    if self.ChangeListeners[item.Token] == listener then
      local ok, failure = Support.GuardedCall(listener.Callback, listener.Owner, {
        Kind = kind,
        Revision = self.Revision,
        OwnerId = entry.ownerId,
        GmKey = entry.gmKey,
        GmId = entry.gmId,
        Generation = entry.generation,
        InternalProjection = entry.context and entry.context.InternalProjection == true
      })
      if not ok then
        self:AddDiagnostic("QAGM declaration listener: " .. tostring(failure))
      end
    end
  end
end

function QAGMMacroRegistry:GetResourceCounts()
  local counts = {
    Mounts = 0,
    Widgets = 0,
    Delegates = 0,
    PendingReleases = #(self.PendingReleases or {})
  }
  for _, entry in pairs(self.ActiveMounts or {}) do
    counts.Mounts = counts.Mounts + 1
    if entry.IsGroup then
      counts.Widgets = counts.Widgets + #(entry.ParserResources.Widgets or {})
    end
    for _, child in ipairs(entry.IsGroup and entry.Entries or {entry}) do
      counts.Widgets = counts.Widgets + #(child.ParserResources and child.ParserResources.Widgets or {})
      counts.Delegates = counts.Delegates + #(child.ParserResources and child.ParserResources.Handlers or {})
    end
  end
  for _, acquired in ipairs(self.PendingReleases or {}) do
    counts.Widgets = counts.Widgets + #acquired.Widgets
    counts.Delegates = counts.Delegates + #acquired.Handlers
  end
  return counts
end

function QAGMMacroRegistry:Get(ownerId, gmKey)
  local owner = self.ByOwner[ownerId]
  return owner and owner[gmKey] or nil
end

function QAGMMacroRegistry:GetByGmId(gmId)
  return self.ByGmId and self.ByGmId[tonumber(gmId)] or nil
end

function QAGMMacroRegistry:IsCurrent(ownerId, gmId, generation)
  local entry = self.ByGmId and self.ByGmId[tonumber(gmId)] or nil
  return nil ~= entry and entry.ownerId == ownerId and entry.generation == tonumber(generation)
end

function QAGMMacroRegistry:ApplyNodeUpdate(target, updateType, payload)
  return Updates.ApplyNodeUpdate(self, target, updateType, payload)
end

function QAGMMacroRegistry:Update(ownerId, gmId, widgetId, generation, updateType, payload)
  return Updates.Update(self, ownerId, gmId, widgetId, generation, updateType, payload)
end

function QAGMMacroRegistry:RegisterLegacyMacro(ownerId, gmKey, macroName, args, context)
  return Registration.RegisterLegacyMacro(self, ownerId, gmKey, macroName, args, context)
end

function QAGMMacroRegistry:Unregister(ownerId, gmKey)
  local owner = self.ByOwner and self.ByOwner[ownerId]
  local entry = owner and owner[gmKey] or nil
  if nil == entry then
    return Result(true, "AlreadyUnregistered", "\229\174\143\230\179\168\229\134\140\233\161\185\228\184\141\229\173\152\229\156\168")
  end
  self:ReleaseParserEntry(entry)
  local context = entry.context or {}
  if context.InternalProjection ~= true then
    local operator = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMOperator")
    if operator and type(operator.RemoveCommandDeclaration) == "function" then
      for _, command in ipairs(context.ProjectedItems or {}) do
        local ok, failure = Support.GuardedCall(operator.RemoveCommandDeclaration, operator, command)
        if not ok then
          self:AddDiagnostic("QAGM command teardown: " .. tostring(failure))
        end
      end
    end
  end
  owner[gmKey] = nil
  self.ByGmId[entry.gmId] = nil
  if self.ByGmKey[gmKey] == entry then
    self.ByGmKey[gmKey] = nil
  end
  if nil == next(owner) then
    self.ByOwner[ownerId] = nil
    self.EntryOrderByOwner[ownerId] = nil
    for index = #(self.OwnerOrder or {}), 1, -1 do
      if self.OwnerOrder[index] == ownerId then
        table.remove(self.OwnerOrder, index)
        break
      end
    end
  else
    local entryOrder = self.EntryOrderByOwner[ownerId]
    for index = #(entryOrder or {}), 1, -1 do
      if entryOrder[index] == gmKey then
        table.remove(entryOrder, index)
        break
      end
    end
  end
  self:NotifyChanged("unregistered", entry)
  return Result(true, "Unregistered", "\229\174\143\230\179\168\229\134\140\233\161\185\229\183\178\230\179\168\233\148\128")
end

function QAGMMacroRegistry:UnregisterOwner(ownerId)
  local owner = self.ByOwner and self.ByOwner[ownerId]
  if nil == owner then
    return Result(true, "Unregistered", "owner\230\178\161\230\156\137\230\179\168\229\134\140\233\161\185")
  end
  local keys = {}
  for gmKey in pairs(owner) do
    keys[#keys + 1] = gmKey
  end
  for i = 1, #keys do
    self:Unregister(ownerId, keys[i])
  end
  return Result(true, "Unregistered", "owner\230\179\168\229\134\140\233\161\185\229\183\178\230\179\168\233\148\128")
end

function QAGMMacroRegistry:GetDiagnostics()
  return Copy(self.Diagnostics or {})
end

function QAGMMacroRegistry:GetSchemaVersion()
  return SCHEMA_VERSION
end

return QAGMMacroRegistry
