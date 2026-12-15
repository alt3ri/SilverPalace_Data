local s_CSM_IP_InteractiveProcessor = {}

function s_CSM_IP_InteractiveProcessor:OnConstruct(InSystem)
  self.OwnerSystem = InSystem
  self.PreStartBattleHandle = nil
  self.PreStartBattleInstanceID = nil
  local InteractiveFunctionType = _SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType
  self.PreloadFunctionLUT = {
    [InteractiveFunctionType.PlayScenario] = s_CSM_IP_InteractiveProcessor.PreloadPlayScenario,
    [InteractiveFunctionType.WantedPoster] = s_CSM_IP_InteractiveProcessor.PreloadWantedPoster,
    [InteractiveFunctionType.StartCaseInspect] = s_CSM_IP_InteractiveProcessor.PreloadCaseInspect
  }
  self.UnloadFunctionLUT = {
    [InteractiveFunctionType.PlayScenario] = s_CSM_IP_InteractiveProcessor.UnloadPlayScenario,
    [InteractiveFunctionType.WantedPoster] = s_CSM_IP_InteractiveProcessor.UnloadWantedPoster,
    [InteractiveFunctionType.StartCaseInspect] = s_CSM_IP_InteractiveProcessor.UnloadCaseInspect
  }
  self.FunctionLUT = {
    [InteractiveFunctionType.EndInteractive] = s_CSM_IP_InteractiveProcessor.EndInteractive,
    [InteractiveFunctionType.PlayScenario] = s_CSM_IP_InteractiveProcessor.PlayScenario,
    [InteractiveFunctionType.OpenShop] = s_CSM_IP_InteractiveProcessor.OpenShop,
    [InteractiveFunctionType.ActivatePuzzle] = s_CSM_IP_InteractiveProcessor.ActivatePuzzle,
    [InteractiveFunctionType.TravelToMap] = s_CSM_IP_InteractiveProcessor.TravelToMap,
    [InteractiveFunctionType.TransmitToID] = s_CSM_IP_InteractiveProcessor.TransmitToID,
    [InteractiveFunctionType.StartBattleArea] = s_CSM_IP_InteractiveProcessor.StartBattleArea,
    [InteractiveFunctionType.StartDungeonBattle] = s_CSM_IP_InteractiveProcessor.StartDungeonBattle,
    [InteractiveFunctionType.EnterMindPalace] = s_CSM_IP_InteractiveProcessor.EnterMindPalace,
    [InteractiveFunctionType.WantedPoster] = s_CSM_IP_InteractiveProcessor.StartWantedPoster,
    [InteractiveFunctionType.HouseRegionOpening] = s_CSM_IP_InteractiveProcessor.OpenHouseRegion,
    [InteractiveFunctionType.OpenCaseBoard] = s_CSM_IP_InteractiveProcessor.OpenCaseBoard,
    [InteractiveFunctionType.SystemJump] = s_CSM_IP_InteractiveProcessor.SystemJump,
    [InteractiveFunctionType.OpenHorseRaceUI] = s_CSM_IP_InteractiveProcessor.OpenHorseRaceUI,
    [InteractiveFunctionType.OpenPhotoSystem] = s_CSM_IP_InteractiveProcessor.OpenPhotoSystem,
    [InteractiveFunctionType.OpenStreetRestoration] = s_CSM_IP_InteractiveProcessor.OpenStreetRestoration,
    [InteractiveFunctionType.OpenCoreCollection] = s_CSM_IP_InteractiveProcessor.OpenCoreCollection,
    [InteractiveFunctionType.WantedPosterUI] = s_CSM_IP_InteractiveProcessor.OpenWantedPosterUI,
    [InteractiveFunctionType.OpenAffinityGift] = s_CSM_IP_InteractiveProcessor.OpenAffinityGift,
    [InteractiveFunctionType.ChangeWorldTimeTo] = s_CSM_IP_InteractiveProcessor.ChangeWorldTimeTo,
    [InteractiveFunctionType.StartStoryGameplay] = s_CSM_IP_InteractiveProcessor.StartStoryGameplay,
    [InteractiveFunctionType.OpenHuntRefreshBoard] = s_CSM_IP_InteractiveProcessor.OpenHuntRefreshBoard,
    [InteractiveFunctionType.AcceptHuntQuest] = s_CSM_IP_InteractiveProcessor.AcceptHuntQuest,
    [InteractiveFunctionType.OpenRealtyShop] = s_CSM_IP_InteractiveProcessor.OpenRealtyShop,
    [InteractiveFunctionType.OpenMailBox] = s_CSM_IP_InteractiveProcessor.OpenMailBox,
    [InteractiveFunctionType.ActivateLanternPlay] = s_CSM_IP_InteractiveProcessor.ActivateLanternPlay,
    [InteractiveFunctionType.StartWorldRepeatableDungeonsBattle] = s_CSM_IP_InteractiveProcessor.StartWorldRepeatableDungeonsBattle,
    [InteractiveFunctionType.StartCharacterTraining] = s_CSM_IP_InteractiveProcessor.StartCharacterTraining,
    [InteractiveFunctionType.StartRealBattle] = s_CSM_IP_InteractiveProcessor.StartRealBattle,
    [InteractiveFunctionType.ExitCharacterTrial] = s_CSM_IP_InteractiveProcessor.ExitCharacterTrial,
    [InteractiveFunctionType.OpenBookUI] = s_CSM_IP_InteractiveProcessor.OpenBookUI,
    [InteractiveFunctionType.EnterRepeatableDungeon] = s_CSM_IP_InteractiveProcessor.EnterRepeatableDungeon,
    [InteractiveFunctionType.StartTestDunegonBattle] = s_CSM_IP_InteractiveProcessor.StartTestDungeonBattle,
    [InteractiveFunctionType.StartCaseInspect] = s_CSM_IP_InteractiveProcessor.StartCaseInspect,
    [InteractiveFunctionType.OpenLockPickingGameplay] = s_CSM_IP_InteractiveProcessor.OpenLockPickingGameplay,
    [InteractiveFunctionType.ToggleHide] = s_CSM_IP_InteractiveProcessor.ToggleHide,
    [InteractiveFunctionType.TriggerPatrolNextPoint] = s_CSM_IP_InteractiveProcessor.TriggerPatrolNextPoint
  }
  self.InteractingConditionLUT = {
    [UE.EInteractingConditionCustomType.Chair] = s_CSM_IP_InteractiveProcessor.IsChairDisabled,
    [UE.EInteractingConditionCustomType.Affinity] = s_CSM_IP_InteractiveProcessor.IsAffinityDisabled,
    [UE.EInteractingConditionCustomType.Romantic] = s_CSM_IP_InteractiveProcessor.IsRomanticDisabled,
    [UE.EInteractingConditionCustomType.HomeDecoration] = s_CSM_IP_InteractiveProcessor.IsHomeDecorationDisabled
  }
