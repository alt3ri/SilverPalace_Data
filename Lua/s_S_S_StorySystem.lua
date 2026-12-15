local StoryConfig = require("Module/MainModule_Story/SM_S_Story/SMC_S_Story")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local s_S_S_StorySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_S_S_StorySystem.EWaitingListType = {
  ScenarioLoaded = 1,
  PuzzleLoaded = 2,
  GameplayLoaded = 3
}

function s_S_S_StorySystem:OnConstruct()
  self.OnStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.State = StoryConfig.EStoryState.None
  self.PendingScenarioID = nil
  self.CurrentPuzzleInstanceID = nil
  self.WaitingTypes = 0
  self.CurrentGameplayID = 0
  self.CurrentMapID = 0
  self.PendingActiveModuleName = nil
  self.GameplayImpl = nil
  self.ResetTransform = {Position = nil, Rotator = nil}
  self.PendingResetTransform = {}
  self.BattleFailedTitleID = 1940100007
  self.BattleFailedTipsID = 1940100008
  self.bPauseBattleProcess = false
  self.bPendingRechallenge = false
  self.bPendingReconnect = false
  self.ReconnectingHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.Reconnecting)
  self.NetOnEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnReconnectNet)
end

function s_S_S_StorySystem:OnInitialize(WaitingList)
  local PuzzleModule = self:GetOtherSubModule("PuzzleModule")
  self.PuzzleStateChangedHandle = PuzzleModule:RegisterPuzzleStateChange(self, self.OnPuzzleStateChanged)
  local WorldRegionSubModule = self:GetOtherSubModule("WorldRegionModule")
  local CurrentMapID = WorldRegionSubModule and WorldRegionSubModule:GetCurrentMapID() or -1
  if CurrentMapID <= 0 then
    _SP.Logger.LogError("s_S_S_StorySystem:OnInitialize, Invalid map id, id: %d", CurrentMapID)
    return
  end
  local StoryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StoryData, CurrentMapID)
  if not StoryData then
    _SP.Logger.LogFormat("s_S_S_StorySystem:OnInitialize, Empty StoryData, id: %d", CurrentMapID)
    StoryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StoryData, 1)
  end
  self.CurrentMapID = CurrentMapID
  if StoryData.IsCustomSceneFloor then
    local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
    if WorldRegionSystemUE then
      WorldRegionSystemUE:SetIsCustomSceneFloor(true)
      self.bCustomSceneFloorSet = true
    end
  end
  local ResetPointSubModule = self:GetOtherSubModule("ResetPoint")
  self.OnOverlapResetPointBindID = ResetPointSubModule:RegisterOverlapResetPointDelegate(self, self.OnOverlapResetPoint)
  local WorldEnemyEncounterModule = self:GetOtherSubModule("WorldEnemyEncounter")
  WorldEnemyEncounterModule:OverrideBattleEndProcess(self, self.OnBattleEnd, function()
    return not self.bPauseBattleProcess
  end)
  local bCreateWaitingListHandle = false
  local ActiveModuleName
  for StoryName, StoryValue in pairs(_SP.DataManager.DataEnumTypeConfig.StoryGameplayType) do
    if StoryValue == StoryData.GameplayType then
      ActiveModuleName = StoryName
      break
    end
  end
  if nil ~= ActiveModuleName then
    bCreateWaitingListHandle = true
    self.PendingActiveModuleName = ActiveModuleName
    self.CurrentGameplayID = StoryData.StoryGameplayID
    _SP.ModuleManager:StartSwitchSubModuleGroup({ActiveModuleName}, {}, {
      OwnerSystem = self,
      GameplayID = self.CurrentGameplayID
    })
    self.SwitchModuleGroupHandle = _SP.ModuleManager.CurrentModule.OnSwitchModuleGroupOverDelegate:Register(self, self.OnSwitchModuleGroupOver)
  else
    _SP.Logger.LogError("s_S_S_StorySystem:OnInitialize, Invalid system name, story gameplay type: %d", StoryData.GameplayType)
    return
  end
  self.PendingScenarioID = StoryData.ScenarioID
  if nil ~= self.PendingScenarioID and self.PendingScenarioID > 0 then
    bCreateWaitingListHandle = true
    local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.DelegateHandle_AssetPrepare = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
    local PlayerParams = {}
    PlayerParams.ScenarioInstanceID = self.PendingScenarioID
    ScenarioSys:PrepareAssets(PlayerParams)
  else
    self:SetWaitingType(s_S_S_StorySystem.EWaitingListType.ScenarioLoaded)
  end
  local PendingPuzzleID = StoryData.PuzzleID
  if nil ~= PendingPuzzleID and PendingPuzzleID > 0 then
    bCreateWaitingListHandle = true
    self.CurrentPuzzleInstanceID = PendingPuzzleID
    if nil == PuzzleModule:GetPuzzleInstance(PendingPuzzleID) then
      PuzzleModule:CreatePuzzleInstance(PendingPuzzleID)
    end
  else
    self:SetWaitingType(s_S_S_StorySystem.EWaitingListType.PuzzleLoaded)
  end
  if bCreateWaitingListHandle then
    self.InitializeWaitingListHandle = WaitingList:RegisterWaitingList("WaitForStorySystemData")
  else
    self.WaitingTypes = 0
  end
