local s_CSM_WPSEUI_WantedPosterEntranceTeamSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:OnConstruct(waitingList)
  self.bWantedTeamInfoRsp = false
  self.OnEventRefreshTeam = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectLevelChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:OnInitialize(waitingList)
  local WantedPosterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable)
  local WantedPosterEntryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable)
  self.WantedPosterTable, self.WantedPosterEntryTable = self:_resortWantedPosterTable(WantedPosterTable, WantedPosterEntryTable)
  self.WantedPosterEntranceUISystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterEntranceUISystem")
  if not self.WantedPosterEntranceUISystem then
    _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem : WantedPosterEntranceUISystem is nil")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem : PlayerDetailDataModule is nil")
    return
  end
  self.TeamDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem : TeamDataSystem is nil")
    return
  end
  self.CharacterDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem : CharacterDataSystem is nil")
    return
  end
  self.OnWantedTeamDataChangeHandle = self.TeamDataSystem:RegisterTmpTeamChange(self, self.OnWantedTeamDataChange)
  self:InitSortInfo()
  self.WaitTeamData = false
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:_resortWantedPosterTable(UnSortedWantedPosterTable, UnSortedWantedPosterEntryTable)
  local WantedPosterTable, WantedPosterEntryTable = {}, {}
  for id, wantedPosterInfo in pairs(UnSortedWantedPosterTable) do
    WantedPosterTable[#WantedPosterTable + 1] = wantedPosterInfo
  end
  for entryID, wantedPosterEntryInfo in pairs(UnSortedWantedPosterEntryTable) do
    WantedPosterEntryTable[#WantedPosterEntryTable + 1] = wantedPosterEntryInfo
  end
  table.sort(WantedPosterTable, function(a, b)
    return a.ID < b.ID
  end)
  table.sort(WantedPosterEntryTable, function(a, b)
    return a.ID < b.ID
  end)
  return WantedPosterTable, WantedPosterEntryTable
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:OnActive()
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:OnClear(waitingList)
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:OnUnInitialize()
  self.TeamDataSystem:UnRegisterTmpTeamChange(self.OnWantedTeamDataChangeHandle)
  self.LevelInfoIDList = {}
  self.TeamInfos = {}
  self.hasNextSlot = false
  self.NextSlot = 0
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:RefreshWantedTeamInfo()
  self.OldCharacterID2Slot = self.CharacterID2Slot or {}
  self.TeamInfos = {}
  self.CharacterID2Slot = {}
  self.hasNextSlot = false
  self.NextSlot = 0
  if self.LevelInfoIDList == {} then
    return
  end
  if not self.WantedPosterEntranceUISystem then
    return
  end
  if not self.WantedPosterEntranceUISystem.curAreaIndex or self.WantedPosterEntranceUISystem.curAreaIndex <= 0 then
    return
  end
  if not self.WantedPosterEntranceUISystem.SelectedLevelIndex or self.WantedPosterEntranceUISystem.SelectedLevelIndex <= 0 then
    return
  end
  local curLevelInfoID = self.LevelInfoIDList[self.WantedPosterEntranceUISystem.curAreaIndex][self.WantedPosterEntranceUISystem.SelectedLevelIndex]
  if not curLevelInfoID then
    return
  end
  local TeamCharacterIDsData = self.TeamDataSystem:GetCurrentCharacterTeamIDs_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, curLevelInfoID)
  if TeamCharacterIDsData then
    for slot, characterInstID in pairs(TeamCharacterIDsData) do
      if 0 ~= characterInstID then
        self.TeamInfos[slot] = characterInstID
        self:_addCharacterID2Slot(characterInstID, slot)
      else
        self.TeamInfos[slot] = 0
        if self.hasNextSlot == false then
          self.NextSlot = slot
          self.hasNextSlot = true
        end
      end
    end
  else
    _SP.Logger.LogError("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:RefreshWantedTeamInfo TeamData is nil, LevelID = %s", tostring(curLevelInfoID))
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:RefreshNextSlot()
  self.hasNextSlot = false
  self.NextSlot = 0
  for slot, characterInstID in pairs(self.TeamInfos) do
    if 0 == characterInstID then
      self.TeamInfos[slot] = 0
      self.NextSlot = slot
      self.hasNextSlot = true
      break
    end
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:ExchangeRoleSlot(fromSlot, toSlot)
  if not fromSlot or not toSlot then
    return
  end
  if fromSlot == toSlot then
    return
  end
  if not self.TeamInfos then
    return
  end
  self.TeamInfos[fromSlot], self.TeamInfos[toSlot] = self.TeamInfos[toSlot] or 0, self.TeamInfos[fromSlot] or 0
  self:RefreshNextSlot()
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:GetCurTeamInfo()
  return self.TeamInfos or {}
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:IsTeamInRule()
  if 0 == self.TeamInfos[1] then
    return false
  end
  local needCharacter = self.WantedPosterEntranceUISystem:GetCurAreaAssistCount() + 1
  local countCharacter = 0
  for slot, roleID in pairs(self.TeamInfos) do
    if 0 ~= roleID then
      countCharacter = countCharacter + 1
    end
  end
  return needCharacter <= countCharacter
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:InsertCharacterToWantedTeamInfo(Slot, characterInstID, needRefresh)
  local RoomCharacterInfos = self.TeamInfos
  if RoomCharacterInfos[Slot] and 0 == RoomCharacterInfos[Slot] then
    RoomCharacterInfos[Slot] = characterInstID
    self:_addCharacterID2Slot(characterInstID, Slot)
  end
  if needRefresh then
    self:RefreshNextSlot()
    self.OnEventRefreshTeam:Broadcast()
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:RemoveCharacterFromWantedTeamInfo(Slot, needRefresh)
  local RoomCharacterInfos = self.TeamInfos
  if RoomCharacterInfos[Slot] and 0 ~= RoomCharacterInfos[Slot] then
    local characterInstID = RoomCharacterInfos[Slot]
    RoomCharacterInfos[Slot] = 0
    self:_deleteCharacterID2Slot(characterInstID, Slot)
  end
  if needRefresh then
    self:RefreshNextSlot()
    self.OnEventRefreshTeam:Broadcast()
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:ClearCharacterFromWantedTeamInfo()
  local bIsChanged = false
  for Slot, characterInstID in pairs(self.TeamInfos or {}) do
    if characterInstID and 0 ~= characterInstID then
      self.TeamInfos[Slot] = 0
      self:_deleteCharacterID2Slot(characterInstID, Slot)
      bIsChanged = true
    end
  end
  if bIsChanged then
    self:RefreshNextSlot()
    self.OnEventRefreshTeam:Broadcast()
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:_addCharacterID2Slot(characterInstID, Slot)
  self.OldCharacterID2Slot[characterInstID] = nil
  self.CharacterID2Slot[characterInstID] = {Slot = Slot}
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:_deleteCharacterID2Slot(characterInstID, Slot)
  self.OldCharacterID2Slot[characterInstID] = {Slot = Slot}
  self.CharacterID2Slot[characterInstID] = nil
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:TryReqWantedTeam()
  self.bWantedTeamInfoRsp = false
  local reqLevelIDList
  self.LevelInfoIDList, reqLevelIDList = self:GetAllLevelID()
  self.TeamDataSystem:QueryTmpTeam(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, reqLevelIDList)
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:TryReqWantedTeamSingle()
  self.bWantedTeamInfoRsp = false
  local reqLevelID = self.WantedPosterEntranceUISystem:GetCurLevelEntryID()
  self.TeamDataSystem:QueryTmpTeam(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, {reqLevelID})
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:GetAllLevelID()
  local allLevelIDList = {}
  local reqLevelIDList = {}
  local wantedMode = self.WantedPosterEntranceUISystem.WantedMode
  local wantedGroup = self.WantedPosterEntranceUISystem.WantedGroup
  for id, wantedPosterInfo in pairs(self.WantedPosterTable) do
    if wantedPosterInfo.WantedMode == wantedMode and wantedPosterInfo.Group == wantedGroup then
      local curLevelIDList = {}
      for entryID, wantedPosterEntryInfo in pairs(self.WantedPosterEntryTable) do
        if wantedPosterEntryInfo.WantedPosterID == wantedPosterInfo.ID then
          curLevelIDList[#curLevelIDList + 1] = wantedPosterEntryInfo.ID
          reqLevelIDList[#reqLevelIDList + 1] = wantedPosterEntryInfo.ID
        end
      end
      allLevelIDList[#allLevelIDList + 1] = curLevelIDList
    end
  end
  return allLevelIDList, reqLevelIDList
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:OnWantedTeamDataChange()
  _SP.Logger.Log("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem: OnWantedTeamDataChange")
  if self.SaveTeamDataFunc then
    local func = self.SaveTeamDataFunc
    self.SaveTeamDataFunc = nil
    self.WaitTeamData = false
    func(self)
    return
  end
  self:RefreshWantedTeamInfo()
  self.bWantedTeamInfoRsp = true
  self.WaitTeamData = false
  self.OnEventRefreshTeam:Broadcast()
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:OnSelectedLevelChanged()
  self:RefreshWantedTeamInfo()
  self.OnEventRefreshTeam:Broadcast()
  self.OnSelectLevelChanged:Broadcast()
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:SaveTeamData(callBack)
  _SP.Logger.Log("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem: SaveTeamData")
  if self.WaitTeamData then
    if callBack then
      callBack(self)
    end
    return
  end
  if self.WantedPosterEntranceUISystem and self.WantedPosterEntranceUISystem.bEnteringWantedPoster then
    if callBack then
      callBack(self)
    end
    return
  end
  local curLevelInfoID = self.LevelInfoIDList[self.WantedPosterEntranceUISystem.curAreaIndex][self.WantedPosterEntranceUISystem.SelectedLevelIndex]
  local TeamDataList = {}
  local TeamCharacterIDsData = self.TeamInfos
  if TeamCharacterIDsData then
    TeamDataList[curLevelInfoID] = TeamCharacterIDsData
  end
  local ret = self.TeamDataSystem:SetTeamCharacterIDList_MultipleTeams(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, TeamDataList)
  if ret then
    self.WaitTeamData = true
    self.SaveTeamDataFunc = callBack
  else
    self.WaitTeamData = false
    if callBack then
      callBack(self)
    end
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:SaveRecommendTeamData(RecommendTeamData)
  local curLevelInfoID = self.LevelInfoIDList[self.WantedPosterEntranceUISystem.curAreaIndex][self.WantedPosterEntranceUISystem.SelectedLevelIndex]
  local TeamDataList = {}
  TeamDataList[curLevelInfoID] = RecommendTeamData
  self.TeamDataSystem:SetTeamCharacterIDList_MultipleTeams(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, TeamDataList)
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:GetAllCharacterList()
  local characterList = self.CharacterDataSystem:GetCharacterList()
  local hasFilter = false
  hasFilter, characterList = self:CharacterListFilter(characterList)
  local preSortedCharacters = self:_rebuildCharacters(characterList)
  local sortedCharacters = self:CharacterListSort(preSortedCharacters)
  self:InitCharacterID2Index(sortedCharacters)
  return hasFilter, sortedCharacters
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:CharacterListFilter(characterList)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule and PlayerDetailDataModule:HasCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team) then
    local filterFunc = PlayerDetailDataModule:MakeCharacterFilter_TmpTeam(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, {
      self.WantedPosterEntranceUISystem:GetCurLevelEntryID()
    }, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED)
    local newCharacterList = {}
    for characterID, characterData in pairs(characterList) do
      if filterFunc(characterData) then
        newCharacterList[characterID] = characterData
      end
    end
    return true, newCharacterList
  end
  return false, characterList
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:CharacterListSort(characterList)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local sortFunc = PlayerDetailDataModule:MakeCharacterSorter_TmpTeam(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, {
      self.WantedPosterEntranceUISystem:GetCurLevelEntryID()
    }, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED)
    if sortFunc then
      table.sort(characterList, function(a, b)
        return sortFunc(a.data, b.data)
      end)
    end
  end
  return characterList
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:_rebuildCharacters(Characters)
  local rebuildCharacters = {}
  for characterID, characterData in pairs(Characters) do
    rebuildCharacters[#rebuildCharacters + 1] = {characterID = characterID, data = characterData}
  end
  return rebuildCharacters
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:InitCharacterID2Index(Characters)
  self.CharacterID2Index = {}
  for index, characterData in pairs(Characters) do
    self.CharacterID2Index[characterData.characterID] = index
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:GetAllPresetTeamList()
  local allTeamList = self.TeamDataSystem:GetAllTeamList()
  local presetTeams = self:_rebuildPresetTeams(allTeamList)
  self:InitCharacterID2PresetTeamIndex(presetTeams)
  return presetTeams
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:_rebuildPresetTeams(PresetTeams)
  local rebuildPresetTeams = {}
  for teamID, teamData in pairs(PresetTeams) do
    local name = teamData.name
    if _SP.SPUtil.IsNullOrEmpty(name) then
      local teamTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010100010)
      name = table.concat({
        teamTrans,
        " ",
        teamID
      })
    end
    rebuildPresetTeams[#rebuildPresetTeams + 1] = {
      TeamID = teamID,
      TeamName = name,
      Characters = teamData.characters
    }
  end
  return rebuildPresetTeams
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:InitCharacterID2PresetTeamIndex(PresetTeams)
  self.CharacterID2PresetTeamPos = {}
  for teamIndex, teamData in pairs(PresetTeams) do
    for characterSlot, characterInstID in pairs(teamData.Characters) do
      if 0 ~= characterInstID then
        if not self.CharacterID2PresetTeamPos[characterInstID] then
          self.CharacterID2PresetTeamPos[characterInstID] = {}
        end
        self.CharacterID2PresetTeamPos[characterInstID][teamIndex] = characterSlot
      end
    end
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:OnCharFilterChange()
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:ResetCharacterFilterAndSort()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:ResetCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team)
    PlayerDetailDataModule:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level, _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending)
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:InitSortInfo()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local sortType, sortOrder = PlayerDetailDataModule:GetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team)
    self.SortData = {
      sortType = sortType or _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      sortOrder = sortOrder or _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending
    }
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:SaveSortInfo()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, self.SortData.sortType, self.SortData.sortOrder)
  end
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:GetCurSelectLevelId()
  return self.LevelInfoIDList[self.WantedPosterEntranceUISystem.curAreaIndex][self.WantedPosterEntranceUISystem.SelectedLevelIndex]
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:GetCharacterLiquidCostConfig(CharacterCfgID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPCharacterLiquidCost, CharacterCfgID)
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:GetTagConfig(TagID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPGemTag, TagID)
end

function s_CSM_WPSEUI_WantedPosterEntranceTeamSystem:GetTeamAddCharacterIconPath(CharacterID)
  return string.format("/Game/UI/Common/Atlas/Icon/Team/CharacterHead/icon_character_card_large_%s.icon_character_card_large_%s", CharacterID, CharacterID)
end

return s_CSM_WPSEUI_WantedPosterEntranceTeamSystem
