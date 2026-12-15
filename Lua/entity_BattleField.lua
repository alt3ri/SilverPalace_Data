local entity_BattleField = {
  BattleFieldID = 0,
  BattleLevelID = 0,
  BattleFieldSystem = nil,
  BattleFieldType = 0,
  BattleFieldSubType = 0,
  BattleFieldConfig = nil,
  IsMultiStage = false,
  GameplayStages = nil,
  CurrentStageIndex = 0,
  UEBattleField = nil
}

function entity_BattleField:OnTick_Base(DeltaTime)
  self:OnTick(DeltaTime)
end

function entity_BattleField:OnTick(DeltaTime)
  if not self.IsMultiStage or self.GameplayStages == nil or nil == self.UEBattleField then
    return
  end
  if self.CurrentStageIndex < 1 or self.CurrentStageIndex > #self.GameplayStages then
    return
  end
  local currentStage = self.GameplayStages[self.CurrentStageIndex]
  if nil == currentStage then
    return
  end
  local state = currentStage.StageState
  if state == UE.ESPGameplayStageState.Init then
    currentStage:OnStagePreStart()
  elseif state == UE.ESPGameplayStageState.Running then
    currentStage:OnStageTick(DeltaTime)
  elseif state == UE.ESPGameplayStageState.PreEnd then
    currentStage:OnStagePreEndTick(DeltaTime)
  elseif state == UE.ESPGameplayStageState.End then
    self.CurrentStageIndex = self.CurrentStageIndex + 1
    self.UEBattleField.CurrentStageIndex = self.CurrentStageIndex - 1
    if self.CurrentStageIndex > #self.GameplayStages then
      self.UEBattleField:OnBattleFieldFinish()
    end
  end
end

function entity_BattleField:StartBattleField_Base()
  self:InitializeBattleFieldData()
  self:StartBattleField()
end

function entity_BattleField:StartBattleField()
end

function entity_BattleField:OnBattleFieldFinish_Base()
  self:OnBattleFieldFinish()
end

function entity_BattleField:OnBattleFieldEnd_Base()
  if self.IsMultiStage and self.GameplayStages ~= nil then
    local currentStage = self.GameplayStages[self.CurrentStageIndex]
    if nil ~= currentStage and currentStage.StageState ~= UE.ESPGameplayStageState.End then
      _SP.Logger.Log("[entity_BattleField] OnBattleFieldEnd_Base: End current stage, CurrentStageIndex=" .. tostring(self.CurrentStageIndex))
      currentStage:OnStageEnd()
    end
  end
  self:UnInitializeBattleFieldData()
  self:OnBattleFieldEnd()
  self.BattleFieldSystem = nil
  self.UEBattleField = nil
  self.GameplayStages = nil
end

function entity_BattleField:InitializeBattleFieldData()
end

function entity_BattleField:UnInitializeBattleFieldData()
end

function entity_BattleField:OnBattleFieldFinish()
  _SP.Logger.Log("[entity_BattleField] OnBattleFieldFinish: BattleFieldID=" .. tostring(self.BattleFieldID))
end

function entity_BattleField:OnBattleFieldEnd()
  _SP.Logger.Log("[entity_BattleField] OnBattleFieldEnd: BattleFieldID=" .. tostring(self.BattleFieldID))
end

function entity_BattleField:OnSequenceEnd()
  if not self.IsMultiStage then
    return
  end
  if self.CurrentStageIndex < 1 or self.CurrentStageIndex > #self.GameplayStages then
    return
  end
  local currentStage = self.GameplayStages[self.CurrentStageIndex]
  if nil == currentStage then
    return
  end
  if nil ~= currentStage.OnStageSequenceEnd then
    currentStage:OnStageSequenceEnd()
  else
    _SP.Logger.LogError("[entity_BattleField] OnSequenceEnd: CurrentStage.OnStageSequenceEnd is nil")
  end
end

function entity_BattleField:SwitchCurrentStageState(newState)
  if not self.IsMultiStage then
    return
  end
  if self.CurrentStageIndex < 1 or self.CurrentStageIndex > #self.GameplayStages then
    return
  end
  local currentStage = self.GameplayStages[self.CurrentStageIndex]
  if nil == currentStage then
    return
  end
  local state = currentStage.StageState
  if state == newState then
    return
  end
  if newState == UE.ESPGameplayStageState.PreEnd then
    currentStage:OnStagePreEnd()
  elseif newState == UE.ESPGameplayStageState.End then
    currentStage:OnStageEnd()
  else
    _SP.Logger.LogError("[entity_BattleField] SwitchCurrentStageState: CurrentStage.StageState is not PreEnd or End")
  end
