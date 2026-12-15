local s_CSM_DGCT_CharTutorialUIData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DGCT_CharTutorialUIData:OnConstruct(waitingList)
  self._CharacterTutorialDungeonTypeInst = 16
  self._BattleTutorialDungeonTypeInst = 18
  self.C_RepeatableDungeonsClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  self.C_RepeatableDungeonsTabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  self.C_CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
end

function s_CSM_DGCT_CharTutorialUIData:OnInitialize(waitingList)
end

function s_CSM_DGCT_CharTutorialUIData:OnInitializeNetworkData(waitingList)
end

function s_CSM_DGCT_CharTutorialUIData:OnActive()
end

function s_CSM_DGCT_CharTutorialUIData:OnClear(waitingList)
end

function s_CSM_DGCT_CharTutorialUIData:OnUnInitialize()
end

function s_CSM_DGCT_CharTutorialUIData:GetRepeatableDungeonsTabConfigByID(DungeonTabID)
  if not self.C_RepeatableDungeonsTabTable then
    _SP.Logger.LogWarn("s_CSM_DGCT_CharTutorialUIData:GetRepeatableDungeonsTabConfigByID - TabTable or DungeonTable not found")
    return nil
  end
  return self.C_RepeatableDungeonsTabTable[DungeonTabID]
end

function s_CSM_DGCT_CharTutorialUIData:GetCharacterIDByDungeonID(DungeonID)
  if not self.C_RepeatableDungeonsClientTable then
    _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:GetCharacterIDByDungeonID - TabTable or DungeonTable not found")
    return nil
  end
  return self.C_RepeatableDungeonsClientTable[DungeonID] and self.C_RepeatableDungeonsClientTable[DungeonID].CharacterID or nil
end

function s_CSM_DGCT_CharTutorialUIData:GetRepeatableDungeonsClientTableDungeonName(DungeonID)
  if not self.C_RepeatableDungeonsClientTable then
    _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:GetRepeatableDungeonsClientTableDungeonName - TabTable or DungeonTable not found")
    return nil
  end
  return self.C_RepeatableDungeonsClientTable[DungeonID] and self.C_RepeatableDungeonsClientTable[DungeonID].DungeonName or nil
end

function s_CSM_DGCT_CharTutorialUIData:GetAwardInfoListByDungeonID(DungeonID)
  local AwardInfoList = {}
  local DungeonsTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
  if not DungeonsTableInfo then
    _SP.Logger.LogFormat("[DGCT] s_CSM_DGCT_CharTutorialUIData:GetAwardInfoListByDungeonID - DungeonID=%s is missing in P_RepeatableDungeonsTable", tostring(DungeonID))
    return AwardInfoList
  end
  local FirstPassRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DungeonsTableInfo.FirstPassRewardDrop)
  if not FirstPassRewardShow then
    _SP.Logger.LogFormat("[DGCT] s_CSM_DGCT_CharTutorialUIData:GetAwardInfoListByDungeonID FirstPassRewardShow is nil or not table type DungeonID=%s", tostring(DungeonID))
    return AwardInfoList
  end
  for _, AwardInfo in pairs(FirstPassRewardShow) do
    local Array = _SP.SPUtil.split(AwardInfo, "=")
    local AwardInfo = {}
    AwardInfo.ItemID = tonumber(Array[1]) or 1
    AwardInfo.Num = tonumber(Array[2]) or 1
    AwardInfoList[#AwardInfoList + 1] = AwardInfo
  end
  return AwardInfoList
end

function s_CSM_DGCT_CharTutorialUIData:GetCharacterClientConfigByCharacterID(CharacterID)
  if not self.C_CharacterClientTable then
    _SP.Logger.LogWarn("s_CSM_DGCT_DetectiveGuideCharacterTutorialSystem:GetCharacterClientConfigByCharacterID - TabTable or DungeonTable not found")
    return nil
  end
  return self.C_CharacterClientTable[CharacterID]
end

return s_CSM_DGCT_CharTutorialUIData
