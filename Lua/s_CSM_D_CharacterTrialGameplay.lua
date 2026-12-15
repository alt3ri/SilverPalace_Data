local s_CSM_D_CharacterTrialGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TUTORIAL_BINDINGS = {
  Player = {
    ModuleName = "PlayerTutorial",
    GroupName = "PlayerTutorialSMGroup",
    LoadFunc = "LoadPlayerTutorialByDungeonID",
    ReleaseFunc = "ReleasePlayerTutorialLoadHandle",
    GetMonstersFunc = "GetPlayerTutorialMonsters",
    StartFunc = "StartPlayerTutorial"
  },
  Combat = {
    ModuleName = "CombatTutorial",
    GroupName = "CombatTutorialSMGroup",
    LoadFunc = "LoadCombatTutorialByDungeonID",
    ReleaseFunc = "ReleaseCombatTutorialLoadHandle",
    GetMonstersFunc = "GetCombatTutorialMonsters",
    StartFunc = "StartCombatTutorial"
  }
}

function s_CSM_D_CharacterTrialGameplay:OnConstruct()
  self.bFinishedTrain = false
  self.bSelected = false
  self.TrainingBattleID = -1
  self.RealBattleID = -1
  self.CurrentBattleID = -1
  self.bFirstBattlePrepared = false
  self.TrainingBattleAssetLoadHandle = -1
  self.RealBattleAssetLoadHandle = -1
  self.BattleAssetLoadHandle = -1
  self.CurrentNPCLocation = nil
  self.TutorialBinding = TUTORIAL_BINDINGS.Player
  self.SwitchModules = {}
  self.bWaitingSettleResponse = false
  self.bWaitingFinishResponse = false
  self.ObtainItemsUIClosedHandle = nil
  self.OnCharacterTrialEnterAlreadyDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBattleStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBattleEndDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNPCShowFinishDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCharacterTrialRechallengeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DungeonProcessSystem = self.ParentSubModule.SubSystems.DungeonProcessSystem
  self.RepeatableDungeonsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  self.RepeatableDungeonsBattleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable)
  self.DungeonsTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable)
  self.RepeatableDungeonClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  self.CombatTutorialTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CombatTutorial)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_D_CharacterTrialGameplay:OnInitialize()
  if not self.bSelected then
    return
  end
  self:SetConfirmAndPause()
  self.OnDungeonBattleStartHandle = self.DungeonProcessSystem:RegisterDungeonBattleStart(self, self.OnBattleStart)
  self.OnDungeonBattleEndHandle = self.DungeonProcessSystem:RegisterDungeonBattleEnd(self, self.OnBattleEnd)
  local SpotlightID = self:GetSpotLightID()
  if SpotlightID > 0 then
    local SpotlightModule = _SP.ModuleManager:GetSubModule("SpotLight")
    if nil ~= SpotlightModule then
      SpotlightModule:AddSpotLight(SpotlightModule.SubModuleConfig.SpotLightKey.CharacterTrial, SpotlightID)
    end
  end
end

function s_CSM_D_CharacterTrialGameplay:OnActive(WaitingList)
  if not self.bSelected then
    return
  end
  local TutorialModule = self:GetTutorialModule()
  if nil ~= TutorialModule then
    local Binding = self.TutorialBinding
    self.loadHandle = TutorialModule[Binding.LoadFunc](TutorialModule, self.DungeonInfo.dungeons_id, self, self.OnTutorialLoaded)
    if nil ~= self.loadHandle then
      self.WaitingListHandle = WaitingList:RegisterWaitingList("s_CSM_D_CharacterTrialGameplay:OnActive " .. Binding.LoadFunc .. ":" .. self.DungeonInfo.dungeons_id)
    end
  else
    _SP.Logger.LogError(string.format("s_CSM_D_CharacterTrialGameplay:OnActive tutorial submodule is nil:%s", self.TutorialBinding.ModuleName))
  end
  self:StartCharacterTrialDungeon()
  self.OnCharacterTrialEnterAlreadyDelegate:Broadcast(self.DungeonInfo.dungeons_id)
end

