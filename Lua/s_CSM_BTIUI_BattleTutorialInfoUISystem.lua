local s_CSM_BTIUI_BattleTutorialInfoUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BTIUI_BattleTutorialInfoUISystem:OnConstruct(waitingList)
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:OnInitialize(waitingList)
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:OnActive()
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:OnClear(waitingList)
  self.CurrentTabIndex = nil
  self:ClearMoveList()
  self:ClearEnemyInfoList()
  self:ClearElementList()
  self.DataSystem = nil
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:OnUnInitialize()
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:SetCurrentTab(TabIndex)
  self.CurrentTabIndex = TabIndex
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:GetCurrentTab()
  return self.CurrentTabIndex
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:GetDataSystem()
  if self.DataSystem == nil then
    local DataModule = self:GetOtherSubModule("BattleTutorialInfo")
    self.DataSystem = DataModule and DataModule:GetSubModuleSystem("BattleTutorialInfoDataSystem") or nil
  end
  return self.DataSystem
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:GetEnemyInfoList()
  if self.EnemyInfoList then
    return self.EnemyInfoList
  end
  local Result = {}
  local DataSystem = self:GetDataSystem()
  if DataSystem and DataSystem.GetCurrentBattleMonsterDisplayList then
    local DisplayList = DataSystem:GetCurrentBattleMonsterDisplayList()
    if DisplayList then
      Result = DisplayList
    end
  end
  if 0 == #Result and DataSystem and DataSystem.BuildMockEnemyInfoList then
    Result = DataSystem:BuildMockEnemyInfoList()
  end
  self.EnemyInfoList = Result
  return self.EnemyInfoList
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:ClearEnemyInfoList()
  self.EnemyInfoList = nil
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:GetMoveList(CharacterID)
  if nil == CharacterID or 0 == CharacterID then
    return nil
  end
  if self.MoveListCached and self.MoveListCharacterID == CharacterID then
    return self.MoveList
  end
  local DataSystem = self:GetDataSystem()
  if nil == DataSystem or nil == DataSystem.GetCharacterMoveList then
    return nil
  end
  local GroupList = DataSystem:GetCharacterMoveList(CharacterID)
  self.MoveList = GroupList
  self.MoveListCharacterID = CharacterID
  self.MoveListCached = true
  return self.MoveList
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:GetTeamMoveCharacters()
  if self.TeamMoveCharacters then
    return self.TeamMoveCharacters
  end
  local DataSystem = self:GetDataSystem()
  if nil == DataSystem or nil == DataSystem.GetTeamMoveCharacters then
    _SP.Logger.LogWarn("s_CSM_BTIUI_BattleTutorialInfoUISystem:GetTeamMoveCharacters team character ids nil")
    self.TeamMoveCharacters = {}
    return self.TeamMoveCharacters
  end
  self.TeamMoveCharacters = DataSystem:GetTeamMoveCharacters()
  return self.TeamMoveCharacters
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:ClearMoveList()
  self.MoveList = nil
  self.MoveListCharacterID = nil
  self.MoveListCached = false
  self.TeamMoveCharacters = nil
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:GetElementList()
  if self.ElementListCached then
    return self.ElementList
  end
  local ElementList = {}
  local DataSystem = self:GetDataSystem()
  if DataSystem and DataSystem.BuildElementList then
    ElementList = DataSystem:BuildElementList() or {}
  end
  self.ElementList = ElementList
  self.ElementListCached = true
  return self.ElementList
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:ClearElementList()
  self.ElementList = nil
  self.ElementListCached = false
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:GetMediaPageList()
  local GroupID = self:GetGraphicGuideGroupID()
  if type(GroupID) == "number" and GroupID > 0 then
    local DataSystem = self:GetDataSystem()
    if DataSystem and DataSystem.QueryMediaPageList then
      return DataSystem:QueryMediaPageList(GroupID), false
    end
    return {}, false
  end
  return self:BuildMockMediaPageList(), true
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:GetGraphicGuideGroupID()
  local TabIndex = self:GetCurrentTab()
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local TabList = Config and Config.TabList
  local TabInfo = TabList and TabIndex and TabList[TabIndex]
  local GuideGroup = TabInfo and TabInfo.GuideGroup
  local GroupMap = Config and Config.GraphicGuideGroupID
  if nil == GuideGroup or nil == GroupMap then
    return nil
  end
  return GroupMap[GuideGroup]
end

function s_CSM_BTIUI_BattleTutorialInfoUISystem:BuildMockMediaPageList()
  _SP.Logger.LogFormat("[MOCK] BattleTutorialInfo media pages tab=%s", tostring(self:GetCurrentTab()))
  return {
    {GuideTitle = 1860000016, GuideContent = 1860000017},
    {GuideTitle = 1860000017, GuideContent = 1860000016}
  }
end

return s_CSM_BTIUI_BattleTutorialInfoUISystem
