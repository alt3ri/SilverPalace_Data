local SM_Common_PlayerDetailData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PlayerDetailData.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PlayerDetailData/SMC_Common_PlayerDetailData"):New()
SM_Common_PlayerDetailData.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PlayerDetailData/SL_Common_PlayerDetailData"):New()

function SM_Common_PlayerDetailData:OnConstruct(MainModuleConfig)
  self.CharacterDataClass = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/CharacterData")
  self.CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource
  self.CharacterOutsideAttribute = self:GetSubModuleSystem("CharacterOutsideAttribute")
  self.CharacterDataSystem = self:GetSubModuleSystem("CharacterData")
  self.CharacterPreviewDataSystem = self:GetSubModuleSystem("CharacterPreviewData")
  self.CharacterTempDataSystem = self:GetSubModuleSystem("CharacterTempData")
  self.OverrideDataSystem = self:GetSubModuleSystem("OverrideData")
  self.EquipmentDataSystem = self:GetSubModuleSystem("EquipmentData")
  self.GuideBookData = self:GetSubModuleSystem("GuideBookData")
  self.OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
  self.TeamDataSystem = self:GetOtherSubModule("TeamData")
  self.AutoFightTeam = self:GetSubModuleSystem("AutoFightTeam")
end

function SM_Common_PlayerDetailData:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("============>SM_Common_PlayerDetailData:OnInitialize")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.RedDotUI = self:GetOtherSubModule("RedDotUI")
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    local TeamData = self:GetSubModuleSystem("TeamData")
    local OverrideCharacterIDs = MainModuleConfig.OverrideDefaultCharacterIDList
    if type(OverrideCharacterIDs) == "table" and #OverrideCharacterIDs > 0 then
      TeamData:Debug_SetLocalTeamCharacterIDList(OverrideCharacterIDs)
      _SP.Logger.Log("SM_Common_PlayerDetailData:OverrideDefaultCharacterIDList: " .. table.concat(OverrideCharacterIDs, ","))
    elseif MainModuleConfig.OverrideDefaultCharacterNum ~= nil then
      TeamData:Debug_SetLocalTeamCharacterNum(MainModuleConfig.OverrideDefaultCharacterNum)
      _SP.Logger.Log("SM_Common_PlayerDetailData:OverrideDefaultCharacterNum: " .. MainModuleConfig.OverrideDefaultCharacterNum)
    end
  end
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "PlayerDetailDataModule")
end

function SM_Common_PlayerDetailData:OnSubModuleActive(WaitingList)
  self:TryPlayLoginEnterBigWorldConversionAudio()
end

function SM_Common_PlayerDetailData:TryPlayLoginEnterBigWorldConversionAudio()
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.BigWorld then
    return
  end
  local CurrentSwitcher = _SP.SceneManager and _SP.SceneManager.CurrentSwitcher
  local LoadingInfo = CurrentSwitcher and CurrentSwitcher.LoadingInfo
  local FromModule = LoadingInfo and LoadingInfo.FromModule
  if FromModule ~= _SP.CommonDefine.ModuleType.LoginV1 then
    return
  end
  local CharacterID = 0
  local CurrentCharacterData = self:GetCurrentCharacterData()
  if nil ~= CurrentCharacterData then
    CharacterID = CurrentCharacterData.character_id or 0
  end
  _SP.Logger.Log(string.format("SM_Common_PlayerDetailData:TryPlayLoginEnterBigWorldConversionAudio, CharacterID=%s EventID=%s FromModule=%s", tostring(CharacterID), tostring(self.SubModuleConfig.EnterBigWorldAudio), tostring(FromModule)))
  _SP.AudioUtil.PlayConversionAudioAt2DAsync(CharacterID, self.SubModuleConfig.EnterBigWorldAudio)
end

function SM_Common_PlayerDetailData:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_PlayerDetailData:NeedAutoTickSystem()
  return true
end

function SM_Common_PlayerDetailData:GetCharacterPublicConfig(character_id, try)
  return self.CharacterDataSystem:GetCharacterPublicConfig(character_id, try)
end

function SM_Common_PlayerDetailData:GetCharacterClientConfig(character_id, try)
  return self.CharacterDataSystem:GetCharacterClientConfig(character_id, try)
end

function SM_Common_PlayerDetailData:GetCharacterBodySize(character_id, try)
  return self.CharacterDataSystem:GetCharacterBodySize(character_id, try)
end

function SM_Common_PlayerDetailData:GetBodySizeHeight(body_size, try)
  return self.CharacterDataSystem:GetBodySizeHeight(body_size, try)
end

function SM_Common_PlayerDetailData:GetCharacterHeight(character_id, try)
  return self.CharacterDataSystem:GetCharacterHeight(character_id, try)
end

function SM_Common_PlayerDetailData:GetCharacterUnlockGainItems(item_id, out_item_id_list)
  return self.CharacterDataSystem:GetCharacterUnlockGainItems(item_id, out_item_id_list)
end

function SM_Common_PlayerDetailData:GuessCharacterDataSource(id)
  if self.CharacterDataSystem:HasCharacter(id) then
    return self.CharacterDataSource.Server
  elseif self.CharacterTempDataSystem:HasCharacterData(id) then
    return self.CharacterDataSource.Trial
  elseif self.AutoFightTeam and self.AutoFightTeam:HasCharacterByInstID(id) then
    return self.CharacterDataSource.AutoFight
  elseif self.CharacterDataClass.IsValidCharacterID(id) then
    return self.CharacterDataSource.Preview
  else
    return nil
  end
end

