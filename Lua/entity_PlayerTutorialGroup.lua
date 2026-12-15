local entity_PlayerTutorialGroup = {
  TutorialGroupID = 0,
  TutorialGroupIndex = 0,
  TutorialGroupConfig = nil,
  TutorialStepList = nil,
  bRunOnBegin = false,
  GroupDuration = 0.0,
  TutorialStepIndex = 0,
  bIsFinished = false
}

function entity_PlayerTutorialGroup:InitWithConfig(GroupID, GroupCfg, PlayerTutorialSystem)
  self.TutorialGroupID = GroupID
  self.TutorialGroupConfig = GroupCfg
  if nil == PlayerTutorialSystem then
    _SP.Logger.LogError("entity_PlayerTutorialGroup:InitWithConfig PlayerTutorialSystem is nil, GroupID=" .. tostring(GroupID))
    return
  end
  self.PlayerTutorialSystem = PlayerTutorialSystem
  self.GlobalTimeModule = self.PlayerTutorialSystem:GetOtherSubModule("GlobalTime")
  if not self.GlobalTimeModule then
    _SP.Logger.LogError("entity_PlayerTutorialGroup:InitWithConfig Get [GlobalTime] failed, GroupID=" .. tostring(GroupID))
  end
  self.TutorialStepList = {}
  self.TutorialStepCount = 0
  if nil ~= GroupCfg.DelayStartTime and GroupCfg.DelayStartTime > 0 then
    self.DelayStartTime = GroupCfg.DelayStartTime / 1000
  end
  if nil ~= GroupCfg.DelayEndTime and GroupCfg.DelayEndTime > 0 then
    self.DelayEndTime = GroupCfg.DelayEndTime / 1000
  end
  if nil ~= GroupCfg.BlockInputList then
    self.BlockInputList = _SP.SPUtil.split(GroupCfg.BlockInputList, "#")
  end
  if nil ~= GroupCfg.DepotSetting then
    self.DepotSetting = UE.TArray(UE.FSPPlayerTutorialDepotSetting())
    if 0 ~= #GroupCfg.DepotSetting % 4 then
      _SP.Logger.LogError("entity_PlayerTutorialGroup:InitWithConfig Invalid DepotSetting format, GroupID=" .. tostring(GroupID))
      PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\231\187\132\233\133\141\231\189\174\233\148\153\232\175\175, GroupID=" .. tostring(GroupID))
      return
    end
    for i = 1, #GroupCfg.DepotSetting, 4 do
      local DepotInfo = UE.FSPPlayerTutorialDepotSetting()
      DepotInfo.PawnID = tonumber(GroupCfg.DepotSetting[i])
      DepotInfo.WeaponIndex = tonumber(GroupCfg.DepotSetting[i + 1])
      DepotInfo.DepotId = tonumber(GroupCfg.DepotSetting[i + 2])
      DepotInfo.DepotEnergy = tonumber(GroupCfg.DepotSetting[i + 3])
      self.DepotSetting:Add(DepotInfo)
    end
  end
  if nil ~= GroupCfg.TemporalSetting then
    self.TemporalSetting = UE.TArray(UE.FSPPlayerTutorialTemporalSetting())
    if 0 ~= #GroupCfg.TemporalSetting % 3 then
      _SP.Logger.LogError("entity_PlayerTutorialGroup:InitWithConfig Invalid TemporalSetting format, GroupID=" .. tostring(GroupID))
      PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\231\187\132\233\133\141\231\189\174\233\148\153\232\175\175, GroupID=" .. tostring(GroupID))
      return
    end
    for i = 1, #GroupCfg.TemporalSetting, 3 do
      local TemporalInfo = UE.FSPPlayerTutorialTemporalSetting()
      TemporalInfo.PawnID = tonumber(GroupCfg.TemporalSetting[i])
      TemporalInfo.ElementType = tonumber(GroupCfg.TemporalSetting[i + 1])
      TemporalInfo.TemporalEnergy = tonumber(GroupCfg.TemporalSetting[i + 2])
      self.TemporalSetting:Add(TemporalInfo)
    end
  end
  if nil ~= GroupCfg.UltimateSetting then
    self.UltimateSetting = UE.TArray(UE.FSPPlayerTutorialUltimateSetting())
    if 0 ~= #GroupCfg.UltimateSetting % 2 then
      _SP.Logger.LogError("entity_PlayerTutorialGroup:InitWithConfig Invalid UltimateSetting format, GroupID=" .. tostring(GroupID))
      PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\231\187\132\233\133\141\231\189\174\233\148\153\232\175\175, GroupID=" .. tostring(GroupID))
      return
    end
    for i = 1, #GroupCfg.UltimateSetting, 2 do
      local UltimateInfo = UE.FSPPlayerTutorialUltimateSetting()
      UltimateInfo.PawnID = tonumber(GroupCfg.UltimateSetting[i])
      UltimateInfo.UltimateEnergyPercent = tonumber(GroupCfg.UltimateSetting[i + 1]) / 100
      self.UltimateSetting:Add(UltimateInfo)
    end
  end
  if nil ~= GroupCfg.AddBuffList then
    self.AddBuffList = UE.TArray(UE.FSPPlayerTutorialBuffSetting())
    if 0 ~= #GroupCfg.AddBuffList % 3 then
      _SP.Logger.LogError("entity_PlayerTutorialGroup:InitWithConfig Invalid AddBuffList format, GroupID=" .. tostring(GroupID))
      PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\231\187\132\233\133\141\231\189\174\233\148\153\232\175\175, GroupID=" .. tostring(GroupID))
      return
    end
    for i = 1, #GroupCfg.AddBuffList, 3 do
      local AddBuffInfo = UE.FSPPlayerTutorialBuffSetting()
      AddBuffInfo.PawnID = tonumber(GroupCfg.AddBuffList[i])
      AddBuffInfo.BuffID = tonumber(GroupCfg.AddBuffList[i + 1])
      AddBuffInfo.BuffLevel = tonumber(GroupCfg.AddBuffList[i + 2])
      self.AddBuffList:Add(AddBuffInfo)
    end
  end
  if nil ~= GroupCfg.RemoveBuffList then
    self.RemoveBuffList = UE.TArray(UE.FSPPlayerTutorialBuffSetting())
    if 0 ~= #GroupCfg.RemoveBuffList % 3 then
      _SP.Logger.LogError("entity_PlayerTutorialGroup:InitWithConfig Invalid RemoveBuffList format, GroupID=" .. tostring(GroupID))
      PlayerTutorialSystem:DebugError("\230\149\153\229\173\166\231\187\132\233\133\141\231\189\174\233\148\153\232\175\175, GroupID=" .. tostring(GroupID))
      return
    end
    for i = 1, #GroupCfg.RemoveBuffList, 3 do
      local RemoveBuffInfo = UE.FSPPlayerTutorialBuffSetting()
      RemoveBuffInfo.PawnID = tonumber(GroupCfg.RemoveBuffList[i])
      RemoveBuffInfo.BuffID = tonumber(GroupCfg.RemoveBuffList[i + 1])
      RemoveBuffInfo.BuffLevel = tonumber(GroupCfg.RemoveBuffList[i + 2])
      self.RemoveBuffList:Add(RemoveBuffInfo)
    end
  end
  self.bRunOnBegin = false
  self.GroupDuration = 0.0
  self.TutorialStepIndex = 0
  self.bIsFinished = false
  self.DelayEndCurrentTutorialStep = false
  self.TutorialStepFailDelyTime = PlayerTutorialSystem:GetDefaultTutorialStepFailDelyTime()
