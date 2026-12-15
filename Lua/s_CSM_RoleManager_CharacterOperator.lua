local s_CSM_RoleManager_CharacterOperator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ChangeCharacterResultType = {
  Success = 0,
  Fail_Cooldown = 1,
  Fail_SystemStateForbidden = 2,
  Fail_InValidState = 3,
  Fail_Unknown = 4
}

local function BuildSkillGrowthAttributeDataArray(skill_growth_data)
  local skill_growth_attribute_data_array = UE.TArray(UE.FSP_SkillGrowthAttributeData)
  if nil == skill_growth_data then
    return skill_growth_attribute_data_array
  end
  for _, skill_group in pairs(skill_growth_data) do
    local skill_growth_attribute_data = UE.FSP_SkillGrowthAttributeData()
    skill_growth_attribute_data.SkillGrowthID = skill_group.SkillGroupID or 0
    skill_growth_attribute_data.GrowthLevel = skill_group.level or 0
    skill_growth_attribute_data.GrowthSkillType = skill_group.GrowthSkillType or 0
    local damage_id_array = UE.TArray(UE.int32)
    if nil ~= skill_group.damage_id_list then
      for _, damage_id in ipairs(skill_group.damage_id_list) do
        damage_id_array:Add(damage_id)
      end
    end
    skill_growth_attribute_data.DamageIDs = damage_id_array
    local buff_id_array = UE.TArray(UE.int32)
    if nil ~= skill_group.buff_id_list then
      for _, buff_id in ipairs(skill_group.buff_id_list) do
        buff_id_array:Add(buff_id)
      end
    end
    skill_growth_attribute_data.BuffIDs = buff_id_array
    skill_growth_attribute_data_array:Add(skill_growth_attribute_data)
  end
  return skill_growth_attribute_data_array
end

function s_CSM_RoleManager_CharacterOperator:OnConstruct(WaitingList)
  local InputSys = self:GetOtherSubModule("InputSystem")
  if nil ~= InputSys then
    local inputAction = _SP.DataManager.DataEnumTypeConfig.InputAction
  end
  self.CachedCharacterLocation = _SP.BaseType.FVector:new(0, 0, 0)
  self.CachedCharacterRotation = _SP.BaseType.FRotator:new(0, 0, 0)
  self.CachedCharacterDirection = _SP.BaseType.FVector:new(0, 0, 0)
  self.characterTransform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(0, 0, 0), _SP.BaseType.FRotator:new(0, 0, 0))
  self.WaitCreateCharacterData = nil
  self.elementAttributeInfo = {}
  self.OnEventRoleChanged = _SP.DeclarationUtil.LuaDelegate()
  self.switchCDActive = false
  self.switchCDElapsed = 0
  self.curRoleIndex = 1
  self.curRoleID = 0
  self.CharacterSwitchAudioDataTable = nil
  self.SpecialMoveDisableMap = {}
  self.currentCharacterInstIDMap = {}
  self._character_level_data_changed_bind_id = nil
  self._talent_data_changed_bind_id = nil
  self.onCurrentCharacterChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.onCharacterCreatedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.currentCharacterChangedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterChanged, self, self.OnRoleManagerCharacterChangedCallbackFunc)
  self.ChangeRoleOperationHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerChangeControlRoleOperation, self, self.OnChangeRoleOperationCallbackFunc)
  self.enterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.leaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  local dbConfig = _SP.DataManager.DBConfig
  self.HealEffectFlag = false
  self.HealEffectHandle = nil
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == self.RoleManager then
    _SP.Logger.LogError(string.format("s_CSM_RoleManager_CharacterOperator:OnConstruct RoleManager is nil"))
    return
  end
  self.bSwitchCharacterDisabled = false
  self.bIsMuninHuginChangeMode = false
  self.AutoStandUpTimer = nil
  self:InitBattleAttributePropertyList()
  local roleManagerConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RoleManagerConfig, 1)
  if roleManagerConfig and roleManagerConfig.ConfigPath then
    if self.RoleManager:RequestLoadConfig(roleManagerConfig.ConfigPath) then
      _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnConstruct Load RoleManager Config Succeed")
    else
      _SP.Logger.LogCfgError("C_RoleManagerConfig", 1, nil, "s_CSM_RoleManager_CharacterOperator:OnConstruct Load RoleManager Config Failed")
      return
    end
  end
  local NPCExposedShowConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RoleManagerConfig, 2)
  if NPCExposedShowConfig and NPCExposedShowConfig.ConfigPath then
    if self.RoleManager:RequestLoadNPCExposedShowConfig(NPCExposedShowConfig.ConfigPath) then
      _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnConstruct Load NPC Exposed Show Config Succeed")
    else
      _SP.Logger.LogCfgError("C_RoleManagerConfig", 2, nil, "s_CSM_RoleManager_CharacterOperator:OnConstruct Load NPC Exposed Show Config Failed")
      return
    end
  end
  self.RoleManager:OnConfigLoaded()
  self:InitializeCharacterSwitchAudio(roleManagerConfig and roleManagerConfig.ConfigPath)
end

function s_CSM_RoleManager_CharacterOperator:InitBattleAttributePropertyList()
  local C_BattleAttributeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleAttributeTable)
  if nil == C_BattleAttributeTable then
    _SP.Logger.LogCfgError("C_BattleAttributeTable", nil, nil, "s_CSM_RoleManager_CharacterOperator:InitBattleAttributePropertyList: C_BattleAttributeTable not found !")
    return
  end
  local AttrEnumToNameMap = _SP.DataManager:CreateReverseLookupTable(_SP.DataManager.DataEnumTypeConfig.Attr_Enum)
  local RowDataArray = UE.TArray(UE.FSP_BattleAttributePropertyRowData)
  for _, row in pairs(C_BattleAttributeTable) do
    local FSP_BattleAttributePropertyRowData = UE.FSP_BattleAttributePropertyRowData()
    FSP_BattleAttributePropertyRowData.Attr_Name = AttrEnumToNameMap[row.Attr_Enum]
    FSP_BattleAttributePropertyRowData.Allow_CharacterOnly = not not row.Allow_CharacterOnly
    FSP_BattleAttributePropertyRowData.Allow_MonsterOnly = not not row.Allow_MonsterOnly
    FSP_BattleAttributePropertyRowData.Allow_Permyriad = not not row.Allow_Permyriad
    FSP_BattleAttributePropertyRowData.Maximum = row.Maximum
    FSP_BattleAttributePropertyRowData.Minimum = row.Minimum
    FSP_BattleAttributePropertyRowData.Default = row.Default
    RowDataArray:Add(FSP_BattleAttributePropertyRowData)
  end
  self.RoleManager:InitBattleAttributePropertyList(RowDataArray)
end

function s_CSM_RoleManager_CharacterOperator:OnInitialize(waitingList)
  _SP.AudioUtil.LoadAudioEventAssetAsync(self.SubModuleConfig.CharacterSwitchAudioID, "RoleManager_CharacterSwitch")
  if self.RoleManager then
    self.RoleManager:LuaInitializeSystem()
  end
  if not self.RoleManager or not self.RoleManager:TryTeamDisable(true) then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:OnInitialize TryTeamDisable true is Failed"))
  end
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTickFast)
  self:RequestObserveGameEffectPreload(self.SubModuleConfig.ObserveEffectID)
  self:RequestObserveGameEffectPreload(self.SubModuleConfig.CommonCameraRotationEffectID)
  self:RequestObserveGameEffectPreload(self.SubModuleConfig.NPCExposeWarningEffectID)
  local EEBModule = self:GetOtherSubModule("NPCEnterBattle")
  if nil ~= EEBModule then
    local GameEffectIDs = EEBModule:GetAllExposeNPCGameEffectIDs()
    local GEIDs_UEArray = UE.TArray(0)
    for _, gameEffectID in pairs(GameEffectIDs) do
      GEIDs_UEArray:Add(gameEffectID)
    end
    self.RoleManager:PreloadGameEffects(GEIDs_UEArray, UE.ESPGameEffectCallType.SPGECall_RoleManager_NPCExpose)
  end
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PDDModule then
    local TeamDataSystem = PDDModule:GetSubModuleSystem("TeamData")
    self.OnActiveCharacterChangeHandle = TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnActiveCharacterChange)
    self._character_level_data_changed_bind_id = PDDModule:RegisterCharacterLevelDataChangedDelegate(self, self.UpdateTrainingAttributes)
    self._talent_data_changed_bind_id = PDDModule:RegisterTalentDataChangedDelegate(self, self.UpdateTrainingAttributes)
    local currentActiveCharacters = TeamDataSystem:GetCurrentTeamCharacterIDs()
    if currentActiveCharacters then
      for _, inst_id in ipairs(currentActiveCharacters) do
        if 0 ~= inst_id then
          self:PreloadEnterExitBattleEffect(inst_id)
        end
      end
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:OnInitialize PlayerDetailDataModule is nil"))
  end
  if nil == self.WaitCreateCharacterData then
    _SP.Logger.LogError(string.format("s_CSM_RoleManager_CharacterOperator:OnInitialize WaitCreateCharacterData is nil, make sure SubModule_RoleManager is initialized after PlayerDetailDataModule!"))
    return
  end
  if 0 == #self.WaitCreateCharacterData then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:OnInitialize WaitCreateCharacterData has no data"))
    return
  end
  local TArray = UE.TArray
  local SpawnAttributeArray = TArray(UE.FSP_AttributeInitDatas)
  for _, CharacterData in ipairs(self.WaitCreateCharacterData) do
    local PlayerAttributeData = self:GetNewCharacterData(CharacterData)
    SpawnAttributeArray:Add(PlayerAttributeData)
    self.currentCharacterInstIDMap[CharacterData.InstID] = true
  end
  local elementInfo = self:TranslateElementInfo(self.elementAttributeInfo)
  local MainCharacterID = _SP.NetWork.ServerGlobalConfig.default_character
  if nil == MainCharacterID then
    _SP.Logger.Log(string.format("s_CSM_RoleManager_CharacterOperator:BuildMainCharacterData _SP.NetWork.ServerGlobalConfig.default_character is nil"))
    MainCharacterID = 1001
    local value = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterConfig, "MainCharacterID")
    if nil ~= value then
      MainCharacterID = math.floor(value)
    end
  end
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if not CharacterPawnIDTable then
    _SP.Logger.LogCfgError("C_CharacterPawnIDTable", nil, nil, "s_CSM_RoleManager_CharacterOperator:CreateCharacterList CharacterPawnIDTable is nil")
    return
  end
  if CharacterPawnIDTable[MainCharacterID].PawnID then
  else
    _SP.Logger.LogErrorFormat("s_CSM_RoleManager_CharacterOperator:BuildMainCharacterData CharacterPawnIDTable[%q] is nil", MainCharacterID)
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : PlayerDetailDataModule is nil")
    return
  end
  local TeamData = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not TeamData then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : TeamDataSystem is nil")
    return
  end
  local ServerActiveCharacterSlot = TeamData:GetActiveCharacterSlotIndexFromServer()
  if nil == ServerActiveCharacterSlot then
    _SP.Logger.LogFormat(string.format("s_CSM_RoleManager_CharacterOperator:OnRoleManagerCharacterCreatedCallbackFunc ServerActiveCharacterSlot is nil"))
    ServerActiveCharacterSlot = 1
  end
  self.RoleManager:CreateProtagonist(PlayerDetailDataModule:GetCurrentMainCharacterID())
  self:_RefreshCharacterAssembleSkinID()
  local InitCharacterIndex = TeamData:GetCurrentCharacterSlotToIndex(ServerActiveCharacterSlot) or 1
  self.RoleManager:CreateCharacterFromLuaData(SpawnAttributeArray, self.characterTransform, elementInfo, InitCharacterIndex - 1)
  self.RoleManagerCharacterCreatedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnRoleManagerCharacterCreatedCallbackFunc)
  if self.RoleManagerCharacterCreatedHandle then
    self.WaitingListHandle = waitingList:RegisterWaitingList("RoleManager_CreateCharacters")
  else
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:OnInitialize RegisterCppEvent OnRoleManagerCharacterCreated Failed")
  end
  local EffectIDArray = UE.TArray(0)
  EffectIDArray:Add(self.SubModuleConfig.HPIncreaseEffectID)
  self.HealEffectHandle = self.RoleManager:PreloadGameEffects(EffectIDArray, UE.ESPGameEffectCallType.SPGECall_Lua_HealEffect)
