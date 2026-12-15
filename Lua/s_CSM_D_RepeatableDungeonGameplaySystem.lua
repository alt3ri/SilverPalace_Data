local s_CSM_D_RepeatableDungeonGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local NetworkState = {
  None = 0,
  CurrentData = 1,
  Finish = 2,
  Reward = 3,
  Replay = 4
}

function s_CSM_D_RepeatableDungeonGameplaySystem:OnConstruct()
  _SP.Logger.Log("[RepeatableDungeon]:on construct")
  self.bBattleAreaLoadFinish = false
  self.bWeatherObjectCreatedFinish = false
  self.WeatherLoadHandle = nil
  self.WeatherCreateHandle = nil
  self.WeatherActor = nil
  self.bSelected = false
  self.CurrentDungeonID = 0
  self.CurrentBattleID = 0
  self.CurrentDungeonTableData = nil
  self.CurrentDungeonBattleTableData = nil
  self.bHasSendFinishMsg = false
  self.NetState = NetworkState.None
  self.WaitingTaskMap = {}
  self.WaitingCount = 0
  self.Play_UID = 0
  self.RepeatableDungeonSystemModule = nil
  self.OnDungeonBattleStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonBattleEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonsEnterAlready = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonExit = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonRechallenge = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RepeatableDungeonsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  if nil == self.RepeatableDungeonsTable then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", nil, nil, "[RepeatableDungeon]:P_RepeatableDungeonsTable is nil")
  end
  self.DungeonsTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable)
  if nil == self.DungeonsTypeTable then
    _SP.Logger.LogCfgError("P_DungeonsTypeTable", nil, nil, "[RepeatableDungeon]:P_DungeonsTypeTable is nil")
  end
  self.RepeatableDungeonsBattleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable)
  if nil == self.RepeatableDungeonsBattleTable then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsBattleTable", nil, nil, "[RepeatableDungeon]:C_RepeatableDungeonsBattleTable is nil")
  end
  self.DungeonClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if nil == self.DungeonClientTable then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsClientTable", nil, nil, "[RepeatableDungeon]:C_RepeatableDungeonsClientTable is nil")
  end
  self.OnDungeonCurrentDataConfirmHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_CURRENT_DATA.cmd, self, self.DungeonCurrentDataRsp)
  self.GetSettlementHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_GET_REWARD.cmd, self, self.DungeonGetRewardRsp)
  self.ReChallengeHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_REPLAY.cmd, self, self.ReChallengeRsp)
  self.DungeonProcessSystem = self.ParentSubModule.SubSystems.DungeonProcessSystem
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnInitializeNetworkData(WaitingList)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnInitialize(WaitingList)
  if not self.bSelected then
    return
  end
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self.OnDungeonBattleStartHandle = self.DungeonProcessSystem:RegisterDungeonBattleStart(self, self.OnDungeonGameplayBattleStart)
  self.OnDungeonBattleEndHandle = self.DungeonProcessSystem:RegisterDungeonBattleEnd(self, self.OnDungeonGameplayBattleEnd)
  self.BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if self.BattleFieldModule ~= nil then
    self.OnBattleFieldAssetsLoadFinishHandle = self.BattleFieldModule:RegisterBattleFieldAssetLoadFinishDelegate(self, self.OnBattleFieldAssetLoadFinish)
  else
    _SP.Logger.LogWarn("[RepeatableDungeon]:BattleFieldModule is nil")
    self:DungeonGameplayExit()
    return
  end
  if nil ~= self.DungeonClientTable and nil ~= self.CurrentDungeonID and nil ~= self.DungeonClientTable[self.CurrentDungeonID] and nil ~= self.DungeonClientTable[self.CurrentDungeonID].ShowSpotLight then
    local SpotlightModule = _SP.ModuleManager:GetSubModule("SpotLight")
    if nil ~= SpotlightModule then
      SpotlightModule:AddSpotLight(SpotlightModule.SubModuleConfig.SpotLightKey.RepeatableDungeon, self.DungeonClientTable[self.CurrentDungeonID].ShowSpotLight)
    end
  end
  self.bCollectingWaitingList = true
  self.WaitingListHandle = WaitingList:RegisterWaitingList("RepeatableDungeonGameplay")
  self:PreloadBattleField()
  self:SetConfirmAndPause()
  self:PreloadEnterBattleNPC()
  self.bCollectingWaitingList = false
  self:TryEndWaiting()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnActive(WaitingList)
  if self.bSelected then
    self:StartRepeatableDungeon()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnUnInitialize()
  local SpotlightModule = _SP.ModuleManager:GetSubModule("SpotLight")
  if nil ~= SpotlightModule then
    SpotlightModule:RemoveSpotLight(SpotlightModule.SubModuleConfig.SpotLightKey.RepeatableDungeon)
  end
  self.CurrentDungeonID = 0
  self.CurrentBattleID = 0
  self.bBattleAreaLoadFinish = false
  self.bWeatherObjectCreatedFinish = false
  self.bHasSendFinishMsg = false
  self.NetState = NetworkState.None
  self.WaitingTaskMap = {}
  self.WaitingCount = 0
  self.Play_UID = 0
  self.CurrentDungeonBattleTableData = nil
  if nil ~= self.OnDungeonBattleStartHandle then
    self.DungeonProcessSystem:UnRegisterDungeonBattleStart(self.OnDungeonBattleStartHandle)
    self.OnDungeonBattleStartHandle = nil
  end
  if nil ~= self.OnDungeonBattleEndHandle then
    self.DungeonProcessSystem:UnRegisterDungeonBattleEnd(self.OnDungeonBattleEndHandle)
    self.OnDungeonBattleEndHandle = nil
  end
  if nil ~= self.WeatherCreateHandle then
    if nil ~= self.WeatherActor then
      self.WeatherActor = nil
    end
    self.WeatherCreateHandle:DestroyInteractingObject()
    self.WeatherCreateHandle = nil
  end
  if nil ~= self.DungeonsFinishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonsFinishHandle)
    self.DungeonsFinishHandle = nil
  end
  if nil ~= self.GetSettlementHandle then
    _SP.NetWork:UnRegisterNetHandler(self.GetSettlementHandle)
    self.GetSettlementHandle = nil
  end
  if nil ~= self.OnDungeonCurrentDataConfirmHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnDungeonCurrentDataConfirmHandle)
    self.OnDungeonCurrentDataConfirmHandle = nil
  end
  if nil ~= self.ReChallengeHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReChallengeHandle)
    self.ReChallengeHandle = nil
  end
  if nil ~= self.ConfirmAndPauseModule then
    if nil ~= self.PauseHandle then
      self.ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
      self.PauseHandle = nil
    end
    self.ConfirmAndPauseModule = nil
  end
  if nil ~= self.OnBattleFieldAssetsLoadFinishHandle then
    self.BattleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(self.OnBattleFieldAssetsLoadFinishHandle)
    self.OnBattleFieldAssetsLoadFinishHandle = nil
  end
  if nil ~= self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
  self:EndReChallengeTransition()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:AddWaitingTask(TaskName)
  if nil == TaskName then
    return
  end
  if self.WaitingTaskMap[TaskName] == true then
    _SP.Logger.Log(string.format("[RepeatableDungeon]:add waiting task, [%s] has been add", TaskName))
    return
  end
  self.WaitingTaskMap[TaskName] = true
  self.WaitingCount = self.WaitingCount + 1
  _SP.Logger.Log(string.format("[RepeatableDungeon]:add waiting task:[%s] success,current waiting count:[%d]", TaskName, self.WaitingCount))
