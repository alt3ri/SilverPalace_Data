local MusicDefine = require("Global/GlobalSystem/MusicManager/MusicDefine")
local s_CSM_BF_BattleFieldSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local entity_BattleField_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleField")
local entity_BattleField_AshleyBossWar_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleField_AshleBossWar")
local entity_BattleField_AshleyBossWarFinal_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleField_AshleyBossWarFinal")
local entity_BattleField_MementoMoriBossWar_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleField_MementoMoriBossWar")
local entity_BattleStateListener_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleStateListener")
local entity_AshleyBattleStateListener_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_AshleyBattleStateListener")
local entity_AshleyFinalBattleStateListener_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_AshleyFinalBattleStateListener")
local entity_MementoMoriBattleStateListener_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_MementoMoriBattleStateListener")
local entity_BattleStateProcess_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleStateProcess")
local entity_ActionCombatStage_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ActionCombatStage")
local entity_CoverShootingStage_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_CoverShootingStage")
local entity_CoverShootingStage2_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_CoverShootingStage2")
local entity_ScenarioToActionCombatStage_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ScenarioToActionCombatStage")
local entity_ScenarioToCoverShootingStage_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ScenarioToCoverShootingStage")
local entity_BishopStatueStage2_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_BishopStatueStage2")
local entity_ScenarioInActionCombatStage_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/GameplayStage/entity_ScenarioInActionCombatStage")
local BattleFieldSystemConfig = require("Module/CommonSubModule/SubModule_BattleField/SMC_Common_BattleField")
local BattleFieldResult = {
  Fighting = 1,
  Success = 2,
  Failure = 3
}

function s_CSM_BF_BattleFieldSystem:OnConstruct(StateWaitingList)
  self.UEBattleFieldSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  self.UEBattleSceneStateManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleSceneStateManager.StaticClass())
  self.BattleFieldConfigMap = {}
  self.GameplayStageBattleFieldMap = {}
  self.StageClasses = {
    ActionCombat = entity_ActionCombatStage_Class,
    CoverShooting = entity_CoverShootingStage_Class,
    CoverShooting2 = entity_CoverShootingStage2_Class,
    ScenarioToActionCombat = entity_ScenarioToActionCombatStage_Class,
    ScenarioToCoverShooting = entity_ScenarioToCoverShootingStage_Class,
    BishopStatueStage2 = entity_BishopStatueStage2_Class,
    ScenarioInActionCombat = entity_ScenarioInActionCombatStage_Class
  }
  if self.UEBattleFieldSystem ~= nil then
    local battlefieldsystem_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldSystemTable)
    local BattleFinishConditionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFinishConditionTable)
    if nil ~= battlefieldsystem_table then
      for k, v in pairs(battlefieldsystem_table) do
        self.BattleFieldConfigMap[k] = v
        if nil == v.BattleType or 0 == v.BattleType then
          self.UEBattleFieldSystem:AddStageConfigData(v.ID, v.DataAssetPath)
          self.GameplayStageBattleFieldMap[v.ID] = true
        else
          local AffixIDList = UE.TArray(0)
          if nil ~= v.AffixIDList then
            for i = 1, #v.AffixIDList do
              AffixIDList:Add(v.AffixIDList[i])
            end
          end
          local BattleFinishCondition = UE.FSPBattleFinishCondition()
          if nil ~= BattleFinishConditionTable then
            local condition = BattleFinishConditionTable[v.FinishConditionID]
            if nil ~= condition then
              BattleFinishCondition.HP_Percent = condition.HP
            end
          end
          self.UEBattleFieldSystem:AddConfigData(v.ID, v.BattleType, v.BattleSubType, v.BattleMode, v.AITemplate, v.AITemplateParamID, v.DataAssetPath, v.WaveRule, v.SpawnDeviceGroupKey, v.GroupAI, v.SpecialID, AffixIDList, v.AttributeScaleID, v.MonsterLevelID, v.DistrictLevelEnabled, BattleFinishCondition)
        end
      end
    end
    local battleSpecial_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldSpecialTable)
    if nil ~= battleSpecial_table then
      for k, v in pairs(battleSpecial_table) do
        local SeparateKillIDs = UE.TArray(0)
        if nil ~= v.SeparateKillIDs then
          for i = 1, #v.SeparateKillIDs do
            SeparateKillIDs:Add(v.SeparateKillIDs[i])
          end
        end
        local SyncDieIDs = UE.TArray(0)
        if nil ~= v.SyncDieIDs then
          for i = 1, #v.SyncDieIDs do
            SyncDieIDs:Add(v.SyncDieIDs[i])
          end
        end
        self.UEBattleFieldSystem:AddBattleSpecialCfg(v.ID, SeparateKillIDs, SyncDieIDs)
      end
    end
    local battleAffix_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldAffixTable)
    if nil ~= battleAffix_table then
      for k, v in pairs(battleAffix_table) do
        local AffixTargetParam = UE.TArray(0)
        if nil ~= v.AffixTargetParam then
          for i = 1, #v.AffixTargetParam do
            AffixTargetParam:Add(v.AffixTargetParam[i])
          end
        end
        local AffixList = UE.TArray(0)
        if nil ~= v.AffixList then
          for i = 1, #v.AffixList do
            AffixList:Add(v.AffixList[i])
          end
        end
        self.UEBattleFieldSystem:AddBattleFieldAffixCfg(v.ID, v.AffixTargetType, AffixTargetParam, AffixList)
      end
    end
    self.UEBattleFieldSystem:AsyncLoadBattleFieldSystemConfigData(BattleFieldSystemConfig.BattleFieldSystemConfigPath)
    self.ConstructWaitingHandle = StateWaitingList:RegisterWaitingList("BattleFieldConfigLoad")
  end
  self.CPPBattleFieldEndEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleFieldSystemEvent, self, self.OnBattleFieldEventCallback)
  self.CPPBattleFieldLoadEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleFieldLoadEvent, self, self.OnBattleFieldLoadEvent)
  self.CPPGameplayStageScenarioEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.GameplayStageScenarioLoadEvent, self, self.OnGameplayStageScenarioLoadEvent)
  self.CPPGameplayStageScenarioUnloadEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.GameplayStageScenarioUnloadEvent, self, self.OnGameplayStageScenarioUnloadEvent)
  self.CPPGameplayStageEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.GameplayStageEvent, self, self.OnGameplayStageEvent)
  self.CPPBattleShoutScenarioPlayEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleShoutScenarioPlay, self, self.OnBattleShoutScenarioPlay)
  self.CPPBattleFieldFScenarioPlayEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleFieldFScenarioPlay, self, self.OnBattleFieldFScenarioPlay)
  self.CPPBattleFieldFScenarioLoadUnloadEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleFieldFScenarioLoadUnloadEvent, self, self.OnBattleFieldFScenarioLoadUnloadEvent)
  self.BattleHealthChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ShootingStageEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStartBattleField = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnFinishBattleField = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEndBattleField = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBattleFieldLoadFinishDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCreateBattleMonsterForPerformance = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.LastBattleInfo = {}
  self.IsBigExitFight = false
  self.CurrentAssetLoadHandle = nil
  self.LoadedBattleFieldHandleSet = {}
  self.PendingStartBattleFieldHandle = nil
  self.BattleFieldHandleToID = {}
  self.BattleCharacterOverrideActive = false
  self.BattleAudioPlayedFieldID = nil
  self.BattleAudioTable = nil
  self.BattleAudioTableLoadBindID = -1
  self.BattleAudioTableWaitingHandle = nil
  self.OnWorldStateEnterEventID = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
end

function s_CSM_BF_BattleFieldSystem:OnInitialize(WaitingList)
  self.BattleAudioTableWaitingHandle = WaitingList:RegisterWaitingList("C_BattleFieldAudioTable")
  self.BattleAudioTableLoadBindID = _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldAudioTable, self, self.OnBattleAudioTableLoaded)
end

function s_CSM_BF_BattleFieldSystem:OnBattleAudioTableLoaded(TableName, bSuccess)
  if self.BattleAudioTableWaitingHandle == nil then
    return
  end
  self.BattleAudioTableLoadBindID = -1
  if bSuccess then
    self.BattleAudioTable = _SP.DataManager:GetTable(TableName)
  else
    _SP.Logger.LogError("s_CSM_BF_BattleFieldSystem:OnBattleAudioTableLoaded table load failed: " .. tostring(TableName))
  end
  local WaitingHandle = self.BattleAudioTableWaitingHandle
  self.BattleAudioTableWaitingHandle = nil
  WaitingHandle:OnWaitingOver()
end

function s_CSM_BF_BattleFieldSystem:OnClear(WaitingList)
  self:ClearBattleShoutScenarioPlaybacks()
  self.PreBattleAudioFieldID = nil
  self.BattleAudioPlayedFieldID = nil
  self:DestroyCurrentBattle()
  if nil ~= self.UEBattleFieldSystem then
    self.UEBattleFieldSystem:ClearBattleAssets()
  end
end