end

function s_S_S_StorySystem:OnActive(WaitingList)
  if self.PendingScenarioID ~= nil then
    local ScenarioID = self.PendingScenarioID
    self.PendingScenarioID = nil
    local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
    local PlayerParams = {}
    PlayerParams.ScenarioInstanceIDs = {ScenarioID}
    PlayerParams.PlayReason = "StorySystem:OnActive"
    PlayerParams.LuaObj = self
    
    function PlayerParams.LuaCallBack()
      _SP.Logger.Log("ControllerPlayFinished")
    end
    
    ScenarioSys:ControllerPlay(PlayerParams)
  end
  if self.GameplayImpl and self.GameplayImpl.OnPostActive then
    self.GameplayImpl:OnPostActive()
  end
end

function s_S_S_StorySystem:OnUnInitialize()
  if self.bCustomSceneFloorSet then
    local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
    if WorldRegionSystemUE then
      WorldRegionSystemUE:SetIsCustomSceneFloor(false)
    end
  end
  if self.PendingResetTransform.Position ~= nil and nil ~= self.PendingResetTransform.Rotator then
    local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
    local BornType = _SP.MsgEnum.EnmBornPosType.ENM_BORN_POSITION
    local ResetTransformUE = _SP.TypeConversion.NewTransform(self.PendingResetTransform.Position, self.PendingResetTransform.Rotator)
    WorldRegionSystemUE:SetSpawnInfo(0, 0, ResetTransformUE, BornType)
    self.PendingResetTransform.Position = nil
    self.PendingResetTransform.Rotator = nil
  end
  if nil ~= self.DelegateHandle_AssetPrepare then
    local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    self.DelegateHandle_AssetPrepare = nil
  end
  self.PendingScenarioID = nil
  if nil ~= self.PuzzleStateChangedHandle then
    local PuzzleModule = self:GetOtherSubModule("PuzzleModule")
    PuzzleModule:UnregisterPuzzleStateChange(self.PuzzleStateChangedHandle)
    self.PuzzleStateChangedHandle = nil
  end
  if nil ~= self.SwitchModuleGroupHandle then
    _SP.ModuleManager.CurrentModule.OnSwitchModuleGroupOverDelegate:UnRegister(self.SwitchModuleGroupHandle)
    self.SwitchModuleGroupHandle = nil
  end
  self:DestroyCurrentPuzzle()
  if self.ReconnectingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectingHandle)
    self.ReconnectingHandle = nil
  end
  if nil ~= self.NetOnEstablish then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablish)
    self.NetOnEstablish = nil
  end
  local ResetPointSubModule = self:GetOtherSubModule("ResetPoint")
  if ResetPointSubModule and nil ~= self.OnOverlapResetPointBindID then
    ResetPointSubModule:UnregisterOverlapResetPointDelegate(self.OnOverlapResetPointBindID)
  end
  self.ResetTransform.Position = nil
  self.ResetTransform.Rotator = nil
  self.OnOverlapResetPointBindID = nil
  self.CurrentGameplayID = 0
  self.PendingActiveModuleName = nil
  self.bPendingRechallenge = false
  self.bPendingReconnect = false