function s_CSM_D_CharacterTrialGameplay:OnTutorialLoaded(BattleAssetLoadHandle)
  self.TrainingBattleAssetLoadHandle = BattleAssetLoadHandle
  if not self:HasRealBattleStage() then
    self:ReleaseWaitingList()
    return
  end
  local RealBattleInfo = self.RepeatableDungeonsBattleTable[self.RealBattleID]
  local GameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
  if nil ~= RealBattleInfo and nil ~= GameplayFightModule then
    self.RealBattleAssetLoadHandle = GameplayFightModule:LoadBattleAssets(RealBattleInfo.BattleFieldID, self, self.OnRealBattleAssetLoadFinish, false, nil, "PlayerTutorialModule", _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_REPEAT_DUNGEON, self.DungeonInfo.dungeons_id) or -1
    if self.RealBattleAssetLoadHandle > 0 then
      return
    end
  end
  _SP.Logger.LogWarn(string.format("s_CSM_D_CharacterTrialGameplay:OnTutorialLoaded, failed to load real battle asset, RealBattleID:%d", self.RealBattleID))
  self:ReleaseWaitingList()
end

function s_CSM_D_CharacterTrialGameplay:OnRealBattleAssetLoadFinish(BattleFieldID, AssetLoadHandle)
  if self.RealBattleAssetLoadHandle == AssetLoadHandle then
    self:ReleaseWaitingList()
  end
end

function s_CSM_D_CharacterTrialGameplay:ReleaseWaitingList()
  if self.WaitingListHandle ~= nil then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self:ReleaseTutorialLoadHandle()
end

function s_CSM_D_CharacterTrialGameplay:ReleaseTutorialLoadHandle()
  if self.loadHandle == nil then
    return
  end
  local TutorialModule = self:GetTutorialModule()
  if nil ~= TutorialModule then
    TutorialModule[self.TutorialBinding.ReleaseFunc](TutorialModule, self.loadHandle)
  end
  self.loadHandle = nil
end

function s_CSM_D_CharacterTrialGameplay:OnUnInitialize()
  local SpotlightModule = _SP.ModuleManager:GetSubModule("SpotLight")
  if nil ~= SpotlightModule then
    SpotlightModule:RemoveSpotLight(SpotlightModule.SubModuleConfig.SpotLightKey.CharacterTrial)
  end
  if nil ~= self.OnDungeonBattleStartHandle then
    self.DungeonProcessSystem:UnRegisterDungeonBattleStart(self.OnDungeonBattleStartHandle)
    self.OnDungeonBattleStartHandle = nil
  end
  if nil ~= self.OnDungeonBattleEndHandle then
    self.DungeonProcessSystem:UnRegisterDungeonBattleEnd(self.OnDungeonBattleEndHandle)
    self.OnDungeonBattleEndHandle = nil
  end
  if nil ~= self.DungeonsFinishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonsFinishHandle)
    self.DungeonsFinishHandle = nil
  end
  if nil ~= self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
  self:ReleaseTutorialLoadHandle()
  self.bSelected = false
  self.bFinishedTrain = false
  self.TutorialBinding = TUTORIAL_BINDINGS.Player
  self.CurrentNPCLocation = nil
  self.bFirstBattlePrepared = false
  self.bWaitingSettleResponse = false
  self.bWaitingFinishResponse = false
  self:UnRegisterWaitObtainItemsUIClosed()
  self.SwitchModules = {}
end

function s_CSM_D_CharacterTrialGameplay:DungeonsEnterAlready(msg)
  self.bSelected = true
  self:UpdateCurrentDungeonData(msg)
  if self.RepeatableDungeonsBattleTable[self.CurrentBattleID] == nil or self:HasRealBattleStage() and nil == self.RepeatableDungeonsBattleTable[self.RealBattleID] then
    _SP.Logger.LogWarn(string.format("s_CSM_D_CharacterTrialGameplay:DungeonsEnterAlready, invalid battle id, DungeonID:%d", self.DungeonInfo.dungeons_id))
    return
  end
  table.insert(self.SwitchModules, self.TutorialBinding.GroupName)
  _SP.ModuleManager:StartSwitchSubModuleGroup(self.SwitchModules, {})
  self:SetDungeonProcessInfo()
end