function s_CSM_BF_BattleFieldSystem:ClearSystemData()
  self:ClearBattleShoutScenarioPlaybacks()
  self:_StopBattleCharacterOverride()
  _SP.CppEventCenter:UnRegisterCppEvent(self.CPPBattleFieldEndEventID)
  self.CPPBattleFieldEndEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.CPPBattleFieldLoadEventID)
  self.CPPBattleFieldLoadEventID = nil
  if self.CPPGameplayStageScenarioEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPGameplayStageScenarioEventID)
    self.CPPGameplayStageScenarioEventID = nil
  end
  if self.CPPGameplayStageScenarioUnloadEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPGameplayStageScenarioUnloadEventID)
    self.CPPGameplayStageScenarioUnloadEventID = nil
  end
  if self.CPPGameplayStageEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPGameplayStageEventID)
    self.CPPGameplayStageEventID = nil
  end
  if self.CPPBattleShoutScenarioPlayEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPBattleShoutScenarioPlayEventID)
    self.CPPBattleShoutScenarioPlayEventID = nil
  end
  if self.CPPBattleFieldFScenarioPlayEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPBattleFieldFScenarioPlayEventID)
    self.CPPBattleFieldFScenarioPlayEventID = nil
  end
  if self.CPPBattleFieldFScenarioLoadUnloadEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPBattleFieldFScenarioLoadUnloadEventID)
    self.CPPBattleFieldFScenarioLoadUnloadEventID = nil
  end
  if nil ~= self.UEBattleFieldSystem then
    self.UEBattleFieldSystem:UnLoadBattleFieldSystemConfigData()
    self.UEBattleFieldSystem:ClearSystemData()
  end
  self.BattleHealthChangeDelegate = nil
  self.ShootingStageEvent = nil
  self.OnStartBattleField = nil
  self.OnFinishBattleField = nil
  self.OnEndBattleField = nil
  self.OnBattleFieldLoadFinishDelegate = nil
  self.OnCreateBattleMonsterForPerformance = nil
  self.UEBattleSceneStateManager = nil
  self.LoadedBattleFieldHandleSet = nil
  self.CurrentAssetLoadHandle = nil
  self.BattleFieldHandleToID = nil
  self.UEBattleFieldSystem = nil
  self.BattleFieldConfigMap = nil
  self.PendingStartBattleFieldHandle = nil
  self.BattleCharacterOverrideActive = nil
end

function s_CSM_BF_BattleFieldSystem:OnUnInitialize()
  if self.BattleAudioTableLoadBindID > 0 then
    _SP.DataManager:CancelLoadTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldAudioTable, self.BattleAudioTableLoadBindID)
  end
  self.BattleAudioTableLoadBindID = -1
  self.BattleAudioTable = nil
  if nil ~= self.BattleAudioTableWaitingHandle then
    local WaitingHandle = self.BattleAudioTableWaitingHandle
    self.BattleAudioTableWaitingHandle = nil
    WaitingHandle:OnWaitingOver()
  end
  self:ClearBattleShoutScenarioPlaybacks()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterEventID)
  self.OnWorldStateEnterEventID = nil
end

function s_CSM_BF_BattleFieldSystem:AcquireBattleMusic()
  if not _SP.MusicManager:HasRequest("Battle") then
    _SP.MusicManager:Acquire("Battle", {
      State = {
        MusicDefine.Event.AKE_Set_State_Gameplay_Combat
      }
    })
  end
end

function s_CSM_BF_BattleFieldSystem:PlayBattleAudioEvents(AudioIDs)
  for _, AudioID in ipairs(AudioIDs) do
    _SP.AudioUtil.PlayAudioAt2DSync(AudioID)
  end
end

function s_CSM_BF_BattleFieldSystem:PlayBattleStateAudio(AudioIndex)
  local BattleAudioTable = self.BattleAudioTable or _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldAudioTable)
  local AudioData = nil ~= BattleAudioTable and BattleAudioTable[AudioIndex] or nil
  if nil ~= AudioData and AudioData.AudioID > 0 then
    self:PlayBattleAudioEvents({
      AudioData.AudioID
    })
    return true
  end
  return false
end

function s_CSM_BF_BattleFieldSystem:PlayBattlePreAudio(BattleFieldID)
  local BattleFieldConfig = nil ~= BattleFieldID and nil ~= self.BattleFieldConfigMap and self.BattleFieldConfigMap[BattleFieldID] or nil
  if nil == BattleFieldConfig or BattleFieldConfig.BattleType == _SP.DataManager.DataEnumTypeConfig.BattleTypeEnum.BossWar then
    return false
  end
  self:AcquireBattleMusic()
  return self:PlayBattleStateAudio(1)
end

function s_CSM_BF_BattleFieldSystem:OnWorldStateEnter(FromWorldState, ToWorldState)
  if nil ~= ToWorldState and ToWorldState.EWS ~= UE.EWorldState.EWS_PreFight and ToWorldState.EWS ~= UE.EWorldState.EWS_Fight then
    self.PreBattleAudioFieldID = nil
  end
end

function s_CSM_BF_BattleFieldSystem:PlayEnterBattleStateAudio()
  local BattleFieldID = self.BattleFieldID
  if nil == BattleFieldID or nil == self.BattleFieldConfigMap then
    return
  end
  local BattleFieldConfig = self.BattleFieldConfigMap[BattleFieldID]
  if nil == BattleFieldConfig or BattleFieldConfig.BattleType == _SP.DataManager.DataEnumTypeConfig.BattleTypeEnum.BossWar then
    return
  end
  if self.BattleAudioPlayedFieldID == BattleFieldID then
    return
  end
  self:AcquireBattleMusic()
  if self:PlayBattleStateAudio(2) then
    self.BattleAudioPlayedFieldID = BattleFieldID
  end
end

function s_CSM_BF_BattleFieldSystem:ReleaseBattleStateAudio(Reason)
  self:PlayBattleStateAudio(3)
  _SP.MusicManager:Release("Battle", nil, Reason)
end

function s_CSM_BF_BattleFieldSystem:OnCoreTick(DeltaTime)
  if self.CurrentBattleField ~= nil then
    self.CurrentBattleField:OnTick_Base(DeltaTime)
  end
  if nil ~= self.CurrentBattleStateListener then
    self.CurrentBattleStateListener:OnTick_Base(DeltaTime)
  end
end

function s_CSM_BF_BattleFieldSystem:StartBattleFieldByHandle(AssetLoadHandle)
  local battleFieldID = self:GetBattleFieldIDByAssetLoadHandle(AssetLoadHandle)
  _SP.Logger.LogWithGFrameNumber("s_CSM_BF_BattleFieldSystem:StartBattleFieldByHandle Handle=" .. tostring(AssetLoadHandle) .. " BattleFieldID=" .. tostring(battleFieldID))
  if nil == battleFieldID or battleFieldID <= 0 or nil == self.BattleFieldConfigMap[battleFieldID] then
    _SP.Logger.LogError("s_CSM_BF_BattleFieldSystem:StartBattleFieldByHandle can't find config with handle " .. tostring(AssetLoadHandle) .. " BattleFieldID " .. tostring(battleFieldID))
    return
  end
  if not self.LoadedBattleFieldHandleSet[AssetLoadHandle] then
    if nil ~= self.PendingStartBattleFieldHandle and self.PendingStartBattleFieldHandle ~= AssetLoadHandle then
      _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:StartBattleFieldByHandle \230\140\130\232\181\183\232\175\183\230\177\130\232\162\171\230\150\176 Handle \232\166\134\231\155\150\239\188\140\230\151\167Handle=" .. tostring(self.PendingStartBattleFieldHandle) .. " \230\150\176Handle=" .. tostring(AssetLoadHandle))
    end
    self.PendingStartBattleFieldHandle = AssetLoadHandle
    _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:StartBattleFieldByHandle \230\136\152\229\156\186\232\181\132\228\186\167\230\156\170\229\138\160\232\189\189\229\174\140\230\136\144\239\188\140\230\140\130\232\181\183\231\173\137\229\190\133\239\188\140Handle=" .. tostring(AssetLoadHandle))
    return
  end
  if nil ~= self.ParentSubModule then
    local SyncBattleDataSystem = self.ParentSubModule:GetSubModuleSystem("SyncBattleDataSystem")
    if nil ~= SyncBattleDataSystem then
      SyncBattleDataSystem:DoStartBattleField(battleFieldID, AssetLoadHandle)
      return
    end
  end
  _SP.Logger.LogError("s_CSM_BF_BattleFieldSystem:StartBattleFieldByHandle StartBattle Failed, can't find SyncBattleDataSystem")
end