end

function s_S_S_StorySystem:SetState(NewState)
  if self.State ~= NewState then
    local OldState = self.State
    self.State = NewState
    _SP.Logger.Log("s_S_S_StorySystem:SetState: old state: ", OldState, " | new state: ", NewState)
    self.OnStateChangedDelegate:Broadcast(OldState, self.State)
  end
end

function s_S_S_StorySystem:CheckWaitingListComplete()
  if self.InitializeWaitingListHandle then
    for _, WaitingType in pairs(s_S_S_StorySystem.EWaitingListType) do
      if 0 == self.WaitingTypes & 1 << WaitingType then
        return
      end
    end
    self.InitializeWaitingListHandle:OnWaitingOver()
    self.InitializeWaitingListHandle = nil
    self.WaitingTypes = 0
  end
end

function s_S_S_StorySystem:OnScenarioAssetPrepared(ScenarioID)
  if ScenarioID == self.PendingScenarioID then
    self:SetWaitingType(s_S_S_StorySystem.EWaitingListType.ScenarioLoaded)
    self:CheckWaitingListComplete()
  end
end

function s_S_S_StorySystem:OnPuzzleStateChanged(PuzzleInstanceID, PuzzleState)
  if PuzzleInstanceID == self.CurrentPuzzleInstanceID then
    local PuzzleModule = self:GetOtherSubModule("PuzzleModule")
    if PuzzleModule.SubModuleConfig.PuzzleState.Create == PuzzleState then
      if self.GameplayImpl ~= nil then
        PuzzleModule:ActivatePuzzle(self.CurrentPuzzleInstanceID)
      end
    elseif PuzzleModule.SubModuleConfig.PuzzleState.Activate == PuzzleState then
      self:SetWaitingType(s_S_S_StorySystem.EWaitingListType.PuzzleLoaded)
      self:CheckWaitingListComplete()
    end
  end
end

function s_S_S_StorySystem:OnSwitchModuleGroupOver(ActiveModuleList)
  if #ActiveModuleList > 0 and ActiveModuleList[1] == self.PendingActiveModuleName then
    self.PendingActiveModuleName = nil
    _SP.ModuleManager.CurrentModule.OnSwitchModuleGroupOverDelegate:UnRegister(self.SwitchModuleGroupHandle)
    self.SwitchModuleGroupHandle = nil
    local PuzzleModule = self:GetOtherSubModule("PuzzleModule")
    if nil ~= PuzzleModule:GetPuzzleInstance(self.CurrentPuzzleInstanceID) then
      PuzzleModule:ActivatePuzzle(self.CurrentPuzzleInstanceID)
    end
    self:SetWaitingType(s_S_S_StorySystem.EWaitingListType.GameplayLoaded)
    self:CheckWaitingListComplete()
  end
end

function s_S_S_StorySystem:ReBackCurrentWorld()
  self.PendingResetTransform.Position = self.ResetTransform.Position
  self.PendingResetTransform.Rotator = self.ResetTransform.Rotator
  if not self.CurrentMapID or self.CurrentMapID <= 0 then
    _SP.Logger.LogError("s_S_S_StorySystem:ReBackCurrentWorld failed, CurrentMapID is invalid")
    return
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  local ResetPointModule = self:GetOtherSubModule("ResetPoint")
  local ResetPointData = ResetPointModule and ResetPointModule:GetLastPersistentResetPointData()
  if ResetPointData and ResetPointData.WorldID == WorldRegionModule:GetCurrentWorldID() then
    local bHasPoint, ResetLocation, ResetRotator = ResetPointModule:QueryResetPoint(ResetPointData.ResetPointID)
    if bHasPoint then
      self.PendingResetTransform.Position = ResetLocation
      self.PendingResetTransform.Rotator = ResetRotator
      _SP.Logger.LogFormat("s_S_S_StorySystem:ReBackCurrentWorld, MapID:%d, ResetPointID:%d", self.CurrentMapID, ResetPointData.ResetPointID)
    end
  end
  WorldRegionModule:TravelToMap(self.CurrentMapID)
