local entity_PlayerTutorialStep = {
  TutorialStepID = 0,
  TutorialStepIndex = 0,
  TutorialStepConfig = nil,
  bRunOnBegin = false,
  StepDuration = 0.0,
  AchieveTarget = 0,
  CompleteInputPressedHandle = nil,
  CompleteInputReleasedHandle = nil,
  CompleteInputPressedTimestamp = nil,
  bStartBehaviorTree = nil,
  StartBehaviorTreeDelay = nil,
  bStartBehaviorTreeTriggered = false
}

function entity_PlayerTutorialStep:InitWithConfig(StepID, StepCfg, PlayerTutorialSystem)
  self.TutorialStepID = StepID
  self.TutorialStepConfig = StepCfg
  if nil == PlayerTutorialSystem then
    _SP.Logger.LogError("entity_PlayerTutorialStep:InitWithConfig PlayerTutorialSystem is nil, StepID=" .. tostring(StepID))
    return
  end
  self.PlayerTutorialSystem = PlayerTutorialSystem
  if nil ~= StepCfg.timelimit and StepCfg.timelimit > 0 then
    self.timelimit = StepCfg.timelimit / 1000
  end
  self.DelayEndTime = math.max((StepCfg.DelayEndTime or 0) / 1000, self.PlayerTutorialSystem:GetDefaultDelayStepEndTime())
  self.AllowStates = UE.TArray(UE.FSPPlayerTutorialSkillState())
  if nil ~= StepCfg.AllowState then
    local paramCount = #StepCfg.AllowState
    if 0 == paramCount or 1 ~= paramCount and 0 ~= paramCount % 2 then
      _SP.Logger.LogError("entity_PlayerTutorialStep:InitWithConfig Invalid AllowState format, StepID=" .. tostring(StepID))
      PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\230\173\165\233\170\164\233\133\141\231\189\174\233\148\153\232\175\175, StepID=" .. tostring(StepID))
      return
    end
    if 1 == paramCount then
      local AllowState = UE.FSPPlayerTutorialSkillState()
      AllowState.SkillID = tonumber(StepCfg.AllowState[1])
      AllowState.SkillState = -1
      self.AllowStates:Add(AllowState)
    else
      for i = 1, #StepCfg.AllowState, 2 do
        local AllowState = UE.FSPPlayerTutorialSkillState()
        AllowState.SkillID = tonumber(StepCfg.AllowState[i])
        AllowState.SkillState = tonumber(StepCfg.AllowState[i + 1])
        self.AllowStates:Add(AllowState)
      end
    end
  end
  local hasCompleteParams = nil ~= StepCfg.CompleteParams
  local hasCompleteInput = nil ~= StepCfg.CompleteInput or nil ~= StepCfg.CompletePeriod
  if hasCompleteParams and hasCompleteInput then
    _SP.Logger.LogError("entity_PlayerTutorialStep:InitWithConfig CompleteParams and CompleteInput/CompletePeriod cannot coexist, StepID=" .. tostring(StepID))
    PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\230\173\165\233\170\164\233\133\141\231\189\174\233\148\153\232\175\175, StepID=" .. tostring(StepID))
    return
  end
  if not hasCompleteParams and not hasCompleteInput then
    _SP.Logger.LogError("entity_PlayerTutorialStep:InitWithConfig Must have either CompleteParams or CompleteInput/CompletePeriod, StepID=" .. tostring(StepID))
    PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\230\173\165\233\170\164\233\133\141\231\189\174\233\148\153\232\175\175, StepID=" .. tostring(StepID))
    return
  end
  if hasCompleteInput then
    if nil == StepCfg.CompleteInput or nil == StepCfg.CompletePeriod then
      _SP.Logger.LogError("entity_PlayerTutorialStep:InitWithConfig CompleteInput and CompletePeriod must both be set, StepID=" .. tostring(StepID))
      PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\230\173\165\233\170\164\233\133\141\231\189\174\233\148\153\232\175\175, StepID=" .. tostring(StepID))
      return
    end
    if 2 ~= #StepCfg.CompletePeriod then
      _SP.Logger.LogError("entity_PlayerTutorialStep:InitWithConfig CompletePeriod must have exactly 2 values, StepID=" .. tostring(StepID))
      PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\230\173\165\233\170\164\233\133\141\231\189\174\233\148\153\232\175\175, StepID=" .. tostring(StepID))
      return
    end
  end
  self.TargetStates = UE.TArray(UE.FSPPlayerTutorialSkillState())
  if hasCompleteParams then
    local paramCount = #StepCfg.CompleteParams
    if 0 == paramCount or 1 ~= paramCount and 0 ~= paramCount % 2 then
      _SP.Logger.LogError("entity_PlayerTutorialStep:InitWithConfig Invalid CompleteParams format, count=" .. tostring(paramCount) .. ", StepID=" .. tostring(StepID))
      PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\230\173\165\233\170\164\233\133\141\231\189\174\233\148\153\232\175\175, StepID=" .. tostring(StepID))
      return
    end
    if 1 == paramCount then
      local targetState = UE.FSPPlayerTutorialSkillState()
      targetState.SkillID = tonumber(StepCfg.CompleteParams[1])
      targetState.SkillState = -1
      self.TargetStates:Add(targetState)
      self.AllowStates:Add(targetState)
      _SP.Logger.Log("entity_PlayerTutorialStep:InitWithConfig CompleteParams[1]: SkillID=" .. tostring(targetState.SkillID) .. " SkillState=" .. tostring(targetState.SkillState) .. " StepID=" .. tostring(StepID))
    else
      for i = 1, paramCount, 2 do
        local targetState = UE.FSPPlayerTutorialSkillState()
        targetState.SkillID = tonumber(StepCfg.CompleteParams[i])
        targetState.SkillState = tonumber(StepCfg.CompleteParams[i + 1])
        self.TargetStates:Add(targetState)
        self.AllowStates:Add(targetState)
        _SP.Logger.Log("entity_PlayerTutorialStep:InitWithConfig CompleteParams[" .. tostring(i) .. "]: SkillID=" .. tostring(targetState.SkillID) .. " SkillState=" .. tostring(targetState.SkillState) .. " StepID=" .. tostring(StepID))
      end
    end
  end
  if nil ~= self.TutorialStepConfig.WakeUPUIGuideID and self.TutorialStepConfig.WakeUPUIGuideID > 0 then
    self.WakeUPUIGuideID = self.TutorialStepConfig.WakeUPUIGuideID
  end
  if nil ~= self.TutorialStepConfig.BeAttackUIGuideID and self.TutorialStepConfig.BeAttackUIGuideID > 0 then
    self.BeAttackUIGuideID = self.TutorialStepConfig.BeAttackUIGuideID
  end
  self.bRunOnBegin = false
  self.AchieveTarget = 0
  self.StepDuration = 0.0
  self.TimeDilationMoudule = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if not self.TimeDilationMoudule then
    _SP.Logger.LogError("entity_PlayerTutorialStep:InitWithConfig - TimeDilationModule is nil, StepID=" .. tostring(StepID))
  end
  self.GlobalTimeModule = self.PlayerTutorialSystem:GetOtherSubModule("GlobalTime")
  if not self.GlobalTimeModule then
    _SP.Logger.LogError("entity_PlayerTutorialStep:InitWithConfig Get [GlobalTime] failed, StepID=" .. tostring(StepID))
  end
  if nil ~= StepCfg.StartBehaviorTree then
    if type(StepCfg.StartBehaviorTree) == "table" then
      self.bStartBehaviorTree = 0 ~= StepCfg.StartBehaviorTree[1]
      if nil ~= StepCfg.StartBehaviorTree[2] then
        self.StartBehaviorTreeDelay = StepCfg.StartBehaviorTree[2] / 1000
      end
    else
      self.bStartBehaviorTree = 0 ~= StepCfg.StartBehaviorTree
    end
    self.bStartBehaviorTreeTriggered = false
  end