function s_CSM_BF_BattleFieldSystem:_StartBattleCharacterOverride(battle_level_id)
  _SP.Logger.LogWithGFrameNumber("[BattleCharacterOverride] Start enter, BattleFieldID=%s", tostring(battle_level_id))
  self:_StopBattleCharacterOverride()
  if nil == battle_level_id or battle_level_id <= 0 then
    _SP.Logger.LogWarn("[BattleCharacterOverride] Start skipped, invalid BattleFieldID=%s", tostring(battle_level_id))
    return false
  end
  local battle_level_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BattleLevelTable, battle_level_id)
  if nil == battle_level_cfg then
    _SP.Logger.LogWithGFrameNumber("[BattleCharacterOverride] Start skipped, P_BattleLevelTable row missing, BattleFieldID=%s", tostring(battle_level_id))
    return false
  end
  local training_override_id = battle_level_cfg.TrainingOverrideID or 0
  if nil == training_override_id or training_override_id <= 0 then
    _SP.Logger.LogWithGFrameNumber("[BattleCharacterOverride] Start skipped, TrainingOverrideID not configured, BattleFieldID=%s TrainingOverrideID=%s", tostring(battle_level_id), tostring(training_override_id))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[BattleCharacterOverride] Start request, BattleFieldID=%s OverrideID=%s", tostring(battle_level_id), tostring(training_override_id))
  local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule or nil == PlayerDetailDataModule.StartCurrentTeamOverride then
    _SP.Logger.LogError("[BattleCharacterOverride] Start skipped, dependency missing, BattleFieldID=%s PDD=%s StartAPI=%s", tostring(battle_level_id), tostring(nil ~= PlayerDetailDataModule), tostring(nil ~= PlayerDetailDataModule and nil ~= PlayerDetailDataModule.StartCurrentTeamOverride))
    return false
  end
  local source_enum = _SP.DataManager.DataEnumTypeConfig.CharacterOverrideSource
  if nil == source_enum or nil == source_enum.BattleField then
    _SP.Logger.LogError("[BattleCharacterOverride] Start skipped, BattleField source missing, BattleFieldID=%s SourceEnum=%s", tostring(battle_level_id), tostring(nil ~= source_enum))
    return false
  end
  local options = nil ~= PlayerDetailDataModule.SubModuleConfig and PlayerDetailDataModule.SubModuleConfig.BATTLE_CHARACTER_OVERRIDE_OPTIONS or nil
  self.BattleCharacterOverrideActive = PlayerDetailDataModule:StartCurrentTeamOverride(source_enum.BattleField, training_override_id, options)
  _SP.Logger.LogWithGFrameNumber("[BattleCharacterOverride] Start result=%s, BattleFieldID=%s OverrideID=%s", tostring(self.BattleCharacterOverrideActive), tostring(battle_level_id), tostring(training_override_id))
  return self.BattleCharacterOverrideActive
end

function s_CSM_BF_BattleFieldSystem:_StopBattleCharacterOverride()
  if not self.BattleCharacterOverrideActive then
    return false
  end
  self.BattleCharacterOverrideActive = false
  local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  local source_enum = _SP.DataManager.DataEnumTypeConfig.CharacterOverrideSource
  if nil == PlayerDetailDataModule or nil == PlayerDetailDataModule.StopCurrentTeamOverride or nil == source_enum or nil == source_enum.BattleField then
    _SP.Logger.LogError("[BattleCharacterOverride] Stop failed, dependency missing: PDD=%s StopAPI=%s BattleFieldSource=%s", tostring(nil ~= PlayerDetailDataModule), tostring(nil ~= PlayerDetailDataModule and nil ~= PlayerDetailDataModule.StopCurrentTeamOverride), tostring(nil ~= source_enum and nil ~= source_enum.BattleField))
    return false
  end
  local stopped = PlayerDetailDataModule:StopCurrentTeamOverride(source_enum.BattleField)
  _SP.Logger.LogWithGFrameNumber("[BattleCharacterOverride] Stop result=%s", tostring(stopped))
  return stopped
end

function s_CSM_BF_BattleFieldSystem:DoStartBattleField(InBattleFieldID, AssetLoadHandle)
  _SP.Logger.LogWithGFrameNumber("s_CSM_BF_BattleFieldSystem:DoStartBattleField BattleFieldID=" .. tostring(InBattleFieldID) .. ", AssetLoadHandle=" .. tostring(AssetLoadHandle))
  local battle_filed_cfg = self.BattleFieldConfigMap[InBattleFieldID]
  if nil == battle_filed_cfg then
    _SP.Logger.LogError("s_CSM_BF_BattleFieldSystem:DoStartBattleField can't find config with ID " .. tostring(InBattleFieldID))
    return
  end
  self:_StartBattleCharacterOverride(InBattleFieldID)
  if nil ~= AssetLoadHandle then
    self.CurrentAssetLoadHandle = AssetLoadHandle
    UE.USPBattleFieldSystem.SetPendingBattleFieldAssetLoadHandle_CPP(_SP.GetWorld(), AssetLoadHandle)
  end
  UE.USPBattleFieldSystem.StartBattle_CPP(_SP.GetWorld())
  if battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage1 then
    self.CurrentBattleField = entity_BattleField_AshleyBossWar_Class.New()
  elseif battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage2 then
    self.CurrentBattleField = entity_BattleField_AshleyBossWarFinal_Class.New()
  elseif battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.MementoMori then
    self.CurrentBattleField = entity_BattleField_MementoMoriBossWar_Class.New()
  else
    self.CurrentBattleField = entity_BattleField_Class.New()
  end
  self.CurrentBattleStateProcess = entity_BattleStateProcess_Class.New()
  if nil ~= self.CurrentBattleField and nil ~= self.CurrentBattleStateProcess then
    self.CurrentBattleField.BattleFieldID = InBattleFieldID
    self.CurrentBattleField.BattleLevelID = battle_filed_cfg.BattleLevel
    if battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage1 then
      self.CurrentBattleStateListener = entity_AshleyBattleStateListener_Class.New()
    elseif battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage2 then
      self.CurrentBattleStateListener = entity_AshleyFinalBattleStateListener_Class.New()
    elseif battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.MementoMori then
      self.CurrentBattleStateListener = entity_MementoMoriBattleStateListener_Class.New()
    else
      self.CurrentBattleStateListener = entity_BattleStateListener_Class.New()
    end
    self.CurrentBattleField.BattleFieldSystem = self
    self.CurrentBattleField.BattleFieldType = battle_filed_cfg.BattleType
    self.CurrentBattleField.BattleFieldSubType = battle_filed_cfg.BattleSubType
    self.CurrentBattleField.IsMultiStage = nil ~= self.GameplayStageBattleFieldMap[InBattleFieldID]
    self.CurrentBattleStateProcess.UEBattleSceneStateManager = self.UEBattleSceneStateManager
    self.CurrentBattleField:OnInit()
    self.CurrentBattleField:StartBattleField_Base()
    self.BattleHealthChangedEventID = self.CurrentBattleField:RegisterBattleHealthChangeDelegate(self, self.OnBattleHealthChanged)
    if nil ~= self.CurrentBattleStateListener then
      self.CurrentBattleStateListener.BattleField = self.CurrentBattleField
      self.CurrentBattleStateListener.Processor = self.CurrentBattleStateProcess
      self.CurrentBattleStateListener:StartBattleField_Base()
    end
    self.LastBattleInfo.BattleLevelID = battle_filed_cfg.BattleLevel
    self.LastBattleInfo.BattleFieldType = battle_filed_cfg.BattleType
    self.LastBattleInfo.BattleFieldSubType = battle_filed_cfg.BattleSubType
  end
end

function s_CSM_BF_BattleFieldSystem:OnBattleFieldEventCallback(EventParam)
  if 0 == EventParam then
    if self.ConstructWaitingHandle ~= nil then
      self.ConstructWaitingHandle:OnWaitingOver()
    end
    self.ConstructWaitingHandle = nil
  elseif 1 == EventParam then
    local battleFieldID = self:GetCurrentBattleFieldID()
    _SP.Logger.LogWithGFrameNumber("s_CSM_BF_BattleFieldSystem:OnBattleFieldEventCallback BattleField is started id:%d", battleFieldID)
    if nil ~= self.CurrentBattleField and self.CurrentBattleField:IsShootingBattleField() then
      self.ShootingStageEvent:Broadcast(UE.ESPShootingStageLuaEvent.StartShooting)
    end
    if nil ~= self.OnStartBattleField then
      self.OnStartBattleField:Broadcast(battleFieldID)
    end
    self:OnBattleFieldStart(battleFieldID)
  elseif 2 == EventParam then
    _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:OnBattleFieldEventCallback Battle is Finished")
    if nil ~= self.CurrentBattleField then
      if self.CurrentBattleField:IsShootingBattleField() then
        self.ShootingStageEvent:Broadcast(UE.ESPShootingStageLuaEvent.FinishShooting)
      end
      self.CurrentBattleField:OnBattleFieldFinish_Base()
    end
    self:_StopBattleCharacterOverride()
    if nil ~= self.GameplayFightFinishCallback then
      self.GameplayFightFinishCallback:Broadcast()
      local gameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
      if nil ~= gameplayFightModule and not gameplayFightModule:IsGameplayFightRunning() then
        self.GameplayFightFinishCallback:RemoveAll()
        self.GameplayFightFinishCallback = nil
      end
    elseif nil ~= self.OnFinishBattleField then
      local battleFieldID = self:GetCurrentBattleFieldID()
      _SP.Logger.LogWithGFrameNumber("s_CSM_BF_BattleFieldSystem:OnBattleFieldEventCallback BattleField is finished id:%d", battleFieldID)
      self.OnFinishBattleField:Broadcast(battleFieldID)
    end
    self.CachedBattleAreaParam = nil
  elseif 3 == EventParam then
    _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:OnBattleFieldEventCallback Create BattleMonster for performance is Finished, OnCreateBattleMonsterForPerformance broadcast")
    if nil ~= self.UEBattleFieldSystem then
      local battleMonsters = self.UEBattleFieldSystem:GetBattleMonsterForPerformance()
      self.OnCreateBattleMonsterForPerformance:Broadcast(battleMonsters)
    end
  elseif 4 == EventParam then
    _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:OnBattleFieldEventCallback OnClear")
    self:ClearSystemData()
  elseif EventParam >= 255 then
    local handle = EventParam - 255
    if nil ~= self.LoadedBattleFieldHandleSet then
      self.LoadedBattleFieldHandleSet[handle] = true
    end
    local battleFieldID = self:GetBattleFieldIDByAssetLoadHandle(handle)
    if nil ~= self.OnBattleFieldLoadFinishDelegate then
      self.OnBattleFieldLoadFinishDelegate:Broadcast(handle)
    end
    if self.PendingStartBattleFieldHandle == handle then
      self.PendingStartBattleFieldHandle = nil
      if nil == battleFieldID or battleFieldID <= 0 then
        _SP.Logger.LogError("s_CSM_BF_BattleFieldSystem:OnBattleFieldEventCallback can't start pending BattleField, invalid handle=" .. tostring(handle))
        return
      end
      _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:OnBattleFieldEventCallback \230\136\152\229\156\186\232\181\132\228\186\167\229\138\160\232\189\189\229\174\140\230\136\144\239\188\140\230\137\167\232\161\140\230\140\130\232\181\183\231\154\132 StartBattleField\239\188\140Handle=" .. tostring(handle))
      local bSucc = false
      if nil ~= self.ParentSubModule then
        local SyncBattleDataSystem = self.ParentSubModule:GetSubModuleSystem("SyncBattleDataSystem")
        if nil ~= SyncBattleDataSystem then
          SyncBattleDataSystem:DoStartBattleField(battleFieldID, handle)
          bSucc = true
        end
      end
      if false == bSucc then
        _SP.Logger.LogError("s_CSM_BF_BattleFieldSystem:StartBattleFieldByHandle StartBattle Failed, can't find SyncBattleDataSystem")
      end
    end
  elseif EventParam < -255 then
    local handle = -EventParam - 255
    self:UnloadBattleFieldAssets(handle)
  end
  _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:OnBattleFieldEventCallback EventParam " .. EventParam)
