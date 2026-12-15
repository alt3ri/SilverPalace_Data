local s_CSM_BS_BattleSuggestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BS_BattleSuggestSystem:OnConstruct()
end

function s_CSM_BS_BattleSuggestSystem:OnInitialize()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
end

function s_CSM_BS_BattleSuggestSystem:OnUnInitialize()
  self.PlayerDetailDataModule = nil
end

function s_CSM_BS_BattleSuggestSystem:GetBattleSuggestConfig(WorldLevel)
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleSuggest)
  if not ConfigTable then
    return nil
  end
  local TargetConfigID
  local TargetConfigWorldLevelMin = 0
  for _, Config in pairs(ConfigTable) do
    if WorldLevel >= Config.WorldLevelMin and (nil == TargetConfigID or TargetConfigWorldLevelMin < Config.WorldLevelMin) then
      TargetConfigID = Config.ID
      TargetConfigWorldLevelMin = Config.WorldLevelMin
    end
  end
  if TargetConfigID then
    local TargetConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleSuggest, TargetConfigID)
    return TargetConfig
  end
end

function s_CSM_BS_BattleSuggestSystem:_CalculateRatio(Value, BaseValue)
  if not BaseValue or BaseValue <= 0 then
    return self.SubModuleConfig.ScoreScale
  end
  return math.floor(math.min(Value / BaseValue, 1) * self.SubModuleConfig.ScoreScale)
end

function s_CSM_BS_BattleSuggestSystem:_AddModuleResult(Result, ModuleType, Completion)
  Completion = math.floor(Completion)
  Result.ModuleResultList[#Result.ModuleResultList + 1] = {
    ModuleType = ModuleType,
    Completion = Completion,
    DisplayCompletion = self:_CalculateDisplayCompletion(Completion)
  }
  _SP.Logger.LogFormat("[BattleSuggest] AddModuleResult: ModuleType=%s, Completion=%s, DisplayCompletion=%s", tostring(ModuleType), tostring(Completion), tostring(self:_CalculateDisplayCompletion(Completion)))
end

function s_CSM_BS_BattleSuggestSystem:_CalculateDisplayCompletion(Completion)
  return self.DisplayGuaranteedAmountConfig + (1 - self.DisplayGuaranteedAmountConfig / self.SubModuleConfig.ScoreScale) * Completion
end

function s_CSM_BS_BattleSuggestSystem:_CalculateHeroLevel(Result, TeamInstIDList, Config)
  local TotalLevel = 0
  local ValidSlotCount = 0
  for _, InstID in pairs(TeamInstIDList) do
    if InstID > 0 then
      ValidSlotCount = ValidSlotCount + 1
      TotalLevel = TotalLevel + self.PlayerDetailDataModule:GetCharacterLevel(InstID)
    end
  end
  if ValidSlotCount <= 0 then
    _SP.Logger.Log("[BattleSuggest] No valid slot, not show hero level")
    return
  end
  local PlayerAvgLevel = TotalLevel / ValidSlotCount
  local Completion = self:_CalculateRatio(PlayerAvgLevel, Config.HeroLevelMax)
  self:_AddModuleResult(Result, self.SubModuleConfig.ModuleType.HeroLevel, Completion)
end

function s_CSM_BS_BattleSuggestSystem:_CalculateWeapon(Result, TeamInstIDList, Config)
  local TotalCompletion = 0
  local ValidSlotCount = 0
  for _, InstID in ipairs(TeamInstIDList) do
    if InstID > 0 then
      ValidSlotCount = ValidSlotCount + 1
      local MotiveData = self.PlayerDetailDataModule:GetCharacterMotiveData(InstID)
      if MotiveData then
        local CharacterIdentity = self.PlayerDetailDataModule:GetCharacterIdentity(InstID)
        local FitRate = MotiveData.Identity == CharacterIdentity and self.SubModuleConfig.ScoreScale or Config.WeaponFitPenalty
        local BaseCompletion = self:_CalculateRatio(MotiveData.Level, Config.WeaponLevelMax)
        TotalCompletion = TotalCompletion + BaseCompletion * FitRate / self.SubModuleConfig.ScoreScale
      end
    end
  end
  if ValidSlotCount <= 0 then
    _SP.Logger.Log("[BattleSuggest] No valid slot, not show weapon")
    return
  end
  local MotiveAvgCompletion = TotalCompletion / ValidSlotCount
  self:_AddModuleResult(Result, self.SubModuleConfig.ModuleType.Weapon, MotiveAvgCompletion)
end