end

function s_CSM_D_RepeatableDungeonGameplaySystem:EndWaiting(TaskName)
  if nil == TaskName then
    return
  end
  if nil == self.WaitingTaskMap[TaskName] then
    _SP.Logger.Log(string.format("[RepeatableDungeon]:end waiting task failed, [%s] not exist", TaskName))
    return
  end
  self.WaitingTaskMap[TaskName] = nil
  self.WaitingCount = self.WaitingCount - 1
  _SP.Logger.Log(string.format("[RepeatableDungeon]:end waiting task:[%s],current waiting count:[%d]", TaskName, self.WaitingCount))
  self:TryEndWaiting()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:TryEndWaiting()
  if self.bCollectingWaitingList == true then
    return
  end
  if self.WaitingListHandle ~= nil and self.WaitingCount <= 0 then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
    _SP.Logger.Log("[RepeatableDungeon]:end waiting success")
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:PreloadBattleField()
  local BattleFieldID = self.CurrentDungeonBattleTableData.BattleFieldID
  if nil == BattleFieldID or BattleFieldID <= 0 then
    _SP.Logger.LogError(string.format("[RepeatableDungeon]:preload battle field, battle field id is:[%s]", BattleFieldID))
    return
  end
  self:AddWaitingTask("BattleAsset")
  _SP.Logger.Log(string.format("[RepeatableDungeon]:preload battle field, battle field id:[%d]", BattleFieldID))
  self.BattleFieldAssetLoadHandle = self.BattleFieldModule:LoadBattleFieldAssets(BattleFieldID, false, nil, "RepeatableDungeon", self.DungeonProcessSystem.BattleType, self.DungeonProcessSystem.DungeonInfo.DungeonID)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnBattleFieldAssetLoadFinish(AssetLoadHandle)
  if AssetLoadHandle == self.BattleFieldAssetLoadHandle then
    _SP.Logger.Log(string.format("[RepeatableDungeon]:battle field asset load finish, handle:[%d]", AssetLoadHandle))
    if self.DungeonProcessSystem ~= nil and nil ~= self.DungeonProcessSystem.DungeonInfo then
      self.DungeonProcessSystem.DungeonInfo.BattleAssetLoadHandle = AssetLoadHandle
    end
    self.BattleFieldAssetLoadHandle = nil
    self:EndWaiting("BattleAsset")
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:PreloadEnterBattleNPC()
  if not self.DungeonProcessSystem:IsDirectEntryBattle() then
    local FunctionalNPCSystem = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    if nil ~= FunctionalNPCSystem then
      if nil == self.CurrentDungeonBattleTableData.NPCTemplateID[1] then
        _SP.Logger.LogWarn("[RepeatableDungeon]:preload enter battle npc,NPCTemplateID is nil")
        self:DungeonGameplayExit()
        return
      end
      if nil == self.CurrentDungeonBattleTableData.NPCLocation[1] then
        _SP.Logger.LogWarn("[RepeatableDungeon]:preload enter battle npc,NPCLocation is nil")
        self:DungeonGameplayExit()
        return
      end
      if nil == self.CurrentDungeonBattleTableData.NPCRotation[1] then
        _SP.Logger.LogWarn("[RepeatableDungeon]:preload enter battle npc,NPCRotation is nil")
        self:DungeonGameplayExit()
        return
      end
      self:AddWaitingTask("EnterBattleNPC")
      local NPCData = {
        ID = self.CurrentDungeonBattleTableData.NPCTemplateID[1],
        Position = self.CurrentDungeonBattleTableData.NPCLocation[1],
        Rotation = self.CurrentDungeonBattleTableData.NPCRotation[1],
        Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC,
        TemplateID = self.CurrentDungeonBattleTableData.NPCTemplateID[1]
      }
      self.CurrentNPCData = NPCData
      local callback = {
        func = self.OnNPCShowFinish,
        object = self
      }
      FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, callback)
    end
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnNPCShowFinish(NPCID)
  _SP.Logger.Log(string.format("[RepeatableDungeon]:npc show finish, npc id:[%d]", NPCID))
  self:EndWaiting("EnterBattleNPC")
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DungeonsEnterAlready(msg)
  self.bSelected = true
  self.ContinuousTimes = 1
  if nil ~= msg and nil ~= msg.dungeons_info and nil ~= msg.dungeons_info.continuous_times and msg.dungeons_info.continuous_times > 1 then
    self.ContinuousTimes = msg.dungeons_info.continuous_times
  end
  self:UpdateCurrentDungeonData(msg)
  local InfoRequiredByProcess = {
    BattleID = self.CurrentBattleID,
    DungeonID = self.CurrentDungeonID,
    DungeonType = self:GetCurrentDungeonType(),
    MonsterLevel = self.CurrentDungeonTableData.MonsterLevel,
    DungeonTime = self.CurrentDungeonTableData.DungeonTime or 1800,
    BattleFieldID = self.CurrentDungeonBattleTableData.BattleFieldID,
    BattleAreaID = self.CurrentDungeonBattleTableData.BattleAreaID,
    LimitTime = self.CurrentDungeonBattleTableData.LimitTime,
    BattleStartTime = 0,
    MonsterAttributeScaleID = nil,
    MonsterAttributeRateMap = UE.TMap(0, 0),
    AffixID = nil,
    IsDirectEntryBattle = self:GetCurrentIsDirectEntryBattle(),
    ContinuousTimes = self.ContinuousTimes
  }
  _SP.Logger.Log(string.format("[RepeatableDungeon]:dungeon enter already, DungeonID:%d, ContinuousTimes:%d", InfoRequiredByProcess.DungeonID, self.ContinuousTimes))
  self.DungeonProcessSystem:UpdateDungeonInfo(InfoRequiredByProcess)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:UpdateCurrentDungeonData(msg)
  if nil == msg or nil == msg.dungeons_info or nil == msg.dungeons_info.dungeons_id or nil == msg.dungeons_info.play_id then
    _SP.Logger.LogWarn("[RepeatableDungeon]:update current dungeon data, msg is nil")
    self:DungeonGameplayExit()
    return
  end
  self.CurrentDungeonID = msg.dungeons_info.dungeons_id
  self.CurrentDungeonTableData = self.RepeatableDungeonsTable[self.CurrentDungeonID]
  if nil == self.CurrentDungeonTableData or nil == self.CurrentDungeonTableData.BattleID then
    _SP.Logger.LogWarn(string.format("[RepeatableDungeon]:UpdateCurrentDungeonData, CurrentDungeonData is invalid, dungeonid:[%d]", self.CurrentDungeonID))
    self:DungeonGameplayExit()
    return
  end
  self.CurrentBattleID = self.CurrentDungeonTableData.BattleID[1]
  if nil == self.CurrentBattleID then
    _SP.Logger.LogWarn(string.format("[RepeatableDungeon]:UpdateCurrentDungeonData, dungeon battleid is nil, dungeonid:[%d]", self.CurrentDungeonID))
    self:DungeonGameplayExit()
    return
  end
  self.CurrentDungeonBattleTableData = self.RepeatableDungeonsBattleTable[self.CurrentBattleID]
  if nil == self.CurrentDungeonBattleTableData then
    _SP.Logger.LogWarn(string.format("[RepeatableDungeon]:UpdateCurrentDungeonData, dungeon battle data is nil, battleid:[%d]", self.CurrentBattleID))
    self:DungeonGameplayExit()
    return
  end
  self.Play_UID = msg.dungeons_info.play_id
  _SP.Logger.Log(string.format("[RepeatableDungeon]:EnterDungeonAlready, dungeonid:[%d], battleid:[%d],play_uid:[%d]", self.CurrentDungeonID, self.CurrentBattleID, self.Play_UID))