end

function s_CSM_BF_BattleFieldSystem:OnBattleFieldLoadEvent(InAssetLoadHandle)
  local battleFieldID = UE.USPBattleFieldSystem.GetBattleFieldIDByAssetLoadHandle_CPP(_SP.GetWorld(), InAssetLoadHandle)
  if nil == battleFieldID or battleFieldID <= 0 then
    _SP.Logger.LogError("s_CSM_BF_BattleFieldSystem:OnBattleFieldLoadEvent can't find config with handle " .. tostring(InAssetLoadHandle) .. " BattleFieldID " .. tostring(battleFieldID))
    return
  end
  local Tag = UE.USPBattleFieldSystem.GetLoadTagByAssetLoadHandle_CPP(_SP.GetWorld(), InAssetLoadHandle)
  local BattleType = UE.USPBattleFieldSystem.GetBattleTypeByAssetLoadHandle_CPP(_SP.GetWorld(), InAssetLoadHandle)
  local BattlePlayID = UE.USPBattleFieldSystem.GetBattlePlayIDByAssetLoadHandle_CPP(_SP.GetWorld(), InAssetLoadHandle)
  local ExtraMonstersTable = UE.USPBattleFieldSystem.GetBattleExtraMonstersByAssetLoadHandle_CPP(_SP.GetWorld(), InAssetLoadHandle)
  local ExtraMonsterIDs = UE.TArray(0)
  if nil ~= ExtraMonstersTable then
    for i = 1, #ExtraMonstersTable do
      ExtraMonsterIDs:Add(ExtraMonstersTable[i])
    end
  end
  self:LoadBattleFieldAssetsInternal(battleFieldID, InAssetLoadHandle, Tag, BattleType, BattlePlayID, ExtraMonsterIDs)
end

function s_CSM_BF_BattleFieldSystem:OnGameplayStageScenarioLoadEvent(AssetLoadHandle)
  local scenarioIDs = UE.USPBattleFieldSystem.GetPendingScenarioIDs_CPP(_SP.GetWorld(), AssetLoadHandle)
  if nil == scenarioIDs or 0 == #scenarioIDs then
    UE.USPBattleFieldSystem.OnGameplayStageScenarioLoaded_CPP(_SP.GetWorld(), AssetLoadHandle)
    return
  end
  local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  local scenarioSystem = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
  if nil == scenarioSystem then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnGameplayStageScenarioLoadEvent scenarioSystem is nil")
    UE.USPBattleFieldSystem.OnGameplayStageScenarioLoaded_CPP(_SP.GetWorld(), AssetLoadHandle)
    return
  end
  if nil == self._ScenarioLoadRequests then
    self._ScenarioLoadRequests = {}
  end
  local request = {
    AssetLoadHandle = AssetLoadHandle,
    PendingCount = #scenarioIDs,
    CompletedCount = 0,
    bCompleted = false,
    ScenarioSystem = scenarioSystem,
    Handles = {}
  }
  self._ScenarioLoadRequests[AssetLoadHandle] = request
  for i = 1, #scenarioIDs do
    local scID = scenarioIDs[i]
    local handle = scenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self._OnScenarioAssetPreparedForLoad)
    request.Handles[scID] = handle
    scenarioSystem:PrepareAssets({ScenarioInstanceID = scID})
  end
end

function s_CSM_BF_BattleFieldSystem:_OnScenarioAssetPreparedForLoad(broadcastID)
  if self._ScenarioLoadRequests == nil then
    return
  end
  for assetLoadHandle, request in pairs(self._ScenarioLoadRequests) do
    local handle = request.Handles[broadcastID]
    if nil ~= handle then
      request.ScenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(handle)
      request.Handles[broadcastID] = nil
      request.CompletedCount = request.CompletedCount + 1
      if request.CompletedCount >= request.PendingCount and not request.bCompleted then
        request.bCompleted = true
        self._ScenarioLoadRequests[assetLoadHandle] = nil
        UE.USPBattleFieldSystem.OnGameplayStageScenarioLoaded_CPP(_SP.GetWorld(), assetLoadHandle)
      end
      return
    end
  end
end

function s_CSM_BF_BattleFieldSystem:OnGameplayStageScenarioUnloadEvent(AssetLoadHandle)
  local scenarioIDs = UE.USPBattleFieldSystem.GetPendingScenarioIDs_CPP(_SP.GetWorld(), AssetLoadHandle)
  if nil == scenarioIDs or 0 == #scenarioIDs then
    UE.USPBattleFieldSystem.OnGameplayStageScenarioUnloaded_CPP(_SP.GetWorld(), AssetLoadHandle)
    return
  end
  local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  local scenarioSystem = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
  if scenarioSystem then
    for i = 1, #scenarioIDs do
      scenarioSystem:TryUnloadAssets(scenarioIDs[i])
    end
  end
  UE.USPBattleFieldSystem.OnGameplayStageScenarioUnloaded_CPP(_SP.GetWorld(), AssetLoadHandle)
end

function s_CSM_BF_BattleFieldSystem:GetScenarioSystem()
  local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  if nil == scenarioModule then
    return nil
  end
  return scenarioModule:GetSubModuleSystem("ScenarioSys")
end

function s_CSM_BF_BattleFieldSystem:OnBattleShoutScenarioPrepare(ScenarioID)
  if nil == ScenarioID or ScenarioID <= 0 then
    return
  end
  local scenarioSystem = self:GetScenarioSystem()
  if nil ~= scenarioSystem then
    scenarioSystem:PrepareAssets({ScenarioInstanceID = ScenarioID})
  end
end

function s_CSM_BF_BattleFieldSystem:OnBattleShoutScenarioUnload(ScenarioID)
  if nil == ScenarioID or ScenarioID <= 0 then
    return
  end
  local scenarioSystem = self:GetScenarioSystem()
  if nil ~= scenarioSystem then
    scenarioSystem:TryUnloadAssets(ScenarioID)
  end
end

function s_CSM_BF_BattleFieldSystem:AllocBattleShoutPlayback(Runtime, ScenarioID, PlaybackToken, Delegate)
  self.BattleShoutPlaybackPool = self.BattleShoutPlaybackPool or {}
  local Playback = table.remove(self.BattleShoutPlaybackPool)
  if nil == Playback then
    Playback = {
      Runtime = Runtime,
      ScenarioID = ScenarioID,
      PlaybackToken = PlaybackToken,
      Delegate = Delegate,
      Handle = nil,
      bStarted = false,
      System = self
    }
    Playback.FPendingStartHandler = {
      LuaObj = Playback,
      LuaFun = s_CSM_BF_BattleFieldSystem.OnBattleShoutScenarioPendingStart
    }
    Playback.FPendingEndHandler = {
      LuaObj = Playback,
      LuaFun = s_CSM_BF_BattleFieldSystem.OnBattleShoutScenarioPendingEnd
    }
  else
    Playback.Runtime = Runtime
    Playback.ScenarioID = ScenarioID
    Playback.PlaybackToken = PlaybackToken
    Playback.Delegate = Delegate
    Playback.Handle = nil
    Playback.bStarted = false
    Playback.System = self
    Playback.FPendingStartHandler.LuaObj = Playback
    Playback.FPendingEndHandler.LuaObj = Playback
  end
  return Playback
end

function s_CSM_BF_BattleFieldSystem:RecycleBattleShoutPlayback(Playback)
  if nil == Playback then
    return
  end
  Playback.Runtime = nil
  Playback.Delegate = nil
  Playback.Handle = nil
  Playback.bStarted = false
  self.BattleShoutPlaybackPool = self.BattleShoutPlaybackPool or {}
  table.insert(self.BattleShoutPlaybackPool, Playback)
end

function s_CSM_BF_BattleFieldSystem.OnBattleShoutScenarioPendingStart(Playback)
  if nil == Playback then
    return
  end
  local self = Playback.System
  if nil ~= self and nil ~= self.BattleShoutScenarioPlaybacks and nil ~= self.BattleShoutScenarioPlaybacks[Playback] then
    Playback.bStarted = true
    if true == UE.UKismetSystemLibrary.IsValid(Playback.Runtime) then
      Playback.Runtime:NotifyScenarioStarted(Playback.ScenarioID, Playback.PlaybackToken)
    end
  end