end

function s_CSM_IP_InteractiveProcessor:Dispatch(Type, Param1, Param2, InteractingObjectInstanceID, bInInteractiveState, NPCInstanceID)
  local Function = self.FunctionLUT[Type]
  if not Function then
    _SP.Logger.LogError("Invalid function, type: %d", Type)
    return true, false
  end
  return Function(self, Param1, Param2, InteractingObjectInstanceID, bInInteractiveState, NPCInstanceID)
end

function s_CSM_IP_InteractiveProcessor:InvokePreloadInteractive(Type, Param1, Param2)
  local Function = self.PreloadFunctionLUT[Type]
  if Function then
    Function(self, Param1, Param2)
  end
end

function s_CSM_IP_InteractiveProcessor:InvokeUnloadInteractive(Type, Param1, Param2)
  local Function = self.UnloadFunctionLUT[Type]
  if Function then
    Function(self, Param1, Param2)
  end
end

function s_CSM_IP_InteractiveProcessor:CheckDisabledByConditionTypes(InteractingConditionTypes, InteractingObjectInstanceID)
  if nil == InteractingConditionTypes then
    return false
  end
  for _, InteractingConditionType in ipairs(InteractingConditionTypes) do
    if self:IsDisabledByConditionType(InteractingConditionType, InteractingObjectInstanceID) then
      return true
    end
  end
  if 0 == #InteractingConditionTypes then
    return self:IsDefaultDisabled()
  end
  return false
end

function s_CSM_IP_InteractiveProcessor:IsDisabledByConditionType(InteractingConditionType, InteractingObjectInstanceID)
  local Function = self.InteractingConditionLUT[InteractingConditionType]
  if nil == Function then
    return false
  end
  return true == Function(self, InteractingObjectInstanceID)
end

function s_CSM_IP_InteractiveProcessor:IsChairDisabled()
  local Type = _SP.SystemFunctionController.Config.SystemFunctionType.InteractiveCondition_Chair
  local bAvailable = _SP.SystemFunctionController:IsSystemFunctionUnlock(Type) and _SP.SystemFunctionController:IsSystemFunctionEnable(Type)
  return not bAvailable
end

