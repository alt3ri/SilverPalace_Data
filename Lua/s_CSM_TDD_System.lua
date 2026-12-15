local s_CSM_TDD_System = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TDD_System:OnConstruct(waitingList)
  self.DriveMap = {}
  local table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TimeDilationDriveTable)
  for i, Config in pairs(table) do
    self.DriveMap[Config.TimeDilationDriveType] = Config
  end
  self.currentTimeDilationType = nil
  self.currentTimeDilationFactor = nil
  self.gamePauseCountMap = {}
  self.bApplicationDeactivatedPauseHeld = false
  self.bNeedPauseGameWhenAppDeactive = false
  self.bNeedPauseScenarioWhenAppDeactive = false
end

function s_CSM_TDD_System:OnInitialize(waitingList)
  self.TimeDilationKeyMap = {}
  local ApplicationStateSystem = _SP.ApplicationStateSystem
  if nil == ApplicationStateSystem then
    _SP.Logger.LogError("s_CSM_TDD_System: ApplicationStateSystem is nil")
    return
  end
  self.ApplicationWillDeactiveBindID = ApplicationStateSystem:RegisterApplicationWillDeactive(self, self.OnApplicationWillDeactive)
  self.ApplicationHasReactiveBindID = ApplicationStateSystem:RegisterApplicationHasReactive(self, self.OnApplicationHasReactive)
  local bIsDeactive = ApplicationStateSystem:IsDeactive()
  _SP.Logger.LogFormat("s_CSM_TDD_System: application lifecycle delegates registered, deactiveBindID:%s reactiveBindID:%s bIsDeactive:%s", tostring(self.ApplicationWillDeactiveBindID), tostring(self.ApplicationHasReactiveBindID), tostring(bIsDeactive))
  if bIsDeactive then
    self:_PauseScenarioForApplicationDeactivated()
    self:_RequestApplicationDeactivatedPause()
  end
end

function s_CSM_TDD_System:OnActive()
end

function s_CSM_TDD_System:OnApplicationWillDeactive()
  _SP.Logger.LogFormat("s_CSM_TDD_System:OnApplicationWillDeactive held:%s", tostring(self.bApplicationDeactivatedPauseHeld))
  self:_PauseScenarioForApplicationDeactivated()
  self:_RequestApplicationDeactivatedPause()
end

function s_CSM_TDD_System:OnApplicationHasReactive()
  _SP.Logger.LogFormat("s_CSM_TDD_System:OnApplicationHasReactive held:%s", tostring(self.bApplicationDeactivatedPauseHeld))
  self:_ResumeScenarioForApplicationReactive()
  self:_CancelApplicationDeactivatedPause()
end

function s_CSM_TDD_System:_PauseScenarioForApplicationDeactivated()
  if not self.bNeedPauseScenarioWhenAppDeactive then
    return
  end
  local ScenarioSys = self:_GetScenarioSys()
  if nil == ScenarioSys then
    _SP.Logger.Log("s_CSM_TDD_System:_PauseScenarioForApplicationDeactivated ScenarioSys is nil, skip")
    return
  end
  _SP.Logger.Log("s_CSM_TDD_System:_PauseScenarioForApplicationDeactivated call ScenarioSys:OnAppPause")
  ScenarioSys:OnAppPause()
end

function s_CSM_TDD_System:_ResumeScenarioForApplicationReactive()
  if not self.bNeedPauseScenarioWhenAppDeactive then
    return
  end
  local ScenarioSys = self:_GetScenarioSys()
  if nil == ScenarioSys then
    _SP.Logger.Log("s_CSM_TDD_System:_ResumeScenarioForApplicationReactive ScenarioSys is nil, skip")
    return
  end
  _SP.Logger.Log("s_CSM_TDD_System:_ResumeScenarioForApplicationReactive call ScenarioSys:OnAppResume")
  ScenarioSys:OnAppResume()
end

