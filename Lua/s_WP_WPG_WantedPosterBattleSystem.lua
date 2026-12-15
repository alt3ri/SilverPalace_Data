local WantedPosterGameplayConfig = require("Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/SMC_WP_WantedPosterGameplay")
local EWantedPosterBattleType = WantedPosterGameplayConfig.EWantedPosterBattleType
local s_WP_WPG_WantedPosterBattleSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local string_format = string.format
local SourceAffix_WantedPosterStr = "Affix_WantedPoster"
s_WP_WPG_WantedPosterBattleSystem.TimeLimitTimerStartDelay = 1.5

function s_WP_WPG_WantedPosterBattleSystem:OnConstruct()
  self.OnExitBattleDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.OnBattleMonsterDiedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PendingEnterBattleParams = nil
  self.PendingEnterBattleCallbackObject = nil
  self.PendingEnterBattleCallback = nil
  self.BattleTimeLimitTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.BattleTimeLimitTimer:Bind(self, self.OnBattleTimeOver)
  self.BattleTimeLimitTimer:Reset()
  self.TimeLimitTimerStartRemaining = nil
  self.Instance2MonsterDifficultyMap = {}
  self.BattleType = _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WANTED
  self.BattleSubType = EWantedPosterBattleType.None
  self.PendingBattleFieldID = nil
  self.PendingBattleResult = nil
  self.BattleFieldCountMapping = {}
  self.BattleFieldAssetLoadHandles = {}
  self.PendingKilledMonsterIDs = nil
  self.KillBossTemplateIDCache = 0
  self.PendingPatrolNPCData = nil
  self.PatrolNPCFocusNavPointData = {bShowNavPoint = false, InstanceID = 0}
  self.PendingLastDiedMonsterPosition = nil
  self.bCatchPatrolEnemies = false
  self.FilterRadius = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_FocusConfig, "FocusDistance")) or 500
  self.EndlessStageDataHandle = nil
  self.AwardGroupIDCache = nil
  self.BattleUID = 0
  self:Construct_AffixBlackboard()
end

function s_WP_WPG_WantedPosterBattleSystem:OnInitialize()
  local StepCountTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterStepCountTable)
  for _, StepCountData in pairs(StepCountTable) do
    local MonsterDifficultyMap = self.Instance2MonsterDifficultyMap[StepCountData.EntryID]
    if not MonsterDifficultyMap then
      MonsterDifficultyMap = {}
      self.Instance2MonsterDifficultyMap[StepCountData.EntryID] = MonsterDifficultyMap
    end
    MonsterDifficultyMap[StepCountData.StepCount] = {
      MonsterLevel = StepCountData.MonsterLevel or 1,
      AttributeScaleID = StepCountData.AttributeRatioID or -1
    }
  end
  local BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterModule then
    self.OnMonsterDiedHandle = BattleMonsterModule:RegisterOnBattleMonsterDied(self, self.OnMonsterDied)
  end
  self.OnRecvEnterBattleHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ENTER_BATTLE.cmd, self, self.OnRecvEnterBattleMsg)
  self.OnRecvEndBattleHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LEAVE_BATTLE.cmd, self, self.OnRecvEndBattleMsg)
  self.RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  self.NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  self:InitAffixBlackboardConfig()
end

function s_WP_WPG_WantedPosterBattleSystem:OnUnInitialize()
  if self.OnRecvEnterBattleHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.OnRecvEnterBattleHandle)
    self.OnRecvEnterBattleHandle = nil
  end
  if nil ~= self.OnRecvEndBattleHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnRecvEndBattleHandle)
    self.OnRecvEndBattleHandle = nil
  end
  if nil ~= self.OnMonsterDiedHandle then
    local BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
    BattleMonsterModule:UnregisterOnBattleMonsterDied(self.OnMonsterDiedHandle)
    self.OnMonsterDiedHandle = nil
  end
  if self.EndlessStageDataHandle then
    self.EndlessStageDataHandle:OnUnInitialize()
    self.EndlessStageDataHandle = nil
  end
  self:ClearPendingEnterBattleRequest()
  self:ClearBattleRuntimeCache()
  self:UnInitialize_AffixBlackboard()
  self.OnExitBattleDelegate:UnBind()
  self:RefreshPatrolNPCFocusNavPoint(0)
end

function s_WP_WPG_WantedPosterBattleSystem:ClearPendingEnterBattleRequest()
  self.PendingEnterBattleParams = nil
  self.PendingEnterBattleCallbackObject = nil
  self.PendingEnterBattleCallback = nil
end

function s_WP_WPG_WantedPosterBattleSystem:ClearBattleRuntimeCache()
  self.PendingBattleFieldID = nil
  self.PendingBattleResult = nil
  self.PendingKilledMonsterIDs = nil
  self.PendingLastDiedMonsterPosition = nil
  self.PendingPatrolNPCData = nil
  self.BattleSubType = EWantedPosterBattleType.None
  self.KillBossTemplateIDCache = 0
  self.AwardGroupIDCache = nil
  self.BattleUID = 0
  self.TimeLimitTimerStartRemaining = nil
  self.BattleTimeLimitTimer:Reset()
end