function s_CSM_IP_InteractiveProcessor:IsAffinityDisabled()
  local AffinityModule = self.OwnerSystem:GetOtherSubModule("Affinity")
  return not AffinityModule or not AffinityModule:IsRelyOnUnlocked(311704003)
end

function s_CSM_IP_InteractiveProcessor:IsRomanticDisabled()
  local RomanticDate = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.RomanticDate) and _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.SystemFunctionController.Config.SystemFunctionType.RomanticDate)
  local RomanticDateInteraction = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.RomanticDateInteraction) and _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.SystemFunctionController.Config.SystemFunctionType.RomanticDateInteraction)
  return not RomanticDateInteraction or not RomanticDate
end

function s_CSM_IP_InteractiveProcessor:IsDefaultDisabled()
  local Type = _SP.SystemFunctionController.Config.SystemFunctionType.InteractiveCondition_Default
  local bAvailable = _SP.SystemFunctionController:IsSystemFunctionUnlock(Type) and _SP.SystemFunctionController:IsSystemFunctionEnable(Type)
  return not bAvailable
end

function s_CSM_IP_InteractiveProcessor:IsHomeDecorationDisabled(InteractingObjectInstanceID)
  local HomeDecoration = _SP.ModuleManager:GetSubModule("HomeDecoration")
  if nil == HomeDecoration then
    return false
  end
  return HomeDecoration:IsInteractingObjectDisabled(InteractingObjectInstanceID) == true
end

function s_CSM_IP_InteractiveProcessor:GetScenarioSystem()
  if self.ScenarioSystem ~= nil then
    return self.ScenarioSystem
  end
  local ScenarioSubModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  if ScenarioSubModule then
    self.ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  end
  return self.ScenarioSystem
end

function s_CSM_IP_InteractiveProcessor:GetPuzzleModule()
  if self.PuzzleModule ~= nil then
    return self.PuzzleModule
  end
  self.PuzzleModule = _SP.ModuleManager:GetSubModule("PuzzleModule")
  return self.PuzzleModule
end

function s_CSM_IP_InteractiveProcessor:GetWorldRegionModule()
  if self.WorldRegionModule ~= nil then
    return self.WorldRegionModule
  end
  self.WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  return self.WorldRegionModule
end

function s_CSM_IP_InteractiveProcessor:PreloadPlayScenario(Param1, Param2)
  if not Param1 then
    return
  end
  local ScenarioSystem = self:GetScenarioSystem()
  if nil ~= ScenarioSystem then
    for i, v in ipairs(Param1) do
      local PlayerParams = ScenarioSystem.GetPlayerParams()
      PlayerParams.ScenarioInstanceID = v
      ScenarioSystem:PrepareAssets(PlayerParams)
    end
  end
end

function s_CSM_IP_InteractiveProcessor:PreloadWantedPoster(Param1, Param2)
  local WantedSubModule = _SP.ModuleManager:GetSubModule("WantedPosterGameplay")
  if WantedSubModule then
    WantedSubModule:InteractivePreload(Param1[1], Param2[1])
  else
    _SP.Logger.LogError("s_Common_NormalConversationNPC:InitFunctionPreloadTypeTable, WantedSubModule is nil!")
  end
end

function s_CSM_IP_InteractiveProcessor:UnloadPlayScenario(Param1, Param2)
  local ScenarioSystem = self:GetScenarioSystem()
  if nil ~= ScenarioSystem then
    for i, v in ipairs(Param1) do
      ScenarioSystem:TryUnloadAssets(v)
    end
  end
end

function s_CSM_IP_InteractiveProcessor:UnloadWantedPoster(Param1, Param2)
  local WantedSubModule = _SP.ModuleManager:GetSubModule("WantedPosterGameplay")
  if WantedSubModule then
    WantedSubModule:InteractiveUnload(Param1[1], Param2[1])
  else
    _SP.Logger.LogError("s_Common_NormalConversationNPC:InitFunctionUnloadTypeTable, WantedSubModule is nil!")
  end
end

function s_CSM_IP_InteractiveProcessor:EndInteractive(Param1, Param2, InteractingObjectInstanceID)
  self.OwnerSystem:FinishInteractive(InteractingObjectInstanceID)
  return true
end