function s_CSM_D_CharacterTrialGameplay:UpdateCurrentDungeonData(msg)
  self.DungeonInfo = msg.dungeons_info or msg.info
  if self.RepeatableDungeonsTable ~= nil and nil ~= self.RepeatableDungeonsTable[self.DungeonInfo.dungeons_id] then
    self.CurrentDungeonTableData = self.RepeatableDungeonsTable[self.DungeonInfo.dungeons_id]
    local bCombatTutorial = nil ~= self.CombatTutorialTable and nil ~= self.CombatTutorialTable[self.DungeonInfo.dungeons_id]
    self.TutorialBinding = bCombatTutorial and TUTORIAL_BINDINGS.Combat or TUTORIAL_BINDINGS.Player
    local BattleIDList = self.CurrentDungeonTableData.BattleID
    local BattleIDCount = nil ~= BattleIDList and #BattleIDList or 0
    if 2 == BattleIDCount then
      self.TrainingBattleID = BattleIDList[1]
      self.RealBattleID = BattleIDList[2]
      self.CurrentBattleID = self.TrainingBattleID
    elseif 1 == BattleIDCount then
      self.TrainingBattleID = BattleIDList[1]
      self.RealBattleID = -1
      self.CurrentBattleID = self.TrainingBattleID
    else
      _SP.Logger.LogWarn(string.format("s_CSM_D_CharacterTrialGameplay:UpdateCurrentDungeonData, wrong battle config, Dungeon ID:%d BattleIDCount:%d", self.DungeonInfo.dungeons_id, BattleIDCount))
    end
    _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:UpdateCurrentDungeonData, DungeonID:%d, TrainingBattleID:%d, RealBattleID:%d, CombatTutorial:%s", self.DungeonInfo.dungeons_id, self.TrainingBattleID, self.RealBattleID, tostring(self:IsCombatTutorialDungeon())))
  else
    _SP.Logger.LogWarn(string.format("s_CSM_D_CharacterTrialGameplay:UpdateCurrentDungeonData, invalid dungeon ID:%d", self.DungeonInfo.dungeons_id))
  end
end

function s_CSM_D_CharacterTrialGameplay:SetDungeonProcessInfo()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:SetDungeonProcessInfo"))
  local tutorialMonsters
  local TutorialModule = self:GetTutorialModule()
  if nil ~= TutorialModule and self.CurrentBattleID == self.TrainingBattleID then
    tutorialMonsters = TutorialModule[self.TutorialBinding.GetMonstersFunc](TutorialModule)
  end
  local InfoRequiredByProcess = {
    BattleID = self.CurrentBattleID,
    DungeonID = self.DungeonInfo.dungeons_id,
    DungeonType = self:GetCurrentDungeonType(),
    MonsterLevel = 0,
    DungeonTime = self.CurrentDungeonTableData.DungeonTime or 1800,
    BattleAssetLoadHandle = self.TrainingBattleAssetLoadHandle,
    BattleFieldID = self.RepeatableDungeonsBattleTable[self.CurrentBattleID].BattleFieldID,
    BattleAreaID = self.RepeatableDungeonsBattleTable[self.CurrentBattleID].BattleAreaID,
    LimitTime = self.RepeatableDungeonsBattleTable[self.CurrentBattleID].LimitTime,
    BattleStartTime = 0,
    MonsterAttributeScaleID = nil,
    MonsterAttributeRateMap = nil,
    AffixID = nil,
    IsDirectEntryBattle = false,
    MonsterInBattleWave = tutorialMonsters
  }
  self.DungeonProcessSystem:UpdateDungeonInfo(InfoRequiredByProcess)
end

function s_CSM_D_CharacterTrialGameplay:GetCurrentDungeonType()
  if self.CurrentDungeonTableData ~= nil then
    local TypeInfo = self.DungeonsTypeTable[self.CurrentDungeonTableData.DungeonTypeID]
    if nil ~= TypeInfo then
      return TypeInfo.Type
    end
  end
  return nil
end

