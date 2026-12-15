local entity_GameplayStageBase = require("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_GameplayStageBase")
local entity_ActionCombatStage = require("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ActionCombatStage")
local entity_BishopStatueStage2 = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ActionCombatStage")

function entity_BishopStatueStage2:OnStageInit()
  entity_GameplayStageBase.OnStageInit(self)
  self.CppStage = UE.NewObject(UE.USPBishopStatueStage2, self.Owner.UEBattleField)
  if self.CppStage ~= nil then
    self.CppStage.StageLoader = self.StageLoader
    self.CppStage:OnStageInit()
  else
    _SP.Logger.LogError(self:GetStageLogPrefix() .. " OnStageInit: Failed to create CppStage")
  end
end

function entity_BishopStatueStage2:OnStagePreStart()
  entity_GameplayStageBase.OnStagePreStart(self)
  if self.CppStage ~= nil then
    self.CppStage:OnStagePreStart(self.Owner.UEBattleField)
  end
  self:OnBishopStatueStage2PreStart()
end

function entity_BishopStatueStage2:OnStageSequenceEnd()
  self:OnStageStart()
end

function entity_BishopStatueStage2:OnStagePreEnd()
  entity_GameplayStageBase.OnStagePreEnd(self)
  self:OnBishopStatueStage2PreEnd()
end

function entity_BishopStatueStage2:OnBishopStatueStage2PreStart()
  if self.StageLoader == nil then
    _SP.Logger.LogError("entity_BishopStatueStage2:OnBishopStatueStage2PreStart stageLoader is nil")
    return
  end
  _SP.Logger.Log(string.format("entity_BishopStatueStage2:OnBishopStatueStage2PreStart LevelID=%d BattleAreaID=%d BattleFieldID=%d", self.StageLoader.LevelID, self.StageLoader.BattleAreaID, self.StageLoader.BattleFieldID))
  self.bBishopStatueBattleAreaReady = false
  self.bBishopStatueFirstScenarioFinished = false
  self.BishopStatueLoopScenarioSwitcherHandle = nil
  local worldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if nil ~= worldRegionModule and self.StageLoader.LevelID > 0 then
    worldRegionModule:RequestExternalLILoad(self.StageLoader.LevelID)
    self.BishopStatueLILoadBindID = worldRegionModule:RegisterExternalLILoadCompleted(self, self.OnBishopStatueLILoadCompleted)
  else
    _SP.Logger.LogError("entity_BishopStatueStage2:OnBishopStatueStage2PreStart WorldRegionModule is nil[" .. tostring(nil ~= worldRegionModule) .. "] or LevelID invalid[" .. tostring(self.StageLoader.LevelID) .. "]")
    return
  end
  if self.StageLoader.FirstScenarioID > 0 then
    local scenarioSystem = self:GetScenarioSystem()
    if nil ~= scenarioSystem then
      self.BishopStatueFirstScenarioPlayOverHandle = scenarioSystem.MultiCastDelegate_OnScenarioPlayOver:Register(self, self.OnBishopStatueFirstScenarioEnd)
      local playerParams = scenarioSystem.GetPlayerParams()
      playerParams.ScenarioInstanceIDs = {
        self.StageLoader.FirstScenarioID
      }
      playerParams.PlayReason = "BishopStatueStage2FirstScenario"
      scenarioSystem:ControllerPlay(playerParams)
    end
  end
end

function entity_BishopStatueStage2:OnBishopStatueLILoadCompleted(SubLevelID)
  local stageLoader = self.StageLoader
  if nil == stageLoader then
    return
  end
  if SubLevelID ~= stageLoader.LevelID then
    return
  end
  local worldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if nil ~= worldRegionModule and nil ~= self.BishopStatueLILoadBindID then
    worldRegionModule:UnregisterExternalLILoadCompleted(self.BishopStatueLILoadBindID)
    self.BishopStatueLILoadBindID = nil
  end
  _SP.Logger.Log(string.format("entity_BishopStatueStage2:OnBishopStatueLILoadCompleted SubLevelID=%d", SubLevelID))
  local transmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= transmitModule then
    self.BishopStatueTransmitBindID = transmitModule:RegisterOnTransmitFinishWithData(self, self.OnBishopStatueTransmitFinish)
    transmitModule:DirectlyTransmit(stageLoader.TransferBattlePlace)
  else
    _SP.Logger.LogError("entity_BishopStatueStage2:OnBishopStatueLILoadCompleted TransmitSystem not found")
  end
