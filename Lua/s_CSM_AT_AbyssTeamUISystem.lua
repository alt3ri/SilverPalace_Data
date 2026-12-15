local s_CSM_AT_AbyssTeamUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TeamSetSystemID = 11501

function s_CSM_AT_AbyssTeamUISystem:OnConstruct(waitingList)
  self.AbyssID = 0
  self.LayerIndex = 0
  self.bAbyssTeamInfoRsp = false
  self.SaveTeamDataFunc = nil
  self.OnEventRefreshTeam = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_AT_AbyssTeamUISystem:OnInitialize(waitingList)
  self.AbyssLayerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable)
  self.AbyssDataSystem = self:GetOtherSubModule("AbyssSystem")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_AT_AbyssTeamUISystem : PlayerDetailDataModule is nil")
    return
  end
  self.TeamDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogWarn("s_CSM_AT_AbyssTeamUISystem : TeamDataSystem is nil")
    return
  end
  self.CharacterDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("s_CSM_AT_AbyssTeamUISystem : CharacterDataSystem is nil")
    return
  end
  self.GemDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("GemData")
  if not self.GemDataSystem then
    _SP.Logger.LogWarn("s_CSM_AT_AbyssTeamUISystem : GemDataSystem is nil")
    return
  end
  self.OnAbyssTeamDataChangeHandle = self.TeamDataSystem:RegisterTmpTeamChange(self, self.OnAbyssTeamDataChange)
  self:InitSortInfo()
end

function s_CSM_AT_AbyssTeamUISystem:OnUnInitialize()
  self.TeamDataSystem:UnRegisterTmpTeamChange(self.OnAbyssTeamDataChangeHandle)
  self.LayerInfo = {}
  self.TargetTaskInfos = {}
  self.RoomInfos = {}
  self.TeamInfos = {}
  self.TeamLenth = 0
  self.SaveTeamDataFunc = nil
end

function s_CSM_AT_AbyssTeamUISystem:InitAbyssInfo()
  self.LayerInfo = {}
  self.TargetTaskInfos = {}
  self.RoomInfos = {}
  for k, v in pairs(self.AbyssLayerTable) do
    if v.AbyssID == self.AbyssID and v.LayerIndex == self.LayerIndex then
      self.LayerInfo = {
        RoomID = v.RoomID,
        TargetTasks = v.TargetTasks,
        BuffDesc = v.BuffDesc or {}
      }
      break
    end
  end
  if self.LayerInfo == {} then
    return
  end
  self.AbyssRoomTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssRoomTable)
  for k, v in pairs(self.LayerInfo.TargetTasks) do
    local TargetTaskTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssTargetTaskTable, v)
    self.TargetTaskInfos[k] = {
      Desc = TargetTaskTableRow.Desc,
      bFinished = false
    }
  end
  local AbyssSystemInfo = self.AbyssDataSystem:GetAbyssInfoByID(self.AbyssID)
  if AbyssSystemInfo then
    local AbyssSystemLayerInfo = AbyssSystemInfo.LayerList[self.LayerIndex]
    for i = 1, AbyssSystemLayerInfo.Star do
      self.TargetTaskInfos[i].bFinished = true
    end
  end
  for k, v in pairs(self.LayerInfo.RoomID) do
    local RoomTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssRoomTable, v)
    self.RoomInfos[k] = {
      Recommend = RoomTableRow.Recommend,
      BossPreview = RoomTableRow.BossPreview,
      MonsterLevel = RoomTableRow.MonsterLevelID
    }
  end
end

function s_CSM_AT_AbyssTeamUISystem:RefreshAbyssTeamInfo()
  self.OldCharacterID2Slot = self.CharacterID2Slot or {}
  self.TeamInfos = {}
  self.CharacterID2Slot = {}
  if self.LayerInfo == {} then
    return
  end
  for k, v in pairs(self.LayerInfo.RoomID) do
    local TeamCharacterIDsData = self.TeamDataSystem:GetCurrentCharacterTeamIDs_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_ABYSS, v)
    if TeamCharacterIDsData then
      self.TeamInfos[k] = {}
      for slot, characterInstID in pairs(TeamCharacterIDsData) do
        if 0 ~= characterInstID then
          self.TeamInfos[k][slot] = characterInstID
          self:_addCharacterID2Slot(characterInstID, k, slot)
        else
          self.TeamInfos[k][slot] = 0
        end
      end
    else
      _SP.Logger.LogError("s_CSM_AT_AbyssTeamUISystem:RefreshTeamInfo TeamData is nil, RoomID = %s", tostring(v))
    end
  end
  self.TeamLenth = #self.TeamInfos