function s_CSM_BS_BattleSuggestSystem:_CalculateEquipment(Result, TeamInstIDList, Config)
  local EquipmentSlotCount = self.PlayerDetailDataModule:GetEquipmentSlotMax() or 1
  local ValidSlotCount = 0
  self.EquipCompletionCache = {}
  for _, InstID in ipairs(TeamInstIDList) do
    if InstID > 0 then
      ValidSlotCount = ValidSlotCount + 1
      local TotalEquipmentLevel = 0
      local TotalRefineLevel = 0
      local SuitActive = 0
      local CharacterEquipmentData = self.PlayerDetailDataModule:GetCharacterEquipmentData(InstID)
      if CharacterEquipmentData then
        for _, EquipmentData in pairs(CharacterEquipmentData.EquipmentDataMap) do
          if EquipmentData.IsMainEquipment then
            TotalEquipmentLevel = TotalEquipmentLevel + Config.EquipLevelMax
          else
            TotalEquipmentLevel = TotalEquipmentLevel + EquipmentData.Level
          end
          TotalRefineLevel = TotalRefineLevel + EquipmentData:GetTotalRefineLevel()
        end
        SuitActive = CharacterEquipmentData:IsAnySuitActive() and self.SubModuleConfig.ScoreScale or 0
      end
      local Completion = {
        Level = self:_CalculateRatio(TotalEquipmentLevel / EquipmentSlotCount, Config.EquipLevelMax),
        Refine = self:_CalculateRatio(TotalRefineLevel / EquipmentSlotCount, Config.EquipRefineMax),
        Suit = SuitActive
      }
      self.EquipCompletionCache[InstID] = Completion
    end
  end
  local EquipWeight = Config.EquipWeight
  local EquipWeightIndex = self.SubModuleConfig.EquipWeightIndex
  local TotalCompletion = 0
  for _, Completion in pairs(self.EquipCompletionCache) do
    TotalCompletion = TotalCompletion + (Completion.Level * EquipWeight[EquipWeightIndex.Level] + Completion.Suit * EquipWeight[EquipWeightIndex.Suit] + Completion.Refine * EquipWeight[EquipWeightIndex.Refine]) / self.SubModuleConfig.ScoreScale
  end
  if ValidSlotCount <= 0 then
    _SP.Logger.Log("[BattleSuggest] No valid slot, not show equipment")
    return
  end
  self:_AddModuleResult(Result, self.SubModuleConfig.ModuleType.Equipment, TotalCompletion / ValidSlotCount)
end

function s_CSM_BS_BattleSuggestSystem:_CalculateSkill(Result, TeamInstIDList, Config)
  local TotalCompletion = 0
  local ValidSlotCount = 0
  for _, InstID in ipairs(TeamInstIDList) do
    if InstID > 0 then
      ValidSlotCount = ValidSlotCount + 1
      local TalentNodeTotalLevel = self.PlayerDetailDataModule:GetTalentNodeTotalLevel(InstID, false)
      local MaxLevel = Config.SkillLevelMax
      local Completion = self:_CalculateRatio(TalentNodeTotalLevel, MaxLevel)
      TotalCompletion = TotalCompletion + Completion
    end
  end
  if ValidSlotCount <= 0 then
    _SP.Logger.Log("[BattleSuggest] No valid slot, not show skill")
    return
  end
  self:_AddModuleResult(Result, self.SubModuleConfig.ModuleType.Skill, TotalCompletion / ValidSlotCount)
end

function s_CSM_BS_BattleSuggestSystem:_CalculateWPTalent(Result, TeamInstIDList, Config)
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    local WantedPosterTalentModule = self:GetOtherSubModule("WantedPosterTalent")
    local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
    if WantedPosterTalentModule and WantedPosterGameplayModule then
      local WantedPosterEntryID = WantedPosterGameplayModule:GetWantedPosterID()
      local WantedPosterEntryConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, WantedPosterEntryID)
      if not WantedPosterEntryConfig then
        _SP.Logger.LogCfgError("P_WantedPosterEntryTable", WantedPosterEntryID, nil, "[BattleSuggest] WantedPosterConfig not found")
        return
      end
      local WantedPosterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, WantedPosterEntryConfig.WantedPosterID)
      if not WantedPosterConfig then
        _SP.Logger.LogCfgError("P_WantedPosterTable", WantedPosterEntryConfig.WantedPosterID, nil, "[BattleSuggest] WantedPosterConfig not found")
        return
      end
      local MaxNodeNum, ActivatedNodeNum = WantedPosterTalentModule:GetTalentNodeNum(WantedPosterConfig.TreeID)
      local Completion = self:_CalculateRatio(ActivatedNodeNum, MaxNodeNum)
      self:_AddModuleResult(Result, self.SubModuleConfig.ModuleType.WPTalent, Completion)
    end
  end