function s_WP_WPG_WantedPosterBattleSystem:OnCoreTick(DeltaTime)
  DeltaTime = DeltaTime * self.GlobalTimeModule:QueryCurrentDilationValue()
  if self.PendingEnterBattleParams ~= nil then
    return
  end
  if self.BattleSubType == EWantedPosterBattleType.None then
    local bIsWorldStateNormal = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal
    local bIsWorldStateFocus = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Focus
    local IsCharacterInNormalLocomotion = self.RoleManager:IsCharacterInNormalLocomotion()
    local bCanEncounterPatrol = IsCharacterInNormalLocomotion and (bIsWorldStateNormal or bIsWorldStateFocus)
    if bCanEncounterPatrol then
      local MonsterNPCInstanceID = UE.USPGameTraceSystem.GetNPCMonsterRequestFightWithPlayer()
      if MonsterNPCInstanceID > 0 and self:RequestEnterPatrolBattle(MonsterNPCInstanceID, false) then
        _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:OnCoreTick: RequestEnterPatrolBattle with Monster NPC ID %d succeed.", MonsterNPCInstanceID)
      end
    end
    local Out_NPCInstanceID, Out_NPCType, _, Out_NPCAvatarID = UE.USPGameTraceSystem.FindAttackableNPC(self.FilterRadius, nil, nil, nil, nil, false)
    if self.bCatchPatrolEnemies and self.BattleSubType == EWantedPosterBattleType.None then
      self.bCatchPatrolEnemies = false
      local bCanStartFightByExpose = IsCharacterInNormalLocomotion and not self.RoleManager:IsRidingState()
      if Out_NPCInstanceID and bCanStartFightByExpose and 2 == Out_NPCType and self:RequestEnterPatrolBattle(Out_NPCInstanceID, true) then
        _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:OnCoreTick: RequestEnterPatrolBattle with Patrol ID %d succeed.", Out_NPCInstanceID)
      end
    end
    self:RefreshPatrolNPCFocusNavPoint(Out_NPCInstanceID, Out_NPCAvatarID, Out_NPCType)
  else
    self.BattleTimeLimitTimer:TickEvent(DeltaTime)
    if nil ~= self.TimeLimitTimerStartRemaining then
      self:TickTimerStartRemainingTimeEnd(DeltaTime)
    end
  end
end

function s_WP_WPG_WantedPosterBattleSystem:NotifyBattleStart()
  self.TimeLimitTimerStartRemaining = s_WP_WPG_WantedPosterBattleSystem.TimeLimitTimerStartDelay
end

function s_WP_WPG_WantedPosterBattleSystem:TickTimerStartRemainingTimeEnd(DeltaTime)
  if self.TimeLimitTimerStartRemaining ~= nil then
    self.TimeLimitTimerStartRemaining = self.TimeLimitTimerStartRemaining - DeltaTime
    if self.TimeLimitTimerStartRemaining <= 0 then
      self.TimeLimitTimerStartRemaining = nil
      if self.BattleTimeLimitTimer:IsStart() then
        self.BattleTimeLimitTimer:Continue()
      end
      local BattleKey = 0
      if nil ~= self.PendingBattleFieldID and nil ~= self.BattleFieldAssetLoadHandles then
        BattleKey = self.BattleFieldAssetLoadHandles[self.PendingBattleFieldID] or 0
      end
      if 0 == BattleKey then
        local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
        if nil ~= BattleFieldModule then
          BattleKey = BattleFieldModule:GetCurrentAssetLoadHandle() or 0
        end
      end
      local Body = {
        battle_uid = self.BattleUID or 0,
        battle_type = self.BattleType,
        battle_field_id = self.PendingBattleFieldID or -1,
        battle_key = BattleKey
      }
      _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem CS_START_BATTLE | UID=%s Type=%s Field=%d Key=%s", tostring(Body.battle_uid), tostring(Body.battle_type), Body.battle_field_id, tostring(BattleKey))
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_START_BATTLE, Body, false)
    end
  end
end

function s_WP_WPG_WantedPosterBattleSystem:GetBattlePlayID()
  local WantedPosterID = self.ParentSubModule:GetWantedPosterID()
  if nil == WantedPosterID or WantedPosterID <= 0 then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:GetBattlePlayID, invalid WantedPosterID=%s, report battle_play_id=0", tostring(WantedPosterID))
    return 0
  end
  return WantedPosterID
end

function s_WP_WPG_WantedPosterBattleSystem:RequestEnterPatrolBattle(NPCInstID, bIsExpose)
  local NPCEnterBattleSubModule = self:GetOtherSubModule("NPCEnterBattle")
  local bSuccess, BattleFieldID = NPCEnterBattleSubModule:StartBattleWithPatrol(NPCInstID, bIsExpose)
  if bSuccess then
    self.BattleSubType = EWantedPosterBattleType.Patrol
    self.PendingBattleFieldID = BattleFieldID
    local NPCMonsterSM = _SP.ModuleManager:GetSubModule("NPCMonster")
    local TemplateID, Type = NPCMonsterSM:GetClusterInfoByInstanceID(NPCInstID)
    self.PendingPatrolNPCData = {TemplateID = TemplateID, ClusterType = Type}
    local Body = {
      battle_type = self.BattleType,
      battle_field_id = BattleFieldID,
      battle_play_id = self:GetBattlePlayID()
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ENTER_BATTLE, Body, false)
  end
  return bSuccess
end

function s_WP_WPG_WantedPosterBattleSystem:RequestEnterBattle(InParams, CallbackObject, Callback)
  if nil == InParams then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:RequestEnterBattle, InParams is nil")
    return false
  end
  _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:RequestEnterBattle, Type:%d", InParams.Type))
  return self:RequestEnterNormalBattle(InParams, CallbackObject, Callback)
end