function SM_Common_PlayerDetailData:GetCharacterData(inst_id, data_source, try, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data then
    return aggregate_data.character_data
  end
  if data_source == self.CharacterDataSource.Override then
    data_source = self.CharacterDataSource.Server
  end
  if nil == data_source then
    data_source = self:GuessCharacterDataSource(inst_id)
    if nil == data_source then
      return nil
    end
  end
  local character_data
  if data_source == self.CharacterDataSource.Server then
    character_data = self.CharacterDataSystem:GetCharacterBaseInfo(inst_id)
  elseif data_source == self.CharacterDataSource.Preview then
    character_data = self.CharacterPreviewDataSystem:GetCharacterData(inst_id)
  elseif data_source == self.CharacterDataSource.Trial then
    character_data = self.CharacterTempDataSystem:GetCharacterData(inst_id)
  elseif data_source == self.CharacterDataSource.AutoFight and self.AutoFightTeam then
    character_data = self.AutoFightTeam:GetCharacterData(inst_id)
  else
    if not try then
      _SP.Logger.LogWarn("SM_Common_PlayerDetailData:GetCharacterData: Unsupported character data source = %s !", tostring(data_source))
    end
    return nil
  end
  if nil == character_data and not try then
    _SP.Logger.LogWarn("SM_Common_PlayerDetailData:GetCharacterData: CharacterData not found by inst_id = %s and data_source = %s", tostring(inst_id), tostring(data_source))
  end
  return character_data
end

function SM_Common_PlayerDetailData:GetCharacterDataByTID(character_id, data_source, try, override_source)
  local has_valid_override_source = self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsValidCharacterOverrideSource(override_source)
  if nil == data_source or data_source == self.CharacterDataSource.Override or has_valid_override_source then
    local formal_character_data = self.CharacterDataSystem:GetCharacterDataByTID(character_id, true)
    local aggregate_data = nil ~= formal_character_data and self:ResolveCharacterOverrideData(formal_character_data.inst_id, data_source, override_source) or nil
    if nil ~= aggregate_data then
      return aggregate_data.character_data
    end
    if nil == data_source or data_source == self.CharacterDataSource.Override then
      data_source = self.CharacterDataSource.Server
    end
  end
  if data_source == self.CharacterDataSource.Server then
    return self.CharacterDataSystem:GetCharacterDataByTID(character_id, try)
  elseif data_source == self.CharacterDataSource.Preview then
    return self.CharacterPreviewDataSystem:GetCharacterData(character_id)
  elseif data_source == self.CharacterDataSource.Trial then
    return self.CharacterTempDataSystem:GetCharacterDataByTID(character_id, try)
  elseif data_source == self.CharacterDataSource.AutoFight and self.AutoFightTeam then
    return self.AutoFightTeam:GetCharacterDataByTID(character_id, try)
  else
    _SP.Logger.LogWarn("SM_Common_PlayerDetailData:GetCharacterDataByTID: Unsupported character data source = %s !", tostring(data_source))
    return nil
  end
end

function SM_Common_PlayerDetailData:GetCharacterDataMap(data_source, out_character_data_map)
  if nil == data_source or data_source == self.CharacterDataSource.Server then
    return self.CharacterDataSystem:GetCharacterList()
  elseif data_source == self.CharacterDataSource.Override then
    return nil ~= self.OverrideDataSystem and self.OverrideDataSystem:GetOverrideCharacterDataMap(out_character_data_map) or out_character_data_map or {}
  elseif data_source == self.CharacterDataSource.Trial then
    return self.CharacterTempDataSystem:GetCharacterDataMap()
  elseif data_source == self.CharacterDataSource.AutoFight and self.AutoFightTeam then
    return self.AutoFightTeam:GetCharacterDataMap()
  elseif data_source == self.CharacterDataSource.Preview then
    return nil
  else
    _SP.Logger.LogWarn("SM_Common_PlayerDetailData:GetCharacterDataMap: Unsupported character data source = %s !", tostring(data_source))
    return nil
  end
end

function SM_Common_PlayerDetailData:GetCharacterPreviewData(character_id, level)
  return self.CharacterPreviewDataSystem:GetCharacterData(character_id, level)
end

function SM_Common_PlayerDetailData:FindCharacterData(data_source, character_id)
  local character_data_list = {}
  local character_data_map = self:GetCharacterDataMap(data_source)
  if nil == character_data_map then
    return character_data_list
  end
  for _, character_data in pairs(character_data_map) do
    if character_data.character_id == character_id then
      character_data_list[#character_data_list + 1] = character_data
    end
  end
  return character_data_list
end

function SM_Common_PlayerDetailData:GetSortedCharacterList(data_source, entry_type, team_index)
  if nil == data_source or data_source == self.CharacterDataSource.Server then
    return self.CharacterDataSystem:GetSortedCharacterList(entry_type, team_index)
  elseif data_source == self.CharacterDataSource.Trial then
    return self.CharacterTempDataSystem:GetSortedCharacterList(entry_type, team_index)
  elseif data_source == self.CharacterDataSource.AutoFight and self.AutoFightTeam then
    return self.AutoFightTeam:GetSortedCharacterList(entry_type, team_index)
  elseif data_source == self.CharacterDataSource.Preview then
    return nil
  else
    _SP.Logger.LogWarn("SM_Common_PlayerDetailData:GetSortedCharacterList: Unsupported character data source = %s !", tostring(data_source))
    return nil
  end
end

function SM_Common_PlayerDetailData:GetCurrentCharacterData()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  return nil ~= RoleManagerModule and self:GetCharacterData(RoleManagerModule:GetCurrentCharacterInstID()) or nil
end

function SM_Common_PlayerDetailData:IsCharacterUnlock(inst_id)
  return self.CharacterDataSystem:HasCharacter(inst_id)
end

function SM_Common_PlayerDetailData:IsCharacterUnlockByCharacterID(character_id)
  return self.CharacterDataSystem:GetCharacterDataByTID(character_id, true) ~= nil
end

function SM_Common_PlayerDetailData:GetCharacterUnlockCount()
  return self.CharacterDataSystem:GetCharacterUnlockCount()
end

function SM_Common_PlayerDetailData:IsCharacterCanUse(inst_id)
  return self.CharacterDataSystem:HasCharacter(inst_id) or self.CharacterTempDataSystem:HasCharacterData(inst_id)
end

function SM_Common_PlayerDetailData:IsCharacterCanUseByCharacterID(character_id, data_source)
  return self:GetCharacterDataByTID(character_id, data_source, true) ~= nil
end

function SM_Common_PlayerDetailData:GetMainCharacterID_Male()
  return self.CharacterDataClass.MAIN_CHARACTER_ID_MALE
end

function SM_Common_PlayerDetailData:GetMainCharacterID_Female()
  return self.CharacterDataClass.MAIN_CHARACTER_ID_FEMALE
end

function SM_Common_PlayerDetailData:GetCurrentMainCharacterID()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  return nil ~= PlayerInfo and PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE and self:GetMainCharacterID_Male() or self:GetMainCharacterID_Female()
end

function SM_Common_PlayerDetailData:GetCurrentFamilyCharacterID()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  return nil ~= PlayerInfo and PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE and self:GetMainCharacterID_Female() or self:GetMainCharacterID_Male()
end

function SM_Common_PlayerDetailData:IsMainCharacterID(character_id)
  return character_id == self:GetMainCharacterID_Male() or character_id == self:GetMainCharacterID_Female()
end

function SM_Common_PlayerDetailData:IsMainCharacterInstID(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and character_data.character_id == self:GetCurrentMainCharacterID()
end

function SM_Common_PlayerDetailData:GetCharacterIDByInstID(inst_id, data_source, try)
  local character_data = self:GetCharacterData(inst_id, data_source, try)
  return nil ~= character_data and character_data.character_id or 0
end

function SM_Common_PlayerDetailData:GetCharacterIDListByInstIDList(inst_id_list, data_source, try)
  local character_id_list = {}
  for _, inst_id in ipairs(inst_id_list) do
    local character_data = self:GetCharacterData(inst_id, data_source)
    if nil ~= character_data then
      character_id_list[#character_id_list + 1] = character_data.character_id
    elseif not try then
      _SP.Logger.LogWarn("SM_Common_PlayerDetailData:GetCharacterIDListByInstIDList: Character data not found by inst id = %s", tostring(inst_id))
    end
  end
  return character_id_list
end

function SM_Common_PlayerDetailData:GetInstIDToCharacterIDMap(inst_id_list, data_source, try)
  local inst_id_to_character_id = {}
  for _, inst_id in ipairs(inst_id_list) do
    local character_data = self:GetCharacterData(inst_id, data_source)
    if nil ~= character_data then
      inst_id_to_character_id[inst_id] = character_data.character_id
    elseif not try then
      _SP.Logger.LogWarn("SM_Common_PlayerDetailData:GetInstIDToCharacterIDMap: Character data not found by inst id = %s", tostring(inst_id))
    end
  end
  return inst_id_to_character_id
end

function SM_Common_PlayerDetailData:GetInstIDByCharacterID(character_id, data_source, try)
  if nil == data_source or data_source == self.CharacterDataSource.Server then
    return self.CharacterDataSystem:GetInstIDByCharacterID(character_id, try)
  elseif data_source == self.CharacterDataSource.Preview then
    return character_id
  elseif data_source == self.CharacterDataSource.Trial then
    return self.CharacterTempDataSystem:GetInstIDByCharacterID(character_id, try)
  elseif data_source == self.CharacterDataSource.AutoFight and self.AutoFightTeam then
    return self.AutoFightTeam:GetInstIDByCharacterID(character_id, try)
  else
    _SP.Logger.LogWarn("SM_Common_PlayerDetailData:GetInstIDByCharacterID: Unsupported character data source = %s !", tostring(data_source))
    return 0
  end
end

function SM_Common_PlayerDetailData:GetCharacterFixedAttributeID(inst_id, data_source)
  local character_data = self:GetCharacterData(inst_id, data_source)
  return nil ~= character_data and character_data.Fixed_Attribute_Id or 0
end

function SM_Common_PlayerDetailData:GetCharacterExp(inst_id, data_source)
  local character_data = self:GetCharacterData(inst_id, data_source)
  return nil ~= character_data and character_data.exp or self.CharacterDataClass.MIN_EXP
end

function SM_Common_PlayerDetailData:GetCharacterMaxExp(inst_id, data_source)
  local character_data = self:GetCharacterData(inst_id, data_source)
  return nil ~= character_data and self:GetCharacterMaxExpFromTable(character_data.character_id, character_data.level) or self.CharacterDataClass.MIN_EXP
end

function SM_Common_PlayerDetailData:GetCharacterMaxExpFromTable(character_id, level)
  return self.CharacterDataSystem:GetMaxExpFromTable(character_id, level)
end

function SM_Common_PlayerDetailData:GetCharacterLevel(inst_id, data_source, override_source)
  local character_data = self:GetCharacterData(inst_id, data_source, nil, override_source)
  return nil ~= character_data and character_data.level or self.CharacterDataClass.MIN_LEVEL
end

function SM_Common_PlayerDetailData:GetCharacterMotiveUniqueID(inst_id, data_source, override_source)
  local character_data = self:GetCharacterData(inst_id, data_source, nil, override_source)
  return nil ~= character_data and character_data.motive_uniq_id or 0
end

function SM_Common_PlayerDetailData:GetCharacterMaxLevel(inst_id)
  return self.CharacterDataSystem:GetMaxLevel(inst_id) or self.CharacterDataClass.MIN_LEVEL
end

function SM_Common_PlayerDetailData:GetCharacterCurrentMaxLevel(inst_id)
  return self.CharacterDataSystem:GetCurrentMaxLevel(inst_id) or self.CharacterDataClass.MIN_LEVEL
end

function SM_Common_PlayerDetailData:GetCharacterAutoMatchExpItem(inst_id)
  local cost_item_list, spill_exp = self.CharacterDataSystem:GetAutoMatchExpItem(inst_id)
  return cost_item_list, spill_exp
end

function SM_Common_PlayerDetailData:GetCharacterAutoMatchExpItemFromTable(character_id, exp, level, level_max)
  local cost_item_list, spill_exp = self.CharacterDataSystem:GetAutoMatchExpItemFromTable(character_id, exp, level, level_max)
  return cost_item_list, spill_exp
end

function SM_Common_PlayerDetailData:GetCharacterDestLevelByExpItem(inst_id, cost_item_list)
  local total_exp, currency_count, dest_level, dest_exp = self.CharacterDataSystem:GetDestLevelByExpItem(inst_id, cost_item_list)
  return total_exp, currency_count, dest_level, dest_exp
end

function SM_Common_PlayerDetailData:GetCharacterExpItemList()
  return self.CharacterDataSystem:GetExpItemList()
end

function SM_Common_PlayerDetailData:GetCharacterLevelUpMoneyCostFromTable(character_id, from_level, to_level)
  return self.CharacterDataSystem:GetLevelUpMoneyCostFromTable(character_id, from_level, to_level)
end

function SM_Common_PlayerDetailData:Request_CharacterLevelUp(inst_id, cost_item_list, local_resp)
  self.CharacterDataSystem:Request_LevelUp(inst_id, cost_item_list, local_resp)
end

function SM_Common_PlayerDetailData:Request_CharacterBreakUp(inst_id, local_resp)
  self.CharacterDataSystem:Request_BreakUp(inst_id, local_resp)
end

function SM_Common_PlayerDetailData:Request_CharacterBreakRewardClaim(inst_id, break_lv, local_resp)
  _SP.Logger.LogWithGFrameNumber("SM_Common_PlayerDetailData:Request_CharacterBreakRewardClaim: inst_id = %s, break_lv = %s", tostring(inst_id), tostring(break_lv))
  return self.CharacterDataSystem:Request_BreakRewardClaim(inst_id, break_lv, local_resp)
end

function SM_Common_PlayerDetailData:GetCharacterDestLevelByExpItemFromTable(character_id, exp, level, level_max, cost_item_list)
  local total_exp, currency_count, dest_level, dest_exp = self.CharacterDataSystem:GetDestLevelByExpItemFromTable(character_id, exp, level, level_max, cost_item_list)
  return total_exp, currency_count, dest_level, dest_exp
end

function SM_Common_PlayerDetailData:GetCharacterAttributesWhenLevelUp(inst_id, level)
  return self.CharacterDataSystem:GetAttributesWhenLevelUp(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterAttributesIncreaseWhenLevelUp(inst_id, level_to, level_from, changed_only)
  return self.CharacterDataSystem:GetAttributesIncreaseWhenLevelUp(inst_id, level_to, level_from, changed_only)
end

function SM_Common_PlayerDetailData:GetCharacterBreakUpTemplateID(inst_id, data_source)
  return self:GetCharacterBreakUpTemplateIDFromTable(self:GetCharacterIDByInstID(inst_id, data_source))
end

function SM_Common_PlayerDetailData:GetCharacterBreakUpTemplateIDFromTable(character_id)
  return self.CharacterDataSystem:GetBreakUpTemplateIDFromTable(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterBreakLevel(inst_id, data_source, override_source)
  local character_data = self:GetCharacterData(inst_id, data_source, nil, override_source)
  return nil ~= character_data and character_data.break_level or self.CharacterDataClass.MIN_BREAK_LEVEL
end

function SM_Common_PlayerDetailData:GetCharacterMinBreakLevel()
  return self.CharacterDataClass.MIN_BREAK_LEVEL
end

function SM_Common_PlayerDetailData:GetCharacterMaxBreakLevel(inst_id, data_source)
  local character_data = self:GetCharacterData(inst_id, data_source)
  return nil ~= character_data and self:GetCharacterMaxBreakLevelFromTable(character_data.character_id) or self.CharacterDataClass.MIN_BREAK_LEVEL
end

function SM_Common_PlayerDetailData:GetCharacterMaxBreakLevelFromTable(character_id)
  return self.CharacterDataSystem:GetMaxBreakLevelFromTable(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterBreakNeedWorldLevel(inst_id, data_source)
  local character_data = self:GetCharacterData(inst_id, data_source)
  return nil ~= character_data and self:GetCharacterBreakNeedWorldLevelFromTable(character_data.character_id, character_data.break_level) or math.huge
end

function SM_Common_PlayerDetailData:GetCharacterBreakNeedWorldLevelFromTable(character_id, break_level)
  return self.CharacterDataSystem:GetBreakNeedWorldLevelFromTable(character_id, break_level)
end

function SM_Common_PlayerDetailData:GetCharacterBreakUpCost(inst_id, data_source)
  local character_data = self:GetCharacterData(inst_id, data_source)
  if nil == character_data then
    return nil, nil
  end
  local cost_items, cost_currency = self:GetCharacterBreakUpCostFromTable(character_data.character_id, character_data.break_level)
  return cost_items, cost_currency
end

function SM_Common_PlayerDetailData:GetCharacterBreakUpCostFromTable(character_id, break_level)
  local cost_items, cost_currency = self.CharacterDataSystem:GetBreakUpCostFromTable(character_id, break_level)
  return cost_items, cost_currency
end

function SM_Common_PlayerDetailData:GetCharacterBreakUpAwardFromTable(character_id, break_level)
  return self.CharacterDataSystem:GetBreakUpAwardFromTable(character_id, break_level)
end

function SM_Common_PlayerDetailData:GetCharacterAttributesIncreaseWhenBreakUp(inst_id, data_source, changed_only)
  local character_data = self:GetCharacterData(inst_id, data_source)
  return nil ~= character_data and self:GetCharacterAttributesIncreaseWhenBreakUpFromTable(character_data.character_id, character_data.level, character_data.break_level, character_data.break_level + 1, changed_only) or nil
end

function SM_Common_PlayerDetailData:GetCharacterAttributesIncreaseWhenBreakUpFromTable(character_id, level, break_level_from, break_level_to, changed_only)
  return self.CharacterDataSystem:GetAttributesIncreaseWhenBreakUpFromTable(character_id, level, break_level_from, break_level_to, changed_only)
end

function SM_Common_PlayerDetailData:IsCharacterNeedBreak(inst_id)
  return self.CharacterDataSystem:IsNeedBreak(inst_id)
end

function SM_Common_PlayerDetailData:IsCharacterReachBreakWorldLevel(inst_id)
  return self.CharacterDataSystem:IsReachBreakWorldLevel(inst_id)
end

function SM_Common_PlayerDetailData:IsCharacterBreakCostEnough(inst_id)
  return self.CharacterDataSystem:IsBreakCostEnough(inst_id)
end

function SM_Common_PlayerDetailData:IsCharacterCanBreak(inst_id)
  return self.CharacterDataSystem:IsCanBreak(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterBreakAudioID(inst_id)
  return self.CharacterDataSystem:GetBreakAudioID(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterBreakAudioIDFromTable(character_id, break_level)
  return self.CharacterDataSystem:GetBreakAudioIDFromTable(character_id, break_level)
end

function SM_Common_PlayerDetailData:IsCharacterBreakRewardClaimed(inst_id, break_lv)
  return self.CharacterDataSystem:IsBreakRewardClaimed(inst_id, break_lv)
end

function SM_Common_PlayerDetailData:GetCharacterCurrentHp(inst_id)
  return self.CharacterOutsideAttribute:GetCharacterOutsideAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.HP)
end

function SM_Common_PlayerDetailData:GetCharacterMaxHp(inst_id)
  return self.CharacterOutsideAttribute:GetCharacterOutsideAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP)
end

function SM_Common_PlayerDetailData:SetCharacterHPPercentage(inst_id, hp_percent)
  self.CharacterDataSystem:SetCharacterHPPercentage(inst_id, hp_percent)
end

function SM_Common_PlayerDetailData:GetCharacterCurrentPermanentLiquid(inst_id)
  return self.CharacterOutsideAttribute:GetCharacterOutsideAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID)
end

function SM_Common_PlayerDetailData:GetCharacterMaxPermanentLiquid(inst_id)
  return self.CharacterOutsideAttribute:GetCharacterOutsideAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID_MAX)
end

function SM_Common_PlayerDetailData:SetCharacterPermanentLiquidPercentage(inst_id, permanent_liquid_percent)
  self.CharacterDataSystem:SetCharacterPermanentLiquidPercentage(inst_id, permanent_liquid_percent)
end

function SM_Common_PlayerDetailData:SetCharacterHPAndPermanentLiquid(inst_id, hp_percent, permanent_liquid_percent)
  self.CharacterDataSystem:SetCharacterHPPercentage(inst_id, hp_percent)
  self.CharacterDataSystem:SetCharacterPermanentLiquidPercentage(inst_id, permanent_liquid_percent)
end

function SM_Common_PlayerDetailData:IsCharacterNeedHeal(inst_id)
  return self.CharacterDataSystem:IsCharacterNeedHeal(inst_id)
end

function SM_Common_PlayerDetailData:IsAnyCharacterNeedHeal()
  return self.CharacterDataSystem:IsAnyCharacterNeedHeal()
end

function SM_Common_PlayerDetailData:TryHealAllCharacter()
  return self.CharacterDataSystem:TryHealAllCharacter()
end

function SM_Common_PlayerDetailData:GetCharacterMotiveUniqueIDMap()
  return self.CharacterDataSystem:GetCharacterMotiveUniqueIDMap()
end

function SM_Common_PlayerDetailData:Request_CharacterChangeSkin(inst_id, skin_id, track_action_id)
  return self.CharacterDataSystem:Request_ChangeSkin(inst_id, skin_id, track_action_id)
end

function SM_Common_PlayerDetailData:GetCharacterSkinConfig(skin_id, try)
  return self.CharacterDataSystem:GetSkinConfig(skin_id, try)
end

function SM_Common_PlayerDetailData:GetCharacterDefaultSkinID(character_id)
  return self.CharacterDataSystem:GetCharacterDefaultSkinID(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterPawnSkinID(skin_id)
  return self.CharacterDataSystem:GetCharacterPawnSkinID(skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterAffinityPlotID(character_id, skin_id)
  return self.CharacterDataSystem:GetCharacterAffinityPlotID(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetUnlockedCharacterAffinityPlotID(inst_id)
  return self.CharacterDataSystem:GetUnlockedCharacterAffinityPlotID(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterSkinCharacterID(skin_id)
  return self.CharacterDataSystem:GetSkinCharacterID(skin_id)
end

function SM_Common_PlayerDetailData:GetSkinIDByPawnSkinID(pawn_skin_id)
  return self.CharacterDataSystem:GetSkinIDByPawnSkinID(pawn_skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterIDByPawnSkinID(pawn_skin_id)
  return self.CharacterDataSystem:GetCharacterIDByPawnSkinID(pawn_skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterSkinName(character_id, skin_id)
  return self.CharacterDataSystem:GetSkinName(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterSkinDesc(character_id, skin_id)
  return self.CharacterDataSystem:GetSkinDesc(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterSkinUnlockItemID(skin_id)
  return self.CharacterDataSystem:GetSkinUnlockItemID(skin_id)
end

function SM_Common_PlayerDetailData:GetSkinIDByUnlockItemID(item_id)
  return self.CharacterDataSystem:GetSkinIDByUnlockItemID(item_id)
end

function SM_Common_PlayerDetailData:GetCharacterSkinUnlockMoviePath(skin_id)
  return self.CharacterDataSystem:GetSkinUnlockMoviePath(skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterSkinUnlockIllustrationPath(skin_id)
  return self.CharacterDataSystem:GetSkinUnlockIllustrationPath(skin_id)
end

function SM_Common_PlayerDetailData:IsCharacterSkinUnlocked(skin_id)
  return self.CharacterDataSystem:IsSkinUnlocked(skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterCurrentSkinID(inst_id, data_source)
  local character_data = self:GetCharacterData(inst_id, data_source)
  return nil ~= character_data and character_data:GetSkinID() or 0
end

function SM_Common_PlayerDetailData:GetCharacterCurrentPawnSkinID(inst_id, data_source)
  return self.CharacterDataSystem:GetCharacterPawnSkinID(self:GetCharacterCurrentSkinID(inst_id, data_source))
end

function SM_Common_PlayerDetailData:GetCharacterSkinIDList(inst_id, unlocked_only, out_skin_id_list)
  return self.CharacterDataSystem:GetCharacterSkinIDList(inst_id, unlocked_only, out_skin_id_list)
end

function SM_Common_PlayerDetailData:GetCharacterSkinIDListFromTable(character_id, unlocked_only, out_skin_id_list)
  return self.CharacterDataSystem:GetCharacterSkinIDListFromTable(character_id, unlocked_only, out_skin_id_list)
end

function SM_Common_PlayerDetailData:GetSwitchCharacterSequenceID(inst_id, training_func)
  return self.CharacterDataSystem:GetSwitchCharacterSequenceID(inst_id, training_func)
end

function SM_Common_PlayerDetailData:GetSwitchCharacterSequenceIDByCharacterID(character_id, training_func, skin_id)
  return self.CharacterDataSystem:GetSwitchCharacterSequenceIDByCharacterID(character_id, training_func, skin_id)
end

function SM_Common_PlayerDetailData:GetSwitchFunctionSequenceID(inst_id, training_func_from, training_func_to)
  return self.CharacterDataSystem:GetSwitchFunctionSequenceID(inst_id, training_func_from, training_func_to)
end

function SM_Common_PlayerDetailData:GetSwitchFunctionSequenceIDByCharacterID(character_id, training_func_from, training_func_to, skin_id)
  return self.CharacterDataSystem:GetSwitchFunctionSequenceIDByCharacterID(character_id, training_func_from, training_func_to, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterFilterMap(entry_type)
  local element_map, identity_map = self.CharacterDataSystem:GetFilterMap(entry_type)
  return element_map, identity_map
end

function SM_Common_PlayerDetailData:SetCharacterFilterMap(entry_type, element_map, identity_map)
  self.CharacterDataSystem:SetFilterMap(entry_type, element_map, identity_map)
end

function SM_Common_PlayerDetailData:HasCharacterFilterMap(entry_type)
  return self.CharacterDataSystem:HasFilterMap(entry_type)
end

function SM_Common_PlayerDetailData:ResetCharacterFilterMap(entry_type)
  self.CharacterDataSystem:ResetFilterMap(entry_type)
end

function SM_Common_PlayerDetailData:MakeCharacterFilter(entry_type, team_index)
  return self.CharacterDataSystem:MakeFilter(entry_type, team_index)
end

function SM_Common_PlayerDetailData:MakeCharacterFilter_TmpTeam(entry_type, team_index, team_type)
  return self.CharacterDataSystem:MakeFilter_TmpTeam(entry_type, team_index, team_type)
end

function SM_Common_PlayerDetailData:MakeCharacterFilter_Affinity(entry_type)
  return self.CharacterDataSystem:MakeFilter_Affinity(entry_type)
end

function SM_Common_PlayerDetailData:GetCharacterSortData(entry_type)
  local type, order = self.CharacterDataSystem:GetSortData(entry_type)
  return type, order
end

function SM_Common_PlayerDetailData:SetCharacterSortData(entry_type, sort_type, sort_order)
  self.CharacterDataSystem:SetSortData(entry_type, sort_type, sort_order)
end

function SM_Common_PlayerDetailData:MakeCharacterSorter(entry_type, team_index)
  return self.CharacterDataSystem:MakeSorter(entry_type, team_index)
end

function SM_Common_PlayerDetailData:MakeCharacterSorter_TmpTeam(entry_type, team_index, team_type)
  return self.CharacterDataSystem:MakeSorter_TmpTeam(entry_type, team_index, team_type)
end

function SM_Common_PlayerDetailData:RegisterOnCharacterDataChanged(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterOnDataChanged(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterOnCharacterDataChanged(bind_id)
  self.CharacterDataSystem:UnRegisterOnDataChanged(bind_id)
end

function SM_Common_PlayerDetailData:RegisterCharacterLevelDataChangedDelegate(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterCharacterLevelDataChangedDelegate(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterCharacterLevelDataChangedDelegate(bind_id)
  self.CharacterDataSystem:UnRegisterCharacterLevelDataChangedDelegate(bind_id)
end

function SM_Common_PlayerDetailData:RegisterOnCharacterLevelUp(lua_obj, callback, ...)
  return self.CharacterDataSystem:RegisterOnLevelUp(lua_obj, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterOnCharacterLevelUp(bind_id)
  self.CharacterDataSystem:UnRegisterOnLevelUp(bind_id)
end

function SM_Common_PlayerDetailData:RegisterOnCharacterBreakUp(lua_obj, callback, ...)
  return self.CharacterDataSystem:RegisterOnBreakUp(lua_obj, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterOnCharacterBreakUp(bind_id)
  self.CharacterDataSystem:UnRegisterOnBreakUp(bind_id)
end

function SM_Common_PlayerDetailData:RegisterCharacterBreakRewardClaimDelegate(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterBreakRewardClaimDelegate(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterCharacterBreakRewardClaimDelegate(bind_id)
  self.CharacterDataSystem:UnRegisterBreakRewardClaimDelegate(bind_id)
end

function SM_Common_PlayerDetailData:RegisterOnNewCharacter(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterOnNewCharacter(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterOnNewCharacter(bind_id)
  self.CharacterDataSystem:UnRegisterOnNewCharacter(bind_id)
end

function SM_Common_PlayerDetailData:RegisterOnCharacterHPChange(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterOnHPChange(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterOnCharacterHPChange(bind_id)
  self.CharacterDataSystem:UnRegisterOnHPChange(bind_id)
end

function SM_Common_PlayerDetailData:RegisterOnCharacterPermanentLiquidChange(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterOnPermanentLiquidChange(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterOnCharacterPermanentLiquidChange(bind_id)
  self.CharacterDataSystem:UnRegisterOnPermanentLiquidChange(bind_id)
end

function SM_Common_PlayerDetailData:RegisterOnCharacterEquippedMotiveChange(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterOnEquipDataChange(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterOnCharacterEquippedMotiveChange(bind_id)
  self.CharacterDataSystem:UnRegisterOnEquipDataChange(bind_id)
end

function SM_Common_PlayerDetailData:RegisterOnCharacterEquippedMotiveMapChanged(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterOnMotiveUniqueIDMapChanged(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterOnCharacterEquippedMotiveMapChanged(bind_id)
  self.CharacterDataSystem:UnRegisterOnMotiveUniqueIDMapChanged(bind_id)
end

function SM_Common_PlayerDetailData:RegisterSkinUnlockedDelegate(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterSkinUnlockedDelegate(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterSkinUnlockedDelegate(bind_id)
  return self.CharacterDataSystem:UnRegisterSkinUnlockedDelegate(bind_id)
end

function SM_Common_PlayerDetailData:RegisterCharacterSkinChangedDelegate(lua_object, callback, ...)
  return self.CharacterDataSystem:RegisterCharacterSkinChangedDelegate(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterCharacterSkinChangedDelegate(bind_id)
  return self.CharacterDataSystem:UnRegisterCharacterSkinChangedDelegate(bind_id)
end

function SM_Common_PlayerDetailData:GetCharacterIDListByDisplayType(display_type, out_character_id_list)
  return self.CharacterDataSystem:GetCharacterIDListByDisplayType(display_type, out_character_id_list)
end

function SM_Common_PlayerDetailData:GetCharacterDisplayType(character_id)
  return self.CharacterDataSystem:GetCharacterDisplayType(character_id)
end

function SM_Common_PlayerDetailData:IsCharacterDisplayable(character_id)
  return self.CharacterDataSystem:IsCharacterDisplayable(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterName(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterNameFromTable(character_data.character_id) or ""
end

function SM_Common_PlayerDetailData:GetCharacterNameFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterNameFromTable(character_id) or ""
end

function SM_Common_PlayerDetailData:GetCharacterNameTransIDFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterNameTransIDFromTable(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterNameWithJob(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterNameWithJobFromTable(character_data.character_id) or ""
end

function SM_Common_PlayerDetailData:GetCharacterNameWithJobTransID(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterNameWithJobTransIDFromTable(character_data.character_id)
end

function SM_Common_PlayerDetailData:GetCharacterNameWithJobFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterNameWithJobFromTable(character_id) or ""
end

function SM_Common_PlayerDetailData:GetCharacterNameIcon(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterNameIconFromTable(character_data.character_id) or ""
end

function SM_Common_PlayerDetailData:GetCharacterNameIconFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterNameIconFromTable(character_id) or ""
end

function SM_Common_PlayerDetailData:GetCharacterTitle(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterTitle(character_data.character_id) or ""
end

function SM_Common_PlayerDetailData:GetCharacterTitleFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterTitleFromTable(character_id) or ""
end

function SM_Common_PlayerDetailData:GetCharacterHeadIcon(inst_id)
  return self.CharacterDataSystem:GetCharacterHeadIcon(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterHeadIconFromTable(character_id, skin_id)
  return self.CharacterDataSystem:GetCharacterHeadIconFromTable(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterCardIcon(inst_id)
  return self.CharacterDataSystem:GetCharacterCardIcon(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterCardIconFromTable(character_id, skin_id)
  return self.CharacterDataSystem:GetCharacterCardIconFromTable(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterCardLargeIcon(inst_id)
  return self.CharacterDataSystem:GetCharacterCardLargeIcon(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterCardLargeIconFromTable(character_id, skin_id)
  return self.CharacterDataSystem:GetCharacterCardLargeIconFromTable(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterSkinDisplayIcon(inst_id)
  return self.CharacterDataSystem:GetCharacterSkinDisplayIcon(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterSkinDisplayIconFromTable(character_id, skin_id)
  return self.CharacterDataSystem:GetCharacterSkinDisplayIconFromTable(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterTeamHeadIcon(inst_id)
  return self.CharacterDataSystem:GetCharacterTeamHeadIcon(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterTeamHeadIconFromTable(character_id, skin_id)
  return self.CharacterDataSystem:GetCharacterTeamHeadIconFromTable(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterImg(inst_id)
  return self.CharacterDataSystem:GetCharacterImg(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterImgFromTable(character_id, skin_id)
  return self.CharacterDataSystem:GetCharacterImgFromTable(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterTrialImg(inst_id)
  return self.CharacterDataSystem:GetCharacterTrialImg(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterTrialImgFromTable(character_id, skin_id)
  return self.CharacterDataSystem:GetCharacterTrialImgFromTable(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterPortraitImgPath(inst_id)
  return self.CharacterDataSystem:GetCharacterPortraitImgPath(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterPortraitImgPathFromTable(character_id, skin_id)
  return self.CharacterDataSystem:GetCharacterPortraitImgPathFromTable(character_id, skin_id)
end

function SM_Common_PlayerDetailData:GetCharacterIdentity(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterIdentityFromTable(character_data.character_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterIdentityFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterIdentityFromTable(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterElement(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterElementFromTable(character_data.character_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterElementFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterElementFromTable(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterRare(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterRareFromTable(character_data.character_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterRareFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterRareFromTable(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterQualityFramePath(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self:GetCharacterQualityFramePathFromTable(character_data.character_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterQualityFramePathFromTable(character_id)
  return self.SubModuleConfig.CharacterRareQualityFramePath[tonumber(self:GetCharacterRareFromTable(character_id)) or 0]
end

function SM_Common_PlayerDetailData:GetCharacterBattlePosition(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterBattlePositionFromTable(character_data.character_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterBattlePositionFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterBattlePositionFromTable(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterCardIllustration(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and self.CharacterDataSystem:GetCharacterCardIllustration(inst_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterCardIllustrationFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterCardIllustrationFromTable(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterAcquireMoviePath(inst_id)
  return self.CharacterDataSystem:GetCharacterAcquireMoviePath(inst_id)
end

function SM_Common_PlayerDetailData:GetCharacterAcquireMoviePathFromTable(character_id)
  return self.CharacterDataSystem:GetCharacterAcquireMoviePathFromTable(character_id)
end

function SM_Common_PlayerDetailData:IsTempCharacter(inst_id)
  return self.CharacterTempDataSystem:HasCharacterData(inst_id)
end

function SM_Common_PlayerDetailData:GetTempCharacterTag(inst_id)
  local character_data = self.CharacterTempDataSystem:GetCharacterData(inst_id)
  return nil ~= character_data and character_data:GetTempDataTag() or nil
end

function SM_Common_PlayerDetailData:GetTempCharacterIcon(inst_id)
  local character_data = self.CharacterTempDataSystem:GetCharacterData(inst_id)
  return nil ~= character_data and character_data:GetTempDataIcon() or nil
end

function SM_Common_PlayerDetailData:GetCharacterCornerTagIconPath(inst_id)
  local character_data = self:GetCharacterData(inst_id)
  return nil ~= character_data and character_data:GetCornerTagIconPath() or nil
end

function SM_Common_PlayerDetailData:CollectTempCharacterAffixIDList(inst_id, out_affix_id_list)
  return self.CharacterTempDataSystem:CollectTempCharacterAffixIDList(inst_id, out_affix_id_list)
end

function SM_Common_PlayerDetailData:GetAttributeSourceEnum(name)
  return self.CharacterOutsideAttribute:GetAttributeSourceEnum(name)
end

function SM_Common_PlayerDetailData:GetAttributeSourceName(attr_source)
  return self.CharacterOutsideAttribute:GetAttributeSourceName(attr_source)
end

function SM_Common_PlayerDetailData:GetAttributeEnum(name)
  return self.CharacterOutsideAttribute:GetAttributeEnum(name)
end

function SM_Common_PlayerDetailData:GetAttributeName(attr_enum)
  return self.CharacterOutsideAttribute:GetAttributeName(attr_enum)
end

function SM_Common_PlayerDetailData:GetCharacterOutsideAttributeDataMap(inst_id, data_source)
  return self.CharacterOutsideAttribute:GetCharacterOutsideAttributeDataMap(inst_id, data_source)
end

function SM_Common_PlayerDetailData:GetCharacterOutsideAttributeValueMap(inst_id, data_source)
  return self.CharacterOutsideAttribute:GetCharacterOutsideAttributeValueMap(inst_id, data_source)
end

function SM_Common_PlayerDetailData:GetCharacterOutsideAttributeData(inst_id, attr_enum, data_source)
  return self.CharacterOutsideAttribute:GetCharacterOutsideAttributeData(inst_id, attr_enum, data_source)
end

function SM_Common_PlayerDetailData:GetCharacterOutsideAttributeValue(inst_id, attr_enum, data_source)
  return self.CharacterOutsideAttribute:GetCharacterOutsideAttributeValue(inst_id, attr_enum, data_source)
end

function SM_Common_PlayerDetailData:GetCharacterAttributes(inst_id_list, data_source)
  return self.CharacterOutsideAttribute:GetCharacterAttributes(inst_id_list, data_source)
end

function SM_Common_PlayerDetailData:RegisterCharacterAttributeChangedDelegate(lua_object, callback, ...)
  return self.CharacterOutsideAttribute:RegisterCharacterAttributeChangedDelegate(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterCharacterAttributeChangedDelegate(bind_id)
  self.CharacterOutsideAttribute:UnRegisterCharacterAttributeChangedDelegate(bind_id)
end

function SM_Common_PlayerDetailData:GetCharacterShowAttributes(inst_id, data_source)
  return self.CharacterOutsideAttribute:GetCharacterShowAttributes(inst_id, data_source)
end

function SM_Common_PlayerDetailData:BuildCharacterAttributeDisplayDataFullList(attribute_data_map, no_sort)
  return self.CharacterOutsideAttribute:BuildAttributeDisplayDataFullList(attribute_data_map, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal, no_sort)
end

function SM_Common_PlayerDetailData:GetCharacterAttributesAtLevel(character_id, level)
  return self.CharacterPreviewDataSystem:GetCharacterAttributes(character_id, level)
end

function SM_Common_PlayerDetailData:GetCharacterShowAttributesAtLevel(character_id, level)
  return self.CharacterPreviewDataSystem:GetCharacterShowAttributesAtLevel(character_id, level)
end

function SM_Common_PlayerDetailData:TrackDataReport_Bag_BagLimitIntercept(Params)
  local BagData = self:GetSubModuleSystem("BagData")
  if not BagData then
    return
  end
  BagData:TrackDataReport_Bag_BagLimitIntercept(Params)
end

function SM_Common_PlayerDetailData:GetItemCount(item_id)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:GetItemNumByID(item_id) or 0
end

function SM_Common_PlayerDetailData:GetItemDataByID(itemID, bindID)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:GetItemDataByID(itemID, bindID) or nil
end

function SM_Common_PlayerDetailData:GetTimedItemGroup(itemID, expireTime)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:GetTimedItemGroup(itemID, expireTime) or nil
end

function SM_Common_PlayerDetailData:IsTimedItem(itemData)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:IsTimedItem(itemData) or false
end

function SM_Common_PlayerDetailData:GetItemRemainingTime(itemData)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:GetItemRemainingTime(itemData) or nil
end

function SM_Common_PlayerDetailData:UseTimedItem(itemData, count, params)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:UseTimedItem(itemData, count, params) or false
end

function SM_Common_PlayerDetailData:RegisterOnTimedItemStateChanged(luaObject, callback, ...)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:RegisterOnTimedItemStateChanged(luaObject, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterOnTimedItemStateChanged(registerID)
  local BagData = self:GetSubModuleSystem("BagData")
  if BagData then
    BagData:UnRegisterOnTimedItemStateChanged(registerID)
  end
end

function SM_Common_PlayerDetailData:RegisterItemUseFailedEvt(luaObject, callback, ...)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:RegisterItemUseFailedEvt(luaObject, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterItemUseFailedEvt(registerID)
  local BagData = self:GetSubModuleSystem("BagData")
  if BagData then
    BagData:UnRegisterItemUseFailedEvt(registerID)
  end
end

function SM_Common_PlayerDetailData:RegisterOnBagItemUsed(luaObject, callback, ...)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:RegisterOnBagItemUsed(luaObject, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterOnBagItemUsed(registerID)
  local BagData = self:GetSubModuleSystem("BagData")
  if BagData then
    BagData:UnRegisterOnBagItemUsed(registerID)
  end
end

function SM_Common_PlayerDetailData:CheckBagFull(itemNumTable, trackSource)
  local BagData = self:GetSubModuleSystem("BagData")
  if nil == BagData then
    return false
  end
  return BagData:CheckBagFull(itemNumTable, trackSource)
end

function SM_Common_PlayerDetailData:GetReviveItemList()
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:GetReviveItemList() or nil
end

function SM_Common_PlayerDetailData:UseItemWithCharacterID(itemData, characterID)
  local BagData = self:GetSubModuleSystem("BagData")
  if BagData then
    return BagData:UseItemWithCharacterID(itemData, characterID)
  end
  return false
end

function SM_Common_PlayerDetailData:UseItem(item_id, count)
  if type(item_id) ~= "number" then
    _SP.Logger.LogWarn("SM_Common_PlayerDetailData:UseItem: invalid item_id = %s", tostring(item_id))
    return
  end
  if type(count) ~= "number" then
    _SP.Logger.LogWarn("SM_Common_PlayerDetailData:UseItem: invalid count = %s", tostring(count))
    return
  end
  local BagData = self:GetSubModuleSystem("BagData")
  if nil == BagData then
    return
  end
  local item_data = BagData:GetItemDataByID(item_id)
  if nil == item_data then
    return
  end
  item_data.item_num = count
  BagData:UseOneItem(item_data)
end

function SM_Common_PlayerDetailData:UseSelectAwardItem(GiftItemID, Count, SelectedItemIDList)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:UseSelectAwardItem(GiftItemID, Count, SelectedItemIDList) or false
end

function SM_Common_PlayerDetailData:RegisterOnBagItemChanged(lua_object, callback, ...)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:RegisterOnBagItemChanged(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterOnBagItemChanged(bind_id)
  local BagData = self:GetSubModuleSystem("BagData")
  if nil ~= BagData then
    BagData:UnRegisterOnBagItemChanged(bind_id)
  end
end

function SM_Common_PlayerDetailData:GetMoneyCount(ConstType, ConstID)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:GetMoneyCount(ConstType, ConstID) or 0
end

function SM_Common_PlayerDetailData:GetMoneyCountByType(MoneyType)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:GetMoneyCountByType(MoneyType) or 0
end

function SM_Common_PlayerDetailData:GetMotiveBagRemainSlot()
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:GetMotiveBagRemainSlot() or 0
end

function SM_Common_PlayerDetailData:SetFilterRule(FilterType, FilterRule, SubFilterType)
  local BagData = self:GetSubModuleSystem("BagData")
  if nil ~= BagData then
    BagData:SetFilterRule(FilterType, FilterRule, SubFilterType)
  end
end

function SM_Common_PlayerDetailData:SetBagEquipFilterContext(FilterContext)
  local BagData = self:GetSubModuleSystem("BagData")
  if nil ~= BagData then
    BagData:SetEquipFilterContext(FilterContext)
  end
end

function SM_Common_PlayerDetailData:GetBagEquipFilterContext()
  local BagData = self:GetSubModuleSystem("BagData")
  if nil ~= BagData then
    return BagData:GetEquipFilterContext()
  end
  return nil
end

function SM_Common_PlayerDetailData:GetItemListByShowType(showTypeList)
  local BagData = self:GetSubModuleSystem("BagData")
  if nil ~= BagData then
    return BagData:GetItemListByShowType(showTypeList)
  end
  return {}
end

function SM_Common_PlayerDetailData:GetFilterRule(FilterType)
  local BagData = self:GetSubModuleSystem("BagData")
  if nil ~= BagData then
    return BagData:GetFilterRule(FilterType)
  end
  return nil
end

function SM_Common_PlayerDetailData:GetSubFilterRule(FilterType)
  local BagData = self:GetSubModuleSystem("BagData")
  if nil ~= BagData then
    return BagData:GetSubFilterRule(FilterType)
  end
  return nil
end

function SM_Common_PlayerDetailData:IsEquipment(itemID)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:IsEquipment(itemID) or false
end

function SM_Common_PlayerDetailData:GM_GetItemDataByID(itemID)
  local ItemData = self:GetSubModuleSystem("BagData")
  return nil ~= ItemData and ItemData:GM_GetItemDataByID(itemID) or nil
end

function SM_Common_PlayerDetailData:GetEquipItemDataSorterContexByRule(RuleType, SortOrder)
  local BagData = self:GetSubModuleSystem("BagData")
  return nil ~= BagData and BagData:GetEquipItemDataSorterContexByRule(RuleType, SortOrder) or nil
end

function SM_Common_PlayerDetailData:Request_TalentData(local_resp)
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil ~= TalentData then
    TalentData:Request_TalentData(local_resp)
  end
end

function SM_Common_PlayerDetailData:Request_TalentLevelUp(inst_id, node_id, local_resp)
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil ~= TalentData then
    TalentData:Request_TalentLevelUp(inst_id, node_id, local_resp)
  end
end

function SM_Common_PlayerDetailData:GetCharacterTalentTemplateID(inst_id, try)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterTalentTemplateID(inst_id, try) or nil
end

function SM_Common_PlayerDetailData:IsSkillTalentNode(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsSkillNode(inst_id, node_id)
end

function SM_Common_PlayerDetailData:IsAttributeTalentNode(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsAttributeNode(inst_id, node_id)
end

function SM_Common_PlayerDetailData:GetTalentNodeLevel(inst_id, node_id, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.talent_data then
    local node_data = aggregate_data.talent_data.SkillNodeMap[node_id] or aggregate_data.talent_data.AttributeNodeMap[node_id]
    return nil ~= node_data and node_data.Level + node_data.ExtraLevel or 0
  end
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeLevel(inst_id, node_id) or 0
end

function SM_Common_PlayerDetailData:GetTalentNodeTotalLevel(inst_id, include_extra_level, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.talent_data then
    local total_level = 0
    for _, node_data in pairs(aggregate_data.talent_data.SkillNodeMap) do
      total_level = total_level + node_data.Level + (include_extra_level and node_data.ExtraLevel or 0)
    end
    for _, node_data in pairs(aggregate_data.talent_data.AttributeNodeMap) do
      total_level = total_level + node_data.Level + (include_extra_level and node_data.ExtraLevel or 0)
    end
    return total_level
  end
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeTotalLevel(inst_id, include_extra_level) or 0
end

function SM_Common_PlayerDetailData:GetTalentNodeLevelDetails(inst_id, node_id, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.talent_data then
    local node_data = aggregate_data.talent_data.SkillNodeMap[node_id] or aggregate_data.talent_data.AttributeNodeMap[node_id]
    return nil ~= node_data and node_data.Level or 0, nil ~= node_data and node_data.ExtraLevel or 0
  end
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil == TalentData then
    return 0, 0
  end
  local base_level, extra_level = TalentData:GetNodeLevelDetails(inst_id, node_id)
  return base_level, extra_level
end

function SM_Common_PlayerDetailData:GetTalentNodeMaxLevel(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeMaxLevel(inst_id, node_id) or 0
end

function SM_Common_PlayerDetailData:GetTalentNodeTotalMaxLevel(inst_id, include_extra_level)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeTotalMaxLevel(inst_id, include_extra_level) or 0
end

function SM_Common_PlayerDetailData:IsTalentNodeUnlock(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsNodeUnlock(inst_id, node_id)
end

function SM_Common_PlayerDetailData:IsTalentNodeMaxLevel(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsNodeMaxLevel(inst_id, node_id)
end

function SM_Common_PlayerDetailData:GetTalentNodeParentList(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeParentList(inst_id, node_id) or nil
end

function SM_Common_PlayerDetailData:IsTalentNodeParentUnlock(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsNodeParentUnlock(inst_id, node_id)
end

function SM_Common_PlayerDetailData:GetTalentNodeUnlockLevel(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeUnlockLevel(inst_id, node_id) or math.huge
end

function SM_Common_PlayerDetailData:IsTalentNodeUnlockLevelEnough(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsNodeUnlockLevelEnough(inst_id, node_id)
end

function SM_Common_PlayerDetailData:GetTalentNodeUpgradeBreakLevelLimit(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeUpgradeBreakLevelLimit(inst_id, node_id) or 0
end

function SM_Common_PlayerDetailData:IsTalentNodeUpgradeBreakLevelEnough(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsNodeUpgradeBreakLevelEnough(inst_id, node_id)
end

function SM_Common_PlayerDetailData:GetTalentNodeUnlockLevelBySkillGroupID(inst_id, skill_group_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeUnlockLevelBySkillGroupID(inst_id, skill_group_id) or math.huge
end

function SM_Common_PlayerDetailData:GetTalentNodeLevelUpCost(inst_id, node_id, level)
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil ~= TalentData then
    local cost_item_list, cost_currency = TalentData:GetNodeLevelUpCost(inst_id, node_id, level)
    return cost_item_list, cost_currency
  else
    return nil, nil
  end
end

function SM_Common_PlayerDetailData:GetTalentNodeLevelUpCostFromTable(character_id, node_id, from_node_level, to_node_level, max_break_level, out_material_data_list)
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil ~= TalentData then
    local cost_item_list, cost_currency = TalentData:GetNodeLevelUpCostFromTable(character_id, node_id, from_node_level, to_node_level, max_break_level, out_material_data_list)
    return cost_item_list, cost_currency
  else
    return nil, nil
  end
end

function SM_Common_PlayerDetailData:IsTalentNodeLevelUpCostEnough(inst_id, node_id, level)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsNodeLevelUpCostEnough(inst_id, node_id, level)
end

function SM_Common_PlayerDetailData:GetTalentNodeSkillID(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeSkillID(inst_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeIDBySkillID(inst_id, skill_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeIDBySkillID(inst_id, skill_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeSkillType(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeSkillType(inst_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeSkillLevel(inst_id, node_id, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.talent_data then
    local TalentData = self:GetSubModuleSystem("TalentData")
    local template = nil ~= TalentData and TalentData:GetCharacterTalentTemplateData(aggregate_data.character_id, true) or nil
    local node_template = nil ~= template and template.SkillNodeTemplateMap[node_id] or nil
    local node_data = aggregate_data.talent_data.SkillNodeMap[node_id]
    if nil == node_template or nil == node_data then
      return nil, nil
    end
    return node_template.SkillInitLevel + node_data.Level + node_data.ExtraLevel, node_template.SkillInitLevel + node_template.MaxLevel + node_data.ExtraLevel
  end
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil == TalentData then
    return nil, nil
  end
  local skill_level, skill_level_max = TalentData:GetNodeSkillLevel(inst_id, node_id)
  return skill_level, skill_level_max
end

function SM_Common_PlayerDetailData:GetTalentNodeSkillInfo(inst_id, node_id, out_skill_info)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeSkillInfo(inst_id, node_id, out_skill_info) or nil
end

function SM_Common_PlayerDetailData:GetSkillGrowthTemplateData(skill_id, try)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetSkillGrowthTemplateData(skill_id, try) or nil
end

function SM_Common_PlayerDetailData:GetCharacterSkillIDByType(character_id, skill_type)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterSkillIDByType(character_id, skill_type) or nil
end

function SM_Common_PlayerDetailData:GetCharacterSkillIDList(character_id, out_skill_id_list, need_sort)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterSkillIDList(character_id, out_skill_id_list, need_sort) or nil
end

function SM_Common_PlayerDetailData:GetCharacterSkillLevel(inst_id, skill_id, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.talent_data then
    local TalentData = self:GetSubModuleSystem("TalentData")
    local template = nil ~= TalentData and TalentData:GetCharacterTalentTemplateData(aggregate_data.character_id, true) or nil
    for node_id, node_template in pairs(nil ~= template and template.SkillNodeTemplateMap or {}) do
      if node_template.SkillID == skill_id then
        local node_data = aggregate_data.talent_data.SkillNodeMap[node_id]
        return node_template.SkillInitLevel + (nil ~= node_data and node_data.Level + node_data.ExtraLevel or 0)
      end
    end
    return 0
  end
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterSkillLevel(inst_id, skill_id) or 0
end

function SM_Common_PlayerDetailData:GetCharacterSkillLevelByType(inst_id, skill_type, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.talent_data then
    local TalentData = self:GetSubModuleSystem("TalentData")
    local template = nil ~= TalentData and TalentData:GetCharacterTalentTemplateData(aggregate_data.character_id, true) or nil
    for node_id, node_template in pairs(nil ~= template and template.SkillNodeTemplateMap or {}) do
      if node_template.SkillType == skill_type then
        local node_data = aggregate_data.talent_data.SkillNodeMap[node_id]
        return node_template.SkillInitLevel + (nil ~= node_data and node_data.Level + node_data.ExtraLevel or 0)
      end
    end
    return 0
  end
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterSkillLevelByType(inst_id, skill_type) or 0
end

function SM_Common_PlayerDetailData:GetCharacterSkillDataForBattle(inst_id, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data then
    return aggregate_data.skill_data_list
  end
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterSkillDataForBattle(inst_id) or nil
end

function SM_Common_PlayerDetailData:CollectCharacterSkillAffixIDList(inst_id, out_affix_id_list, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.talent_data then
    out_affix_id_list = out_affix_id_list or {}
    local TalentData = self:GetSubModuleSystem("TalentData")
    local template = nil ~= TalentData and TalentData:GetCharacterTalentTemplateData(aggregate_data.character_id, true) or nil
    for node_id, node_template in pairs(nil ~= template and template.SkillNodeTemplateMap or {}) do
      local node_data = aggregate_data.talent_data.SkillNodeMap[node_id]
      local level = node_template.SkillInitLevel
      if level < 1 and nil ~= node_data then
        level = node_data.Level + node_data.ExtraLevel
      end
      if level > 0 then
        for _, affix_id in ipairs(node_template.SkillAffixIDList or {}) do
          if nil == _SP.FindValueKeyInTbl(out_affix_id_list, affix_id) then
            out_affix_id_list[#out_affix_id_list + 1] = affix_id
          end
        end
      end
    end
    return out_affix_id_list
  end
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:CollectCharacterSkillAffixIDList(inst_id, out_affix_id_list) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeAttributeType(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeAttributeType(inst_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeAttributeDisplayData(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeAttributeDisplayData(inst_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterSkillLevelUpCost()
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetSkillLevelUpCost() or nil
end

function SM_Common_PlayerDetailData:IsTalentNodeCanLevelUp(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsNodeCanLevelUp(inst_id, node_id)
end

function SM_Common_PlayerDetailData:GetTalentNodeUnlockCount(inst_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeUnlockCount(inst_id) or 0
end

function SM_Common_PlayerDetailData:ChooseTalentNodeToUnlock(inst_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:ChooseNodeToUnlock(inst_id) or 0
end

function SM_Common_PlayerDetailData:GetTalentNodeTotalCount(template_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeTotalCount(template_id) or 0
end

function SM_Common_PlayerDetailData:GetTalentNodeTotalCountByCharacter(inst_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeTotalCountByCharacter(inst_id) or 0
end

function SM_Common_PlayerDetailData:GetTalentNodeName(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeName(inst_id, node_id) or ""
end

function SM_Common_PlayerDetailData:GetTalentNodeTypeName(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeTypeName(inst_id, node_id) or ""
end

function SM_Common_PlayerDetailData:GetTalentNodeDesc(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeDesc(inst_id, node_id) or ""
end

function SM_Common_PlayerDetailData:GetTalentNodeBriefDesc(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeBriefDesc(inst_id, node_id) or ""
end

function SM_Common_PlayerDetailData:GetTalentNodeIconPath(inst_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeIconPath(inst_id, node_id) or nil
end

function SM_Common_PlayerDetailData:RegisterTalentNodeUnlockDelegate(lua_object, callback, ...)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:RegisterNodeUnlockDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterTalentNodeUnlockDelegate(bind_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil ~= TalentData then
    TalentData:UnRegisterNodeUnlockDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterTalentNodeLevelUpDelegate(lua_object, callback, ...)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:RegisterNodeLevelUpDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterTalentNodeLevelUpDelegate(bind_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil ~= TalentData then
    TalentData:UnRegisterNodeLevelUpDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterTalentDataChangedDelegate(lua_object, callback, ...)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:RegisterTalentDataChangedDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterTalentDataChangedDelegate(bind_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil ~= TalentData then
    TalentData:UnRegisterTalentDataChangedDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:GetCharacterTalentTemplateIDFromTable(character_id, try)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterTalentTemplateIDFromTable(character_id, try) or nil
end

function SM_Common_PlayerDetailData:IsSkillTalentNodeFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsSkillNodeFromTable(character_id, node_id)
end

function SM_Common_PlayerDetailData:IsAttributeTalentNodeFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:IsAttributeNodeFromTable(character_id, node_id)
end

function SM_Common_PlayerDetailData:GetTalentNodeSkillIDFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeSkillIDFromTable(character_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeSkillTypeFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeSkillTypeFromTable(character_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeMaxLevelFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeMaxLevelFromTable(character_id, node_id) or 0
end

function SM_Common_PlayerDetailData:GetTalentNodeSkillLevelFromTable(character_id, node_id, node_level)
  local TalentData = self:GetSubModuleSystem("TalentData")
  if nil == TalentData then
    return nil, nil
  end
  return TalentData:GetNodeSkillLevelFromTable(character_id, node_id, node_level)
end

function SM_Common_PlayerDetailData:GetTalentNodeAttributeTypeFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeAttributeTypeFromTable(character_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeAttributeDisplayDataFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeAttributeDisplayDataFromTable(character_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeNameFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeNameFromTable(character_id, node_id) or ""
end

function SM_Common_PlayerDetailData:GetTalentNodeTypeNameFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeTypeNameFromTable(character_id, node_id) or ""
end

function SM_Common_PlayerDetailData:GetTalentNodeDescFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeDescFromTable(character_id, node_id) or ""
end

function SM_Common_PlayerDetailData:GetTalentNodeBriefDescFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeBriefDescFromTable(character_id, node_id) or ""
end

function SM_Common_PlayerDetailData:GetTalentNodeIconPathFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeIconPathFromTable(character_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeParentListFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeParentListFromTable(character_id, node_id) or nil
end

function SM_Common_PlayerDetailData:GetTalentNodeUnlockLevelFromTable(character_id, node_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeUnlockLevelFromTable(character_id, node_id) or math.huge
end

function SM_Common_PlayerDetailData:GetTalentNodeTotalCountByCharacterFromTable(character_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeTotalCountByCharacterFromTable(character_id) or 0
end

function SM_Common_PlayerDetailData:GetTalentNodeIDBySkillIDFromTable(character_id, skill_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetNodeIDBySkillIDFromTable(character_id, skill_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterAttackIconPathFromTable(character_id, weapon_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterAttackIconPathFromTable(character_id, weapon_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterStrafeIconPathFromTable(character_id, weapon_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterStrafeIconPathFromTable(character_id, weapon_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterUltimateIconPathFromTable(character_id, weapon_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterUltimateIconPathFromTable(character_id, weapon_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterSkillIconAvailableListFromTable(character_id, weapon_id)
  local TalentData = self:GetSubModuleSystem("TalentData")
  return nil ~= TalentData and TalentData:GetCharacterSkillIconAvailableListFromTable(character_id, weapon_id) or nil
end

function SM_Common_PlayerDetailData:Request_MotiveEquip(unique_id, inst_id)
  self.CharacterDataSystem:Request_EquipMotive(inst_id, unique_id)
end

function SM_Common_PlayerDetailData:Request_MotiveUnEquip(inst_id)
  self.CharacterDataSystem:Request_UnEquipMotive(inst_id)
end

function SM_Common_PlayerDetailData:Request_MotiveLevelUp(unique_id, cost_item_list, local_resp)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:Request_LevelUp(unique_id, cost_item_list, local_resp)
end

function SM_Common_PlayerDetailData:Request_MotiveLevelBreak(unique_id, local_resp)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:Request_LevelBreak(unique_id, local_resp)
end

function SM_Common_PlayerDetailData:GetConstCostCountMax()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetConstCostCountMax()
end

function SM_Common_PlayerDetailData:Request_MotiveRefineUp(target_unique_id, cost_unique_id_list, local_resp)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:Request_RefineUp(target_unique_id, cost_unique_id_list, local_resp)
end

function SM_Common_PlayerDetailData:Request_MotiveLock(unique_id, lock_state, local_resp)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:Request_Lock(unique_id, lock_state, local_resp)
end

function SM_Common_PlayerDetailData:Request_MotiveDecompose(unique_id_list, local_resp)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:Request_Decompose(unique_id_list, local_resp)
end

function SM_Common_PlayerDetailData:Request_MotiveChangeSkin(motive_unique_id, skin_id, local_resp)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:Request_ChangeSkin(motive_unique_id, skin_id, local_resp) or false
end

function SM_Common_PlayerDetailData:GetMotiveIDByItemID(item_id, try)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveIDByItemID(item_id, try) or nil
end

function SM_Common_PlayerDetailData:GetItemIDByMotiveID(motive_id, try)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetItemIDByMotiveID(motive_id, try) or nil
end

function SM_Common_PlayerDetailData:GetMotiveData(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveData(motive_unique_id) or nil
end

function SM_Common_PlayerDetailData:HasMotiveData(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:HasMotiveData(motive_unique_id)
end

function SM_Common_PlayerDetailData:GetAllMotiveDataMap()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAllMotiveDataMap() or nil
end

function SM_Common_PlayerDetailData:GetAllTempMotiveDataMap()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAllTempMotiveDataMap() or nil
end

function SM_Common_PlayerDetailData:GetAllMotiveDataList(out_motive_data_list)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAllMotiveDataList(out_motive_data_list) or nil
end

function SM_Common_PlayerDetailData:GetMotiveItemData(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveItemData(motive_unique_id) or nil
end

function SM_Common_PlayerDetailData:GetAllMotiveItemDataMap()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAllMotiveItemDataMap() or nil
end

function SM_Common_PlayerDetailData:GetAllMotiveItemDataList(out_motive_item_data_list)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAllMotiveItemDataList(out_motive_item_data_list) or nil
end

function SM_Common_PlayerDetailData:GetAllTempMotiveDataList(out_motive_data_list)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAllTempMotiveDataList(out_motive_data_list) or nil
end

function SM_Common_PlayerDetailData:GetMotiveCount(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveCount(motive_id) or 0
end

function SM_Common_PlayerDetailData:GetMotiveUnlockCount()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveUnlockCount() or 0
end

function SM_Common_PlayerDetailData:GetCharacterMotiveData(inst_id, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data then
    return aggregate_data.motive_data
  end
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetCharacterMotiveData(inst_id) or nil
end

function SM_Common_PlayerDetailData:GetAllCharacterMotiveDataMap()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAllCharacterMotiveDataMap() or nil
end

function SM_Common_PlayerDetailData:GetAllCharacterMotiveDataList(include_temp_motive_data, out_character_motive_data_list)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAllCharacterMotiveDataList(include_temp_motive_data, out_character_motive_data_list) or nil
end

function SM_Common_PlayerDetailData:GetMotiveOwnerInstID(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetOwnerInstID(motive_unique_id) or 0
end

function SM_Common_PlayerDetailData:GetAffixesFromMotive(inst_id_list, data_source, override_source, out_affix_map)
  local result = out_affix_map or {}
  local motive_effect_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveEffectTable)
  if type(inst_id_list) ~= "table" or nil == motive_effect_table then
    return result
  end
  for _, inst_id in pairs(inst_id_list) do
    local character_data = self:GetCharacterData(inst_id, data_source, true, override_source)
    local motive_data = self:GetCharacterMotiveData(inst_id, data_source, override_source)
    if nil ~= character_data and nil ~= motive_data and character_data.Identity_Type == motive_data.Identity then
      local effect_config = motive_effect_table[motive_data.EffectID]
      if nil ~= effect_config then
        result[inst_id] = _SP.CopyTable(effect_config.AffixID, {})
      end
    end
  end
  return result
end

function SM_Common_PlayerDetailData:BuildMotivePreviewData(item_id, level, refine)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:BuildPreviewData(item_id, level, refine) or nil
end

function SM_Common_PlayerDetailData:BuildMotiveMaxPreviewData(item_id, refine)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:BuildMaxPreviewData(item_id, refine) or nil
end

function SM_Common_PlayerDetailData:GetMotiveAttributeDataMap(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAttributeDataMap(motive_unique_id) or nil
end

function SM_Common_PlayerDetailData:GetMotiveAttributeValueMap(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAttributeValueMap(motive_unique_id) or nil
end

function SM_Common_PlayerDetailData:GetMotiveInitAttributeDataMap(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetInitAttributeDataMap(motive_id) or nil
end

function SM_Common_PlayerDetailData:GetMotiveInitAttributeValueMap(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetInitAttributeValueMap(motive_id) or nil
end

function SM_Common_PlayerDetailData:GetMotiveLevelUpAttribute(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetLevelUpAttribute(motive_unique_id) or nil
end

function SM_Common_PlayerDetailData:GetMotiveLevelUpAttributeByTableID(motive_id, level, break_level, refine_level)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetLevelUpAttributeByTableID(motive_id, level, break_level, refine_level) or nil
end

function SM_Common_PlayerDetailData:GetMotiveLevelUpAttributeDifference(motive_unique_id, level_to, changed_only)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetLevelUpAttributeDifference(motive_unique_id, level_to, changed_only) or nil
end

function SM_Common_PlayerDetailData:GetMotiveLevelUpAttributeDifferenceByTableID(motive_id, break_level, refine_level, level_to, level_from, changed_only)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetLevelUpAttributeDifferenceByTableID(motive_id, break_level, refine_level, level_to, level_from, changed_only) or nil
end

function SM_Common_PlayerDetailData:GetMotiveBreakUpAttributeDifference(motive_unique_id, changed_only)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetBreakUpAttributeDifference(motive_unique_id, changed_only) or nil
end

function SM_Common_PlayerDetailData:GetBreakUpAttributeDifferenceByTableID(motive_id, level, refine_level, break_level_to, break_level_from, changed_only)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetBreakUpAttributeDifferenceByTableID(motive_id, level, refine_level, break_level_to, break_level_from, changed_only) or nil
end

function SM_Common_PlayerDetailData:GetMotiveExp(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetExp(motive_unique_id) or 0
end

function SM_Common_PlayerDetailData:GetMotiveMaxExp(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMaxExp(motive_unique_id) or 0
end

function SM_Common_PlayerDetailData:GetMotiveMaxExpInternal(rare, level)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMaxExpInternal(rare, level) or 0
end

function SM_Common_PlayerDetailData:GetMotiveLevel(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetLevel(motive_unique_id) or 1
end

function SM_Common_PlayerDetailData:GetAfterBreakMaxLevel(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetAfterBreakMaxLevel(motive_unique_id) or 1
end

function SM_Common_PlayerDetailData:GetMotiveMinLevel()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMinLevel() or 1
end

function SM_Common_PlayerDetailData:GetMotiveMaxLevel(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMaxLevel(motive_unique_id) or 1
end

function SM_Common_PlayerDetailData:GetMotiveMaxLevelByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMaxLevelByTableID(motive_id) or 1
end

function SM_Common_PlayerDetailData:GetMotiveCurrentMaxLevel(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetCurrentMaxLevel(motive_unique_id) or 1
end

function SM_Common_PlayerDetailData:GetMotiveCurrentMaxLevelByTableID(motive_id, break_level)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetCurrentMaxLevelByTableID(motive_id, break_level) or 1
end

function SM_Common_PlayerDetailData:GetMotiveLevelUpCurrencyID()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetLevelUpCurrencyID() or 0
end

function SM_Common_PlayerDetailData:GetMotiveExpItemList()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetExpItemList() or nil
end

function SM_Common_PlayerDetailData:GetMotiveExpItemListIncludingMotive(rare, count_max)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetExpItemListIncludingMotive(rare, count_max) or {}
end

function SM_Common_PlayerDetailData:GetMotiveRecycleExp(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetRecycleExp(motive_unique_id) or 0
end

function SM_Common_PlayerDetailData:GetMotiveRecycleExpByTableID(rare, level)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetRecycleExpByTableID(rare, level) or 0
end

function SM_Common_PlayerDetailData:GetMotiveAutoMatchExpItem(motive_unique_id, count_max, rare_max, out_cost_item_list)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local cost_item_list, spill_exp = MotiveData:GetAutoMatchExpItem(motive_unique_id, count_max, rare_max, out_cost_item_list)
    return cost_item_list, spill_exp
  else
    return nil, 0
  end
end

function SM_Common_PlayerDetailData:GetMotiveAutoMatchExpItemByTableID(rare, exp, level, level_max, count_max, rare_max)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local cost_item_list, spill_exp = MotiveData:GetAutoMatchExpItemByTableID(rare, exp, level, level_max, count_max, rare_max)
    return cost_item_list, spill_exp
  else
    return nil, 0
  end
end

function SM_Common_PlayerDetailData:GetMotiveDestLevelByExpItem(motive_unique_id, cost_item_list)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local total_exp, currency_count, dest_level, dest_exp = MotiveData:GetDestLevelByExpItem(motive_unique_id, cost_item_list)
    return total_exp, currency_count, dest_level, dest_exp
  else
    return nil, nil, nil, nil
  end
end

function SM_Common_PlayerDetailData:GetMotiveDestLevelByExpItemByTableID(rare, exp, level, level_max, cost_item_list)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local total_exp, currency_count, dest_level, dest_exp = MotiveData:GetDestLevelByExpItemByTableID(rare, exp, level, level_max, cost_item_list)
    return total_exp, currency_count, dest_level, dest_exp
  else
    return nil, nil, nil, nil
  end
end

function SM_Common_PlayerDetailData:GetMotiveBreakLevel(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetBreakLevel(motive_unique_id) or 0
end

function SM_Common_PlayerDetailData:GetMotiveMinBreakLevel()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMinBreakLevel() or 0
end

function SM_Common_PlayerDetailData:GetMotiveMaxBreakLevel(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMaxBreakLevel(motive_unique_id) or 0
end

function SM_Common_PlayerDetailData:GetMotiveMaxBreakLevelByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMaxBreakLevelByTableID(motive_id) or 0
end

function SM_Common_PlayerDetailData:GetMotiveBreakNeedWorldLevel(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetBreakNeedWorldLevel(motive_unique_id) or math.huge
end

function SM_Common_PlayerDetailData:GetMotiveBreakNeedWorldLevelByTableID(motive_id, break_level)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetBreakNeedWorldLevelByTableID(motive_id, break_level) or math.huge
end

function SM_Common_PlayerDetailData:GetMotiveBreakUpCost(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local cost_items, cost_currency = MotiveData:GetBreakUpCost(motive_unique_id)
    return cost_items, cost_currency
  else
    return nil, nil
  end
end

function SM_Common_PlayerDetailData:GetMotiveBreakUpCostByTableID(motive_id, break_level)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local cost_items, cost_currency = MotiveData:GetBreakUpCostByTableID(motive_id, break_level)
    return cost_items, cost_currency
  else
    return nil, nil
  end
end

function SM_Common_PlayerDetailData:IsMotiveNeedBreak(motive_unique_id, print_warn)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsNeedBreak(motive_unique_id, print_warn)
end

function SM_Common_PlayerDetailData:IsMotiveReachBreakWorldLevel(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsReachBreakWorldLevel(motive_unique_id)
end

function SM_Common_PlayerDetailData:IsMotiveBreakCostEnough(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsBreakCostEnough(motive_unique_id)
end

function SM_Common_PlayerDetailData:IsMotiveCanBreak(motive_unique_id, print_warn)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsCanBreak(motive_unique_id, print_warn)
end

function SM_Common_PlayerDetailData:GetMotiveBreakLevelShowMax()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetBreakLevelShowMax() or 6
end

function SM_Common_PlayerDetailData:GetMotiveCultivationStage(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetCultivationStage(motive_unique_id) or "Complete"
end

function SM_Common_PlayerDetailData:GetMotiveRefine(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetRefine(motive_unique_id) or 1
end

function SM_Common_PlayerDetailData:GetMotiveMinRefine()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMinRefine() or 1
end

function SM_Common_PlayerDetailData:GetMotiveMaxRefine(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMaxRefine(motive_unique_id) or 1
end

function SM_Common_PlayerDetailData:GetMotiveMaxRefineByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMaxRefineByTableID(motive_id) or 1
end

function SM_Common_PlayerDetailData:IsMotiveCanBeRefineCost(cost_motive_unique_id, target_motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsCanBeRefineCost(cost_motive_unique_id, target_motive_unique_id)
end

function SM_Common_PlayerDetailData:GetMotiveRefineUpCostCandidates(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetRefineUpCostCandidates(motive_unique_id) or {}
end

function SM_Common_PlayerDetailData:GetMotiveRefineUpCostPlan(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetRefineUpCostPlan(motive_unique_id) or {}
end

function SM_Common_PlayerDetailData:GetMotiveReachableMaxRefine(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetReachableMaxRefine(motive_unique_id) or 1
end

function SM_Common_PlayerDetailData:GetMotiveSkinID(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveSkinID(motive_unique_id) or 0
end

function SM_Common_PlayerDetailData:IsMotiveCanLevelUp(motive_unique_id, print_warn)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsCanLevelUp(motive_unique_id, print_warn) or false
end

function SM_Common_PlayerDetailData:IsMotiveCanExtraBreak(motive_unique_id, print_warn)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsCanExtraBreak(motive_unique_id, print_warn) or false
end

function SM_Common_PlayerDetailData:IsMotiveSkinUsable(motive_unique_id, skin_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsMotiveSkinUsable(motive_unique_id, skin_id) or false
end

function SM_Common_PlayerDetailData:IsMotiveSkinHasBackgroundDesc(skin_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsSkinHasBackgroundDesc(skin_id) or 0 == skin_id
end

function SM_Common_PlayerDetailData:GetMotiveSkinBackgroundDesc(skin_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetSkinBackgroundDesc(skin_id) or -1
end

function SM_Common_PlayerDetailData:IsMotiveSkinHasIcon(skin_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsSkinHasIcon(skin_id) or 0 == skin_id
end

function SM_Common_PlayerDetailData:GetMotiveSkinIcon(skin_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetSkinIcon(skin_id) or ""
end

function SM_Common_PlayerDetailData:IsMotiveSkinHasSurface(skin_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsSkinHasSurface(skin_id) or 0 == skin_id
end

function SM_Common_PlayerDetailData:GetMotiveSkinSurface(skin_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetSkinSurface(skin_id) or ""
end

function SM_Common_PlayerDetailData:IsMotiveSkinHasArtwork(skin_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsSkinHasArtwork(skin_id) or 0 == skin_id
end

function SM_Common_PlayerDetailData:GetMotiveSkinArtwork(skin_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetSkinArtwork(skin_id) or ""
end

function SM_Common_PlayerDetailData:GetCharacterMotiveFilterMap(inst_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetCharacterMotiveFilterMap(inst_id) or nil
end

function SM_Common_PlayerDetailData:SetCharacterMotiveFilterMap(inst_id, identity_type_map)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:SetCharacterMotiveFilterMap(inst_id, identity_type_map)
  end
end

function SM_Common_PlayerDetailData:MakeCharacterMotiveDataFilter()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:MakeCharacterMotiveDataFilter() or nil
end

function SM_Common_PlayerDetailData:GetBagMotiveFilterMap()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetBagMotiveFilterMap() or nil
end

function SM_Common_PlayerDetailData:SetBagMotiveFilterMap(identity_type_map)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:SetBagMotiveFilterMap(identity_type_map)
  end
end

function SM_Common_PlayerDetailData:MakeBagMotiveDataFilter()
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:MakeBagMotiveDataFilter() or nil
end

function SM_Common_PlayerDetailData:GetMotiveSortInfo(entry_type)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local type, order = MotiveData:GetMotiveSortInfo(entry_type)
    return type, order
  else
    return _SP.DataManager.DataEnumTypeConfig.MotiveSortType.Rare, _SP.DataManager.DataEnumTypeConfig.MotiveSortOrder.Descending
  end
end

function SM_Common_PlayerDetailData:SetMotiveSortInfo(entry_type, sort_type, sort_order)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:SetMotiveSortInfo(entry_type, sort_type, sort_order)
  end
end

function SM_Common_PlayerDetailData:MakeMotiveDataSorter(entry_type, inst_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:MakeMotiveDataSorter(entry_type, inst_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterMotiveSortInfo()
  local type, order = self:GetMotiveSortInfo(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Character)
  return type, order
end

function SM_Common_PlayerDetailData:SetCharacterMotiveSortInfo(type, order)
  self:SetMotiveSortInfo(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Character, type, order)
end

function SM_Common_PlayerDetailData:MakeCharacterMotiveDataSorter(inst_id)
  return self:MakeMotiveDataSorter(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Character, inst_id)
end

function SM_Common_PlayerDetailData:GetBagMotiveSortInfo()
  local type, order = self:GetMotiveSortInfo(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Bag)
  return type, order
end

function SM_Common_PlayerDetailData:SetBagMotiveSortInfo(type, order)
  self:SetMotiveSortInfo(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Bag, type, order)
end

function SM_Common_PlayerDetailData:MakeBagMotiveDataSorter()
  return self:MakeMotiveDataSorter(_SP.DataManager.DataEnumTypeConfig.MotiveEntryType.Bag)
end

function SM_Common_PlayerDetailData:IsMotiveCanDecompose(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsCanDecompose(motive_unique_id)
end

function SM_Common_PlayerDetailData:RegisterMotiveAddDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterAddDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveAddDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterAddDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveDataChangedDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterMotiveDataChangedDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveDataChangedDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterMotiveDataChangedDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveRemoveDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterRemoveDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveRemoveDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterRemoveDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveItemDataAddDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterMotiveItemDataAddDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveItemDataAddDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterMotiveItemDataAddDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveItemDataRemoveDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterMotiveItemDataRemoveDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveItemDataRemoveDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterMotiveItemDataRemoveDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveLevelUpDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterLevelUpDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveLevelUpDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterLevelUpDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveBreakUpDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterBreakUpDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveBreakUpDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterBreakUpDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveRefineUpDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterRefineUpDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveRefineUpDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterRefineUpDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveLockDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterLockDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveLockDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterLockDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveDecomposeDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterDecomposeDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveDecomposeDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterDecomposeDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveSkinChangedDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterMotiveSkinChangedDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveSkinChangedDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterMotiveSkinChangedDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterMotiveSkinUnlockDelegate(lua_object, callback, ...)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:RegisterMotiveSkinUnlockDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterMotiveSkinUnlockDelegate(bind_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    MotiveData:UnRegisterMotiveSkinUnlockDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:GetMotiveName(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveName(motive_unique_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveNameByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveNameByTableID(motive_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveRare(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveRare(motive_unique_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveRareFromTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveRareFromTableID(motive_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveIdentity(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveIdentity(motive_unique_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveIdentityFromTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveIdentityFromTableID(motive_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveType(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveType(motive_unique_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveTypeFromTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveTypeFromTableID(motive_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveDesc(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveDesc(motive_unique_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveDescByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveDescByTableID(motive_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveTypeDesc(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveTypeDesc(motive_unique_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveTypeDescByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveTypeDescByTableID(motive_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveIconPath(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveIconPath(motive_unique_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveIconPathByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveIconPathByTableID(motive_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveSurfacePath(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveSurfacePath(motive_unique_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveSurfacePathByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveSurfacePathByTableID(motive_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveArtworkPath(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveArtworkPath(motive_unique_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveArtworkPathByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveArtworkPathByTableID(motive_id) or ""
end

function SM_Common_PlayerDetailData:GetMotivePortraitPath(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotivePortraitPath(motive_unique_id) or ""
end

function SM_Common_PlayerDetailData:GetMotivePortraitPathByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotivePortraitPathByTableID(motive_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveAcquireMoviePath(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveAcquireMoviePath(motive_unique_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveAcquireMoviePathByTableID(motive_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveAcquireMoviePathByTableID(motive_id) or ""
end

function SM_Common_PlayerDetailData:GetMotiveEffectName(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveEffectName(motive_unique_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveEffectNameByTableID(motive_effect_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:GetMotiveEffectNameByTableID(motive_effect_id) or -1
end

function SM_Common_PlayerDetailData:GetMotiveEffectDesc(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local trans_index, params = MotiveData:GetMotiveEffectDesc(motive_unique_id)
    return trans_index, params
  else
    return -1, {}
  end
end

function SM_Common_PlayerDetailData:GetMotiveEffectDescByTableID(motive_effect_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local trans_index, params = MotiveData:GetMotiveEffectDescByTableID(motive_effect_id)
    return trans_index, params
  else
    return -1, {}
  end
end

function SM_Common_PlayerDetailData:GetMotiveEffectDescByTableIDAndRefine(motive_id, refine)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  if nil ~= MotiveData then
    local trans_index, params = MotiveData:GetMotiveEffectDescByTableIDAndRefine(motive_id, refine)
    return trans_index, params
  else
    return -1, {}
  end
end

function SM_Common_PlayerDetailData:IsCanShowDecompose(motive_unique_id)
  local MotiveData = self:GetSubModuleSystem("MotiveData")
  return nil ~= MotiveData and MotiveData:IsCanShowDecompose(motive_unique_id)
end

function SM_Common_PlayerDetailData:GetMainRoleIndexInTeam()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:GetMainRoleIndexInTeam() or -1
  end
  return -1
end

function SM_Common_PlayerDetailData:GetCurrentTeamList()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:GetCurrentTeamCharacterIDs()
  end
end

function SM_Common_PlayerDetailData:IsTempTeam()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:IsTempTeam() or false
  end
  return false
end

function SM_Common_PlayerDetailData:GetCurrentTeamID()
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetCurrentTeamID() or nil
end

function SM_Common_PlayerDetailData:GetCurrentTeamInstIDList()
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetCurrentTeamCharacterIDs() or nil
end

function SM_Common_PlayerDetailData:GetTeamInstIDConst(TeamID)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetTeamInstIDConst(TeamID) or nil
end

function SM_Common_PlayerDetailData:IsCharacterInCurrentTeam(inst_id)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:IsCharacterInCurrentTeam(inst_id) or false
end

function SM_Common_PlayerDetailData:GetCurTeamData_Temp(team_type, team_src)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetCurTeamData_Temp(team_type, team_src) or nil
end

function SM_Common_PlayerDetailData:GetCurrentCharacterTeamIDs_Temp(team_type, teamIndex)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetCurrentCharacterTeamIDs_Temp(team_type, teamIndex) or nil
end

function SM_Common_PlayerDetailData:GetCurrentCharacterTeamIDsConst_Temp(team_type, teamIndex)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetCurrentCharacterTeamIDsConst_Temp(team_type, teamIndex) or nil
end

function SM_Common_PlayerDetailData:GetCurrentTeamCharacterInstIDsConst()
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetCurrentTeamCharacterIDsConst() or nil
end

function SM_Common_PlayerDetailData:GetCurrentTeamCharacterCIDsConst()
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetCurrentTeamCharacterCharacterIDsConst() or nil
end

function SM_Common_PlayerDetailData:IsNormalTeam()
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:IsNormalTeam()
end

function SM_Common_PlayerDetailData:GetCurTeamTemporaryLiquid()
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetCurTeamTemporaryLiquid() or nil
end

function SM_Common_PlayerDetailData:RegisterOnTemporary_Liquid_Pool_Change(lua_object, callback, ...)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:RegisterOnTemporary_Liquid_Pool_Change(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterOnTemporary_Liquid_Pool_Change(bind_id)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:UnRegisterOnTemporary_Liquid_Pool_Change(bind_id)
  end
end

function SM_Common_PlayerDetailData:CheckCanEnterDungeon(team_type, teamIndex)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:CheckCanEnterDungeon(team_type, teamIndex) or false
end

function SM_Common_PlayerDetailData:GetCurTeamTmpCharacters()
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetCurTeamTmpCharacters() or nil
end

function SM_Common_PlayerDetailData:GetTmpCharacterTableByID(ID)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetTmpCharacterTableByID(ID) or nil
end

function SM_Common_PlayerDetailData:GetTmpCharacterDataBy_CharacterID(CharacterID)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetTmpCharacterDataBy_CharacterID(CharacterID) or nil
end

function SM_Common_PlayerDetailData:GetTmpCharacterDataBy_InstID(InstID)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetTmpCharacterDataBy_InstID(InstID) or nil
end

function SM_Common_PlayerDetailData:RegisterTmpTeamChange(lua_object, callback, ...)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:RegisterTmpTeamChange(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterTmpTeamChange(bind_id)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:UnRegisterTmpTeamChange(bind_id)
  end
end

function SM_Common_PlayerDetailData:SetMainRoleToCurTeam()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:SetMainRoleToCurTeam()
  end
end

function SM_Common_PlayerDetailData:RegisterLAChangeCharacter(lua_object, callback, ...)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:RegisterChangeCharacterLAChange(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterLAChangeCharacter(bind_id)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:UnRegisterChangeCharacterLAChange(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterOnTmpTeamCharacterChange(luaobject, callback, ...)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:RegisterOnTmpTeamCharacterChange(luaobject, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterOnTmpTeamCharacterChange(bind_id)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:UnRegisterOnTmpTeamCharacterChange(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterOnMainCharacterChange(lua_object, callback, ...)
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:RegisterOnMainCharacterChange(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterOnMainCharacterChange(bind_id)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:UnRegisterOnMainCharacterChange(bind_id)
  end
end

function SM_Common_PlayerDetailData:GetMainCharacterInfo()
  local TeamData = self:GetSubModuleSystem("TeamData")
  return nil ~= TeamData and TeamData:GetMainCharacterInfo() or nil
end

function SM_Common_PlayerDetailData:GM_SetCharacterToTeam(characterid, slot)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:GM_SetCharacterToTeam(characterid, slot)
  end
end

function SM_Common_PlayerDetailData:GetTeamByTypeAndID(team_type, team_ids)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if TeamData then
    return TeamData:GetTeamByTypeAndID(team_type, team_ids)
  else
    return nil
  end
end

function SM_Common_PlayerDetailData:GM_SetCharacterToTeamNew(slot, characterID)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:GM_SetCharacterToTeamNew(slot, characterID)
  end
end

function SM_Common_PlayerDetailData:GetCurrentTeamType()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:GetCurrentTeamType()
  end
end

function SM_Common_PlayerDetailData:GetCurTeamID()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:GetCurTeamID()
  end
end

function SM_Common_PlayerDetailData:GetCurrentTeamID()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:GetCurrentTeamID()
  end
end

function SM_Common_PlayerDetailData:GetCurrentTeamData()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if TeamData then
    return TeamData:GetCurrentTeamData()
  else
    return nil
  end
end

function SM_Common_PlayerDetailData:SetTeamCharacterIDList(teamIndex, character_inst_id_list, teamType)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if TeamData then
    return TeamData:SetTeamCharacterIDList(teamIndex, character_inst_id_list, teamType)
  else
    return nil
  end
end

function SM_Common_PlayerDetailData:ActiveClientCharacterTeam(showBlackScreen, Transform, Npc)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:ChangeToClientTeam(showBlackScreen, Transform, Npc)
  end
end

function SM_Common_PlayerDetailData:DeActiveClientCharacterTeam(showBlackScreen)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:DeActiveClientCharacterTeam(showBlackScreen)
  end
end

function SM_Common_PlayerDetailData:RegisterOnActiveClientCharacterTeam(luaobject, callback, ...)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:RegisterOnActiveClientCharacterTeam(luaobject, callback, ...)
  end
end

function SM_Common_PlayerDetailData:UnRegisterOnActiveClientCharacterTeam(bindId)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:UnRegisterOnActiveClientCharacterTeam(bindId)
  end
end

function SM_Common_PlayerDetailData:RegisterOnDeActiveClientCharacterTeam(luaobject, callback, ...)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:RegisterOnDeActiveClientCharacterTeam(luaobject, callback, ...)
  end
end

function SM_Common_PlayerDetailData:UnRegisterOnDeActiveClientCharacterTeam(bindId)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:UnRegisterOnDeActiveClientCharacterTeam(bindId)
  end
end

function SM_Common_PlayerDetailData:RequestTeamData(waitingList)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:RequestTeamData(waitingList)
  end
end

function SM_Common_PlayerDetailData:IsActiveCharacterMain()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:IsActiveCharacterMain()
  end
  return false
end

function SM_Common_PlayerDetailData:RegisterOnTeamRoleCreated(luaobject, callback, ...)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:RegisterOnTeamRoleCreated(luaobject, callback, ...)
  end
end

function SM_Common_PlayerDetailData:UnRegisterOnTeamRoleCreated(bindId)
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    TeamData:UnRegisterOnTeamRoleCreated(bindId)
  end
end

function SM_Common_PlayerDetailData:IsClientCharacterTeam()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:IsClientCharacterTeam()
  end
  return false
end

function SM_Common_PlayerDetailData:GetLastCharacterSlot()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:GetLastCharacterSlot()
  end
  return 0
end

function SM_Common_PlayerDetailData:GetCurrentMainRoleIDInTeam()
  local TeamData = self:GetSubModuleSystem("TeamData")
  if nil ~= TeamData then
    return TeamData:GetCurrentMainRoleIDInTeam()
  else
    return 0
  end
end

function SM_Common_PlayerDetailData:RegisterSwitchTempTeamDelegate(lua_object, callback, ...)
  local TeamSwitchTempTeamData = self:GetSubModuleSystem("PddTempTeam")
  return nil ~= TeamSwitchTempTeamData and TeamSwitchTempTeamData:RegisterSwitchTempTeam(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterSwitchTempTeamDelegate(bind_id)
  local TeamSwitchTempTeamData = self:GetSubModuleSystem("PddTempTeam")
  if nil ~= TeamSwitchTempTeamData then
    TeamSwitchTempTeamData:UnRegisterSwitchTempTeam(bind_id)
  end
end

function SM_Common_PlayerDetailData:SwitchTempTeamFromLA(Param)
  local TeamSwitchTempTeamData = self:GetSubModuleSystem("PddTempTeam")
  if nil ~= TeamSwitchTempTeamData then
    TeamSwitchTempTeamData:SwitchTempTeamFromLA(Param)
  end
end

function SM_Common_PlayerDetailData:SwitchTempTeamToMainTeam(Param)
  local TeamSwitchTempTeamData = self:GetSubModuleSystem("PddTempTeam")
  if nil ~= TeamSwitchTempTeamData then
    TeamSwitchTempTeamData:SwitchTempTeamToMainTeam(Param)
  end
end

function SM_Common_PlayerDetailData:GetTeamGemDataConst_Tmp(TeamIndex, teamType)
  local GemData = self:GetSubModuleSystem("GemData")
  return nil ~= GemData and GemData:GetTeamGemDataConst_Tmp(TeamIndex, teamType) or nil
end

function SM_Common_PlayerDetailData:RegisterOnTmpTeamGemDataChange(lua_object, callback, ...)
  local GemData = self:GetSubModuleSystem("GemData")
  return nil ~= GemData and GemData:RegisterOnTmpTeamGemDataChange(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterOnTmpTeamGemDataChange(bind_id)
  local GemData = self:GetSubModuleSystem("GemData")
  if nil ~= GemData then
    GemData:UnRegisterOnTmpTeamGemDataChange(bind_id)
  end
end

function SM_Common_PlayerDetailData:Request_EquipmentWear(equipment_uid, character_inst_id, local_resp)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:Request_Wear(equipment_uid, character_inst_id, local_resp)
end

function SM_Common_PlayerDetailData:Request_EquipmentUnWear(equipment_uid, character_inst_id, local_resp)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:Request_UnWear(equipment_uid, character_inst_id, local_resp)
end

function SM_Common_PlayerDetailData:Request_EquipmentAutoWear(character_inst_id, out_equip_uid_list)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:Request_AutoWear(character_inst_id, out_equip_uid_list)
end

function SM_Common_PlayerDetailData:Request_EquipmentLock(equipment_uid, lock_state, local_resp)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:Request_Lock(equipment_uid, lock_state, local_resp)
end

function SM_Common_PlayerDetailData:Request_EquipmentRefine(equipment_uid, cost_equipment_uid_list, cost_refine_material_count, local_resp)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:Request_Refine(equipment_uid, cost_equipment_uid_list, cost_refine_material_count, local_resp)
end

function SM_Common_PlayerDetailData:Request_EquipmentEnchant(equipment_uid, local_resp)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:Request_Enchant(equipment_uid, local_resp)
end

function SM_Common_PlayerDetailData:Request_EquipmentEnchantConfirm(equipment_uid, enchant_slot, local_resp)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:Request_EnchantConfirm(equipment_uid, enchant_slot, local_resp)
end

function SM_Common_PlayerDetailData:GetEquipmentIDByItemID(item_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentIDByItemID(item_id) or nil
end

function SM_Common_PlayerDetailData:GetItemIDByEquipmentID(equipment_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetItemIDByEquipmentID(equipment_tid) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentPublicTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentPublicTable(try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentPublicConfig(equipment_tid, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentPublicConfig(equipment_tid, try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentClientTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentClientTable(try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentClientConfig(equipment_tid, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentClientConfig(equipment_tid, try) or nil
end

function SM_Common_PlayerDetailData:IsMainEquipment(equipment_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:IsMainEquipment(equipment_tid)
end

function SM_Common_PlayerDetailData:GetMainEquipmentRefineTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentRefineTable(try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentRefineConfig(refine_id, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentRefineConfig(refine_id, try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantPoolTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantPoolTable(try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantPoolConfig(pool_id, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantPoolConfig(pool_id, try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantPublicTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantPublicTable(try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantPublicConfig(enchant_id, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantPublicConfig(enchant_id, try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantClientTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantClientTable(try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantClientConfig(enchant_id, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantClientConfig(enchant_id, try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentTable(try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentConfig(equipment_tid, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentConfig(equipment_tid, try) or nil
end

function SM_Common_PlayerDetailData:IsSubEquipment(equipment_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:IsSubEquipment(equipment_tid)
end

function SM_Common_PlayerDetailData:GetSubEquipmentAttrGroupTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentAttrGroupTable(try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentAttrGroupConfig(attr_group_id, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentAttrGroupConfig(attr_group_id, try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentAttrScaleTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentAttrScaleTable(try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentAttrScaleConfig(attr_scale_id, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentAttrScaleConfig(attr_scale_id, try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentSuitPublicTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentSuitPublicTable(try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentSuitPublicConfig(suit_id, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentSuitPublicConfig(suit_id, try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentSuitClientTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentSuitClientTable(try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentSuitClientConfig(suit_tid, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentSuitClientConfig(suit_tid, try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentBackstoryTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentBackstoryTable(try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantDisplayData(enchant_id, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantDisplayData(enchant_id, try) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantEffectDesc(enchant_id, level)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantEffectDesc(enchant_id, level) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantLevelMax(upgrade_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantLevelMax(upgrade_id) or 0
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantLevelMaxByEnchantID(enchant_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantLevelMaxByEnchantID(enchant_id) or 0
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantLevelFactor(upgrade_id, level)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantLevelFactor(upgrade_id, level) or nil
end

function SM_Common_PlayerDetailData:IsMainEquipmentEnchantLevelMax(enchant_id, level)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:IsMainEquipmentEnchantLevelMax(enchant_id, level) or false
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantEffect(enchant_id, level)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantEffect(enchant_id, level) or nil
end

function SM_Common_PlayerDetailData:GetEquipmentEnchantOccupiedCount(equipment_uid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentEnchantOccupiedCount(equipment_uid) or 0
end

function SM_Common_PlayerDetailData:IsEquipmentEnchantFull(equipment_uid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:IsEquipmentEnchantFull(equipment_uid) or false
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantBackstory(enchant_id, equipment_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantBackstory(enchant_id, equipment_tid) or nil
end

function SM_Common_PlayerDetailData:GetEquipmentSlotTable(try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentSlotTable(try) or nil
end

function SM_Common_PlayerDetailData:GetEquipmentSlotConfig(slot, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentSlotConfig(slot, try) or nil
end

function SM_Common_PlayerDetailData:GetEquipmentLevel(equipment_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentLevel(equipment_tid) or nil
end

function SM_Common_PlayerDetailData:GetEquipmentSlotID(equipment_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentSlotID(equipment_tid) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentAffixID(equipment_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentAffixID(equipment_tid) or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentAffixDesc(equipment_tid, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentAffixDesc(equipment_tid, try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentSuitEffectDesc(suit_tid, index, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentSuitEffectDesc(suit_tid, index, try) or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentSuitID(equipment_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentSuitID(equipment_tid) or nil
end

function SM_Common_PlayerDetailData:GetSuitEquipmentIDList(suit_tid, out_equipment_tid_list, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSuitEquipmentIDList(suit_tid, out_equipment_tid_list, try) or out_equipment_tid_list or {}
end

function SM_Common_PlayerDetailData:GetSubEquipmentAttributeGroupConfig(equipment_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentAttributeGroupConfig(equipment_tid) or nil
end

function SM_Common_PlayerDetailData:GetConstNumber(key)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetConstNumber(key) or nil
end

function SM_Common_PlayerDetailData:GetEquipmentSlotMax()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentSlotMax() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentSlot()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentSlot() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentRefineCostCountMax()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentRefineCostCountMax() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentRefineCostItemID()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentRefineCostItemID() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentRefineCostMoneyType()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentRefineCostMoneyType() or _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
end

function SM_Common_PlayerDetailData:GetMainEquipmentRefineCostMoneyCount()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentRefineCostMoneyCount() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentRefineLevelMin()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentRefineLevelMin() or 0
end

function SM_Common_PlayerDetailData:GetMainEquipmentRefineLevelMax()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentRefineLevelMax() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantCostItemID()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantCostItemID() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantCostItemCount()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantCostItemCount() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantRecycleRate()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantRecycleRate() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantSubsistenceAllowance()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantSubsistenceAllowance() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantSlotCountMax()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantSlotCountMax() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantCostMoneyType()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantCostMoneyType() or _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
end

function SM_Common_PlayerDetailData:GetMainEquipmentEnchantCostMoneyCount()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentEnchantCostMoneyCount() or nil
end

function SM_Common_PlayerDetailData:GetMainEquipmentDecomposeItemID()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainEquipmentDecomposeItemID() or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentDecomposeItemID()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentDecomposeItemID() or nil
end

function SM_Common_PlayerDetailData:GetMainAttributeCountMax()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetMainAttributeCountMax() or nil
end

function SM_Common_PlayerDetailData:GetSubAttributeCountMax()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubAttributeCountMax() or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentRefineCostCountMax()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentRefineCostCountMax() or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentRefineCostItemID()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentRefineCostItemID() or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentRefineCostMoneyType()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentRefineCostMoneyType() or _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
end

function SM_Common_PlayerDetailData:GetSubEquipmentRefineCostMoneyCount()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentRefineCostMoneyCount() or nil
end

function SM_Common_PlayerDetailData:GetSubEquipmentRefineLevelMax()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSubEquipmentRefineLevelMax() or nil
end

function SM_Common_PlayerDetailData:GetEquipmentData(equipment_uid, try)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentData(equipment_uid, try) or nil
end

function SM_Common_PlayerDetailData:CreatePreviewEquipmentData(equip_tid, opts)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:CreatePreviewEquipmentData(equip_tid, opts) or nil
end

function SM_Common_PlayerDetailData:CreatePreviewEquipmentDataByItemID(item_tid, opts)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:CreatePreviewEquipmentDataByItemID(item_tid, opts) or nil
end

function SM_Common_PlayerDetailData:HasEquipmentData(equipment_uid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:HasEquipmentData(equipment_uid)
end

function SM_Common_PlayerDetailData:GetEquipmentDataList(out_equipment_data_list)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentDataList(out_equipment_data_list) or out_equipment_data_list or {}
end

function SM_Common_PlayerDetailData:GetEquipmentItemData(equipment_uid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentItemData(equipment_uid) or nil
end

function SM_Common_PlayerDetailData:GetAllEquipmentItemDataMap()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetAllEquipmentItemDataMap() or nil
end

function SM_Common_PlayerDetailData:GetAllEquipmentItemDataList(out_equipment_item_data_list)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetAllEquipmentItemDataList(out_equipment_item_data_list) or out_equipment_item_data_list or {}
end

function SM_Common_PlayerDetailData:GetCharacterEquipmentData(character_inst_id, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(character_inst_id, data_source, override_source)
  if nil ~= aggregate_data then
    return aggregate_data.equipment_data
  end
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetCharacterEquipmentData(character_inst_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterEquipmentAttributeMap(character_inst_id, specify_attribute_map, out_attribute_map, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(character_inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.equipment_data then
    return aggregate_data.equipment_data:GetAttributeBriefDataMap(out_attribute_map or {}, specify_attribute_map)
  end
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetCharacterEquipmentAttributeMap(character_inst_id, specify_attribute_map, out_attribute_map) or {}
end

function SM_Common_PlayerDetailData:GetCharacterEquipmentAttributeDisplayList(character_inst_id, specify_attribute_map, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(character_inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.equipment_data then
    local attribute_data_map = self:BorrowTempTable()
    aggregate_data.equipment_data:GetAttributeDataMap(aggregate_data.attribute_data_map, attribute_data_map, specify_attribute_map)
    if nil ~= specify_attribute_map then
      for attr_enum in pairs(specify_attribute_map) do
        if nil == attribute_data_map[attr_enum] then
          attribute_data_map[attr_enum] = self.OutsideAttribute.Utility:BuildAttributeData(attr_enum)
        end
      end
    end
    local display_data_list = self.OutsideAttribute.Utility:BuildAttributeDisplayDataList(attribute_data_map, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment)
    for _, display_data in pairs(display_data_list) do
      display_data.Value = display_data.ExtraValue or display_data.BaseValue
    end
    self:ReturnTempTable(attribute_data_map)
    return display_data_list
  end
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetCharacterEquipmentAttributeDisplayList(character_inst_id, specify_attribute_map) or {}
end

function SM_Common_PlayerDetailData:GetEquipmentSuitDisplayData(suit_tid)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentSuitDisplayData(suit_tid) or nil
end

function SM_Common_PlayerDetailData:GetCharacterEquipmentSuitDisplayDataSorter(left, right)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData.CharacterEquipmentSuitDisplayDataSorter or nil
end

function SM_Common_PlayerDetailData:GetCharacterEquipmentSuitDisplayDataList(character_inst_id, out_data_list, active_only, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(character_inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.equipment_data then
    out_data_list = out_data_list or {}
    local EquipmentData = self:GetSubModuleSystem("EquipmentData")
    for _, suit_data in ipairs(aggregate_data.equipment_data.SuitList) do
      if not active_only or suit_data:IsActive() then
        local display_data = nil ~= EquipmentData and EquipmentData:GetEquipmentSuitDisplayData(suit_data.TID) or nil
        if nil ~= display_data then
          for index = 1, #display_data.effect_list do
            display_data.effect_list[index].is_active = suit_data:IsActive(index)
          end
          out_data_list[#out_data_list + 1] = display_data
        end
      end
    end
    table.sort(out_data_list, EquipmentData.CharacterEquipmentSuitDisplayDataSorter)
    return out_data_list
  end
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetCharacterEquipmentSuitDisplayDataList(character_inst_id, out_data_list, active_only) or out_data_list or {}
end

function SM_Common_PlayerDetailData:CollectCharacterEquipmentSuitAffixIDList(character_inst_id, out_affix_id_list, active_only, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(character_inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.equipment_data then
    return aggregate_data.equipment_data:CollectSuitAffixID(out_affix_id_list or {}, active_only)
  end
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:CollectCharacterEquipmentSuitAffixIDList(character_inst_id, out_affix_id_list, active_only) or out_affix_id_list or {}
end

function SM_Common_PlayerDetailData:IsMainEquipmentRefineFunctionUnlocked()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:IsMainEquipmentRefineFunctionUnlocked()
end

function SM_Common_PlayerDetailData:IsSubEquipmentRefineFunctionUnlocked()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:IsSubEquipmentRefineFunctionUnlocked()
end

function SM_Common_PlayerDetailData:GetEquipmentAutoMatchRefineMaterial(equipment_uid, out_cost_equipment_data_list)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetEquipmentAutoMatchRefineMaterial(equipment_uid, out_cost_equipment_data_list) or nil
end

function SM_Common_PlayerDetailData:IsMainEquipmentEnchantFunctionUnlocked()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:IsMainEquipmentEnchantFunctionUnlocked()
end

function SM_Common_PlayerDetailData:GetEquipmentDecomposePreview(equipment_data_list, out_item_id_count_list)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    local item_id_count_list, money_count = EquipmentData:GetDecomposePreview(equipment_data_list, out_item_id_count_list)
    return item_id_count_list, money_count
  else
    return out_item_id_count_list or {}, 0
  end
end

function SM_Common_PlayerDetailData:GetEquipmentFilterContext()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetFilterContext() or nil
end

function SM_Common_PlayerDetailData:SetEquipmentFilterContext(filter_context)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:SetFilterContext(filter_context)
  end
end

function SM_Common_PlayerDetailData:GetEquipmentFilterFunction()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    return EquipmentData.FilterFunction
  end
end

function SM_Common_PlayerDetailData:FilterEquipmentData(filter_context, in_equipment_data_list, out_equipment_data_list)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:FilterEquipmentData(filter_context, in_equipment_data_list, out_equipment_data_list) or in_equipment_data_list
end

function SM_Common_PlayerDetailData:GetEquipmentSorterContext()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:GetSorterContext() or nil
end

function SM_Common_PlayerDetailData:SetEquipmentSorterContext(sorter_context)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:SetSorterContext(sorter_context)
  end
end

function SM_Common_PlayerDetailData:GetEquipmentSorterFunction()
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    return EquipmentData.SorterFunction
  end
end

function SM_Common_PlayerDetailData:SortEquipmentData(sorter_context, equipment_data_list)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:SortEquipmentData(sorter_context, equipment_data_list)
  end
end

function SM_Common_PlayerDetailData:CollectCharacterEquipmentAffixIDList(character_inst_id, out_affix_id_list, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(character_inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.equipment_data then
    out_affix_id_list = out_affix_id_list or {}
    local EquipmentData = self:GetSubModuleSystem("EquipmentData")
    local main_slot = nil ~= EquipmentData and EquipmentData:GetMainEquipmentSlot() or nil
    local main_equipment = nil ~= main_slot and aggregate_data.equipment_data:GetEquipmentInSlot(main_slot) or nil
    if nil ~= main_equipment and nil ~= main_equipment.AffixID and main_equipment.AffixID > 0 and nil == _SP.FindValueKeyInTbl(out_affix_id_list, main_equipment.AffixID) then
      out_affix_id_list[#out_affix_id_list + 1] = main_equipment.AffixID
    end
    return aggregate_data.equipment_data:CollectSuitAffixID(out_affix_id_list, true)
  end
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:CollectCharacterEquipmentAffixIDList(character_inst_id, out_affix_id_list) or out_affix_id_list or {}
end

function SM_Common_PlayerDetailData:RegisterEquipmentAddDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterAddDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentAddDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterAddDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentDataChangedDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterEquipmentDataChangedDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentDataChangedDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterEquipmentDataChangedDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentRemoveDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterRemoveDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentRemoveDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterRemoveDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentItemDataAddDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterEquipmentItemDataAddDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentItemDataAddDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterEquipmentItemDataAddDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentItemDataRemoveDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterEquipmentItemDataRemoveDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentItemDataRemoveDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterEquipmentItemDataRemoveDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentWearDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterWearDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentWearDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterWearDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentUnWearDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterUnWearDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentUnWearDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterUnWearDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentLockDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterLockDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentLockDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterLockDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentRefineDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterRefineDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentRefineDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterRefineDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentEnchantDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterEnchantDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentEnchantDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterEnchantDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterEquipmentEnchantConfirmDelegate(lua_object, callback, ...)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  return nil ~= EquipmentData and EquipmentData:RegisterEnchantConfirmDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterEquipmentEnchantConfirmDelegate(bind_id)
  local EquipmentData = self:GetSubModuleSystem("EquipmentData")
  if nil ~= EquipmentData then
    EquipmentData:UnRegisterEnchantConfirmDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterCharacterConstellationActive(luaObject, luaCallback, ...)
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    return ConstellationData:RegisterCharacterConstellationActive(luaObject, luaCallback, ...)
  end
end

function SM_Common_PlayerDetailData:UnRegisterCharacterConstellationActive(bindID)
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    ConstellationData:UnRegisterCharacterConstellationActive(bindID)
  end
end

function SM_Common_PlayerDetailData:RegisterConstellationDataChangedDelegate(lua_object, callback, ...)
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  return nil ~= ConstellationData and ConstellationData:RegisterConstellationDataChangedDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterConstellationDataChangedDelegate(bind_id)
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if nil ~= ConstellationData then
    ConstellationData:UnRegisterConstellationDataChangedDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:GetCharacterConstellationDisplayInfo(character_id)
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    return ConstellationData:GetCharacterConstellationDisplayInfo(character_id)
  end
end

function SM_Common_PlayerDetailData:GetCharacterConstellationLevel(inst_id, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.constellation_data then
    return aggregate_data.constellation_data.level
  end
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    return ConstellationData:GetCharacterConstellationLevel(inst_id)
  end
end

function SM_Common_PlayerDetailData:GetCharacterConstellationLevelByCharacterID(character_id, data_source, override_source)
  return self:GetCharacterConstellationLevel(self:GetInstIDByCharacterID(character_id, data_source, true), data_source, override_source)
end

function SM_Common_PlayerDetailData:GetAffixesFromConstellation(inst_id_list, data_source, override_source, out_affix_map)
  local result = out_affix_map or {}
  local formal_inst_id_list = self:BorrowTempTable()
  for _, inst_id in pairs(inst_id_list or {}) do
    local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
    if nil ~= aggregate_data and nil ~= aggregate_data.constellation_data then
      result[inst_id] = _SP.CopyTable(aggregate_data.constellation_data.affix_id_list, {})
    else
      local debug_affix_id_list = nil ~= self.AutoFightTeam and self.AutoFightTeam:GetDebugConstellationAffixes(inst_id) or nil
      if nil ~= debug_affix_id_list then
        result[inst_id] = _SP.CopyTable(debug_affix_id_list, {})
        _SP.Logger.LogWithGFrameNumber("[CharacterTmpTeamDebug] ConstellationAffixesProvided InstID=%s AffixCount=%s Source=AutoFightTeamDebugCache", tostring(inst_id), tostring(#debug_affix_id_list))
      else
        formal_inst_id_list[#formal_inst_id_list + 1] = inst_id
      end
    end
  end
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  local formal_result = nil ~= ConstellationData and ConstellationData:GetAffixesFromConstellation(formal_inst_id_list) or nil
  for inst_id, affix_id_list in pairs(formal_result or {}) do
    result[inst_id] = affix_id_list
  end
  self:ReturnTempTable(formal_inst_id_list)
  return result
end

function SM_Common_PlayerDetailData:GetSkillExtraLevelFromConstellation(inst_id, out_skill_type_level_map, data_source, override_source)
  out_skill_type_level_map = out_skill_type_level_map or {}
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.constellation_data then
    for skill_type, extra_level in pairs(aggregate_data.constellation_data.skill_extra_level_map) do
      out_skill_type_level_map[skill_type] = (out_skill_type_level_map[skill_type] or 0) + extra_level
    end
    return out_skill_type_level_map
  end
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if nil ~= ConstellationData then
    ConstellationData:GetSkillExtraLevelFromConstellation(inst_id, out_skill_type_level_map)
  end
  return out_skill_type_level_map
end

function SM_Common_PlayerDetailData:GetMaxConstellationLevel()
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    return ConstellationData:GetMaxConstellationLevel()
  end
end

function SM_Common_PlayerDetailData:GetConstellationState(inst_id, point, data_source, override_source)
  local aggregate_data = self:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if nil ~= aggregate_data and nil ~= aggregate_data.constellation_data then
    return point <= aggregate_data.constellation_data.level and UE.EConstellationState.Activated or UE.EConstellationState.Deactivated
  end
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    return ConstellationData:GetConstellationState(inst_id, point)
  end
  return UE.EConstellationState.Deactivated
end

function SM_Common_PlayerDetailData:GetActiveConstellationAudioInfo(character_id, point)
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    local voiceID, voiceWeight = ConstellationData:GetActiveConstellationAudioInfo(character_id, point)
    return voiceID, voiceWeight
  else
    return nil, nil
  end
end

function SM_Common_PlayerDetailData:IsActiveConstellationCostEnough(character_id)
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    return ConstellationData:IsActiveConstellationCostEnough(character_id)
  end
end

function SM_Common_PlayerDetailData:GetActiveConstellationCostInfo(character_id)
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    return ConstellationData:GetActiveConstellationCostInfo(character_id)
  else
    return nil
  end
end

function SM_Common_PlayerDetailData:Request_ActiveConstellation(inst_id, point)
  local ConstellationData = self:GetSubModuleSystem("ConstellationData")
  if ConstellationData then
    ConstellationData:Request_ActiveConstellation(inst_id, point)
  end
end

function SM_Common_PlayerDetailData:ResolveCharacterOverrideData(inst_id, data_source, override_source)
  if self.OverrideDataSystem == nil then
    return nil
  end
  local source_enum = _SP.DataManager.DataEnumTypeConfig.CharacterOverrideSource
  if nil ~= data_source and data_source ~= self.CharacterDataSource.Override or override_source == source_enum.None then
    return nil
  end
  return self.OverrideDataSystem:GetCharacterOverrideData(inst_id, override_source)
end

function SM_Common_PlayerDetailData:StartCharacterOverride(inst_id, source, override_id, options)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:StartCharacterOverride(inst_id, source, override_id, options) or false
end

function SM_Common_PlayerDetailData:StartCurrentTeamOverride(source, override_id, options)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:StartCurrentTeamOverride(source, override_id, options) or false
end

function SM_Common_PlayerDetailData:StopCharacterOverride(inst_id, source)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:StopCharacterOverride(inst_id, source) or false
end

function SM_Common_PlayerDetailData:StopCurrentTeamOverride(source)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:StopCurrentTeamOverride(source) or false
end

function SM_Common_PlayerDetailData:IsCharacterCanBeOverride(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterCanBeOverride(inst_id, override_id) or false
end

function SM_Common_PlayerDetailData:IsCharacterLevelCanBeOverride(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterLevelCanBeOverride(inst_id, override_id) or false
end

function SM_Common_PlayerDetailData:IsCharacterTalentCanBeOverride(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterTalentCanBeOverride(inst_id, override_id) or false
end

function SM_Common_PlayerDetailData:IsCharacterConstellationCanBeOverride(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterConstellationCanBeOverride(inst_id, override_id) or false
end

function SM_Common_PlayerDetailData:IsCharacterMotiveIDCanBeOverride(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterMotiveIDCanBeOverride(inst_id, override_id) or false
end

function SM_Common_PlayerDetailData:IsCharacterMotiveTrainingCanBeOverride(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterMotiveTrainingCanBeOverride(inst_id, override_id) or false
end

function SM_Common_PlayerDetailData:IsCharacterMainEquipmentCanBeOverride(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterMainEquipmentCanBeOverride(inst_id, override_id) or false
end

function SM_Common_PlayerDetailData:IsCharacterSubEquipmentCanBeOverride(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterSubEquipmentCanBeOverride(inst_id, override_id) or false
end

function SM_Common_PlayerDetailData:IsCharacterHPCanBeOverride(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterHPCanBeOverride(inst_id, override_id) or false
end

function SM_Common_PlayerDetailData:IsCharacterOverridden(inst_id, source)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:IsCharacterOverridden(inst_id, source) or false
end

function SM_Common_PlayerDetailData:GetCharacterCurrentOverride(inst_id)
  if self.OverrideDataSystem ~= nil then
    return self.OverrideDataSystem:GetCharacterCurrentOverride(inst_id)
  end
  return _SP.DataManager.DataEnumTypeConfig.CharacterOverrideSource.None, 0
end

function SM_Common_PlayerDetailData:GetCharacterOverridePreviewData(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:GetCharacterOverridePreviewData(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:GetCharacterOverridePreviewDataByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:GetCharacterOverridePreviewDataByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideLevel(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideLevel(character_id, override_id) or 0
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideBreakLevel(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideBreakLevel(character_id, override_id) or 0
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideLevelAttributeDataMap(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideLevelAttributeDataMap(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideTalentData(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideTalentData(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideTalentNodeLevel(character_id, override_id, node_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideTalentNodeLevel(character_id, override_id, node_id) or 0
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideTalentAttributeDataMap(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideTalentAttributeDataMap(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideConstellationData(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideConstellationData(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideConstellationLevel(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideConstellationLevel(character_id, override_id) or 0
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideConstellationAttributeDataMap(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideConstellationAttributeDataMap(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideMotiveData(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideMotiveData(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideMotiveAttributeDataMap(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideMotiveAttributeDataMap(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideEquipmentData(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideEquipmentData(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideEquipmentInSlot(character_id, override_id, slot)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideEquipmentInSlot(character_id, override_id, slot) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideEquipmentAttributeDataMap(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideEquipmentAttributeDataMap(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideAttributeDataMap(character_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideAttributeDataMap(character_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideAttributeValue(character_id, override_id, attr_enum)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideAttributeValue(character_id, override_id, attr_enum) or 0
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideLevelByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideLevelByInstID(inst_id, override_id) or 0
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideBreakLevelByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideBreakLevelByInstID(inst_id, override_id) or 0
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideLevelAttributeDataMapByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideLevelAttributeDataMapByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideTalentDataByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideTalentDataByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideTalentNodeLevelByInstID(inst_id, override_id, node_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideTalentNodeLevelByInstID(inst_id, override_id, node_id) or 0
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideTalentAttributeDataMapByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideTalentAttributeDataMapByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideConstellationDataByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideConstellationDataByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideConstellationLevelByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideConstellationLevelByInstID(inst_id, override_id) or 0
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideConstellationAttributeDataMapByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideConstellationAttributeDataMapByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideMotiveDataByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideMotiveDataByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideMotiveAttributeDataMapByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideMotiveAttributeDataMapByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideEquipmentDataByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideEquipmentDataByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideEquipmentInSlotByInstID(inst_id, override_id, slot)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideEquipmentInSlotByInstID(inst_id, override_id, slot) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideEquipmentAttributeDataMapByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideEquipmentAttributeDataMapByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideAttributeDataMapByInstID(inst_id, override_id)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideAttributeDataMapByInstID(inst_id, override_id) or nil
end

function SM_Common_PlayerDetailData:PreviewCharacterOverrideAttributeValueByInstID(inst_id, override_id, attr_enum)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:PreviewCharacterOverrideAttributeValueByInstID(inst_id, override_id, attr_enum) or 0
end

function SM_Common_PlayerDetailData:RegisterCharacterOverrideSourceDelegate(lua_object, callback, ...)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:RegisterCharacterOverrideSourceDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterCharacterOverrideSourceDelegate(bind_id)
  if self.OverrideDataSystem ~= nil then
    self.OverrideDataSystem:UnRegisterCharacterOverrideSourceDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:RegisterCharacterOverrideApplyDelegate(lua_object, callback, ...)
  return self.OverrideDataSystem ~= nil and self.OverrideDataSystem:RegisterCharacterOverrideApplyDelegate(lua_object, callback, ...) or -1
end

function SM_Common_PlayerDetailData:UnRegisterCharacterOverrideApplyDelegate(bind_id)
  if self.OverrideDataSystem ~= nil then
    self.OverrideDataSystem:UnRegisterCharacterOverrideApplyDelegate(bind_id)
  end
end

function SM_Common_PlayerDetailData:Request_ChangeGuideBookGuidingCharacter(character_id, local_resp)
  self.GuideBookData:Request_ChangeGuidingCharacter(character_id, local_resp)
end

function SM_Common_PlayerDetailData:Request_ChangeGuideBookMaterialSwitchState(state, local_resp)
  self.GuideBookData:Request_ChangeMaterialSwitchState(state, local_resp)
end

function SM_Common_PlayerDetailData:GetGuideBookGuidingCharacterID()
  return self.GuideBookData:GetGuidingCharacterID()
end

function SM_Common_PlayerDetailData:GetGuideBookMaterialSwitchState()
  return self.GuideBookData:GetMaterialSwitchState()
end

function SM_Common_PlayerDetailData:GetGuideBookMaterialSourceData(source_id)
  return self.GuideBookData:GetGuideBookMaterialSourceData(source_id)
end

function SM_Common_PlayerDetailData:IsGuideBookMaterialSourceReachable(source_id, out_reachable_data)
  return self.GuideBookData:IsGuideBookMaterialSourceReachable(source_id, out_reachable_data)
end

function SM_Common_PlayerDetailData:GotoGuideBookMaterialSource(source_id)
  return self.GuideBookData:GotoGuideBookMaterialSource(source_id)
end

function SM_Common_PlayerDetailData:GetCharacterMotiveGuideData(character_id)
  return self.GuideBookData:GetCharacterMotiveGuideData(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterEquipmentGuideData(character_id)
  return self.GuideBookData:GetCharacterEquipmentGuideData(character_id)
end

function SM_Common_PlayerDetailData:GetCharacterTeamGuidePlanList(main_character_id)
  return self.GuideBookData:GetCharacterTeamGuidePlanList(main_character_id)
end

function SM_Common_PlayerDetailData:GetCharacterGuideBookMaterialRequirement(character_id, insufficient_only, use_max_world_level, out_material_data_by_group)
  return self.GuideBookData:GetCharacterGuideBookMaterialRequirement(character_id, insufficient_only, use_max_world_level, out_material_data_by_group)
end

function SM_Common_PlayerDetailData:GetCharacterGuideBookMaterialSource(character_id, insufficient_only, use_max_world_level, out_source_data_by_group)
  return self.GuideBookData:GetCharacterGuideBookMaterialSource(character_id, insufficient_only, use_max_world_level, out_source_data_by_group)
end

function SM_Common_PlayerDetailData:RegisterGuideBookGuidingCharacterChangedDelegate(lua_object, callback, ...)
  return self.GuideBookData:RegisterGuidingCharacterChangedDelegate(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterGuideBookGuidingCharacterChangedDelegate(bind_id)
  self.GuideBookData:UnRegisterGuidingCharacterChangedDelegate(bind_id)
end

function SM_Common_PlayerDetailData:RegisterGuideBookMaterialSwitchStateChangedDelegate(lua_object, callback, ...)
  return self.GuideBookData:RegisterMaterialSwitchStateChangedDelegate(lua_object, callback, ...)
end

function SM_Common_PlayerDetailData:UnRegisterGuideBookMaterialSwitchStateChangedDelegate(bind_id)
  self.GuideBookData:UnRegisterMaterialSwitchStateChangedDelegate(bind_id)
end

function SM_Common_PlayerDetailData:BorrowTempTable(no_log)
  if self.TempTablePool == nil then
    self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("PlayerDetailData")
  end
  return self.TempTablePool:BorrowTempTable(not self:GetEnableDebug() or no_log)
end

function SM_Common_PlayerDetailData:ReturnTempTable(temp_table, no_log)
  if self.TempTablePool == nil then
    return
  end
  self.TempTablePool:ReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_PlayerDetailData:RecursiveReturnTempTable(temp_table, no_log)
  if self.TempTablePool == nil then
    return
  end
  self.TempTablePool:RecursiveReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_PlayerDetailData:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(error_code)
  end
end

function SM_Common_PlayerDetailData:SendRequestCurTeamData()
  local TeamData = self:GetSubModuleSystem("TeamData")
  TeamData:SendRequestCurTeamData()
end

return SM_Common_PlayerDetailData