end

function entity_PlayerTutorialStep:OnBegin()
  _SP.Logger.Log("entity_PlayerTutorialStep:OnBegin " .. tostring(self.TutorialStepID))
  self.bRunOnBegin = true
  if not self.GlobalTimeModule then
    _SP.Logger.LogError("entity_PlayerTutorialStep:OnBegin() Get [GlobalTimeModule] failed")
  else
    self.StepBeginTimestamp = self.GlobalTimeModule:GetSPGameTimeInSeconds()
    _SP.Logger.Log("entity_PlayerTutorialStep:OnBegin Current Server Time " .. tostring(self.StepBeginTimestamp))
  end
  local StepCfg = self.TutorialStepConfig
  if StepCfg.CompleteInput ~= nil and nil ~= StepCfg.CompletePeriod then
    local InputModule = self.PlayerTutorialSystem:GetOtherSubModule("InputSystem")
    if InputModule then
      self.CompleteInputPressedHandle = InputModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, StepCfg.CompleteInput, UE.ESPInputTriggerType.Pressed, self, function()
        if self.GlobalTimeModule then
          self.CompleteInputPressedTimestamp = self.GlobalTimeModule:GetSPGameTimeInSeconds()
        end
      end)
      _SP.Logger.Log("entity_PlayerTutorialStep:OnBegin - InputModule BindLogicKeyClickEvent Pressed CompleteInput " .. tostring(StepCfg.CompleteInput) .. " Handle " .. tostring(self.CompleteInputPressedHandle))
      if nil ~= StepCfg.KeepStateTime then
        self.CompleteInputReleasedHandle = InputModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, StepCfg.CompleteInput, UE.ESPInputTriggerType.Released, self, function()
          self.CompleteInputPressedTimestamp = nil
        end)
        _SP.Logger.Log("entity_PlayerTutorialStep:OnBegin - InputModule BindLogicKeyClickEvent Released CompleteInput " .. tostring(StepCfg.CompleteInput) .. " Handle " .. tostring(self.CompleteInputReleasedHandle))
      end
    else
      _SP.Logger.LogError("entity_PlayerTutorialStep:OnBegin - InputModule is nil")
    end
  end
  self.PlayerTutorialSystem:OnTutorialStepBegin(self.TutorialStepID, self.TargetStates, self.AllowStates, StepCfg.MonitoringRole)
  if self.WakeUPUIGuideID ~= nil then
    self.PlayerTutorialSystem:StartUIGuideForStep(self, self.WakeUPUIGuideID)
    _SP.Logger.Log("entity_PlayerTutorialStep:OnBegin StartUIGuideForStep " .. tostring(self.TutorialStepID) .. " WakeUPUIGuideID:" .. tostring(self.WakeUPUIGuideID))
  end
  if nil ~= self.BeAttackUIGuideID then
    self.PlayerTutorialSystem:RegisterBeAttackForStep(self)
    _SP.Logger.Log("entity_PlayerTutorialStep:OnBegin RegisterBeAttackForStep stepid:" .. tostring(self.TutorialStepID) .. " BeAttackUIGuideID:" .. tostring(self.BeAttackUIGuideID))
  end
  if nil ~= self.bStartBehaviorTree and not self.bStartBehaviorTreeTriggered and nil == self.StartBehaviorTreeDelay then
    self.bStartBehaviorTreeTriggered = true
    self.PlayerTutorialSystem:StartBehaviorTree(self.bStartBehaviorTree)
  end