end

function s_CSM_RoleManager_CharacterOperator:OnActive(WaitingList)
  if self.RoleManager then
    self.RoleManager:LuaActiveSystem()
  end
  if _SP.CameraSystem then
    _SP.CameraSystem:ResetCameraRotation()
  end
  if not self.RoleManager or not self.RoleManager:TryTeamDisable(false) then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:OnActive TryTeamDisable false is Failed"))
  end
end

function s_CSM_RoleManager_CharacterOperator:CreateCharacterList(tCreateCharacterInfo, InElementAttributeInfo)
  self.elementAttributeInfo = InElementAttributeInfo
  self.WaitCreateCharacterData = tCreateCharacterInfo
end

function s_CSM_RoleManager_CharacterOperator:BuildMainCharacterData()
  local characterID = _SP.NetWork.ServerGlobalConfig.default_character
  if nil == characterID then
    _SP.Logger.Log(string.format("s_CSM_RoleManager_CharacterOperator:BuildMainCharacterData _SP.NetWork.ServerGlobalConfig.default_character is nil"))
    characterID = 1001
    local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterConfig)
    if nil ~= CharacterPawnIDTable then
      characterID = math.floor(CharacterPawnIDTable.MainCharacterID)
    end
  end
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if not CharacterPawnIDTable then
    return false
  end
  if CharacterPawnIDTable[characterID] then
    local PlayerAttributeData = UE.FSP_AttributeInitDatas()
    PlayerAttributeData.InstID = characterID
    PlayerAttributeData.PawnID = CharacterPawnIDTable[characterID].PawnID
    PlayerAttributeData.CharacterID = characterID
    return PlayerAttributeData
  else
    _SP.Logger.LogErrorFormat("s_CSM_RoleManager_CharacterOperator:BuildMainCharacterData CharacterPawnIDTable[%q] is nil", characterID)
  end
  return nil
end

function s_CSM_RoleManager_CharacterOperator:OnEnterBattle_CollectBattleInitData()
  local SilverCreatureSubModule = self:GetOtherSubModule("SilverCreatureSystem")
  local MainModuleType = _SP.ModuleManager.CurrentModuleType
  if SilverCreatureSubModule and (MainModuleType == _SP.CommonDefine.ModuleType.WantedPoster or MainModuleType == _SP.CommonDefine.ModuleType.Dungeon) then
    SilverCreatureSubModule:SummonAllSilverCreature()
    _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator : SummonAllSilverCreature")
  else
    _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator : SilverCreatureSubModule is nil, will not summon silver creature")
  end
end

function s_CSM_RoleManager_CharacterOperator:OnPostFight_ClearBattleSystemData()
  local SilverCreatureSubModule = self:GetOtherSubModule("SilverCreatureSystem")
  local MainModuleType = _SP.ModuleManager.CurrentModuleType
  if SilverCreatureSubModule and (MainModuleType == _SP.CommonDefine.ModuleType.WantedPoster or MainModuleType == _SP.CommonDefine.ModuleType.Dungeon) then
    SilverCreatureSubModule:UnSummonAllSilverCreature()
    _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator : UnSummonAllSilverCreature")
  end
end

function s_CSM_RoleManager_CharacterOperator:RefreshBattleAttributesToCharacters()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:RefreshBattleAttributesToCharacters RoleManager is nil"))
    return
  end
  if not _SP.NetWork:IsNetMode() then
    self:InitTeamCharacterAttributes()
  end
  local OutsideBuffSubModule = self:GetOtherSubModule("OutsideBuff")
  if nil ~= OutsideBuffSubModule and self.RoleManager ~= nil then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if nil ~= PlayerDetailDataModule then
      local team_inst_id_list = PlayerDetailDataModule:GetCurrentTeamInstIDList()
      if nil ~= team_inst_id_list then
        for _, inst_id in pairs(team_inst_id_list) do
          if 0 ~= inst_id then
            local FSP_PlayerBuffEffectInitData = OutsideBuffSubModule:GetCharacterBuffEffectInitData(inst_id)
            if nil ~= FSP_PlayerBuffEffectInitData then
              self.RoleManager:InitPlayerBuffEffectInitData(FSP_PlayerBuffEffectInitData)
            end
          end
        end
      end
    else
      local FSP_PlayerBuffEffectInitData = OutsideBuffSubModule:GetCharacterBuffEffectInitData(0)
      if nil ~= FSP_PlayerBuffEffectInitData then
        self.RoleManager:InitPlayerBuffEffectInitData(FSP_PlayerBuffEffectInitData)
      end
    end
  end
  self:GetTeamGemData()
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:RefreshBattleAttributesToCharacters completed.")
end

function s_CSM_RoleManager_CharacterOperator:OnRoleManagerCharacterCreatedCallbackFunc()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if self.RoleManagerCharacterCreatedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RoleManagerCharacterCreatedHandle)
    self.RoleManagerCharacterCreatedHandle = nil
  end
  self.onCharacterCreatedEvent:Broadcast()
  local MainModuleType = _SP.ModuleManager.CurrentModuleType
  local SilverCreatureSubModule = self:GetOtherSubModule("SilverCreatureSystem")
  if SilverCreatureSubModule and MainModuleType == _SP.CommonDefine.ModuleType.BigWorld then
    SilverCreatureSubModule:SummonAllSilverCreature()
  end
end

function s_CSM_RoleManager_CharacterOperator:InitializeCharacterSwitchAudio(roleManagerConfigPath)
  self.CharacterSwitchAudioDataTable = nil
  if not roleManagerConfigPath then
    return
  end
  local loadedRoleManagerConfig = _SP.LoadManager:ResolveObject(roleManagerConfigPath)
  if not loadedRoleManagerConfig then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:InitializeCharacterSwitchAudio RoleManagerConfig is nil")
    return
  end
  self.CharacterSwitchAudioDataTable = loadedRoleManagerConfig.DT_CharacterSwitchAudio
  if not self.CharacterSwitchAudioDataTable then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:InitializeCharacterSwitchAudio DT_CharacterSwitchAudio is nil")
    return
  end
  local rowStruct = self.CharacterSwitchAudioDataTable.RowStruct
  if not rowStruct or UE.UKismetSystemLibrary.GetObjectName(rowStruct) ~= "SPCharacterSwitchAudioRow" then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:InitializeCharacterSwitchAudio invalid RowStruct")
    self.CharacterSwitchAudioDataTable = nil
  end
end

function s_CSM_RoleManager_CharacterOperator:TryPlayCharacterSwitchAudio()
  if not self.CharacterSwitchAudioDataTable then
    return
  end
  local controlledPawn = UE.UGameplayStatics.GetPlayerPawn(_SP.GetWorld(), 0)
  if not controlledPawn or not controlledPawn:IsValid() then
    return
  end
  local actorInfo = controlledPawn:GetComponentByClass(UE.USPActorInfo.StaticClass())
  if not actorInfo or not actorInfo:IsValid() then
    return
  end
  local pawnID = actorInfo.ActorSubTypeID
  if not pawnID or pawnID <= 0 then
    return
  end
  local audioRow = UE.FSPCharacterSwitchAudioRow()
  local found = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(self.CharacterSwitchAudioDataTable, tostring(pawnID), audioRow)
  if not found or audioRow.EventId <= 0 then
    return
  end
  UE.USPSystemFunctionLibrary.PlayAudioAtActorSync(audioRow.EventId, controlledPawn, "s_CSM_RoleManager_CharacterOperator:OnRoleManagerCharacterChangedCallbackFunc", false)
end

function s_CSM_RoleManager_CharacterOperator:OnRoleManagerCharacterChangedCallbackFunc(characterIndex)
  self.curRoleIndex = characterIndex + 1
  _SP.AudioUtil.PlayAudioAt2DAsync(self.SubModuleConfig.CharacterSwitchAudioID)
  self:TryPlayCharacterSwitchAudio()
  if self.onCurrentCharacterChangedEvent then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if not PlayerDetailDataModule then
      _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : PlayerDetailDataModule is nil")
      return
    end
    local TeamData = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
    if not TeamData then
      _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : TeamData is nil")
      return
    end
    local roleList = TeamData:GetCurrentTeamCharacterIDs()
    local Slot = TeamData:GetCurrentCharacterIndexToSlot(self.curRoleIndex)
    self.curRoleID = roleList[Slot]
    self.onCurrentCharacterChangedEvent:Broadcast(characterIndex + 1)
    local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
    if CommonUISubModule then
      local reactorSystem = CommonUISubModule:GetSubModuleSystem("ReactorSystem")
      if not reactorSystem then
        _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : ReactorSystem is nil")
        return
      end
      local UISkillButtonModule = self:GetOtherSubModule("UISkillButton")
      if UISkillButtonModule then
        local reactorLevelValue, curReactorValue, isShow = reactorSystem:GetReactorPredictValueAndReactorThirdLevel()
        if reactorLevelValue <= curReactorValue then
          UISkillButtonModule:SetShowVX_LeftKey(true, isShow)
        else
          UISkillButtonModule:SetShowVX_LeftKey(false)
        end
      end
    end
  end
end

