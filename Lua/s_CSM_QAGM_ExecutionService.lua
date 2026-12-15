local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local QAGMExecutionService = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MIN_INTERVAL = 0.05
local Result = Support.Result
local GetField = Support.Read

function QAGMExecutionService:OnInitialize()
  self.IsActive = false
  local previousTasks = self.Tasks or {}
  local previousResults = self.LastResults or {}
  local retainedTasks = {}
  for key, task in pairs(previousTasks) do
    if not self:UnregisterTicker(task) then
      task.state = "Stopping"
      task.running = false
      retainedTasks[key] = task
    end
  end
  local previousTriggerTasks = self.TriggerTasks or {}
  self.Generation = (self.Generation or 0) + 1
  self.TriggerOrderDirty = false
  local triggerTickerStopped = true
  if self.TriggerTickerHandle ~= nil then
    triggerTickerStopped = self:UnregisterTriggerTicker()
  end
  self.Tasks = retainedTasks
  self.LastResults = nil ~= next(retainedTasks) and previousResults or {}
  self.TriggerTasks = triggerTickerStopped and {} or previousTriggerTasks
  self.TriggerOrder = {}
  self.TriggerTickRunning = false
  self.TriggerTickerCleanupPending = not triggerTickerStopped
  self.TriggerTickerGeneration = (self.TriggerTickerGeneration or 0) + 1
  self.IsActive = true
end

