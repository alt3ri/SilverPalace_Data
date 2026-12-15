local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Adapter = require("Module/CommonSubModule/SubModule_QAGM/QAGMConfigAdapter")
local MacroBuilder = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroBuilder")
local FloatingWindow = require("Module/CommonSubModule/SubModule_QAGM/QAGMFloatingWindow")
local Search = require("Module/CommonSubModule/SubModule_QAGM/QAGMCommandSearch")
local Copy = Support.Copy
local PreviewHost = {}
PreviewHost.__index = PreviewHost

local function Shallow(value)
  local copy = {}
  for key, child in pairs(value or {}) do
    copy[key] = child
  end
  return copy
end

local function MountAccepted(result)
  return true == result or type(result) == "table" and true == result.Accepted
end

local function CleanupAccepted(ok, result)
  return ok and false ~= result and (type(result) ~= "table" or false ~= result.Accepted)
end

local function UnregisterRegistration(registration)
  if nil == registration or nil == registration.Handle then
    return true
  end
  local ok, result = pcall(function()
    return require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):Unregister(registration.Handle)
  end)
  return ok and type(result) == "table" and result.Accepted == true
end

local function RetainRegistration(self, registration)
  if nil == registration or nil == registration.Handle then
    return
  end
  self.RegistrationCache["__cleanup_registration_" .. tostring(registration.Handle)] = registration
end

local function ReleaseParserEntry(registry, entry)
  if nil == registry or type(registry.ReleaseParserEntry) ~= "function" or nil == entry then
    return true
  end
  local ok, result = pcall(registry.ReleaseParserEntry, registry, entry)
  return CleanupAccepted(ok, result)
end

local function RestoreBuildState(self, previous)
  if nil == previous or nil == previous.Catalog then
    return false
  end
  self.Catalog, self.SourceSnapshot = previous.Catalog, previous.SourceSnapshot
  self.DeclarationsDirty = false
  local options = Shallow(previous.Options)
  options.Snapshot = previous.Catalog
  options.CategoryKey = previous.CategoryKey
  options.TabKey = previous.TabKey
  options.Mode = previous.Mode
  options.ContentHost = previous.ContentHost
  options._QAGMRestoring = true
  local projection, failure = self:Build(options)
  if nil == projection and _SP.Logger and type(_SP.Logger.LogError) == "function" then
    _SP.Logger.LogError("[QAGM] previous preview restore failed: %s", tostring(failure))
  end
  return nil ~= projection
end

function PreviewHost.New(options)
  options = options or {}
  local self = setmetatable({
    Registry = options.Registry,
    QAGMSystem = options.QAGMSystem,
    Adapter = options.Adapter or Adapter,
    State = options.State,
    EventRouter = options.EventRouter,
    OnDeclarationsChanged = options.OnDeclarationsChanged,
    OwnerId = "QAGM/" .. tostring(options.OwnerId or "preview"),
    Generation = 0,
    Active = false,
    Destroyed = false,
    Mounted = false,
    RegistrationCache = {},
    GroupCache = {},
    SearchCacheOrder = {},
    SearchCacheLimit = tonumber(options.SearchCacheLimit) or 4,
    TabCacheOrder = {},
    TabCacheLimit = tonumber(options.TabCacheLimit) or 8,
    Registrations = {},
    Projections = {},
    CurrentCommands = {},
    CurrentOptions = {},
    CardPoolRevision = 0,
    LastBuildRebound = false,
    ParserHost = options.ParserHost,
    ContentHost = options.ContentHost,
    PanelBaseData = options.PanelBaseData or {},
    ProjectionOptions = {},
    MacroStyle = options.MacroStyle,
    ItemDesiredHeight = tonumber(options.ItemDesiredHeight),
    MeasureItemDesiredSize = options.MeasureItemDesiredSize
  }, PreviewHost)
  self.Window = options.Window or FloatingWindow.New({
    Profile = options.Profile or "qagm",
    Viewport = options.Viewport,
    ViewportWidth = options.ViewportWidth,
    ViewportHeight = options.ViewportHeight,
    DPI = options.DPI,
    AuthoredSize = options.AuthoredSize,
    DesiredSize = options.DesiredSize,
    RequiredSize = options.RequiredSize,
    ApplyGeometry = options.ApplyGeometry,
    Persist = options.Persist
  })
  if self.Registry and type(self.Registry.AddChangeListener) == "function" then
    self.RegistryListener = self.Registry:AddChangeListener(self, function(owner, change)
      if not owner.Active or owner.Destroyed or change.InternalProjection then
        return
      end
      owner.DeclarationsDirty = true
      if not owner.Building and type(owner.OnDeclarationsChanged) == "function" then
        owner.OnDeclarationsChanged(change)
      end
    end)
  end
  return self
end

function PreviewHost:IsCurrent(generation)
  return not self.Destroyed and self.Active and tonumber(generation) == self.Generation
end

function PreviewHost:Delayed(callback, generation)
  local expected = tonumber(generation) or self.Generation
  return function(...)
    if not self:IsCurrent(expected) or type(callback) ~= "function" then
      return false, "stale preview generation"
    end
    return callback(...)
  end