function s_WP_WPG_WantedPosterBattleSystem:RequestEnterNormalBattle(InParams, CallbackObject, Callback)
  local BattleFieldID = InParams.BattleFieldID
  if nil == BattleFieldID or 0 == BattleFieldID then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:RequestEnterNormalBattle, Invalid battle field id: %d", BattleFieldID or -1)
    return false
  end
  if nil ~= self.PendingEnterBattleParams then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:RequestEnterNormalBattle, enter battle request is already pending")
    return false
  end
  self.PendingEnterBattleParams = _SP.DeepCopyTable(InParams, {})
  self.PendingEnterBattleCallbackObject = CallbackObject
  self.PendingEnterBattleCallback = Callback
  self.PendingBattleFieldID = BattleFieldID
  self.BattleUID = 0
  local Body = {
    battle_type = self.BattleType,
    battle_field_id = BattleFieldID,
    blackboard_group = self.BlackboardGroupIDCache or 0,
    battle_play_id = self:GetBattlePlayID()
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ENTER_BATTLE, Body, false)
  _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:RequestEnterNormalBattle, request sent, battle field id:%d, battle play id:%s", BattleFieldID, tostring(Body.battle_play_id))
  return true
end

function s_WP_WPG_WantedPosterBattleSystem:StartNormalBattleAfterResponse(InParams)
  local CustomParams = InParams.Custom
  if nil == CustomParams then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:StartNormalBattleAfterResponse, Custom params is nil")
    return false
  end
  local BattleFieldID = InParams.BattleFieldID
  local WantedInstanceID = CustomParams.InstanceID
  local StepNum = CustomParams.StepNum
  local MonsterDifficultyMap = self.Instance2MonsterDifficultyMap[WantedInstanceID]
  if not MonsterDifficultyMap then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:StartNormalBattleAfterResponse, MonsterDifficultyMap is empty, instance id:%d", WantedInstanceID or -1)
    return false
  end
  if nil == MonsterDifficultyMap[StepNum] then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:StartNormalBattleAfterResponse, Find monster level failed, wanted step:%d", StepNum or -1)
    return false
  end
  if InParams.Type == EWantedPosterBattleType.Endless then
    self.BattleSubType = EWantedPosterBattleType.Endless
  elseif InParams.Type == EWantedPosterBattleType.Zombie then
    self.BattleSubType = EWantedPosterBattleType.Zombie
  elseif InParams.Type == EWantedPosterBattleType.Uninjured then
    self.BattleSubType = EWantedPosterBattleType.Uninjured
  else
    self.BattleSubType = EWantedPosterBattleType.Normal
  end
  self.KillBossTemplateIDCache = InParams.ToBeKilledBossTemplateID or 0
  if self.BattleSubType == EWantedPosterBattleType.Uninjured then
    self.AwardGroupIDCache = InParams.UninjuredGroupID
  elseif self.BattleSubType == EWantedPosterBattleType.Zombie then
    self.AwardGroupIDCache = InParams.ZombieGroupID
  end
  local TimeLimit = InParams.TimeLimit or 0
  if (self.BattleSubType == EWantedPosterBattleType.Endless or self.BattleSubType == EWantedPosterBattleType.Zombie) and TimeLimit <= 0 then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:StartNormalBattleAfterResponse, Invalid time limit number: %d, instance id:%d, step: %d", TimeLimit, WantedInstanceID, StepNum)
  end
  self:OnBeforeEnterBattle(InParams)
  local MonsterLevel = MonsterDifficultyMap[StepNum].MonsterLevel
  local MonsterAttributeScaleID = MonsterDifficultyMap[StepNum].AttributeScaleID
  local MonsterAttributeRateMap = UE.TMap(0, 0)
  if CustomParams.StepType == self.SubModuleConfig.EWPStepType.UnlimitedChallenge then
    local HP, ATK = self:GetMonsterAttributeRate(WantedInstanceID, CustomParams.UnlimitedNum)
    MonsterAttributeRateMap:Add(UE.ESPAttributeType.MAXHP, HP)
    MonsterAttributeRateMap:Add(UE.ESPAttributeType.ATK, ATK)
  end
  local NPCEnterBattleSubModule = self:GetOtherSubModule("NPCEnterBattle")
  if nil == NPCEnterBattleSubModule then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:StartNormalBattleAfterResponse, NPCEnterBattle is nil")
    return false
  end
  local BattleOverrideParam = {
    BattleFieldID = BattleFieldID,
    BattleAssetLoadHandle = self.BattleFieldAssetLoadHandles[BattleFieldID],
    OverrideMonsterLevel = MonsterLevel,
    MonsterAttributeScaleID = MonsterAttributeScaleID,
    MonsterAttributeRateMap = MonsterAttributeRateMap
  }
  local bStartBattle = NPCEnterBattleSubModule:StartBattle(BattleOverrideParam)
  if not bStartBattle then
    _SP.Logger.LogError(string_format("s_WP_WPG_WantedPosterBattleSystem:StartNormalBattleAfterResponse, NPCEnterBattle failed, battle field id:%d,wanted step:%d.", BattleFieldID, StepNum))
    return false
  end
  if TimeLimit > 0 then
    self.BattleTimeLimitTimer:Start(false, TimeLimit)
    self.BattleTimeLimitTimer:Pause()
  else
    self.BattleTimeLimitTimer:Reset()
  end
  _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:StartNormalBattleAfterResponse, battle field id:%d, wanted poster id: %d, step: %d", BattleFieldID, WantedInstanceID, StepNum)
  return true
end

function s_WP_WPG_WantedPosterBattleSystem:RollbackEnterBattle(InParams)
  local BattleFieldID = InParams and InParams.BattleFieldID
  if nil ~= BattleFieldID and BattleFieldID > 0 then
    self:ClearAffix(BattleFieldID)
    self:UnloadBattleField(BattleFieldID)
  end
end