function QAGMExecutionService:OnUnInitialize()
  self.IsActive = false
  local triggerTickerStopped = self:StopAllTriggers()
  local keys = {}
  for key in pairs(self.Tasks or {}) do
    keys[#keys + 1] = key
  end
  local continuousStopped = true
  for i = 1, #keys do
    local result = self:StopContinuousByKey(keys[i], "service_destroyed", false)
    if nil == result or result.Accepted ~= true then
      continuousStopped = false
    end
  end
  self.IsActive = false
  if triggerTickerStopped and continuousStopped then
    self.Tasks = nil
    self.LastResults = nil
    self.TriggerTasks = nil
    self.TriggerOrder = nil
  else
    self.Tasks = self.Tasks or {}
    self.LastResults = self.LastResults or {}
    self.TriggerTasks = self.TriggerTasks or {}
    self.TriggerOrder = self.TriggerOrder or {}
  end
  return triggerTickerStopped
end

function QAGMExecutionService:AddDiagnostic(message, isError)
  local logMethod = isError and "LogError" or "LogWarn"
  if _SP.Logger ~= nil and type(_SP.Logger[logMethod]) == "function" then
    _SP.Logger[logMethod]("[QAGMExecutionService] " .. tostring(message))
  end
end

function QAGMExecutionService:MakeKey(profileId, gmId)
  return tostring(profileId or "") .. "::" .. tostring(gmId or "")
end

function QAGMExecutionService:GetProfileSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMProfileSystem") or nil
end

function QAGMExecutionService:PublishTaskState(task, result)
  local operator = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("QAGMOperator") or nil
  if nil ~= operator and operator.IsActive and type(operator.NotifyStateChanged) == "function" then
    operator:NotifyStateChanged({
      Kind = "continuous",
      GmId = task.gmId,
      ProfileId = task.profileId,
      State = task.state,
      Result = result
    })
    if nil ~= result and result.Accepted == false then
      operator:ReportResult(result, "continuous")
    end
  end
end

function QAGMExecutionService:SetPersistedChecked(task, checked)
  local profiles = self:GetProfileSystem()
  if nil ~= profiles and type(profiles.SetContinuousChecked) == "function" then
    local result = profiles:SetContinuousChecked(task.gmId, checked, true, task.profileId)
    if nil == result or result.Accepted ~= true then
      self:AddDiagnostic("\230\140\129\231\187\173\231\138\182\230\128\129\228\191\157\229\173\152\229\164\177\232\180\165 profileId=" .. tostring(task.profileId) .. " gmId=" .. tostring(task.gmId))
    end
    return result
  end
  return Result(false, "Unavailable", "QAGM ProfileSystem\228\184\141\229\143\175\231\148\168")
end

function QAGMExecutionService:ValidateDeclaration(declaration)
  if type(declaration) ~= "table" then
    return nil, Result(false, "InvalidDeclaration", "\230\140\129\231\187\173\230\137\167\232\161\140\229\163\176\230\152\142\229\191\133\233\161\187\230\152\175table")
  end
  local visible = GetField(declaration, "visible", "Visible")
  if nil ~= visible and type(visible) ~= "boolean" then
    return nil, Result(false, "InvalidDeclaration", "visible\229\191\133\233\161\187\230\152\175boolean")
  end
  local defaultChecked = GetField(declaration, "defaultChecked", "default_checked")
  if nil ~= defaultChecked and type(defaultChecked) ~= "boolean" then
    return nil, Result(false, "InvalidDeclaration", "defaultChecked\229\191\133\233\161\187\230\152\175boolean")
  end
  local interval = tonumber(GetField(declaration, "interval", "Interval"))
  if nil == interval or interval < MIN_INTERVAL then
    return nil, Result(false, "InvalidInterval", "\230\140\129\231\187\173\230\137\167\232\161\140interval\228\184\141\229\190\151\228\189\142\228\186\142" .. tostring(MIN_INTERVAL) .. "\231\167\146")
  end
  local onTick = GetField(declaration, "on_tick", "OnTick")
  local onStop = GetField(declaration, "on_stop", "OnStop")
  local onStateChanged = GetField(declaration, "on_state_changed", "OnStateChanged")
  if type(onTick) ~= "function" or type(onStop) ~= "function" or type(onStateChanged) ~= "function" then
    return nil, Result(false, "InvalidDeclaration", "\230\140\129\231\187\173\230\137\167\232\161\140\229\155\158\232\176\131\229\163\176\230\152\142\228\184\141\229\174\140\230\149\180")
  end
  local policy = string.lower(tostring(GetField(declaration, "errorPolicy", "error_policy") or "cancel"))
  if "cancel" ~= policy and "pause" ~= policy and "retry" ~= policy then
    return nil, Result(false, "InvalidDeclaration", "errorPolicy\229\191\133\233\161\187\228\184\186cancel/pause/retry")
  end
  local retryLimit = tonumber(GetField(declaration, "retryLimit", "retry_limit"))
  local retryBackoffMs = tonumber(GetField(declaration, "retryBackoffMs", "retry_backoff_ms") or 0)
  local retryTerminalState = string.lower(tostring(GetField(declaration, "retryTerminalState", "retry_terminal_state") or "cancel"))
  if "retry" == policy and (nil == retryLimit or retryLimit < 1 or 0 ~= retryLimit % 1 or retryBackoffMs < 0 or "cancel" ~= retryTerminalState and "pause" ~= retryTerminalState) then
    return nil, Result(false, "InvalidDeclaration", "retry\233\156\128\232\166\129\230\173\163\230\149\180\230\149\176retryLimit\227\128\129\233\157\158\232\180\159retryBackoffMs\229\146\140cancel/pause\231\187\136\230\128\129")
  end
  return {
    visible = false ~= visible,
    defaultChecked = true == defaultChecked,
    interval = interval,
    onTick = onTick,
    onStop = onStop,
    onStateChanged = onStateChanged,
    errorPolicy = policy,
    retryLimit = retryLimit or 0,
    retryBackoffMs = retryBackoffMs,
    retryTerminalState = retryTerminalState
  }, nil
end

function QAGMExecutionService:RegisterTicker(task)
  if _SP.LuaCoreTicker == nil or type(_SP.LuaCoreTicker.RegisterLuaCoreTick) ~= "function" then
    return false
  end
  local service = self
  
  local function callback(taskRef, deltaTime)
    if service.IsActive and nil ~= taskRef then
      service:OnContinuousTick(taskRef, deltaTime)
    end
  end
  
  task.tickerCallback = callback
  local ok, handle = pcall(function()
    local registered = _SP.LuaCoreTicker:RegisterLuaCoreTick(task, callback)
    return registered
  end)
  if not ok or nil == handle then
    task.tickerHandle = nil
    self:AddDiagnostic("\230\140\129\231\187\173\228\187\187\229\138\161Ticker\230\179\168\229\134\140\229\164\177\232\180\165 gmId=" .. tostring(task.gmId) .. ": " .. tostring(handle))
    return false
  end
  task.tickerHandle = handle
  return true
end

function QAGMExecutionService:UnregisterTicker(task)
  local handle = task.tickerHandle
  if nil == handle then
    task.tickerCallback = nil
    return true
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.UnRegisterLuaCoreTick) ~= "function" then
    self:AddDiagnostic("\230\140\129\231\187\173\228\187\187\229\138\161Ticker\230\179\168\233\148\128\230\142\165\229\143\163\228\184\141\229\143\175\231\148\168 gmId=" .. tostring(task.gmId))
    return false
  end
  local ok, errorMessage = pcall(function()
    local unregistered = ticker:UnRegisterLuaCoreTick(handle)
    return unregistered
  end)
  if not ok or false == errorMessage then
    self:AddDiagnostic("\230\140\129\231\187\173\228\187\187\229\138\161Ticker\230\179\168\233\148\128\229\164\177\232\180\165 gmId=" .. tostring(task.gmId) .. ": " .. tostring(errorMessage))
    return false
  end
  task.tickerHandle = nil
  task.tickerCallback = nil
  return true