function s_CSM_RoleManager_CharacterOperator:OnChangeRoleOperationCallbackFunc(OperationValue)
  if nil ~= OperationValue then
    local LogicKeyValueCollection = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
    if OperationValue >= LogicKeyValueCollection.LK_Key_1 and OperationValue <= LogicKeyValueCollection.LK_Key_4 then
      local RoleSlot = OperationValue - LogicKeyValueCollection.LK_Key_1 + 1
      _SP.Logger.Log("OnChangeRoleOperationCallbackFunc OperationValue:" .. tostring(OperationValue) .. " RoleSlot:" .. tostring(RoleSlot))
      self:ChangeCharacterByShortcut(RoleSlot)
    end
    if LogicKeyValueCollection.LK_Key_PageUp == OperationValue then
      _SP.Logger.Log("OnChangeRoleOperationCallbackFunc OperationValue:" .. tostring(OperationValue))
      self:ChangeNextRole(false)
    end
    if LogicKeyValueCollection.LK_Key_PageDown == OperationValue then
      _SP.Logger.Log("OnChangeRoleOperationCallbackFunc OperationValue:" .. tostring(OperationValue))
      self:ChangeNextRole(true)
    end
  end
end

function s_CSM_RoleManager_CharacterOperator:GetCurRoleIndex()
  return self.curRoleIndex
end

function s_CSM_RoleManager_CharacterOperator:GetCurRoleID()
  return self.curRoleID
end

function s_CSM_RoleManager_CharacterOperator:InitSingleCharacterAttribute(tAttributeInitInfo)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:InitSingleCharacterAttribute RoleManager is nil"))
    return
  end
  local SP_AttributeInitDatas = UE.FSP_AttributeInitDatas()
  SP_AttributeInitDatas.InstID = tAttributeInitInfo.InstID
  SP_AttributeInitDatas.CharacterID = tAttributeInitInfo.CharacterID
  SP_AttributeInitDatas.PawnID = tAttributeInitInfo.PawnID
  SP_AttributeInitDatas.Level = tAttributeInitInfo.Level
  local AllInitData = UE.TArray(UE.FSP_AttributeInitData)
  for _, AttributeData in pairs(tAttributeInitInfo.InitDatas) do
    local SP_AttributeInitData = UE.FSP_AttributeInitData()
    SP_AttributeInitData.AttributeType = AttributeData.AttributeType
    SP_AttributeInitData.BaseValue = AttributeData.BaseValue
    SP_AttributeInitData.BaseValue_Extra = AttributeData.BaseValue_Extra
    SP_AttributeInitData.InitValue = AttributeData.InitValue
    SP_AttributeInitData.ModValue_Add = AttributeData.ModValue_Add
    SP_AttributeInitData.ModValue_Multi = AttributeData.ModValue_Multi
    AllInitData:Add(SP_AttributeInitData)
  end
  SP_AttributeInitDatas.InitData = AllInitData
  self.RoleManager:InitCharacterAttribute(SP_AttributeInitDatas)
end

function s_CSM_RoleManager_CharacterOperator:UpdateCharacterAttribute(tCharacterAttributeInfo)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:UpdateCharacterAttribute RoleManager is nil"))
    return
  end
  local UpdateAttributeDataList = UE.FSP_AttributeModUpdateDataSet()
  if tCharacterAttributeInfo.AttributeType and tCharacterAttributeInfo.Mod_Additive and tCharacterAttributeInfo.Mod_Multi then
    local AttributeModUpdateData = UE.FSP_AttributeModUpdateData()
    AttributeModUpdateData.AttributeType = tCharacterAttributeInfo.AttributeType
    AttributeModUpdateData.Mod_Additive = tCharacterAttributeInfo.Mod_Additive
    AttributeModUpdateData.Mod_Multi = tCharacterAttributeInfo.Mod_Multi
    UpdateAttributeDataList.AttributeOverrideDataList:Add(AttributeModUpdateData)
  end
  local UpdateAttributeMap = UE.TMap(0, UE.FSP_AttributeModUpdateDataSet)
  UpdateAttributeMap:Add(tCharacterAttributeInfo.CharacterID, UpdateAttributeDataList)
  RoleManager:UpdateCharacterAttribute(UpdateAttributeMap)
end

function s_CSM_RoleManager_CharacterOperator:SetSwitchCharacterDisabled(Disabled)
  local IsChanged = self.bSwitchCharacterDisabled ~= Disabled
  self.bSwitchCharacterDisabled = Disabled
  return IsChanged
end

function s_CSM_RoleManager_CharacterOperator:OnUnInitialize()
  _SP.Logger.Log("s_CSM_RoleManager_CreateCharacter:OnUnInitialize")
  if self.RoleManagerCharacterCreatedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RoleManagerCharacterCreatedHandle)
    self.RoleManagerCharacterCreatedHandle = nil
  end
  if self.currentCharacterChangedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.currentCharacterChangedHandle)
  end
  if self.ChangeRoleOperationHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ChangeRoleOperationHandle)
  end
  _SP.AudioUtil.ReleaseAudioEventAsset(self.SubModuleConfig.CharacterSwitchAudioID)
  if nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.enterWorldStateHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.leaveWorldStateHandle)
  if self.OnActiveCharacterChangeHandle then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      local TeamData = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
      if TeamData then
        TeamData:UnRegisterOnActiveTeamCharacterChange(self.OnActiveCharacterChangeHandle)
      end
    end
    self.OnActiveCharacterChangeHandle = nil
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= self._character_level_data_changed_bind_id then
    if nil ~= PlayerDetailDataModule then
      PlayerDetailDataModule:UnRegisterCharacterLevelDataChangedDelegate(self._character_level_data_changed_bind_id)
    end
    self._character_level_data_changed_bind_id = nil
  end
  if nil ~= self._talent_data_changed_bind_id then
    if nil ~= PlayerDetailDataModule then
      PlayerDetailDataModule:UnRegisterTalentDataChangedDelegate(self._talent_data_changed_bind_id)
    end
    self._talent_data_changed_bind_id = nil
  end
  if self.RoleManager then
    self.RoleManager:LuaDeactivateSystem()
  end
  self.HealEffectFlag = false
  if nil ~= self.HealEffectHandle then
    self.RoleManager:UnloadGameEffects(self.HealEffectHandle)
    self.HealEffectHandle = nil
  end
  if self.RoleManager then
    self.RoleManager:LuaUninitializeSystem()
  end
  self.SpecialMoveDisableMap = {}
  self.bIsMuninHuginChangeMode = false
  self.CharacterSwitchAudioDataTable = nil
end

function s_CSM_RoleManager_CharacterOperator:ChangeCharacterByShortcut(Slot)
  _SP.Logger.LogFormat("s_CSM_RoleManager_CharacterOperator:ChangeCharacterByShortcut Slot: %d", Slot)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:ChangeCharacterByShortcut PlayerDetailDataModule is nil")
    return
  end
  local TeamData = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not TeamData then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:ChangeCharacterByShortcut TeamDataSystem is nil")
    return
  end
  local CharacterIndex = TeamData:GetCurrentCharacterSlotToIndex(Slot)
  if not CharacterIndex then
    _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:ChangeCharacterByShortcut Slot invalid. Don't change")
    return
  end
  local Result = self.ParentSubModule.FunctionDispatcher:ChangeCharacter(CharacterIndex)
  if Result == ChangeCharacterResultType.Fail_InValidState then
    local popup = self:GetOtherSubModule("Popup")
    if popup then
      popup:OnNeedOpenReviveWidget(Slot)
    end
    return
  end
end

function s_CSM_RoleManager_CharacterOperator:IsSwitchCooldownActive()
  return self.switchCDActive
end

function s_CSM_RoleManager_CharacterOperator:_TriggerSwitchCD()
  self.switchCDActive = true
  self.switchCDElapsed = 0
end

function s_CSM_RoleManager_CharacterOperator:_TickSwitchCD(DeltaTime)
  if not self.switchCDActive then
    return
  end
  local elapsed = self.switchCDElapsed + DeltaTime
  local total = self.SubModuleConfig.ChangeRoleCDTime
  local remaining = total - elapsed
  local ended = remaining <= 0
  self.OnEventRoleChanged:ExecuteIfBind(ended and 0 or remaining, total)
  if ended then
    self.switchCDActive = false
    self.switchCDElapsed = 0
  else
    self.switchCDElapsed = elapsed
  end
end

function s_CSM_RoleManager_CharacterOperator:CanSwitchInCharacter(characterIndex)
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if not SystemFunctionController then
    return true, nil
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local TeamData = PlayerDetailDataModule and PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not TeamData then
    return true, nil
  end
  local slot = TeamData:GetCurrentCharacterIndexToSlot(characterIndex)
  local characterIDList = TeamData:GetCurrentTeamCharacterCharacterIDsConst()
  local targetCharacterID = slot and characterIDList and characterIDList[slot]
  if not targetCharacterID then
    return true, nil
  end
  local rules = SystemFunctionController:GetCharacterSwitchInRules(targetCharacterID)
  for _, rule in pairs(rules or {}) do
    local disableInfo, systemFunctionType = SystemFunctionController:GetSystemFunctionDisableInfoByReason(rule.DisableSource)
    if disableInfo then
      return false, {
        CharacterID = targetCharacterID,
        DisableSource = rule.DisableSource,
        ToastID = rule.DisableToast,
        DisableInfo = disableInfo,
        SystemFunctionType = systemFunctionType
      }
    end
  end
  return true, nil
end

function s_CSM_RoleManager_CharacterOperator:ShowSwitchInForbiddenToast(forbiddenInfo)
  local disableInfo = forbiddenInfo and forbiddenInfo.DisableInfo
  local disableParams = disableInfo and disableInfo.DisableParams
  local toastID = forbiddenInfo and forbiddenInfo.ToastID or disableParams and disableParams.ToastID
  if not toastID or 0 == toastID then
    return
  end
  local popup = self:GetOtherSubModule("Popup")
  local popupSystem = popup and popup:GetSubModuleSystem("PopupSystem")
  if popupSystem then
    popupSystem:ShowToastWidgetByID(toastID)
  end
end

