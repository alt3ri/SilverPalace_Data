local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local ParameterSource = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileSource")
local Minimap = require("Module/CommonSubModule/SubModule_QAGM/QAGMMinimapState")
local Search = require("Module/CommonSubModule/SubModule_QAGM/QAGMCommandSearch")
local State = {}
State.__index = State
local ViewSerial = 0

local function Copy(value)
  return Support.FrameworkCopyValue(value)
end

local function ShallowCopy(value)
  local result = {}
  for key, child in pairs(type(value) == "table" and value or {}) do
    result[key] = child
  end
  return result
end

local function Result(accepted, code, message)
  return Support.Result(accepted, code, message)
end

local function Call(owner, method, ...)
  if nil == owner or type(owner[method]) ~= "function" then
    return nil, "Unavailable"
  end
  local ok, value, extra = pcall(owner[method], owner, ...)
  if not ok then
    return nil, tostring(value)
  end
  return value, extra
end

local function CommandKey(command)
  return command and (command.Key or command.ProfileKey or command.Id) or nil
end

local function ReadField(value, upper, lower)
  if type(value) ~= "table" then
    return nil
  end
  if nil ~= value[upper] then
    return value[upper]
  end
  return value[lower]
end

local function MakeSessionId(self)
  self.SessionSerial = (self.SessionSerial or 0) + 1
  return tostring(self.Generation) .. ":" .. tostring(self.SessionSerial)
end

function State.New(options)
  options = type(options) == "table" and options or {}
  ViewSerial = ViewSerial + 1
  local self = setmetatable({
    UIOwnerToken = "QAGMView:" .. tostring(ViewSerial),
    Operator = options.Operator,
    ProfileSystem = options.ProfileSystem,
    QAGMSystem = options.QAGMSystem,
    OnChanged = type(options.OnChanged) == "function" and options.OnChanged or nil,
    OnResult = "function" == type(options.OnResult) and options.OnResult or nil,
    ContextProvider = "function" == type(options.ContextProvider) and options.ContextProvider or nil,
    Catalog = nil,
    Navigation = nil,
    Tab = nil,
    SearchQuery = "",
    SearchPage = 1,
    SearchPageSize = tonumber(options.SearchPageSize) or 8,
    SearchRevision = 0,
    CommandStateRevision = 0,
    SearchResultQuery = nil,
    SearchResultCatalog = nil,
    SearchResults = nil,
    Session = nil,
    Generation = 0,
    SessionSerial = 0,
    Closed = false,
    Diagnostics = {},
    LastResult = nil,
    InlineValues = {},
    CommandKeysByGmId = {},
    TipPresenter = "function" == type(options.ShowTip) and options.ShowTip or nil
  }, State)
  self.ActionServices = {
    Position = Minimap.CreateActionService(self)
  }
  if self.ProfileSystem == nil then
    self.ProfileSystem = Call(self.Operator, "GetProfileSystem")
  end
  self.QAGMSystem = not self.QAGMSystem and _SP and _SP.QAGMSystem
  if self.Operator and "function" == type(self.Operator.AddStateListener) then
    self.Operator:AddStateListener(self, self.OnServiceChanged)
    self.Operator:AddResultListener(self, self.OnServiceResult)
  end
  return self
end

function State:OnServiceChanged(change)
  if self.Closed then
    return
  end
  if change.Kind == "profile" then
    self:SetCatalog(self.Catalog, {Force = true})
  elseif change.Kind == "trigger" then
    if change.ProfileId ~= nil and change.ProfileId ~= Call(self.ProfileSystem, "GetActiveProfileId") then
      return
    end
    self:_Emit(change)
  elseif nil ~= change.GmId then
    local keys = self.CommandKeysByGmId and self.CommandKeysByGmId[change.GmId]
    if type(keys) == "table" then
      for _, key in ipairs(keys) do
        self:_Emit({
          Kind = "command",
          CommandKey = key,
          Result = change.Result
        })
      end
    else
      for key, command in pairs(self.Catalog and self.Catalog.CommandByKey or {}) do
        if Call(self.ProfileSystem, "GetCommandGmId", command) == change.GmId then
          self:_Emit({
            Kind = "command",
            CommandKey = key,
            Result = change.Result
          })
        end
      end
    end
  else
    self:_Emit(change)
  end
end

function State:OnServiceResult(result, source)
  if self.Closed or result.UIOwnerToken ~= nil and (result.UIOwnerToken ~= self.UIOwnerToken or result.StateGeneration ~= self.Generation) then
    return
  end
  self.LastResult = result
  if not self.Closed and nil ~= self.OnResult then
    self.OnResult(result, source)
  end
end

function State:ShowTip(text, duration, tone)
  if self.Closed or type(self.TipPresenter) ~= "function" then
    return false
  end
  return self.TipPresenter(text, duration, tone, self.UIOwnerToken, self.Generation) == true
end