function s_WP_WPG_WantedPosterBattleSystem:GetMonsterAttributeRate(EntryID, Wave)
  if nil == Wave or Wave <= 0 then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:GetMonsterAttributeRate, wave is nil.EntryID:", EntryID)
    return 0, 0
  end
  local EntryRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, EntryID)
  if not EntryRowData then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", EntryID, nil, "s_WP_WPG_WantedPosterBattleSystem:GetMonsterAttributeRate, P_WantedPosterEntryTable is not exist, EntryID=%s", tostring(EntryID))
    return 0, 0
  end
  if nil == self.EndlessStageDataHandle then
    self.EndlessStageDataHandle = _SP.MakeClass(self.SubModuleConfig.EndlessStageDataHandlePath).New(EntryRowData.EndlessContentGroup, self.SubModuleConfig.EndlessStageDataPath)
  end
  local HP = self.EndlessStageDataHandle:GetValueByType(Wave, self.SubModuleConfig.EEndlessStageDataType.HP)
  local ATK = self.EndlessStageDataHandle:GetValueByType(Wave, self.SubModuleConfig.EEndlessStageDataType.ATK)
  _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:GetMonsterAttributeRate.EntryID:%d, Wave:%d, HP:%d, ATK:%d.", EntryID, Wave, HP, ATK))
  return HP, ATK
end

function s_WP_WPG_WantedPosterBattleSystem:OnBeforeEnterBattle(InParams)
  if self.ParentSubModule:IsDisableBattleResonance() then
    local SPRoleMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem)
    if nil == SPRoleMgr then
      _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:OnBeforeEnterBattle, SPRoleMgr is nil")
      return
    end
    SPRoleMgr:DisableOverrideElementStateInfo()
    _SP.Logger.Log("s_WP_WPG_WantedPosterBattleSystem:OnBeforeEnterBattle, disable battle resonance.")
  end
  local BattleFieldID = InParams.BattleFieldID
  local WantedInstanceID = InParams.Custom.InstanceID
  local EventID = InParams.Custom.EventID
  self:ApplyAffix(BattleFieldID, WantedInstanceID, EventID)
end