end

function entity_BattleField:CreateStage(loader)
  local stageType = loader:GetStageType()
  local stage
  if stageType == UE.ESPBattleGameplayStageType.ActionCombat then
    stage = self.BattleFieldSystem.StageClasses.ActionCombat.New()
  elseif stageType == UE.ESPBattleGameplayStageType.CoverShooting then
    stage = self.BattleFieldSystem.StageClasses.CoverShooting.New()
  elseif stageType == UE.ESPBattleGameplayStageType.ScenarioToActionCombat then
    stage = self.BattleFieldSystem.StageClasses.ScenarioToActionCombat.New()
  elseif stageType == UE.ESPBattleGameplayStageType.ScenarioToCoverShooting then
    stage = self.BattleFieldSystem.StageClasses.ScenarioToCoverShooting.New()
  elseif stageType == UE.ESPBattleGameplayStageType.CoverShooting2 then
    stage = self.BattleFieldSystem.StageClasses.CoverShooting2.New()
  elseif stageType == UE.ESPBattleGameplayStageType.BishopStatueStage2 then
    stage = self.BattleFieldSystem.StageClasses.BishopStatueStage2.New()
  elseif stageType == UE.ESPBattleGameplayStageType.ScenarioInActionCombat then
    stage = self.BattleFieldSystem.StageClasses.ScenarioInActionCombat.New()
  end
  if nil ~= stage then
    stage.StageLoader = loader
    stage.Owner = self
  end
  return stage
end

function entity_BattleField:OnInit()
  if not self.IsMultiStage then
    return
  end
  if self.BattleFieldSystem == nil then
    _SP.Logger.LogError("[entity_BattleField] OnInit: BattleFieldSystem is nil")
    return
  end
  self.UEBattleField = self.BattleFieldSystem.UEBattleFieldSystem:GetCurrentBattleField()
  if nil == self.UEBattleField then
    _SP.Logger.LogError("[entity_BattleField] OnInit: UEBattleField is nil")
    return
  end
  local config = self.UEBattleField:GetStoredBattleFieldConfig()
  if nil == config then
    _SP.Logger.LogError("[entity_BattleField] OnInit: StoredBattleFieldConfig is nil")
    return
  end
  if nil == config.Stages then
    _SP.Logger.LogError("[entity_BattleField] OnInit: StoredBattleFieldConfig.Stage is nil")
    return
  end
  self.GameplayStages = {}
  self.CurrentStageIndex = 1
  local stages = config.Stages
  for i = 1, stages:Length() do
    local loader = stages:Get(i)
    if nil ~= loader then
      local luaStage = self:CreateStage(loader)
      if nil ~= luaStage then
        luaStage.StageIndex = i
        luaStage:OnStageInit()
        if nil ~= luaStage.CppStage then
          self.UEBattleField.GameplayStages:Add(luaStage.CppStage)
        end
        table.insert(self.GameplayStages, luaStage)
      end
    end
  end
  _SP.Logger.Log("[entity_BattleField] OnInit: created " .. tostring(#self.GameplayStages) .. " GameplayStages")
end

function entity_BattleField:RegisterBattleHealthChangeDelegate(luaobj, callback)
end

function entity_BattleField:UnRegisterBattleHealthChangeDelegate(InEventID)
end

function entity_BattleField:IsShootingBattleField()
  if not self.IsMultiStage or self.GameplayStages == nil or #self.GameplayStages <= 0 then
    return false
  end
  local StageClasses = nil ~= self.BattleFieldSystem and self.BattleFieldSystem.StageClasses or nil
  if nil == StageClasses then
    return false
  end
  local CoverShootingStageClass = StageClasses.CoverShooting
  local CoverShootingStage2Class = StageClasses.CoverShooting2
  if nil == CoverShootingStageClass and nil == CoverShootingStage2Class then
    return false
  end
  for _, stage in ipairs(self.GameplayStages) do
    if nil ~= stage then
      local StageClass = getmetatable(stage)
      if nil ~= CoverShootingStageClass and StageClass == CoverShootingStageClass or nil ~= CoverShootingStage2Class and StageClass == CoverShootingStage2Class then
        return true
      end
    end
  end
  return false
end

return entity_BattleField