function State:_Emit(change)
  if self.Closed then
    return
  end
  local kind = type(change) == "table" and change.Kind or nil
  if "command" == kind or "trigger" == kind or "profile" == kind then
    self.CommandStateRevision = (self.CommandStateRevision or 0) + 1
  end
  if self.OnChanged ~= nil then
    local ok, errorMessage = pcall(self.OnChanged, change)
    if not ok then
      self.Diagnostics[#self.Diagnostics + 1] = tostring(errorMessage)
    end
  end
end

function State:GetCommandStateRevision()
  return self.CommandStateRevision or 0
end

function State:_Report(result, source)
  result = type(result) == "table" and result or Result(false, "InvocationError", tostring(result))
  if self.Closed or result.UIOwnerToken ~= nil and (result.UIOwnerToken ~= self.UIOwnerToken or result.StateGeneration ~= self.Generation) then
    return result
  end
  result.UIOwnerToken, result.StateGeneration = self.UIOwnerToken, self.Generation
  result.Source = source or result.Source or "QAGM"
  if result.Accepted == true and nil == result.Status then
    result.Status = true == result.Completed and "completed" or "submitted"
  elseif nil == result.Status then
    result.Status = result.Code == "Pending" and "pending" or "failed"
    if result.Code == "PermissionDenied" or result.Code == "Forbidden" or result.Code == "Unauthorized" then
      result.Status = "rejected"
    end
  end
  self.LastResult = result
  if self.Operator and type(self.Operator.ReportResult) == "function" then
    self.Operator:ReportResult(result, result.Source)
    return result
  end
  if nil ~= self.OnResult and not self.Closed then
    local ok, errorMessage = pcall(self.OnResult, result, result.Source)
    if not ok then
      self.Diagnostics[#self.Diagnostics + 1] = tostring(errorMessage)
    end
  end
  return result
end

function State:Open()
  self.Closed = false
  return true
end

function State:Close()
  if self.Closed then
    return
  end
  local persisted = self:_FlushPendingNavigation()
  if nil == persisted or persisted.Accepted ~= true then
    self:_Report(persisted, "navigation_flush")
  end
  self.Closed = true
  self.SearchQuery = ""
  self.SearchPage = 1
  self.SearchRevision = self.SearchRevision + 1
  self:_InvalidateRequests()
  self.InlineValues = {}
end

function State:_InvalidateRequests()
  Call(self.Operator, "CancelUIRequests", self.UIOwnerToken)
  self.Generation = self.Generation + 1
  self.Session = nil
  self.InlineValues = {}
end

function State:Destroy()
  self:Close()
  if self.Operator and type(self.Operator.RemoveStateListener) == "function" then
    self.Operator:RemoveStateListener(self)
    self.Operator:RemoveResultListener(self)
  end
  self.Catalog = nil
  self.CommandKeysByGmId = nil
  self.Operator = nil
  self.ProfileSystem = nil
  self.QAGMSystem = nil
  self.OnChanged = nil
  self.OnResult = nil
  self.ContextProvider = nil
  self.TipPresenter = nil
end

function State:SetCatalog(catalog, options)
  if self.Catalog == catalog and (not options or not options.Force) then
    local category = self:_FindCategory(self.Navigation)
    return category, category and self:_FindTab(category, self.Tab) or nil
  end
  for key, command in pairs(self.Catalog and self.Catalog.CommandByKey or {}) do
    if not (catalog and catalog.CommandByKey) or not catalog.CommandByKey[key] then
      Call(self.Operator, "RemoveCommandDeclaration", command)
    end
  end
  self.Catalog = catalog
  self.CommandKeysByGmId = {}
  for key, command in pairs(catalog and catalog.CommandByKey or {}) do
    local gmId = Call(self.ProfileSystem, "GetCommandGmId", command)
    if nil ~= gmId then
      local keys = self.CommandKeysByGmId[gmId]
      if nil == keys then
        keys = {}
        self.CommandKeysByGmId[gmId] = keys
      end
      keys[#keys + 1] = key
    end
  end
  self.SearchPage = 1
  self.SearchResultQuery, self.SearchResultCatalog, self.SearchResults = nil, nil, nil
  if options and options.SearchQuery == self.SearchQuery and type(options.SearchResults) == "table" then
    self.SearchResultQuery, self.SearchResultCatalog = options.SearchQuery, self.Catalog
    self.SearchResults = options.SearchResults
    local requested = math.floor(tonumber(options.SearchPage) or 1)
    local pageCount = math.max(1, math.ceil(#options.SearchResults / self:GetSearchPageSize()))
    self.SearchPage = math.min(math.max(requested, 1), pageCount)
  end
  self:_InvalidateRequests()
  local state = self:GetNavigationState()
  self.Navigation = state.categoryKey
  self.Tab = state.tabKey
  local category = self:_FindCategory(self.Navigation)
  if nil == category then
    category = catalog and catalog.Categories and catalog.Categories[1] or nil
    self.Navigation = category and category.Key or nil
  end
  local tab = category and self:_FindTab(category, self.Tab) or nil
  if nil == tab then
    tab = category and category.Tabs and category.Tabs[1] or nil
  end
  self.Tab = tab and tab.Key or nil
  if self.Navigation ~= state.categoryKey or self.Tab ~= state.tabKey then
    local persisted = self:_PersistNavigation(true)
    if persisted and persisted.Accepted ~= true then
      self:_Report(persisted, "navigation")
    end
  end
  for _, command in pairs(catalog and catalog.CommandByKey or {}) do
    if command.Continuous or command.continuous then
      local restored = Call(self.Operator, "RestoreContinuous", command, {
        source = "CatalogRestore",
        CommandKey = command.Key
      })
      if restored and restored.Accepted ~= true then
        self:_Report(restored, "continuous_restore")
      end
    end
  end
  self:_Emit({
    Kind = "catalog",
    Generation = self.Generation
  })
  return category, tab
end

function State:_FindCategory(key)
  local catalog = self.Catalog
  return catalog and catalog.CategoryByKey and catalog.CategoryByKey[key] or nil
end

function State:_FindTab(category, key)
  return category and category.TabByKey and category.TabByKey[key] or nil
end

function State:GetNavigationState()
  local profiles = self.ProfileSystem or self.Operator
  local state = profiles and Call(profiles, "GetNavigationState") or nil
  if type(state) == "table" and (state.categoryKey ~= nil or nil ~= state.tabKey or nil ~= state.CategoryKey or nil ~= state.TabKey) then
    return state
  end
  return {
    categoryKey = self.Navigation,
    tabKey = self.Tab
  }
end

function State:_PersistNavigation(save)
  local owner = self.ProfileSystem or self.Operator
  if nil == owner or type(owner.SetNavigationState) ~= "function" or nil == Call(owner, "GetActiveProfileId") then
    return {
      Accepted = true,
      Code = "SessionOnly",
      Persisted = false,
      Message = "\229\175\188\232\136\170\231\138\182\230\128\129\229\183\178\229\156\168\229\189\147\229\137\141\228\188\154\232\175\157\230\155\180\230\150\176"
    }
  end
  return owner:SetNavigationState({
    categoryKey = self.Navigation,
    tabKey = self.Tab
  }, false ~= save)
end

function State:_FlushPendingNavigation()
  local owner = self.ProfileSystem or self.Operator
  if nil == owner or type(owner.FlushPendingNavigation) ~= "function" then
    return {
      Accepted = true,
      Code = "SessionOnly",
      Persisted = false,
      Message = "\229\175\188\232\136\170\231\138\182\230\128\129\229\183\178\229\156\168\229\189\147\229\137\141\228\188\154\232\175\157\230\155\180\230\150\176"
    }
  end
  return owner:FlushPendingNavigation()
end

function State:SetNavigation(key, options)
  local category = self:_FindCategory(key)
  if nil == category then
    return Result(false, "NotFound", "QAGM\228\184\128\231\186\167\229\136\134\231\177\187\228\184\141\229\173\152\229\156\168")
  end
  local previousNavigation, previousTab = self.Navigation, self.Tab
  self.Navigation = category.Key
  local tab = category.Tabs and category.Tabs[1] or nil
  self.Tab = tab and tab.Key or nil
  local result = self:_PersistNavigation(false)
  if nil == result or result.Accepted ~= true then
    self.Navigation, self.Tab = previousNavigation, previousTab
    return self:_Report(result, "navigation")
  end
  if (not options or not options.PreserveSearch) and self:IsSearching() then
    self.SearchQuery = ""
    self.SearchPage = 1
    self.SearchRevision = self.SearchRevision + 1
  end
  self:_InvalidateRequests()
  self:_Emit({
    Kind = "navigation",
    Key = self.Navigation,
    TabKey = self.Tab
  })
  return result
end

function State:SetTab(key, options)
  local category = self:_FindCategory(self.Navigation)
  local tab = self:_FindTab(category, key)
  if nil == tab then
    return Result(false, "NotFound", "QAGM\229\173\144\229\136\134\231\177\187\228\184\141\229\173\152\229\156\168")
  end
  local previous = self.Tab
  self.Tab = tab.Key
  local result = self:_PersistNavigation(false)
  if nil == result or result.Accepted ~= true then
    self.Tab = previous
    return self:_Report(result, "tab")
  end
  if (not options or not options.PreserveSearch) and self:IsSearching() then
    self.SearchQuery = ""
    self.SearchPage = 1
    self.SearchRevision = self.SearchRevision + 1
  end
  self:_InvalidateRequests()
  self:_Emit({
    Kind = "tab",
    Key = self.Tab,
    CategoryKey = self.Navigation
  })
  return result
end

function State:GetNavigation()
  return self.Navigation
end

function State:GetTab()
  return self.Tab
end

State.SelectNavigation = State.SetNavigation
State.SelectTab = State.SetTab

function State:GetSearchQuery()
  return self.SearchQuery or ""
end

function State:GetSearchRevision()
  return self.SearchRevision
end

function State:IsSearching()
  return self:GetSearchQuery() ~= ""
end

function State:GetSearchPageSize()
  return math.max(1, math.floor(tonumber(self.SearchPageSize) or 8))
end

function State:GetSearchPage()
  return math.max(1, math.floor(tonumber(self.SearchPage) or 1))
end

function State:_GetSearchResults()
  local query, catalog = self:GetSearchQuery(), self.Catalog
  if "" == query then
    return {}
  end
  if self.SearchResultQuery == query and self.SearchResultCatalog == catalog and self.SearchResults ~= nil then
    return self.SearchResults
  end
  local results = Search.Find(catalog, query)
  self.SearchResultQuery, self.SearchResultCatalog, self.SearchResults = query, catalog, results
  return results
end

function State:GetSearchPageCommands()
  local results = self:_GetSearchResults()
  local pageSize = self:GetSearchPageSize()
  local pageCount = math.max(1, math.ceil(#results / pageSize))
  local page = math.min(self:GetSearchPage(), pageCount)
  local first = (page - 1) * pageSize + 1
  local last = math.min(first + pageSize - 1, #results)
  local commands = {}
  for index = first, last do
    commands[#commands + 1] = results[index]
  end
  return commands, page, pageCount, #results
end

function State:GetSearchState(deferResults)
  local query = self:GetSearchQuery()
  local active = "" ~= query
  local count, page, pageCount = 0, self:GetSearchPage(), 1
  if active and not deferResults then
    local _, currentPage, currentPageCount, total = self:GetSearchPageCommands()
    page, pageCount, count = currentPage, currentPageCount, total
  end
  return {
    Query = query,
    Active = active,
    Count = active and count or 0,
    Page = active and page or 1,
    PageCount = active and pageCount or 1,
    ResultsDeferred = active and true == deferResults
  }
end

function State:SetSearchQuery(value, options)
  if self.Closed then
    return Result(false, "ExpiredSession", "QAGM view is closed")
  end
  local query = Search.NormalizeQuery(value)
  local changed = query ~= self:GetSearchQuery()
  if changed then
    self.SearchQuery = query
    self.SearchPage = 1
    self.SearchResultQuery, self.SearchResultCatalog, self.SearchResults = nil, nil, nil
    if options and options.SearchQuery == self.SearchQuery and type(options.SearchResults) == "table" then
      self.SearchResultQuery, self.SearchResultCatalog = options.SearchQuery, self.Catalog
      self.SearchResults = options.SearchResults
      local requested = math.floor(tonumber(options.SearchPage) or 1)
      local pageCount = math.max(1, math.ceil(#options.SearchResults / self:GetSearchPageSize()))
      self.SearchPage = math.min(math.max(requested, 1), pageCount)
    end
    self.SearchRevision = self.SearchRevision + 1
    self:_InvalidateRequests()
    self:_Emit({
      Kind = "search",
      Query = query,
      Generation = self.Generation
    })
  end
  local state = self:GetSearchState(type(options) == "table" and options.DeferResults == true)
  return {
    Accepted = true,
    Code = "SearchUpdated",
    Changed = changed,
    Query = state.Query,
    Count = state.Count
  }
end

function State:SetSearchPage(value)
  if self.Closed then
    return Result(false, "ExpiredSession", "QAGM view is closed")
  end
  if not self:IsSearching() then
    return Result(false, "Inactive", "\229\189\147\229\137\141\230\156\170\232\191\155\232\161\140\230\144\156\231\180\162")
  end
  local requested = math.floor(tonumber(value) or 1)
  local _, page, pageCount = self:GetSearchPageCommands()
  requested = math.min(math.max(requested, 1), pageCount)
  if requested == page then
    return {
      Accepted = true,
      Code = "SearchPageUnchanged",
      Changed = false,
      Page = page,
      PageCount = pageCount
    }
  end
  self.SearchPage = requested
  self.SearchRevision = self.SearchRevision + 1
  self:_InvalidateRequests()
  self:_Emit({
    Kind = "search",
    Query = self.SearchQuery,
    Page = requested,
    PageCount = pageCount,
    Generation = self.Generation
  })
  return {
    Accepted = true,
    Code = "SearchPageUpdated",
    Changed = true,
    Page = requested,
    PageCount = pageCount
  }
end

function State:GetVisibleCommands()
  if self:IsSearching() then
    return self:_GetSearchResults()
  end
  local category = self:_FindCategory(self.Navigation)
  local tab = self:_FindTab(category, self.Tab)
  return tab and tab.Commands or {}
end

function State:GetMinimapPositions(commandOrKey)
  return Minimap.GetPositions(self, commandOrKey)
end

function State:GetSelectedMinimapPosition(commandOrKey)
  return Minimap.GetSelected(self, commandOrKey)
end

function State:SelectMinimapPosition(commandOrKey, direction)
  return Minimap.Select(self, commandOrKey, direction)
end

function State:BeginNewMinimapPosition(commandOrKey)
  local command = self:_ResolveCommand(commandOrKey)
  if self.Closed or nil == command or command.Minimap ~= true then
    return Result(false, "ExpiredSession", "\228\189\141\231\189\174\229\145\189\228\187\164\229\183\178\229\164\177\230\149\136")
  end
  return Minimap.Begin(self, command, true)
end

function State:CaptureMinimapPosition(sessionId, coordinate)
  return Minimap.Capture(self, sessionId, coordinate)
end

function State:SavePositionSession(sessionId)
  return Minimap.Save(self, sessionId)
end

function State:_ResolveCommand(commandOrKey)
  local key = type(commandOrKey) == "table" and CommandKey(commandOrKey) or commandOrKey
  if self.Catalog ~= nil then
    return self.Catalog.CommandByKey and self.Catalog.CommandByKey[key] or nil
  end
  local profile = self.ProfileSystem or self.Operator
  local command = profile and Call(profile, "FindCommand", key) or nil
  if nil ~= command then
    return command
  end
  local system = self.QAGMSystem
  local detail = system and Call(system, "GetCommand", key) or nil
  return type(detail) == "table" and detail.Success == true and detail.Command or nil
end

function State:GetContinuousChecked(gmId, command)
  local operator = self.Operator
  local profile = self.ProfileSystem or operator
  local service = operator and Call(operator, "GetExecutionService") or nil
  local profileId = profile and Call(profile, "GetActiveProfileId") or nil
  if nil ~= service and type(service.GetTask) == "function" then
    local task = service:GetTask(profileId, gmId)
    return nil ~= task and task.state == "Running"
  end
  return false
end

function State:GetCheckedOrDefault(commandKey, fallback)
  local command = self:_ResolveCommand(commandKey)
  local trigger = command and (command.Trigger or command.trigger) or nil
  if type(trigger) ~= "table" then
    local continuous = command and (command.Continuous or command.continuous)
    if type(continuous) ~= "table" then
      return true == fallback
    end
    local gmId = Call(self.ProfileSystem, "GetCommandGmId", command)
    return self:GetContinuousChecked(gmId, command)
  end
  local profiles = self.ProfileSystem
  if nil ~= profiles and type(profiles.GetTriggerChecked) == "function" then
    return true == profiles:GetTriggerChecked(commandKey, true == fallback)
  end
  return true == trigger.defaultChecked
end

function State:SetTrigger(commandKey, checked)
  local profiles = self.ProfileSystem
  if nil == profiles or type(profiles.SetTriggerChecked) ~= "function" then
    return Result(false, "Unavailable", "\232\167\166\229\143\145\231\138\182\230\128\129\228\191\157\229\173\152\228\184\141\229\143\175\231\148\168")
  end
  local result = profiles:SetTriggerChecked(commandKey, true == checked, true)
  if result and true == result.Accepted then
    self:_Emit({
      Kind = "command",
      CommandKey = commandKey,
      Checked = true == checked
    })
  end
  return result
end

local function ReadOnly(value, seen)
  if type(value) ~= "table" then
    return value
  end
  seen = seen or {}
  if seen[value] then
    return seen[value]
  end
  local proxy, data, nested = {}, {}, {}
  seen[value] = proxy
  for key, child in pairs(value) do
    data[key] = child
  end
  
  local function Resolve(key)
    local child = data[key]
    if type(child) ~= "table" then
      return child
    end
    if nil == nested[key] then
      nested[key] = ReadOnly(child, seen)
    end
    return nested[key]
  end
  
  return setmetatable(proxy, {
    __index = function(_, key)
      return Resolve(key)
    end,
    __newindex = function()
      error("QAGM condition context is read-only")
    end,
    __pairs = function()
      return function(_, key)
        local nextKey = next(data, key)
        if nil == nextKey then
          return nil
        end
        return nextKey, Resolve(nextKey)
      end, nil, nil
    end,
    __len = function()
      return #data
    end,
    __metatable = false
  })
end

function State:_ActionContext(command, effectiveValues)
  effectiveValues = effectiveValues or Call(self.Operator, "GetEffectiveValues", command) or {}
  local context = {
    CommandKey = CommandKey(command),
    ProfileId = Call(self.ProfileSystem, "GetActiveProfileId"),
    Profile = Call(self.ProfileSystem, "GetActiveProfile"),
    Parameters = effectiveValues,
    Services = self.ActionServices
  }
  if self.ContextProvider ~= nil then
    local ok, provided = pcall(self.ContextProvider, command)
    if not ok then
      return nil, tostring(provided)
    end
    for key, value in pairs(type(provided) == "table" and provided or {}) do
      context[key] = value
    end
  end
  return ReadOnly(context)
end

local function EvaluateVisible(button, context)
  local visible = ReadField(button, "Visible", "visible")
  if type(visible) == "function" then
    local ok, value = pcall(visible, context)
    if not ok then
      return false, tostring(value)
    end
    return true == value, nil
  end
  return false ~= visible, nil
end

function State:GetCommandButtons(command, includeHidden, effectiveValues, options)
  options = type(options) == "table" and options or {}
  local lightweight = options.Lightweight == true
  local operator = self.Operator
  local buttons = operator and Call(operator, "GetCommandButtons", command, lightweight and {Lightweight = true} or nil) or nil
  buttons = type(buttons) == "table" and buttons or command and command.Buttons or {}
  local projected = {}
  local context, contextError
  if not lightweight then
    context, contextError = self:_ActionContext(command, effectiveValues)
  end
  for slot = 1, 3 do
    local button = buttons[slot]
    if type(button) == "table" then
      local visible, errorMessage
      if lightweight then
        local declaredVisible = ReadField(button, "Visible", "visible")
        visible = type(declaredVisible) == "function" or false ~= declaredVisible
      else
        visible, errorMessage = EvaluateVisible(button, context)
        if contextError then
          visible, errorMessage = false, contextError
        end
      end
      local item = Copy(button)
      item.DeclaredSlot = button.DeclaredSlot or slot
      item.Visible = visible or nil ~= errorMessage
      item.visible = item.Visible
      local enabled = ReadField(button, "Enabled", "enabled")
      if not lightweight and type(enabled) == "function" then
        local ok, value = pcall(enabled, context)
        if not ok then
          errorMessage = tostring(value)
        end
        enabled = ok and true == value
      end
      item.Enabled = item.Visible and nil == errorMessage and false ~= enabled
      if not lightweight then
        local operator = self.Operator
        local actionState = operator and Call(operator, "GetCommandActionState", command, button.Action, context) or nil
        if type(actionState) == "table" then
          if actionState.Visible ~= nil then
            item.Visible = item.Visible and true == actionState.Visible
          end
          if nil ~= actionState.Enabled then
            item.Enabled = item.Enabled and true == actionState.Enabled
          end
          if nil ~= actionState.Diagnostic then
            errorMessage = tostring(actionState.Diagnostic)
          end
        end
      end
      if nil ~= errorMessage then
        item.Diagnostic = errorMessage
        local diagnostic = "CommandKey=" .. tostring(CommandKey(command)) .. " ActionPath=" .. tostring(item.ActionPath) .. ": " .. errorMessage
        if self.Diagnostics[#self.Diagnostics] ~= diagnostic then
          self.Diagnostics[#self.Diagnostics + 1] = diagnostic
        end
      end
      if item.Visible or includeHidden then
        projected[#projected + 1] = item
      end
    end
  end
  return projected
end

function State:ApplySearchItemState(command)
  local item = ShallowCopy(command)
  if type(item) ~= "table" then
    return item
  end
  item._qagmLightweight = true
  item.DeclaredButtons = self:GetCommandButtons(command, true, nil, {Lightweight = true})
  item.Buttons = {}
  for _, action in ipairs(item.DeclaredButtons) do
    if action.Visible then
      item.Buttons[#item.Buttons + 1] = action
    end
  end
  local continuousField = item.Continuous ~= nil and "Continuous" or "continuous"
  local continuous = item[continuousField]
  if type(continuous) == "table" then
    continuous = ShallowCopy(continuous)
    item[continuousField] = continuous
    local gmId = self.ProfileSystem and Call(self.ProfileSystem, "GetCommandGmId", command)
    continuous.defaultChecked = self:GetContinuousChecked(gmId, command)
  end
  local triggerField = nil ~= item.Trigger and "Trigger" or "trigger"
  local trigger = item[triggerField]
  if type(trigger) == "table" then
    trigger = ShallowCopy(trigger)
    item[triggerField] = trigger
    trigger.defaultChecked = self:GetCheckedOrDefault(command.Key, false)
  end
  return item
end

function State:GetTriggerState(commandKey)
  local system = Call(self.Operator, "GetTriggerSystem")
  return Copy(Call(system, "GetCommandState", commandKey))
end

function State:ApplyItemState(command)
  local item = ShallowCopy(command)
  if type(item) ~= "table" then
    return item
  end
  local effectiveValues = Call(self.Operator, "GetEffectiveValues", command) or {}
  item.InlineValues = Copy(effectiveValues)
  for name, value in pairs(self.InlineValues[CommandKey(command)] or {}) do
    item.InlineValues[name] = value
  end
  item.DeclaredButtons = self:GetCommandButtons(command, true, effectiveValues)
  item.Buttons = {}
  for _, action in ipairs(item.DeclaredButtons) do
    if action.Visible then
      item.Buttons[#item.Buttons + 1] = action
    end
  end
  local continuousField = item.Continuous ~= nil and "Continuous" or "continuous"
  local continuous = item[continuousField]
  if type(continuous) == "table" then
    continuous = Copy(continuous)
    item[continuousField] = continuous
    local gmId = self.ProfileSystem and Call(self.ProfileSystem, "GetCommandGmId", command)
    continuous.defaultChecked = self:GetContinuousChecked(gmId, command)
  end
  local triggerField = nil ~= item.Trigger and "Trigger" or "trigger"
  local trigger = item[triggerField]
  if type(trigger) == "table" then
    trigger = Copy(trigger)
    item[triggerField] = trigger
    trigger.defaultChecked = self:GetCheckedOrDefault(command.Key, false)
    item.TriggerState = self:GetTriggerState(command.Key)
  end
  if command.Minimap == true then
    Minimap.ApplyItem(self, command, item)
  end
  return item
end

function State:BeginParameters(commandOrKey)
  if self.Closed then
    return Result(false, "ExpiredSession", "QAGM view is closed")
  end
  local command = self:_ResolveCommand(commandOrKey)
  if nil == command then
    return Result(false, "NotFound", "QAGM\229\145\189\228\187\164\228\184\141\229\173\152\229\156\168")
  end
  if command.Minimap == true then
    return Minimap.Begin(self, command, false)
  end
  local specs = command.ParameterSpecs or {}
  local operator = self.Operator
  local draft = operator and Call(operator, "GetEffectiveValues", command) or {}
  self.Session = {
    Id = MakeSessionId(self),
    Generation = self.Generation,
    CommandKey = CommandKey(command),
    ProfileId = self.ProfileSystem and Call(self.ProfileSystem, "GetActiveProfileId") or nil,
    Command = command,
    Specs = Copy(specs),
    Draft = Copy(draft or {}),
    Errors = {},
    EditorRevision = 0
  }
  local specByName = {}
  for index = 1, #specs do
    local spec = specs[index]
    if type(spec) == "table" and nil ~= spec.Name then
      specByName[spec.Name] = spec
    end
  end
  setmetatable(self.Session, {
    __index = {SpecByName = specByName}
  })
  local session = self.Session
  local snapshot = Copy(session)
  self:_Emit({
    Kind = "parameters",
    CommandKey = session.CommandKey,
    Session = snapshot
  })
  if self.Session ~= session then
    return {
      Accepted = true,
      Code = "ParameterSession",
      Session = Copy(self.Session)
    }
  end
  return {
    Accepted = true,
    Code = "ParameterSession",
    Session = snapshot
  }
end

function State:GetParameterSession()
  return self.Session and Copy(self.Session) or nil
end

function State:IsParameterSessionCurrent(sessionId)
  return not self.Closed and self.Session ~= nil and self.Session.Id == sessionId
end

function State:GetCommandPresets(command)
  return Call(self.Operator, "GetCommandPresets", command) or {}
end

function State:GetSelectedCommandPreset(command)
  return Call(self.Operator, "GetSelectedCommandPreset", command)
end

function State:SelectCommandPreset(commandKey, presetId)
  local command = self:_ResolveCommand(commandKey)
  if self.Closed or nil == command then
    return Result(false, "ExpiredSession", "\229\145\189\228\187\164\229\183\178\229\164\177\230\149\136")
  end
  local result = Call(self.Operator, "SelectCommandPreset", command.Key, presetId)
  if result and result.Accepted then
    if self.Session and self.Session.CommandKey == command.Key then
      self:BeginParameters(command)
    end
    self:_Emit({
      Kind = "command",
      CommandKey = command.Key
    })
  end
  return self:_Report(result or Result(false, "Unavailable", "\229\143\130\230\149\176\233\162\132\232\174\190\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168"), "preset")
end

function State:SaveParameterSession(sessionId)
  local session, failure = self:_CheckSession(sessionId)
  if nil == session then
    return failure
  end
  if session.IsMinimap then
    return self:SavePositionSession(sessionId)
  end
  if session.Saving then
    return Result(false, "Pending", "\229\143\130\230\149\176\230\173\163\229\156\168\228\191\157\229\173\152")
  end
  local values, errors = ParameterSource.NormalizeParameterValues(session.Command, session.Draft)
  session.Errors = errors or {}
  if nil == values then
    self:_Emit({
      Kind = "parameters",
      CommandKey = session.CommandKey,
      Session = Copy(session)
    })
    return self:_Report({
      Accepted = false,
      Code = "InvalidParameter",
      Errors = errors,
      Message = select(2, next(errors))
    }, "parameters")
  end
  session.Saving = true
  local result = Call(self.Operator, "SaveParameters", session.CommandKey, values)
  session.Saving = nil
  if result and result.Accepted and self.Session == session then
    self.Session = nil
    self:_Emit({
      Kind = "parameters",
      CommandKey = session.CommandKey
    })
    self:_Emit({
      Kind = "command",
      CommandKey = session.CommandKey
    })
    result.Completed = true
  end
  return self:_Report(result or Result(false, "Unavailable", "\229\143\130\230\149\176\228\191\157\229\173\152\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168"), "save_parameters")
end

function State:_RequestContext(context)
  local result = Copy(context or {})
  result.UIOwnerToken, result.StateGeneration = self.UIOwnerToken, self.Generation
  result.Services = self.ActionServices
  
  function result.ShowTip(text, duration, tone)
    return self:ShowTip(text, duration, tone)
  end
  
  return result
end

function State:_CheckSession(sessionId)
  local session = self.Session
  if nil == session or session.Id ~= sessionId or session.Generation ~= self.Generation or self.Closed or session.ProfileId ~= Call(self.ProfileSystem, "GetActiveProfileId") or self:_ResolveCommand(session.CommandKey) ~= session.Command then
    return nil, Result(false, "ExpiredSession", "\229\143\130\230\149\176\228\188\154\232\175\157\229\183\178\229\164\177\230\149\136")
  end
  return session
end

function State:SetParameterDraft(sessionId, name, value)
  local session, errorResult = self:_CheckSession(sessionId)
  if nil == session then
    return errorResult
  end
  local spec = session.SpecByName and session.SpecByName[name]
  if nil == spec then
    for index = 1, #(session.Specs or {}) do
      local candidate = session.Specs[index]
      if type(candidate) == "table" and candidate.Name == name then
        spec = candidate
        break
      end
    end
  end
  if nil == spec then
    return Result(false, "InvalidParameter", "\230\156\170\231\159\165\229\143\130\230\149\176: " .. tostring(name))
  end
  if session.IsMinimap and "CoordinatesText" == name then
    session.CoordinatesText = tostring(value or "")
  else
    session.Draft[name] = value
  end
  if session.IsMinimap then
    Minimap.ValidateSession(session)
  else
    local _, errors = ParameterSource.NormalizeParameterValues(session.Command, session.Draft)
    session.Errors = errors or {}
  end
  local snapshot = Copy(session)
  self:_Emit({
    Kind = "parameters",
    CommandKey = session.CommandKey,
    Session = snapshot
  })
  if self.Session ~= session then
    return {
      Accepted = true,
      Code = "DraftUpdated",
      Session = Copy(self.Session)
    }
  end
  return {
    Accepted = true,
    Code = "DraftUpdated",
    Session = snapshot
  }
end

function State:ConfirmParameters(sessionId)
  local session, errorResult = self:_CheckSession(sessionId)
  if nil == session then
    return errorResult
  end
  if session.IsMinimap then
    return self:SavePositionSession(sessionId)
  end
  local values, errors = ParameterSource.NormalizeParameterValues(session.Command, session.Draft)
  session.Errors = errors or {}
  if nil == values then
    self:_Emit({
      Kind = "parameters",
      CommandKey = session.CommandKey,
      Session = Copy(session)
    })
    return self:_Report({
      Accepted = false,
      Code = "InvalidParameter",
      Errors = errors,
      Message = select(2, next(errors)),
      Session = Copy(session)
    }, "parameters")
  end
  local operator = self.Operator
  local originalSession = session
  self.Session = nil
  local result = operator and Call(operator, "ExecuteUIRequest", session.Command, nil, values, self:_RequestContext({
    Source = "ParameterSession"
  })) or nil
  if nil == result then
    if nil == self.Session then
      self.Session = originalSession
    end
    return self:_Report(Result(false, "Unavailable", "QAGM Operator\228\184\141\229\143\175\231\148\168"), "ParameterSession")
  end
  if result.Accepted == true and nil ~= operator and type(operator.SaveParameters) == "function" and self.Generation == session.Generation and session.ProfileId == Call(self.ProfileSystem, "GetActiveProfileId") and self:_ResolveCommand(session.CommandKey) == session.Command then
    local saved = operator:SaveParameters(session.Command.Key or session.Command.ProfileKey, values)
    if nil == saved or saved.Accepted ~= true then
      result.Save = saved
      result.PersistenceFailed = true
      result.Message = tostring(result.Message or "GM submitted") .. "; parameter save failed"
    end
  end
  local reported = self:_Report(result, "ParameterSession")
  self:_Emit({
    Kind = "command",
    CommandKey = CommandKey(session.Command),
    Result = reported
  })
  if nil == self.Session then
    self:_Emit({
      Kind = "parameters",
      CommandKey = session.CommandKey,
      Session = nil,
      Confirmed = true
    })
  end
  return reported
end

function State:CancelParameters(sessionId)
  local session, errorResult = self:_CheckSession(sessionId)
  if nil == session then
    return errorResult
  end
  self.Session = nil
  self:_Emit({
    Kind = "parameters",
    CommandKey = session.CommandKey,
    Session = nil,
    Cancelled = true
  })
  return Result(true, "Cancelled", "\229\143\130\230\149\176\232\141\137\231\168\191\229\183\178\229\143\150\230\182\136")
end

function State:_GetEventCommand(payload, context)
  local key = payload.CommandKey or payload.commandKey or payload.actionGmKey
  local contextKey = context.CommandKey or context.commandKey or CommandKey(context.Command)
  if nil ~= key and nil ~= contextKey and key ~= contextKey then
    return nil
  end
  return self:_ResolveCommand(key or contextKey)
end

function State:_FindAction(command, actionPath)
  local buttons = self:GetCommandButtons(command, true)
  local found
  for i = 1, #buttons do
    local button = buttons[i]
    if tostring(button.ActionPath) == tostring(actionPath) then
      if found then
        return nil
      end
      found = button
    end
  end
  return found
end

function State:DispatchEvent(event, payload, context)
  if self.Closed then
    return Result(false, "Unavailable", "QAGM view is closed")
  end
  payload = type(payload) == "table" and payload or {}
  context = type(context) == "table" and context or {}
  if type(event) == "table" then
    payload = Copy(payload)
    payload.ActionPath = payload.ActionPath or event.ActionPath
    payload.CommandKey = payload.CommandKey or event.CommandKey
    payload.StateGeneration = payload.StateGeneration or event.StateGeneration
    event = event.EventName or event.Event or event.Kind
  end
  local generation = payload.StateGeneration or context.StateGeneration
  if nil ~= generation and generation ~= self.Generation then
    return Result(false, "ExpiredSession", "\233\161\181\233\157\162\228\186\139\228\187\182\229\183\178\229\164\177\230\149\136")
  end
  if "search_page" == event then
    local direction = payload.ActionPath == "previous" and -1 or payload.ActionPath == "next" and 1 or nil
    if nil == direction then
      return Result(false, "InvalidPage", "\230\144\156\231\180\162\231\191\187\233\161\181\230\150\185\229\144\145\230\151\160\230\149\136")
    end
    return self:SetSearchPage(self:GetSearchPage() + direction)
  end
  local command = self:_GetEventCommand(payload, context)
  if nil == command then
    return self:_Report(Result(false, "NotFound", "QAGM\229\145\189\228\187\164\228\184\141\229\173\152\229\156\168"), event)
  end
  if "edit_parameters" == event then
    return self:BeginParameters(command)
  elseif "trigger_changed" == event then
    if "table" ~= type(command.Trigger or command.trigger) then
      return self:_Report(Result(false, "InvalidTrigger", "\229\145\189\228\187\164\230\156\170\229\163\176\230\152\142\232\135\170\229\174\154\228\185\137\232\167\166\229\143\145\230\157\161\228\187\182"), event)
    end
    local profile = self.ProfileSystem
    local result = profile and type(profile.SetTriggerChecked) == "function" and profile:SetTriggerChecked(command.Key, payload.Checked == true, true) or nil
    local reported = self:_Report(result or Result(false, "Unavailable", "\232\167\166\229\143\145\230\157\161\228\187\182\231\138\182\230\128\129\228\191\157\229\173\152\228\184\141\229\143\175\231\148\168"), event)
    self:_Emit({
      Kind = "command",
      CommandKey = command.Key,
      Result = reported
    })
    return reported
  elseif "continuous_changed" == event then
    local profile = self.ProfileSystem or self.Operator
    local gmId = profile and Call(profile, "GetCommandGmId", command) or nil
    local operator = self.Operator
    local result = operator and operator:SetContinuousChecked(gmId, payload.Checked == true, command.Continuous or command.continuous, context, false) or nil
    local reported = self:_Report(result or Result(false, "Unavailable", "\230\140\129\231\187\173\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168"), event)
    self:_Emit({
      Kind = "command",
      CommandKey = command.Key,
      Result = reported
    })
    return reported
  elseif "inline_parameter_changed" == event then
    local name = payload.ParameterName or payload.parameterName
    local value = payload.Values
    if nil == value then
      value = payload.Value
    end
    local spec
    for _, candidate in ipairs(command.ParameterSpecs or {}) do
      if candidate.Name == name then
        spec = candidate
        break
      end
    end
    if nil == spec then
      return self:_Report(Result(false, "InvalidParameter", "\230\156\170\231\159\165\228\184\139\230\139\137\229\143\130\230\149\176"), event)
    end
    local normalized, valid = ParameterSource.NormalizeValue(spec, value)
    if not valid then
      return self:_Report(Result(false, "InvalidParameter", "\228\184\139\230\139\137\233\128\137\233\161\185\230\151\160\230\149\136"), event)
    end
    self.InlineValues[CommandKey(command)] = self.InlineValues[CommandKey(command)] or {}
    self.InlineValues[CommandKey(command)][name] = normalized
    self:_Emit({
      Kind = "command",
      CommandKey = command.Key,
      InlineValues = Copy(self.InlineValues[CommandKey(command)])
    })
    return self:_Report(Result(true, "InlineParameterUpdated", "\228\184\139\230\139\137\229\143\130\230\149\176\229\183\178\230\155\180\230\150\176"), event)
  elseif "custom_action" == event then
    local requestGeneration, tipShown = self.Generation, false
    
    local function ReportAction(result)
      local reported = self:_Report(result, event)
      if command.Minimap == true and reported.Accepted == false and not tipShown and not self.Closed and self.Generation == requestGeneration and reported.UIOwnerToken == self.UIOwnerToken and reported.StateGeneration == requestGeneration and reported.Code ~= "ExpiredSession" and reported.Code ~= "Cancelled" then
        local message = reported.Message
        if type(message) ~= "string" or not message:gsub("%c", " "):find("%S") then
          message = "\230\147\141\228\189\156\230\156\170\230\137\167\232\161\140\239\188\140\232\175\183\231\168\141\229\144\142\233\135\141\232\175\149"
        end
        self:ShowTip(message, 2, "warning")
      end
      return reported
    end
    
    local action = self:_FindAction(command, payload.ActionPath)
    if nil == action or action.Visible == false or false == action.Enabled then
      return ReportAction(Result(false, "Unavailable", "Action\228\184\141\229\143\175\230\137\167\232\161\140"))
    end
    if "edit_parameters" == action.Action then
      return self:BeginParameters(command)
    end
    local values = payload.Values or action.Parameters
    local operator = self.Operator
    context = self:_RequestContext(context)
    if command.Minimap == true then
      function context.ShowTip(text, duration, tone)
        if self.Closed or self.Generation ~= requestGeneration then
          return false
        end
        local shown = self:ShowTip(text, duration, tone)
        tipShown = tipShown or shown
        return shown
      end
    end
    context.Source = event
    context.CommandKey = command.Key
    context.ActionPath = payload.ActionPath or action.ActionPath
    local result = operator and Call(operator, "ExecuteUIRequest", command, action, values, context) or nil
    return ReportAction(result or Result(false, "Unavailable", "QAGM Operator\228\184\141\229\143\175\231\148\168"))
  elseif "minimap_coordinate" == event then
    local result = self:CaptureMinimapPosition(payload.SessionId, payload.WorldPosition or payload.Position)
    return self:_Report(result, event)
  elseif "execute" == event then
    context = self:_RequestContext(context)
    context.Source = event
    local values = Copy(payload.Values or {})
    for name, value in pairs(self.InlineValues[CommandKey(command)] or {}) do
      values[name] = value
    end
    local result = Call(self.Operator, "ExecuteUIRequest", command, nil, values, context)
    return self:_Report(result or Result(false, "Unavailable", "QAGM Operator\228\184\141\229\143\175\231\148\168"), event)
  end
  return self:_Report(Result(false, "InvalidEvent", "\228\184\141\230\148\175\230\140\129\231\154\132QAGM\228\186\139\228\187\182: " .. tostring(event)), event)
end

return State