function s_WP_WPG_WantedPosterBattleSystem:ApplyAffix(BattleFieldID, EntryID, EventID)
  local FieldEffectCollector = self:GetOtherSubModule("FieldEffectCollector")
  if nil == FieldEffectCollector then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:ApplyAffix, FieldEffectCollector module is nil!")
    return
  end
  local Result = {}
  local ValueUniqueMap = {}
  local EntryRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, EntryID)
  if EntryRowData and EntryRowData.BattleFieldAffixList then
    for _, value in ipairs(EntryRowData.BattleFieldAffixList) do
      if not ValueUniqueMap[value] then
        Result[#Result + 1] = value
        ValueUniqueMap[value] = true
      end
    end
  else
    _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:ApplyAffix, P_WantedPosterEntryTable entry[%d] not exist or BattleFieldAffixList empty.", EntryID))
  end
  local EventRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEventTable, EventID)
  if EventRowData and EventRowData.BattleFieldAffixList then
    for _, value in ipairs(EventRowData.BattleFieldAffixList) do
      if not ValueUniqueMap[value] then
        Result[#Result + 1] = value
        ValueUniqueMap[value] = true
      end
    end
  else
    _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:ApplyAffix, P_WantedPosterEventTable event[%d] not exist or BattleFieldAffixList empty", EventID))
  end
  for _, Affix in ipairs(Result) do
    FieldEffectCollector:AddBattleFieldAffix(BattleFieldID, Affix, SourceAffix_WantedPosterStr)
    _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:ApplyAffix BattleFieldID[%d]->Affix[%d]", BattleFieldID, Affix))
  end
  _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:ApplyAffix success. BattleFieldID:%d Count:%d", BattleFieldID, #Result))
end

function s_WP_WPG_WantedPosterBattleSystem:ClearAffix(BattleFieldID)
  local FieldEffectCollector = self:GetOtherSubModule("FieldEffectCollector")
  if nil == FieldEffectCollector then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:ClearAffix, FieldEffectCollector module is nil!")
    return
  end
  FieldEffectCollector:ClearBattleFieldAffix(BattleFieldID, SourceAffix_WantedPosterStr)
  _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:ClearAffix success. BattleFieldID:%d", BattleFieldID))
end

function s_WP_WPG_WantedPosterBattleSystem:RequestExitNormalBattle(ExitCallbackObject, ExitCallback)
  if self.PendingBattleResult == nil then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:RequestQuitBattle self.PendingBattleResult is nil")
    return false
  end
  if nil == self.PendingBattleFieldID then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:RequestQuitBattle self.PendingBattleFieldID is nil")
    return false
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:RequestQuitBattle WorldRegionModule is nil")
    return false
  end
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:RequestQuitBattle BattleFieldModule is nil")
    return false
  end
  self.OnExitBattleDelegate:Bind(ExitCallbackObject, ExitCallback)
  local CharacterInfoFacadeSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local cpp_CharacterAttrSnapshot = UE.TArray(UE.FSPCharacterBattleAttributeSnapshot())
  CharacterInfoFacadeSystem:GetTeamBattleAttributeSnapshot(cpp_CharacterAttrSnapshot)
  local character_data_list = {}
  for i = 1, cpp_CharacterAttrSnapshot:Num() do
    local character_data = {
      inst_id = cpp_CharacterAttrSnapshot[i].InstID,
      current_hp = math.floor(cpp_CharacterAttrSnapshot[i].HP * 10000),
      permanent_liquid = math.floor(cpp_CharacterAttrSnapshot[i].PermanentLiquid * 10000)
    }
    table.insert(character_data_list, character_data)
  end
  local currentMapID = WorldRegionModule:GetCurrentMapID()
  local battle_inst_id, monster_from_type = 0, 0
  if self.BattleSubType == EWantedPosterBattleType.Patrol then
    if self.PendingPatrolNPCData then
      battle_inst_id = self.PendingPatrolNPCData.TemplateID or 0
      monster_from_type = self.PendingPatrolNPCData.ClusterType or 0
    else
      _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:RequestExitNormalBattle, PendingPatrolNPCData is nil")
    end
  end
  local PlayTime = 0
  local BattleKey = 0
  local AntiCheatData = {}
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if BattleFieldModule then
    if BattleFieldModule.GetDungeonBattleTime then
      PlayTime = math.max(0, math.floor(BattleFieldModule:GetDungeonBattleTime()))
    else
      _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:RequestExitNormalBattle, BattleFieldModule unavailable, play_time defaults to 0")
    end
    if nil ~= self.PendingBattleFieldID and nil ~= self.BattleFieldAssetLoadHandles then
      BattleKey = self.BattleFieldAssetLoadHandles[self.PendingBattleFieldID] or 0
    end
    if 0 == BattleKey and BattleFieldModule.GetCurrentAssetLoadHandle then
      BattleKey = BattleFieldModule:GetCurrentAssetLoadHandle() or 0
    end
    if BattleFieldModule.GetAntiCheatDataByHandle then
      AntiCheatData = BattleFieldModule:GetAntiCheatDataByHandle(BattleKey) or {}
    end
  else
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:RequestExitNormalBattle, BattleFieldModule unavailable, play_time defaults to 0")
  end
  local InjuredCount = self:IsUninjuredBattle() and self:GetPlayerTakenMonsterDamageHitCount() or 0
  local Body = {
    battle_uid = self.BattleUID or 0,
    battle_type = self.BattleType,
    battle_field_id = self.PendingBattleFieldID,
    battle_result = self.PendingBattleResult,
    character_data = character_data_list,
    character_temporary_liquid = _SP.NetWork:BuildLeaveBattleTemporaryLiquid(cpp_CharacterAttrSnapshot, self.PendingBattleResult),
    battle_end_info = {
      vector3 = self.PendingLastDiedMonsterPosition,
      block_id = currentMapID,
      monsters = self.PendingKilledMonsterIDs or {},
      play_time = PlayTime
    },
    battle_inst_id = battle_inst_id,
    monster_from_type = monster_from_type,
    hurt_count = InjuredCount,
    battle_play_id = self:GetBattlePlayID(),
    battle_key = BattleKey,
    anti_cheat_data = AntiCheatData
  }
  if self.PendingBattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    local BlackboardGroupID, BlackboardChars = self:GetUploadAffixBlackboardValues()
    Body.blackboard_group = BlackboardGroupID
    Body.blackboard_chars = BlackboardChars
    _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:RequestExitNormalBattle, upload blackboard_group=%s", tostring(Body.blackboard_group)))
  end
  local BattleCommon = _SP.ModuleManager and _SP.ModuleManager:GetSubModule("BattleCommon")
  if BattleCommon then
    BattleCommon:CacheLeaveBattleReqForVerify(Body)
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LEAVE_BATTLE, Body, false)
  _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:RequestExitNormalBattle, Battle UID=%s battle_field_id=%s battle_play_id=%s Result=%s Key=%s AntiCheatCount=%d", tostring(Body.battle_uid), tostring(Body.battle_field_id), tostring(Body.battle_play_id), tostring(self.PendingBattleResult), tostring(BattleKey), #AntiCheatData))
  self:OnAfterLeaveBattle(self.PendingBattleFieldID)
  return true
end

function s_WP_WPG_WantedPosterBattleSystem:OnAfterLeaveBattle(BattleFieldID)
  if self:IsZombieBattle() then
    local KilledMonsterCount = self.PendingKilledMonsterIDs and #self.PendingKilledMonsterIDs or 0
    local Data = {
      GroupID = self.AwardGroupIDCache,
      KilledCount = KilledMonsterCount
    }
  end
  self:ClearAffix(BattleFieldID)
  self:UnloadBattleField(BattleFieldID)
end

function s_WP_WPG_WantedPosterBattleSystem:RequestResendPakEnterBattle()
  local PendingParams = self.PendingEnterBattleParams
  if nil == PendingParams then
    return
  end
  local Body = {
    battle_type = self.BattleType,
    battle_field_id = PendingParams.BattleFieldID,
    blackboard_group = self.BlackboardGroupIDCache or 0,
    battle_play_id = self:GetBattlePlayID()
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ENTER_BATTLE, Body, false)
  _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:CheckEnterBattle, resend enter battle msg, type:%d, field id: %d, play id: %s", self.BattleType, PendingParams.BattleFieldID, tostring(Body.battle_play_id))
end

function s_WP_WPG_WantedPosterBattleSystem:OnRecvEnterBattleMsg(msg)
  if 0 ~= msg.ret then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:OnRecvEnterBattleMsg, start battle failed, battle area id: %d, result code: %d", self.PendingBattleFieldID, msg.ret)
    if self.PendingEnterBattleParams ~= nil then
      self:FinishEnterBattleRequest(false)
    end
    return
  end
  self.BattleUID = msg.battle_uid or 0
  _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:OnRecvEnterBattleMsg, UID=%s", tostring(self.BattleUID))
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if BattleFieldModule then
    BattleFieldModule:SetUniqueBattleID(self.BattleUID)
    local PlayID = self.ParentSubModule:GetWantedPlayID()
    BattleFieldModule:SetPlayID(PlayID)
    _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:OnRecvEnterBattleMsg,Set UID=%s PlayID=%s", tostring(self.BattleUID), tostring(PlayID))
  else
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:OnRecvEnterBattleMsg, BattleFieldModule is nil!")
  end
  local PendingParams = self.PendingEnterBattleParams
  if nil == PendingParams then
    return
  end
  self:ApplyServerAffixBlackboardValues(msg.blackboard_group or 0, msg.blackboard_chars or {})
  if not self:StartNormalBattleAfterResponse(PendingParams) then
    self:RollbackEnterBattle(PendingParams)
    self:FinishEnterBattleRequest(false)
    return
  end
  self:FinishEnterBattleRequest(true)