end

function s_CSM_BF_BattleFieldSystem.OnBattleShoutScenarioPendingEnd(Playback)
  if nil == Playback then
    return
  end
  local self = Playback.System
  if nil ~= self then
    self:FinishBattleShoutScenarioPlayback(Playback, Playback.bStarted)
  end
end

function s_CSM_BF_BattleFieldSystem:OnBattleShoutScenarioPlayOverCallback(FinishedScenarioID, Playback)
  if nil ~= Playback and FinishedScenarioID == Playback.ScenarioID then
    self:FinishBattleShoutScenarioPlayback(Playback, Playback.bStarted)
  end
end

function s_CSM_BF_BattleFieldSystem:FinishBattleShoutScenarioPlayback(Playback, bFinished)
  if self.BattleShoutScenarioPlaybacks == nil or self.BattleShoutScenarioPlaybacks[Playback] == nil then
    return
  end
  self.BattleShoutScenarioPlaybacks[Playback] = nil
  if nil ~= Playback.Delegate and nil ~= Playback.Handle then
    Playback.Delegate:UnRegister(Playback.Handle)
    Playback.Handle = nil
  end
  if UE.UKismetSystemLibrary.IsValid(Playback.Runtime) == true then
    if bFinished then
      Playback.Runtime:NotifyScenarioFinished(Playback.ScenarioID, Playback.PlaybackToken)
    else
      Playback.Runtime:NotifyScenarioFailed(Playback.ScenarioID, Playback.PlaybackToken)
    end
  end
  self:RecycleBattleShoutPlayback(Playback)
end

function s_CSM_BF_BattleFieldSystem:ClearBattleShoutScenarioPlaybacks()
  self:FinishDeferredBattleShoutScenarios(false)
  if self.BattleShoutScenarioPlaybacks ~= nil then
    for Playback in pairs(self.BattleShoutScenarioPlaybacks) do
      self:FinishBattleShoutScenarioPlayback(Playback, Playback.bStarted)
    end
    self.BattleShoutScenarioPlaybacks = nil
  end
  self.BattleShoutPlaybackPool = nil
end

function s_CSM_BF_BattleFieldSystem:TryDeferBattleShoutScenario(Runtime, ScenarioID, PlaybackToken, ScenarioSystem)
  local Controller = _SP.SystemFunctionController
  local ScenarioFloating = Controller and Controller.Config.SystemFunctionType.ScenarioFloating
  local DataEnums = _SP.DataManager.DataEnumTypeConfig
  if not (ScenarioFloating and Controller:IsSystemFunctionDisableByReason(ScenarioFloating, DataEnums.SystemDisableSource.Reconnecting)) or ScenarioSystem:GetScenarioType(ScenarioID) ~= DataEnums.ScenarioType.F then
    return false
  end
  local bNewListener = not self.DeferredBattleShoutCallbacks
  if bNewListener then
    local BindID = Controller:RegisterOnSystemFunctionEnable(self, self.OnScenarioFloatingEnableChanged)
    if BindID <= 0 then
      return false
    end
    self.DeferredBattleShoutCallbacks = {BindID = BindID}
  end
  if UE.UKismetSystemLibrary.IsValid(Runtime) ~= true or not Runtime:DeferScenarioPlayback(ScenarioID, PlaybackToken) then
    if bNewListener then
      self:FinishDeferredBattleShoutScenarios(false)
    end
    return false
  end
  table.insert(self.DeferredBattleShoutCallbacks, {Runtime = Runtime, PlaybackToken = PlaybackToken})
  return true
end

function s_CSM_BF_BattleFieldSystem:OnScenarioFloatingEnableChanged(FunctionType, bIsEnable)
  if bIsEnable and FunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.ScenarioFloating then
    self:FinishDeferredBattleShoutScenarios(true)
  end
end

function s_CSM_BF_BattleFieldSystem:FinishDeferredBattleShoutScenarios(bReplay)
  local Callbacks = self.DeferredBattleShoutCallbacks
  if not Callbacks then
    return
  end
  self.DeferredBattleShoutCallbacks = nil
  _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(Callbacks.BindID)
  for _, Callback in ipairs(Callbacks) do
    if UE.UKismetSystemLibrary.IsValid(Callback.Runtime) == true then
      Callback.Runtime:FinishDeferredScenarioPlayback(Callback.PlaybackToken, bReplay)
    end
  end
end

function s_CSM_BF_BattleFieldSystem:OnBattleShoutScenarioPlay(Runtime, ScenarioID, PlaybackToken, PlayReason)
  if nil == Runtime or nil == ScenarioID or ScenarioID <= 0 or nil == PlaybackToken or PlaybackToken <= 0 then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnBattleShoutScenarioPlay invalid arguments")
    return
  end
  _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:OnBattleShoutScenarioPlay ScenarioID=" .. tostring(ScenarioID))
  local scenarioSystem = self:GetScenarioSystem()
  if nil == scenarioSystem then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnBattleShoutScenarioPlay scenarioSystem is nil")
    if UE.UKismetSystemLibrary.IsValid(Runtime) == true then
      Runtime:NotifyScenarioFailed(ScenarioID, PlaybackToken)
    end
    return
  end
  if nil == PlayReason and self:TryDeferBattleShoutScenario(Runtime, ScenarioID, PlaybackToken, scenarioSystem) then
    return
  end
  local playerParams = scenarioSystem:GetPlayerParams()
  if nil == playerParams then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnBattleShoutScenarioPlay playerParams is nil")
    if UE.UKismetSystemLibrary.IsValid(Runtime) == true then
      Runtime:NotifyScenarioFailed(ScenarioID, PlaybackToken)
    end
    return
  end
  local playOverDelegate = scenarioSystem.MultiCastDelegate_OnScenarioPlayOver
  if nil == playOverDelegate then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnBattleShoutScenarioPlay play over delegate is nil")
    if UE.UKismetSystemLibrary.IsValid(Runtime) == true then
      Runtime:NotifyScenarioFailed(ScenarioID, PlaybackToken)
    end
    return
  end
  local Playback = self:AllocBattleShoutPlayback(Runtime, ScenarioID, PlaybackToken, playOverDelegate)
  self.BattleShoutScenarioPlaybacks = self.BattleShoutScenarioPlaybacks or {}
  self.BattleShoutScenarioPlaybacks[Playback] = true
  Playback.Handle = Playback.Delegate:Register(self, self.OnBattleShoutScenarioPlayOverCallback, Playback)
  if playerParams.ScenarioInstanceIDs and 1 == #playerParams.ScenarioInstanceIDs then
    playerParams.ScenarioInstanceIDs[1] = ScenarioID
  else
    playerParams.ScenarioInstanceIDs = {ScenarioID}
  end
  playerParams.PlayReason = PlayReason or "BattleShoutRuntime"
  playerParams.FPendingStartHandler = Playback.FPendingStartHandler
  playerParams.FPendingEndHandler = Playback.FPendingEndHandler
  _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:ControllerPlay BattleShoutRuntime ScenarioID=" .. tostring(ScenarioID))
  local switcherHandle = scenarioSystem:ControllerPlay(playerParams)
  if nil == switcherHandle and not Playback.bStarted then
    self:FinishBattleShoutScenarioPlayback(Playback, false)
  end
end

function s_CSM_BF_BattleFieldSystem:OnBattleFieldFScenarioPlay(ScenarioID, Requester, PlaybackToken)
  if nil == ScenarioID or ScenarioID <= 0 then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnBattleFieldFScenarioPlay invalid ScenarioID")
    return
  end
  if nil ~= Requester and UE.UKismetSystemLibrary.IsValid(Requester) == true and nil ~= PlaybackToken and PlaybackToken > 0 then
    Requester:NotifyScenarioRequestAccepted(ScenarioID, PlaybackToken)
    self:OnBattleShoutScenarioPlay(Requester, ScenarioID, PlaybackToken, "BattleFieldFScenario")
    return
  end
  local scenarioSystem = self:GetScenarioSystem()
  if nil == scenarioSystem then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnBattleFieldFScenarioPlay scenarioSystem is nil")
    return
  end
  local playerParams = scenarioSystem:GetPlayerParams()
  if nil == playerParams then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnBattleFieldFScenarioPlay playerParams is nil")
    return
  end
  playerParams.ScenarioInstanceIDs = {ScenarioID}
  playerParams.PlayReason = "BattleFieldFScenario"
  _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:ControllerPlay BattleFieldFScenario ScenarioID=" .. tostring(ScenarioID))
  local switcherHandle = scenarioSystem:ControllerPlay(playerParams)
  if nil == switcherHandle then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnBattleFieldFScenarioPlay ControllerPlay failed, ScenarioID=" .. tostring(ScenarioID))
  end
end

function s_CSM_BF_BattleFieldSystem:OnBattleFieldFScenarioLoadUnloadEvent(ScenarioID)
  if nil == ScenarioID or 0 == ScenarioID then
    return
  end
  if ScenarioID > 0 then
    self:OnBattleShoutScenarioPrepare(ScenarioID)
  else
    self:OnBattleShoutScenarioUnload(-ScenarioID)
  end
end