end

function entity_PlayerTutorialGroup:HasBlackScreen()
  return self.TutorialGroupConfig ~= nil and self.TutorialGroupConfig.BlackScreen
end

function entity_PlayerTutorialGroup:OnStartPlayerTutorial()
  _SP.Logger.Log("entity_PlayerTutorialGroup:OnStartPlayerTutorial " .. tostring(self.TutorialGroupID))
  self.PlayerTutorialSystem:HidenWidgets(self.TutorialGroupConfig.HidenWidgetList)
  self.PlayerTutorialSystem:BlockInputList(self.BlockInputList)
  self.RunOnStartPlayerTutorial = true
end

function entity_PlayerTutorialGroup:OnBegin()
  _SP.Logger.Log("entity_PlayerTutorialGroup:OnBegin " .. tostring(self.TutorialGroupID))
  self.bRunOnBegin = true
  if self.TutorialGroupConfig ~= nil then
    if true ~= self.RunOnStartPlayerTutorial then
      self.PlayerTutorialSystem:HidenWidgets(self.TutorialGroupConfig.HidenWidgetList)
      self.PlayerTutorialSystem:BlockInputList(self.BlockInputList)
    end
    if nil ~= self.TutorialGroupConfig.ControlledCharacterSwitch and 0 ~= self.TutorialGroupConfig.ControlledCharacterSwitch then
      self.PlayerTutorialSystem:ControlledCharacterSwitch(self.TutorialGroupConfig.ControlledCharacterSwitch)
    end
    if nil ~= self.TutorialGroupConfig.StartBehaviorTree then
      self.PlayerTutorialSystem:StartBehaviorTree(self.TutorialGroupConfig.StartBehaviorTree)
    end
    if nil ~= self.DepotSetting then
      self.PlayerTutorialSystem:DepotSetting(self.DepotSetting)
    end
    if nil ~= self.TemporalSetting then
      self.PlayerTutorialSystem:TemporalSetting(self.TemporalSetting)
    end
    if nil ~= self.UltimateSetting then
      self.PlayerTutorialSystem:UltimateSetting(self.UltimateSetting)
    end
    if nil ~= self.AddBuffList then
      self.PlayerTutorialSystem:AddBuffList(self.AddBuffList)
    end
    if nil ~= self.RemoveBuffList then
      self.PlayerTutorialSystem:RemoveBuffList(self.RemoveBuffList)
    end
    if nil ~= self.TutorialGroupConfig.ActionType then
      if self.TutorialGroupConfig.ActionType == _SP.DataManager.DataEnumTypeConfig.ActionTypeEnum.CommandGuide then
        self.TutorialStepIndex = 1
      elseif self.TutorialGroupConfig.ActionType == _SP.DataManager.DataEnumTypeConfig.ActionTypeEnum.HUDGuide then
        self.PlayerTutorialSystem:StartUIGuideByGroup(self, self.TutorialGroupConfig.UIGuideID)
      end
    end
    local bEnableHardLocked = self.TutorialGroupConfig.EnableHardLocked and true or false
    self.PlayerTutorialSystem:EnableHardLocked(bEnableHardLocked)
  end