end

function s_WP_WPG_WantedPosterBattleSystem:FinishEnterBattleRequest(bSuccess)
  local CallbackObject = self.PendingEnterBattleCallbackObject
  local Callback = self.PendingEnterBattleCallback
  self:ClearPendingEnterBattleRequest()
  if not bSuccess then
    self:ClearBattleRuntimeCache()
  end
  if nil ~= CallbackObject and nil ~= Callback then
    Callback(CallbackObject, bSuccess)
  end
end

function s_WP_WPG_WantedPosterBattleSystem:OnRecvEndBattleMsg(msg)
  if 0 ~= msg.ret then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:OnRecvStartBattleMsg, end battle failed, battle area id: %d, result code: %d", self.PendingBattleFieldID, msg.ret)
    return
  end
  if self.PendingBattleFieldID ~= msg.battle_field_id then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:OnRecvStartBattleMsg, different battle field id, msg battle field id: %d, pending battle field id: %d", msg.battle_field_id, self.PendingBattleFieldID)
  end
  local BattleResultType = msg.battle_result
  self.OnExitBattleDelegate:Execute(BattleResultType)
  self.OnExitBattleDelegate:UnBind()
  self:ClearPendingEnterBattleRequest()
  self:ClearBattleRuntimeCache()
  _SP.Logger.Log("s_WP_WPG_WantedPosterBattleSystem:OnRecvEndBattleMsg")
end

function s_WP_WPG_WantedPosterBattleSystem:NotifyFinishBattleField()
  self.TimeLimitTimerStartRemaining = nil
  self.BattleTimeLimitTimer:Reset()
  if nil == self.PendingBattleResult then
    self.PendingBattleResult = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS
    local NPCEnterBattleSubModule = self:GetOtherSubModule("NPCEnterBattle")
    NPCEnterBattleSubModule:NormalExitBattle()
  end
  _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:NotifyFinishBattleField, Battle Result:%d", self.PendingBattleResult)
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  local BattleFieldSystem = BattleFieldModule:GetSubModuleSystem("BattleFieldSystem")
  self.PendingKilledMonsterIDs = BattleFieldModule:GetAllKilledMonsters()
  self.PendingLastDiedMonsterPosition = _SP.TypeConversion.toLuaIntVector(BattleFieldSystem:GetLastDiedMonsterPosition())
end

function s_WP_WPG_WantedPosterBattleSystem:ForceExitBattle(Result)
  if self.PendingBattleResult == nil then
    _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:ForceExitBattle, Battle Success, result: %d", Result)
    self.PendingBattleResult = Result
    local NPCEnterBattleSubModule = self:GetOtherSubModule("NPCEnterBattle")
    NPCEnterBattleSubModule:ForceExitBattle(string.format("WantedPoster_Result=%s", tostring(Result)))
  else
    _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:ForceExitBattle, has exist battle result: %d", self.PendingBattleResult)
  end
end

function s_WP_WPG_WantedPosterBattleSystem:LoadBattleField(InBattleFieldID)
  local Count = self.BattleFieldCountMapping[InBattleFieldID] or 0
  _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:LoadBattleField, Battle Field Count:%d", Count)
  if 0 == Count then
    self.BattleFieldCountMapping[InBattleFieldID] = Count + 1
    local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule and InBattleFieldID > 0 then
      self.BattleFieldAssetLoadHandles[InBattleFieldID] = BattleFieldModule:LoadBattleFieldAssets(InBattleFieldID, false, nil, "WantedPoster", self.BattleType, self.ParentSubModule:GetWantedPosterID())
      _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:LoadBattleField BattleFieldID=%s, BattleAssetLoadHandle=%s", tostring(InBattleFieldID), tostring(self.BattleFieldAssetLoadHandles[InBattleFieldID]))
    else
      _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:LoadBattleField, invalid battle field id:%d", InBattleFieldID or -1)
    end
  end
end

function s_WP_WPG_WantedPosterBattleSystem:UnloadBattleField(InBattleFieldID)
  local Count = self.BattleFieldCountMapping[InBattleFieldID] or 0
  _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:UnloadBattleField, Battle Field Count:%d", Count)
  if 0 == Count then
    return
  end
  if 1 == Count then
    local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule and InBattleFieldID > 0 then
      _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:UnloadBattleField BattleFieldID=%s, BattleAssetLoadHandle=%s", tostring(InBattleFieldID), tostring(self.BattleFieldAssetLoadHandles[InBattleFieldID]))
      BattleFieldModule:UnloadBattleFieldAssets(self.BattleFieldAssetLoadHandles[InBattleFieldID])
      self.BattleFieldAssetLoadHandles[InBattleFieldID] = nil
    else
      _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:UnloadBattleField, invalid battle field id:%d", InBattleFieldID or -1)
    end
  end
  self.BattleFieldCountMapping[InBattleFieldID] = Count - 1
end