end

function entity_PlayerTutorialStep:OnPlayerPreSimulationBeHit(CharacterInstID)
  if not self.bRunOnBegin or self.BeAttackUIGuideID == nil then
    return
  end
  self.PlayerTutorialSystem:UnregisterBeAttackForStep(self)
  _SP.Logger.Log("entity_PlayerTutorialStep:OnPlayerPreSimulationBeHit StartUIGuide StepID=" .. tostring(self.TutorialStepID) .. " UIGuideID=" .. tostring(self.BeAttackUIGuideID) .. " CharacterInstID=" .. tostring(CharacterInstID))
  self.PlayerTutorialSystem:StartUIGuideForStep(self, self.BeAttackUIGuideID)
end

function entity_PlayerTutorialStep:OnTick(DeltaTime)
  if self.bRunOnBegin == false then
    self:OnBegin()
  end
  if self.TimeDilationMoudule and not self.TimeDilationMoudule:IsGamePaused(_SP.CommonDefine.PauseGameReason.NewPlayerGuide) then
    self.StepDuration = self.StepDuration + DeltaTime
  end
  if self.bStartBehaviorTree ~= nil and not self.bStartBehaviorTreeTriggered and nil ~= self.StartBehaviorTreeDelay and self.GlobalTimeModule and self.StepBeginTimestamp then
    local currentTime = self.GlobalTimeModule:GetSPGameTimeInSeconds()
    if currentTime - self.StepBeginTimestamp >= self.StartBehaviorTreeDelay then
      self.bStartBehaviorTreeTriggered = true
      self.PlayerTutorialSystem:StartBehaviorTree(self.bStartBehaviorTree)
    end
  end
