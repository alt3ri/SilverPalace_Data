local SM_Common_HomesteadButler = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_HomesteadButler.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HomesteadButler/SMC_Common_HomesteadButler"):New()
SM_Common_HomesteadButler.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_HomesteadButler/SL_Common_HomesteadButler"):New()

function SM_Common_HomesteadButler:OnConstruct(MainModuleConfig)
  if MainModuleConfig.ModuleType == _SP.CommonDefine.ModuleType.HomeDecorate then
    self.bInHomeDecorateMainModule = true
  end
  self.HomesteadButlerSystem = self:GetSubModuleSystem("HomesteadButler")
end

function SM_Common_HomesteadButler:OnInitialize(MainModuleConfig)
end

function SM_Common_HomesteadButler:OnUnInitialize()
end

function SM_Common_HomesteadButler:IsInHomeDecorateMainModule()
  return self.bInHomeDecorateMainModule or false
end

function SM_Common_HomesteadButler:GetHomesteadButlerSystem()
  return self.HomesteadButlerSystem
end

function SM_Common_HomesteadButler:RequestHouseInteriorResident(houseId, characterIdList, butlerCharacterId)
  if not self.HomesteadButlerSystem then
    return
  end
  self.HomesteadButlerSystem:RequestHouseInteriorResident(houseId, characterIdList, butlerCharacterId)
end

function SM_Common_HomesteadButler:RequestHouseButlerInfo(HouseID)
  if not self.HomesteadButlerSystem then
    _SP.Logger.LogWarn("SM_Common_HomesteadButler:ReqCurrentHouseButlerInfo ")
    return
  end
  self.HomesteadButlerSystem:RequestHouseButlerInfo(HouseID)
end

function SM_Common_HomesteadButler:RegisterOnHouseResidentDelegate(luaObject, callback, ...)
  return self.HomesteadButlerSystem:RegisterOnHouseResidentDelegate(luaObject, callback, ...)
end

function SM_Common_HomesteadButler:UnRegisterOnHouseResidentDelegate(bindId)
  self.HomesteadButlerSystem:UnRegisterOnHouseResidentDelegate(bindId)
end

function SM_Common_HomesteadButler:RegisterOnHouseButlerInfoDelegate(luaObject, callback, ...)
  if self.HomesteadButlerSystem then
    return self.HomesteadButlerSystem:RegisterOnHouseButlerInfoDelegate(luaObject, callback, ...)
  end
end

function SM_Common_HomesteadButler:UnRegisterOnHouseButlerInfoDelegate(bindId)
  if self.HomesteadButlerSystem then
    self.HomesteadButlerSystem:UnRegisterOnHouseButlerInfoDelegate(bindId)
  end
end

function SM_Common_HomesteadButler:RegisterOnHouseButlerPendingDelegate(luaObject, callback, ...)
  if self.HomesteadButlerSystem then
    return self.HomesteadButlerSystem:RegisterOnHouseButlerPendingDelegate(luaObject, callback, ...)
  end
end

function SM_Common_HomesteadButler:UnRegisterOnHouseButlerPendingDelegate(bindId)
  if self.HomesteadButlerSystem then
    self.HomesteadButlerSystem:UnRegisterOnHouseButlerPendingDelegate(bindId)
  end
end

function SM_Common_HomesteadButler:OpenButlerUI()
  local UIParam = {}
  return _SP.SystemFunctionController:SwitchMutexGroup("HomesteadButlerUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SM_Common_HomesteadButler", UIParam)
end

function SM_Common_HomesteadButler:OpenButlerSkillUI(HouseID, SkillGroupID)
  local UIParam = {HouseID = HouseID, SkillGroupID = SkillGroupID}
  return _SP.SystemFunctionController:SwitchMutexGroup("HomesteadButlerSkillUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SM_Common_HomesteadButler", UIParam)
end

function SM_Common_HomesteadButler:OpenButlerSkillRewardGainUI()
  local UIParam = {}
  return _SP.SystemFunctionController:SwitchMutexGroup("HomesteadButlerSkillRewardGainUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SM_Common_HomesteadButler", UIParam)
end

function SM_Common_HomesteadButler:_OnHouseInteriorResidentUIOpen()
end

function SM_Common_HomesteadButler:_OnHouseInteriorResidentUIClose()
end