function s_CSM_D_CharacterTrialGameplay:GetDungeonTypeByID(DungeonID)
  if self.RepeatableDungeonsTable ~= nil and nil ~= self.DungeonsTypeTable and self.RepeatableDungeonsTable[DungeonID] ~= nil and nil ~= self.RepeatableDungeonsTable[DungeonID].DungeonTypeID then
    local TypeInfo = self.DungeonsTypeTable[self.RepeatableDungeonsTable[DungeonID].DungeonTypeID]
    if nil ~= TypeInfo then
      return TypeInfo.Type
    end
  end
  return nil
end

function s_CSM_D_CharacterTrialGameplay:GetCurrentCharacterTrialInfo()
  if self.RepeatableDungeonClientTable and self.DungeonInfo and self.DungeonInfo.dungeons_id then
    local TableInfo = self.RepeatableDungeonClientTable[self.DungeonInfo.dungeons_id]
    if TableInfo then
      return self.DungeonInfo.dungeons_id, TableInfo.CharacterID
    end
  end
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:GetCurrentCharacterTrialInfo, no info"))
  return nil
end

function s_CSM_D_CharacterTrialGameplay:IsCharacterTrialDungeon()
  return self.bSelected
end

function s_CSM_D_CharacterTrialGameplay:HasRealBattleStage()
  return self.RealBattleID > 0
end

function s_CSM_D_CharacterTrialGameplay:IsCombatTutorialDungeon()
  return self.TutorialBinding == TUTORIAL_BINDINGS.Combat
end

function s_CSM_D_CharacterTrialGameplay:GetTutorialModule()
  return self.ParentSubModule:GetOtherSubModule(self.TutorialBinding.ModuleName)
end

function s_CSM_D_CharacterTrialGameplay:GetSpotLightID()
  if self.DungeonInfo and self.DungeonInfo.dungeons_id then
    local ClientTableData = self.RepeatableDungeonClientTable[self.DungeonInfo.dungeons_id]
    if nil ~= ClientTableData and nil ~= ClientTableData.ShowSpotLight and ClientTableData.ShowSpotLight > 0 then
      self.SpotlightID = ClientTableData.ShowSpotLight
      return ClientTableData.ShowSpotLight
    else
      return -1
    end
  end
  return -1
end

function s_CSM_D_CharacterTrialGameplay:StartCharacterTrialDungeon()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:StartCharacterTrialDungeon"))
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType ~= _SP.CommonDefine.ModuleType.Dungeon then
    return
  end
  local LuaParam = {
    LuaObj = self,
    Type = self.SubModuleConfig.DungeonProcessOverrideLayer.Runtime,
    PrepareFunc = self.DealPrepare,
    SettlementFunc = self.DealSettlement,
    ExitFunc = self.DealExit
  }
  self.DungeonProcessSystem:StartRepeatableDungeon(LuaParam)
end

function s_CSM_D_CharacterTrialGameplay:StartBattle()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:StartBattle"))
  if self:IsCombatTutorialDungeon() and self.CurrentBattleID == self.TrainingBattleID then
    local TutorialModule = self:GetTutorialModule()
    if nil ~= TutorialModule then
      TutorialModule:PrepareCombatTutorialBattle()
    end
  end
  self:SetDungeonProcessInfo()
  local CurrentBattleInfo = self.RepeatableDungeonsBattleTable[self.CurrentBattleID]
  if nil ~= CurrentBattleInfo then
    local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= BattleAreaSystem then
      local callback = {
        func = self.OnBattleAreaLoadFinish,
        object = self,
        TargetID = CurrentBattleInfo.BattleAreaID
      }
      BattleAreaSystem:CreateBattleAreaForDungeon(CurrentBattleInfo.BattleAreaID, CurrentBattleInfo.BattleFieldID, callback)
      _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:CreateBattleAreaForDungeon, BattleAreaID:%d, BattleFieldID:%d", CurrentBattleInfo.BattleAreaID, CurrentBattleInfo.BattleFieldID))
    end
  end
end

function s_CSM_D_CharacterTrialGameplay:DealPrepare()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:DealPrepare"))
  self:PrepareForNextBattle()
end