end

function s_CSM_D_RepeatableDungeonGameplaySystem:StartRepeatableDungeon()
  _SP.Logger.Log(string.format("[RepeatableDungeon]:StartRepeatableDungeon"))
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType ~= _SP.CommonDefine.ModuleType.Dungeon then
    return
  end
  self.bHasSendFinishMsg = false
  local LuaParam = {
    LuaObj = self,
    Type = self.SubModuleConfig.DungeonProcessOverrideLayer.Runtime,
    PrepareFunc = self.DealPrepare,
    SettlementFunc = self.DealSettlement,
    ExitFunc = self.DungeonGameplayExit
  }
  self.DungeonProcessSystem:StartRepeatableDungeon(LuaParam)
  self.RepeatableDungeonSystemModule:SetCurrentDungeonSystem("Dungeon", {
    DungeonID = self.CurrentDungeonID
  })
  self.OnDungeonsEnterAlready:Broadcast()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnDungeonGameplayBattleStart()
  _SP.Logger.Log("[RepeatableDungeon]:OnDungeonGameplayBattleStart")
  self.OnDungeonBattleStart:Broadcast()
  self:SwitchWeatherToBattle()
  self:ClearEnterBattleNPC()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnDungeonGameplayBattleEnd()
  _SP.Logger.Log("[RepeatableDungeon]:OnDungeonGameplayBattleEnd")
  self.OnDungeonBattleEnd:Broadcast(self.DungeonProcessSystem.bVictory)
  self:SwitchWeatherToNormal()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnDungeonGameplayExit()
  self.RepeatableDungeonSystemModule:ClearCurrentDungeonSystem()
  self.OnDungeonExit:Broadcast()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:SetConfirmAndPause()
  self.ConfirmAndPauseModule = self.ParentSubModule:GetOtherSubModule("ConfirmAndPause")
  local CurrentDungeonType = self:GetCurrentDungeonType()
  local PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.RepeatableDungeon
  if CurrentDungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldLevelBoss then
    PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.WorldLevel
  elseif CurrentDungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.CharacterTrial then
    PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.CharacterTrialDungeon
  end
  if self.ConfirmAndPauseModule ~= nil then
    local PopupDialogParams = {
      PauseType = PauseType,
      LuaObject = self,
      BattlePauseParamFunc = self.GetPauseParam,
      PauseButtonCallback = self.PauseButtonCallBack
    }
    self.PauseHandle = self.ConfirmAndPauseModule:SetPauseParam(PopupDialogParams)
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:GetPauseParam()
  return self.DungeonProcessSystem.Battle_UID, self.DungeonProcessSystem.BattleType, self.CurrentDungeonBattleTableData.BattleFieldID
end