end

function entity_BishopStatueStage2:OnBishopStatueTransmitFinish(data)
  local stageLoader = self.StageLoader
  if nil == stageLoader then
    return
  end
  local transmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= transmitModule and nil ~= self.BishopStatueTransmitBindID then
    transmitModule:UnRegisterOnTransmitFinishWithData(self.BishopStatueTransmitBindID)
    self.BishopStatueTransmitBindID = nil
  end
  _SP.Logger.Log("entity_BishopStatueStage2:OnBishopStatueTransmitFinish")
  local currentBattleAreaID = stageLoader.BattleAreaID
  local currentBattleFieldID = stageLoader.BattleFieldID
  if currentBattleAreaID > 0 and currentBattleFieldID > 0 then
    local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= BattleAreaSystem then
      local callback = {
        func = self.OnBishopStatueBattleAreaSwitchFinish,
        object = self,
        TargetID = currentBattleAreaID
      }
      BattleAreaSystem:CreateBattleAreaForDungeon(currentBattleAreaID, currentBattleFieldID, callback)
    end
  end
end

function entity_BishopStatueStage2:GetScenarioSystem()
  local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  if nil == scenarioModule then
    return nil
  end
  return scenarioModule:GetSubModuleSystem("ScenarioSys")
end

function entity_BishopStatueStage2:OnBishopStatueBattleAreaSwitchFinish(BattleAreaID)
  _SP.Logger.Log(string.format("entity_BishopStatueStage2:OnBishopStatueBattleAreaSwitchFinish BattleAreaID:%d", BattleAreaID))
  local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaSystem then
    local BattleAreaParam = UE.FSPGameBattleAreaParam()
    if nil ~= self.Owner and nil ~= self.Owner.BattleFieldSystem and nil ~= self.Owner.BattleFieldSystem.CachedBattleAreaParam then
      BattleAreaParam = self.Owner.BattleFieldSystem.CachedBattleAreaParam
    end
    BattleAreaParam.StartBattleImmediately = false
    BattleAreaSystem:StartBattleAreaWithParam(BattleAreaID, BattleAreaParam)
  end
  self.bBishopStatueBattleAreaReady = true
  if self.bBishopStatueFirstScenarioFinished then
    if nil ~= self.BishopStatueLoopScenarioSwitcherHandle then
      local scenarioSystem = self:GetScenarioSystem()
      if nil ~= scenarioSystem then
        scenarioSystem:StopCurrent()
      end
      self.BishopStatueLoopScenarioSwitcherHandle = nil
    end
    self:OnBishopStatueStage2Ready()
  end
end

function entity_BishopStatueStage2:OnBishopStatueFirstScenarioEnd()
  _SP.Logger.Log("entity_BishopStatueStage2:OnBishopStatueFirstScenarioEnd")
  if self.BishopStatueFirstScenarioPlayOverHandle ~= nil then
    local scenarioSystem = self:GetScenarioSystem()
    if nil ~= scenarioSystem then
      scenarioSystem.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.BishopStatueFirstScenarioPlayOverHandle)
    end
    self.BishopStatueFirstScenarioPlayOverHandle = nil
  end
  self.bBishopStatueFirstScenarioFinished = true
  if self.bBishopStatueBattleAreaReady then
    self:OnBishopStatueStage2Ready()
  else
    local stageLoader = self.StageLoader
    if nil ~= stageLoader and stageLoader.LoopScenarioID > 0 then
      local scenarioSystem = self:GetScenarioSystem()
      if nil ~= scenarioSystem then
        local playerParams = scenarioSystem.GetPlayerParams()
        playerParams.ScenarioInstanceIDs = {
          stageLoader.LoopScenarioID
        }
        playerParams.PlayReason = "BishopStatueStage2LoopScenario"
        self.BishopStatueLoopScenarioSwitcherHandle = scenarioSystem:ControllerPlay(playerParams)
      end
    end
  end