function s_CSM_TDD_System:_GetScenarioSys()
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  if nil == ScenarioModule then
    return nil
  end
  return ScenarioModule:GetSubModuleSystem("ScenarioSys")
end

function s_CSM_TDD_System:_RequestApplicationDeactivatedPause()
  if not self.bNeedPauseGameWhenAppDeactive or self.bApplicationDeactivatedPauseHeld then
    return
  end
  local GMSystem = _SP.GMSystem
  if nil ~= GMSystem and nil ~= GMSystem.IsPauseGameWhenAppDeactiveEnabled and not GMSystem:IsPauseGameWhenAppDeactiveEnabled() then
    _SP.Logger.Log("s_CSM_TDD_System:_RequestApplicationDeactivatedPause skipped by GM setting")
    return
  end
  if nil == self:GetOtherSubModule("GlobalTime") then
    _SP.Logger.LogError("s_CSM_TDD_System: GlobalTime is nil when application deactivated")
    return
  end
  local reason = _SP.CommonDefine.PauseGameReason.ApplicationDeactivated
  _SP.Logger.LogFormat("s_CSM_TDD_System:_RequestApplicationDeactivatedPause reason:%s", tostring(reason))
  self:RequestGamePause(reason)
  self.bApplicationDeactivatedPauseHeld = true
end

function s_CSM_TDD_System:_CancelApplicationDeactivatedPause()
  if not self.bNeedPauseGameWhenAppDeactive or not self.bApplicationDeactivatedPauseHeld then
    return
  end
  local reason = _SP.CommonDefine.PauseGameReason.ApplicationDeactivated
  _SP.Logger.LogFormat("s_CSM_TDD_System:_CancelApplicationDeactivatedPause reason:%s", tostring(reason))
  self:CancelGamePause(reason)
  self.bApplicationDeactivatedPauseHeld = false
end

function s_CSM_TDD_System:DriveTimeDilation(DriveType)
  _SP.Logger.LogFormat("s_CSM_TDD_System:DriveTimeDilation DriveType:%s", tostring(DriveType))
  if self.DriveMap[DriveType] then
    if self.TimeDilationKeyMap[DriveType] ~= nil then
      _SP.Logger.LogFormat("Request TimeDilation when there is already a GlobalTimeDilation is valid, cancel it. %s", self.TimeDilationKeyMap[DriveType])
      self:CancelTimeDilation(DriveType)
    end
    self.TimeDilationKeyMap[DriveType] = self:EnterTimeDilation(self.DriveMap[DriveType].TimeDilationFactor, self.DriveMap[DriveType].TimeDilationType)
    _SP.Logger.Log("DriveTimeDilation", DriveType, self.DriveMap[DriveType].TimeDilationFactor, self.DriveMap[DriveType].TimeDilationType)
    if DriveType == _SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.EnterFocus then
      _SP.AudioUtil.EnterTimeDilation(self.DriveMap[DriveType].TimeDilationFactor)
    elseif DriveType == _SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.FocusNPC then
      _SP.AudioUtil.EnterTimeDilation(self.DriveMap[DriveType].TimeDilationFactor)
    end
  end
end

function s_CSM_TDD_System:EnterTimeDilation(DilationFactor, TimeDilationType)
  local returnKey
  local GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  if nil ~= GlobalTimeModule then
    returnKey = GlobalTimeModule:RequestGlobalTimeDilation(TimeDilationType, -1, DilationFactor, self)
    if nil ~= returnKey then
      self:MarkRelevantSystemTimeDilationFlag(true)
      self.currentTimeDilationType = TimeDilationType
      self.currentTimeDilationFactor = DilationFactor
    end
  end
  return returnKey
end