function s_CSM_D_RepeatableDungeonGameplaySystem:PauseButtonCallBack(PauseButtonEnum)
  if self.DungeonProcessSystem.CurrentState.State == self.SubModuleConfig.DungeonProcessState.Settlement then
    _SP.Logger.Log(string.format("[RepeatableDungeon]:PauseButtonCallBack, PauseButtonEnum:%d", PauseButtonEnum))
    if PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
      self:DungeonGameplayExit()
    elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Rechallenge then
    end
  elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    self.DungeonProcessSystem:MidwayQuit()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DealPrepare()
  _SP.Logger.Log("[RepeatableDungeon]:DealPrepare")
  self:PrepareForNextBattle()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:ClearEnterBattleNPC()
  if not self.DungeonProcessSystem:IsDirectEntryBattle() then
    local FunctionalNPCSystem = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    if nil ~= FunctionalNPCSystem and nil ~= self.CurrentNPCData then
      _SP.Logger.Log(string.format("[RepeatableDungeon]:clear enter battle npc,npc id:[%d]", self.CurrentNPCData.ID))
      FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Deactive, self.CurrentNPCData)
      FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, self.CurrentNPCData)
    end
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:ClearPreviousBattle()
  _SP.Logger.Log("[RepeatableDungeon]:ClearPreviousBattle")
  if self.SettlementInteractableObjectCreateHandle ~= nil then
    _SP.Logger.Log("[RDS]:clear settlement interacting object")
    local InteractiveSystem = self:GetInteractiveSystem()
    if nil ~= InteractiveSystem then
      InteractiveSystem:FinishInteractiveAtOne(self.SettlementInteractableObjectCreateHandle.InteractingObjectInstanceID)
    end
    self.SettlementInteractableObjectCreateHandle.Delegate_OnInteractingStateChange:UnBind()
    self.SettlementInteractableObjectCreateHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.SettlementInteractableObjectCreateHandle:DestroyInteractingObject()
    self.SettlementInteractableObjectCreateHandle = nil
  end
  if nil ~= self.SettlementInteractableObjectLoadHandle then
    self.SettlementInteractableObjectLoadHandle.OnLoadingOver:UnBind()
    self.SettlementInteractableObjectLoadHandle:Cancel()
    self.SettlementInteractableObjectLoadHandle = nil
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:GetInteractingObjectSystem()
  if self.InteractingObjectSystem ~= nil then
    return self.InteractingObjectSystem
  end
  local InteractingObjectSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  if InteractingObjectSubModule then
    self.InteractingObjectSystem = InteractingObjectSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingObjectSystem
end

function s_CSM_D_RepeatableDungeonGameplaySystem:GetInteractiveSystem()
  if self.InteractiveSystem ~= nil then
    return self.InteractiveSystem
  end
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if FunctionalNPCModule then
    self.InteractiveSystem = FunctionalNPCModule:GetSubModuleSystem("InteractiveSystem")
  end
  return self.InteractiveSystem
end

function s_CSM_D_RepeatableDungeonGameplaySystem:PrepareForNextBattle()
  if self.BattleFieldModule ~= nil then
    self.BattleFieldModule:SetPlayID(self.Play_UID)
  end
  if self.bBattleAreaLoadFinish then
    _SP.Logger.Log("[RepeatableDungeon]:PrepareForNextBattle, battle area has loaded")
  else
    local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= BattleAreaSystem then
      local callback = {
        func = self.OnBattleAreaLoadFinish,
        object = self,
        TargetID = self.CurrentDungeonBattleTableData.BattleAreaID
      }
      self.bBattleAreaLoadFinish = false
      BattleAreaSystem:CreateBattleAreaForDungeon(self.CurrentDungeonBattleTableData.BattleAreaID, self.CurrentDungeonBattleTableData.BattleFieldID, callback)
    end
  end
  if self.CurrentDungeonBattleTableData.EnvironmentControl == true then
    if self.bWeatherObjectCreatedFinish then
      _SP.Logger.Log("[RepeatableDungeon]:PrepareForNextBattle,1 weather object has loaded")
    else
      local InteractingLoadSystem = self:GetInteractingObjectSystem()
      if nil ~= InteractingLoadSystem then
        self.WeatherLoadHandle = InteractingLoadSystem:LoadInteractingObject(self.SubModuleConfig.WeatherObjectID, self.ParentSubModule.SubModuleConfig.ModuleName)
        self.WeatherLoadHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver)
      else
        _SP.Logger.LogWarn(string.format("[RepeatableDungeon]:PrepareForNextBattle, InteractingLoadSystem is invalid"))
      end
    end
  else
    self.bWeatherObjectCreatedFinish = true
    _SP.Logger.Log(string.format("[RepeatableDungeon]:no EnvironmentControl"))
  end
  self:TryLoadingFinish()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnBattleAreaLoadFinish(BattleAreaID)
  _SP.Logger.Log("[RepeatableDungeon]:OnBattleAreaLoadFinish, BattleAreaID=", BattleAreaID)
  self.bBattleAreaLoadFinish = true
  self:TryLoadingFinish()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnInteractingObjectLoadOver(InteractingObjectID)
  _SP.Logger.Log(string.format("[RepeatableDungeon]:OnInteractingObjectLoadOver"))
  if self.WeatherLoadHandle ~= nil and self.SubModuleConfig.WeatherObjectID == InteractingObjectID then
    self.WeatherLoadHandle.OnLoadingOver:UnBind()
    local LocationUE = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(0, 0, 0), _SP.BaseType.FRotator:new(0, 0, 0))
    self.WeatherCreateHandle = self.WeatherLoadHandle:CreateLoadedInteractingObject(LocationUE, 0, false)
    self.WeatherCreateHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver)
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnInteractingObjectCreateOver(InteractingObjectInstanceID)
  self.bWeatherObjectCreatedFinish = true
  self.WeatherActor = self.WeatherCreateHandle:GetInteractingObjectActor(InteractingObjectInstanceID)
  self:TryLoadingFinish()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:SwitchWeatherToBattle()
  if self.WeatherActor ~= nil then
    _SP.Logger.Log(string.format("[RepeatableDungeon]:SwitchWeatherToBattle"))
    self.WeatherActor:EnableThunder()
    self.WeatherActor:EnableFog()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:SwitchWeatherToNormal()
  if self.WeatherActor ~= nil then
    _SP.Logger.Log(string.format("[RepeatableDungeon]:SwitchWeatherToNormal"))
    self.WeatherActor:DisableThunder()
    self.WeatherActor:DisableFog()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:TryLoadingFinish()
  if self.bBattleAreaLoadFinish == true and true == self.bWeatherObjectCreatedFinish then
    _SP.Logger.Log(string.format("[RepeatableDungeon]:TryLoadingFinish"))
    self.DungeonProcessSystem:DungeonGameplayPrepareReady()
    if self.DungeonProcessSystem:IsDirectEntryBattle() then
      _SP.Logger.Log(string.format("[RepeatableDungeon]:DirectEntryBattle"))
      self.DungeonProcessSystem:StartDungeonBattle()
    end
  else
    _SP.Logger.Log("[RepeatableDungeon]:TryLoadingFinish, waiting load")
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:MoveCharacterToDefaultLocation(bCombatFailed)
  _SP.Logger.Log("[RepeatableDungeon]:MoveCharacterToDefaultLocation")
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  local TransmitSystemModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil == WorldRegionModule or nil == TransmitSystemModule then
    _SP.Logger.Log(string.format("[RepeatableDungeon]:MoveCharacterToDefaultLocation, Module miss!"))
    self:EndReChallengeTransition()
    return
  end
  self.TransmitFinishHandle = TransmitSystemModule:RegisterOnTransmitFinishWithData(self, self.OnTransmitFinish)
  if bCombatFailed then
    _SP.GetSPGameSystem(UE.USPWorldStateManager):OnDieEnd()
  end
  local MapData = WorldRegionModule:GetCurrentMapData()
  local Transform = _SP.TypeConversion.NewTransform(MapData.DefaultPos, MapData.DefaultRot)
  local transmitOpts = {bPlayFadeIn = false}
  transmitOpts.bCombatFailure = bCombatFailed
  transmitOpts.bUseBirdEffect = false
  TransmitSystemModule:TransmitByTransform(Transform, transmitOpts)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnTransmitFinish()
  _SP.Logger.Log("[RepeatableDungeon]:OnTransmitFinish")
  local TransmitSystemModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if self.TransmitFinishHandle ~= nil then
    TransmitSystemModule:UnRegisterOnTransmitFinishWithData(self.TransmitFinishHandle)
    self.TransmitFinishHandle = nil
  end
  self:EndReChallengeTransition()
  self:StartRepeatableDungeon()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:StartDungeonBattle()
  _SP.Logger.Log("[RepeatableDungeon]:StartDungeonBattle")
  self.DungeonProcessSystem:StartDungeonBattle()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:GetCurrentDungeonType()
  if self.CurrentDungeonTableData ~= nil then
    local TypeInfo = self.DungeonsTypeTable[self.CurrentDungeonTableData.DungeonTypeID]
    if nil ~= TypeInfo then
      return TypeInfo.Type
    end
  end
  return nil