function SM_Common_HomesteadButler:OpenHouseInteriorButlerSkillRewardGainUIOnCharacterInteract()
end

function SM_Common_HomesteadButler:_OnHouseInteriorButlerSkillRewardGainUIOpen()
end

function SM_Common_HomesteadButler:_OnHouseInteriorButlerSkillRewardGainUIClose()
end

function SM_Common_HomesteadButler:GetHouseButlerCharacterUIDByHouseID(houseID)
  if not houseID then
    return nil
  end
  if not self.HomesteadButlerSystem then
    return nil
  end
  local ButlerCharacterUID = self.HomesteadButlerSystem:GetCurrentHouseButlerCharacterUID(houseID)
  return ButlerCharacterUID
end

function SM_Common_HomesteadButler:GetHouseResidentCharacterUIDListByHouseID(houseID)
  if not houseID then
    return {}
  end
  if not self.HomesteadButlerSystem then
    return {}
  end
  local CharacterUIDList = self.HomesteadButlerSystem:GetHouseResidentCharacterUIDListByHouseID(houseID)
  return CharacterUIDList
end

function SM_Common_HomesteadButler:GetHouseButlerCharacterIDByHouseID(houseID)
  if not houseID then
    return nil
  end
  local ButlerCharacterUID = self.HomesteadButlerSystem:GetCurrentHouseButlerCharacterUID(houseID)
  if ButlerCharacterUID then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      return PlayerDetailDataModule:GetCharacterIDByInstID(ButlerCharacterUID)
    else
      return nil
    end
  end
  return ButlerCharacterUID
end

function SM_Common_HomesteadButler:GetHouseResidentCharacterIDListByHouseID(houseID)
  if not houseID then
    return {}
  end
  if not self.HomesteadButlerSystem then
    return {}
  end
  local CharacterIDList = {}
  local CharacterUIDList = self.HomesteadButlerSystem:GetHouseResidentCharacterUIDListByHouseID(houseID)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    for i = 1, #CharacterUIDList do
      CharacterIDList[i] = PlayerDetailDataModule:GetCharacterIDByInstID(CharacterUIDList[i])
    end
  end
  return CharacterIDList
end

function SM_Common_HomesteadButler:GetHouseResidentMaxCountByHouseID(houseID)
  if not houseID then
    return 0
  end
  local P_HouseInteriorTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTable)
  if nil == P_HouseInteriorTable then
    return 0
  end
  for _, DataRow in pairs(P_HouseInteriorTable) do
    if DataRow.HouseID == houseID then
      return DataRow.ResidentCount or 0
    end
  end
  return 0
end

function SM_Common_HomesteadButler:GetHouseResidentAffinityLevelByHouseID(houseID)
  if not houseID then
    return 0
  end
  local P_HouseInteriorTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTable)
  if nil == P_HouseInteriorTable then
    return 0
  end
  for _, DataRow in pairs(P_HouseInteriorTable) do
    if DataRow.HouseID == houseID then
      return DataRow.ResidentIntimacyLevel or 0
    end
  end
  return 0
end

function SM_Common_HomesteadButler:IsHouseResidentSameGender(houseID)
  if not houseID then
    return false
  end
  local P_HouseInteriorTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTable)
  if nil == P_HouseInteriorTable then
    return false
  end
  for _, DataRow in pairs(P_HouseInteriorTable) do
    if DataRow.HouseID == houseID then
      return DataRow.SameGender or false
    end
  end
  return false
end

function SM_Common_HomesteadButler:IsHouseResidentGenderReached(characterID, houseID)
  if not characterID or not houseID then
    return false
  end
  if not self:IsHouseResidentSameGender(houseID) then
    return true
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    return false
  end
  local CharacterConfig = PlayerDetailDataModule:GetCharacterPublicConfig(characterID)
  if not CharacterConfig then
    return false
  end
  local ResidentList = self:GetHouseResidentCharacterIDListByHouseID(houseID)
  for _, id in pairs(ResidentList) do
    local publicConfig = PlayerDetailDataModule:GetCharacterPublicConfig(id)
    if publicConfig and publicConfig.Gender_Type ~= CharacterConfig.Gender_Type then
      return false
    end
  end
  return true
end

