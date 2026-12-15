local It_EnergyBarController = {}
local DefaultMaxLockTime = 10
local StateGroupClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/EnergyBarController/It_StateGroup"

function It_EnergyBarController:OnConstruct(owner, logTag)
  self.owner = owner
  self.logTag = logTag or ""
  self.running = false
  self.groups = {}
  self.groupOrder = {}
  self.groupTransitions = {}
  self.currentGroup = nil
  self.lock = nil
  self.pendingSwitch = nil
end

function It_EnergyBarController:OnDestruct()
end

function It_EnergyBarController:GetLogPrefix()
  if self.logTag ~= "" then
    return string.format("[It_EnergyBarController:%s]", self.logTag)
  end
  return "[It_EnergyBarController]"
end

function It_EnergyBarController:Log(category, fmt, ...)
  local text = string.format(fmt, ...)
  _SP.Logger.Log(string.format("%s[%s] %s", self:GetLogPrefix(), category, text))
end

function It_EnergyBarController:LogError(category, fmt, ...)
  local text = string.format(fmt, ...)
  _SP.Logger.LogError(string.format("%s[%s] %s", self:GetLogPrefix(), category, text))
end

function It_EnergyBarController:SetLogTag(inLogTag)
  self.logTag = inLogTag or ""
  for _, group in pairs(self.groups) do
    group:SetLogTag(self.logTag)
  end
end

function It_EnergyBarController:RegisterGroup(name)
  if self.groups[name] then
    self:LogError("Register", "\233\135\141\229\164\141\230\179\168\229\134\140 Group: %s", name)
    return
  end
  self.groups[name] = _SP.MakeClass(StateGroupClassPath).New(name, self.logTag)
  table.insert(self.groupOrder, name)
end

function It_EnergyBarController:RegisterStates(groupName, stateList)
  local group = self.groups[groupName]
  if not group then
    self:LogError("Register", "Group \228\184\141\229\173\152\229\156\168: %s", groupName)
    return
  end
  group:RegisterStates(stateList)
end

function It_EnergyBarController:RegisterStateTransitions(groupName, transitionList)
  local group = self.groups[groupName]
  if not group then
    self:LogError("Register", "Group \228\184\141\229\173\152\229\156\168: %s", groupName)
    return
  end
  group:RegisterStateTransitions(transitionList)
end

function It_EnergyBarController:RegisterGroupTransitions(transitionList)
  for _, t in ipairs(transitionList) do
    if not self.groups[t.from] then
      self:LogError("Register", "Group \232\189\172\230\141\162 from \228\184\141\229\173\152\229\156\168: %s", tostring(t.from))
    elseif not self.groups[t.to] then
      self:LogError("Register", "Group \232\189\172\230\141\162 to \228\184\141\229\173\152\229\156\168: %s", tostring(t.to))
    else
      local trans = {
        from = t.from,
        to = t.to,
        condition = t.condition,
        conditionObj = t.conditionObj,
        delay = t.delay or 0,
        lockOnForce = t.lockOnForce ~= false,
        reason = t.reason
      }
      table.insert(self.groupTransitions, trans)
    end
  end
end

function It_EnergyBarController:SetGroupInitialState(groupName, initialState)
  local group = self.groups[groupName]
  if not group then
    self:LogError("Register", "Group \228\184\141\229\173\152\229\156\168: %s", groupName)
    return
  end
  group:SetGroupInitialState(initialState)
end

function It_EnergyBarController:Start()
  if self.running then
    return
  end
  self.running = true
  self.currentGroup = self.groupOrder[1]
  local group = self.groups[self.currentGroup]
  if group then
    group:EnterInitial(self.owner, false)
  end
  self:Log("Start", "\229\144\175\229\138\168\239\188\140\229\136\157\229\167\139 Group: %s", tostring(self.currentGroup))
end

function It_EnergyBarController:Stop()
  if not self.running then
    return
  end
  self.running = false
  local group = self.groups[self.currentGroup]
  if group then
    group:ExitAll(self.owner, false)
  end
  self.currentGroup = nil
  self.lock = nil
  self.pendingSwitch = nil
  self:Log("Stop", "\229\129\156\230\173\162")
end

function It_EnergyBarController:Destroy()
  self:Stop()
  self.groups = {}
  self.groupOrder = {}
  self.groupTransitions = {}
end

function It_EnergyBarController:Update(dt, ...)
  if not self.running then
    return
  end
  dt = dt or 0
  if self.lock then
    if self:CheckCondition(self.lock.condition, self.lock.conditionObj, ...) then
      self:Log("Unlock", "%s \226\134\146 %s", self.lock.from, self.lock.to)
      self.lock = nil
    else
      self.lock.elapsed = (self.lock.elapsed or 0) + dt
      self:CheckLockTimeout()
    end
  end
  if self.pendingSwitch then
    self:ProcessPendingSwitch(dt, ...)
  else
    self:CheckAutoGroupTransitions(...)
  end
  local group = self.groups[self.currentGroup]
  if group then
    group:Update(self.owner, dt, ...)
  end
end

function It_EnergyBarController:CheckCondition(cond, condObj, ...)
  if not cond then
    return false
  end
  local target = condObj or self.owner
  local ok, result = pcall(cond, target, ...)
  if not ok then
    self:LogError("Condition", "\230\157\161\228\187\182\229\135\186\233\148\153: %s", tostring(result))
    return false
  end
  return result and true or false
end