function s_CSM_RoleManager_CharacterOperator:ChangeCharacter(character_index)
  _SP.Logger.LogFormat("s_CSM_RoleManager_CharacterOperator:ChangeCharacter index: %d", character_index)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ChangeCharacter RoleManager is nil"))
    return ChangeCharacterResultType.Fail_Unknown
  end
  local isCurrentCharacter = character_index == self.curRoleIndex
  if isCurrentCharacter and not self.RoleManager:IsInFight() then
    return ChangeCharacterResultType.Success
  end
  if self.bSwitchCharacterDisabled then
    _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:ChangeCharacter SwitchCharacterDisabled by SystemFunctionController")
    local InputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
    if InputDeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
      local FocusModule = self:GetOtherSubModule("FocusSubModule")
      if FocusModule and (FocusModule:IsAbsorbing() or FocusModule:IsCaptureHolding()) then
        return ChangeCharacterResultType.Fail_SystemStateForbidden
      end
    end
    local disableInfo = _SP.SystemFunctionController:GetSystemFunctionDisableInfo(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SwitchCharacter)
    if not disableInfo then
      return ChangeCharacterResultType.Fail_SystemStateForbidden
    end
    for _, disableInfoData in pairs(disableInfo) do
      if disableInfoData.DisableParams then
        local toast = disableInfoData.DisableParams.ToastID
        if toast and 0 ~= toast then
          self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(toast)
          return ChangeCharacterResultType.Fail_SystemStateForbidden
        end
      end
    end
    return ChangeCharacterResultType.Fail_SystemStateForbidden
  end
  local canSwitchIn, forbiddenInfo = self:CanSwitchInCharacter(character_index)
  if not canSwitchIn then
    self:ShowSwitchInForbiddenToast(forbiddenInfo)
    return ChangeCharacterResultType.Fail_SystemStateForbidden
  end
  if self:IsSwitchCooldownActive() then
    _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:ChangeCharacter in CD, can not change")
    return ChangeCharacterResultType.Fail_Cooldown
  end
  local targetIndex = character_index - 1
  local bSwitchSuccess = false
  local bUpdateCurRoleIndex = true
  local isOnlySurvivorSelfSwitch = isCurrentCharacter and self.RoleManager:IsInFight() and -1 == self.RoleManager:FindNextHealthyCharacterIndex(targetIndex)
  if isOnlySurvivorSelfSwitch then
    _SP.Logger.LogWarn(string.format("[CurrentCharacterChangeRoleSkill] Sole-survivor self-switch is disabled: single-person chain skill removed. CharacterIndex=%d TargetIndex=%d", character_index, targetIndex))
  elseif _SP.GMSystem and _SP.GMSystem.CoaxialTest_2Plus2Enabled then
    bSwitchSuccess = self.RoleManager:CoaxialTest_TryRequestSwitch2Plus2(targetIndex)
  elseif _SP.GMSystem and _SP.GMSystem.CoaxialTest_NMEnabled then
    if _SP.GMSystem.CoaxialTest_SyncNMRoleModesToRoleManager then
      _SP.GMSystem:CoaxialTest_SyncNMRoleModesToRoleManager(self.RoleManager)
    end
    local bBackstageOnly = _SP.GMSystem.CoaxialTest_IsNMRoleBackstageOnly and _SP.GMSystem:CoaxialTest_IsNMRoleBackstageOnly(character_index)
    bUpdateCurRoleIndex = not bBackstageOnly
    bSwitchSuccess = self.RoleManager:CoaxialTest_TryRequestSwitchNM(targetIndex, _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(0, 0, 0)))
  elseif self.RoleManager:GetPawnHasFreeSupportSkillWindow() then
    bUpdateCurRoleIndex = false
    local castResult = self.RoleManager:TryCastRoguelikeSpecialSkill(targetIndex, _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(0, 0, 0)))
    bSwitchSuccess = castResult == UE.ESPRoguelikeSpecialSkillCastResult.Success
  else
    bSwitchSuccess = self.RoleManager:TrySwitchCharacter(targetIndex, false)
  end
  if not bSwitchSuccess then
    _SP.Logger.LogFormat("s_CSM_RoleManager_CharacterOperator:ChangeCharacter TryChangeCharacter failed index: %d", character_index)
    return ChangeCharacterResultType.Fail_InValidState
  end
  _SP.Logger.LogFormat("s_CSM_RoleManager_CharacterOperator:ChangeCharacter ChangeCharacter to index: %d", character_index)
  if bUpdateCurRoleIndex then
    self.curRoleIndex = character_index
  end
  self:_TriggerSwitchCD()
  return ChangeCharacterResultType.Success
end

function s_CSM_RoleManager_CharacterOperator:ChangeNextRole(bNext)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ChangeNextRole RoleManager is nil"))
    return
  end
  if self:IsSwitchCooldownActive() then
    return
  end
  local CharacterInfoFacadeSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local bResult, CharacterNum = CharacterInfoFacadeSystem:GetCharacterRoleNumber()
  for i = 1, CharacterNum do
    local desiredIndex = self.curRoleIndex
    if bNext then
      desiredIndex = desiredIndex + i
    else
      desiredIndex = desiredIndex - i
    end
    if CharacterNum < desiredIndex then
      desiredIndex = desiredIndex - CharacterNum
    elseif desiredIndex <= 0 then
      desiredIndex = CharacterNum + desiredIndex
    end
    local canSwitchIn = self:CanSwitchInCharacter(desiredIndex)
    if canSwitchIn and self.ParentSubModule.FunctionDispatcher:ChangeCharacter(desiredIndex) == ChangeCharacterResultType.Success then
      break
    end
  end
end

function s_CSM_RoleManager_CharacterOperator:OnCoreTickFast(DeltaTime)
  local rawDeltaTime = DeltaTime
  if self.GlobalTimeModule then
    DeltaTime = DeltaTime * self.GlobalTimeModule:QueryCurrentDilationValue()
  end
  self:MarkCharacterTransformDirty()
  self:_TickSwitchCD(rawDeltaTime)
  if self.AutoStandUpTimer ~= nil then
    self.AutoStandUpTimer:TickEvent(rawDeltaTime)
  end
end

function s_CSM_RoleManager_CharacterOperator:CanExecuteTeamChange()
  if _SP.NetWork:IsNetMode() then
    local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
    if CurrentWorldState == UE.EWorldState.EWS_UISystem or CurrentWorldState == UE.EWorldState.EWS_Dialogue then
      return true
    end
  else
    return true
  end
  return false
end

function s_CSM_RoleManager_CharacterOperator:ChangeCharacterTeam(tCharacterAttributeInfo)
  if not self:GetSubModule().bIsActive then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:ChangeCharacterTeam SubModule is not active")
    return
  end
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:tCharacterAttributeInfo RoleManager is nil"))
    return
  end
  local TArray = UE.TArray
  local SpawnAttributeArray = TArray(UE.FSP_AttributeInitDatas)
  local newCharacterInstIDMap = {}
  for _, CharacterInfo in ipairs(tCharacterAttributeInfo) do
    local PlayerAttributeData = self:GetNewCharacterData(CharacterInfo)
    SpawnAttributeArray:Add(PlayerAttributeData)
    newCharacterInstIDMap[CharacterInfo.InstID] = true
  end
  self:_RefreshCharacterAssembleSkinID()
  self.RoleManager:ChangeCharacterTeamFromLua(SpawnAttributeArray)
  self.currentCharacterInstIDMap = newCharacterInstIDMap
end

function s_CSM_RoleManager_CharacterOperator:GetNewCharacterData(CharacterData)
  local PlayerAttributeData = UE.FSP_AttributeInitDatas()
  PlayerAttributeData.InstID = CharacterData.InstID
  PlayerAttributeData.PawnID = CharacterData.PawnID
  PlayerAttributeData.CharacterID = CharacterData.CharacterID
  PlayerAttributeData.Level = CharacterData.Level
  local AllAttribute = UE.TArray(UE.FSP_AttributeInitData)
  for _, AttributeData in pairs(CharacterData.InitDatas) do
    local SPAttributeInitData = UE.FSP_AttributeInitData()
    SPAttributeInitData.AttributeType = AttributeData.AttributeType
    SPAttributeInitData.BaseValue = AttributeData.BaseValue
    SPAttributeInitData.BaseValue_Extra = AttributeData.BaseValue_Extra
    SPAttributeInitData.InitValue = AttributeData.InitValue
    SPAttributeInitData.ModValue_Add = AttributeData.ModValue_Add
    SPAttributeInitData.ModValue_Multi = AttributeData.ModValue_Multi
    AllAttribute:Add(SPAttributeInitData)
  end
  PlayerAttributeData.InitData = AllAttribute
  PlayerAttributeData.SkillGrowthAttributeDatas = BuildSkillGrowthAttributeDataArray(CharacterData.skillGrowthData)
  return PlayerAttributeData
end

function s_CSM_RoleManager_CharacterOperator:SetCharacterTransform(In_Transform)
  self.characterTransform = In_Transform
end

function s_CSM_RoleManager_CharacterOperator:RequestObserveGameEffectPreload(gameEffectID)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:RequestObserveGameEffectPreload RoleManager is nil"))
    return
  end
  if not gameEffectID or gameEffectID <= 0 then
    return
  end
  self.RoleManager:RequestObserveGameEffectPreload(gameEffectID)
end

function s_CSM_RoleManager_CharacterOperator:PlayCommonGameEffect(gameEffectID)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:PlayCommonGameEffect RoleManager is nil"))
    return
  end
  return self.RoleManager:PlayCommonGameEffect(gameEffectID)
end

function s_CSM_RoleManager_CharacterOperator:ExitFocus()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ExitFocus RoleManager is nil"))
    return
  end
  self.RoleManager:TryExitFocus()
end

function s_CSM_RoleManager_CharacterOperator:ExitActionState(bIsThrowOut)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ExitAction RoleManager is nil"))
    return
  end
  self.RoleManager:TryExitActionState(bIsThrowOut)
end

function s_CSM_RoleManager_CharacterOperator:RequestAbsorb(EnterDuration, AppearDuration)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ExitAction RoleManager is nil"))
    return
  end
  self.RoleManager:TryRequestAbsorb(EnterDuration, AppearDuration)
end

function s_CSM_RoleManager_CharacterOperator:OnEnterWorldState(fromState, toState)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:OnEnterWorldState RoleManager is nil"))
    return
  end
  if UE.EWorldState.EWS_Fight == toState.EWS then
    _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnEnterWorldState Fight")
    self:OnEnterBattle_CollectBattleInitData()
  end
  if toState.EWS == UE.EWorldState.EWS_Die then
    self.RoleManager:ReleaseAllCharacterAffix()
  end
  if UE.EWorldState.EWS_PostFight == toState.EWS then
    self:OnPostFight_ClearBattleSystemData()
  end
  if UE.EWorldState.EWS_Normal == toState.EWS then
    self:RealPlayHealEffect()
  end
end

function s_CSM_RoleManager_CharacterOperator:OnLeaveWorldState(fromState, toState)
end

function s_CSM_RoleManager_CharacterOperator:UpdateCachedCharacterTransform()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:UpdateCachedCharacterTransform RoleManager is nil"))
    return
  end
  self.CachedCharacterLocation.x, self.CachedCharacterLocation.y, self.CachedCharacterLocation.z = self.RoleManager:GetCharacterLocation_CPP()
  self.CachedCharacterRotation.pitch, self.CachedCharacterRotation.yaw, self.CachedCharacterRotation.roll = self.RoleManager:GetCharacterRotation_CPP()
  self.CachedCharacterDirection.x, self.CachedCharacterDirection.y, self.CachedCharacterDirection.z = self.RoleManager:GetCharacterDirection_CPP()
  self.bCharacterTransformValid = true
end

function s_CSM_RoleManager_CharacterOperator:MarkCharacterTransformDirty()
  self.bCharacterTransformValid = false
end

function s_CSM_RoleManager_CharacterOperator:GetCharacterTransform()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:GetCharacterTransform RoleManager is nil"))
    return
  end
  return self.RoleManager:Sq_GetCurrentCharacterTransform()
end