end

function s_S_S_StorySystem:ExitToBigWorld()
  _SP.Logger.Log("s_S_S_StorySystem:ExitToBigWorld")
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
  local TransitToMapID = FinishEnterMapMsg.world_map_id
  WorldRegionModule:TravelToMap(TransitToMapID)
end

function s_S_S_StorySystem:Rechallenge()
  if self.GameplayImpl and self.GameplayImpl.Rechallenge then
    _SP.Logger.Log(string.format("s_S_S_StorySystem:Rechallenge, custom Rechallenge"))
    self.GameplayImpl:Rechallenge()
  else
    _SP.Logger.Log(string.format("s_S_S_StorySystem:Rechallenge, default ReChallenge"))
    if self.State == StoryConfig.EStoryState.Quit and not self.bPendingReconnect then
      return
    end
    self.bPendingRechallenge = true
    self:SetState(StoryConfig.EStoryState.Quit)
    local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if not WorldEnemyEncounter then
      _SP.Logger.LogError("s_S_S_StorySystem:Rechallenge failed, WorldEnemyEncounter SubModule is nil")
      return
    end
    if not WorldEnemyEncounter:IsInBattle() then
      self:ReBackCurrentWorld()
    else
      WorldEnemyEncounter:OverrideProcessOnBattleClear(self, self.RechallengeImpl)
    end
  end
  self.bPauseBattleProcess = nil
end

function s_S_S_StorySystem:RechallengeImpl()
  self:ReBackCurrentWorld()
end

function s_S_S_StorySystem:QuitGameplay()
  if self.State == StoryConfig.EStoryState.Quit and not self.bPendingReconnect then
    return
  end
  local bWasBattleFailed = self.State == StoryConfig.EStoryState.BattleFailed
  self.bPendingRechallenge = false
  self:SetState(StoryConfig.EStoryState.Quit)
  local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if not WorldEnemyEncounter then
    _SP.Logger.LogError("s_S_SG_SneakGameplay:Rechallenge failed, WorldEnemyEncounter SubModule is nil")
    return
  end
  if self.GameplayImpl and self.GameplayImpl.QuitGameplay then
    self.GameplayImpl:QuitGameplay()
  end
  if bWasBattleFailed and WorldEnemyEncounter:IsInBattle() then
    WorldEnemyEncounter:OverrideProcessOnBattleClear(self, self.QuitGameplayImpl)
  else
    self:ExitToBigWorld()
  end
  self.bPauseBattleProcess = nil
end

function s_S_S_StorySystem:QuitGameplayImpl()
  self:ExitToBigWorld()
end

function s_S_S_StorySystem:DestroyCurrentPuzzle()
  if self.CurrentPuzzleInstanceID ~= nil then
    local PuzzleModule = self:GetOtherSubModule("PuzzleModule")
    PuzzleModule:DestroyPuzzleInstance(self.CurrentPuzzleInstanceID)
    self.CurrentPuzzleInstanceID = nil
  end
end

function s_S_S_StorySystem:PauseCurrentPuzzle()
  if self.CurrentPuzzleInstanceID ~= nil then
    local PuzzleModule = self:GetOtherSubModule("PuzzleModule")
    PuzzleModule:PausePuzzle(self.CurrentPuzzleInstanceID)
  end
end

function s_S_S_StorySystem:ResumeCurrentPuzzle()
  if self.CurrentPuzzleInstanceID then
    local PuzzleModule = self:GetOtherSubModule("PuzzleModule")
    PuzzleModule:ResumePuzzle(self.CurrentPuzzleInstanceID)
  end