function s_CSM_D_CharacterTrialGameplay:PrepareForNextBattle()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:PrepareForNextBattle"))
  if self.bFirstBattlePrepared then
    self:MoveCharacterToDefaultLocation()
  end
  self.bFirstBattlePrepared = true
  local BattleInfo
  if not self:HasRealBattleStage() or not self.bFinishedTrain then
    BattleInfo = self.RepeatableDungeonsBattleTable[self.TrainingBattleID]
  else
    BattleInfo = self.RepeatableDungeonsBattleTable[self.RealBattleID]
  end
  if nil ~= BattleInfo then
    local NPCTemplateID = nil ~= BattleInfo.NPCTemplateID and BattleInfo.NPCTemplateID[1] or nil
    local NPCLocation = nil ~= BattleInfo.NPCLocation and BattleInfo.NPCLocation[1] or nil
    if nil == NPCTemplateID or nil == NPCLocation then
      _SP.Logger.LogWarn(string.format("s_CSM_D_CharacterTrialGameplay:PrepareForNextBattle, no NPC config, auto start battle, BattleID:%d", self.CurrentBattleID))
      self:StartBattle()
      return
    end
    self.CurrentNPCLocation = NPCLocation
    local FunctionalNPCSystem = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    if nil ~= FunctionalNPCSystem then
      local NPCData = {
        ID = BattleInfo.NPCTemplateID[1],
        Position = BattleInfo.NPCLocation[1],
        Rotation = BattleInfo.NPCRotation[1],
        Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC,
        TemplateID = BattleInfo.NPCTemplateID[1]
      }
      local callback = {
        func = self.OnNPCShowFinish,
        object = self
      }
      self.CurrentNPCData = NPCData
      FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData, callback)
      FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, callback)
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_D_CharacterTrialGameplay:PrepareForNextBattle, invalid battle info"))
  end
end

function s_CSM_D_CharacterTrialGameplay:MoveCharacterToDefaultLocation()
  _SP.Logger.Log("[CTG]:Move character to default location")
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  local TransmitSystemModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil == WorldRegionModule or nil == TransmitSystemModule then
    _SP.Logger.LogWarn("[CTG]:Move character to default location, module miss")
    return
  end
  local MapData = WorldRegionModule:GetCurrentMapData()
  if nil == MapData then
    _SP.Logger.LogWarn("[CTG]:move to default location,mapdata is nil")
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(MapData.DefaultPos, MapData.DefaultRot)
  local TransmitOpts = {bPlayFadeIn = true}
  TransmitSystemModule:TransmitByTransform(Transform, TransmitOpts)
end

function s_CSM_D_CharacterTrialGameplay:ClearPreviousNPC()
  local FunctionalNPCSystem = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCSystem and nil ~= self.CurrentNPCData then
    _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:ClearPreviousNPC, CurrentNPCID:[%d]", self.CurrentNPCData.ID))
    FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Deactive, self.CurrentNPCData)
    FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, self.CurrentNPCData)
  end
end

function s_CSM_D_CharacterTrialGameplay:DealSettlement()
  if self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
    _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:DealSettlement, force exit"))
    self:DealExit()
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self.DungeonProcessSystem.bVictory = true
    if self.bFinishedTrain == false then
      local bWaitResponse = _SP.NetWork:IsNetMode()
      self.bWaitingSettleResponse = bWaitResponse
      self:DungeonFinishReq(false)
      if bWaitResponse then
        return
      end
    end
    self:ContinueToNextBattle()
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_RECHALLENGE then
    _SP.Logger.Log("[CTG]:Deal settlement, rechallenge")
    self:DestroyCurrentBattleArea()
    self:StartCharacterTrialDungeon()
  else
    self:DealExit()
    _SP.Logger.LogWarn(string.format("s_CSM_D_CharacterTrialGameplay:DealSettlement, invalid battle result type:[%d]", self.DungeonProcessSystem.BattleResultType))
  end
end

function s_CSM_D_CharacterTrialGameplay:DungeonFinishReq(bForceExit)
  _SP.Logger.Log("s_CSM_D_CharacterTrialGameplay:DungeonFinishReq")
  if self.DungeonsFinishHandle == nil then
    self.DungeonsFinishHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_FINISH.cmd, self, self.DungeonFinishRsp)
  end
  local SettlementBody = {
    dungeons_id = self.CurrentDungeonTableData.ID,
    victory = self.DungeonProcessSystem.bVictory,
    leave = bForceExit
  }
  if _SP.NetWork:IsNetMode() then
    self.SettlementBody = SettlementBody
    self.bWaitingFinishResponse = true
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_FINISH, SettlementBody, false)
  end