end

function entity_PlayerTutorialStep:UnbindCompleteInputHandles()
  local InputModule = self.PlayerTutorialSystem:GetOtherSubModule("InputSystem")
  if InputModule then
    if self.CompleteInputPressedHandle then
      InputModule:UnBindLogicKeyEvent(self.CompleteInputPressedHandle)
    end
    if self.CompleteInputReleasedHandle then
      InputModule:UnBindLogicKeyEvent(self.CompleteInputReleasedHandle)
    end
  end
  self.CompleteInputPressedHandle = nil
  self.CompleteInputReleasedHandle = nil
  self.CompleteInputPressedTimestamp = nil
end

function entity_PlayerTutorialStep:OnReset()
  _SP.Logger.Log("entity_PlayerTutorialStep:OnReset " .. tostring(self.TutorialStepID))
  if self.TutorialStepConfig.BeAttackUIGuideID ~= nil and self.TutorialStepConfig.BeAttackUIGuideID > 0 then
    self.PlayerTutorialSystem:UnregisterBeAttackForStep(self)
  end
  self:UnbindCompleteInputHandles()
  self.bRunOnBegin = false
  self.AchieveTarget = 0
  self.StepDuration = 0.0
  self.AchieveStateTimestamp = nil
  self.StepCompleteTimestamp = nil
  if nil == self.bUIGuideFinished then
    if nil ~= self.WakeUPUIGuideID then
      self.PlayerTutorialSystem:StopUIGuideForStep(self, self.WakeUPUIGuideID)
    end
    if self.BeAttackUIGuideID ~= nil then
      self.PlayerTutorialSystem:StopUIGuideForStep(self, self.BeAttackUIGuideID)
    end
  end
  self.bUIGuideFinished = nil
  if nil ~= self.bStartBehaviorTree and self.bStartBehaviorTreeTriggered then
    self.PlayerTutorialSystem:StartBehaviorTree(not self.bStartBehaviorTree)
  end
  self.bStartBehaviorTreeTriggered = false
end

function entity_PlayerTutorialStep:OnEnd()
  _SP.Logger.Log("entity_PlayerTutorialStep:OnEnd " .. tostring(self.TutorialStepID))
  if self.TutorialStepConfig.BeAttackUIGuideID ~= nil and self.TutorialStepConfig.BeAttackUIGuideID > 0 then
    self.PlayerTutorialSystem:UnregisterBeAttackForStep(self)
  end
  self:UnbindCompleteInputHandles()
  if self.TutorialStepConfig.stopUIGuideWhenStepEnd and nil ~= self.WakeUPUIGuideID then
    self.PlayerTutorialSystem:StopUIGuideForStep(self, self.WakeUPUIGuideID)
  end
end