end

function s_S_S_StorySystem:SetWaitingType(InType)
  self.WaitingTypes = self.WaitingTypes | 1 << InType
end

function s_S_S_StorySystem:StartBattle(InBattleAreaID)
  _SP.Logger.Log(string.format("s_S_S_StorySystem:StartBattle,InBattleAreaID:[%d]", InBattleAreaID))
  if nil == InBattleAreaID then
    local RoleManagerModule = self:GetOtherSubModule("RoleManager")
    local PlayerLoc = RoleManagerModule:GetCharacterTransform().Translation
    local BattleAreaModule = self:GetOtherSubModule("BattleAreaSubModule")
    InBattleAreaID = BattleAreaModule:FindBattleAreaByLocation(PlayerLoc)
  end
  if self.GameplayImpl then
    self.GameplayImpl:RequestEnterBattle(InBattleAreaID)
  end
end

function s_S_S_StorySystem:OnBattleEnd(BattleType, BattleResult)
  _SP.Logger.Log(string.format("s_S_S_StorySystem:OnBattleEnd, BattleType:[%d],BattleResult:[%d]", BattleType, BattleResult))
  if self.GameplayImpl and self.GameplayImpl.NotifyBattleEnd then
    self.GameplayImpl:NotifyBattleEnd(BattleType, BattleResult)
  end
  if BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
    self:SetState(StoryConfig.EStoryState.BattleFailed)
    self.bPauseBattleProcess = true
    self:OpenFailedWidget()
  end
end

function s_S_S_StorySystem:OpenFailedWidget()
  local BattleFailedTitleID, BattleFailedTipsID
  if self.GameplayImpl and self.GameplayImpl.GetBattleFailedText then
    BattleFailedTitleID, BattleFailedTipsID = self.GameplayImpl:GetBattleFailedText()
  end
  BattleFailedTitleID = BattleFailedTitleID or self.BattleFailedTitleID
  BattleFailedTipsID = BattleFailedTipsID or self.BattleFailedTipsID
  self.FailedWidgetHandle = _SP.SystemFunctionController:SwitchMutexGroup("SneakFail", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {BattleFailedTitleID = BattleFailedTitleID, BattleFailedTipsID = BattleFailedTipsID}, false)
end

function s_S_S_StorySystem:CloseFailedWidget()
  if self.FailedWidgetHandle ~= nil then
    _SP.Logger.Log("s_S_S_StorySystem:CloseFailedWidget")
    self.FailedWidgetHandle:OnSystemExit()
    self.FailedWidgetHandle = nil
  end
end

function s_S_S_StorySystem:OnOverlapResetPoint(ResetLocation, ResetRotator, ResetPointID, VolumeType)
  if VolumeType ~= UE.ESPResetPointVolumeType.ResetPoint then
    return
  end
  self.ResetTransform.Position = ResetLocation
  self.ResetTransform.Rotator = ResetRotator
  if not self.CurrentMapID or self.CurrentMapID <= 0 then
    _SP.Logger.LogError("s_S_S_StorySystem:OnOverlapResetPoint failed, CurrentMapID is invalid")
    return
  end
  local ResetPointSubModule = self:GetOtherSubModule("ResetPoint")
  ResetPointSubModule:SavePointID(ResetPointID, self.CurrentMapID)
end

function s_S_S_StorySystem:Reconnecting()
  self.bPendingReconnect = true
end

function s_S_S_StorySystem:OnReconnectNet()
  if self.State == StoryConfig.EStoryState.Quit then
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if WorldRegionModule and WorldRegionModule:HasRequestedEnterMap() then
      _SP.Logger.LogFormat("s_S_S_StorySystem:OnReconnectNet, skip duplicate travel, MapID=%s, bPendingRechallenge=%s", tostring(self.CurrentMapID), tostring(self.bPendingRechallenge))
    elseif self.bPendingRechallenge then
      self:Rechallenge()
    else
      self:QuitGameplay()
    end
  end
  self.bPendingReconnect = false
end

return s_S_S_StorySystem