end

function s_CSM_AT_AbyssTeamUISystem:InsertCharacterToAbyssTeamInfo(RoomIndex, Slot, characterInstID, needRefresh)
  local RoomCharacterInfos = self.TeamInfos
  if RoomCharacterInfos[RoomIndex][Slot] and 0 == RoomCharacterInfos[RoomIndex][Slot] then
    RoomCharacterInfos[RoomIndex][Slot] = characterInstID
    self:_addCharacterID2Slot(characterInstID, RoomIndex, Slot)
  end
  if needRefresh then
    self.OnEventRefreshTeam:Broadcast()
  end
end

function s_CSM_AT_AbyssTeamUISystem:OverRideCharacterToAbyssTeamInfo(RoomIndex, Slot, characterInstID, needRefresh)
  local RoomCharacterInfos = self.TeamInfos
  if RoomCharacterInfos[RoomIndex][Slot] then
    if 0 == RoomCharacterInfos[RoomIndex][Slot] then
      RoomCharacterInfos[RoomIndex][Slot] = characterInstID
      self:_addCharacterID2Slot(characterInstID, RoomIndex, Slot)
    else
      self:_deleteCharacterID2Slot(RoomCharacterInfos[RoomIndex][Slot], RoomIndex, Slot)
      RoomCharacterInfos[RoomIndex][Slot] = characterInstID
      self:_addCharacterID2Slot(characterInstID, RoomIndex, Slot)
    end
  end
  if needRefresh then
    self.OnEventRefreshTeam:Broadcast()
  end
end

function s_CSM_AT_AbyssTeamUISystem:RemoveCharacterFromAbyssTeamInfo(RoomIndex, Slot, needRefresh)
  local RoomCharacterInfos = self.TeamInfos
  if RoomCharacterInfos[RoomIndex][Slot] and 0 ~= RoomCharacterInfos[RoomIndex][Slot] then
    local characterInstID = RoomCharacterInfos[RoomIndex][Slot]
    RoomCharacterInfos[RoomIndex][Slot] = 0
    self:_deleteCharacterID2Slot(characterInstID, RoomIndex, Slot)
  end
  if needRefresh then
    self.OnEventRefreshTeam:Broadcast()
  end
end

function s_CSM_AT_AbyssTeamUISystem:ClearCharacterFromAbyssTeamInfo(needRefresh)
  local RoomCharacterInfos = self.TeamInfos
  for i = 1, self.TeamLenth do
    for j = 1, 4 do
      if 0 ~= RoomCharacterInfos[i][j] then
        local characterInstID = RoomCharacterInfos[i][j]
        RoomCharacterInfos[i][j] = 0
        self:_deleteCharacterID2Slot(characterInstID, i, j)
      end
    end
  end
  if needRefresh then
    self.OnEventRefreshTeam:Broadcast()
  end
end

function s_CSM_AT_AbyssTeamUISystem:ExchangeCharacterFromAbyssTeamInfo(needRefresh)
  if self.TeamLenth < 2 then
    return
  end
  local cacheTeamInfo = self.TeamInfos[1]
  self.TeamInfos[1] = self.TeamInfos[2]
  self.TeamInfos[2] = cacheTeamInfo
  self:_exchangeCharacterID2Slot()
  if needRefresh then
    self.OnEventRefreshTeam:Broadcast()
  end
end

function s_CSM_AT_AbyssTeamUISystem:_addCharacterID2Slot(characterInstID, RoomIndex, Slot)
  self.OldCharacterID2Slot[characterInstID] = nil
  self.CharacterID2Slot[characterInstID] = {RoomIndex = RoomIndex, Slot = Slot}
end

function s_CSM_AT_AbyssTeamUISystem:_deleteCharacterID2Slot(characterInstID, RoomIndex, Slot)
  self.OldCharacterID2Slot[characterInstID] = {RoomIndex = RoomIndex, Slot = Slot}
  self.CharacterID2Slot[characterInstID] = nil
end

function s_CSM_AT_AbyssTeamUISystem:_exchangeCharacterID2Slot()
  for characterID, slotInfo in pairs(self.CharacterID2Slot) do
    if slotInfo then
      slotInfo.RoomIndex = slotInfo.RoomIndex % 2 + 1
    end
  end
end

