local ScenarioComponentBase = _SP.LuaClass()

function ScenarioComponentBase:OnConstruct(ScenarioModule, ScenarioComponentExecutor)
  self.ScenarioSystem = ScenarioModule.SubSystems.ScenarioSys
  self.StatusEnum = self.ScenarioSystem.PlayerTemplate.StatusEnum
  self.Executor = ScenarioComponentExecutor
  self.PlayerStatusHandlers = {}
  self:InitPlayerStatusHandlers()
end

function ScenarioComponentBase:Tick(DeltaTime)
end

function ScenarioComponentBase:OnPreCurrentNodeStart()
end

function ScenarioComponentBase:OnPostCurrentNodeEnd()
end

function ScenarioComponentBase:OnClear()
  self.ScenarioSystem = nil
  self.StatusEnum = nil
  self.Executor = nil
  self.PlayerStatusHandlers = nil
end

function ScenarioComponentBase:InitPlayerStatusHandlers()
end

function ScenarioComponentBase:RegisterPlayerStatusHandler(PlayerStatus, StatusEnterCallback)
  if PlayerStatus and StatusEnterCallback then
    self.PlayerStatusHandlers[PlayerStatus] = StatusEnterCallback
  end
end

function ScenarioComponentBase:EnablePlayerStatusHandler()
  return true
end

function ScenarioComponentBase:HasPlayerStatusHandler()
  if self:EnablePlayerStatusHandler() == false then
    return false
  end
  local Status = self:GetPlayerStatus()
  if self.PlayerStatusHandlers[Status] ~= nil then
    return true
  end
  return false
end

function ScenarioComponentBase:OnPlayerStatusChange()
  if self:EnablePlayerStatusHandler() == false then
    return
  end
  local Status = self:GetPlayerStatus()
  local StatusHandler = self.PlayerStatusHandlers[Status]
  if StatusHandler then
    StatusHandler(self)
  end
end

function ScenarioComponentBase:IsPlayerStatusProcessComplete()
  return true
end

function ScenarioComponentBase:IsNeedTick()
  return self:HasPlayerStatusHandler()
end

function ScenarioComponentBase:GetPlayerStatus()
  return self.Executor.PlayerStatus
end

function ScenarioComponentBase:GetPlayer()
  return self.Executor.Player
end

function ScenarioComponentBase:GetPlayerParams()
  return self.Executor.Player.PlayerParams
end

return ScenarioComponentBase