end

function s_CSM_D_RepeatableDungeonGameplaySystem:GetCurrentIsDirectEntryBattle()
  if self.CurrentDungeonTableData ~= nil then
    local TypeInfo = self.DungeonsTypeTable[self.CurrentDungeonTableData.DungeonTypeID]
    if nil ~= TypeInfo then
      return TypeInfo.DungeonStartBattle == _SP.DataManager.DataEnumTypeConfig.DungeonStartBattle.Direct
    end
  end
  return false
end

function s_CSM_D_RepeatableDungeonGameplaySystem:GetExitTargetMapID()
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    return nil
  end
  local TargetMapID
  local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
  if nil ~= FinishEnterMapMsg then
    TargetMapID = FinishEnterMapMsg.world_map_id
  end
  if self:GetCurrentDungeonType() == _SP.DataManager.DataEnumTypeConfig.DungeonType.House then
    local HouseReturnMapID = tonumber(_SP.SystemFunctionController:GetSystemParam("RepeatableDungeon_HouseReturnMapID"))
    _SP.Logger.Log("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>GetExitTargetMapID Get House return map %d", HouseReturnMapID or -1)
    if nil ~= HouseReturnMapID and HouseReturnMapID > 0 then
      TargetMapID = HouseReturnMapID
      _SP.Logger.Log("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>GetExitTargetMapID Target House return map %d", TargetMapID)
    elseif nil == TargetMapID then
      _SP.Logger.LogWarn("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>GetExitTargetMapID  House return map and world map are invalid")
    else
      _SP.Logger.LogWarn("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>GetExitTargetMapID  Invalid House return map, fallback MapID=%s", tostring(TargetMapID))
    end
  elseif nil == TargetMapID then
    _SP.Logger.LogWarn("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>GetExitTargetMapID  World return map is unavailable")
  end
  return TargetMapID
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DealSettlement()
  _SP.Logger.Log("[RepeatableDungeon]:DealSettlement")
  self:DungeonCurrentDataReq()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DungeonCurrentDataReq()
  local body = {
    info = {
      dungeons_id = self.CurrentDungeonID,
      battle_id = self.CurrentBattleID
    }
  }
  if _SP.NetWork:IsNetMode() then
    self.NetState = NetworkState.CurrentData
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_CURRENT_DATA, body, false)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DungeonCurrentDataRsp(msg)
  self:ClearNetState(NetworkState.CurrentData)
  _SP.Logger.Log(string.format("[RepeatableDungeon]:DungeonCurrentDataRsp"))
  if msg and 0 == msg.result then
    self:TryDungeonLeave()
  else
    _SP.Logger.LogWarn(string.format("[RepeatableDungeon]:DungeonCurrentDataRsp, unknown ret code:[%d]", msg.result or 999))
    self:DungeonGameplayExit()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:TryDungeonLeave()
  self.DungeonProcessSystem.bVictory = self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS
  _SP.Logger.Log(string.format("[RepeatableDungeon]:TryDungeonLeave, battle result:%d", self.DungeonProcessSystem.BattleResultType))
  if self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self:DealDungeonsFinish(false)
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
    self:DealDungeonsFinish(false)
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL then
    self:DealDungeonsFinish(false)
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
    self:DealDungeonsFinish(true)
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_RECHALLENGE then
  else
    _SP.Logger.LogError(string.format("[RepeatableDungeon]:TryDungeonLeave, unknown result type:[%d]", self.DungeonProcessSystem.BattleResultType))
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DealDungeonsFinish(bForceLeve)
  _SP.Logger.Log(string.format("[RepeatableDungeon]:DealDungeonsFinish"))
  if not self.DungeonProcessSystem.bVictory then
    self.BattleFieldModule:EndCurrentBattle()
  end
  self:DungeonFinishReq(bForceLeve)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DungeonFinishReq(bForceLeve)
  if self.DungeonsFinishHandle == nil then
    self.DungeonsFinishHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_FINISH.cmd, self, self.DungeonsFinishRsp)
  end
  _SP.Logger.Log(string.format("[RepeatableDungeon]:DungeonFinishReq, DungeonID:%d, bVictory:%s", self.CurrentDungeonTableData.ID, tostring(self.DungeonProcessSystem.bVictory)))
  local SettlementBody = {
    dungeons_id = self.CurrentDungeonTableData.ID,
    victory = self.DungeonProcessSystem.bVictory,
    leave = bForceLeve
  }
  if _SP.NetWork:IsNetMode() then
    self.bHasSendFinishMsg = true
    self.SettlementBody = SettlementBody
    self.NetState = NetworkState.Finish
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_FINISH, SettlementBody, false)
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DungeonsFinishRsp(msg)
  self:ClearNetState(NetworkState.Finish)
  if self.DungeonsFinishHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonsFinishHandle)
    self.DungeonsFinishHandle = nil
  end
  local bDirectSettle = true
  local CurrentTypeID = self.CurrentDungeonTableData.DungeonTypeID
  if nil ~= CurrentTypeID then
    local DungeonTypeData = self.DungeonsTypeTable[CurrentTypeID]
    if nil ~= DungeonTypeData and nil ~= DungeonTypeData.RewardMethod then
      bDirectSettle = DungeonTypeData.RewardMethod == _SP.DataManager.DataEnumTypeConfig.DungeonRewardMethod.Direct
    else
      _SP.Logger.LogWarn(string.format("[RepeatableDungeon]:DungeonTypeData is invalid, CurrentTypeID:[%d]", CurrentTypeID))
    end
  else
    _SP.Logger.LogWarn("[RepeatableDungeon]:CurrentTypeID is nil")
  end
  _SP.Logger.Log(string.format("[RepeatableDungeon]:DungeonsFinishRsp, result:[%d], bDirectSettle:[%s]", msg.result, bDirectSettle))
  if 0 == msg.result then
    self:SetDungeonSettlementUIParam(msg, false)
    if bDirectSettle then
      self:ShowDungeonSettlementUI()
    else
      self:CreateSettlementInteractableObject()
    end
    self.OnDungeonFinish:Broadcast(true)
  elseif msg.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_FAIL then
    if self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
      _SP.Logger.Log("[RepeatableDungeon]:DungeonsFinishRsp, force leave")
      self:DungeonGameplayExit()
    else
      self:SetDungeonSettlementUIParam(msg, false)
      self:ShowDungeonSettlementUI()
    end
    self.OnDungeonFinish:Broadcast(false)
  elseif msg.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_COUNT_MAX then
    self:SetDungeonSettlementUIParam(msg, true)
    if bDirectSettle then
      self:ShowDungeonSettlementUI()
    else
      self:CreateSettlementInteractableObject()
    end
    self.OnDungeonFinish:Broadcast(true)
  else
    _SP.Logger.Log("[RepeatableDungeon]:DungeonsFinishRsp: unknown result:[%d]", msg.result or 999)
    self:DungeonGameplayExit()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:SetDungeonSettlementUIParam(msg, bLimitReached)
  self.CurUIParam = nil
  self.CurUIParam = {
    DungeonType = self.DungeonProcessSystem:GetCurrentDungeonType(),
    Victory = self.SettlementBody.victory,
    RewardList = msg.reward_list,
    Result = msg.result,
    PrevWorldLevel = msg.team_lv_before,
    CurrentWorldLevel = msg.team_lv_after,
    Luaobject = self,
    DungeonID = self.DungeonProcessSystem:GetCurrentDungeonID(),
    Callback = self.DungeonGameplayExit,
    ContinuousTimes = msg.continuous_times,
    RemainCount = msg.remain_count
  }