function s_CSM_BF_BattleFieldSystem:DestroyCurrentBattle_lua()
  self:_StopBattleCharacterOverride()
  self.PendingStartBattleFieldHandle = nil
  self.CurrentAssetLoadHandle = nil
  if nil ~= self.CurrentBattleField then
    self.CurrentBattleField:OnBattleFieldEnd_Base()
    self.CurrentBattleField:UnRegisterBattleHealthChangeDelegate(self.BattleHealthChangedEventID)
    self.BattleHealthChangedEventID = nil
    self.CurrentBattleField = nil
  end
  if nil ~= self.CurrentBattleStateListener then
    self.CurrentBattleStateListener:OnBattleFieldEnd_Base()
    self.CurrentBattleStateListener = nil
  end
  if nil ~= self.CurrentBattleStateProcess then
    self.CurrentBattleStateProcess:OnBattleFieldEnd()
    self.CurrentBattleStateProcess = nil
  end
end

function s_CSM_BF_BattleFieldSystem:FinishCurrentBattle()
  _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:FinishCurrentBattle")
  if self.UEBattleFieldSystem ~= nil then
    self.UEBattleFieldSystem:FinishCurrentBattle()
  end
end

function s_CSM_BF_BattleFieldSystem:EndCurrentBattle()
  self:DestroyCurrentBattle_lua()
  if self.UEBattleFieldSystem ~= nil then
    self.UEBattleFieldSystem:EndCurrentBattleField()
  end
end

function s_CSM_BF_BattleFieldSystem:DestroyCurrentBattle()
  self:DestroyCurrentBattle_lua()
  if self.UEBattleFieldSystem ~= nil then
    self.UEBattleFieldSystem:DestroyCurrentBattle()
  end
end

function s_CSM_BF_BattleFieldSystem:DestroyBattleMonster()
  if self.UEBattleFieldSystem ~= nil then
    self.UEBattleFieldSystem:DestroyBattleMonster()
  end
end

function s_CSM_BF_BattleFieldSystem:DestroyBattleGeneratedObjects()
  if self.UEBattleFieldSystem ~= nil then
    self.UEBattleFieldSystem:DestroyBattleGeneratedObjects()
  end
end

function s_CSM_BF_BattleFieldSystem:RegisterBattleHealthChangeDelegate(luaobj, callback)
  if self.BattleHealthChangeDelegate ~= nil then
    return self.BattleHealthChangeDelegate:Register(luaobj, callback)
  end
  return nil
end

function s_CSM_BF_BattleFieldSystem:UnRegisterBattleHealthChangeDelegate(InEventID)
  if self.BattleHealthChangeDelegate ~= nil then
    return self.BattleHealthChangeDelegate:UnRegister(InEventID)
  end
end

function s_CSM_BF_BattleFieldSystem:RegisterOnStartBattleField(luaobject, callback, ...)
  return self.OnStartBattleField:Register(luaobject, callback, ...)
end

function s_CSM_BF_BattleFieldSystem:UnregisterOnStartBattleField(bindID)
  if self.OnStartBattleField ~= nil then
    self.OnStartBattleField:UnRegister(bindID)
  end
end

function s_CSM_BF_BattleFieldSystem:RegisterOnFinishBattleField(luaobject, callback, ...)
  return self.OnFinishBattleField:Register(luaobject, callback, ...)
end

function s_CSM_BF_BattleFieldSystem:UnregisterOnFinishBattleField(bindID)
  if self.OnFinishBattleField ~= nil then
    self.OnFinishBattleField:UnRegister(bindID)
  end
end

function s_CSM_BF_BattleFieldSystem:SetGameplayFightFinishCallback(luaobj, callback)
  if self.GameplayFightFinishCallback ~= nil then
    self.GameplayFightFinishCallback:RemoveAll()
    self.GameplayFightFinishCallback = nil
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:SetGameplayFightFinishCallback \229\183\178\229\173\152\229\156\168\229\155\158\232\176\131\239\188\140\230\150\176\231\154\132\229\155\158\232\176\131\229\176\134\232\166\134\231\155\150\230\151\167\231\154\132\229\155\158\232\176\131")
  end
  self.GameplayFightFinishCallback = _SP.DeclarationUtil.LuaMultiCastDelegate()
  return self.GameplayFightFinishCallback:Register(luaobj, callback)
end

function s_CSM_BF_BattleFieldSystem:ReleaseGameplayFightFinishCallback(handle)
  if self.GameplayFightFinishCallback ~= nil then
    self.GameplayFightFinishCallback:UnRegister(handle)
  end
end

function s_CSM_BF_BattleFieldSystem:SetIsFollowNextBattle(FollowNextBattle)
  if self.UEBattleFieldSystem ~= nil then
    self.UEBattleFieldSystem:SetIsFollowNextBattle(FollowNextBattle)
  end
end

function s_CSM_BF_BattleFieldSystem:RegisterOnEndBattleField(luaobject, callback, ...)
  return self.OnEndBattleField:Register(luaobject, callback, ...)
end

function s_CSM_BF_BattleFieldSystem:UnregisterOnEndBattleField(bindID)
  if self.OnEndBattleField ~= nil then
    self.OnEndBattleField:UnRegister(bindID)
  end
end

function s_CSM_BF_BattleFieldSystem:RegisterBattleFieldAssetLoadFinishDelegate(luaobject, callback)
  return self.OnBattleFieldLoadFinishDelegate:Register(luaobject, callback)
end

function s_CSM_BF_BattleFieldSystem:UnregisterBattleFieldAssetLoadFinishDelegate(bindID)
  if self.OnBattleFieldLoadFinishDelegate ~= nil then
    self.OnBattleFieldLoadFinishDelegate:UnRegister(bindID)
  end
end

function s_CSM_BF_BattleFieldSystem:RegisterCreateBattleMonsterForPerformanceDelegate(luaobj, callback)
  return self.OnCreateBattleMonsterForPerformance:Register(luaobj, callback)
end

function s_CSM_BF_BattleFieldSystem:UnRegisterCreateBattleMonsterForPerformanceDelegate(InEventID)
  if self.OnCreateBattleMonsterForPerformance ~= nil then
    self.OnCreateBattleMonsterForPerformance:UnRegister(InEventID)
  end
end

function s_CSM_BF_BattleFieldSystem:OnGameplayStageEvent(EventParam)
  if self.CurrentBattleField == nil then
    _SP.Logger.LogError("s_CSM_BF_BattleFieldSystem:OnGameplayStageEvent CurrentBattleField is nil")
    return
  end
  if 1 == EventParam then
    self.CurrentBattleField:SwitchCurrentStageState(UE.ESPGameplayStageState.End)
  elseif 2 == EventParam then
    self.CurrentBattleField:SwitchCurrentStageState(UE.ESPGameplayStageState.PreEnd)
  end
end

function s_CSM_BF_BattleFieldSystem:CacheBattleAreaFightParam(battleAreaParam)
  self.CachedBattleAreaParam = battleAreaParam
end

function s_CSM_BF_BattleFieldSystem:OnSequenceEnd()
  self.bIsPlayingGameplayStageScenario = false
  if self.CurrentBattleField ~= nil then
    self.CurrentBattleField:OnSequenceEnd()
  end
end

function s_CSM_BF_BattleFieldSystem:OnBattleFieldStart(battleFieldID)
  local BattleCommonModule = self.ParentSubModule:GetOtherSubModule("BattleCommon")
  if BattleCommonModule then
    local AdaptiveDifficultySystem = BattleCommonModule:GetAdaptiveDifficultySystem()
    if self.BattleFieldConfigMap[battleFieldID] ~= nil and nil ~= AdaptiveDifficultySystem then
      _SP.Logger.Log("s_CSM_BF_BattleFieldSystem:OnBattleFieldStart BattleField_" .. tostring(battleFieldID) .. " AdaptiveDifficulty " .. tostring(self.BattleFieldConfigMap[battleFieldID].DisableModernMode))
      if self.BattleFieldConfigMap[battleFieldID].DisableModernMode then
        AdaptiveDifficultySystem:SetSystemEnabled(false)
      else
        AdaptiveDifficultySystem:SetSystemEnabled(true)
      end
    end
  end
end

function s_CSM_BF_BattleFieldSystem:RegisterShootingStageEvent(luaobj, callback)
  if self.ShootingStageEvent ~= nil then
    return self.ShootingStageEvent:Register(luaobj, callback)
  end
  return nil
end

function s_CSM_BF_BattleFieldSystem:UnRegisterShootingStageEvent(InEventID)
  if self.ShootingStageEvent ~= nil then
    self.ShootingStageEvent:UnRegister(InEventID)
  end
end

function s_CSM_BF_BattleFieldSystem:CanNornalEnterBattle()
  local battle_filed_cfg = self.BattleFieldConfigMap[self.BattleFieldID]
  if nil ~= battle_filed_cfg and (battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage1 or battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage2) then
    return false
  end
  if self.IsExposeBattle == true then
    return false
  end
  return true
end

function s_CSM_BF_BattleFieldSystem:PlayBattleAudio(BattleFieldID)
  if nil ~= BattleFieldID and self.PreBattleAudioFieldID == BattleFieldID then
    return true
  end
  self.BattleAudioPlayedFieldID = nil
  local BattleFieldConfig = nil ~= BattleFieldID and nil ~= self.BattleFieldConfigMap and self.BattleFieldConfigMap[BattleFieldID] or nil
  if nil == BattleFieldConfig or type(BattleFieldConfig.BattleAudio) ~= "table" then
    return false
  end
  local AudioIDs = {}
  for _, AudioID in ipairs(BattleFieldConfig.BattleAudio) do
    if AudioID > 0 then
      table.insert(AudioIDs, AudioID)
    end
  end
  self:AcquireBattleMusic()
  self:PlayBattleAudioEvents(AudioIDs)
  self.PreBattleAudioFieldID = BattleFieldID
  return true