function entity_PlayerTutorialStep:IsStepFinished()
  if self.TutorialStepConfig.waitUIGuide and self.WakeUPUIGuideID ~= nil and (nil == self.bUIGuideFinished or self.bUIGuideFinished == false) then
    return false
  end
  self.AchieveTarget = 0
  if nil ~= self.TutorialStepConfig.CompleteInput and nil ~= self.TutorialStepConfig.CompletePeriod then
    if nil ~= self.CompleteInputPressedTimestamp then
      if nil == self.GlobalTimeModule then
        _SP.Logger.LogError("entity_PlayerTutorialStep:IsStepFinished() Get [GlobalTimeModule] failed")
        return false
      end
      local elapsed = self.CompleteInputPressedTimestamp - (self.StepBeginTimestamp or 0)
      local achieveTarget = elapsed >= self.TutorialStepConfig.CompletePeriod[1] / 1000 and elapsed <= self.TutorialStepConfig.CompletePeriod[2] / 1000
      self.AchieveTarget = achieveTarget and 1 or 0
    end
  else
    self.AchieveTarget = self.PlayerTutorialSystem:IsTutorialStepFinished(self.TutorialStepID) and 1 or 0
  end
  if nil ~= self.TutorialStepConfig.KeepStateTime then
    if 1 == self.AchieveTarget then
      if nil ~= self.TutorialStepConfig.LogicKey and nil == self.PlayerTutorialSystem:GetLogicKeyPressedTimestamp(self.TutorialStepConfig.LogicKey) then
        self.AchieveStateTimestamp = nil
        self.AchieveTarget = 0
        return false
      end
      if nil == self.GlobalTimeModule then
        _SP.Logger.LogError("entity_PlayerTutorialStep:IsStepFinished() Get [GlobalTimeModule] failed")
        self.AchieveTarget = 0
        return false
      end
      if nil == self.AchieveStateTimestamp then
        self.AchieveStateTimestamp = self.GlobalTimeModule:GetSPGameTimeInSeconds()
        _SP.Logger.Log("entity_PlayerTutorialStep:IsStepFinished AchieveStateTimestamp " .. tostring(self.AchieveStateTimestamp))
      end
      local currentTime = self.GlobalTimeModule:GetSPGameTimeInSeconds()
      if currentTime - self.AchieveStateTimestamp >= self.TutorialStepConfig.KeepStateTime / 1000 then
        _SP.Logger.Log(string.format("entity_PlayerTutorialStep:IsStepFinished enought hold time AchieveStateTimestamp %s currentTime %s holdingTime %s keepStateTime %s", tostring(self.AchieveStateTimestamp), tostring(currentTime), tostring(currentTime - self.AchieveStateTimestamp), tostring(self.TutorialStepConfig.KeepStateTime / 1000)))
      else
        self.AchieveTarget = 0
      end
    else
      self.AchieveStateTimestamp = nil
      self.AchieveTarget = 0
    end
  end
  return 1 == self.AchieveTarget
end

function entity_PlayerTutorialStep:IsDelayEndOver()
  if 0 == self.DelayEndTime then
    return true
  end
  if self.GlobalTimeModule == nil then
    _SP.Logger.LogError("entity_PlayerTutorialStep:IsDelayEndOver() Get [GlobalTimeModule] failed")
    return true
  end
  if nil == self.StepCompleteTimestamp then
    self.StepCompleteTimestamp = self.GlobalTimeModule:GetSPGameTimeInSeconds()
    _SP.Logger.Log("entity_PlayerTutorialStep:IsDelayEndOver StepCompleteTimestamp " .. tostring(self.StepCompleteTimestamp))
  end
  return self.GlobalTimeModule:GetSPGameTimeInSeconds() - self.StepCompleteTimestamp >= self.DelayEndTime
end

function entity_PlayerTutorialStep:NeedDelayEnd()
  return self.DelayEndTime and self.DelayEndTime > 0
end

function entity_PlayerTutorialStep:IsStepNotAllowed()
  return self.AllowStates:Length() > 0 and not self.PlayerTutorialSystem:IsTutorialStepAllowed(self.TutorialStepID)
end

function entity_PlayerTutorialStep:IsTimeOut()
  return self.timelimit ~= nil and self.StepDuration >= self.timelimit
end

function entity_PlayerTutorialStep:IsStepFailed()
  local isNotAllowed = self:IsStepNotAllowed()
  local isTimeOut = self:IsTimeOut()
  local isFailed = isNotAllowed or isTimeOut
  if isFailed then
    self.AchieveTarget = -1
  end
  return isFailed, isNotAllowed, isTimeOut
end

return entity_PlayerTutorialStep