function SM_Common_HomesteadButler:IsCharacterButler(characterID)
  if not self.HomesteadButlerSystem then
    return false
  end
  return self.HomesteadButlerSystem:IsCharacterButler(characterID)
end

function SM_Common_HomesteadButler:IsCharacterCertainHouseButler(characterID, houseID)
  if not characterID or not houseID then
    return false
  end
  return self:GetHouseButlerCharacterIDByHouseID(houseID) == characterID
end

function SM_Common_HomesteadButler:IsHouseResidentAlreadyFull(houseID)
  if not self.HomesteadButlerSystem then
    return false
  end
  return self.HomesteadButlerSystem:IsHouseResidentAlreadyFull(houseID)
end

function SM_Common_HomesteadButler:IsHouseResidentAffinityLevelReachedByHouseID(houseID, characterID)
  local HouseAffinityLevel = self:GetHouseResidentAffinityLevelByHouseID(houseID)
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.HomeDecorate then
    local AffinityTipsSubModule = self:GetOtherSubModule("AffinityTips")
    if AffinityTipsSubModule then
      local AffinityLevel = AffinityTipsSubModule:GetCharacterAffinityLevelByCharacterID(characterID)
      return HouseAffinityLevel <= AffinityLevel
    end
  else
    local AffinitySubModule = self:GetOtherSubModule("Affinity")
    if AffinitySubModule then
      local AffinityData = AffinitySubModule:GetAffinityDataByCharacterID(characterID)
      if not AffinityData or HouseAffinityLevel > AffinityData.Level then
        return false
      end
      return true
    end
  end
  return false
end

function SM_Common_HomesteadButler:CanCharacterResidentInHouse(houseID, characterID)
  if not self.HomesteadButlerSystem then
    return false
  end
  return self.HomesteadButlerSystem:CanCharacterResidentInHouse(houseID, characterID)
end

function SM_Common_HomesteadButler:GetCharacterResidentHouseID(characterID)
  if not characterID then
    return nil
  end
  if not self.HomesteadButlerSystem then
    return nil
  end
  return self.HomesteadButlerSystem:GetCharacterResidentHouseID(characterID)
end

function SM_Common_HomesteadButler:GetButlerSkillGroupIDListByHouseID(houseID)
  if not houseID then
    return {}
  end
  local DataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorButlerTable)
  if nil == DataTable then
    return {}
  end
  for _, v in pairs(DataTable) do
    if v.HouseID == houseID then
      return v.SkillGroupIDList
    end
  end
  return {}
end

function SM_Common_HomesteadButler:GetHouseSkillDataBySkillGroup(houseID, skillGroupID)
  if not self.HomesteadButlerSystem then
    return nil
  end
  return self.HomesteadButlerSystem:GetHouseSkillDataBySkillGroup(houseID, skillGroupID)
end

function SM_Common_HomesteadButler:GetHouseSkillDataMap(houseID)
  if not self.HomesteadButlerSystem then
    return {}
  end
  return self.HomesteadButlerSystem:GetHouseSkillDataMap(houseID)
end

function SM_Common_HomesteadButler:GetHouseSkillDataList(houseID)
  if not self.HomesteadButlerSystem then
    return {}
  end
  return self.HomesteadButlerSystem:GetHouseSkillDataList(houseID)
end

function SM_Common_HomesteadButler:GetActivatedSkillCount(houseID)
  if not self.HomesteadButlerSystem then
    return 0, 0
  end
  return self.HomesteadButlerSystem:GetHouseActivatedSkillCount(houseID)
end

function SM_Common_HomesteadButler:IsHouseSkillGroupUnlocked(houseID, skillGroupID)
  if not self.HomesteadButlerSystem then
    return false
  end
  return self.HomesteadButlerSystem:IsHouseSkillGroupUnlocked(houseID, skillGroupID)
end

function SM_Common_HomesteadButler:IsSkillGroupUnlocked(skillGroup)
  if self.HomesteadButlerSystem == nil then
    return false
  end
  return self.HomesteadButlerSystem:IsSkillGroupUnlocked(skillGroup)
end

function SM_Common_HomesteadButler:GetSkillGroupLevel(houseID, skillGroup)
  if self.HomesteadButlerSystem == nil then
    return 0
  end
  return self.HomesteadButlerSystem:GetSkillGroupLevel(houseID, skillGroup)