end

function s_CSM_BF_BattleFieldSystem:OnBattlePreStart(InBattleFieldID, bExposeBattle)
  if nil == InBattleFieldID then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:OnBattlePreStart InBattleFieldID is nil")
    return
  end
  self.BattleFieldID = InBattleFieldID
  self.IsExposeBattle = bExposeBattle or false
  self:PlayBattleAudio(InBattleFieldID)
  self.PreBattleAudioFieldID = nil
  if not bExposeBattle then
    self:PlayBattlePreAudio(InBattleFieldID)
  end
end

function s_CSM_BF_BattleFieldSystem:GetCurrentBattleField()
  return self.CurrentBattleField
end

function s_CSM_BF_BattleFieldSystem:GetCurrentAssetLoadHandle()
  return self.CurrentAssetLoadHandle or 0
end

function s_CSM_BF_BattleFieldSystem:GetAntiCheatDataByHandle(AssetLoadHandle)
  local Handle = AssetLoadHandle
  if nil == Handle or Handle <= 0 then
    Handle = self:GetCurrentAssetLoadHandle()
  end
  local Result = {}
  if nil ~= Handle and Handle > 0 then
    local EncryptedBinaries = UE.USPBattleFieldSystem.GetEncryptedBinariesByHandle_CPP(_SP.GetWorld(), Handle)
    if nil ~= EncryptedBinaries then
      for AttrID, BinaryData in pairs(EncryptedBinaries) do
        table.insert(Result, {id = AttrID, hash = BinaryData})
      end
    end
  end
  return Result
end

function s_CSM_BF_BattleFieldSystem:GetCurrentBattleFieldID()
  if self.CurrentBattleField ~= nil then
    return self.CurrentBattleField.BattleFieldID or -1
  elseif nil ~= self.PendingStartBattleFieldHandle then
    return self:GetBattleFieldIDByAssetLoadHandle(self.PendingStartBattleFieldHandle) or -1
  else
    local SyncBattleDataSystem = self.ParentSubModule:GetSubModuleSystem("SyncBattleDataSystem")
    if nil ~= SyncBattleDataSystem then
      return self:GetBattleFieldIDByAssetLoadHandle(SyncBattleDataSystem:GetPendingStartBattleFieldHandle()) or -1
    end
    return -1
  end
end

function s_CSM_BF_BattleFieldSystem:OnBattleHealthChanged(LastHealth, NowHealth, MaxHealth)
  if self.BattleHealthChangeDelegate ~= nil then
    self.BattleHealthChangeDelegate:Broadcast(LastHealth, NowHealth, MaxHealth)
  end
end

function s_CSM_BF_BattleFieldSystem:GetLastBattleLevelID()
  if self.LastBattleInfo ~= nil and nil ~= self.LastBattleInfo.BattleLevelID then
    return self.LastBattleInfo.BattleLevelID
  end
  return 0
end

function s_CSM_BF_BattleFieldSystem:GetLastBattleFieldType()
  if self.LastBattleInfo ~= nil and nil ~= self.LastBattleInfo.BattleFieldType then
    return self.LastBattleInfo.BattleFieldType
  end
  return nil
end

function s_CSM_BF_BattleFieldSystem:GetLastBattleFieldSubType()
  if self.LastBattleInfo ~= nil and nil ~= self.LastBattleInfo.BattleFieldSubType then
    return self.LastBattleInfo.BattleFieldSubType
  end
  return nil
end

function s_CSM_BF_BattleFieldSystem:GetAllBattleWaveMonster()
  _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:GetAllBattleWaveMonster is obsolete, should not call it")
  _SP.LogStack()
  return nil
end

function s_CSM_BF_BattleFieldSystem:GetLastDiedMonsterPosition()
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:GetLastDiedMonsterPosition()
  end
  return nil
end

function s_CSM_BF_BattleFieldSystem:GetLastEnterBattleConfigID()
  return self.EnterBattleConfigID
end

function s_CSM_BF_BattleFieldSystem:GetBattleFieldIDByAssetLoadHandle(AssetLoadHandle)
  if nil == AssetLoadHandle then
    return nil
  end
  local cachedBattleFieldID = self.BattleFieldHandleToID and self.BattleFieldHandleToID[AssetLoadHandle]
  if nil ~= cachedBattleFieldID then
    return cachedBattleFieldID
  end
  local battleFieldID = UE.USPBattleFieldSystem.GetBattleFieldIDByAssetLoadHandle_CPP(_SP.GetWorld(), AssetLoadHandle)
  if nil ~= battleFieldID and battleFieldID > 0 then
    self.BattleFieldHandleToID[AssetLoadHandle] = battleFieldID
  end
  return battleFieldID
end

function s_CSM_BF_BattleFieldSystem:LoadBattleFieldAssets(battleFieldID, LoadOneBattle, PreSpawnMonsterIDs, Tag, BattleType, BattlePlayID)
  Tag = Tag or "BattleFieldModule"
  if -1 == battleFieldID then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:LoadBattleFieldAssets BattleFieldID is -1, skip loading assets")
    return
  end
  if nil == LoadOneBattle then
    LoadOneBattle = true
  end
  if nil ~= self.UEBattleFieldSystem then
    local InAssetLoadHandle = self.UEBattleFieldSystem:GetLoadAssetsForBattleFieldHandle_Lua(battleFieldID, PreSpawnMonsterIDs or UE.TArray(0), LoadOneBattle, Tag, BattleType, BattlePlayID)
    if nil == InAssetLoadHandle or InAssetLoadHandle <= 0 then
      _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:LoadBattleFieldAssets Failed to get asset load handle for BattleFieldID: " .. tostring(battleFieldID))
      return nil
    end
    self:LoadBattleFieldAssetsInternal(battleFieldID, InAssetLoadHandle, Tag, BattleType, BattlePlayID, PreSpawnMonsterIDs)
    return InAssetLoadHandle
  else
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:LoadBattleFieldAssets UEBattleFieldSystem is nil, cannot load assets for BattleFieldID: " .. tostring(battleFieldID))
    return nil
  end
end

function s_CSM_BF_BattleFieldSystem:LoadBattleFieldAssetsInternal(battleFieldID, InAssetLoadHandle, Tag, BattleType, BattlePlayID, ExtraMonsterIDs)
  _SP.Logger.LogFormat("s_CSM_BF_BattleFieldSystem:LoadBattleFieldAssetsInternal BattleFieldID=%s, AssetLoadHandle=%s", tostring(battleFieldID), tostring(InAssetLoadHandle))
  if nil ~= InAssetLoadHandle and InAssetLoadHandle > 0 then
    self.BattleFieldHandleToID[InAssetLoadHandle] = battleFieldID
  end
  UE.USPBattleFieldSystem.LoadBattleFieldWithAssetHandle_CPP(_SP.GetWorld(), InAssetLoadHandle)
  if nil ~= self.ParentSubModule then
    local SyncBattleDataSystem = self.ParentSubModule:GetSubModuleSystem("SyncBattleDataSystem")
    if nil ~= SyncBattleDataSystem then
      SyncBattleDataSystem:RequestBattleData(InAssetLoadHandle, BattleType, BattlePlayID, ExtraMonsterIDs, Tag)
    end
  end
  self:_LoadBattleFieldAssets(battleFieldID, Tag)
end

function s_CSM_BF_BattleFieldSystem:_LoadBattleFieldAssets(BattleFieldID, InTag)
  local battle_filed_cfg = self.BattleFieldConfigMap[BattleFieldID]
  if nil ~= battle_filed_cfg and nil ~= battle_filed_cfg.BattleAudio and type(battle_filed_cfg.BattleAudio) == "table" then
    for _, audioID in ipairs(battle_filed_cfg.BattleAudio) do
      if audioID > 0 then
        _SP.AudioUtil.LoadAudioEventAssetAsync(audioID, InTag)
      end
    end
  end
end

function s_CSM_BF_BattleFieldSystem:IsBattleFieldAssetsLoaded(AssetLoadHandle)
  if not AssetLoadHandle or 0 == AssetLoadHandle then
    return false, false
  end
  local bIsLoaded = self.LoadedBattleFieldHandleSet ~= nil and self.LoadedBattleFieldHandleSet[AssetLoadHandle] == true
  local bIsLoading = false
  if nil ~= self.UEBattleFieldSystem then
    bIsLoading = self.UEBattleFieldSystem:IsBattleFieldAssetLoading(AssetLoadHandle)
  end
  return bIsLoaded, bIsLoading
end

function s_CSM_BF_BattleFieldSystem:UnloadBattleFieldAssets(AssetLoadHandle)
  if UE.USPBattleFieldSystem.TryUnloadBattleFieldWithAssetHandle_CPP(_SP.GetWorld(), AssetLoadHandle) then
    self:UnloadBattleFieldAssetsInternal(AssetLoadHandle)
  end
end