end

function s_CSM_D_RepeatableDungeonGameplaySystem:ShowDungeonSettlementUI()
  _SP.Logger.Log("[RepeatableDungeon]:ShowDungeonSettlementUI")
  local DungeonUIDispatcherModule = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
  if nil ~= DungeonUIDispatcherModule then
    DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.ShowDungeonSettlementUI, self.CurUIParam)
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:CreateSettlementInteractableObject()
  local SettlementObjectID = self.CurrentDungeonBattleTableData.RewardNPCTemplateID
  if nil == SettlementObjectID then
    SettlementObjectID = 6064
    _SP.Logger.LogWarn("[RepeatableDungeon]:CreateSettlementInteractableObject, RewardNPCTemplateID is nil")
  end
  if nil ~= SettlementObjectID then
    self.SettlementInteractableObjectID = SettlementObjectID
    local InteractingLoadSystem = self:GetInteractingObjectSystem()
    if nil ~= InteractingLoadSystem then
      _SP.Logger.Log(string.format("[RDS]:load settlement object,objectID:[%d]", SettlementObjectID))
      self.SettlementInteractableObjectLoadHandle = InteractingLoadSystem:LoadInteractingObject(self.SettlementInteractableObjectID, self.ParentSubModule.SubModuleConfig.ModuleName)
      self.SettlementInteractableObjectLoadHandle.OnLoadingOver:Bind(self, self.OnSettlementInteractableObjectLoadOver)
    end
  else
    self:ShowDungeonSettlementUI()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnSettlementInteractableObjectLoadOver(InteractingObjectID)
  if self.SettlementInteractableObjectLoadHandle ~= nil and InteractingObjectID == self.SettlementInteractableObjectID then
    _SP.Logger.Log(string.format("[RDS]:settlement object load over,objectID:[%d]", InteractingObjectID))
    local Location = self.CurrentDungeonBattleTableData.NPCLocation[1]
    local Rotator = self.CurrentDungeonBattleTableData.NPCRotation[1]
    local LocationUE = _SP.TypeConversion.NewTransform(Location, Rotator)
    self.SettlementInteractableObjectCreateHandle = self.SettlementInteractableObjectLoadHandle:CreateLoadedInteractingObject(LocationUE, 0, true)
    self.SettlementInteractableObjectCreateHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnSettlementObjectCreateOver)
    self.SettlementInteractableObjectCreateHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnSettlementInteractableObjectStateChange)
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnSettlementObjectCreateOver(ID)
  _SP.Logger.Log(string.format("[RDS]:settlement object create over,ID:[%d]", ID))
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnSettlementInteractableObjectStateChange(ID, LastState, CurrentState)
  _SP.Logger.Log(string.format("[RDS]:settlement object state change,ID:[%d],LastState:[%d],CurrentState:[%d]", ID, LastState, CurrentState))
  if CurrentState == self.SubModuleConfig.SettlementNPCState.Interacting then
    self:ShowDungeonRewardConfirmUI()
  elseif CurrentState == self.SubModuleConfig.SettlementNPCState.Interactbale then
    local InteractiveSystem = self:GetInteractiveSystem()
    InteractiveSystem:FinishInteractiveAtOne(self.SettlementInteractableObjectCreateHandle.InteractingObjectInstanceID)
  elseif CurrentState == self.SubModuleConfig.SettlementNPCState.Finish and self.SettlementInteractableObjectCreateHandle ~= nil then
    self.SettlementInteractableObjectCreateHandle:SendLogicEvent("LogicEvent_FinishInteract")
    local InteractiveSystem = self:GetInteractiveSystem()
    InteractiveSystem:FinishInteractiveAtOne(self.SettlementInteractableObjectCreateHandle.InteractingObjectInstanceID)
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:ShowDungeonRewardConfirmUI()
  _SP.Logger.Log("[RepeatableDungeon]:ShowDungeonRewardConfirmUI")
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if nil ~= RepeatableDungeonSystem then
    RepeatableDungeonSystem:ShowDungeonRewardConfirmUI(self.CurrentDungeonTableData.ID, self, self.OnHandleDungeonSettlementOption)
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:HideDungeonRewardConfirmUI()
  _SP.Logger.Log(string.format("[RepeatableDungeon]:HideDungeonRewardConfirmUI"))
  if self.SettlementInteractableObjectCreateHandle ~= nil then
    self.SettlementInteractableObjectCreateHandle:SendLogicEvent("LogicEvent_StopInteract")
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnHandleDungeonSettlementOption(Option, Params)
  if nil ~= Option then
    _SP.Logger.Log(string.format("[RepeatableDungeon]:OnHandleDungeonSettlementOption, Option:[%d]", Option))
  end
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if nil ~= RepeatableDungeonSystem then
    if Option == RepeatableDungeonSystem.SubModuleConfig.SelectOption.Close then
      self:HideDungeonRewardConfirmUI()
      local InteractiveSystem = self:GetInteractiveSystem()
      if nil ~= InteractiveSystem then
        InteractiveSystem:FinishInteractiveAtOne(self.SettlementInteractableObjectCreateHandle.InteractingObjectInstanceID)
      end
    else
      local InteractiveSystem = self:GetInteractiveSystem()
      if nil ~= InteractiveSystem then
        InteractiveSystem:FinishInteractive(self.SettlementInteractableObjectCreateHandle.InteractingObjectInstanceID)
      end
      local RewardBody = {
        method = Option,
        id = {
          business_type = 1,
          business_param = self.CurrentDungeonID
        }
      }
      if Params and Params.MultiRate then
        self.CurUIParam = self.CurUIParam or {}
        self.CurUIParam.MultiRate = Params.MultiRate
      end
      self:DungeonGetRewardReq(RewardBody)
    end
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DungeonGetRewardReq(RewardBody)
  if _SP.NetWork:IsNetMode() and nil ~= RewardBody then
    self.RewardBody = RewardBody
    self.NetState = NetworkState.Reward
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_GET_REWARD, RewardBody, false)
    _SP.Logger.Log("[RepeatableDungeon]:DungeonGetRewardReq")
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DungeonGetRewardRsp(msg)
  self:ClearNetState(NetworkState.Reward)
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if self.RewardBody ~= nil and nil ~= self.CurUIParam then
    if self.RewardBody.method == RepeatableDungeonSystem.SubModuleConfig.SelectOption.Abandon then
      _SP.Logger.Log("[RepeatableDungeon]:DungeonGetRewardRsp, giveup")
      self:DungeonGameplayExit()
    else
      self.CurUIParam.Result = msg.result
      self.CurUIParam.RewardList = msg.items
      self.CurUIParam.ExtraRewardList = msg.extra_items
      self.CurUIParam.MultiActItems = msg.multi_act_items
      self:ShowDungeonSettlementUI()
    end
  else
    _SP.Logger.LogWarn("[RepeatableDungeon]:DungeonGetRewardRsp, self info invalid")
    self:DungeonGameplayExit()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:DungeonGameplayExit()
  _SP.Logger.Log("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>DungeonGameplayExit  Exit requested")
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local TargetMapID = self:GetExitTargetMapID()
    if nil ~= TargetMapID then
      _SP.Logger.LogFormat("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>DungeonGameplayExit  Return MapID=%d", TargetMapID)
      WorldRegionModule:TravelToMapFormal(TargetMapID, true, true, self, self.OnTravelToMap)
    else
      _SP.Logger.LogWarn("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>DungeonGameplayExit  Exit target map is invalid")
    end
  end
  if not self.bHasSendFinishMsg then
    self:DungeonFinishReq(true)
    self.bHasSendFinishMsg = true
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnTravelToMap()
  local DungeonID = self.CurrentDungeonID or 0
  _SP.SystemFunctionController:SetSystemParam("RepeatableDungeonsAutoOpen_DungeonFinish", DungeonID)
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local TargetMapID = self:GetExitTargetMapID()
    if nil ~= TargetMapID then
      _SP.Logger.LogFormat("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>OnTravelToMap  Return MapID=%d", TargetMapID)
      WorldRegionModule:ReleaseHoldForTravelToMap(TargetMapID)
    else
      _SP.Logger.LogWarn("[RepeatableDungeon] s_CSM_D_RepeatableDungeonGameplaySystem=>OnTravelToMap  Exit target map is invalid")
    end
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:ReChallengeReq()
  _SP.Logger.Log("[RepeatableDungeon]:ReChallengeReq")
  local body = {
    dungeons_id = self.CurrentDungeonID
  }
  if _SP.NetWork:IsNetMode() then
    self.NetState = NetworkState.Replay
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_REPLAY, body, false)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:ReChallengeRsp(msg)
  self:ClearNetState(NetworkState.Replay)
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    BattleFieldModule:DestroyBattleGeneratedObjects()
    BattleFieldModule:DestroyBattleMonster()
  end
  if msg and 0 == msg.result then
    local bCombatFailed = not self.DungeonProcessSystem.bVictory
    if nil ~= msg.play_id then
      self.Play_UID = msg.play_id
    end
    _SP.Logger.Log("[RepeatableDungeon]:ReChallengeRsp,comtbat failed:[%s],play_uid:[%d]", bCombatFailed, self.Play_UID)
    self:ReCreateEnterBattleNPC()
    self:ClearPreviousBattle()
    self:MoveCharacterToDefaultLocation(bCombatFailed)
    self.OnDungeonRechallenge:Broadcast()
  else
    _SP.Logger.LogWarn(string.format("[RepeatableDungeon]:ReChallengeRsp, unknown result:[%s]", msg.result))
    self:EndReChallengeTransition()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:ReChallengeImp()
  _SP.Logger.Log("[RepeatableDungeon]:ReChallengeImp")
  local DungeonUIDispatcherModule = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
  if nil ~= DungeonUIDispatcherModule then
    DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.CloseDungeonSettlementUI)
  end
  if nil == self.ReChallengeTransitionID then
    self.ReChallengeTransitionID = _SP.UIManager:StartTransition(1, 0.2, "RepeatableDungeon:ReChallenge")
  end
  self:ReChallengeReq()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:EndReChallengeTransition()
  if self.ReChallengeTransitionID == nil then
    return
  end
  _SP.UIManager:EndTransition(self.ReChallengeTransitionID, nil, "RepeatableDungeon:EndReChallenge")
  self.ReChallengeTransitionID = nil