end

function s_CSM_D_CharacterTrialGameplay:DungeonFinishRsp(msg)
  _SP.Logger.Log("s_CSM_D_CharacterTrialGameplay:DungeonFinishRsp")
  self.bWaitingFinishResponse = false
  if self.DungeonsFinishHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonsFinishHandle)
    self.DungeonsFinishHandle = nil
  end
  local bContinueAfterResponse = self.bWaitingSettleResponse
  self.bWaitingSettleResponse = false
  local UIParam = {}
  if nil ~= msg and 0 == msg.result then
    for _, v in pairs(msg.reward_list or {}) do
      table.insert(UIParam, {
        id = tonumber(v.item_id),
        num = tonumber(v.item_num)
      })
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_D_CharacterTrialGameplay:DungeonFinishRsp, invalid msg, result:[%s]", nil ~= msg and tostring(msg.result) or "nil"))
  end
  if #UIParam > 0 then
    _SP.Logger.Log("s_CSM_D_CharacterTrialGameplay:DungeonFinishRsp, show reward popup")
    local SwitcherHandle = _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", UIParam, "ObtainItemsUI")
    if nil ~= SwitcherHandle and bContinueAfterResponse then
      self:RegisterWaitObtainItemsUIClosed()
      return
    end
  end
  if bContinueAfterResponse then
    self:ContinueToNextBattle()
  end
end

function s_CSM_D_CharacterTrialGameplay:ContinueToNextBattle()
  _SP.Logger.Log("[CTG]:Continue to next battle")
  self:ClearPreviousBattle()
  if not self:HasRealBattleStage() then
    return
  end
  self:StartCharacterTrialDungeon()
end

function s_CSM_D_CharacterTrialGameplay:RegisterWaitObtainItemsUIClosed()
  local ObtainItemsPopup = _SP.ModuleManager:GetSubModule("ObtainItemsPopup")
  if nil == ObtainItemsPopup then
    _SP.Logger.LogWarn("[CTG]:Wait obtain items UI closed, ObtainItemsPopup miss")
    self:ContinueToNextBattle()
    return
  end
  self.ObtainItemsUIClosedHandle = ObtainItemsPopup:RegisterOnObtainItemsUIClosedDelegate(self, self.OnObtainItemsUIClosed)
end

function s_CSM_D_CharacterTrialGameplay:UnRegisterWaitObtainItemsUIClosed()
  if self.ObtainItemsUIClosedHandle == nil then
    return
  end
  local ObtainItemsPopup = _SP.ModuleManager:GetSubModule("ObtainItemsPopup")
  if nil ~= ObtainItemsPopup then
    ObtainItemsPopup:UnRegisterOnObtainItemsUIClosedDelegate(self.ObtainItemsUIClosedHandle)
  end
  self.ObtainItemsUIClosedHandle = nil
end

function s_CSM_D_CharacterTrialGameplay:OnObtainItemsUIClosed()
  _SP.Logger.Log("[CTG]:Obtain items UI closed, continue to next battle")
  self:UnRegisterWaitObtainItemsUIClosed()
  self:ContinueToNextBattle()
end

function s_CSM_D_CharacterTrialGameplay:DealExit()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:DealExit"))
  self:UnRegisterWaitObtainItemsUIClosed()
  self.bWaitingSettleResponse = false
  self:UnloadPreloadedBattleAssets()
  if self.bSelected and #self.SwitchModules > 0 then
    _SP.ModuleManager:StartSwitchSubModuleGroup({}, self.SwitchModules)
  end
  self:DungeonFinishReq(true)
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.LogFormat("s_CSM_D_CharacterTrialGameplay:DealExit, back to mapid=%d", FinishEnterMapMsg.world_map_id)
    WorldRegionModule:TravelToMapFormal(FinishEnterMapMsg.world_map_id, true, true, self, self.OnTravelToMap)
  end
  _SP.SystemFunctionController:SetSystemParam("RepeatableDungeonsAutoOpen_DungeonFinish", self.DungeonInfo.dungeons_id)
end