function s_CSM_BF_BattleFieldSystem:UnloadBattleFieldAssetsInternal(AssetLoadHandle)
  if self.LoadedBattleFieldHandleSet == nil or self.LoadedBattleFieldHandleSet[AssetLoadHandle] == nil then
    return
  end
  _SP.Logger.LogFormat("s_CSM_BF_BattleFieldSystem:UnloadBattleFieldAssets AssetLoadHandle=%s", tostring(AssetLoadHandle))
  local battleFieldID = self:GetBattleFieldIDByAssetLoadHandle(AssetLoadHandle)
  if nil ~= self.ParentSubModule then
    local SyncBattleDataSystem = self.ParentSubModule:GetSubModuleSystem("SyncBattleDataSystem")
    if nil ~= SyncBattleDataSystem then
      SyncBattleDataSystem:ReleaseBattleData(AssetLoadHandle)
    end
  end
  UE.USPBattleFieldSystem.UnloadBattleFieldWithAssetHandle_CPP(_SP.GetWorld(), AssetLoadHandle)
  self.LoadedBattleFieldHandleSet[AssetLoadHandle] = nil
  if nil ~= self.BattleFieldHandleToID then
    self.BattleFieldHandleToID[AssetLoadHandle] = nil
  end
  local battle_filed_cfg = nil ~= battleFieldID and self.BattleFieldConfigMap[battleFieldID] or nil
  if nil ~= battle_filed_cfg and nil ~= battle_filed_cfg.BattleAudio and type(battle_filed_cfg.BattleAudio) == "table" then
    for _, audioID in ipairs(battle_filed_cfg.BattleAudio) do
      if audioID > 0 then
        _SP.AudioUtil.ReleaseAudioEventAsset(audioID)
      end
    end
  end
end

function s_CSM_BF_BattleFieldSystem:SetEnterBattleConfigID(InEnterBattleConfigID)
  self.EnterBattleConfigID = InEnterBattleConfigID
  local EnterBattleConfig
  if InEnterBattleConfigID then
    local NPCEnterBattleConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCEnterBattleConfigTable)
    EnterBattleConfig = NPCEnterBattleConfigTable[InEnterBattleConfigID]
  end
  if nil == EnterBattleConfig then
    self.IsBigExitFight = false
  else
    local NPCExitBattleType = EnterBattleConfig.NPCExitBattleType
    if _SP.DataManager.DataEnumTypeConfig.NPCExitBattleType.Big == NPCExitBattleType then
      self.IsBigExitFight = true
    else
      self.IsBigExitFight = false
    end
  end
end

function s_CSM_BF_BattleFieldSystem:GetExitFightTime()
  local BattleFieldSystemConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleFieldSystemConfigTable, 1)
  if nil == BattleFieldSystemConfig then
    return 0
  end
  local battle_filed_cfg = self.BattleFieldConfigMap[self.BattleFieldID]
  if nil ~= battle_filed_cfg and (battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage1 or battle_filed_cfg.BattleSubType == _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage2) then
    return 0
  end
  if nil == self.IsBigExitFight or self.IsBigExitFight == false then
    return BattleFieldSystemConfig.LittleExitFightTime
  else
    return BattleFieldSystemConfig.BigExitFightTime
  end
end

function s_CSM_BF_BattleFieldSystem:GM_EnableStateAndTree(bEnable)
  if self.UEBattleFieldSystem ~= nil then
    self.UEBattleFieldSystem:DebugGM_EnableStateAndTree(bEnable)
  end
end

function s_CSM_BF_BattleFieldSystem:GetAllKilledMonsters()
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:GetAllKilledMonsters()
  end
end

function s_CSM_BF_BattleFieldSystem:GetMonsterNumOfCurrentBattleLevel()
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:GetMonsterNumOfCurrentBattleLevel()
  end
  return 0
end

function s_CSM_BF_BattleFieldSystem:GetKilledMonsterNumOfCurrentBattleLevel()
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:GetKilledMonsterNumOfCurrentBattleLevel()
  end
  return 0
end

function s_CSM_BF_BattleFieldSystem:GetMonsterNumOfCurrentBattleWave()
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:GetMonsterNumOfCurrentBattleWave()
  end
  return 0
end

function s_CSM_BF_BattleFieldSystem:GetKilledMonsterNumOfCurrentBattleWave()
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:GetKilledMonsterNumOfCurrentBattleWave()
  end
  return 0
end

function s_CSM_BF_BattleFieldSystem:GetBattleLevelIsRunning()
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:GetBattleLevelIsRunning()
  end
  return false
end

function s_CSM_BF_BattleFieldSystem:RequireBattleMonsterForPerformance(tbArchetypeID, tbTransform)
  if self.UEBattleFieldSystem ~= nil then
    local arrArchetypeID = UE.TArray(0)
    for _, id in ipairs(tbArchetypeID) do
      arrArchetypeID:Add(id)
    end
    local arrTransform = UE.TArray(UE.FTransform)
    for _, trans in ipairs(tbTransform) do
      arrTransform:Add(trans)
    end
    self.UEBattleFieldSystem:RequireBattleMonsterForPerformance(arrArchetypeID, arrTransform)
  end
end

function s_CSM_BF_BattleFieldSystem:FinishPerformanceInBattle()
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:FinishPerformanceInBattle()
  end
end

function s_CSM_BF_BattleFieldSystem:SetUniqueBattleID(InUniqueBattleID)
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:SetUniqueBattleID(InUniqueBattleID)
  end
end

function s_CSM_BF_BattleFieldSystem:GetUniqueBattleID()
  return UE.USPBattleFieldSystem.GetUniqueBattleID_CPP(_SP.GetWorld())
end

function s_CSM_BF_BattleFieldSystem:SetPlayID(InPlayID)
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:SetPlayID(InPlayID)
  end
end

function s_CSM_BF_BattleFieldSystem:GetPlayID()
  return UE.USPBattleFieldSystem.GetPlayID_CPP(_SP.GetWorld())
end

function s_CSM_BF_BattleFieldSystem:SetBattleAreaParam(battleAreaID, battleAreaParam)
  if self.UEBattleFieldSystem ~= nil then
    return self.UEBattleFieldSystem:SetBattleAreaParam(battleAreaID, -1, true, battleAreaParam)
  end
end

function s_CSM_BF_BattleFieldSystem:GetAffixListByBattleFieldID(InBattleFieldID)
  local battle_filed_cfg = self.BattleFieldConfigMap[InBattleFieldID]
  if battle_filed_cfg then
    return battle_filed_cfg.AffixIDList
  end
  return nil
end

function s_CSM_BF_BattleFieldSystem:AddBattleFieldConfigData(BattleFieldID, BattleFieldConfig)
  if nil == BattleFieldID or nil == BattleFieldConfig then
    _SP.Logger.LogWarn("s_CSM_BF_BattleFieldSystem:AddBattleFieldConfigData, BattleFieldID or BattleFieldConfig is nil")
    return
  end
  self.BattleFieldConfigMap[BattleFieldID] = BattleFieldConfig
  local AffixIDList = UE.TArray(0)
  if nil ~= BattleFieldConfig.AffixIDList then
    for i = 1, #BattleFieldConfig.AffixIDList do
      AffixIDList:Add(BattleFieldConfig.AffixIDList[i])
    end
  end
  local BattleFinishCondition = UE.FSPBattleFinishCondition()
  if nil ~= self.UEBattleFieldSystem then
    self.UEBattleFieldSystem:AddConfigData(BattleFieldConfig.ID, BattleFieldConfig.BattleType, BattleFieldConfig.BattleSubType, BattleFieldConfig.BattleMode, BattleFieldConfig.AITemplate, BattleFieldConfig.AITemplateParamID, BattleFieldConfig.DataAssetPath, BattleFieldConfig.WaveRule, BattleFieldConfig.SpawnDeviceGroupKey, BattleFieldConfig.GroupAI, BattleFieldConfig.SpecialID, AffixIDList, BattleFieldConfig.AttributeScaleID, BattleFieldConfig.MonsterLevelID, BattleFieldConfig.DistrictLevelEnabled > 0, BattleFinishCondition)
  end
end

function s_CSM_BF_BattleFieldSystem:PreSpawnMonsterToPool(MonsterIDs)
  if nil ~= MonsterIDs then
    local PreSpawnMonsterIDs = UE.TArray(0)
    if type(MonsterIDs) == "table" then
      for i, id in ipairs(MonsterIDs) do
        PreSpawnMonsterIDs:Add(id)
      end
    elseif type(MonsterIDs) == "number" then
      PreSpawnMonsterIDs:Add(MonsterIDs)
    end
    if nil ~= self.UEBattleFieldSystem then
      self.UEBattleFieldSystem:PreSpawnMonsterToPool(PreSpawnMonsterIDs)
    end
  end
end

function s_CSM_BF_BattleFieldSystem:ClearBattleFieldConfigData()
  self.BattleFieldConfigMap = {}
  if self.UEBattleFieldSystem ~= nil then
    self.UEBattleFieldSystem:ClearBattleFieldConfigData()
  end
end

function s_CSM_BF_BattleFieldSystem:IsStageBattleField(BattleFieldID)
  local config = self.BattleFieldConfigMap[BattleFieldID]
  if nil ~= config then
    return nil == config.BattleType or 0 == config.BattleType
  end
  return false
end

function s_CSM_BF_BattleFieldSystem:CachePlayerTeamPawnID(PlayerPawnIDs)
  if self.UEBattleFieldSystem ~= nil then
    local arrPlayerPawnID = UE.TArray(0)
    for _, pawnID in ipairs(PlayerPawnIDs) do
      arrPlayerPawnID:Add(pawnID)
    end
    self.UEBattleFieldSystem:CachePlayerTeamPawnID(arrPlayerPawnID)
  end
end

return s_CSM_BF_BattleFieldSystem