end

function QAGMExecutionService:NotifyStateChanged(task, checked)
  local ok, err = xpcall(task.onStateChanged, debug.traceback, task.gmId, true == checked, task.context)
  if not ok then
    self:AddDiagnostic("on_state_changed\229\164\177\232\180\165 gmId=" .. tostring(task.gmId) .. ": " .. tostring(err), true)
  end
  return ok
end

function QAGMExecutionService:NotifyStopped(task, reason)
  if task.stopNotified then
    return
  end
  task.stopNotified = true
  local ok, err = xpcall(task.onStop, debug.traceback, task.gmId, reason or "cancel", task.context)
  if not ok then
    self:AddDiagnostic("on_stop\229\164\177\232\180\165 gmId=" .. tostring(task.gmId) .. ": " .. tostring(err), true)
  end
end

function QAGMExecutionService:StartContinuous(profileId, gmId, declaration, context, restored)
  if not self.IsActive then
    return Result(false, "Unavailable", "QAGM\230\137\167\232\161\140\230\156\141\229\138\161\230\156\170\230\191\128\230\180\187")
  end
  local numericGmId = tonumber(gmId)
  if type(profileId) ~= "string" or "" == profileId or nil == numericGmId or numericGmId <= 0 or 0 ~= numericGmId % 1 then
    return Result(false, "InvalidGmId", "\230\140\129\231\187\173\230\137\167\232\161\140profileId\230\136\150gmId\230\151\160\230\149\136")
  end
  local normalized, errorResult = self:ValidateDeclaration(declaration)
  if nil == normalized then
    return errorResult
  end
  if not normalized.visible then
    return Result(false, "Hidden", "\230\140\129\231\187\173\230\137\167\232\161\140\229\163\176\230\152\142\228\184\141\229\143\175\232\167\129")
  end
  local key = self:MakeKey(profileId, gmId)
  local existing = self.Tasks[key]
  if nil ~= existing and existing.state == "Running" then
    return {
      Accepted = true,
      Code = "AlreadyRunning",
      Task = existing
    }
  end
  if nil ~= existing then
    if not self:UnregisterTicker(existing) then
      return Result(false, "CleanupFailed", "\230\140\129\231\187\173\228\187\187\229\138\161Ticker\230\184\133\231\144\134\229\164\177\232\180\165\239\188\140\232\175\183\231\168\141\229\144\142\233\135\141\232\175\149")
    end
    self.Tasks[key] = nil
  end
  self.Generation = self.Generation + 1
  local task = {
    key = key,
    profileId = profileId,
    gmId = numericGmId,
    generation = self.Generation,
    interval = normalized.interval,
    elapsed = 0,
    onTick = normalized.onTick,
    onStop = normalized.onStop,
    onStateChanged = normalized.onStateChanged,
    context = context,
    errorPolicy = normalized.errorPolicy,
    retryLimit = normalized.retryLimit,
    retryBackoffMs = normalized.retryBackoffMs,
    retryTerminalState = normalized.retryTerminalState,
    retryCount = 0,
    running = false,
    state = "Starting",
    stopNotified = false,
    coalescedTicks = 0
  }
  self.Tasks[key] = task
  if not self:RegisterTicker(task) then
    self.Tasks[key] = existing
    return Result(false, "Unavailable", "LuaCoreTicker\228\184\141\229\143\175\231\148\168")
  end
  task.state = "Running"
  if true ~= restored then
    self:NotifyStateChanged(task, true)
  end
  return {
    Accepted = true,
    Code = nil ~= existing and "Resumed" or "Started",
    Task = task
  }
end

function QAGMExecutionService:PauseTask(task, reason)
  self:UnregisterTicker(task)
  task.state = "Paused"
  task.running = false
  self:NotifyStopped(task, reason or "tick_error_paused")
  self:PublishTaskState(task, self.LastResults[task.key])