function s_CSM_AT_AbyssTeamUISystem:SetPresetTeamToAbyssRoom(PresetTeamIndex, RoomIndex)
  local TeamInfos = self:GetAllPresetTeamList()
  if TeamInfos[PresetTeamIndex] then
    local TeamCharacterInfo = TeamInfos[PresetTeamIndex].Characters
    for slot, characterInstID in pairs(TeamCharacterInfo) do
      if 0 ~= characterInstID then
        local curCharacterID2Slot = self.CharacterID2Slot[characterInstID]
        if curCharacterID2Slot and (curCharacterID2Slot.RoomIndex ~= RoomIndex or curCharacterID2Slot.Slot ~= slot) then
          self:RemoveCharacterFromAbyssTeamInfo(curCharacterID2Slot.RoomIndex, curCharacterID2Slot.Slot, false)
        end
        self:OverRideCharacterToAbyssTeamInfo(RoomIndex, slot, characterInstID, false)
      else
        self:RemoveCharacterFromAbyssTeamInfo(RoomIndex, slot, false)
      end
    end
  end
  self.OnEventRefreshTeam:Broadcast()
end

function s_CSM_AT_AbyssTeamUISystem:CheckPresetTeamIsUsed(PresetTeamIndex, RoomIndex)
  local TeamInfos = self:GetAllPresetTeamList()
  if TeamInfos[PresetTeamIndex] and self.TeamInfos[RoomIndex] then
    local PresetCharacterInfo = TeamInfos[PresetTeamIndex].Characters
    local RoomCharacterInfo = self.TeamInfos[RoomIndex]
    for index = 1, 4 do
      if PresetCharacterInfo[index] ~= RoomCharacterInfo[index] then
        return false
      end
    end
    return true
  end
  return false
end

function s_CSM_AT_AbyssTeamUISystem:GetAbyssTeamGemCost(roomID)
  return self.GemDataSystem:GetTeamGemCost_Tmp(roomID, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_ABYSS)
end

function s_CSM_AT_AbyssTeamUISystem:GetGemCostMax()
  return self.GemDataSystem:GetGemCostMax()
end

function s_CSM_AT_AbyssTeamUISystem:JumpToGemUI(previewTeamIndex)
  local SwitchParamTable = {
    TmpTeamType = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_ABYSS,
    TmpTeamID = self.LayerInfo.RoomID,
    PreviewTeamID = self.LayerInfo.RoomID[previewTeamIndex]
  }
  _SP.SystemFunctionController:SwitchMutexGroup("GemUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TmpTeamShow", SwitchParamTable, false)
end

function s_CSM_AT_AbyssTeamUISystem:JumpToCharacterShow()
  local InstID = 0
  local RoomCharacterInfos = self.TeamInfos
  local InstIDList = {}
  for roomIndex, characterInfos in pairs(RoomCharacterInfos) do
    for roomSlot, characterInstID in pairs(characterInfos) do
      if 0 ~= characterInstID then
        InstIDList[#InstIDList + 1] = characterInstID
      end
    end
  end
  if #InstIDList > 0 then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
      InstID = InstIDList[1],
      TeamType = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_ABYSS,
      TeamIDList = self.LayerInfo.RoomID
    }, "Full")
  else
    _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", nil, "Full")
  end
end

function s_CSM_AT_AbyssTeamUISystem:JumpToTeamSet()
  _SP.SystemFunctionController:ExecuteSystemJump(TeamSetSystemID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function s_CSM_AT_AbyssTeamUISystem:TryEnterAbyss()
  local ValidTeamCount = 0
  local RoomCharacterInfos = self.TeamInfos
  for roomIndex, characterInfos in pairs(RoomCharacterInfos) do
    for roomSlot, characterInstID in pairs(characterInfos) do
      if 0 ~= characterInstID then
        ValidTeamCount = ValidTeamCount + 1
        break
      end
    end
  end
  if ValidTeamCount == self.TeamLenth then
    self.AbyssDataSystem:ReqEnterAbyss(self.AbyssID, self.LayerIndex, 1)
  else
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1880000131)
  end
end

function s_CSM_AT_AbyssTeamUISystem:TryReqAbyssTeam()
  self.bAbyssTeamInfoRsp = false
  self.TeamDataSystem:QueryTmpTeam(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_ABYSS, self.LayerInfo.RoomID)
end

function s_CSM_AT_AbyssTeamUISystem:OnAbyssTeamDataChange()
  _SP.Logger.Log("s_CSM_AT_AbyssTeamUISystem: OnAbyssTeamDataChange")
  if self.SaveTeamDataFunc then
    self.SaveTeamDataFunc(self)
    self.SaveTeamDataFunc = nil
    return
  end
  self:RefreshAbyssTeamInfo()
  self.bAbyssTeamInfoRsp = true
  self.OnEventRefreshTeam:Broadcast()