function s_CSM_TDD_System:CancelTimeDilation(DriveType)
  if not DriveType then
    _SP.Logger.LogError("CancelTimeDilation DriveType is nil")
    return
  end
  _SP.Logger.LogFormat("s_CSM_TDD_System:CancelTimeDilation DriveType:%s", tostring(DriveType))
  local GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  if self.TimeDilationKeyMap[DriveType] and nil ~= GlobalTimeModule then
    GlobalTimeModule:RequestCancelGlobalTimeDilation(self.TimeDilationKeyMap[DriveType], self)
    self.TimeDilationKeyMap[DriveType] = nil
    self.currentTimeDilationType = nil
    self.currentTimeDilationFactor = nil
    if DriveType == _SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.EnterFocus then
      _SP.AudioUtil.CancelTimeDilation()
    elseif DriveType == _SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.FocusNPC then
      _SP.AudioUtil.EnterTimeDilation(self.DriveMap[_SP.DataManager.DataEnumTypeConfig.TimeDilationDriveType.EnterFocus].TimeDilationFactor)
    end
  end
  local bAnyTimeDilationValid = self:IsGamePaused()
  for k, v in pairs(self.TimeDilationKeyMap) do
    if nil ~= v then
      bAnyTimeDilationValid = true
      break
    end
  end
  if not bAnyTimeDilationValid then
    self:MarkRelevantSystemTimeDilationFlag(false)
    _SP.Logger.Log("CancelTimeDilation")
  end
end

function s_CSM_TDD_System:GamePause_Internal()
  local GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  if nil ~= GlobalTimeModule then
    GlobalTimeModule:RequestGamePause()
  end
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if UE.EWorldState.EWS_Fight ~= WorldState then
    self:MarkRelevantSystemTimeDilationFlag(true)
  end
end

function s_CSM_TDD_System:CancelGamePause_Internal()
  local GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  if nil ~= GlobalTimeModule then
    GlobalTimeModule:CancelGamePause()
  end
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if UE.EWorldState.EWS_Fight == WorldState or self.currentTimeDilationType and self.currentTimeDilationFactor and self.TimeDilationKeyMap[self.currentTimeDilationType] then
  else
    self:MarkRelevantSystemTimeDilationFlag(false)
  end
end

function s_CSM_TDD_System:IsGamePaused(reason)
  if reason then
    return self.gamePauseCountMap[reason] ~= nil and self.gamePauseCountMap[reason] > 0
  else
    for k, v in pairs(self.gamePauseCountMap) do
      if v > 0 then
        return true
      end
    end
  end
  return false
end

function s_CSM_TDD_System:RequestGamePause(reason)
  _SP.Logger.Log("s_CSM_TDD_System:RequestGamePause reason:" .. tostring(reason))
  if nil == reason then
    _SP.Logger.LogError("s_CSM_TDD_System:RequestGamePause reason is nil")
    return
  end
  if nil == self.gamePauseCountMap[reason] then
    self.gamePauseCountMap[reason] = 0
  end
  self.gamePauseCountMap[reason] = self.gamePauseCountMap[reason] + 1
  self:GamePause_Internal()
end

function s_CSM_TDD_System:CancelGamePause(reason)
  _SP.Logger.Log("s_CSM_TDD_System:CancelGamePause reason:" .. tostring(reason))
  if nil == reason then
    _SP.Logger.LogError("s_CSM_TDD_System:CancelGamePause reason is nil")
    return
  end
  if nil == self.gamePauseCountMap[reason] then
    _SP.Logger.LogError("s_CSM_TDD_System:RequestGamePause self.gamePauseCountMap[reason] is nil, reason = " .. tostring(reason))
    return
  end
  self.gamePauseCountMap[reason] = self.gamePauseCountMap[reason] - 1
  if self.gamePauseCountMap[reason] <= 0 then
    self.gamePauseCountMap[reason] = nil
  end
  if nil == next(self.gamePauseCountMap) then
    self:CancelGamePause_Internal()
  end
end