end

function s_CSM_BS_BattleSuggestSystem:GetBattleSuggestResult()
  if not self:IsNeedShowBattleSuggest() then
    return nil
  end
  local WorldLevel = _SP.NetWork:GetWorldLevelCur()
  local Config = self:GetBattleSuggestConfig(WorldLevel)
  if not Config then
    _SP.Logger.LogCfgError("C_BattleSuggest", WorldLevel, nil, "[BattleSuggest] Config not found for WorldLevel=%s", tostring(WorldLevel))
    return
  end
  _SP.Logger.LogFormat("[BattleSuggest] GetBattleSuggestResult: WorldLevel=%s, ConfigID=%s", tostring(WorldLevel), tostring(Config.ID))
  local ThresholdConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleSuggestThreshold, Config.ThresholdID)
  if not ThresholdConfig then
    _SP.Logger.LogCfgError("C_BattleSuggestThreshold", Config.ThresholdID, nil, "[BattleSuggest] Threshold config not found")
    return
  end
  self.DisplayGuaranteedAmountConfig = ThresholdConfig.DisplayGuaranteedAmount
  local TeamInstIDList = self.PlayerDetailDataModule:GetCurrentTeamInstIDList() or {}
  local Result = {
    ModuleResultList = {}
  }
  local CalculatorMap = self:_GetCalculatorMap()
  for _, ModuleType in ipairs(Config.ModuleEnableList) do
    local Calculator = CalculatorMap[ModuleType]
    if Calculator then
      Calculator(self, Result, TeamInstIDList, Config)
    end
  end
  return Result
end

function s_CSM_BS_BattleSuggestSystem:_GetCalculatorMap()
  local CalculatorMap = {
    [self.SubModuleConfig.ModuleType.HeroLevel] = self._CalculateHeroLevel,
    [self.SubModuleConfig.ModuleType.Weapon] = self._CalculateWeapon,
    [self.SubModuleConfig.ModuleType.Equipment] = self._CalculateEquipment,
    [self.SubModuleConfig.ModuleType.Skill] = self._CalculateSkill
  }
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    CalculatorMap[self.SubModuleConfig.ModuleType.WPTalent] = self._CalculateWPTalent
  end
  return CalculatorMap
end

function s_CSM_BS_BattleSuggestSystem:IsNeedShowBattleSuggest()
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("[BattleSuggest] PlayerDetailDataModule not found")
    return false
  end
  if self.PlayerDetailDataModule:IsTempTeam() then
    if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
      local DungeonModule = self:GetOtherSubModule("DungeonModule")
      if not DungeonModule then
        _SP.Logger.LogWarn("[BattleSuggest] ModuleType == _SP.CommonDefine.ModuleType.Dungeon but DungeonModule not found")
        return false
      end
      if DungeonModule:IsAbyssType() then
        _SP.Logger.Log("[BattleSuggest] Abyss, show battle suggest")
        return true
      end
      local DungeonID = DungeonModule:GetCurrentDungeonID()
      if not DungeonID then
        _SP.Logger.LogWarn("[BattleSuggest] DungeonID not found")
        return false
      end
      local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
      if not DungeonData then
        _SP.Logger.LogWarn("[BattleSuggest] DungeonData not found, DungeonID=%s", tostring(DungeonID))
        return false
      end
      local DungeonTypeInstData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonData.DungeonTypeID)
      if not DungeonTypeInstData then
        _SP.Logger.LogWarn("[BattleSuggest] DungeonTypeInstData not found, DungeonTypeID=%s", tostring(DungeonData.DungeonTypeID))
        return false
      end
      if DungeonTypeInstData.DungeonTeamType == _SP.DataManager.DataEnumTypeConfig.DungeonTeamType.ConfigTeam then
        _SP.Logger.LogFormat("[BattleSuggest] DungeonID=%s, DungeonTeamType is ConfigTeam, not show battle suggest", tostring(DungeonID))
        return false
      end
      _SP.Logger.LogFormat("[BattleSuggest] DungeonID=%s, show battle suggest", tostring(DungeonID))
      return true
    end
    if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
      _SP.Logger.Log("[BattleSuggest] WantedPoster, show battle suggest")
      return true
    end
    _SP.Logger.Log("[BattleSuggest] Temp team, not show battle suggest")
    return false
  end
  return true
end

return s_CSM_BS_BattleSuggestSystem