end

function s_CSM_AT_AbyssTeamUISystem:SaveAbyssTeamData(callBack)
  if self.TeamDataSystem.TravelMap then
    _SP.Logger.Log("s_CSM_AT_AbyssTeamUISystem:SaveAbyssTeamData: Skip, PlayerInTravelMap.")
    return
  end
  if self.SaveTeamDataFunc then
    _SP.Logger.Log("s_CSM_AT_AbyssTeamUISystem:SaveAbyssTeamData: Skip, already waiting for callback.")
    return
  end
  local TeamDataList = {}
  for k, v in pairs(self.LayerInfo.RoomID) do
    local TeamCharacterIDsData = self.TeamInfos[k]
    if TeamCharacterIDsData then
      TeamDataList[v] = TeamCharacterIDsData
    end
  end
  self.SaveTeamDataFunc = callBack
  self.TeamDataSystem:SetTeamCharacterIDList_MultipleTeams(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_ABYSS, TeamDataList)
end

function s_CSM_AT_AbyssTeamUISystem:CheckTeamValid()
  local ValidTeamCount = 0
  local RoomCharacterInfos = self.TeamInfos
  for roomIndex, characterInfos in pairs(RoomCharacterInfos) do
    for roomSlot, characterInstID in pairs(characterInfos) do
      if 0 ~= characterInstID then
        ValidTeamCount = ValidTeamCount + 1
        break
      end
    end
  end
  if ValidTeamCount == self.TeamLenth then
    return true
  else
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1880000131)
    return false
  end
end

function s_CSM_AT_AbyssTeamUISystem:GetAllCharacterList()
  local characterList = self.CharacterDataSystem:GetCharacterList()
  local hasFilter = false
  hasFilter, characterList = self:CharacterListFilter(characterList)
  local preSortedCharacters = self:_rebuildCharacters(characterList)
  local sortedCharacters = self:CharacterListSort(preSortedCharacters)
  self:InitCharacterID2Index(sortedCharacters)
  return hasFilter, sortedCharacters
end

function s_CSM_AT_AbyssTeamUISystem:CharacterListFilter(characterList)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule and PlayerDetailDataModule:HasCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team) then
    local filterFunc = PlayerDetailDataModule:MakeCharacterFilter_TmpTeam(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, {}, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_ABYSS)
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

function s_CSM_AT_AbyssTeamUISystem:CharacterListSort(characterList)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local sortFunc = PlayerDetailDataModule:MakeCharacterSorter_TmpTeam(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, {}, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_ABYSS)
    if sortFunc then
      table.sort(characterList, function(a, b)
        return sortFunc(a.data, b.data)
      end)
    end
  end
  return characterList
end

function s_CSM_AT_AbyssTeamUISystem:_rebuildCharacters(Characters)
  local rebuildCharacters = {}
  for characterID, characterData in pairs(Characters) do
    rebuildCharacters[#rebuildCharacters + 1] = {characterID = characterID, data = characterData}
  end
  return rebuildCharacters
end

function s_CSM_AT_AbyssTeamUISystem:InitCharacterID2Index(Characters)
  self.CharacterID2Index = {}
  for index, characterData in pairs(Characters) do
    self.CharacterID2Index[characterData.characterID] = index
  end
end

function s_CSM_AT_AbyssTeamUISystem:GetAllPresetTeamList()
  local allTeamList = self.TeamDataSystem:GetAllTeamList()
  local presetTeams = self:_rebuildPresetTeams(allTeamList)
  self:InitCharacterID2PresetTeamIndex(presetTeams)
  return presetTeams
end

function s_CSM_AT_AbyssTeamUISystem:_rebuildPresetTeams(PresetTeams)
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

function s_CSM_AT_AbyssTeamUISystem:InitCharacterID2PresetTeamIndex(PresetTeams)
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

function s_CSM_AT_AbyssTeamUISystem:OnCharFilterChange()
end

function s_CSM_AT_AbyssTeamUISystem:ResetCharacterFilterAndSort()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:ResetCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team)
    PlayerDetailDataModule:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level, _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending)
  end
end

function s_CSM_AT_AbyssTeamUISystem:InitSortInfo()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local sortType, sortOrder
    PlayerDetailDataModule:GetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team)
    self.SortData = {
      sortType = sortType or _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      sortOrder = sortOrder or _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending
    }
  end
end

function s_CSM_AT_AbyssTeamUISystem:SaveSortInfo()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, self.SortData.sortType, self.SortData.sortOrder)
  end
end

return s_CSM_AT_AbyssTeamUISystem