end

function s_CSM_D_RepeatableDungeonGameplaySystem:ReCreateEnterBattleNPC()
  if not self.DungeonProcessSystem:IsDirectEntryBattle() then
    local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    if nil ~= FunctionalNPCModule and nil ~= self.CurrentNPCData then
      _SP.Logger.Log("[RepeatableDungeon]:recreate enter battle npc")
      FunctionalNPCModule:CustomInstanceStateChange(UE.ESPLEInstancesState.Load, self.CurrentNPCData)
      FunctionalNPCModule:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, self.CurrentNPCData)
    end
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:RegisterDungeonBattleStart(luaobject, callback, ...)
  return self.OnDungeonBattleStart:Register(luaobject, callback, ...)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:RegisterDungeonBattleEnd(luaobject, callback, ...)
  return self.OnDungeonBattleEnd:Register(luaobject, callback, ...)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:RegisterDungeonsEnterAlready(luaobject, callback, ...)
  return self.OnDungeonsEnterAlready:Register(luaobject, callback, ...)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:RegisterDungeonExit(luaobject, callback, ...)
  return self.OnDungeonExit:Register(luaobject, callback, ...)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:RegisterDungeonFinish(luaobject, callback, ...)
  return self.OnDungeonFinish:Register(luaobject, callback, ...)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:UnRegisterDungeonBattleStart(BindID)
  self.OnDungeonBattleStart:UnRegister(BindID)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:UnRegisterDungeonBattleEnd(BindID)
  self.OnDungeonBattleEnd:UnRegister(BindID)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:UnRegisterDungeonsEnterAlready(BindID)
  self.OnDungeonsEnterAlready:UnRegister(BindID)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:UnRegisterDungeonExit(BindID)
  self.OnDungeonExit:UnRegister(BindID)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:UnRegisterDungeonFinish(BindID)
  self.OnDungeonFinish:UnRegister(BindID)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:RegisterDungeonRechallenge(luaobject, callback, ...)
  return self.OnDungeonRechallenge:Register(luaobject, callback, ...)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:UnRegisterDungeonRechalenge(BindID)
  self.OnDungeonRechallenge:UnRegister(BindID)