function s_WP_WPG_WantedPosterBattleSystem:OnMonsterDied(UniqueID, InstanceID, ArchetypeID)
  if 0 ~= self.KillBossTemplateIDCache and self.KillBossTemplateIDCache == ArchetypeID then
    self.KillBossTemplateIDCache = 0
    self:ForceExitBattle(_SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS)
  end
  if self:IsZombieBattle() then
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if BattleFieldModule then
      local KilledMonsterCount = #BattleFieldModule:GetAllKilledMonsters()
      self.OnBattleMonsterDiedDelegate:Broadcast(KilledMonsterCount)
    end
  end
end

function s_WP_WPG_WantedPosterBattleSystem:OnBattleTimeOver()
  self.BattleTimeLimitTimer:Reset()
  local BattleResultType = (self:IsEndlessBattle() or self:IsZombieBattle()) and _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS or _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL
  self:ForceExitBattle(BattleResultType)
end

function s_WP_WPG_WantedPosterBattleSystem:TeamAllDie()
  if self:IsEndlessBattle() or self:IsZombieBattle() then
    self.TimeLimitTimerStartRemaining = nil
    self.BattleTimeLimitTimer:Reset()
  end
  if nil == self.PendingBattleResult then
    self.PendingBattleResult = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL
    _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:TeamAllDie, Battle Failed, result: %d", self.PendingBattleResult)
  else
    _SP.Logger.LogFormat("s_WP_WPG_WantedPosterBattleSystem:TeamAllDie, has exist battle result: %d", self.PendingBattleResult)
  end
end

function s_WP_WPG_WantedPosterBattleSystem:GetEndlessRemainTime()
  if self:IsEndlessBattle() then
    return math.max(self.BattleTimeLimitTimer:GetRemainingTime(), 0)
  else
    return 0
  end
end

function s_WP_WPG_WantedPosterBattleSystem:GetRemainingTime()
  if not self.BattleTimeLimitTimer:IsStart() then
    return 0
  end
  return math.max(self.BattleTimeLimitTimer:GetRemainingTime(), 0)
end

function s_WP_WPG_WantedPosterBattleSystem:RequestCatchPatrolEnemies()
  self.bCatchPatrolEnemies = true
end

function s_WP_WPG_WantedPosterBattleSystem:RefreshPatrolNPCFocusNavPoint(InstanceID, AvatarID, NPCType)
  if self.PatrolNPCFocusNavPointData.InstanceID ~= InstanceID then
    if self.PatrolNPCFocusNavPointData.bShowNavPoint then
      self.PatrolNPCFocusNavPointData.bShowNavPoint = false
      if self.NavModule then
        self.NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.Encounter, self.PatrolNPCFocusNavPointData.InstanceID)
      end
    end
    self.PatrolNPCFocusNavPointData.InstanceID = InstanceID
    if InstanceID > 0 and self.NavModule then
      self.PatrolNPCFocusNavPointData.bShowNavPoint = true
      local NavParam = self.NavModule:GetNavParam()
      NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
      NavParam.bAutoExitNav = false
      NavParam.bTrackOnBorder = false
      NavParam.ConsumerID = AvatarID
      NavParam.FunctionConsumerType = 1 == NPCType and UE.ESPActorType.e_at_Pedestrian or UE.ESPActorType.e_at_PatrolNPC
      self.NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.Encounter, self.PatrolNPCFocusNavPointData.InstanceID, NavParam)
    end
  end
end

function s_WP_WPG_WantedPosterBattleSystem:GetPauseParam()
  return self.BattleUID or 0, self.BattleType, self.PendingBattleFieldID or 0
end

function s_WP_WPG_WantedPosterBattleSystem:Construct_AffixBlackboard()
  self.BlackboardGroupIDCache = nil
  self.ClientWritableBlackboardKeyMap = nil
end

function s_WP_WPG_WantedPosterBattleSystem:UnInitialize_AffixBlackboard()
  self.BlackboardGroupIDCache = nil
  self.ClientWritableBlackboardKeyMap = nil
end

function s_WP_WPG_WantedPosterBattleSystem:InitAffixBlackboardConfig()
  if self.BlackboardGroupIDCache ~= nil then
    return
  end
  self.ClientWritableBlackboardKeyMap = {}
  local EntryID = self.ParentSubModule:GetWantedPosterID()
  if nil == EntryID or EntryID <= 0 then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:InitAffixBlackboardConfig, invalid EntryID: %s", tostring(EntryID))
    return
  end
  local EntryRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, EntryID)
  if nil == EntryRowData then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", EntryID, nil, "s_WP_WPG_WantedPosterBattleSystem:InitAffixBlackboardConfig, EntryID=%s", tostring(EntryID))
    return
  end
  local WantedPosterID = EntryRowData.WantedPosterID
  if nil == WantedPosterID or WantedPosterID <= 0 then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", EntryID, "WantedPosterID", "s_WP_WPG_WantedPosterBattleSystem:InitAffixBlackboardConfig, invalid WantedPosterID=%s", tostring(WantedPosterID))
    return
  end
  local WantedPosterRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, WantedPosterID)
  if nil == WantedPosterRowData then
    _SP.Logger.LogCfgError("P_WantedPosterTable", WantedPosterID, nil, "s_WP_WPG_WantedPosterBattleSystem:InitAffixBlackboardConfig, WantedPosterID=%s", tostring(WantedPosterID))
    return
  end
  self.BlackboardGroupIDCache = WantedPosterRowData.BlackboardGroupID or 0
  if self.BlackboardGroupIDCache <= 0 then
    _SP.Logger.Log("s_WP_WPG_WantedPosterBattleSystem:InitAffixBlackboardConfig, BlackboardGroupID is 0 or nil")
    return
  end
  local BlackboardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffixBlackboard)
  if nil == BlackboardTable then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:InitAffixBlackboardConfig, P_AffixBlackboard is nil")
    return
  end
  local ClientReadAndWriteType = _SP.DataManager.DataEnumTypeConfig.BlackboardType.ClientReadAndWrite
  for _, BlackboardConfig in pairs(BlackboardTable) do
    if BlackboardConfig.GroupID == self.BlackboardGroupIDCache and BlackboardConfig.Type == ClientReadAndWriteType and type(BlackboardConfig.Key) == "string" and BlackboardConfig.Key ~= "" then
      self.ClientWritableBlackboardKeyMap[BlackboardConfig.Key] = true
    end
  end