function s_CSM_RoleManager_CharacterOperator:UpdateElementInfo()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:UpdateElementInfo RoleManager is nil"))
    return
  end
  local battleAttributeModule = self:GetOtherSubModule("BattleAttribute")
  if not battleAttributeModule then
    _SP.Logger.LogError(string.format("s_CSM_RoleManager_CharacterOperator:UpdateElementInfo battleAttributeModule is nil"))
    return
  end
  local battleAttributeSystem = battleAttributeModule:GetSubModuleSystem("MainData")
  if not battleAttributeSystem then
    _SP.Logger.LogError(string.format("s_CSM_RoleManager_CharacterOperator:UpdateElementInfo battleAttributeSystem is nil"))
    return
  end
  if not battleAttributeSystem.GetPlayerOverrideAttributeList then
    _SP.Logger.LogError(string.format("s_CSM_RoleManager_CharacterOperator:UpdateElementInfo battleAttributeSystem.GetPlayerOverrideAttributeLis is nil"))
    return
  end
  local needUpdateAttribute = {}
  for instID, _ in pairs(self.currentCharacterInstIDMap) do
    needUpdateAttribute[#needUpdateAttribute + 1] = battleAttributeSystem:GetPlayerOverrideAttributeList(instID)
  end
  local elementInfo = battleAttributeSystem:GetElementAttributeData()
  local translatedElementInfo = self:TranslateElementInfo(elementInfo)
  self.RoleManager:UpdateElementInfo(translatedElementInfo)
end

function s_CSM_RoleManager_CharacterOperator:GetAffixIDsFromElementState(inst_id)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:GetAffixIDsFromElementState RoleManager is nil"))
    return
  end
  local luaArray = {}
  local ids = self.RoleManager:GetAffixIDsFromElementState()
  for i = 1, ids:Num() do
    luaArray[#luaArray + 1] = ids:Get(i)
  end
  return luaArray
end

function s_CSM_RoleManager_CharacterOperator:TranslateElementInfo(needUpdateElementInfo)
  local TArray = UE.TArray
  local elementAttributeInfo = UE.FSPElementAttributeInitInfo()
  local instIDList = TArray(UE.int64)
  local liquidList = TArray(UE.float)
  if needUpdateElementInfo and needUpdateElementInfo.CharacterTemporaryLiquid then
    for _, liquidInfo in ipairs(needUpdateElementInfo.CharacterTemporaryLiquid) do
      instIDList:Add(liquidInfo.chara_uid)
      liquidList:Add(liquidInfo.value)
    end
  end
  elementAttributeInfo.CharacterInstIDList = instIDList
  elementAttributeInfo.TemporaryLiquidList = liquidList
  return elementAttributeInfo
end

function s_CSM_RoleManager_CharacterOperator:GetCurrentCharacterInstIDMap()
  return self.currentCharacterInstIDMap
end

function s_CSM_RoleManager_CharacterOperator:ActivateExposeCameraAdditive()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ActivateExposeCameraAdditive RoleManager is nil"))
    return
  end
  return self.RoleManager:ActivateExposeCameraAdditive()
end

function s_CSM_RoleManager_CharacterOperator:DeactivateExposeCameraAdditive()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:DeactivateExposeCameraAdditive RoleManager is nil"))
    return
  end
  return self.RoleManager:DeactivateExposeCameraAdditive()
end

function s_CSM_RoleManager_CharacterOperator:PlayExposeGameEffect(InGEID)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:PlayExposeGameEffect RoleManager is nil"))
    return
  end
  return self.RoleManager:PlayExposeGameEffect(InGEID)
end

function s_CSM_RoleManager_CharacterOperator:StartExpose()
  self:ActivateExposeCameraAdditive()
end

function s_CSM_RoleManager_CharacterOperator:ExitExpose()
  self.RoleManager:DeactivateExposeCameraAdditive()
end

function s_CSM_RoleManager_CharacterOperator:IsGettingUpFromSavePoint()
  return self.RoleManager:IsGettingUpFromSavePoint()
end

function s_CSM_RoleManager_CharacterOperator:PlayerGetUpFromSavePoint(GEID)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:PlayerGetUpFromSavePoint RoleManager is nil"))
    return
  end
  _SP.Logger.LogFormat("s_CSM_RoleManager_CharacterOperator:PlayerGetUpFromSavePoint, GEID: %d", GEID)
  self.RoleManager:PlayerGetUpFromSavePoint(GEID)
end

function s_CSM_RoleManager_CharacterOperator:RequestAutoStandUp(SpawnTransform)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("[RoleManager][AutoStandUp] s_CSM_RoleManager_CharacterOperator:RequestAutoStandUp, RoleManager is nil")
    return false
  end
  if nil == SpawnTransform then
    _SP.Logger.LogWarn("[RoleManager][AutoStandUp] s_CSM_RoleManager_CharacterOperator:RequestAutoStandUp, SpawnTransform is nil")
    return false
  end
  self.RoleManager:TryRequestSitChair(SpawnTransform, true)
  _SP.Logger.LogWithGFrameNumber("[RoleManager][AutoStandUp] RequestAutoStandUp: TryRequestSitChair")
  return true
end

function s_CSM_RoleManager_CharacterOperator:TryExitSitChair()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("[RoleManager][AutoStandUp] s_CSM_RoleManager_CharacterOperator:TryExitSitChair, RoleManager is nil")
    return
  end
  self.RoleManager:TryExitSitChair()
  _SP.Logger.LogWithGFrameNumber("[RoleManager][AutoStandUp] s_CSM_RoleManager_CharacterOperator:TryExitSitChair: TryExitSitChair")
end

function s_CSM_RoleManager_CharacterOperator:TryPlayerAssassinate(AttackerAnchor)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:TryPlayerAssassinate RoleManager is nil")
    return false
  end
  return self.RoleManager:TryPlayerAssassinate(AttackerAnchor)
end

function s_CSM_RoleManager_CharacterOperator:RequestExtraPSMLoad(PSMName)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:RequestExtraPSMLoad RoleManager is nil")
    return nil
  end
  return self.RoleManager:RequestExtraPSMLoad(PSMName)
end

function s_CSM_RoleManager_CharacterOperator:RequestExtraPSMUnLoad(PSMName)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:RequestExtraPSMUnLoad RoleManager is nil")
    return
  end
  self.RoleManager:RequestExtraPSMUnLoad(PSMName)
end

function s_CSM_RoleManager_CharacterOperator:WasExtraPSMLoadCompleted(PSMName)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:WasExtraPSMLoadCompleted RoleManager is nil")
    return false
  end
  return self.RoleManager:WasExtraPSMLoadCompleted(PSMName)
end

function s_CSM_RoleManager_CharacterOperator:GetActivatedExtraPSMName()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:GetActivatedExtraPSMName RoleManager is nil")
    return nil
  end
  return self.RoleManager:GetActivatedExtraPSMName()
end

function s_CSM_RoleManager_CharacterOperator:RequestExtraPSMLoadForCharacter(CharacterID, PSMName)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:RequestExtraPSMLoadForCharacter RoleManager is nil")
    return nil
  end
  return self.RoleManager:RequestExtraPSMLoadForCharacter(CharacterID, PSMName)
end

function s_CSM_RoleManager_CharacterOperator:RequestExtraPSMUnLoadForCharacter(CharacterID, PSMName)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:RequestExtraPSMUnLoadForCharacter RoleManager is nil")
    return
  end
  self.RoleManager:RequestExtraPSMUnLoadForCharacter(CharacterID, PSMName)
end

function s_CSM_RoleManager_CharacterOperator:GetRoleOuterState()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:GetRoleOuterState RoleManager is nil")
    return nil
  end
  return self.RoleManager:GetRoleOuterState()
end

function s_CSM_RoleManager_CharacterOperator:GetFunctionState(InState)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:GetFunctionState RoleManager is nil")
    return false
  end
  return self.RoleManager:GetFunctionState(InState)
end

function s_CSM_RoleManager_CharacterOperator:IsRoleManagerReady()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:IsRoleManagerReady RoleManager is nil")
    return false
  end
  return self.RoleManager:IsRoleManagerReady()
end

function s_CSM_RoleManager_CharacterOperator:IsRoleManagerFsmActivate()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:IsRoleManagerFsmActivate RoleManager is nil")
    return false
  end
  return self.RoleManager:IsRoleManagerFsmActivate()
end

function s_CSM_RoleManager_CharacterOperator:TryTeamDie(InIsTeamDie)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:TryTeamDie RoleManager is nil")
    return false
  end
  return self.RoleManager:TryTeamDie(InIsTeamDie)
end

function s_CSM_RoleManager_CharacterOperator:TryPlayerEnterSneak()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:TryPlayerEnterSneak RoleManager is nil")
    return false
  end
  return self.RoleManager:TryPlayerEnterSneak()
end

function s_CSM_RoleManager_CharacterOperator:TryPlayerExitSneak()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:TryPlayerExitSneak RoleManager is nil")
    return false
  end
  return self.RoleManager:TryPlayerExitSneak()
end

function s_CSM_RoleManager_CharacterOperator:TrySwitchToProtagonist()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:TrySwitchToProtagonist RoleManager is nil")
    return false
  end
  local bPlaySwitchGE = true
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    bPlaySwitchGE = not PlayerDetailDataModule:IsActiveCharacterMain()
  end
  return self.RoleManager:TrySwitchToProtagonist(bPlaySwitchGE)
end

function s_CSM_RoleManager_CharacterOperator:TrySwitchOutProtagonist()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:TrySwitchOutProtagonist RoleManager is nil")
    return false
  end
  return self.RoleManager:TrySwitchOutProtagonist()
end

function s_CSM_RoleManager_CharacterOperator:EnterInteract()
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:EnterInteract")
  return self.RoleManager:TryEnterInteract()
end

function s_CSM_RoleManager_CharacterOperator:ExitInteract()
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:ExitInteract")
  return self.RoleManager:TryExitInteract()
end

function s_CSM_RoleManager_CharacterOperator:PreloadGameEffects(GEIDs)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:PreloadGameEffects RoleManager is nil"))
    return
  end
  local EffectIDArray = UE.TArray(0)
  for _, GEID in pairs(GEIDs) do
    EffectIDArray:Add(GEID)
  end
  local RequestedHandles = UE.TArray(0)
  RequestedHandles = self.RoleManager:PreloadGameEffects(EffectIDArray, UE.ESPGameEffectCallType.SPGECall_RoleManager_NPCExpose)
  return _SP.TypeConversion.toLuaTArray(RequestedHandles)
end

function s_CSM_RoleManager_CharacterOperator:UnloadGameEffects(PreloadHandles)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:UnloadGameEffects RoleManager is nil"))
    return
  end
  local PreloadHandleArray = UE.TArray(0)
  for i, handle in ipairs(PreloadHandles) do
    PreloadHandleArray:Add(handle)
  end
  self.RoleManager:UnloadGameEffects(PreloadHandleArray)
end

function s_CSM_RoleManager_CharacterOperator:PlayHealEffect()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:PlayHealEffect: RoleManager is nil")
    return
  end
  if self.HealEffectFlag then
    return
  end
  self.HealEffectFlag = true
  if nil == self.HealEffectHandle then
    local EffectIDArray = UE.TArray(0)
    EffectIDArray:Add(self.SubModuleConfig.HPIncreaseEffectID)
    self.HealEffectHandle = self.RoleManager:PreloadGameEffects(EffectIDArray, UE.ESPGameEffectCallType.SPGECall_Lua_HealEffect)
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal or _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Interactive then
    self:RealPlayHealEffect()
  end
end

function s_CSM_RoleManager_CharacterOperator:RealPlayHealEffect()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:RealPlayHealEffect RoleManager is nil")
    return
  end
  if not self.HealEffectFlag then
    return
  end
  self.HealEffectFlag = false
  self.RoleManager:PlayCommonGameEffect(self.SubModuleConfig.HPIncreaseEffectID)
end

function s_CSM_RoleManager_CharacterOperator:SetFootprintPuddleEffectEnable(bEnable)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:SetFootprintPuddleEffectEnable RoleManager is nil"))
    return
  end
  self.RoleManager:SetFootprintPuddleEffectEnable(bEnable)
end

function s_CSM_RoleManager_CharacterOperator:IsCharacterInNormalLocomotion()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:IsCharacterInNormalLocomotion RoleManager is nil"))
    return false
  end
  return self.RoleManager:Qm_IsCharacterInNormalLocomotion()
end

function s_CSM_RoleManager_CharacterOperator:InitTeamCharacterAttributes()
  local battleAttributeModule = self:GetOtherSubModule("BattleAttribute")
  if not battleAttributeModule then
    _SP.Logger.LogError(string.format("s_CSM_RoleManager_CharacterOperator:OnEnterWorldState battleAttributeModule is nil"))
    return
  end
  local battleAttributeSystem = battleAttributeModule:GetSubModuleSystem("MainData")
  if not battleAttributeSystem then
    _SP.Logger.LogError(string.format("s_CSM_RoleManager_CharacterOperator:OnEnterWorldState battleAttributeSystem is nil"))
    return
  end
  if not battleAttributeSystem.GetPlayerOverrideAttributeList then
    _SP.Logger.LogError(string.format("s_CSM_RoleManager_CharacterOperator:OnEnterWorldState battleAttributeSystem.GetPlayerOverrideAttributeLis is nil"))
    return
  end
  local needUpdateAttribute = {}
  for instID, _ in pairs(self.currentCharacterInstIDMap) do
    needUpdateAttribute[#needUpdateAttribute + 1] = battleAttributeSystem:GetPlayerOverrideAttributeList(instID)
  end
  local elementInfo = battleAttributeSystem:GetElementAttributeData()
  local translatedElementInfo = self:TranslateElementInfo(elementInfo)
  local TArray = UE.TArray
  local SpawnAttributeArray = TArray(UE.FSP_AttributeInitDatas)
  for _, CharacterData in ipairs(needUpdateAttribute) do
    local PlayerAttributeData = self:GetNewCharacterData(CharacterData)
    SpawnAttributeArray:Add(PlayerAttributeData)
  end
  self.RoleManager:UpdateTeamAttribute(SpawnAttributeArray, translatedElementInfo)
end

function s_CSM_RoleManager_CharacterOperator:UpdateCharacterAttributes(inst_id, attribute_data_map, attribute_source)
  _SP.Logger.LogWithGFrameNumber("s_CSM_RoleManager_CharacterOperator:UpdateCharacterAttributes: inst_id: %s, attribute_source: %s", tostring(inst_id), tostring(attribute_source))
  local override_attribute_data_array = UE.TArray(UE.FSP_AttributeOverrideData)
  for _, attribute_data in pairs(attribute_data_map) do
    local override_attribute_data = UE.FSP_AttributeOverrideData()
    override_attribute_data.AttributeType = attribute_data.Attr_Enum
    override_attribute_data.InitValue = attribute_data.BaseValue_NoRatio
    override_attribute_data.DefaultMod_Additive = attribute_data.ExtraValue_Add_NoRatio
    override_attribute_data.DefaultMod_Multi = attribute_data.ExtraValue_Multi_NoRatio
    override_attribute_data_array:Add(override_attribute_data)
  end
  local override_attribute_set = UE.FSP_AttributeOverrideDataSet()
  override_attribute_set.AttributeOverrideDataList = override_attribute_data_array
  local character_attribute_data = UE.FSP_PlayerAttributeOverrideData()
  character_attribute_data.InstID = inst_id
  character_attribute_data.AttributeOverrideDataSet = override_attribute_set
  local attribute_override_array = UE.TArray(UE.FSP_PlayerAttributeOverrideData)
  attribute_override_array:Add(character_attribute_data)
  self.RoleManager:UpdateTeamAttribute_Override(attribute_override_array, attribute_source or "Unknown")
end

function s_CSM_RoleManager_CharacterOperator:UpdateTrainingAttributes(inst_id)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:UpdateTrainingAttributes RoleManager is nil")
    return false
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:UpdateTrainingAttributes PlayerDetailDataModule is nil")
    return false
  end
  if not PlayerDetailDataModule:IsCharacterInCurrentTeam(inst_id) then
    return false
  end
  local level = PlayerDetailDataModule:GetCharacterLevel(inst_id)
  local skill_data_list = PlayerDetailDataModule:GetCharacterSkillDataForBattle(inst_id)
  if nil == skill_data_list then
    _SP.Logger.LogError(string.format("s_CSM_RoleManager_CharacterOperator:UpdateTrainingAttributes skill data is nil, inst_id: %s", tostring(inst_id)))
    return false
  end
  local training_attribute_data = UE.FSP_PlayerTrainingAttributeData()
  training_attribute_data.InstID = inst_id
  training_attribute_data.Level = level
  training_attribute_data.SkillGrowthAttributeDatas = BuildSkillGrowthAttributeDataArray(skill_data_list)
  training_attribute_data.bReplaceSkillGrowthAttributeDatas = true
  local training_attribute_data_array = UE.TArray(UE.FSP_PlayerTrainingAttributeData)
  training_attribute_data_array:Add(training_attribute_data)
  self.RoleManager:UpdateTrainingAttributes(training_attribute_data_array)
  return true
end

function s_CSM_RoleManager_CharacterOperator:InitCharacterAffix()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : PlayerDetailDataModule is nil")
    return
  end
  local TeamData = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not TeamData then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : TeamDataSystem is nil")
    return
  end
  local AffixSubModule = self:GetOtherSubModule("Affix")
  if not AffixSubModule then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:InitCharacterAffix AffixSubModule is nil, won't load any affixes."))
    return
  end
  local UEAffixInitDataArray = UE.TArray(UE.FSPAffixInitData())
  local UEAffixInitData = UE.FSPAffixInitData()
  local InstIDList_TArray = self.RoleManager:Qm_GetCurrentTeamCharacterInstIDs()
  local CurrentTeamCharacterInstIDs = {}
  for i = 1, InstIDList_TArray:Num() do
    local instID = InstIDList_TArray:Get(i)
    if 0 ~= instID then
      CurrentTeamCharacterInstIDs[#CurrentTeamCharacterInstIDs + 1] = instID
    end
  end
  local CharacterAffixIDs = AffixSubModule:CollectAffixByCharacterInstID(CurrentTeamCharacterInstIDs)
  for characterID, Affixes in pairs(CharacterAffixIDs) do
    if 0 == characterID then
      CharacterAffixIDs[characterID] = nil
    end
  end
  for instID, AffixIDs in pairs(CharacterAffixIDs) do
    local UEAffixIDArray = UE.TArray(0)
    for _, affixID in ipairs(AffixIDs) do
      UEAffixIDArray:Add(affixID)
    end
    UEAffixInitData.InstID = instID
    UEAffixInitData.AffixIDs = UEAffixIDArray
    UEAffixInitDataArray:Add(UEAffixInitData)
  end
  self.RoleManager:InitCharacterAffix(UEAffixInitDataArray)
end

function s_CSM_RoleManager_CharacterOperator:TeleportCurrentCharacter(TargetTransform, bIsFeetBase, CameraResetMode)
  if nil == CameraResetMode then
    CameraResetMode = UE.ECameraResetMode.ResetAndClearBlend
  end
  self.RoleManager:TeleportCurrentCharacter(TargetTransform, bIsFeetBase, CameraResetMode, false)
  self:MarkCharacterTransformDirty()
end

function s_CSM_RoleManager_CharacterOperator:ForceChangeCharacter(index, bSilenceSwitch)
  if nil == bSilenceSwitch then
    bSilenceSwitch = true
  end
  if self.RoleManager then
    _SP.Logger.LogFormat("s_CSM_RoleManager_CharacterOperator:ForceChangeCharacter index = %d, bSilenceSwitch = %s", index, tostring(bSilenceSwitch))
    self.RoleManager:ForceSwitchCharacter(index - 1, bSilenceSwitch)
  end
end

function s_CSM_RoleManager_CharacterOperator:DisableAllInputAction(bDisable)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:DisableAllInputAction RoleManager is nil"))
    return
  end
  self.RoleManager:DisableAllInputAction(bDisable)
end

function s_CSM_RoleManager_CharacterOperator:DisableAllInputActionExceptMove(bDisable)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:DisableAllInputActionExceptMove RoleManager is nil"))
    return
  end
  self.RoleManager:DisableAllInputActionExceptMove(bDisable)
end

function s_CSM_RoleManager_CharacterOperator:ShowHideCurrentCharacter(bShow)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ShowHideCurrentCharacter RoleManager is nil"))
    return
  end
  self.RoleManager:SetCurrentCharacterHideInGame(not bShow)
end

function s_CSM_RoleManager_CharacterOperator:ShowHideFirstMonster(bShow)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ShowHideFirstMonster RoleManager is nil"))
    return
  end
  self.RoleManager:ShowHideFirstMonster(bShow)
end

function s_CSM_RoleManager_CharacterOperator:GetCurrentCharacterEnterExitBattleConfig(field_name)
  local npcEnterBattle = self:GetOtherSubModule("NPCEnterBattle")
  local configReader = npcEnterBattle and npcEnterBattle:GetSubModuleSystem("ConfigReader")
  if configReader and configReader.GetCurrentCharacterEEBConfig then
    local currentConfig = configReader:GetCurrentCharacterEEBConfig()
    if currentConfig then
      return currentConfig[field_name]
    end
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:GetCurrentCharacterEnterExitBattleConfig: PlayerDetailDataModule not found !")
    return
  end
  local character_data = PlayerDetailDataModule:GetCharacterData(self:GetCurRoleID())
  if nil == character_data then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:GetCurrentCharacterEnterExitBattleConfig: Character data not found by character id = %s !", tostring(self:GetCurRoleID()))
    return
  end
  local configID = character_data.character_id
  local pawnSkinID = PlayerDetailDataModule:GetCharacterPawnSkinID(character_data.skin_id)
  if nil ~= pawnSkinID and pawnSkinID ~= PlayerDetailDataModule.SubModuleConfig.SP_CHARACTER_DEFAULT_SKIN_ID then
    configID = pawnSkinID
  end
  return self:GetEnterExitBattleConfig(configID, field_name)
end

function s_CSM_RoleManager_CharacterOperator:OnActiveCharacterChange(bSwitchTeam)
  self:RefreshEnterExitBattleEffect()
end

function s_CSM_RoleManager_CharacterOperator:RefreshEnterExitBattleEffect()
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PDDModule then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : PlayerDetailDataModule is nil")
    return
  end
  local TeamData = PDDModule:GetSubModuleSystem("TeamData")
  if not TeamData then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : TeamDataSystem is nil")
    return
  end
  local currentCharacterInstIDs = TeamData:GetCurrentTeamCharacterIDs()
  if not currentCharacterInstIDs then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator : currentCharacterInstIDs is nil")
    return
  end
  local currentCharacterInstIDMap = {}
  for _, instID in pairs(currentCharacterInstIDs) do
    if 0 ~= instID then
      currentCharacterInstIDMap[instID] = true
    end
  end
  for _, instID in pairs(currentCharacterInstIDs) do
    if 0 ~= instID then
      self:PreloadEnterExitBattleEffect(instID)
    end
  end
  self:UnloadInvalidEnterExitBattleEffect(currentCharacterInstIDs)
end

function s_CSM_RoleManager_CharacterOperator:PreloadEnterExitBattleEffect(inst_id)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:PreloadEnterExitBattleEffect RoleManager is nil"))
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:PreloadEnterExitBattleEffect: PlayerDetailDataModule is nil")
    return
  end
  local character_data = PlayerDetailDataModule:GetCharacterData(inst_id)
  if nil == character_data then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:PreloadEnterExitBattleEffect: Character data not found by inst id = %s", tostring(inst_id))
    return
  end
  local preLoadID = character_data.character_id
  local pawnSkinID = PlayerDetailDataModule:GetCharacterPawnSkinID(character_data.skin_id)
  if pawnSkinID ~= PlayerDetailDataModule.SubModuleConfig.SP_CHARACTER_DEFAULT_SKIN_ID then
    preLoadID = pawnSkinID
  end
  local NPCEBModule = self:GetOtherSubModule("NPCEnterBattle")
  if NPCEBModule then
    local configReader = NPCEBModule:GetSubModuleSystem("ConfigReader")
    if configReader and configReader.GetCharacterEEBConfigID then
      preLoadID = configReader:GetCharacterEEBConfigID(preLoadID)
    end
    local UE_GESet = NPCEBModule:GetCharacterEnterExitBattleGEs(preLoadID)
    self.RoleManager:RequestPreloadEnterExitBattleGE(preLoadID, UE_GESet)
    return true
  end
  return false
end

function s_CSM_RoleManager_CharacterOperator:UnloadInvalidEnterExitBattleEffect(currentCharacterInstIDs)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:UnloadInvalidEnterExitBattleEffect RoleManager is nil"))
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:UnloadInvalidEnterExitBattleEffect: PlayerDetailDataModule is nil")
    return
  end
  local characterIDOrSkinIDArray = UE.TArray(UE.int32)
  for _, instID in pairs(currentCharacterInstIDs) do
    if 0 ~= instID then
      local character_data = PlayerDetailDataModule:GetCharacterData(instID)
      if nil == character_data then
        _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:UnloadInvalidEnterExitBattleEffect: Character data not found by inst id = %s", tostring(instID))
      else
        local resCharacterIDOrSkinID = character_data.character_id
        local pawnSkinID = PlayerDetailDataModule:GetCharacterPawnSkinID(character_data.skin_id)
        if pawnSkinID ~= PlayerDetailDataModule.SubModuleConfig.SP_CHARACTER_DEFAULT_SKIN_ID then
          resCharacterIDOrSkinID = pawnSkinID
        end
        local NPCEBModule = self:GetOtherSubModule("NPCEnterBattle")
        local configReader = NPCEBModule and NPCEBModule:GetSubModuleSystem("ConfigReader")
        if configReader and configReader.GetCharacterEEBConfigID then
          resCharacterIDOrSkinID = configReader:GetCharacterEEBConfigID(resCharacterIDOrSkinID)
        end
        characterIDOrSkinIDArray:Add(resCharacterIDOrSkinID)
      end
    end
  end
  self.RoleManager:RequestUnloadInvalidEnterExitBattleGE(characterIDOrSkinIDArray)
end

function s_CSM_RoleManager_CharacterOperator:GetEnterExitBattleConfig(character_id, field_name)
  local npcEnterBattle = self:GetOtherSubModule("NPCEnterBattle")
  local configReader = npcEnterBattle and npcEnterBattle:GetSubModuleSystem("ConfigReader")
  if configReader and configReader.GetCharacterEEBConfigByFieldName then
    local configValue = configReader:GetCharacterEEBConfigByFieldName(character_id, field_name)
    if nil ~= configValue then
      return configValue
    end
  end
  if nil == self.EnterExitBattleTable then
    self.EnterExitBattleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterEnterExitBattleTable)
  end
  if nil == self.EnterExitBattleTable then
    _SP.Logger.LogCfgError("C_CharacterEnterExitBattleTable", nil, nil, "s_CSM_RoleManager_CharacterOperator:GetEnterExitBattleConfig EnterExitBattleTable is nil")
    return
  end
  local rowConfig = self.EnterExitBattleTable[character_id]
  if nil == rowConfig then
    return
  end
  return rowConfig[field_name]
end

function s_CSM_RoleManager_CharacterOperator:SetCharacterInFightOverrideFlag(isInFight, bShouldChangeWeaponAppearance, bPlayEquipOnPSEffect, bPlayLastWeaponUnEquipPSEffect, bOverridePawnMat)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:SetCurrentCharacterToBattleState RoleManager is nil"))
    return
  end
  self.RoleManager:SetCharacterInFightOverrideFlag(isInFight, bShouldChangeWeaponAppearance, bPlayEquipOnPSEffect, bPlayLastWeaponUnEquipPSEffect, bOverridePawnMat)
end

function s_CSM_RoleManager_CharacterOperator:ResetCharacterInFightOverrideFlag()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ResetCharacterInFightOverrideFlag RoleManager is nil"))
    return
  end
  self.RoleManager:ResetCharacterInFightOverrideFlag()
end

function s_CSM_RoleManager_CharacterOperator:RequestCapture(InCaptureTargetID, InEnterDuration, InAppearDuration)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:RequestCapture RoleManager is nil"))
    return
  end
  self.RoleManager:TryRequestCapture(InCaptureTargetID, InEnterDuration, InAppearDuration)
end

function s_CSM_RoleManager_CharacterOperator:RequestCaptureFocus(InCaptureTargetID, InEnterDuration, InAppearDuration, InFocusPoint)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:RequestCaptureFocus RoleManager is nil"))
    return
  end
  self.RoleManager:TryRequestCaptureFocus(InCaptureTargetID, InEnterDuration, InAppearDuration, InFocusPoint)
end

function s_CSM_RoleManager_CharacterOperator:ExitCaptureFocus()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ExitCaptureFocus RoleManager is nil"))
    return
  end
  self.RoleManager:TryExitCaptureFocus()
end

function s_CSM_RoleManager_CharacterOperator:RequestLantern(In_Name, FXEnterDuration, FXAppearDuration, MeshEnterDuration)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:RequestLantern RoleManager is nil"))
    return false
  end
  return self.RoleManager:TryRequestLantern(In_Name, FXEnterDuration, FXAppearDuration, MeshEnterDuration) == true
end

function s_CSM_RoleManager_CharacterOperator:ExitLantern(In_Name, bLanternForceExit, FXExitDuration, FXDissolveTime, MeshExitDuration)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:ExitLantern RoleManager is nil"))
    return
  end
  self.RoleManager:TryExitLantern(In_Name, bLanternForceExit, FXExitDuration, FXDissolveTime, MeshExitDuration)
end

function s_CSM_RoleManager_CharacterOperator:RequestFocus()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:RequestFocus RoleManager is nil"))
    return
  end
  return self.RoleManager:TryRequestFocus()
end

function s_CSM_RoleManager_CharacterOperator:PlayNPCBeExposedGameEffect(GameEffectID, NPCInstanceID)
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:PlayNPCBeExposedGameEffect RoleManager is nil"))
    return
  end
  if not NPCInstanceID or NPCInstanceID <= 0 then
    return
  end
  if not GameEffectID or GameEffectID <= 0 then
    return
  end
  self.RoleManager:PlayNPCBeExposedGameEffect(GameEffectID, NPCInstanceID)
end

function s_CSM_RoleManager_CharacterOperator:StopNPCBeExposedGameEffect()
  if self.RoleManager == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_RoleManager_CharacterOperator:StopNPCBeExposedGameEffect RoleManager is nil"))
    return
  end
  self.RoleManager:StopNPCBeExposedGameEffect()
end

function s_CSM_RoleManager_CharacterOperator:GetCameraLocationRotation()
  return self.RoleManager:GetCameraLocationRotation_CPP()
end

function s_CSM_RoleManager_CharacterOperator:GetCharacterLocation()
  if not self.bCharacterTransformValid then
    self:UpdateCachedCharacterTransform()
  end
  return self.CachedCharacterLocation.x, self.CachedCharacterLocation.y, self.CachedCharacterLocation.z
end

function s_CSM_RoleManager_CharacterOperator:GetCharacterRotation()
  if not self.bCharacterTransformValid then
    self:UpdateCachedCharacterTransform()
  end
  return self.CachedCharacterRotation.pitch, self.CachedCharacterRotation.yaw, self.CachedCharacterRotation.roll
end

function s_CSM_RoleManager_CharacterOperator:GetCharacterDirection()
  if not self.bCharacterTransformValid then
    self:UpdateCachedCharacterTransform()
  end
  return self.CachedCharacterDirection.x, self.CachedCharacterDirection.y, self.CachedCharacterDirection.z
end

function s_CSM_RoleManager_CharacterOperator:GetCurrentCharacterLocation()
  return self.RoleManager:GetCurrentCharacterLocation_CPP()
end

function s_CSM_RoleManager_CharacterOperator:GetCurrentCharacterFeetLocation()
  return self.RoleManager:GetCurrentCharacterFeetLocation_CPP()
end

function s_CSM_RoleManager_CharacterOperator:GetCurrentCharacterID()
  return self.RoleManager:Ca_GetCurrentCharacterID()
end

function s_CSM_RoleManager_CharacterOperator:NotifyStartAssembleCharactersFromLua(teleportTransform, desiredSlotIndex, bSilenceSwitch)
  local silenceVal = nil == bSilenceSwitch and true or bSilenceSwitch
  _SP.Logger.LogFormat("s_CSM_RoleManager_CharacterOperator:NotifyStartAssembleCharactersFromLua called. Current WorldState: %s, HasTeleport: %s, DesiredSlotIndex: %s, bSilenceSwitch: %s", tostring(_SP.WorldStateSystem:GetCurrentWorldState()), tostring(nil ~= teleportTransform), tostring(desiredSlotIndex), tostring(silenceVal))
  self:_RefreshCharacterAssembleSkinID()
  self.RoleManager:NotifyStartAssembleCharactersFromLua(teleportTransform or UE.FTransform.Identity, desiredSlotIndex or -1, silenceVal)
end

function s_CSM_RoleManager_CharacterOperator:ForceStartAssembleCharactersFromLua(teleportTransform, desiredSlotIndex, bSilenceSwitch)
  local silenceVal = nil == bSilenceSwitch and true or bSilenceSwitch
  _SP.Logger.LogFormat("s_CSM_RoleManager_CharacterOperator:ForceStartAssembleCharactersFromLua called. HasTeleport: %s, DesiredSlotIndex: %s, bSilenceSwitch: %s", tostring(nil ~= teleportTransform), tostring(desiredSlotIndex), tostring(silenceVal))
  if nil == self.RoleManager then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:ForceStartAssembleCharactersFromLua RoleManager is nil")
    return
  end
  self:_RefreshCharacterAssembleSkinID()
  self.RoleManager:NotifyStartAssembleCharactersFromLua(teleportTransform or UE.FTransform.Identity, desiredSlotIndex or -1, silenceVal)
end

function s_CSM_RoleManager_CharacterOperator:CallRegisteredPlayerBuffEffectList(buff_effect_id_list)
  local BuffEffectIDs = UE.TArray(0)
  for _, buff_effect_id in ipairs(buff_effect_id_list) do
    BuffEffectIDs:Add(buff_effect_id)
  end
  local FSP_PlayerBuffEffectInitData = UE.FSP_PlayerBuffEffectInitData()
  FSP_PlayerBuffEffectInitData.BuffEffectIDs = BuffEffectIDs
  self.RoleManager:CallRegisteredPlayerBuffEffectList(FSP_PlayerBuffEffectInitData)
end

function s_CSM_RoleManager_CharacterOperator:CallUnRegisteredPlayerBuffEffectList(buff_effect_id_list)
  local BuffEffectIDs = UE.TArray(0)
  for _, buff_effect_id in ipairs(buff_effect_id_list) do
    BuffEffectIDs:Add(buff_effect_id)
  end
  local FSP_PlayerBuffEffectInitData = UE.FSP_PlayerBuffEffectInitData()
  FSP_PlayerBuffEffectInitData.BuffEffectIDs = BuffEffectIDs
  self.RoleManager:CallUnRegisteredPlayerBuffEffectList(FSP_PlayerBuffEffectInitData)
end

function s_CSM_RoleManager_CharacterOperator:GetSocketLocationAndOffset()
  return self.RoleManager:GetSocketLocationAndOffset_CPP()
end

function s_CSM_RoleManager_CharacterOperator:DisableCharacterSpecialAction(Enable)
  if self.RoleManager ~= nil then
    self.RoleManager:DisableCharacterSpecialAction(Enable)
  end
end

function s_CSM_RoleManager_CharacterOperator:_RefreshCharacterAssembleSkinID()
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:_RefreshCharacterAssembleSkinID: RoleManager is nil")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:_RefreshCharacterAssembleSkinID: PlayerDetailData module not found !")
    return
  end
  local inst_id_list = PlayerDetailDataModule:GetCurrentTeamCharacterInstIDsConst()
  if nil == inst_id_list then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:_RefreshCharacterAssembleSkinID: Current team character inst id list not found !")
    return
  end
  for _, inst_id in pairs(inst_id_list) do
    local character_data = PlayerDetailDataModule:GetCharacterData(inst_id)
    if nil ~= character_data then
      self.RoleManager:SetAssembleSkinID(character_data.pawn_id, PlayerDetailDataModule:GetCharacterPawnSkinID(character_data.skin_id))
    else
      _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator:_RefreshCharacterAssembleSkinID: Character data not found by inst_id = %s", tostring(inst_id))
    end
  end
  self:RefreshEnterExitBattleEffect()
end

function s_CSM_RoleManager_CharacterOperator:SetCharacterAssembleSkinID(PawnID, SkinID)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:SetCharacterAssembleSkinID: RoleManager is nil")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RoleManager_CharacterOperator:SetCharacterAssembleSkinID: PawnID=%s, SkinID=%s", tostring(PawnID), tostring(SkinID))
  self.RoleManager:SetAssembleSkinID(PawnID, SkinID)
end

function s_CSM_RoleManager_CharacterOperator:ApplyCharacterSkin(PawnID, SkinIdx)
  local ret = false
  if self.RoleManager ~= nil then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RoleManager_CharacterOperator:ApplyCharacterSkin: PawnID=%s, SkinID=%s", tostring(PawnID), tostring(SkinIdx))
    ret = self.RoleManager:ApplyHeroSkin(PawnID, SkinIdx)
  else
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:ApplyCharacterSkin: RoleManager is nil")
  end
  return ret
end

function s_CSM_RoleManager_CharacterOperator:GetCharacterDefaultSkin(PawnID)
  local ret = -1
  if self.RoleManager ~= nil then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RoleManager_CharacterOperator:GetCharacterDefaultSkin: PawnID=%s", tostring(PawnID))
    ret = self.RoleManager:GetHeroDefaultSkinID(PawnID)
  else
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:GetCharacterDefaultSkin: RoleManager is nil")
  end
  return ret
end

function s_CSM_RoleManager_CharacterOperator:ApplyCharacterSkinWithHandle(PawnID, SkinID)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:ApplyCharacterSkinWithHandle: RoleManager is nil")
    return nil
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RoleManager_CharacterOperator:ApplyCharacterSkinWithHandle: PawnID=%s, SkinID=%s", tostring(PawnID), tostring(SkinID))
  return self.RoleManager:ApplyCharacterSkinWithHandle(PawnID, SkinID)
end

function s_CSM_RoleManager_CharacterOperator:ResetCharacterSkin(PawnID)
  local ret = false
  if self.RoleManager ~= nil then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RoleManager_CharacterOperator:ResetCharacterSkin: PawnID=%s", tostring(PawnID))
    ret = self.RoleManager:ResetToDefaultSkin(PawnID)
  else
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:ResetCharacterSkin: RoleManager is nil")
  end
  return ret
end

function s_CSM_RoleManager_CharacterOperator:ResetToDefaultSkinWithHandle(PawnID)
  if self.RoleManager == nil then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:ResetToDefaultSkinWithHandle: RoleManager is nil")
    return nil
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RoleManager_CharacterOperator:ResetToDefaultSkinWithHandle: PawnID=%s", tostring(PawnID))
  return self.RoleManager:ResetToDefaultSkinWithHandle(PawnID)
end

function s_CSM_RoleManager_CharacterOperator:SetActiveSkinIndex(PawnID, SkinIdx)
  if self.RoleManager ~= nil and nil ~= self.RoleManager.SetAssembleSkinIndex then
    self.RoleManager:SetAssembleSkinIndex(PawnID, SkinIdx)
  end
end

function s_CSM_RoleManager_CharacterOperator:TestGemData(FSP_OutsideBattleData)
  self.RoleManager:InitPlayerOutsideBattleData(FSP_OutsideBattleData)
end

function s_CSM_RoleManager_CharacterOperator:SetSpecialMoveEnable(SpecialMoveType, bEnable, Source)
  _SP.Logger.LogWithGFrameNumber("s_CSM_RoleManager_CharacterOperator:SetSpecialMoveEnable SpecialMoveType : %d, bEnable : %s, Source : %s", SpecialMoveType, bEnable, Source)
  if bEnable then
    local disableSourceList = self.SpecialMoveDisableMap[SpecialMoveType]
    if disableSourceList then
      disableSourceList[Source] = nil
      if _SP.SPUtil.CountTableNum(disableSourceList) > 0 then
        return
      end
    end
  else
    if not self.SpecialMoveDisableMap[SpecialMoveType] then
      self.SpecialMoveDisableMap[SpecialMoveType] = {}
    end
    local disableSourceList = self.SpecialMoveDisableMap[SpecialMoveType]
    disableSourceList[Source] = true
  end
  self.RoleManager:SetSpecialMoveEnable(SpecialMoveType, bEnable)
end

function s_CSM_RoleManager_CharacterOperator:CheckCurrentGemDataMode()
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.WantedPoster then
    return false
  end
  local WantedPosterGameplay = self:GetOtherSubModule("WantedPosterGameplay")
  if not WantedPosterGameplay then
    return false
  end
  if WantedPosterGameplay:GetWantedMode() ~= _SP.DataManager.DataEnumTypeConfig.WantedModeType.HilbertHotel then
    return false
  end
  return true
end

function s_CSM_RoleManager_CharacterOperator:GetCharacterGemData(inst_id)
  local FSP_OutsideBattleData = UE.FSP_OutsideBattleData()
  FSP_OutsideBattleData.InstID = inst_id
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PDDModule then
    return nil
  end
  local character_data = PDDModule:GetCharacterData(inst_id)
  if nil == character_data then
    return nil
  end
  local WPGemSystem = self:GetOtherSubModule("WantedPosterGemSystem")
  if not WPGemSystem then
    return FSP_OutsideBattleData
  end
  local levelParamData = WPGemSystem:GetCurCharacterGemParams(inst_id)
  if _SP.SPUtil.CountTableNum(levelParamData) <= 0 then
    return FSP_OutsideBattleData
  end
  for ID, GemParamList in pairs(levelParamData) do
    for _, gemData in pairs(GemParamList) do
      for _, gemParam in pairs(gemData) do
        local FSP_GemLevelParam = UE.FSP_GemLevelParam()
        FSP_GemLevelParam.ID = ID
        FSP_GemLevelParam.GemID = gemParam.GemID or 0
        FSP_GemLevelParam.Index = gemParam.Index or 0
        FSP_GemLevelParam.GemLevel = gemParam.GemLevel or 0
        if gemParam.ParamList and type(gemParam.ParamList) == "table" then
          for _, paramValue in ipairs(gemParam.ParamList) do
            local num = tonumber(paramValue)
            if num then
              FSP_GemLevelParam.ParamList:Add(num)
            end
          end
        end
        FSP_OutsideBattleData.GemLevelParamList:Add(FSP_GemLevelParam)
      end
    end
  end
  return FSP_OutsideBattleData
end

function s_CSM_RoleManager_CharacterOperator:GetTeamGemData()
  if not self:CheckCurrentGemDataMode() then
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    local team_inst_id_list = PlayerDetailDataModule:GetCurrentTeamInstIDList()
    if nil ~= team_inst_id_list then
      for _, inst_id in pairs(team_inst_id_list) do
        if 0 ~= inst_id then
          local FSP_OutsideBattleData = self:GetCharacterGemData(inst_id)
          if nil ~= FSP_OutsideBattleData then
            self.RoleManager:InitPlayerOutsideBattleData(FSP_OutsideBattleData)
          end
        end
      end
    end
  end
end

return s_CSM_RoleManager_CharacterOperator