end

function entity_BishopStatueStage2:OnBishopStatueStage2Ready()
  _SP.Logger.Log("entity_BishopStatueStage2:OnBishopStatueStage2Ready")
  local stageLoader = self.StageLoader
  if nil == stageLoader then
    return
  end
  if nil ~= self.Owner.BattleFieldSystem then
    self.Owner.BattleFieldSystem.bIsPlayingGameplayStageScenario = true
  end
  if stageLoader.EnterBattleScenarioID > 0 then
    self.bIsPlayingGameplayStageScenario = true
    local scenarioSystem = self:GetScenarioSystem()
    if nil ~= scenarioSystem then
      local playerParams = scenarioSystem.GetPlayerParams()
      playerParams.ScenarioInstanceIDs = {
        stageLoader.EnterBattleScenarioID
      }
      playerParams.PlayReason = "BishopStatueStage2EnterBattle"
      scenarioSystem:ControllerPlay(playerParams)
    end
  end
  self.bBishopStatueBattleAreaReady = nil
  self.bBishopStatueFirstScenarioFinished = nil
  self.BishopStatueLoopScenarioSwitcherHandle = nil
end

function entity_BishopStatueStage2:OnBishopStatueStage2PreEnd()
  if self.StageLoader == nil then
    _SP.Logger.LogError("entity_BishopStatueStage2:OnBishopStatueStage2PreEnd stageLoader is nil")
    return
  end
  _SP.Logger.Log(string.format("entity_BishopStatueStage2:OnBishopStatueStage2PreEnd FadeInTime=%.2f FadeOutTime=%.2f", self.StageLoader.FadeInTime, self.StageLoader.FadeOutTime))
  self.BishopStatuePreEndStageLoader = self.StageLoader
  self.BishopStatueBlackScreenElapsed = 0.0
  self.bBishopStatueWaitingFadeIn = true
  local fadeInTime = self.StageLoader.FadeInTime
  self.BishopStatueBlackScreenTransitionID = _SP.UIManager:StartTransition(1, fadeInTime, "BishopStatueStage2:PreEndFadeIn")
  self.BishopStatueBlackScreenFadeInTime = fadeInTime
end

function entity_BishopStatueStage2:OnStagePreEndTick(DeltaSeconds)
  if not self.bBishopStatueWaitingFadeIn then
    return
  end
  self.BishopStatueBlackScreenElapsed = self.BishopStatueBlackScreenElapsed + DeltaSeconds
  if self.BishopStatueBlackScreenElapsed >= self.BishopStatueBlackScreenFadeInTime then
    self.bBishopStatueWaitingFadeIn = false
    self:OnBishopStatueBlackScreenFadeInComplete()
  end
end

function entity_BishopStatueStage2:OnBishopStatueBlackScreenFadeInComplete()
  _SP.Logger.Log("entity_BishopStatueStage2:OnBishopStatueBlackScreenFadeInComplete")
  local stageLoader = self.BishopStatuePreEndStageLoader
  if nil == stageLoader then
    return
  end
  local battleAreaModule = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil == battleAreaModule then
    _SP.Logger.LogError("entity_BishopStatueStage2:OnBishopStatueBlackScreenFadeInComplete BattleAreaSubModule not found")
  else
    battleAreaModule:NotifyBattleFinishChangeState()
  end
  local instanceModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceSystemModule")
  if nil ~= instanceModule then
    instanceModule:SetForceWPLevelStreamingFlag(true)
  else
    _SP.Logger.LogError("entity_BishopStatueStage2:OnBishopStatueBlackScreenFadeInComplete InstanceSystemModule not found")
  end
  local transmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= transmitModule then
    self.BishopStatuePreEndTransmitBindID = transmitModule:RegisterOnTransmitFinishWithData(self, self.OnBishopStatuePreEndTransmitFinish)
    transmitModule:DirectlyTransmit(stageLoader.TransferBack)
  else
    _SP.Logger.LogError("entity_BishopStatueStage2:OnBishopStatueBlackScreenFadeInComplete TransmitSystem not found")
  end