function s_CSM_IP_InteractiveProcessor:PlayScenario(Param1, Param2, InteractingObjectInstanceID, bInInteractiveState)
  local PlotHandle = -1
  local Transform
  local InteractingSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    local PlotActorInstanceID = InteractingSubModule:GetInteractingObjectPlotActorInstanceID(InteractingObjectInstanceID)
    if PlotActorInstanceID then
      PlotHandle = PlotActorInstanceID
      Transform = InteractingSubModule:GetInteractingObjectTransform(InteractingObjectInstanceID)
    end
  end
  local ScenarioSystem = self:GetScenarioSystem()
  if nil ~= ScenarioSystem then
    local PlayerParams = ScenarioSystem.GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = Param1
    PlayerParams.LuaObj = self
    if bInInteractiveState then
      function PlayerParams.LuaCallBack()
        self.OwnerSystem:FinishInteractive(InteractingObjectInstanceID)
      end
    end
    PlayerParams.PlayReason = "NormalConversationNPC"
    PlayerParams.PlotActorHandles = {PlotHandle}
    PlayerParams.InteractionTransform = Transform
    PlayerParams.PrepareCompletionTime = 0
    ScenarioSystem:ControllerPlay(PlayerParams)
  end
  return false
end

function s_CSM_IP_InteractiveProcessor:OpenShop(Param1, Param2, InteractingObjectInstanceID)
  local ShopModule = _SP.ModuleManager:GetSubModule("ShopModule")
  if ShopModule then
    local ShopID = tonumber(Param1[1])
    ShopModule:OpenShop(ShopID, InteractingObjectInstanceID)
  end
  return true, true
end

function s_CSM_IP_InteractiveProcessor:OpenRealtyShop(Param1, Param2, InteractingObjectInstanceID)
  _SP.SystemFunctionController:SwitchMutexGroup("RealtyShopUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenShop", {NpcInstanceID = InteractingObjectInstanceID}, false)
  return true, true
end

function s_CSM_IP_InteractiveProcessor:ActivatePuzzle(Param1, Param2, InteractingObjectInstanceID)
  local PuzzleModule = self:GetPuzzleModule()
  if nil ~= PuzzleModule then
    PuzzleModule:ActivatePuzzle(Param1[1])
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:TravelToMap(Param1, Param2, InteractingObjectInstanceID)
  local WorldRegion = self:GetWorldRegionModule()
  if nil ~= WorldRegion then
    WorldRegion:TravelToMap(Param1[1])
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:TransmitToID(Param1, Param2, InteractingObjectInstanceID)
  if nil == Param1 or nil == Param1[1] or "" == Param1[1] then
    _SP.Logger.LogCfgError("C_NormalConversationNPCTable", nil, nil, "s_CSM_IP_InteractiveProcessor:TransmitToID TransmitID is nil, InteractingObjectInstanceID:%s", tostring(InteractingObjectInstanceID))
    return true
  end
  local TransmitID = tonumber(Param1[1])
  if nil == TransmitID then
    _SP.Logger.LogCfgError("C_NormalConversationNPCTable", nil, nil, "s_CSM_IP_InteractiveProcessor:TransmitToID invalid TransmitID:%s, InteractingObjectInstanceID:%s", tostring(Param1[1]), tostring(InteractingObjectInstanceID))
    return true
  end
  local TransmitSystem = self.OwnerSystem:GetOtherSubModule("TransmitSystem")
  if nil == TransmitSystem then
    TransmitSystem = _SP.ModuleManager:GetSubModule("TransmitSystem")
  end
  if nil == TransmitSystem then
    _SP.Logger.LogWarn("s_CSM_IP_InteractiveProcessor:TransmitToID, TransmitSystem not found")
    return true
  end
  local bUseBirdEffect = true
  if nil ~= Param2 and nil ~= Param2[1] and "" ~= Param2[1] then
    bUseBirdEffect = 0 ~= tonumber(Param2[1])
  end
  local opts = {bUseBirdEffect = bUseBirdEffect}
  TransmitSystem:TransmitByID(TransmitID, opts)
  return true
end

function s_CSM_IP_InteractiveProcessor:StartBattleArea(Param1, Param2, InteractingObjectInstanceID)
  local NPCEnterBattleSubModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattleSubModule then
    local BattleOverrideParam = {
      BattleAreaID = Param1[1]
    }
    NPCEnterBattleSubModule:StartBattle(BattleOverrideParam)
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:StartDungeonBattle(Param1, Param2, InteractingObjectInstanceID)
  local DungeonModule = _SP.ModuleManager:GetSubModule("DungeonModule")
  if nil ~= DungeonModule then
    DungeonModule:StartDungeonBattle()
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:EnterMindPalace(Param1, Param2, InteractingObjectInstanceID)
  local CaseModule = _SP.ModuleManager:GetSubModule("CaseModule")
  if nil ~= CaseModule then
    local CaseID = tonumber(Param1[1])
    CaseModule:TravelToCaseMindPalace(CaseID)
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:StartWantedPoster(Param1, Param2, InteractingObjectInstanceID)
  local WantedSubModule = _SP.ModuleManager:GetSubModule("WantedPosterGameplay")
  if WantedSubModule then
    WantedSubModule:StartInteractive(Param1[1], InteractingObjectInstanceID)
  else
    _SP.Logger.LogError("s_Common_NormalConversationNPC:WantedPoster, WantedSubModule is nil!")
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:OpenHouseRegion(Param1, Param2, InteractingObjectInstanceID)
  local HouseRegionSubModule = _SP.ModuleManager:GetSubModule("HouseRegion")
  HouseRegionSubModule:StartOpening(InteractingObjectInstanceID)
  return true