end

function s_CSM_D_RepeatableDungeonGameplaySystem:GetCurrentDungeonID()
  return self.CurrentDungeonID
end

function s_CSM_D_RepeatableDungeonGameplaySystem:OnEstablish()
  if self.NetState == NetworkState.CurrentData then
    _SP.Logger.Log("[RDS]:on establish,resend current data request")
    self:DungeonCurrentDataReq()
  elseif self.NetState == NetworkState.Finish then
    _SP.Logger.Log("[RDS]:on establish,resend finish request")
    self:DungeonFinishReq(self.SettlementBody.leave)
  elseif self.NetState == NetworkState.Reward then
    _SP.Logger.Log("[RDS]:on establish,resend get reward request")
    self:DungeonGetRewardReq(self.RewardBody)
  elseif self.NetState == NetworkState.Replay then
    _SP.Logger.Log("[RDS]:on establish,resend replay request")
    self:ReChallengeReq()
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:ClearNetState(ExpectedState)
  if self.NetState == ExpectedState then
    self.NetState = NetworkState.None
  end
end

function s_CSM_D_RepeatableDungeonGameplaySystem:Debug_RDS_Rechallenge()
  _SP.Logger.Log(string.format("[RepeatableDungeon]:Debug_RDS_Rechallenge"))
  self:ReChallengeImp()
end

function s_CSM_D_RepeatableDungeonGameplaySystem:Debug_RDS_ForceExit()
  _SP.Logger.Log("[RDS]:Debug_RDS_ForceExit")
  self.DungeonProcessSystem:MidwayQuit()
end

return s_CSM_D_RepeatableDungeonGameplaySystem