end

function QAGMExecutionService:OnContinuousTick(task, deltaTime)
  if not self.IsActive or nil == task or nil == self.Tasks or self.Tasks[task.key] ~= task or task.state ~= "Running" then
    return
  end
  if task.running then
    task.coalescedTicks = task.coalescedTicks + 1
    self:AddDiagnostic("\232\183\179\232\191\135\233\135\141\229\133\165Tick gmId=" .. tostring(task.gmId))
    return
  end
  task.elapsed = task.elapsed + math.max(tonumber(deltaTime) or 0, 0)
  if task.elapsed < task.interval then
    return
  end
  task.elapsed = 0
  task.running = true
  local ok, result = xpcall(task.onTick, debug.traceback, task.gmId, task.context)
  task.running = false
  if not ok then
    self:AddDiagnostic("on_tick\229\164\177\232\180\165 gmId=" .. tostring(task.gmId) .. " retry=" .. tostring(task.retryCount + 1) .. ": " .. tostring(result), true)
  end
  if nil == self.Tasks or self.Tasks[task.key] ~= task then
    return
  end
  if ok and (type(result) ~= "table" or false ~= result.Accepted) then
    task.retryCount = 0
    self.LastResults[task.key] = result
    return
  end
  task.retryCount = task.retryCount + 1
  self.LastResults[task.key] = {
    Accepted = false,
    Code = "InvocationError",
    Message = type(result) == "table" and result.Message or tostring(result),
    RetryCount = task.retryCount
  }
  if ok then
    self:AddDiagnostic("on_tick\229\164\177\232\180\165 gmId=" .. tostring(task.gmId) .. " retry=" .. tostring(task.retryCount) .. ": " .. tostring(result))
  end
  if task.errorPolicy == "retry" and task.retryCount <= task.retryLimit then
    task.elapsed = -task.retryBackoffMs / 1000
    return
  end
  local terminal = task.errorPolicy == "retry" and task.retryTerminalState or task.errorPolicy
  if "pause" == terminal then
    self:PauseTask(task, "tick_error_paused")
    return
  end
  local saved = self:SetPersistedChecked(task, false)
  if nil == saved or true ~= saved.Accepted then
    self.LastResults[task.key].PersistenceFailed = true
    self.LastResults[task.key].Save = saved
  end
  self:NotifyStateChanged(task, false)
  self:StopContinuousByKey(task.key, "tick_error_cancelled", false)
end

function QAGMExecutionService:StopContinuous(profileId, gmId, reason)
  local numericGmId = tonumber(gmId)
  if type(profileId) ~= "string" or "" == profileId or nil == numericGmId or numericGmId <= 0 or 0 ~= numericGmId % 1 then
    return Result(false, "InvalidGmId", "\230\140\129\231\187\173\228\187\187\229\138\161profileId\230\136\150gmId\230\151\160\230\149\136")
  end
  local stopReason = reason or "cancel"
  return self:StopContinuousByKey(self:MakeKey(profileId, gmId), stopReason, "unchecked" == stopReason)
end