end

function s_CSM_IP_InteractiveProcessor:OpenCaseBoard(Param1, Param2, InteractingObjectInstanceID)
  _SP.SystemFunctionController:SwitchMutexGroup("CaseBoard", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CaseBoard", {}, false)
  return true, true
end

function s_CSM_IP_InteractiveProcessor:SystemJump(Param1, Param2, InteractingObjectInstanceID)
  _SP.SystemFunctionController:ExecuteSystemJump(Param1[1], _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  return true
end

function s_CSM_IP_InteractiveProcessor:OpenHorseRaceUI(Param1, Param2, InteractingObjectInstanceID)
  local HorseRaceSubModule = _SP.ModuleManager:GetSubModule("HorseRace")
  if HorseRaceSubModule then
    HorseRaceSubModule:OnTalkToNPCBehaviour(Param1[1])
  end
  return true, true
end

function s_CSM_IP_InteractiveProcessor:OpenPhotoSystem(Param1, Param2, InteractingObjectInstanceID)
  local PhotoModule = _SP.ModuleManager:GetSubModule("PhotoModule")
  if not PhotoModule then
    return true
  end
  local bOpenSuccess = PhotoModule:StartTaskPhoto(Param1[1])
  return true, bOpenSuccess
end

function s_CSM_IP_InteractiveProcessor:OpenStreetRestoration(Param1)
  local POITaskModule = _SP.ModuleManager:GetSubModule("POITaskModule")
  if POITaskModule then
    POITaskModule:OpenStreetSystemGroup(Param1[1])
  end
  return true, true
end

function s_CSM_IP_InteractiveProcessor:OpenCoreCollection(Param1, Param2, InteractingObjectInstanceID)
  local Param = {
    Type = Param1[1],
    Group = InteractingObjectInstanceID,
    StyleConfigID = Param2[1]
  }
  _SP.SystemFunctionController:SwitchMutexGroup("CoreCollectionSubmitUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "CoreCollectionSubmitUI", Param, false)
  return true, true
end

function s_CSM_IP_InteractiveProcessor:OpenBookUI(Param1, Param2, InteractingObjectInstanceID)
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_UrbanMemory:OnShow_SubClass:UrbanMemory is nil")
    return true
  end
  UrbanMemoryModule:OpenBookUIByBookUIID(Param1[1])
  return true, true
end

function s_CSM_IP_InteractiveProcessor:OpenAffinityGift(Param1, Param2, InteractingObjectInstanceID)
  local AffinitySubModule = _SP.ModuleManager:GetSubModule("Affinity")
  if nil == AffinitySubModule then
    _SP.Logger.LogError(string.format("s_CSM_IP_InteractiveProcessor:OpenAffinityGift, AffinitySubModule is nil, Param1=%s, Param2=%s, InteractingObjectInstanceID=%s", tostring(Param1), tostring(Param2), tostring(InteractingObjectInstanceID)))
    return true
  end
  AffinitySubModule:OpenAffinityGiftUI(Param1[1], InteractingObjectInstanceID)
  return true, true
end

function s_CSM_IP_InteractiveProcessor:OpenWantedPosterUI(Param1, Param2, InteractingObjectInstanceID)
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterEntranceUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {
    WantedMode = tonumber(Param1[1]),
    WantedGroup = tonumber(Param2[1]),
    NPCID = InteractingObjectInstanceID
  }, false)
  return true, true
end

function s_CSM_IP_InteractiveProcessor:ChangeWorldTimeTo(Param1, Param2, InteractingObjectInstanceID)
  local GameBigWorldTimeModule = _SP.ModuleManager.CurrentModule.SubModules.GameBigWorldTime
  if nil == GameBigWorldTimeModule then
    _SP.Logger.LogError(string.format("s_CSM_IP_InteractiveProcessor:ChangeWorldTimeTo, GameBigWorldTimeModule is nil, Param1=%s, Param2=%s, InteractingObjectInstanceID=%s", tostring(Param1), tostring(Param2), tostring(InteractingObjectInstanceID)))
    return true
  end
  if nil == Param1 then
    _SP.Logger.LogWarn(string.format("s_CSM_IP_InteractiveProcessor:ChangeWorldTimeTo, Param1 is nil, Param1=%s, Param2=%s, InteractingObjectInstanceID=%s", tostring(Param1), tostring(Param2), tostring(InteractingObjectInstanceID)))
    return true
  end
  local TargetTime = tonumber(Param1[1])
  if TargetTime < GameBigWorldTimeModule:GetCurrentGameTime() then
    TargetTime = TargetTime + 1440
  end
  GameBigWorldTimeModule:NpcTimeCheck(TargetTime)
  return true
end

function s_CSM_IP_InteractiveProcessor:StartStoryGameplay(Param1, Param2)
  local StoryEntranceModule = _SP.ModuleManager:GetSubModule("StoryEntrance")
  if StoryEntranceModule then
    if nil ~= Param1 and nil ~= Param2 then
      local EntranceDataID = Param1[1]
      local bResetProcess = 1 == Param2[1]
      StoryEntranceModule:EnterGameplay(EntranceDataID, bResetProcess)
    else
      _SP.Logger.LogError("s_CSM_IP_InteractiveProcessor:StartStoryGameplay, invalid interactive parameters")
    end
  else
    _SP.Logger.LogError("s_CSM_IP_InteractiveProcessor:StartStoryGameplay, invalid module")
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:OpenHuntRefreshBoard(Param1, Param2, InteractingObjectInstanceID)
  local Param = {
    HuntBillboardID = Param1[1]
  }
  _SP.SystemFunctionController:SwitchMutexGroup("HuntBillboardUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "HuntBillboardUI", Param, false)
  return true, true
end

function s_CSM_IP_InteractiveProcessor:AcceptHuntQuest(Param1, Param2, InteractingObjectInstanceID)
  local HuntPosterSystem = self.OwnerSystem:GetSubModuleOtherSystem("HuntPosterSystem")
  HuntPosterSystem:AcceptHuntQuest(Param1[1], InteractingObjectInstanceID)
  return true
end

function s_CSM_IP_InteractiveProcessor:OpenMailBox(Param1, Param2)
  local LetterModule = _SP.ModuleManager:GetSubModule("Letter")
  if LetterModule then
    LetterModule:OpenLetterUIFromWorldMailBox()
  end
  return true, true
end

function s_CSM_IP_InteractiveProcessor:StartWorldRepeatableDungeonsBattle(Param1, Param2, InteractingObjectInstanceID, bInInteractiveState)
  local WorldDungeonGameplayModule = self.OwnerSystem:GetOtherSubModule("WorldDungeonGameplayModule")
  if not WorldDungeonGameplayModule then
    _SP.Logger.LogError("s_CSM_IP_InteractiveProcessor:StartWorldRepeatableDungeonsBattle, WorldDungeonGameplayModule is nil")
    return true
  end
  if bInInteractiveState then
    if self.PreStartBattleHandle ~= nil then
      WorldDungeonGameplayModule:UnregisterOnWorldRepeatableDungeonPreStartBattle(self.PreStartBattleHandle)
      self.PreStartBattleHandle = nil
    end
    self.PreStartBattleHandle = WorldDungeonGameplayModule:RegisterOnWorldRepeatableDungeonPreStartBattle(self, self.OnWorldRepeatableDungeonPreStartBattle)
    self.PreStartBattleInstanceID = InteractingObjectInstanceID
  end
  WorldDungeonGameplayModule:StartCustomBattle(Param1[1])
  return false
end

function s_CSM_IP_InteractiveProcessor:OnWorldRepeatableDungeonPreStartBattle()
  if self.PreStartBattleHandle ~= nil then
    local WorldDungeonGameplayModule = self.OwnerSystem:GetOtherSubModule("WorldDungeonGameplayModule")
    if WorldDungeonGameplayModule then
      WorldDungeonGameplayModule:UnregisterOnWorldRepeatableDungeonPreStartBattle(self.PreStartBattleHandle)
    end
    self.PreStartBattleHandle = nil
  end
  local InstanceID = self.PreStartBattleInstanceID
  self.PreStartBattleInstanceID = nil
  if nil ~= InstanceID then
    _SP.Logger.LogFormat("s_CSM_IP_InteractiveProcessor:OnWorldRepeatableDungeonPreStartBattle, finish interactive InstanceID=%s", tostring(InstanceID))
    self.OwnerSystem:FinishInteractive(InstanceID)
  end
end

function s_CSM_IP_InteractiveProcessor:EnterRepeatableDungeon(Param1, Param2, InteractingObjectInstanceID)
  if nil == Param1 or nil == Param1[1] or "" == Param1[1] then
    _SP.Logger.LogError("s_CSM_IP_InteractiveProcessor:EnterRepeatableDungeon, DungeonID is nil")
    return true
  end
  local DungeonID = tonumber(Param1[1])
  if nil == DungeonID then
    _SP.Logger.LogError("s_CSM_IP_InteractiveProcessor:EnterRepeatableDungeon, invalid DungeonID:%s", tostring(Param1[1]))
    return true
  end
  local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
  if not DungeonData then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", DungeonID, nil, "s_CSM_IP_InteractiveProcessor:EnterRepeatableDungeon DungeonID:%q not found", DungeonID)
    return true
  end
  local RepeatableDungeonSystem = self.OwnerSystem:GetOtherSubModule("RepeatableDungeonSystem")
  if not RepeatableDungeonSystem and _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.SubModules then
    RepeatableDungeonSystem = _SP.ModuleManager.CurrentModule.SubModules.RepeatableDungeonSystem
  end
  if not RepeatableDungeonSystem then
    _SP.Logger.LogWarn("s_CSM_IP_InteractiveProcessor:EnterRepeatableDungeon, RepeatableDungeonSystem not found")
    return true
  end
  RepeatableDungeonSystem:ReqEnterDungeon(DungeonID)
  return true
end

function s_CSM_IP_InteractiveProcessor:StartCharacterTraining()
  local DungeonModule = self.OwnerSystem:GetOtherSubModule("DungeonModule")
  if nil ~= DungeonModule then
    DungeonModule:DebugStartCharacterTraining()
    _SP.Logger.Log(string.format("s_CSM_IP_InteractiveProcessor:StartCharacterTraining"))
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:StartRealBattle()
  local DungeonModule = self.OwnerSystem:GetOtherSubModule("DungeonModule")
  if nil ~= DungeonModule then
    DungeonModule:DebugStartRealBattle()
    _SP.Logger.Log(string.format("s_CSM_IP_InteractiveProcessor:StartRealBattle"))
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:ExitCharacterTrial()
  local DungeonModule = self.OwnerSystem:GetOtherSubModule("DungeonModule")
  if nil ~= DungeonModule then
    DungeonModule:DebugExitCharacterTrialDungeon()
    _SP.Logger.Log(string.format("s_CSM_IP_InteractiveProcessor:ExitCharacterTrial"))
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:StartTestDungeonBattle()
  local TestDungonModule = _SP.ModuleManager:GetSubModule("DungeonTestGameplay")
  if nil ~= TestDungonModule then
    TestDungonModule:StartBattle()
  end
end

function s_CSM_IP_InteractiveProcessor:PreloadCaseInspect(Param1, Param2)
  local CaseInspectID = Param1 and tonumber(Param1[1])
  if nil == CaseInspectID then
    _SP.Logger.LogError(string.format("s_CSM_IP_InteractiveProcessor:PreloadCaseInspect, invalid CaseInspectID, Param1=%s", tostring(Param1)))
    return
  end
  local CaseInspectModule = self.OwnerSystem:GetOtherSubModule("CaseInspectModule")
  if nil == CaseInspectModule then
    _SP.Logger.LogWarn(string.format("s_CSM_IP_InteractiveProcessor:PreloadCaseInspect, CaseInspectModule is nil, CaseInspectID=%s", tostring(CaseInspectID)))
    return
  end
  CaseInspectModule:LoadCaseInspectInstance(CaseInspectID)
  if not CaseInspectModule:IsCaseInspectInstanceLoaded(CaseInspectID) then
    _SP.Logger.LogError(string.format("s_CSM_IP_InteractiveProcessor:PreloadCaseInspect failed, CaseInspectID=%s", tostring(CaseInspectID)))
  end
end

function s_CSM_IP_InteractiveProcessor:UnloadCaseInspect(Param1, Param2)
  local CaseInspectID = Param1 and tonumber(Param1[1])
  if nil == CaseInspectID then
    return
  end
  local CaseInspectModule = self.OwnerSystem:GetOtherSubModule("CaseInspectModule")
  if nil == CaseInspectModule then
    _SP.Logger.LogWarn(string.format("s_CSM_IP_InteractiveProcessor:UnloadCaseInspect, CaseInspectModule is nil, CaseInspectID=%s", tostring(CaseInspectID)))
    return
  end
  if CaseInspectModule:IsCaseInspectInstanceLoaded(CaseInspectID) then
    CaseInspectModule:UnloadCaseInspectInstance(CaseInspectID)
  end
end

function s_CSM_IP_InteractiveProcessor:StartCaseInspect(Param1, Param2, InteractingObjectInstanceID, bInInteractiveState)
  local CaseInspectID = Param1 and tonumber(Param1[1])
  if nil == CaseInspectID then
    _SP.Logger.LogError(string.format("s_CSM_IP_InteractiveProcessor:StartCaseInspect, invalid CaseInspectID, Param1=%s, InteractingObjectInstanceID=%s", tostring(Param1), tostring(InteractingObjectInstanceID)))
    return true, false
  end
  local CaseInspectModule = self.OwnerSystem:GetOtherSubModule("CaseInspectModule")
  if nil == CaseInspectModule then
    _SP.Logger.LogWarn(string.format("s_CSM_IP_InteractiveProcessor:StartCaseInspect, CaseInspectModule is nil, CaseInspectID=%s", tostring(CaseInspectID)))
    return true, false
  end
  if not CaseInspectModule:IsCaseInspectInstanceLoaded(CaseInspectID) then
    _SP.Logger.LogError(string.format("s_CSM_IP_InteractiveProcessor:StartCaseInspect, CaseInspect instance was not preloaded, fallback to load, CaseInspectID=%s", tostring(CaseInspectID)))
    CaseInspectModule:LoadCaseInspectInstance(CaseInspectID)
    if not CaseInspectModule:IsCaseInspectInstanceLoaded(CaseInspectID) then
      _SP.Logger.LogError(string.format("s_CSM_IP_InteractiveProcessor:StartCaseInspect failed after fallback load, CaseInspectID=%s", tostring(CaseInspectID)))
      return true, false
    end
  end
  CaseInspectModule:StartCaseInspect(CaseInspectID)
  return true, true
end

function s_CSM_IP_InteractiveProcessor:OpenLockPickingGameplay(Param1, Param2, InteractingObjectInstanceID)
  local LockInstanceID = Param1 and Param1[1]
  if nil == LockInstanceID then
    return true
  end
  local LockpickingCommon = _SP.ModuleManager:GetSubModule("LockpickingCommon")
  LockpickingCommon:OpenLockpicking({LockInstanceID = LockInstanceID, InteractingObjectInstanceID = InteractingObjectInstanceID})
  return true
end

function s_CSM_IP_InteractiveProcessor:ToggleHide(Param1, Param2, InteractingObjectInstanceID, bInInteractiveState, NPCInstanceID)
  local ToggleValue = Param1 and tonumber(Param1[1])
  if nil == ToggleValue then
    return true
  end
  _SP.Logger.Log(string.format("s_CSM_IP_InteractiveProcessor:ToggleHide,%s %s  %d  ", tostring(NPCInstanceID), tostring(InteractingObjectInstanceID), ToggleValue))
  if 0 == ToggleValue then
    self.OwnerSystem.ParentSubModule:ToggleFunctionalNPCHide(NPCInstanceID, true)
  elseif 1 == ToggleValue then
    self.OwnerSystem.ParentSubModule:ToggleFunctionalNPCHide(NPCInstanceID, false)
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:TriggerPatrolNextPoint(Param1, Param2, InteractingObjectInstanceID, bInInteractiveState, NPCInstanceID)
  local ClusterID = Param1 and tonumber(Param1[1])
  local InstanceID = Param2 and tonumber(Param2[1])
  if nil == ClusterID or nil == InstanceID then
    return true
  end
  _SP.Logger.Log(string.format("s_CSM_IP_InteractiveProcessor:TriggerPatrolNextPoint,%s %s  %d %d ", tostring(NPCInstanceID), tostring(InteractingObjectInstanceID), ClusterID, InstanceID))
  local NPCMonster = _SP.ModuleManager:GetSubModule("NPCMonster")
  if NPCMonster then
    NPCMonster:TriggerMonsterInstanceNextPathPoint(ClusterID, InstanceID)
  else
    _SP.Logger.LogError("s_CSM_IP_InteractiveProcessor:TriggerPatrolNextPoint NPCMonster nil")
  end
  return true
end

function s_CSM_IP_InteractiveProcessor:ActivateLanternPlay(Param1, Params)
  local LanternPlayModule = _SP.ModuleManager:GetSubModule("LanternPlayModule")
  if LanternPlayModule then
    local PuzzleID = tonumber(Param1[1])
    LanternPlayModule:StartLanternPlay(PuzzleID)
  end
  return true, true
end

return s_CSM_IP_InteractiveProcessor