end

function entity_PlayerTutorialGroup:OnBlackScreen()
  _SP.Logger.Log("entity_PlayerTutorialGroup:OnBlackScreen " .. tostring(self.TutorialGroupID))
  if self.TutorialGroupConfig ~= nil then
    if 1 ~= self.TutorialGroupIndex and nil ~= self.TutorialGroupConfig.CreateMonster and self.TutorialGroupConfig.CreateMonster > 0 then
      self.PlayerTutorialSystem:CreateMonster(self.TutorialGroupConfig.CreateMonster, self.RecycleMonster or false)
    end
    if self.TutorialGroupConfig.ResetCharacterByAction then
      self.PlayerTutorialSystem:ResetCharacterByAction(self.TutorialGroupConfig.ResetCharacterByAction, self.RecycleMonster or false)
    end
    if self.TutorialGroupConfig.IsresetPosition then
      self.PlayerTutorialSystem:ResetPosition(self.TutorialGroupConfig.IsresetPosition)
    end
    if self.TutorialGroupConfig.ClearSummonedObject then
      self.PlayerTutorialSystem:ClearSummonedObject()
    end
  end
end

function entity_PlayerTutorialGroup:OnReset()
  _SP.Logger.Log("entity_PlayerTutorialGroup:OnReset " .. tostring(self.TutorialGroupID))
  for _, tutorialStep in pairs(self.TutorialStepList) do
    tutorialStep:OnReset()
  end
  if self.TutorialGroupConfig.CreateMonster ~= nil then
    self.RecycleMonster = true
  end
  self.bRunOnBegin = false
  self.GroupDuration = 0.0
  self.DelayStartTime = nil
  self.bIsFinished = false
  self.TutorialStepIndex = 0
  self.DelayEndCurrentTutorialStep = false
  self.StepFailTimestamp = nil
  self.WaitSkillSinceLastFailed = nil
  if self:HasBlackScreen() then
    self.PlayerTutorialSystem:StartBlackScreenForGroup(self)
  end