function s_CSM_D_CharacterTrialGameplay:UnloadPreloadedBattleAssets()
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    return
  end
  for _, Handle in ipairs({
    self.TrainingBattleAssetLoadHandle,
    self.RealBattleAssetLoadHandle
  }) do
    if Handle > 0 then
      _SP.Logger.LogFormat("s_CSM_D_CharacterTrialGameplay:UnloadPreloadedBattleAssets, handle:%d", Handle)
      BattleFieldModule:UnloadBattleFieldAssets(Handle)
    end
  end
  self.TrainingBattleAssetLoadHandle = -1
  self.RealBattleAssetLoadHandle = -1
  self.BattleAssetLoadHandle = -1
end

function s_CSM_D_CharacterTrialGameplay:OnTravelToMap()
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.LogFormat("s_CSM_D_CharacterTrialGameplay:OnTravelToMap, back to mapid=%d", FinishEnterMapMsg.world_map_id)
    WorldRegionModule:ReleaseHoldForTravelToMap(FinishEnterMapMsg.world_map_id)
  end
end

function s_CSM_D_CharacterTrialGameplay:OnBattleAreaLoadFinish(BattleAreaID)
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:OnBattleAreaLoadFinish, BattleAreaID:%d", BattleAreaID))
  self.DungeonProcessSystem:DungeonGameplayPrepareReady()
  self.DungeonProcessSystem:StartDungeonBattle()
end

function s_CSM_D_CharacterTrialGameplay:OnBattleStart()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:OnBattleStart"))
  self:ClearPreviousNPC()
  local bCharacterTraining = self.CurrentBattleID == self.TrainingBattleID
  self.OnBattleStartDelegate:Broadcast(bCharacterTraining)
  if bCharacterTraining then
    local TutorialModule = self:GetTutorialModule()
    if nil ~= TutorialModule then
      TutorialModule[self.TutorialBinding.StartFunc](TutorialModule)
    end
  end
end

function s_CSM_D_CharacterTrialGameplay:OnBattleEnd()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:OnBattleEnd"))
  local bCharacterTraining = self.CurrentBattleID == self.TrainingBattleID
  self.OnBattleEndDelegate:Broadcast(bCharacterTraining)
end

function s_CSM_D_CharacterTrialGameplay:RestartCombatTutorialBattle()
  if not self:IsCombatTutorialDungeon() then
    _SP.Logger.LogWarn("s_CSM_D_CharacterTrialGameplay:RestartCombatTutorialBattle, the current dungeon is not a combat tutorial dungeon")
    return false
  end
  self.CurrentBattleID = self.TrainingBattleID
  self.BattleAssetLoadHandle = self.TrainingBattleAssetLoadHandle
  self:StartCharacterTrialDungeon()
  return true
end

function s_CSM_D_CharacterTrialGameplay:OnNPCShowFinish(NPCID)
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:OnNPCShowFinish, NPCID:%d", NPCID))
  self.OnNPCShowFinishDelegate:Broadcast(NPCID, self.CurrentNPCLocation)
end

function s_CSM_D_CharacterTrialGameplay:ClearPreviousBattle()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:ClearPreviousBattle"))
  self:DestroyCurrentBattleArea()
  if self:HasRealBattleStage() and not self.bFinishedTrain then
    self.bFinishedTrain = true
    _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:ClearPreviousBattle, finished character train"))
  end
end

function s_CSM_D_CharacterTrialGameplay:DestroyCurrentBattleArea()
  local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  local BattleAreaInfo = self.RepeatableDungeonsBattleTable[self.CurrentBattleID]
  if nil ~= BattleAreaSystem and nil ~= BattleAreaInfo then
    BattleAreaSystem:DestroyBattleAreaForDungeon(BattleAreaInfo.BattleAreaID)
  end
  self.BattleAssetLoadHandle = -1
end

function s_CSM_D_CharacterTrialGameplay:SetConfirmAndPause()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:SetConfirmAndPause"))
  self.ConfirmAndPauseModule = self.ParentSubModule:GetOtherSubModule("ConfirmAndPause")
  if self.ConfirmAndPauseModule ~= nil then
    local PopupDialogParams = {
      PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.CharacterTutorial,
      LuaObject = self,
      BattlePauseParamFunc = self.GetPauseParam,
      PauseButtonCallback = self.PauseButtonCallBack
    }
    self.PauseHandle = self.ConfirmAndPauseModule:SetPauseParam(PopupDialogParams)
  end