end

function s_WP_WPG_WantedPosterBattleSystem:ApplyServerAffixBlackboardValues(BlackboardGroupID, BlackboardChars)
  local CachedGroupID = self.BlackboardGroupIDCache or 0
  if BlackboardGroupID ~= CachedGroupID then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterBattleSystem:ApplyServerAffixBlackboardValues, group mismatch, cached:%s, server:%s", tostring(CachedGroupID), tostring(BlackboardGroupID))
    return
  end
  if 0 == BlackboardGroupID then
    _SP.Logger.Log("s_WP_WPG_WantedPosterBattleSystem:ApplyServerAffixBlackboardValues, BlackboardGroupID is 0, skip apply.")
    return
  end
  local AffixSubModule = self:GetOtherSubModule("Affix")
  if nil == AffixSubModule then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:ApplyServerAffixBlackboardValues, Affix module is nil")
    return
  end
  _SP.Logger.Log("s_WP_WPG_WantedPosterBattleSystem:ApplyServerAffixBlackboardValues, BlackboardGroupID:", tostring(BlackboardGroupID))
  AffixSubModule:SetServerBlackboardValues(BlackboardChars)
end

function s_WP_WPG_WantedPosterBattleSystem:GetUploadAffixBlackboardValues()
  if not self:IsCustomBattle() then
    return 0, {}
  end
  local BlackboardGroupID = self.BlackboardGroupIDCache or 0
  if BlackboardGroupID <= 0 then
    return 0, {}
  end
  local AffixSubModule = self:GetOtherSubModule("Affix")
  if nil == AffixSubModule then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:GetUploadAffixBlackboardValues, Affix module is nil")
    return 0, {}
  end
  local Result = {}
  local BlackboardChars = AffixSubModule:GetServerBlackboardValues()
  local WritableKeyMap = self.ClientWritableBlackboardKeyMap or {}
  for _, BlackboardChar in ipairs(BlackboardChars) do
    if type(BlackboardChar) == "table" and type(BlackboardChar.char_uid) == "number" and "table" == type(BlackboardChar.entries) then
      local Entries = {}
      for _, Entry in ipairs(BlackboardChar.entries) do
        if type(Entry) == "table" and WritableKeyMap[Entry.key] then
          Entries[#Entries + 1] = {
            key = Entry.key,
            value = Entry.value
          }
        end
      end
      if #Entries > 0 then
        Result[#Result + 1] = {
          char_uid = BlackboardChar.char_uid,
          entries = Entries
        }
      end
    end
  end
  _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterBattleSystem:GetUploadAffixBlackboardValues, GroupID=%s ResultCount=%s", tostring(BlackboardGroupID), tostring(#Result)))
  return BlackboardGroupID, Result
end

function s_WP_WPG_WantedPosterBattleSystem:IsEndlessBattle()
  return self.BattleSubType == EWantedPosterBattleType.Endless
end

function s_WP_WPG_WantedPosterBattleSystem:IsZombieBattle()
  return self.BattleSubType == EWantedPosterBattleType.Zombie
end

function s_WP_WPG_WantedPosterBattleSystem:IsUninjuredBattle()
  return self.BattleSubType == EWantedPosterBattleType.Uninjured
end

function s_WP_WPG_WantedPosterBattleSystem:GetPlayerTakenMonsterDamageHitCount()
  local BattleCommonModule = self:GetOtherSubModule("BattleCommon")
  if nil == BattleCommonModule then
    _SP.Logger.LogWarn("s_WP_WPG_WantedPosterBattleSystem:GetPlayerTakenMonsterDamageHitCount, BattleCommon unavailable")
    return 0
  end
  return BattleCommonModule:GetPlayerTakenMonsterDamageHitCount()
end

function s_WP_WPG_WantedPosterBattleSystem:GetUninjuredBattleData()
  if not self:IsUninjuredBattle() or self.AwardGroupIDCache == nil then
    return nil
  end
  local Result = {}
  local UninjuredContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAwardGroup)
  for _, UninjuredData in pairs(UninjuredContentTable) do
    if UninjuredData.Group == self.AwardGroupIDCache then
      table.insert(Result, UninjuredData.Count)
    end
  end
  return Result
end

function s_WP_WPG_WantedPosterBattleSystem:GetZombieBattleData()
  if not self:IsZombieBattle() or self.AwardGroupIDCache == nil then
    return nil
  end
  local Result = {}
  local ZombieContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPZombieContent)
  for _, ZombieData in pairs(ZombieContentTable) do
    if ZombieData.Group == self.AwardGroupIDCache then
      table.insert(Result, ZombieData.Count)
    end
  end
  return Result
end

function s_WP_WPG_WantedPosterBattleSystem:IsCustomBattle()
  return self.BattleSubType == EWantedPosterBattleType.Normal or self:IsEndlessBattle() or self:IsZombieBattle() or self:IsUninjuredBattle()
end

return s_WP_WPG_WantedPosterBattleSystem