function QAGMExecutionService:StopAllForProfile(profileId, reason)
  local keys = {}
  local prefix = tostring(profileId or "") .. "::"
  for key in pairs(self.Tasks or {}) do
    if string.sub(key, 1, #prefix) == prefix then
      keys[#keys + 1] = key
    end
  end
  for i = 1, #keys do
    self:StopContinuousByKey(keys[i], reason or "profile_changed", false)
  end
end

function QAGMExecutionService:StopContinuousByKey(key, reason, notifyStateChanged)
  local task = self.Tasks and self.Tasks[key]
  if nil == task then
    return Result(true, "AlreadyStopped", "\230\140\129\231\187\173\228\187\187\229\138\161\229\183\178\229\129\156\230\173\162")
  end
  local lastResult = self.LastResults and self.LastResults[key]
  task.state = "Stopping"
  task.running = false
  if not self:UnregisterTicker(task) then
    return Result(false, "CleanupFailed", "\230\140\129\231\187\173\228\187\187\229\138\161Ticker\230\184\133\231\144\134\229\164\177\232\180\165\239\188\140\232\175\183\231\168\141\229\144\142\233\135\141\232\175\149")
  end
  self.Tasks[key] = nil
  task.state = "Unchecked"
  if true == notifyStateChanged then
    self:NotifyStateChanged(task, false)
  end
  self:NotifyStopped(task, reason or "cancel")
  self:PublishTaskState(task, lastResult)
  if nil ~= self.LastResults then
    self.LastResults[key] = nil
  end
  return Result(true, "Stopped", "\230\140\129\231\187\173\228\187\187\229\138\161\229\183\178\229\129\156\230\173\162")
end

function QAGMExecutionService:PauseContinuous(profileId, gmId)
  local numericGmId = tonumber(gmId)
  if type(profileId) ~= "string" or "" == profileId or nil == numericGmId or numericGmId <= 0 or 0 ~= numericGmId % 1 then
    return Result(false, "InvalidGmId", "\230\140\129\231\187\173\228\187\187\229\138\161profileId\230\136\150gmId\230\151\160\230\149\136")
  end
  local task = self.Tasks and self.Tasks[self:MakeKey(profileId, gmId)]
  if nil == task then
    return Result(false, "NotFound", "\230\140\129\231\187\173\228\187\187\229\138\161\228\184\141\229\173\152\229\156\168")
  end
  if task.state == "Paused" then
    return Result(true, "AlreadyPaused", "\230\140\129\231\187\173\228\187\187\229\138\161\229\183\178\230\154\130\229\129\156")
  end
  self:PauseTask(task, "paused")
  return Result(true, "Paused", "\230\140\129\231\187\173\228\187\187\229\138\161\229\183\178\230\154\130\229\129\156")
end

function QAGMExecutionService:GetTask(profileId, gmId)
  return self.Tasks and self.Tasks[self:MakeKey(profileId, gmId)] or nil
end

function QAGMExecutionService:GetTaskCount()
  local count = 0
  for _ in pairs(self.Tasks or {}) do
    count = count + 1
  end
  return count
end

function QAGMExecutionService:GetMinimumInterval()
  return MIN_INTERVAL
end

function QAGMExecutionService:StartTrigger(profileId, command, callbacks)
  if not self.IsActive then
    return Result(false, "Unavailable", "QAGM\230\137\167\232\161\140\230\156\141\229\138\161\230\156\170\230\191\128\230\180\187")
  end
  local key = profileId .. "::" .. command.Key
  local existing = self.TriggerTasks[key]
  if nil ~= existing and existing.State ~= "Stopped" then
    return Result(true, "AlreadyRunning", "\230\157\161\228\187\182\228\187\187\229\138\161\229\183\178\229\173\152\229\156\168")
  end
  if self.TriggerTickerCleanupPending then
    if not self:UnregisterTriggerTicker() then
      return Result(false, "CleanupFailed", "\230\157\161\228\187\182Ticker\230\184\133\231\144\134\229\164\177\232\180\165\239\188\140\232\175\183\231\168\141\229\144\142\233\135\141\232\175\149")
    end
    self.TriggerTickerCleanupPending = false
  end
  if nil ~= existing then
    self.TriggerTasks[key] = nil
  end
  self.Generation = self.Generation + 1
  local task = {
    Key = key,
    ProfileId = profileId,
    CommandKey = command.Key,
    Command = command,
    Generation = self.Generation,
    LastCondition = false,
    InFlight = false,
    RequestOwnerToken = "QAGMTrigger:" .. key .. ":" .. tostring(self.Generation),
    TriggeredCount = 0,
    FailedCount = 0,
    State = "Waiting",
    Callbacks = callbacks
  }
  self.TriggerTasks[key] = task
  self.TriggerOrderDirty = true
  if nil == self.TriggerTickerHandle then
    local ticker = _SP.LuaCoreTicker
    local ok, handle = false
    self.TriggerTickerGeneration = self.TriggerTickerGeneration + 1
    local generation = self.TriggerTickerGeneration
    if nil ~= ticker and type(ticker.RegisterLuaCoreTick) == "function" then
      local function callback(owner, deltaTime)
        if owner.TriggerTickerGeneration == generation then
          if owner.IsActive then
            owner:OnTriggerTick(deltaTime)
          else
            owner:UnregisterTriggerTicker()
          end
        elseif not owner.IsActive and owner.TriggerTickerHandle ~= nil then
          owner:UnregisterTriggerTicker()
        end
      end
      
      ok, handle = pcall(function()
        local registered = ticker:RegisterLuaCoreTick(self, callback)
        return registered
      end)
    end
    if not ok or nil == handle then
      self.TriggerTasks[key] = nil
      self:AddDiagnostic("\230\157\161\228\187\182Ticker\230\179\168\229\134\140\229\164\177\232\180\165: " .. tostring(handle))
      return Result(false, "Unavailable", "QAGM\230\157\161\228\187\182Ticker\230\179\168\229\134\140\229\164\177\232\180\165")
    end
    self.TriggerTickerHandle = handle
  end
  return Result(true, "Started", "\230\157\161\228\187\182\228\187\187\229\138\161\229\183\178\229\144\175\229\138\168")
end

function QAGMExecutionService:IsCurrentTrigger(task)
  return self.IsActive and self.TriggerTasks ~= nil and self.TriggerTasks[task.Key] == task and task.Callbacks.IsCurrent(task)
end

function QAGMExecutionService:GetTriggerState(profileId, commandKey)
  local task = self.TriggerTasks and self.TriggerTasks[profileId .. "::" .. commandKey]
  if nil == task then
    return nil
  end
  return {
    TriggeredCount = task.TriggeredCount,
    FailedCount = task.FailedCount,
    State = task.State,
    LastResult = Support.Copy(task.LastResult)
  }
end

function QAGMExecutionService:StopTrigger(profileId, commandKey)
  local key = profileId .. "::" .. commandKey
  local task = self.TriggerTasks and self.TriggerTasks[key]
  if nil ~= task then
    self.TriggerTasks[key] = nil
    self.TriggerOrderDirty = true
    task.State = "Stopped"
    self:CancelTriggerRequest(task)
  end
  if self.TriggerTasks == nil or nil == next(self.TriggerTasks) then
    self:UnregisterTriggerTicker()
  end
end

function QAGMExecutionService:UnregisterTriggerTicker()
  local handle = self.TriggerTickerHandle
  self.TriggerTickerGeneration = self.TriggerTickerGeneration + 1
  if nil == handle then
    self.TriggerTickerCleanupPending = false
    return true
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.UnRegisterLuaCoreTick) ~= "function" then
    self:AddDiagnostic("\230\157\161\228\187\182Ticker\230\179\168\233\148\128\230\142\165\229\143\163\228\184\141\229\143\175\231\148\168")
    self.TriggerTickerCleanupPending = true
    return false
  end
  local ok, failure = pcall(function()
    local unregistered = ticker:UnRegisterLuaCoreTick(handle)
    return unregistered
  end)
  if not ok or false == failure then
    self:AddDiagnostic("\230\157\161\228\187\182Ticker\230\179\168\233\148\128\229\164\177\232\180\165: " .. tostring(failure))
    self.TriggerTickerCleanupPending = true
    return false
  end
  self.TriggerTickerHandle = nil
  self.TriggerTickerCleanupPending = false
  return true
end

function QAGMExecutionService:StopAllTriggers()
  local tasks = self.TriggerTasks
  for _, task in pairs(tasks or {}) do
    task.State = "Stopped"
    self:CancelTriggerRequest(task)
  end
  local stopped = self:UnregisterTriggerTicker()
  if stopped then
    self.TriggerTasks = {}
    self.TriggerOrder = {}
    self.TriggerOrderDirty = false
  else
    self.TriggerTasks = tasks or {}
    self.TriggerOrder = {}
    self.TriggerOrderDirty = false
  end
  return stopped
end

function QAGMExecutionService:CancelTriggerRequest(task)
  if task.Callbacks.Stop == nil then
    return
  end
  local ok, failure = xpcall(task.Callbacks.Stop, debug.traceback, task)
  if not ok then
    self:AddDiagnostic("Trigger.Stop\229\164\177\232\180\165 command=" .. tostring(task.CommandKey) .. ": " .. tostring(failure), true)
  end
end

function QAGMExecutionService:EvaluateTrigger(task, deltaTime)
  if not self:IsCurrentTrigger(task) or task.State == "Paused" or task.InFlight then
    return
  end
  task.InFlight = true
  local ok, passed, context = xpcall(task.Callbacks.Evaluate, debug.traceback, task, deltaTime)
  if not ok then
    self:AddDiagnostic("Trigger.Evaluate\229\164\177\232\180\165 command=" .. tostring(task.CommandKey) .. ": " .. tostring(passed), true)
  end
  if not self:IsCurrentTrigger(task) then
    task.InFlight = false
    return
  end
  if not ok or type(passed) ~= "boolean" then
    task.InFlight = false
    task.State = "Paused"
    task.LastResult = Result(false, "ConditionError", "\232\167\166\229\143\145\230\157\161\228\187\182\230\137\167\232\161\140\229\164\177\232\180\165\239\188\140\229\143\150\230\182\136\229\134\141\229\139\190\233\128\137\229\143\175\233\135\141\232\175\149")
    task.LastResult.Detail = not ok and tostring(passed) or "\230\157\161\228\187\182\229\135\189\230\149\176\229\191\133\233\161\187\232\191\148\229\155\158boolean"
    if ok then
      self:AddDiagnostic("Trigger.Evaluate\229\164\177\232\180\165 command=" .. tostring(task.CommandKey) .. ": " .. task.LastResult.Detail)
    end
    task.Callbacks.Publish(task)
    return
  end
  if not passed then
    task.LastCondition = false
    task.State = "Waiting"
    task.InFlight = false
    return
  end
  if task.LastCondition then
    task.InFlight = false
    return
  end
  task.LastCondition = true
  local dispatched, result = xpcall(task.Callbacks.Dispatch, debug.traceback, task, context)
  task.InFlight = false
  if not dispatched then
    self:AddDiagnostic("Trigger.Dispatch\229\164\177\232\180\165 command=" .. tostring(task.CommandKey) .. ": " .. tostring(result), true)
  end
  if not self:IsCurrentTrigger(task) then
    return
  end
  if not dispatched then
    result = Result(false, "InvocationError", "\232\135\170\229\138\168\230\137\167\232\161\140\229\164\177\232\180\165")
  elseif type(result) ~= "table" then
    result = Result(false, "InvocationError", "\232\135\170\229\138\168\230\137\167\232\161\140\230\156\170\232\191\148\229\155\158\230\156\137\230\149\136\231\187\147\230\158\156")
  end
  if true ~= result.Accepted and (result.Code == "Busy" or result.Code == "Pending") then
    task.LastCondition = false
    task.State = "Waiting"
    return
  end
  task.LastResult = Support.Copy(result)
  task.State = "WaitingForFalse"
  if true == result.Accepted then
    task.TriggeredCount = task.TriggeredCount + 1
  else
    task.FailedCount = task.FailedCount + 1
  end
  task.Callbacks.Publish(task)
end

function QAGMExecutionService:OnTriggerTick(deltaTime)
  if not self.IsActive then
    self:UnregisterTriggerTicker()
    return
  end
  if self.TriggerTickRunning then
    return
  end
  self.TriggerTickRunning = true
  if self.TriggerOrderDirty then
    local tasks = {}
    for _, task in pairs(self.TriggerTasks or {}) do
      tasks[#tasks + 1] = task
    end
    table.sort(tasks, function(a, b)
      local left, right = tonumber(a.Command.CategoryOrder) or 0, tonumber(b.Command.CategoryOrder) or 0
      if left ~= right then
        return left < right
      end
      left, right = tonumber(a.Command.TabOrder) or 0, tonumber(b.Command.TabOrder) or 0
      if left ~= right then
        return left < right
      end
      left, right = tonumber(a.Command.Order) or 0, tonumber(b.Command.Order) or 0
      if left ~= right then
        return left < right
      end
      return a.Key < b.Key
    end)
    self.TriggerOrder = tasks
    self.TriggerOrderDirty = false
  end
  local tasks = self.TriggerOrder
  for _, task in ipairs(tasks) do
    local ok, failure = xpcall(self.EvaluateTrigger, debug.traceback, self, task, deltaTime)
    if not ok then
      self:AddDiagnostic("Trigger.Tick\229\164\177\232\180\165 command=" .. tostring(task.CommandKey) .. ": " .. tostring(failure), true)
      if self.TriggerTasks and self.TriggerTasks[task.Key] == task then
        task.InFlight, task.State = false, "Paused"
        task.LastResult = Result(false, "ConditionError", "\230\157\161\228\187\182\232\176\131\229\186\166\229\164\177\232\180\165")
        task.LastResult.Detail = tostring(failure)
        local published, publishError = pcall(task.Callbacks.Publish, task)
        if not published then
          self:AddDiagnostic("Trigger.Publish\229\164\177\232\180\165 command=" .. tostring(task.CommandKey) .. ": " .. tostring(publishError), true)
        end
      end
    end
  end
  self.TriggerTickRunning = false
end

return QAGMExecutionService