end

function s_CSM_D_CharacterTrialGameplay:GetPauseParam()
  return self.DungeonProcessSystem.Battle_UID, self.DungeonProcessSystem.BattleType, self.DungeonProcessSystem.DungeonInfo.BattleFieldID
end

function s_CSM_D_CharacterTrialGameplay:PauseButtonCallBack(PauseButtonEnum)
  if PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    self.DungeonProcessSystem:MidwayQuit()
  elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Rechallenge then
    _SP.Logger.Log("[CTG]:Pause button call back, rechallenge")
    self.OnCharacterTrialRechallengeDelegate:Broadcast()
    self.DungeonProcessSystem:ReChallenge()
  elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Save then
  end
end

function s_CSM_D_CharacterTrialGameplay:RegisterCharacterTrialEnterAlready(luaobject, callback, ...)
  return self.OnCharacterTrialEnterAlreadyDelegate:Register(luaobject, callback, ...)
end

function s_CSM_D_CharacterTrialGameplay:UnRegisterCharacterTrialEnterAlready(BindID)
  self.OnCharacterTrialEnterAlreadyDelegate:UnRegister(BindID)
end

function s_CSM_D_CharacterTrialGameplay:RegisterCharacterTrialBattleStart(luaobject, callback, ...)
  return self.OnBattleStartDelegate:Register(luaobject, callback, ...)
end

function s_CSM_D_CharacterTrialGameplay:UnRegisterCharacterTrialBattleStart(BindID)
  self.OnBattleStartDelegate:UnRegister(BindID)
end

function s_CSM_D_CharacterTrialGameplay:RegisterCharacterTrialBattleEnd(luaobject, callback, ...)
  return self.OnBattleEndDelegate:Register(luaobject, callback, ...)
end

function s_CSM_D_CharacterTrialGameplay:UnRegisterCharacterTrialBattleEnd(BindID)
  self.OnBattleEndDelegate:UnRegister(BindID)
end

function s_CSM_D_CharacterTrialGameplay:RegisterNPCShowFinish(luaobject, callback, ...)
  return self.OnNPCShowFinishDelegate:Register(luaobject, callback, ...)
end

function s_CSM_D_CharacterTrialGameplay:UnRegisterNPCShowFinish(BindID)
  self.OnNPCShowFinishDelegate:UnRegister(BindID)
end

function s_CSM_D_CharacterTrialGameplay:RegisterCharacterTrialRechallenge(luaobject, callback, ...)
  return self.OnCharacterTrialRechallengeDelegate:Register(luaobject, callback, ...)
end

function s_CSM_D_CharacterTrialGameplay:UnRegisterCharacterTrialRechallenge(BindID)
  self.OnCharacterTrialRechallengeDelegate:UnRegister(BindID)
end

function s_CSM_D_CharacterTrialGameplay:OnEstablish()
  if self.bWaitingFinishResponse then
    _SP.Logger.Log("[CTG]:on establish,resend dungeon finish request")
    self:DungeonFinishReq(self.SettlementBody.leave)
  end
end

function s_CSM_D_CharacterTrialGameplay:DebugStartCharacterTraining()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:DebugStartCharacterTraining"))
  self.CurrentBattleID = self.TrainingBattleID
  self.BattleAssetLoadHandle = self.TrainingBattleAssetLoadHandle
  self:StartBattle()
end

function s_CSM_D_CharacterTrialGameplay:DebugStartRealBattle()
  _SP.Logger.Log(string.format("s_CSM_D_CharacterTrialGameplay:DebugStartRealBattle"))
  if not self:HasRealBattleStage() then
    _SP.Logger.LogWarn("s_CSM_D_CharacterTrialGameplay:DebugStartRealBattle, a single-stage battle has no real-battle stage, ignoring this call")
    return
  end
  self.CurrentBattleID = self.RealBattleID
  self.BattleAssetLoadHandle = self.RealBattleAssetLoadHandle
  self:StartBattle()
end

return s_CSM_D_CharacterTrialGameplay