function s_CSM_TDD_System:MarkRelevantSystemTimeDilationFlag(IsActive)
  _SP.Logger.Log("s_CSM_TDD_System:MarkRelevantSystemTimeDilationFlag IsActive:" .. tostring(IsActive))
  if self.bRelevantSystemTimeDilationFlag ~= IsActive then
    local SM_Common_PlotActorManager = self:GetOtherSubModule("SM_Common_PlotActorManager")
    if nil ~= SM_Common_PlotActorManager then
      local PlotActorManager = SM_Common_PlotActorManager:GetSubModuleSystem("PlotActorManager")
      if nil ~= PlotActorManager then
        PlotActorManager:CancelTimeDilation()
      end
    end
    local SM_Common_NPCAvatar = self:GetOtherSubModule("SM_Common_NPCAvatar")
    if SM_Common_NPCAvatar then
      local BigWorldNPCManagerSystem = SM_Common_NPCAvatar:GetSubModuleSystem("BigWorldNPCManagerSystem")
      if BigWorldNPCManagerSystem then
        BigWorldNPCManagerSystem:CancelTimeDilation()
      end
    end
    local SM_Common_VATSingleAvatar = self:GetOtherSubModule("SM_Common_VATSingleAvatar")
    if SM_Common_VATSingleAvatar then
      local VATManager = SM_Common_VATSingleAvatar:GetSubModuleSystem("Manager")
      if VATManager then
        VATManager:UpdateTimeDilation()
      end
    end
    self.bRelevantSystemTimeDilationFlag = nil
  end
  if IsActive then
    local SM_Common_PlotActorManager = self:GetOtherSubModule("SM_Common_PlotActorManager")
    if nil ~= SM_Common_PlotActorManager then
      local PlotActorManager = SM_Common_PlotActorManager:GetSubModuleSystem("PlotActorManager")
      if nil ~= PlotActorManager then
        PlotActorManager:EnterTimeDilation()
      end
    end
    local SM_Common_NPCAvatar = self:GetOtherSubModule("SM_Common_NPCAvatar")
    if SM_Common_NPCAvatar then
      local BigWorldNPCManagerSystem = SM_Common_NPCAvatar:GetSubModuleSystem("BigWorldNPCManagerSystem")
      if BigWorldNPCManagerSystem then
        BigWorldNPCManagerSystem:EnterTimeDilation()
      end
    end
    local SM_Common_VATSingleAvatar = self:GetOtherSubModule("SM_Common_VATSingleAvatar")
    if SM_Common_VATSingleAvatar then
      local VATManager = SM_Common_VATSingleAvatar:GetSubModuleSystem("Manager")
      if VATManager then
        VATManager:UpdateTimeDilation()
      end
    end
    self.bRelevantSystemTimeDilationFlag = true
  end
end

function s_CSM_TDD_System:OnClear(waitingList)
end

function s_CSM_TDD_System:OnUnInitialize()
  local ApplicationStateSystem = _SP.ApplicationStateSystem
  _SP.Logger.LogFormat("s_CSM_TDD_System:OnUnInitialize application lifecycle, deactiveBindID:%s reactiveBindID:%s held:%s applicationStateSystemValid:%s", tostring(self.ApplicationWillDeactiveBindID), tostring(self.ApplicationHasReactiveBindID), tostring(self.bApplicationDeactivatedPauseHeld), tostring(nil ~= ApplicationStateSystem))
  if nil ~= ApplicationStateSystem then
    ApplicationStateSystem:UnRegisterApplicationWillDeactive(self.ApplicationWillDeactiveBindID)
    ApplicationStateSystem:UnRegisterApplicationHasReactive(self.ApplicationHasReactiveBindID)
  end
  self.ApplicationWillDeactiveBindID = nil
  self.ApplicationHasReactiveBindID = nil
  self:_CancelApplicationDeactivatedPause()
  for k, v in pairs(self.DriveMap) do
    self.DriveMap[k] = nil
  end
end

return s_CSM_TDD_System