end

function entity_PlayerTutorialGroup:OnTick(DeltaTime)
  if self.bRunOnBegin == false and self.PlayerTutorialSystem:PlayerIsRunningSkillSinceLastGroupEnd() then
    return
  end
  self.GroupDuration = self.GroupDuration + DeltaTime
  if self.DelayStartTime ~= nil and self.GroupDuration < self.DelayStartTime then
    return
  end
  if self.bRunOnBegin == false then
    self:OnBegin()
    if nil == self.TutorialGroupConfig.ActionType then
      self:OnEnd()
    end
  end
  if self.WaitSkillSinceLastFailed then
    if self.PlayerTutorialSystem:PlayerIsRunningSkillSinceLastFailed() then
      return
    else
      self.WaitSkillSinceLastFailed = nil
    end
  end
  local currentTutorialStep = self.TutorialStepList[self.TutorialStepIndex]
  if nil ~= currentTutorialStep then
    if -1 == currentTutorialStep.AchieveTarget then
      if nil ~= self.GlobalTimeModule then
        if nil == self.StepFailTimestamp then
          _SP.Logger.LogError("entity_PlayerTutorialStep:OnTick() StepFailTimestamp is nil")
          self.StepFailTimestamp = self.GlobalTimeModule:GetSPGameTimeInSeconds()
        end
        local currentTime = self.GlobalTimeModule:GetSPGameTimeInSeconds()
        if currentTime - self.StepFailTimestamp > self.TutorialStepFailDelyTime then
          self:OnReset()
          self.WaitSkillSinceLastFailed = true
        end
      else
        _SP.Logger.LogError("entity_PlayerTutorialStep:OnTick() Get [GlobalTimeModule] failed")
      end
      return
    end
    if self.DelayEndCurrentTutorialStep then
      if currentTutorialStep:IsDelayEndOver() then
        self.DelayEndCurrentTutorialStep = false
        self:NextTutorialStep(currentTutorialStep)
      end
      return
    end
    currentTutorialStep:OnTick(DeltaTime)
    if currentTutorialStep:IsStepFinished() then
      if currentTutorialStep:NeedDelayEnd() then
        self.DelayEndCurrentTutorialStep = true
      else
        self:NextTutorialStep(currentTutorialStep)
      end
    else
      local isFailed, isNotAllowed, isTimeOut = currentTutorialStep:IsStepFailed()
      if isFailed then
        self.PlayerTutorialSystem:OnTutorialStepFailed(currentTutorialStep, isNotAllowed, isTimeOut)
        if nil ~= self.GlobalTimeModule then
          self.StepFailTimestamp = self.GlobalTimeModule:GetSPGameTimeInSeconds()
        else
          _SP.Logger.LogError("entity_PlayerTutorialGroup:OnTick() Get [GlobalTimeModule] failed")
        end
      end
    end
  end
end

function entity_PlayerTutorialGroup:NextTutorialStep(currentTutorialStep)
  if currentTutorialStep then
    currentTutorialStep:OnEnd()
  end
  self.TutorialStepIndex = self.TutorialStepIndex + 1
  if self.TutorialStepIndex > self.TutorialStepCount then
    self:OnEnd()
  end
end

function entity_PlayerTutorialGroup:OnEnd()
  _SP.Logger.Log("entity_PlayerTutorialGroup:OnEnd " .. tostring(self.TutorialGroupID))
  self.bIsFinished = true
  self.GroupDuration = 0.0
  if self.GlobalTimeModule ~= nil then
    self.GroupFinishTimestamp = self.GlobalTimeModule:GetSPGameTimeInSeconds()
  else
    _SP.Logger.LogError("entity_PlayerTutorialGroup:OnEnd() Get [GlobalTimeModule] failed")
  end
  if nil ~= self.PlayerTutorialSystem then
    self.PlayerTutorialSystem:OnTutorialGroupEnd(nil == self.DelayEndTime and self.TutorialGroupConfig.ActionType ~= _SP.DataManager.DataEnumTypeConfig.ActionTypeEnum.HUDGuide)
  end
end

function entity_PlayerTutorialGroup:IsGroupFinished()
  return self.bIsFinished
end

return entity_PlayerTutorialGroup
