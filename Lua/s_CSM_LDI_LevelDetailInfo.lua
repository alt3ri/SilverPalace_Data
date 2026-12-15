local s_CSM_LDI_LevelDetailInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_LDI_LevelDetailInfo:OnConstruct(waitingList)
end

function s_CSM_LDI_LevelDetailInfo:OnInitialize(waitingList)
  self.BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
end

function s_CSM_LDI_LevelDetailInfo:OnInitializeNetworkData(waitingList)
end

function s_CSM_LDI_LevelDetailInfo:OnActive()
end

function s_CSM_LDI_LevelDetailInfo:OnClear(waitingList)
end

function s_CSM_LDI_LevelDetailInfo:OnUnInitialize()
end

function s_CSM_LDI_LevelDetailInfo:SetLevelDetailInfo(LevelDetailTitleTransID, LevelDetailDescList, MonsterIDList, MonsterLevelList, entryID)
  self.LevelDetailTitleTransID = LevelDetailTitleTransID
  self.LevelDetailDescList = LevelDetailDescList
  self.MonsterIDList = MonsterIDList
  self.MonsterLevelList = MonsterLevelList
  self.WPEntryID = entryID
end

function s_CSM_LDI_LevelDetailInfo:SetOnlyFixPage(PageIndex)
  self.FixPageIndex = PageIndex
end

function s_CSM_LDI_LevelDetailInfo:GetOnlyFixPage(PageIndex)
  return self.FixPageIndex
end

function s_CSM_LDI_LevelDetailInfo:SetOnlyFixTitle(TitleTransId)
  self.TitleTransId = TitleTransId
end

function s_CSM_LDI_LevelDetailInfo:GetOnlyFixTitle()
  return self.TitleTransId
end

function s_CSM_LDI_LevelDetailInfo:GetMonsterLevel(Index)
  if not self.MonsterLevelList then
    return 0
  end
  return self.MonsterLevelList[Index] or 0
end

function s_CSM_LDI_LevelDetailInfo:GetLevelDetailTitleTransID()
  return self.LevelDetailTitleTransID
end

function s_CSM_LDI_LevelDetailInfo:GetLevelDetailDescList()
  return self.LevelDetailDescList
end

function s_CSM_LDI_LevelDetailInfo:GetCurSelectLevelInfoMonsterIDList()
  return self.MonsterIDList or {}
end

function s_CSM_LDI_LevelDetailInfo:GetItemRareByMonsterID(MonsterID)
  if not self.BattleMonsterSubModule then
    return _SP.DataManager.DataEnumTypeConfig.Rare.Blue
  end
  local MonsterTier = self.BattleMonsterSubModule:GetMonsterTypeByArcheTypeID(MonsterID)
  if MonsterTier == _SP.DataManager.DataEnumTypeConfig.MonsterTier.Boss then
    return _SP.DataManager.DataEnumTypeConfig.Rare.Gold
  elseif MonsterTier == _SP.DataManager.DataEnumTypeConfig.MonsterTier.Elite then
    return _SP.DataManager.DataEnumTypeConfig.Rare.Purple
  else
    return _SP.DataManager.DataEnumTypeConfig.Rare.Blue
  end
end

return s_CSM_LDI_LevelDetailInfo