end

function SM_Common_HomesteadButler:GetSkillGroupCurrentLevelUpdateSystemJumpID(houseID, skillGroup)
  local skillGroupData = self:GetHouseSkillDataBySkillGroup(houseID, skillGroup)
  if skillGroupData and skillGroupData.CurrentSkillConfig then
    local skillID = skillGroupData.CurrentSkillConfig.SkillId or 0
    local skillTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseInteriorButlerSkillTable, skillID)
    if skillTableRow then
      return skillTableRow.ConditionJumpId or 0
    end
  end
  return 0
end

function SM_Common_HomesteadButler:GetSkillGroupCurrentLevelConditionDescribe(houseID, skillGroup, bNextLevel)
  local skillGroupData = self:GetHouseSkillDataBySkillGroup(houseID, skillGroup)
  if skillGroupData then
    local skillConfig = bNextLevel and skillGroupData.NextSkillConfig or skillGroupData.CurrentSkillConfig
    if skillConfig then
      local skillID = skillConfig.SkillId or 0
      local skillTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseInteriorButlerSkillTable, skillID)
      if skillTableRow then
        if skillConfig.SubType == _SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_Task and skillConfig.Args then
          local TaskID = skillConfig.Args[1] and tonumber(skillConfig.Args[1]) or nil
          local TaskModule = self:GetOtherSubModule("GameTaskSystem")
          local TaskInfoSystem = TaskModule and TaskModule:GetSubModuleSystem("TaskInfoSystem") or nil
          local TaskUIConfig = TaskInfoSystem and TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.GameTaskType.MainTask, TaskID) or nil
          if TaskID and TaskUIConfig then
            local TaskName = TaskUIConfig.task_name and _SP.MultiLanguageManager:GetLanguageTransData(TaskUIConfig.task_name) or ""
            return skillTableRow.ConditionDescribe, {TaskName}
          end
        else
          return skillTableRow.ConditionDescribe, skillTableRow.ConditionDescribeParam
        end
      end
    end
  end
  return nil, {}
end

function SM_Common_HomesteadButler:GetSkillGroupLevelUpdateCost(skillGroup)
  if self.HomesteadButlerSystem == nil then
    return nil
  end
  return self.HomesteadButlerSystem:GetSkillNextLevelUpdateCost(skillGroup)
end

function SM_Common_HomesteadButler:GetSkillGroupLevelEffectDesTransID(houseID, skillGroup, bNextLevel)
  local skillGroupData = self:GetHouseSkillDataBySkillGroup(houseID, skillGroup)
  if not skillGroupData then
    return nil
  end
  local TargetSkillConfig = skillGroupData.CurrentSkillConfig
  if bNextLevel or nil == TargetSkillConfig then
    TargetSkillConfig = skillGroupData.NextSkillConfig
  end
  if TargetSkillConfig then
    return TargetSkillConfig.SkillEffectDes
  end
  return 0
end

function SM_Common_HomesteadButler:GetSkillGroupLevelEffectLevelCompareShowPararm(houseID, skillGroup, bNextLevel)
  local skillGroupData = self:GetHouseSkillDataBySkillGroup(houseID, skillGroup)
  if not skillGroupData then
    return nil
  end
  local TargetSkillConfig = skillGroupData.CurrentSkillConfig
  if bNextLevel or nil == TargetSkillConfig then
    TargetSkillConfig = skillGroupData.NextSkillConfig
  end
  return TargetSkillConfig and TargetSkillConfig.SkillEffectCompareValue or nil
end

function SM_Common_HomesteadButler:GetSkillGroupLevelEffectPararm(houseID, skillGroup, bNextLevel)
  local skillGroupData = self:GetHouseSkillDataBySkillGroup(houseID, skillGroup)
  if not skillGroupData then
    return nil
  end
  local TargetSkillConfig = skillGroupData.CurrentSkillConfig
  if bNextLevel or nil == TargetSkillConfig then
    TargetSkillConfig = skillGroupData.NextSkillConfig
  end
  if TargetSkillConfig and TargetSkillConfig.SkillEffectDesParam then
    if TargetSkillConfig.SkillEffectType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.GainItem and #TargetSkillConfig.SkillEffectDesParam > 3 then
      local Interval = tonumber(TargetSkillConfig.SkillEffectDesParam[1]) or 0
      local Count = tonumber(TargetSkillConfig.SkillEffectDesParam[2]) or 0
      local TransID = tonumber(TargetSkillConfig.SkillEffectDesParam[3]) or 0
      local TimeLimit = tonumber(TargetSkillConfig.SkillEffectDesParam[4]) or 0
      local TransText = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
      return {
        Interval,
        Count,
        TransText,
        TimeLimit
      }
    end
    return TargetSkillConfig.SkillEffectDesParam
  end
  return nil