function It_EnergyBarController:CheckLockTimeout()
  if not self.lock then
    return
  end
  if self.lock.logTime then
    return
  end
  if (self.lock.elapsed or 0) < DefaultMaxLockTime then
    return
  end
  self:Log("Timeout", "\233\148\129\232\182\133\230\151\182 %s \226\134\146 %s\239\188\140\230\140\129\231\187\173 %.1f \231\167\146", self.lock.from, self.lock.to, self.lock.elapsed)
  self.lock.logTime = true
end

function It_EnergyBarController:CheckAutoGroupTransitions(...)
  for _, t in ipairs(self.groupTransitions) do
    if t.from ~= self.currentGroup or self.lock and self.lock.from == t.from and self.lock.to == t.to then
    elseif self:CheckCondition(t.condition, t.conditionObj, ...) then
      self:Log("Switch", "\232\135\170\229\138\168\232\189\172\230\141\162 %s \226\134\146 %s", t.from, t.to)
      self:SwitchGroup(t.to, false, ...)
      return
    end
  end
end

function It_EnergyBarController:ProcessPendingSwitch(dt, ...)
  local p = self.pendingSwitch
  p.elapsed = p.elapsed + dt
  if p.condition and self:CheckCondition(p.condition, p.conditionObj, ...) then
    self:Log("Switch", "\229\187\182\232\191\159\228\184\173\230\157\161\228\187\182\230\136\144\231\171\139\239\188\140\229\136\135\229\136\176 %s", p.target)
    self.pendingSwitch = nil
    self:SwitchGroup(p.target, false, ...)
    return
  end
  if p.elapsed >= p.delay then
    local target = p.target
    local lockOnForce = p.lockOnForce
    local cond = p.condition
    local condObj = p.conditionObj
    local oldGroup = self.currentGroup
    self.pendingSwitch = nil
    self:Log("Force", "\229\187\182\232\191\159\232\182\133\230\151\182\239\188\140\229\188\186\229\136\182\229\136\135\229\136\176 %s", target)
    self:SwitchGroup(target, lockOnForce, ...)
    if lockOnForce and cond then
      self.lock = {
        from = target,
        to = oldGroup,
        condition = cond,
        conditionObj = condObj,
        elapsed = 0,
        logTime = nil
      }
      self:Log("Lock", "%s \226\134\146 %s", target, oldGroup)
    end
  end
end

function It_EnergyBarController:SwitchGroup(targetName, isForce, ...)
  if self.currentGroup == targetName then
    return
  end
  local oldGroupName = self.currentGroup
  local oldGroup = self.groups[oldGroupName]
  local newGroup = self.groups[targetName]
  if not newGroup then
    self:LogError("Switch", "\231\155\174\230\160\135 Group \228\184\141\229\173\152\229\156\168: %s", tostring(targetName))
    return
  end
  if oldGroup then
    oldGroup:ExitAll(self.owner, isForce, ...)
  end
  self.currentGroup = targetName
  self.lock = nil
  newGroup:EnterInitial(self.owner, isForce, ...)
  self:Log("GroupSwitch", "%s \226\134\146 %s (force=%s)", tostring(oldGroupName), tostring(targetName), tostring(isForce))
end

function It_EnergyBarController:TrySwitchTo(targetGroup, options)
  if not self.running then
    self:Log("TrySwitchTo", "\230\156\170\229\144\175\229\138\168\239\188\140\229\191\189\231\149\165")
    return
  end
  if self.currentGroup == targetGroup then
    self:Log("TrySwitchTo", "\229\183\178\229\156\168\231\155\174\230\160\135 Group\239\188\140\229\191\189\231\149\165: %s", targetGroup)
    return
  end
  options = options or {}
  local delay = options.delay or 0
  local lockOnForce = options.lockOnForce ~= false
  local reason = options.reason or "manual"
  if self.pendingSwitch then
    if self.pendingSwitch.target == targetGroup then
      self:Log("TrySwitchTo", "pending \229\144\140\231\155\174\230\160\135\239\188\140\229\191\189\231\149\165: %s", targetGroup)
      return
    else
      self:Log("TrySwitchTo", "pending \228\184\141\229\144\140\231\155\174\230\160\135\239\188\140\232\166\134\231\155\150: %s \226\134\146 %s", self.pendingSwitch.target, targetGroup)
      self.pendingSwitch = nil
    end
  end
  local trans
  for _, t in ipairs(self.groupTransitions) do
    if t.from == self.currentGroup and t.to == targetGroup then
      trans = t
      break
    end
  end
  self.pendingSwitch = {
    target = targetGroup,
    elapsed = 0,
    delay = delay,
    lockOnForce = lockOnForce,
    condition = trans and trans.condition or nil,
    conditionObj = trans and trans.conditionObj or nil,
    reason = reason
  }
  self:Log("TrySwitchTo", "\229\136\155\229\187\186 pending \231\155\174\230\160\135 %s delay=%.2f reason=%s", targetGroup, delay, tostring(reason))
end

function It_EnergyBarController:GetCurrentGroup()
  return self.currentGroup
end

function It_EnergyBarController:GetCurrentState()
  local group = self.groups[self.currentGroup]
  if not group then
    return nil
  end
  return group.currentState
end

function It_EnergyBarController:GetGroupState(groupName)
  local group = self.groups[groupName]
  if not group then
    return nil
  end
  return group.currentState
end

function It_EnergyBarController:IsInState(stateName)
  return self:GetCurrentState() == stateName
end

function It_EnergyBarController:IsInGroup(groupName)
  return self.currentGroup == groupName
end

return It_EnergyBarController