end

function PreviewHost:DetachProjection()
  if not self.Mounted then
    return true
  end
  if self.Registry and type(self.Registry.UnmountHost) == "function" then
    local ok, result = pcall(self.Registry.UnmountHost, self.Registry, self.ContentHost)
    if not CleanupAccepted(ok, result) then
      return false
    end
  elseif "function" == type(self.ParserHost) then
    local ok, result = pcall(self.ParserHost, self.ContentHost, nil, self.MountedMode, {
      Unmount = true,
      Generation = self.Generation
    })
    if not ok or false == result then
      return false
    end
  end
  self.Mounted, self.MountedMode = false, nil
  return true
end

local function ReleaseRegistrations(registrations)
  local released = true
  for index = #(registrations or {}), 1, -1 do
    local registration = registrations[index]
    if registration and registration.Handle and not UnregisterRegistration(registration) then
      released = false
    end
  end
  return released
end

function PreviewHost:DestroyRegistrations()
  if self.Registry and type(self.Registry.RetryParserCleanup) == "function" and self.Registry:RetryParserCleanup() == false then
    return false
  end
  local releasedGroups, remainingGroups, groupsReleased = {}, {}, true
  
  local function ReleaseGroup(group)
    if group and nil == releasedGroups[group] and self.Registry and type(self.Registry.ReleaseParserEntry) == "function" then
      releasedGroups[group] = ReleaseParserEntry(self.Registry, group)
      if not releasedGroups[group] then
        groupsReleased = false
        remainingGroups["__cleanup_group_" .. tostring(group)] = {Group = group}
      end
    end
  end
  
  for _, cached in pairs(self.GroupCache or {}) do
    ReleaseGroup(cached and cached.Group or cached)
  end
  ReleaseGroup(self.CurrentGroup)
  local released, remaining = {}, {}
  for _, registration in pairs(self.RegistrationCache or {}) do
    if registration and registration.Handle and not released[registration.Handle] then
      if UnregisterRegistration(registration) then
        released[registration.Handle] = true
      else
        remaining[#remaining + 1] = registration
      end
    end
  end
  if self.CurrentRegistration and self.CurrentRegistration.Handle and not released[self.CurrentRegistration.Handle] then
    if UnregisterRegistration(self.CurrentRegistration) then
      released[self.CurrentRegistration.Handle] = true
    else
      remaining[#remaining + 1] = self.CurrentRegistration
    end
  end
  self.RegistrationCache = {}
  for index, registration in ipairs(remaining) do
    self.RegistrationCache["__cleanup_" .. tostring(index)] = registration
  end
  self.GroupCache = remainingGroups
  self.SearchCacheOrder = {}
  self.TabCacheOrder = {}
  self.Projections = {}
  if false ~= releasedGroups[self.CurrentGroup] then
    self.CurrentGroup = nil
  end
  if 0 == #remaining then
    self.Registrations = {}
    self.CardHandle, self.ListHandle, self.CurrentRegistration = nil, nil, nil
    if self.Registry and type(self.Registry.RetryParserCleanup) == "function" and false == self.Registry:RetryParserCleanup() then
      return false
    end
    return groupsReleased
  end
  self.Registrations = remaining
  self.CardHandle, self.ListHandle = nil, nil
  self.CurrentRegistration = remaining[1]
  return false
end

local function CachedRegistration(self, cacheKey, mode, sharedLayout)
  local registration = cacheKey and self.RegistrationCache[cacheKey] or nil
  local entry = registration and registration.Entry or nil
  local resources = entry and entry.ParserResources or nil
  if not (nil ~= registration and nil ~= entry and entry.Registry == self.Registry and Support.IsWidgetValid(entry.ContentBox)) or type(resources) ~= "table" or "table" ~= type(resources.Widgets) or "table" ~= type(resources.Handlers) or entry.IsPrepared == true or not sharedLayout and nil ~= entry.MountedMode and entry.MountedMode ~= mode or type(self.Registry.IsCurrent) == "function" and not self.Registry:IsCurrent(entry.ownerId, entry.gmId, entry.generation) then
    return nil
  end
  return registration
end

local function IsCached(self, registration)
  for _, candidate in pairs(self.RegistrationCache or {}) do
    if candidate == registration then
      return true
    end
  end
  return false
end

local function CacheKeyOf(category, tab, searching, query, page, mode)
  local modeKey = "shared" == mode and "shared" or "compact" == mode and "compact" or "maximized"
  if searching then
    return "search:" .. modeKey .. ":" .. tostring(query or "") .. ":page=" .. tostring(page or 1)
  end
  if nil == category or nil == tab then
    return nil
  end
  return "tab:" .. modeKey .. ":" .. tostring(category.Key) .. "/" .. tostring(tab.Key)
end

local function TouchSearchCache(self, key)
  if type(key) ~= "string" or key:sub(1, 7) ~= "search:" then
    return
  end
  self.SearchCacheOrder = self.SearchCacheOrder or {}
  for index = #self.SearchCacheOrder, 1, -1 do
    if self.SearchCacheOrder[index] == key then
      table.remove(self.SearchCacheOrder, index)
    end
  end
  self.SearchCacheOrder[#self.SearchCacheOrder + 1] = key
end

local function IsCachedGroup(self, group)
  for _, cached in pairs(self.GroupCache or {}) do
    if (cached and cached.Group or cached) == group then
      return true
    end
  end
  return false
end

local function GroupContainsRegistration(group, registration)
  local entry = registration and registration.Entry
  if nil == group or nil == entry then
    return false
  end
  for _, child in ipairs(group.Entries or {}) do
    if child == entry then
      return true
    end
  end
  return false
end

local function CachedGroup(self, cacheKey, mode)
  local cached = cacheKey and self.GroupCache[cacheKey] or nil
  local group = cached and cached.Group or cached
  if not (nil ~= group and group.IsGroup == true and nil ~= group.ContentBox and Support.IsWidgetValid(group.ContentBox)) or type(group.ParserResources) ~= "table" or "table" ~= type(group.ParserResources.Widgets) or "table" ~= type(group.ParserResources.Handlers) or "table" ~= type(group.Entries) or cached and nil ~= cached.Mode and cached.Mode ~= mode and cached.Mode ~= "shared" then
    return nil
  end
  if nil ~= group.Registry and group.Registry ~= self.Registry then
    return nil
  end
  if true == group.IsMounted and nil == group.MountedHost then
    return nil
  end
  return group
end

local function ReadCommandStateRevision(self)
  local state = self and self.State
  if nil ~= state and type(state.GetCommandStateRevision) == "function" then
    return state:GetCommandStateRevision()
  end
  return nil
end

local function UncoveredCommands(commands, declarations)
  if type(declarations) ~= "table" or 0 == #declarations then
    return commands or {}
  end
  local covered = {}
  for _, declaration in ipairs(declarations) do
    local context = declaration and declaration.Context
    for _, item in ipairs(context and context.ProjectedItems or {}) do
      local key = item and (item.Key or item.ProfileKey or item.Id)
      if nil ~= key then
        covered[tostring(key)] = true
      end
    end
  end
  local result = {}
  for _, command in ipairs(commands or {}) do
    local key = command and (command.Key or command.ProfileKey or command.Id)
    if nil == key or not covered[tostring(key)] then
      result[#result + 1] = command
    end
  end
  return result
end

function PreviewHost:NeedsStateRefresh()
  local revision = ReadCommandStateRevision(self)
  if nil == revision then
    return true
  end
  local current = self.CurrentGroup or self.CurrentRegistration
  local applied = current and current.QAGMStateRevision or self.AppliedStateRevision
  return applied ~= revision
end

function PreviewHost:MarkStateRefreshed(revision)
  revision = revision or ReadCommandStateRevision(self)
  if nil == revision then
    return false
  end
  self.AppliedStateRevision = revision
  local current = self.CurrentGroup or self.CurrentRegistration
  if nil ~= current then
    current.QAGMStateRevision = revision
  end
  return true
end

local function TouchTabCache(self, key)
  if type(key) ~= "string" or key:sub(1, 4) ~= "tab:" then
    return
  end
  self.TabCacheOrder = self.TabCacheOrder or {}
  for index = #self.TabCacheOrder, 1, -1 do
    if self.TabCacheOrder[index] == key then
      table.remove(self.TabCacheOrder, index)
    end
  end
  self.TabCacheOrder[#self.TabCacheOrder + 1] = key
end

local function TrimSearchCache(self)
  local order = self.SearchCacheOrder or {}
  local limit = tonumber(self.SearchCacheLimit) or 4
  while limit < #order do
    local key = order[1]
    local removable = true
    local cachedGroup = self.GroupCache[key]
    local group = cachedGroup and (cachedGroup.Group or cachedGroup) or nil
    if nil ~= group and group ~= self.CurrentGroup then
      if ReleaseParserEntry(self.Registry, group) then
        self.GroupCache[key] = nil
      else
        removable = false
      end
    end
    local registration = self.RegistrationCache[key]
    if nil ~= registration and registration ~= self.CurrentRegistration and not GroupContainsRegistration(self.CurrentGroup, registration) then
      if UnregisterRegistration(registration) then
        self.RegistrationCache[key] = nil
      else
        removable = false
      end
    end
    if not removable then
      break
    end
    table.remove(order, 1)
  end
end

local function ReleaseCachedExcept(self, keep, keepGroup)
  local retained = {}
  for key, registration in pairs(self.RegistrationCache or {}) do
    if registration == keep or GroupContainsRegistration(keepGroup, registration) then
      retained[key] = registration
    elseif registration and registration.Handle and not UnregisterRegistration(registration) then
      retained[key] = registration
    end
  end
  self.RegistrationCache = retained
  local retainedGroups = {}
  for key, cached in pairs(self.GroupCache or {}) do
    local group = cached and cached.Group or cached
    if group == keepGroup then
      retainedGroups[key] = cached
    elseif group and not ReleaseParserEntry(self.Registry, group) then
      retainedGroups[key] = cached
    end
  end
  self.GroupCache = retainedGroups
  self.SearchCacheOrder = {}
  self.TabCacheOrder = {}
  for key in pairs(retained) do
    TouchSearchCache(self, key)
    TouchTabCache(self, key)
  end
  for key in pairs(retainedGroups) do
    TouchSearchCache(self, key)
    TouchTabCache(self, key)
  end
end

local function RefreshEventRouter(self, registration, generation)
  if type(self.EventRouter) ~= "function" then
    return
  end
  local entry = registration and registration.Entry or nil
  local registrationOptions = registration and registration.Options
  local context = entry and entry.context or nil
  if nil == context and type(registrationOptions) == "table" then
    context = registrationOptions.Context
  end
  if nil == context then
    return
  end
  local router, state = self.EventRouter, self.State
  local searchRevision = state and "function" == type(state.GetSearchRevision) and state:GetSearchRevision() or nil
  
  local function eventRouter(...)
    if not self:IsCurrent(generation) or nil ~= searchRevision and state:GetSearchRevision() ~= searchRevision then
      return {
        Accepted = false,
        Code = "ExpiredSession",
        Message = "\233\161\181\233\157\162\228\186\139\228\187\182\229\183\178\229\164\177\230\149\136"
      }
    end
    return router(...)
  end
  
  context.EventRouter = eventRouter
  if type(registrationOptions) == "table" and "table" == type(registrationOptions.Context) then
    registrationOptions.Context.EventRouter = eventRouter
  end
end

local function TrimTabCache(self)
  local order = self.TabCacheOrder or {}
  local limit = tonumber(self.TabCacheLimit) or 8
  while limit < #order do
    local key = order[1]
    local removable = true
    local registration = self.RegistrationCache[key]
    local group = not self.GroupCache[key] or self.GroupCache[key].Group or self.GroupCache[key]
    if nil ~= registration and registration ~= self.CurrentRegistration and not GroupContainsRegistration(self.CurrentGroup, registration) then
      if UnregisterRegistration(registration) then
        self.RegistrationCache[key] = nil
      else
        removable = false
      end
    end
    if nil ~= group and group ~= self.CurrentGroup then
      if ReleaseParserEntry(self.Registry, group) then
        self.GroupCache[key] = nil
      else
        removable = false
      end
    end
    if not removable then
      break
    end
    table.remove(order, 1)
  end
end

local function RemoveRegistrationAliases(self, registration)
  if nil == registration then
    return
  end
  for key, candidate in pairs(self.RegistrationCache or {}) do
    if candidate == registration then
      self.RegistrationCache[key] = nil
    end
  end
end

local function TryReuseCommandPool(self, commands, options, mode, mountHost)
  if options.InvalidateCache == true or true ~= self.Mounted or self.MountedMode ~= mode or self.ContentHost ~= mountHost or self.CurrentGroup ~= nil and true == self.CurrentGroup.IsGroup or #(options.Declarations or {}) > 0 or type(MacroBuilder.RebindTab) ~= "function" then
    return nil
  end
  local registration = self.CurrentRegistration
  local entry = registration and registration.Entry
  if nil == registration or nil == entry or true == entry.IsGroup or true ~= entry.IsMounted or true == entry.IsPrepared or entry.Registry ~= self.Registry or not Support.IsWidgetValid(entry.ContentBox) then
    return nil
  end
  if 0 == #(commands or {}) then
    return nil
  end
  RemoveRegistrationAliases(self, registration)
  local definition = {
    State = self.State,
    Mode = mode,
    Style = options.Style or self.MacroStyle,
    SearchQuery = options.SearchQuery,
    SearchPage = options.SearchPage,
    SearchPageCount = options.SearchPageCount,
    CardWidth = options.CardWidth,
    PageHeight = options.PageHeight
  }
  local projection, failure = MacroBuilder.RebindTab(registration, commands, definition)
  if nil == projection then
    return nil, failure
  end
  local generation = self.Generation
  self.CardPoolRevision = (self.CardPoolRevision or 0) + 1
  self.LastBuildRebound = true
  RefreshEventRouter(self, registration, generation)
  self.LastBuildCached, self.LastBuildNoop = true, false
  self.CurrentRegistration, self.Registrations = registration, {registration}
  self.CurrentGroup, self.CurrentDeclarations = entry, options.Declarations or {}
  self.CardHandle, self.ListHandle = registration.Handle, registration.Handle
  self.Projections = {
    ["preview-card"] = projection,
    ["scroll-list"] = projection
  }
  self.CurrentCommands = commands
  self.CurrentCategoryKey, self.CurrentTabKey = options.CategoryKey, options.TabKey
  self.CurrentCategoryName, self.CurrentTabName = options.CategoryName, options.TabName
  self.CurrentSearchQuery, self.CurrentSearchPage = options.SearchQuery, options.SearchPage
  self.CurrentSearchPageCount, self.CurrentSearchResultCount = options.SearchPageCount, options.SearchResultCount
  self.ProjectionOptions = {
    Mode = mode,
    CardWidth = options.CardWidth,
    PageHeight = options.PageHeight,
    Cached = true
  }
  return self.Projections, generation
end

function PreviewHost:BeginRefresh()
  self.Generation = self.Generation + 1
  return self.Generation
end

function PreviewHost:Build(options)
  if self.Destroyed then
    return nil, "preview host has been destroyed"
  end
  if self.Registry == nil then
    return nil, "QAGM Registry is unavailable"
  end
  options = options or {}
  local previousSourceSnapshot = self.SourceSnapshot
  local snapshot, failure
  if options.Snapshot then
    if options.Snapshot == self.Catalog or options.Snapshot == self.SourceSnapshot and nil ~= self.Catalog then
      snapshot = self.Catalog
    else
      snapshot = Copy(options.Snapshot)
      self.SourceSnapshot = options.Snapshot
    end
  elseif options.Catalog then
    self.SourceSnapshot = options.Catalog
    snapshot, failure = self.Adapter.NormalizeCatalog(options.Catalog)
  else
    self.SourceSnapshot = nil
    snapshot, failure = self.Adapter.Load(self.QAGMSystem)
  end
  if nil == snapshot then
    self.SourceSnapshot = previousSourceSnapshot
    return nil, failure
  end
  local catalogChanged = snapshot ~= self.Catalog or self.DeclarationsDirty == true
  local previousBuild
  if catalogChanged then
    previousBuild = {
      Catalog = self.Catalog,
      SourceSnapshot = previousSourceSnapshot,
      Options = self.CurrentOptions,
      CategoryKey = self.CurrentCategoryKey,
      TabKey = self.CurrentTabKey,
      Mode = self.MountedMode,
      ContentHost = self.ContentHost
    }
  end
  self.Building = true
  if catalogChanged and (self.Mounted or nil ~= self.Catalog or nil ~= next(self.RegistrationCache or {})) then
    if self.Mounted and not self:DetachProjection() then
      self.Building = false
      self.SourceSnapshot, self.DeclarationsDirty = previousSourceSnapshot, true
      return nil, "failed to detach previous QAGM projection"
    end
    if false == self:DestroyRegistrations() then
      self.Building = false
      self.SourceSnapshot, self.DeclarationsDirty = previousSourceSnapshot, true
      return nil, "failed to release previous QAGM registrations"
    end
  end
  if catalogChanged and type(self.Adapter.MergeRegistry) == "function" then
    self.Adapter.MergeRegistry(snapshot, self.Registry, {
      ExcludeOwnerIds = {
        [self.OwnerId] = true,
        qagm = true
      }
    })
  end
  local state = self.State
  local saved = state and "function" == type(state.GetNavigationState) and state:GetNavigationState() or {}
  local categoryKey = options.CategoryKey or state and state:GetNavigation() or saved.categoryKey or self.CurrentCategoryKey
  local tabKey = options.TabKey or state and state:GetTab() or saved.tabKey or self.CurrentTabKey
  local category, tab, commands = self.Adapter.GetCommands(snapshot, categoryKey, tabKey)
  local searchQuery = state and "function" == type(state.GetSearchQuery) and state:GetSearchQuery() or ""
  local searching = "" ~= searchQuery
  local searchPage, searchPageCount, searchResultCount, searchResultsSnapshot
  if searching then
    if state and state.Catalog == snapshot and "function" == type(state.GetSearchPageCommands) then
      commands, searchPage, searchPageCount, searchResultCount = state:GetSearchPageCommands()
      searchResultsSnapshot = state.SearchResults
    else
      local results = Search.Find(snapshot, searchQuery)
      searchResultsSnapshot = results
      local pageSize = state and "function" == type(state.GetSearchPageSize) and state:GetSearchPageSize() or 8
      pageSize = math.max(1, math.floor(tonumber(pageSize) or 8))
      searchResultCount = #results
      searchPageCount = math.max(1, math.ceil(searchResultCount / pageSize))
      searchPage = state and "function" == type(state.GetSearchPage) and state:GetSearchPage() or 1
      searchPage = math.min(math.max(1, math.floor(tonumber(searchPage) or 1)), searchPageCount)
      local first = (searchPage - 1) * pageSize + 1
      local last = math.min(first + pageSize - 1, searchResultCount)
      commands = {}
      for index = first, last do
        commands[#commands + 1] = results[index]
      end
    end
  end
  local sharedLayout = true
  local cacheMode = "shared"
  options.CacheMode, options.SharedLayout = cacheMode, sharedLayout
  local cacheKey = CacheKeyOf(category, tab, searching, searchQuery, searchPage, cacheMode)
  options.CacheKey = cacheKey
  local projection, generation, cleanupFailed = self:BuildCommands(commands, {
    CategoryKey = searching and Search.CategoryKey or category and category.Key,
    CategoryName = searching and "\229\133\168\229\177\128\230\144\156\231\180\162" or category and category.DisplayName,
    TabKey = searching and Search.TabKey or tab and tab.Key,
    TabName = searching and Search.Title(searchResultCount or #commands) or tab and tab.DisplayName,
    Mode = options.Mode,
    SearchQuery = searching and searchQuery or nil,
    SearchPage = searching and searchPage or nil,
    SearchPageCount = searching and searchPageCount or nil,
    SearchResultCount = searching and searchResultCount or nil,
    Declarations = not searching and tab and tab.Declarations or nil,
    CardWidth = options.CardWidth,
    PageHeight = options.PageHeight,
    Style = options.MacroStyle,
    ContentHost = options.ContentHost,
    CacheKey = cacheKey,
    CacheMode = cacheMode,
    SharedLayout = sharedLayout,
    InvalidateCache = catalogChanged
  })
  if nil == projection then
    self.Building = false
    if cleanupFailed then
      self.SourceSnapshot, self.DeclarationsDirty = previousSourceSnapshot, true
    elseif nil ~= previousBuild and not options._QAGMRestoring then
      RestoreBuildState(self, previousBuild)
    end
    return nil, generation
  end
  if nil ~= projection then
    local savedOptions = Shallow(options)
    savedOptions._QAGMRestoring = nil
    self.CurrentOptions, self.Catalog = savedOptions, snapshot
    self.DeclarationsDirty = false
    if state and "function" == type(state.SetCatalog) then
      if catalogChanged or state.Catalog ~= snapshot then
        state:SetCatalog(snapshot, {
          Force = catalogChanged,
          SearchQuery = searchQuery,
          SearchResults = searchResultsSnapshot,
          SearchPage = searchPage
        })
      end
      if not searching then
        local navigationOptions = {PreserveSearch = false}
        if category and state:GetNavigation() ~= category.Key then
          state:SetNavigation(category.Key, navigationOptions)
        end
        if tab and state:GetTab() ~= tab.Key then
          state:SetTab(tab.Key, navigationOptions)
        end
      end
    end
  end
  self.Building = false
  return projection, generation
end

function PreviewHost:_Mount(registration, declarations, projection, mode, host, generation, options)
  if nil == host then
    return false, "QAGM content host is unavailable"
  end
  local details = {
    Generation = generation,
    OwnerId = self.OwnerId,
    Registration = registration,
    Entry = registration and registration.Entry,
    Declarations = declarations,
    ProjectionOptions = options,
    CachedGroup = options and options.CachedGroup
  }
  if type(self.ParserHost) == "function" then
    local ok, result, detail, mounted = pcall(self.ParserHost, host, projection, mode, details)
    if not ok or false == result or type(result) == "table" and false == result.Accepted then
      return false, type(result) == "table" and result.Message or detail or tostring(result)
    end
    if nil == mounted and self.Registry and self.Registry.ActiveMounts then
      local active = self.Registry.ActiveMounts[host]
      if active and active.IsGroup == true then
        mounted = active
      end
    end
    return true, detail, mounted
  end
  local panelData = Shallow(self.PanelBaseData)
  panelData.QAGMProjection = options
  local result
  if options and options.CachedGroup and "function" == type(self.Registry.MountCachedGroup) then
    result = self.Registry:MountCachedGroup(options.CachedGroup, panelData, host, options)
  elseif options and options.Cached and registration then
    result = self.Registry:MountCachedEntry(registration.Entry, panelData, host, options)
  elseif #(declarations or {}) > 0 then
    local all = {}
    if registration then
      all[#all + 1] = registration
    end
    for _, declaration in ipairs(declarations) do
      all[#all + 1] = declaration
    end
    result = self.Registry:MountDeclarations(all, panelData, host, options)
  elseif registration then
    result = self.Registry:MountEntry(registration.Entry, panelData, host, options)
  else
    return false, "QAGM selected tab has no declarations"
  end
  return result.Accepted == true, result.Message, result.Mount
end

function PreviewHost:BuildCommands(commands, options)
  if self.Destroyed then
    return nil, "preview host has been destroyed"
  end
  options = options or {}
  commands = commands or {}
  local registrationCommands = UncoveredCommands(commands, options.Declarations)
  local mode = options.Mode == "compact" and "compact" or "maximized"
  local mountHost = options.ContentHost or self.ContentHost
  if options.InvalidateCache ~= true and options.CacheKey ~= nil and true == self.Mounted and self.MountedMode == mode and self.ContentHost == mountHost and self.CurrentOptions and self.CurrentOptions.CacheKey == options.CacheKey then
    self.LastBuildCached, self.LastBuildNoop = true, true
    return self.Projections, self.Generation
  end
  local cacheMode = options.CacheMode or mode
  local cachedGroup = not options.InvalidateCache and CachedGroup(self, options.CacheKey, cacheMode) or nil
  local cached = not options.InvalidateCache and CachedRegistration(self, options.CacheKey, mode, true == options.SharedLayout) or nil
  if nil == cached and nil == cachedGroup then
    local pooledProjection, pooledGeneration = TryReuseCommandPool(self, commands, options, mode, mountHost)
    if nil ~= pooledProjection then
      return pooledProjection, pooledGeneration
    end
  end
  self.LastBuildRebound = false
  self.LastBuildNoop = false
  local generation = self.Generation + 1
  local registration, failure
  self.LastBuildCached = nil ~= cached or nil ~= cachedGroup
  if nil ~= cached then
    registration = cached
    TouchSearchCache(self, options.CacheKey)
    TouchTabCache(self, options.CacheKey)
  elseif nil == cachedGroup and (#registrationCommands > 0 or 0 == #(options.Declarations or {})) then
    local context = {InternalProjection = true, DeferPublish = true}
    if type(self.EventRouter) == "function" then
      local router = self.EventRouter
      local state = self.State
      local searchRevision = state and "function" == type(state.GetSearchRevision) and state:GetSearchRevision() or nil
      
      function context.EventRouter(...)
        if not self:IsCurrent(generation) or nil ~= searchRevision and state:GetSearchRevision() ~= searchRevision then
          return {
            Accepted = false,
            Code = "ExpiredSession",
            Message = "\233\161\181\233\157\162\228\186\139\228\187\182\229\183\178\229\164\177\230\149\136"
          }
        end
        return router(...)
      end
    end
    local buildMode = true == options.SharedLayout and "maximized" or mode
    registration, failure = MacroBuilder.Build(self.Registry, self.OwnerId, buildMode, registrationCommands, self.State, {
      Context = context,
      Yield = options.Yield,
      GmKey = "qagm/tab/" .. tostring(options.CategoryKey or "default") .. "/" .. tostring(options.TabKey or "default") .. (options.SearchQuery and "/search/" .. tostring(options.SearchQuery) .. "/page/" .. tostring(options.SearchPage or 1) or "") .. "/" .. mode,
      CategoryKey = options.CategoryKey,
      CategoryName = options.CategoryName,
      TabKey = options.TabKey,
      TabName = options.TabName,
      Style = options.Style or self.MacroStyle,
      CardWidth = options.CardWidth,
      PageHeight = options.PageHeight,
      SearchQuery = options.SearchQuery,
      SearchPage = options.SearchPage,
      SearchPageCount = options.SearchPageCount
    })
    if nil == registration then
      return nil, failure
    end
  end
  local projection = registration and registration.Projection or {}
  local rollbackMount = not self.CurrentGroup and self.CurrentRegistration and self.CurrentRegistration.Entry
  local previousHost = rollbackMount and rollbackMount.MountedHost or self.ContentHost
  local previousMode = self.MountedMode
  local projectionOptions = {
    Mode = mode,
    CacheMode = cacheMode,
    SharedLayout = true == options.SharedLayout,
    RetainCache = options.CacheKey ~= nil,
    LayoutMode = true == options.SharedLayout and "maximized" or mode,
    CardWidth = options.CardWidth,
    PageHeight = options.PageHeight,
    Cached = nil ~= cached,
    CachedGroup = cachedGroup,
    PreservePrevious = options.CacheKey ~= nil or IsCached(self, self.CurrentRegistration)
  }
  local mounted, mountError, mountedObject = self:_Mount(registration, options.Declarations, projection, mode, mountHost, generation, projectionOptions)
  if not mounted then
    if (nil ~= cached or nil ~= cachedGroup) and options.InvalidateCache ~= true then
      local retryOptions = Shallow(options)
      retryOptions.InvalidateCache = true
      return self:BuildCommands(commands, retryOptions)
    end
    if registration and nil == cached and not UnregisterRegistration(registration) then
      RetainRegistration(self, registration)
    end
    return nil, mountError
  end
  if registration and registration.Entry.IsPrepared then
    local published = self.Registry:PublishCandidate(registration.Entry)
    if true ~= published.Accepted then
      self.Mounted, self.MountedMode = false, nil
      if self.Registry and "function" == type(self.Registry.UnmountHost) then
        local ok, result = pcall(self.Registry.UnmountHost, self.Registry, mountHost)
        if not CleanupAccepted(ok, result) then
          self.DeclarationsDirty = true
          if nil == cached then
            RetainRegistration(self, registration)
          end
          return nil, "failed to detach rejected QAGM candidate", true
        end
      end
      local rollbackMethod = rollbackMount and true == rollbackMount.IsGroup and "MountCachedGroup" or "MountCachedEntry"
      if nil ~= rollbackMount and rollbackMount ~= (mountedObject or registration.Entry) and self.Registry and "function" == type(self.Registry[rollbackMethod]) then
        local rollback = self.Registry[rollbackMethod](self.Registry, rollbackMount, rollbackMount.MountedPanelBaseData, previousHost or mountHost, {Mode = previousMode})
        if MountAccepted(rollback) then
          self.Mounted, self.MountedMode = true, previousMode
        end
        if not MountAccepted(rollback) and _SP.Logger and "function" == type(_SP.Logger.LogError) then
          _SP.Logger.LogError("[QAGM] candidate rollback failed: %s", tostring(rollback and rollback.Message or rollback))
        end
      end
      if nil == cached and not UnregisterRegistration(registration) then
        RetainRegistration(self, registration)
      end
      return nil, published.Message
    end
  end
  if nil ~= cached then
    RefreshEventRouter(self, registration, generation)
  end
  if nil ~= cachedGroup then
    for _, entry in ipairs(cachedGroup.Entries or {}) do
      RefreshEventRouter(self, {Entry = entry}, generation)
    end
  end
  if nil ~= registration and options.CacheKey ~= nil and not self.LastBuildRebound then
    self.RegistrationCache[options.CacheKey] = registration
    TouchSearchCache(self, options.CacheKey)
    TouchTabCache(self, options.CacheKey)
  end
  local currentGroup = mountedObject or cachedGroup
  if nil ~= currentGroup and options.CacheKey ~= nil then
    self.GroupCache[options.CacheKey] = {Group = currentGroup, Mode = cacheMode}
    TouchTabCache(self, options.CacheKey)
  end
  self.ContentHost = mountHost
  local previous = self.Registrations
  local previousGroup = self.CurrentGroup
  self.Registrations = registration and {registration} or {}
  self.CurrentRegistration, self.CurrentDeclarations = registration, options.Declarations or {}
  self.CurrentGroup = currentGroup
  if nil == cachedGroup and nil == cached or self.LastBuildRebound then
    self:MarkStateRefreshed()
  end
  self.CardHandle, self.ListHandle = registration and registration.Handle, registration and registration.Handle
  self.Projections = {
    ["preview-card"] = projection,
    ["scroll-list"] = projection
  }
  self.CurrentCommands = commands
  self.CurrentCategoryKey, self.CurrentTabKey = options.CategoryKey, options.TabKey
  self.CurrentCategoryName, self.CurrentTabName = options.CategoryName, options.TabName
  self.CurrentSearchQuery = options.SearchQuery
  self.CurrentSearchPage = options.SearchPage
  self.CurrentSearchPageCount = options.SearchPageCount
  self.CurrentSearchResultCount = options.SearchResultCount
  self.Generation, self.Active, self.Mounted, self.MountedMode = generation, true, true, mode
  self.ProjectionOptions = projectionOptions
  if nil ~= previous[1] and not IsCached(self, previous[1]) and not ReleaseRegistrations(previous) then
    for _, registration in ipairs(previous) do
      RetainRegistration(self, registration)
    end
  end
  if nil ~= previousGroup and previousGroup ~= currentGroup and not IsCachedGroup(self, previousGroup) and self.Registry and "function" == type(self.Registry.ReleaseParserEntry) and not ReleaseParserEntry(self.Registry, previousGroup) then
    self.GroupCache["__cleanup_group_" .. tostring(previousGroup)] = {Group = previousGroup}
  end
  if options.InvalidateCache then
    ReleaseCachedExcept(self, registration, currentGroup)
  end
  TrimSearchCache(self)
  TrimTabCache(self)
  return self.Projections, generation
end

function PreviewHost:BuildScenario(scenario)
  return self:Build(scenario)
end

function PreviewHost:Refresh()
  return self:Build(self.CurrentOptions)
end

function PreviewHost:MountProjection(mode, contentHost, projectionOptions)
  if not self.Active then
    return false, "preview is inactive"
  end
  local host = contentHost or self.ContentHost
  local requested = "compact" == mode and "compact" or "maximized"
  if requested == self.MountedMode and host == self.ContentHost then
    return true, self.Projections["compact" == requested and "scroll-list" or "preview-card"]
  end
  local options = Shallow(self.CurrentOptions)
  options.Snapshot = self.Catalog
  options.CategoryKey, options.TabKey = self.CurrentCategoryKey, self.CurrentTabKey
  options.Mode = requested
  if projectionOptions then
    options.CardWidth = projectionOptions.CardWidth or options.CardWidth
    options.PageHeight = projectionOptions.PageHeight or options.PageHeight
  end
  options.ContentHost = host
  local projection, failure = self:Build(options)
  if nil == projection then
    return false, failure
  end
  self.ContentHost = host
  return true, projection
end

function PreviewHost:Minimize(contentHost)
  local ok, result = self:MountProjection("compact", contentHost)
  if ok then
    self.Window:Minimize()
  end
  return ok, result
end

function PreviewHost:Restore(contentHost)
  local ok, result = self:MountProjection("maximized", contentHost)
  if ok then
    self.Window:Restore()
  end
  return ok, result
end

function PreviewHost:Scroll(delta)
  if not self.Active then
    return false
  end
  return self.Window:ScrollBy(delta)
end

function PreviewHost:Close()
  if self.Destroyed then
    return true
  end
  self.Active, self.Generation = false, self.Generation + 1
  self.Window:EndInteraction(false)
  if not self:DetachProjection() then
    return false
  end
  return self:DestroyRegistrations()
end

function PreviewHost:Destroy()
  if self.Destroyed then
    return true
  end
  if self:Close() == false then
    return false
  end
  if self.RegistryListener then
    self.Registry:RemoveChangeListener(self.RegistryListener)
  end
  self.RegistryListener, self.Destroyed = nil, true
  return true
end

function PreviewHost:GetSnapshot()
  return {
    Destroyed = self.Destroyed,
    Active = self.Active,
    Generation = self.Generation,
    OwnerId = self.OwnerId,
    CategoryKey = self.CurrentCategoryKey,
    TabKey = self.CurrentTabKey,
    HasCardHandle = self.CardHandle ~= nil,
    HasListHandle = nil ~= self.ListHandle,
    ProjectionCardCount = #(self.Projections["preview-card"] or {}),
    ProjectionListCount = #(self.Projections["scroll-list"] or {}),
    Window = self.Window:GetSnapshot()
  }
end

return PreviewHost