end

function SM_Common_HomesteadButler:GetSkillGroupConditionProgressAndNeedCount(houseID, skillGroup)
  local skillGroupData = self:GetHouseSkillDataBySkillGroup(houseID, skillGroup)
  if skillGroupData and skillGroupData.NextSkillConfig then
    return skillGroupData.ConditionProgress, skillGroupData.NextSkillConfig.NeedCount
  end
  return nil, nil
end

function SM_Common_HomesteadButler:GetSkillGroupNextLevelEffectPararm(houseID, skillGroup)
  return self:GetSkillGroupLevelEffectPararm(houseID, skillGroup, true)
end

function SM_Common_HomesteadButler:CanSkillGroupUpgrade(houseID, skillGroupID)
  if not self.HomesteadButlerSystem then
    return false
  end
  return self.HomesteadButlerSystem:CanSkillGroupUpgrade(houseID, skillGroupID)
end

function SM_Common_HomesteadButler:CanSkillGroupUnlock(houseID, skillGroupID)
  if not self.HomesteadButlerSystem then
    return false
  end
  return self.HomesteadButlerSystem:CanSkillGroupUnlock(houseID, skillGroupID)
end

function SM_Common_HomesteadButler:CheckSkillGroupUngradeCostEnough(SkillGroupID)
  if not self.HomesteadButlerSystem then
    return false
  end
  return self.HomesteadButlerSystem:CheckSkillGroupUngradeCostEnough(SkillGroupID)
end

function SM_Common_HomesteadButler:IsTeleportToHouseButlerSkillUnlocked(houseID)
  if not self.HomesteadButlerSystem then
    return false
  end
  return self.HomesteadButlerSystem:IsTeleportToHouseButlerSkillUnlocked(houseID)
end

function SM_Common_HomesteadButler:GetAllHouseIdPendingDataList()
  if self.HomesteadButlerSystem then
    return self.HomesteadButlerSystem:GetAllHouseIdPendingDataList()
  end
  return {}
end

function SM_Common_HomesteadButler:GetPendingDataListByHouseId(houseId)
  if not self.HomesteadButlerSystem then
    return {}
  end
  return self.HomesteadButlerSystem:GetPendingDataListByHouseId(houseId)
end

function SM_Common_HomesteadButler:UpdateNonButlerResidentByCharacterUID(HouseID, CharacterUID, bRemove)
  local PlayerDetailSubModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailSubModule then
    local CharacterID = PlayerDetailSubModule:GetCharacterIDByInstID(CharacterUID)
    self:UpdateNonButlerResidentCharacter(HouseID, CharacterID, bRemove)
  end
end

function SM_Common_HomesteadButler:UpdateNonButlerResidentCharacter(HouseID, CharacterID, bRemove)
  local HomesteadSubModule = self:GetOtherSubModule("Homestead")
  if not HomesteadSubModule then
    return
  end
  if not CharacterID or not HouseID then
    return
  end
  if HouseID ~= HomesteadSubModule:GetCurrentInteriorHouseID() then
    return
  end
  local HomesteadGuestSystem = HomesteadSubModule:GetHomesteadGuestSystem()
  if HomesteadGuestSystem then
    if bRemove then
      HomesteadGuestSystem:RemoveCharacterInviteAIDecorationItem(CharacterID)
    else
      HomesteadGuestSystem:SetCharacterInviteAIDecorationItem(CharacterID)
    end
  end
end

function SM_Common_HomesteadButler:InitCurrentHouseHomeDecorationResident()
  if not self.HomesteadButlerSystem or not self.bInHomeDecorateMainModule then
    return
  end
  self.HomesteadButlerSystem:InitCurrentHouseHomeDecorationResident()
end

return SM_Common_HomesteadButler