end

function entity_BishopStatueStage2:OnBishopStatuePreEndTransmitFinish(data)
  _SP.Logger.Log("entity_BishopStatueStage2:OnBishopStatuePreEndTransmitFinish")
  local transmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= transmitModule and nil ~= self.BishopStatuePreEndTransmitBindID then
    transmitModule:UnRegisterOnTransmitFinishWithData(self.BishopStatuePreEndTransmitBindID)
    self.BishopStatuePreEndTransmitBindID = nil
  end
  local instanceModule = _SP.ModuleManager.CurrentModule:GetSubModule("InstanceSystemModule")
  if nil ~= instanceModule then
    instanceModule:SetForceWPLevelStreamingFlag(false)
  else
    _SP.Logger.LogError("entity_BishopStatueStage2:OnBishopStatuePreEndTransmitFinish InstanceSystemModule not found")
  end
  local stageLoader = self.BishopStatuePreEndStageLoader
  if nil == stageLoader then
    _SP.Logger.LogError("entity_BishopStatueStage2:OnBishopStatuePreEndTransmitFinish StageLoader not found")
    return
  end
  local worldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if nil ~= worldRegionModule and stageLoader.LevelID > 0 then
    worldRegionModule:RequestExternalLIUnload(stageLoader.LevelID)
  end
  if nil ~= self.BishopStatueBlackScreenTransitionID then
    local fadeOutTime = nil ~= stageLoader and stageLoader.FadeOutTime or 0.5
    _SP.UIManager:EndTransition(self.BishopStatueBlackScreenTransitionID, fadeOutTime, "BishopStatueStage2:PreEndFadeOut")
    self.BishopStatueBlackScreenTransitionID = nil
  end
  self.BishopStatuePreEndStageLoader = nil
  self.BishopStatueBlackScreenElapsed = nil
  self.BishopStatueBlackScreenFadeInTime = nil
  self.bBishopStatueWaitingFadeIn = nil
  self:OnStageEnd()
end

function entity_BishopStatueStage2:ClearBishopStatueState()
  if self.BishopStatueLILoadBindID ~= nil then
    local worldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
    if nil ~= worldRegionModule then
      worldRegionModule:UnregisterExternalLILoadCompleted(self.BishopStatueLILoadBindID)
    end
    self.BishopStatueLILoadBindID = nil
  end
  if nil ~= self.BishopStatueTransmitBindID then
    local transmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
    if nil ~= transmitModule then
      transmitModule:UnRegisterOnTransmitFinishWithData(self.BishopStatueTransmitBindID)
    end
    self.BishopStatueTransmitBindID = nil
  end
  if nil ~= self.BishopStatuePreEndTransmitBindID then
    local transmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
    if nil ~= transmitModule then
      transmitModule:UnRegisterOnTransmitFinishWithData(self.BishopStatuePreEndTransmitBindID)
    end
    self.BishopStatuePreEndTransmitBindID = nil
  end
  if nil ~= self.BishopStatueBlackScreenTransitionID then
    _SP.UIManager:EndTransition(self.BishopStatueBlackScreenTransitionID, nil, "BishopStatueStage2:ForceEnd")
    self.BishopStatueBlackScreenTransitionID = nil
  end
  if nil ~= self.BishopStatueFirstScenarioPlayOverHandle then
    local scenarioSystem = self:GetScenarioSystem()
    if nil ~= scenarioSystem then
      scenarioSystem.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.BishopStatueFirstScenarioPlayOverHandle)
    end
    self.BishopStatueFirstScenarioPlayOverHandle = nil
  end
  self.BishopStatueStageLoader = nil
  self.bBishopStatueBattleAreaReady = nil
  self.bBishopStatueFirstScenarioFinished = nil
  self.BishopStatueLoopScenarioSwitcherHandle = nil
  self.BishopStatuePreEndStageLoader = nil
  self.BishopStatueBlackScreenElapsed = nil
  self.BishopStatueBlackScreenFadeInTime = nil
  self.bBishopStatueWaitingFadeIn = nil
end

return entity_BishopStatueStage2
