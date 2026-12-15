local s_CSM_PDD_GemData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
s_CSM_PDD_GemData.CheckState = _SP.SPUtil.MakeConst({
  Valid = 1,
  Invalid = 2,
  NotGet = 3,
  CostExceed = 4,
  ElementLimit = 5,
  CharacterNotExist = 6,
  SameGem = 7
})

function s_CSM_PDD_GemData:OnConstruct(waitingList)
  self.MaxCost = 0
  self.MaxGemNum = 0
  self.MaxTeamMember = 4
  self.GemCostConfig = {}
  self._allTeamGemData = {}
  self._allTeamGemData_Tmp = {}
  self._templateTeamGemData = {}
  self.OnGemDataChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnServerGemDataChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTmpTeamGemDataChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_initGemConfig()
  self:_initTemplate()
  self:_initAllTeamTemplate()
  self._TmpGemData_Map = {}
  self.TempTeamGemUpdateEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TMP_TEAM_UPDATE_GEM_RSP.cmd, self, self.UpdateGemDataRsp_TmpTeam)
  self.TempTeamGemUpdateNtfEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TMP_TEAM_UPDATE_GEM_NTF.cmd, self, self.UpdateGemDataNtf_TmpTeam)
end

function s_CSM_PDD_GemData:OnInitialize(waitingList)
  self.WorldLevelMaxChangedBindID = _SP.NetWork:RegisterWorldLevelCurChangeDelegate(self, self._onWorldLevelMaxChanged)
  self:initGemRecommendConfig()
end

function s_CSM_PDD_GemData:OnInitializeNetworkData(waitingList)
  self:_updateMaxCost()
end

function s_CSM_PDD_GemData:OnActive()
end

function s_CSM_PDD_GemData:OnClear(waitingList)
end

function s_CSM_PDD_GemData:initGemRecommendConfig()
  self.GemRecommendTable = {}
  local rawTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GemRecommend)
  if not rawTable then
    _SP.Logger.Log("s_CSM_PDD_GemData:initGemRecommendConfig C_GemRecommend table is nil")
    return
  end
  for _, row in pairs(rawTable) do
    if row.Characters then
      self.GemRecommendTable[row.Characters] = row
    end
  end
end

function s_CSM_PDD_GemData:OnUnInitialize()
  if self.WorldLevelMaxChangedBindID then
    _SP.NetWork:UnRegisterWorldLevelCurChangeDelegate(self.WorldLevelMaxChangedBindID)
    self.WorldLevelMaxChangedBindID = nil
  end
  if self.TempTeamGemUpdateEventId then
    _SP.NetWork:UnRegisterNetHandler(self.TempTeamGemUpdateEventId)
    self.TempTeamGemUpdateEventId = nil
  end
  if self.TempTeamGemUpdateNtfEventId then
    _SP.NetWork:UnRegisterNetHandler(self.TempTeamGemUpdateNtfEventId)
    self.TempTeamGemUpdateNtfEventId = nil
  end
end

function s_CSM_PDD_GemData:RegisterOnGemDataChanged(LuaOjb, Callback)
  return self.OnGemDataChangedDelegate:Register(LuaOjb, Callback)
end

function s_CSM_PDD_GemData:UnregisterOnGemDataChanged(BindID)
  self.OnGemDataChangedDelegate:UnRegister(BindID)
end

function s_CSM_PDD_GemData:RegisterOnServerGemDataChanged(LuaOjb, Callback)
  return self.OnServerGemDataChangedDelegate:Register(LuaOjb, Callback)
end

function s_CSM_PDD_GemData:UnregisterOnServerGemDataChanged(BindID)
  self.OnServerGemDataChangedDelegate:UnRegister(BindID)
end

function s_CSM_PDD_GemData:InitAllGemData(teams)
  local newData = {}
  for index = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_CHARACTER_TEAMS do
    local msgData = {
      character_gem_data = {}
    }
    for indexGem = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_CHARACTER_TEAM_MEMBERS do
      msgData.character_gem_data[indexGem] = {
        gem_slots = {}
      }
      for i = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_GEM_SLOTS do
        local temData = {
          gem_itemid = 0,
          gem_state = _SP.MsgEnum.EnmGemState.EMPTY
        }
        msgData.character_gem_data[indexGem].gem_slots[i] = temData
      end
    end
    newData[index] = msgData
  end
  for index, value in ipairs(teams) do
    local team_id = value.team_id
    self:GetTeamGemDataMsg(newData[team_id], value)
  end
  return newData
end

function s_CSM_PDD_GemData:InitAllGemData_Tmp(team_src, teams)
  local newData = {}
  local msgData = {
    character_gem_data = {}
  }
  for indexGem = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_CHARACTER_TEAM_MEMBERS do
    msgData.character_gem_data[indexGem] = {
      gem_slots = {}
    }
    for i = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_GEM_SLOTS do
      local temData = {
        gem_itemid = 0,
        gem_state = _SP.MsgEnum.EnmGemState.EMPTY
      }
      msgData.character_gem_data[indexGem].gem_slots[i] = temData
    end
  end
  newData[team_src] = msgData
  self:GetTeamGemDataMsg(newData[team_src], teams)
  return newData
end

function s_CSM_PDD_GemData:InitGemDataMsg(teamData)
  local msgData = {
    character_gem_data = {}
  }
  for indexGem = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_CHARACTER_TEAM_MEMBERS do
    msgData.character_gem_data[indexGem] = {
      gem_slots = {}
    }
    for i = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_GEM_SLOTS do
      local temData = {
        gem_itemid = 0,
        gem_state = _SP.MsgEnum.EnmGemState.EMPTY
      }
      msgData.character_gem_data[indexGem].gem_slots[i] = temData
    end
  end
  if nil ~= teamData then
    self:GetTeamGemDataMsg(msgData, teamData)
  end
  return msgData.character_gem_data
end

function s_CSM_PDD_GemData:GetTeamGemDataMsg(msgData, teamData)
  if not msgData then
    return
  end
  local member_data = teamData.member_data
  if #member_data > 0 then
    for index, value in ipairs(member_data) do
      local member_slot_id = value.member_slot_id
      local gem_slots = value.gem_slots
      for index, v in ipairs(gem_slots) do
        local slotid = v.gem_slot_id
        msgData.character_gem_data[member_slot_id].gem_slots[slotid].gem_itemid = v.gem_itemid
        msgData.character_gem_data[member_slot_id].gem_slots[slotid].gem_state = v.gem_state
      end
    end
  end
end

function s_CSM_PDD_GemData:InitGemData(AllTeamData, TempTeamData)
  if not AllTeamData then
    _SP.Logger.Log("s_CSM_PDD_GemData:InitGemData AllTeamData is nil.")
    return
  end
  local TeamGemDatas = self:InitAllGemData(AllTeamData)
  for TeamIndex, TeamData in ipairs(TeamGemDatas) do
    local TeamGemData = TeamData.character_gem_data
    if TeamGemData then
      self:_setGemData(TeamIndex, TeamGemData)
    else
      _SP.Logger.Log("s_CSM_PDD_GemData:InitGemData TeamData.character_gem_data is nil.")
    end
  end
  if TempTeamData then
    local TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
    local tempTeamID = TeamDataSystem:IsTempTeam()
    if tempTeamID then
      local TempTeamGemData = self:InitGemDataMsg(TempTeamData.team_data)
      if TempTeamGemData then
        self:_setGemData(self.SubModuleConfig.Const.TEMP_TEAM_INDEX, TempTeamGemData)
        if TempTeamData.team_data then
          self:InitGemData_Tmp(TempTeamData.team_type, TempTeamData.team_src.src, TempTeamData.team_data)
        end
      else
        _SP.Logger.Log("s_CSM_PDD_GemData:InitGemData TempTeamGemData.character_gem_data is nil.")
      end
    end
  end
end

function s_CSM_PDD_GemData:InitGemData_Tmp(team_type, team_src, AllTeamData)
  if not self._allTeamGemData_Tmp[team_type] then
    self._allTeamGemData_Tmp[team_type] = {}
  end
  if not self._allTeamGemData_Tmp[team_type][team_src] then
    self._allTeamGemData_Tmp[team_type][team_src] = {}
  end
  local TempTeamGemData = self:InitGemDataMsg(AllTeamData)
  if TempTeamGemData then
    local bUpdated, DiffData = self:_setGemData_Tmp(team_type, team_src, TempTeamGemData)
    if bUpdated then
      self.OnGemDataChangedDelegate:Broadcast(team_src)
      self.OnServerGemDataChangedDelegate:Broadcast(DiffData)
    end
  end
end

function s_CSM_PDD_GemData:UpdateGemData(TeamIndex, TeamGemData)
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:UpdateGemData TeamGemData is nil.")
    return
  end
  local TempTeamGemData = self:InitGemDataMsg(TeamGemData)
  local bUpdated, DiffData = self:_setGemData(TeamIndex, TempTeamGemData)
  if bUpdated then
    self.OnGemDataChangedDelegate:Broadcast(TeamIndex)
    self.OnServerGemDataChangedDelegate:Broadcast(DiffData)
  end
end

function s_CSM_PDD_GemData:UpdateGemData_Tmp(team_type, team_src, TeamGemData)
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:UpdateGemData TeamGemData is nil.")
    return
  end
  local TempTeamGemData = self:InitGemDataMsg(TeamGemData)
  local bUpdated, DiffData = self:_setGemData_Tmp(team_type, team_src, TempTeamGemData)
  if bUpdated then
    self.OnGemDataChangedDelegate:Broadcast(team_src)
    self.OnServerGemDataChangedDelegate:Broadcast(DiffData)
  end
end

function s_CSM_PDD_GemData:_setGemData(TeamIndex, TeamGemData)
  local DiffData = {}
  local bUpdated = false
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:_setGemData TeamGemData is nil.")
    return bUpdated
  end
  local CurrentTeamGemData = _SP.SPUtil.GetSubTable(self._allTeamGemData, TeamIndex)
  for CharacterIndex = 1, self.MaxTeamMember do
    local CurrentCharacterGemData = _SP.SPUtil.GetSubTable(CurrentTeamGemData, CharacterIndex)
    local CharacterGemData = TeamGemData[CharacterIndex]
    for GemSlotIndex = 1, self.MaxGemNum do
      local CurrentGemSlot = _SP.SPUtil.GetSubTable(CurrentCharacterGemData, GemSlotIndex)
      local GemSlot = CharacterGemData and CharacterGemData.gem_slots[GemSlotIndex]
      if GemSlot then
        if CurrentGemSlot.GemID ~= GemSlot.gem_itemid or CurrentGemSlot.GemState ~= GemSlot.gem_state then
          bUpdated = true
          local NewLineData = {}
          NewLineData.TeamIndex = TeamIndex
          NewLineData.CharacterIndex = CharacterIndex
          NewLineData.GemSlotIndex = GemSlotIndex
          NewLineData.OldGemID = CurrentGemSlot.GemID
          NewLineData.NewGemID = GemSlot.gem_itemid
          NewLineData.OldGemState = CurrentGemSlot.GemState
          NewLineData.NewGemState = GemSlot.gem_state
          table.insert(DiffData, NewLineData)
        end
        CurrentGemSlot.GemID = GemSlot.gem_itemid
        CurrentGemSlot.GemState = GemSlot.gem_state
      else
        CurrentGemSlot.GemID = 0
        CurrentGemSlot.GemState = _SP.MsgEnum.EnmGemState.EMPTY
      end
    end
  end
  return bUpdated, DiffData
end

function s_CSM_PDD_GemData:_setGemData_Tmp(team_type, team_src, TeamGemData)
  local DiffData = {}
  local bUpdated = false
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:_setGemData TeamGemData is nil.")
    return bUpdated
  end
  if not self._TmpGemData_Map[team_type] then
    self._TmpGemData_Map[team_type] = {}
  end
  if not self._TmpGemData_Map[team_type][team_src] then
    self._TmpGemData_Map[team_type][team_src] = {}
  else
    self._TmpGemData_Map[team_type][team_src] = {}
  end
  local CurrentTeamGemData = _SP.SPUtil.GetSubTable(self._allTeamGemData_Tmp[team_type], team_src)
  for CharacterIndex = 1, self.MaxTeamMember do
    local CurrentCharacterGemData = _SP.SPUtil.GetSubTable(CurrentTeamGemData, CharacterIndex)
    local CharacterGemData = TeamGemData[CharacterIndex]
    for GemSlotIndex = 1, self.MaxGemNum do
      local CurrentGemSlot = _SP.SPUtil.GetSubTable(CurrentCharacterGemData, GemSlotIndex)
      local GemSlot = CharacterGemData and CharacterGemData.gem_slots[GemSlotIndex]
      if GemSlot then
        if CurrentGemSlot.GemID ~= GemSlot.gem_itemid or CurrentGemSlot.GemState ~= GemSlot.gem_state then
          bUpdated = true
          local NewLineData = {}
          NewLineData.TeamIndex = team_src
          NewLineData.CharacterIndex = CharacterIndex
          NewLineData.GemSlotIndex = GemSlotIndex
          NewLineData.OldGemID = CurrentGemSlot.GemID
          NewLineData.NewGemID = GemSlot.gem_itemid
          NewLineData.OldGemState = CurrentGemSlot.GemState
          NewLineData.NewGemState = GemSlot.gem_state
          table.insert(DiffData, NewLineData)
        end
        CurrentGemSlot.GemID = GemSlot.gem_itemid
        CurrentGemSlot.GemState = GemSlot.gem_state
        if 0 ~= CurrentGemSlot.GemID then
          self._TmpGemData_Map[team_type][team_src][CurrentGemSlot.GemID] = CharacterIndex
        end
      else
        CurrentGemSlot.GemID = 0
        CurrentGemSlot.GemState = _SP.MsgEnum.EnmGemState.EMPTY
      end
    end
  end
  return bUpdated, DiffData
end

function s_CSM_PDD_GemData:GetTmpGemMapData(team_type, team_src)
  if not self._TmpGemData_Map[team_type] or not self._TmpGemData_Map[team_type][team_src] then
    return nil
  end
  local TempTeamGemData = {}
  _SP.DeepCopyTable(self._TmpGemData_Map[team_type][team_src], TempTeamGemData)
  return TempTeamGemData
end

function s_CSM_PDD_GemData:_updateMaxCost()
  local WorldLevelMax = 1
  if _SP.NetWork:IsNetMode() then
    WorldLevelMax = _SP.NetWork:GetWorldLevelMax()
  end
  local WorldLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WorldLevelTable)
  if not WorldLevelTable then
    _SP.Logger.Log("s_CSM_PDD_GemData:OnWorldLevelChanged Can't find P_WorldLevelTable.")
    return
  end
  local Config = WorldLevelTable[WorldLevelMax]
  if not Config then
    _SP.Logger.Log("s_CSM_PDD_GemData:OnWorldLevelChanged Can't find config in P_WorldLevelTable. WorldLevel: %d", WorldLevelMax)
    return
  end
  self.MaxCost = Config.max_gem_cost
end

function s_CSM_PDD_GemData:_onWorldLevelMaxChanged(previousWorldLevelCur, currentWorldLevelCur)
  if previousWorldLevelCur ~= currentWorldLevelCur then
    self:_updateMaxCost()
  end
end

function s_CSM_PDD_GemData:_initGemConfig()
  local GemGlobalConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemGlobalConfig)
  if not GemGlobalConfig then
    _SP.Logger.Log("s_CSM_PDD_GemData:_initGemConfig Can't find GemGlobalConfig.")
    return
  end
  local gem_cost_val = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_GemGlobalConfig, "GemCost")
  local split_array = _SP.SPUtil.split(gem_cost_val, "|")
  for k, v in pairs(split_array) do
    local Value = tonumber(v)
    if not Value then
      _SP.Logger.Log("s_CSM_PDD_GemData:_initGemConfig GemCost's Value is not a number. Value: %s", gem_cost_val)
    else
      table.insert(self.GemCostConfig, Value)
    end
  end
  local max_gem_val = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_GemGlobalConfig, "MaxGemPerCharacter")
  local Value = math.tointeger(max_gem_val)
  if not Value then
    _SP.Logger.Log("s_CSM_PDD_GemData:_initGemConfig MaxGem's Value is not a integer. Value: %s", max_gem_val)
  else
    self.MaxGemNum = Value
  end
end

function s_CSM_PDD_GemData:_initTemplate()
  for i = 1, self.MaxTeamMember do
    self._templateTeamGemData[i] = {}
    for j = 1, self.MaxGemNum do
      self._templateTeamGemData[i][j] = {
        GemID = 0,
        GemState = _SP.MsgEnum.EnmGemState.EMPTY
      }
    end
  end
end

function s_CSM_PDD_GemData:_initAllTeamTemplate()
  self._allTeamGemData_Tmp = {}
end

function s_CSM_PDD_GemData:_getTempTeamGemState(Characters, TeamGemData)
  local GemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemTable)
  if not GemTable then
    _SP.Logger.Log("s_CSM_PDD_GemData:_getTempTeamGemState GemTable is not valid!")
    return
  end
  local CurrentCharacterElements = {}
  local CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable)
  local CharacterIDList = self.ParentSubModule:GetCharacterIDListByInstIDList(Characters, nil, true)
  for _, CharacterID in pairs(CharacterIDList) do
    if CharacterID > 0 then
      local CharacterInfo = CharacterTable[CharacterID]
      if not CharacterInfo then
        _SP.Logger.Log("s_CSM_PDD_GemData:_getTempTeamGemState CharacterID invalid! CharacterID: %d", CharacterID)
      else
        local CharacterElementType = CharacterInfo.Element_Type
        local CurrentElementNum = CurrentCharacterElements[CharacterElementType] or 0
        CurrentCharacterElements[CharacterElementType] = CurrentElementNum + 1
      end
    end
  end
  for CharacterSlot, CharacterID in pairs(Characters) do
    local CharacterGemData = TeamGemData[CharacterSlot]
    if not CharacterGemData then
    else
      for GemIndex, GemSlot in pairs(CharacterGemData) do
        local GemID = GemSlot.GemID
        if GemID <= 0 then
          GemSlot.GemState = _SP.MsgEnum.EnmGemState.EMPTY
        elseif 0 == CharacterID then
          GemSlot.GemState = _SP.MsgEnum.EnmGemState.INVALID
        else
          local GemConfig = GemTable[GemID]
          if not GemConfig then
            _SP.Logger.Log("s_CSM_PDD_GemData:_getTempTeamGemState GemConfig is not valid! GemID: %d", GemID)
            GemSlot.GemState = _SP.MsgEnum.EnmGemState.INVALID
          else
            local ElementLimitTypeList = GemConfig.ElementLimitType or {}
            local ElementLimitNumList = GemConfig.ElementLimitNum or {}
            local isValid = true
            if #ElementLimitTypeList ~= #ElementLimitNumList then
              _SP.Logger.Log("s_CSM_PDD_GemData:_getTempTeamGemState ElementLimit's length wrong! GemID: %d", GemID)
              isValid = false
            end
            if isValid then
              for i, ElementLimitType in ipairs(ElementLimitTypeList) do
                local LimitElementNum = ElementLimitNumList[i]
                local CurrentLimitedElementNum = CurrentCharacterElements[ElementLimitType] or 0
                if LimitElementNum > CurrentLimitedElementNum then
                  _SP.Logger.LogFormat("s_CSM_PDD_GemData:_getTempTeamGemState ElementLimit not meet! Element: %d, Current: %d, Limit: %d", ElementLimitType, CurrentLimitedElementNum, LimitElementNum)
                  isValid = false
                  break
                end
              end
            end
            GemSlot.GemState = isValid and _SP.MsgEnum.EnmGemState.VALID or _SP.MsgEnum.EnmGemState.INVALID
          end
        end
      end
    end
  end
end

function s_CSM_PDD_GemData:GenerateTempTeamGemsByList(TeamIndex, TempCharacterInstIDs, teamType)
  local isTmpTeam = teamType or 0
  local CurrentTeamGemData = {}
  if 0 == isTmpTeam then
    CurrentTeamGemData = self._allTeamGemData[TeamIndex]
  else
    CurrentTeamGemData = self._allTeamGemData_Tmp[isTmpTeam][TeamIndex]
  end
  if not CurrentTeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GenerateTempTeamGemsByList TeamIndex invalid. No such team gem data. TeamIndex: %d", TeamIndex)
    return
  end
  local TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  local CurrentTeamData = {}
  if 0 == isTmpTeam then
    CurrentTeamData = TeamDataSystem:GetTeamConst(TeamIndex)
  else
    CurrentTeamData = TeamDataSystem:GetTeamDataConst_Temp(teamType, TeamIndex)
  end
  if not CurrentTeamData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GenerateTempTeamGemsByList TeamIndex invalid. No such team. TeamIndex: %d", TeamIndex)
    return
  end
  local CurrentCharacterIDs = CurrentTeamData.characters or {}
  local CurrentCharacterID2Slot = {}
  for CharacterSlot, CharacterID in pairs(CurrentCharacterIDs) do
    if CharacterID > 0 then
      CurrentCharacterID2Slot[CharacterID] = CharacterSlot
    end
  end
  local TempCharacterID2Slot = {}
  for CharacterSlot, CharacterInstID in pairs(TempCharacterInstIDs) do
    if CharacterInstID > 0 then
      TempCharacterID2Slot[CharacterInstID] = CharacterSlot
    end
  end
  local FilledSlot = {}
  local TempTeamGemData = {}
  for TempCharacterSlotIndex, TempCharacterInstID in pairs(TempCharacterInstIDs) do
    local CurrentCharacterSlotIndex = CurrentCharacterID2Slot[TempCharacterInstID]
    if CurrentCharacterSlotIndex then
      TempTeamGemData[TempCharacterSlotIndex] = CurrentTeamGemData[CurrentCharacterSlotIndex]
      FilledSlot[CurrentCharacterSlotIndex] = true
    else
      for SlotIndex, CharacterID in pairs(CurrentCharacterIDs) do
        if not TempCharacterID2Slot[CharacterID] and not FilledSlot[SlotIndex] then
          TempTeamGemData[TempCharacterSlotIndex] = CurrentTeamGemData[SlotIndex]
          FilledSlot[SlotIndex] = true
          break
        end
      end
    end
  end
  self:_getTempTeamGemState(TempCharacterInstIDs, TempTeamGemData)
  return TempTeamGemData
end

function s_CSM_PDD_GemData:GenerateTempTeamGemsBySingle(TeamIndex, ToSetCharacterIndex, ToSetCharacterInstID, teamType)
  local isTmpTeam = teamType or 0
  local CurrentTeamGemData = {}
  if 0 == isTmpTeam then
    CurrentTeamGemData = self._allTeamGemData[TeamIndex]
  else
    CurrentTeamGemData = self._allTeamGemData_Tmp[isTmpTeam][TeamIndex]
  end
  if not CurrentTeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GenerateTempTeamGemsBySingle TeamIndex invalid. No such team gem data. TeamIndex: %d", TeamIndex)
    return
  end
  local TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  local ConstTeamData = {}
  if 0 == isTmpTeam then
    ConstTeamData = TeamDataSystem:GetTeamConst(TeamIndex)
  else
    ConstTeamData = TeamDataSystem:GetTeamDataConst_Temp(teamType, TeamIndex)
  end
  if not ConstTeamData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GenerateTempTeamGemsBySingle TeamIndex invalid. No such team. TeamIndex: %d", TeamIndex)
    return
  end
  local TempTeamGemData = {}
  _SP.DeepCopyTable(CurrentTeamGemData, TempTeamGemData)
  local TempCharacterIDs = {}
  _SP.DeepCopyTable(ConstTeamData.characters, TempCharacterIDs)
  if ToSetCharacterInstID <= 0 then
    TempCharacterIDs[ToSetCharacterIndex] = ToSetCharacterInstID
  else
    local bSwap = false
    local CharacterInstIDs = ConstTeamData.characters
    for CharacterIndex, CharacterInstID in pairs(CharacterInstIDs) do
      if CharacterInstID == ToSetCharacterInstID then
        if CharacterIndex == ToSetCharacterIndex then
          _SP.Logger.Log("s_CSM_PDD_GemData:GenerateTempTeamGemsBySingle Same position! CharacterIndex: %d", CharacterIndex)
        end
        local temp = TempTeamGemData[CharacterIndex]
        TempTeamGemData[CharacterIndex] = TempTeamGemData[ToSetCharacterIndex]
        TempTeamGemData[ToSetCharacterIndex] = temp
        local tempCharacterId = TempCharacterIDs[CharacterIndex]
        TempCharacterIDs[CharacterIndex] = TempCharacterIDs[ToSetCharacterIndex]
        TempCharacterIDs[ToSetCharacterIndex] = tempCharacterId
        bSwap = true
        break
      end
    end
    if not bSwap then
      TempCharacterIDs[ToSetCharacterIndex] = ToSetCharacterInstID
      if not TempTeamGemData[ToSetCharacterIndex] then
      else
      end
    end
  end
  self:_getTempTeamGemState(TempCharacterIDs, TempTeamGemData)
  return TempTeamGemData
end

function s_CSM_PDD_GemData:GetAllTeamGemDataConst()
  return _SP.SPUtil.MakeDeepConst(self._allTeamGemData)
end

function s_CSM_PDD_GemData:GetAllTeamGemDataConst_Tmp()
  return _SP.SPUtil.MakeDeepConst(self._allTeamGemData_Tmp)
end

function s_CSM_PDD_GemData:GetTeamGemDataConst(TeamIndex)
  local TeamGemData = self._allTeamGemData[TeamIndex]
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetTeamGemDataConst TeamIndex invalid! TeamIndex: %d", TeamIndex)
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(TeamGemData)
end

function s_CSM_PDD_GemData:GetTeamGemDataConst_Tmp(TeamIndex, teamType)
  if not self._allTeamGemData_Tmp[teamType] then
    return nil
  end
  if not self._allTeamGemData_Tmp[teamType][TeamIndex] then
    return nil
  end
  local TeamGemData = self._allTeamGemData_Tmp[teamType][TeamIndex]
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetTeamGemDataConst_Tmp TeamIndex invalid! TeamIndex: %d", TeamIndex)
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(TeamGemData)
end

function s_CSM_PDD_GemData:GetTeamGemCost(TeamIndex)
  local TeamGemData = self._allTeamGemData[TeamIndex]
  return self:_getTeamGemCost(TeamGemData)
end

function s_CSM_PDD_GemData:GetTeamGemCost_Tmp(TeamIndex, teamType)
  local TeamGemData = self._allTeamGemData_Tmp[teamType][TeamIndex]
  return self:_getTeamGemCost(TeamGemData)
end

function s_CSM_PDD_GemData:GetTeamGemCostAfterChangeByTeamIndex(TeamIndex, CharacterIndex, GemIndex, GemID)
  local TeamGemData = self._allTeamGemData[TeamIndex]
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetTeamGemCostAfterChange TeamIndex invalid! TeamIndex: %d", TeamIndex)
    return 0
  end
  return self:_getTeamGemCostAfterChange(TeamGemData, CharacterIndex, GemIndex, GemID)
end

function s_CSM_PDD_GemData:GetTeamGemCostAfterChangeByTeamIndex_Tmp(teamType, TeamIndex, CharacterIndex, GemIndex, GemID)
  local TeamGemData = self._allTeamGemData_Tmp[teamType][TeamIndex]
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetTeamGemCostAfterChange_Tmp TeamIndex invalid! TeamIndex: %d", TeamIndex)
    return 0
  end
  return self:_getTeamGemCostAfterChange(TeamGemData, CharacterIndex, GemIndex, GemID)
end

function s_CSM_PDD_GemData:_getTeamGemCostAfterChange(TeamGemData, CharacterIndex, GemIndex, GemID)
  local NewTeamGemData = self:_getGemDataAfterApply(TeamGemData, CharacterIndex, GemIndex, GemID)
  return self:_getTeamGemCost(NewTeamGemData)
end

function s_CSM_PDD_GemData:_getTeamGemCost(TeamGemData)
  local TeamCost = 0
  for _, CharacterGemData in pairs(TeamGemData) do
    local CharacterCost = self:_getCharacterGemCost(CharacterGemData)
    TeamCost = TeamCost + CharacterCost
  end
  return TeamCost
end

function s_CSM_PDD_GemData:_getCharacterGemCost(CharacterGemData)
  local CharacterCost = 0
  local GemNum = 0
  for i = 1, self.MaxGemNum do
    if CharacterGemData[i].GemID > 0 then
      GemNum = GemNum + 1
      local Cost = self.GemCostConfig[GemNum]
      if not Cost then
        _SP.Logger.Log("s_CSM_PDD_GemData:_getCharacterGemCost Cost config invalid! GemNum: %d", GemNum)
      else
        CharacterCost = CharacterCost + Cost
      end
    end
  end
  return CharacterCost
end

function s_CSM_PDD_GemData:_getGemDataAfterApply(TeamGemData, CharacterIndex, GemIndex, GemID)
  local NewTeamGemData = {}
  _SP.DeepCopyTable(TeamGemData, NewTeamGemData)
  local ExistedCharacterIndex, ExistedGemIndex = self:_findExistedGemInTeam(NewTeamGemData, GemID)
  if ExistedCharacterIndex and ExistedGemIndex then
    if ExistedCharacterIndex == CharacterIndex and ExistedGemIndex == GemIndex then
      return NewTeamGemData
    end
    local TargetGemID = NewTeamGemData[CharacterIndex][GemIndex].GemID
    NewTeamGemData[ExistedCharacterIndex][ExistedGemIndex].GemID = TargetGemID
    NewTeamGemData[CharacterIndex][GemIndex].GemID = GemID
  else
    NewTeamGemData[CharacterIndex][GemIndex].GemID = GemID
  end
  return NewTeamGemData
end

function s_CSM_PDD_GemData:ApplyGem(TeamIndex, CharacterIndex, SlotIndex, GemID, IsTmpTeam)
  local TmpTeam = IsTmpTeam or 0
  local CurrentTeamGemData = {}
  if 0 ~= TmpTeam then
    CurrentTeamGemData = self._allTeamGemData_Tmp[TmpTeam][TeamIndex]
  else
    CurrentTeamGemData = self._allTeamGemData[TeamIndex]
  end
  if not CurrentTeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyGem TeamIndex invalid. No such team gem data. TeamIndex: %d", TeamIndex)
    return false
  end
  local TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  if not TeamDataSystem then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyGem TeamDataSystem invalid")
    return false
  end
  local ConstTeamData = {}
  if 0 ~= TmpTeam then
    ConstTeamData = TeamDataSystem:GetTeamDataConst_Temp(TmpTeam, TeamIndex)
  else
    ConstTeamData = TeamDataSystem:GetTeamConst(TeamIndex)
  end
  if not ConstTeamData then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyGem TeamIndex invalid. No such team. TeamIndex: %d", TeamIndex)
    return
  end
  if not self:CanApplyGemByTeamIndex(TeamIndex, CharacterIndex, SlotIndex, GemID, IsTmpTeam) then
    return false
  end
  local NewTeamGemData = self:_getGemDataAfterApply(CurrentTeamGemData, CharacterIndex, SlotIndex, GemID)
  self:_getTempTeamGemState(ConstTeamData.characters, NewTeamGemData)
  local ServerGemData = self:_toServerData(NewTeamGemData)
  if 0 ~= TmpTeam then
    TeamDataSystem:SetGemData_TmpTeam(TeamIndex, TmpTeam, ServerGemData)
  else
    TeamDataSystem:SetGemData(TeamIndex, ServerGemData)
  end
end

function s_CSM_PDD_GemData:GetCheckStateDefine()
  return self.CheckState
end

function s_CSM_PDD_GemData:CanApplyGemByTeamIndex(TeamIndex, CharacterIndex, GemIndex, ToSetGemID, IsTmpTeam)
  local TmpTeam = IsTmpTeam or 0
  local CurrentTeamGemData = {}
  if 0 ~= TmpTeam then
    CurrentTeamGemData = self._allTeamGemData_Tmp[TmpTeam][TeamIndex]
  else
    CurrentTeamGemData = self._allTeamGemData[TeamIndex]
  end
  if not CurrentTeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyGem TeamIndex invalid. No such team gem data. TeamIndex: %d", TeamIndex)
    return false
  end
  local TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  if not TeamDataSystem then
    _SP.Logger.Log("s_CSM_PDD_GemData:CanApplyGemByTeamIndex TeamDataSystem invalid")
    return false, self.CheckState.Invalid
  end
  local ConstTeamData = {}
  if 0 ~= TmpTeam then
    ConstTeamData = TeamDataSystem:GetTeamDataConst_Temp(TmpTeam, TeamIndex)
  else
    ConstTeamData = TeamDataSystem:GetTeamConst(TeamIndex)
  end
  if not ConstTeamData then
    _SP.Logger.Log("s_CSM_PDD_GemData:CanApplyGemByTeamIndex TeamIndex invalid. No such team. TeamIndex: %d", TeamIndex)
    return false, self.CheckState.Invalid
  end
  return self:_canApplyGem(ConstTeamData.character_ids, CurrentTeamGemData, CharacterIndex, GemIndex, ToSetGemID)
end

function s_CSM_PDD_GemData:_canApplyGem(ConstTeamData, TeamGemData, CharacterIndex, GemIndex, ToSetGemID)
  local bExisted, ExistedCharacterIndex, ExistedGemSlotIndex = self:_findReplaceGem(TeamGemData, CharacterIndex, GemIndex, ToSetGemID)
  if not bExisted then
    return self:_canApplyGemData(ConstTeamData, TeamGemData, CharacterIndex, GemIndex, ToSetGemID)
  end
  local canApply1, checkState1 = self:_canApplyGemData(ConstTeamData, TeamGemData, CharacterIndex, GemIndex, ToSetGemID)
  if not canApply1 then
    return false, checkState1
  end
  local TargetGemID = TeamGemData[CharacterIndex][GemIndex].GemID
  if TargetGemID > 0 then
    local canApply2, checkState2 = self:_canApplyGemData(ConstTeamData, TeamGemData, ExistedCharacterIndex, ExistedGemSlotIndex, TargetGemID)
    if not canApply2 then
      return false, checkState2
    end
  end
  return true, self.CheckState.Valid
end

function s_CSM_PDD_GemData:_findReplaceGem(TeamGemData, CharacterIndex, GemIndex, ToSetGemID)
  if not ToSetGemID or ToSetGemID <= 0 then
    return false, 0, 0
  end
  for index, gemData in pairs(TeamGemData) do
    if index ~= CharacterIndex then
      for gemIndex, gem in pairs(gemData) do
        if gem.GemID == ToSetGemID then
          return true, index, gemIndex
        end
      end
    end
  end
  return false, 0, 0
end

function s_CSM_PDD_GemData:_canApplyGemData(Characters, TeamGemData, CharacterIndex, GemIndex, ToSetGemID)
  if not ToSetGemID then
    _SP.Logger.Log("s_CSM_PDD_GemData:_canApplyGem ToSetGemID is nil!")
    return false, self.CheckState.Invalid
  end
  self:_updateMaxCost()
  local BagData = self:GetSubModuleOtherSystem("BagData")
  if not BagData then
    _SP.Logger.Log("s_CSM_PDD_GemData:_canApplyGem BagData invalid")
    return false, self.CheckState.Invalid
  end
  if ToSetGemID > 0 and BagData:GetItemNumByID(ToSetGemID) <= 0 then
    _SP.Logger.LogFormat("s_CSM_PDD_GemData:_canApplyGem No such gem in bag! GemID: %d", ToSetGemID)
    return false, self.CheckState.NotGet
  end
  if CharacterIndex and GemIndex then
    local CharacterGemData = TeamGemData[CharacterIndex]
    if not CharacterGemData then
      _SP.Logger.Log("s_CSM_PDD_GemData:_canApplyGem CharacterIndex invalid! CharacterIndex:%d", CharacterIndex)
      return false, self.CheckState.Invalid
    end
    if GemIndex < 1 or GemIndex > self.MaxGemNum then
      _SP.Logger.Log("s_CSM_PDD_GemData:_canApplyGem GemIndex invalid! GemIndex: %d, self.MaxGemNum: %d", GemIndex, self.MaxGemNum)
      return false, self.CheckState.Invalid
    end
    local CurrentSlotGemID = CharacterGemData[GemIndex].GemID
    if CurrentSlotGemID == ToSetGemID then
      _SP.Logger.Log("s_CSM_PDD_GemData:_canApplyGem gem already in this slot! GemIndex: %d, ToSetGemID: %d", GemIndex, ToSetGemID)
      return false, self.CheckState.SameGem
    end
  end
  if ToSetGemID <= 0 then
    return true, self.CheckState.Valid
  end
  if CharacterIndex and GemIndex then
    local NewCost = self:_getTeamGemCostAfterChange(TeamGemData, CharacterIndex, GemIndex, ToSetGemID)
    if NewCost > self.MaxCost then
      _SP.Logger.LogFormat("s_CSM_PDD_GemData:_canApplyGem Cost exceed! MaxCost: %d, NewCost: %d", self.MaxCost, NewCost)
      return false, self.CheckState.CostExceed
    end
  end
  local GemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemTable)
  if not GemTable then
    _SP.Logger.Log("s_CSM_PDD_GemData:_canApplyGem GemTable is not valid!")
    return false, self.CheckState.Invalid
  end
  local GemConfig = GemTable[ToSetGemID]
  if not GemConfig then
    _SP.Logger.Log("s_CSM_PDD_GemData:_canApplyGem GemConfig is not valid! ToSetGemID: %d", ToSetGemID)
    return false, self.CheckState.Invalid
  end
  local ElementLimitTypeList = GemConfig.ElementLimitType or {}
  local ElementLimitNumList = GemConfig.ElementLimitNum or {}
  if #ElementLimitTypeList ~= #ElementLimitNumList then
    _SP.Logger.Log("s_CSM_PDD_GemData:_canApplyGem ElementLimit's length wrong! ToSetGemID: %d", ToSetGemID)
    return false, self.CheckState.Invalid
  end
  local CurrentCharacterElements = {}
  local CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable)
  for _, CharacterID in pairs(Characters) do
    if CharacterID > 0 then
      local CharacterInfo = CharacterTable[CharacterID]
      if not CharacterInfo then
        _SP.Logger.Log("s_CSM_PDD_GemData:_canApplyGem CharacterID invalid! CharacterID: %d", CharacterID)
      else
        local CharacterElementType = CharacterInfo.Element_Type
        local CurrentElementNum = CurrentCharacterElements[CharacterElementType] or 0
        CurrentCharacterElements[CharacterElementType] = CurrentElementNum + 1
      end
    end
  end
  for i, ElementLimitType in ipairs(ElementLimitTypeList) do
    local LimitElementNum = ElementLimitNumList[i]
    local CurrentElementNum = CurrentCharacterElements[ElementLimitType] or 0
    if LimitElementNum > CurrentElementNum then
      _SP.Logger.LogFormat("s_CSM_PDD_GemData:_canApplyGem ElementLimit not meet! Element: %d, Current: %d, Limit: %d", ElementLimitType, CurrentElementNum, LimitElementNum)
      return false, self.CheckState.ElementLimit
    end
  end
  return true, self.CheckState.Valid
end

function s_CSM_PDD_GemData:FindExistedGemByTeamIndex(TeamIndex, ToFindGemID)
  local TeamGemData = self._allTeamGemData[TeamIndex]
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:FindExistedGemByTeamIndex TeamIndex invalid. No such team gem data. TeamIndex: %d", TeamIndex)
    return nil, nil
  end
  return self:_findExistedGemInTeam(TeamGemData, ToFindGemID)
end

function s_CSM_PDD_GemData:_findExistedGemInTeam(TeamGemData, ToFindGemID)
  if ToFindGemID <= 0 then
    return nil, nil
  end
  for CharacterSlotIndex, CharacterGemData in pairs(TeamGemData) do
    for GemSlotIndex, GemSlot in pairs(CharacterGemData) do
      if GemSlot.GemID == ToFindGemID then
        return CharacterSlotIndex, GemSlotIndex
      end
    end
  end
  return nil, nil
end

function s_CSM_PDD_GemData:GetGemTagValue(CharacterID, GemID)
  local GemTagConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GemTag)
  if not GemTagConfig then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetGemTagValue GemTagConfig is not valid!")
    return 0
  end
  local CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if not CharacterClientTable then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetGemTagValue CharacterClientTable is not valid!")
    return 0
  end
  local CharacterClientConfig = CharacterClientTable[CharacterID]
  if not CharacterClientConfig then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetGemTagValue CharacterID invalid! CharacterID: %d", CharacterID)
    return 0
  end
  local GemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemTable)
  if not GemTable then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetGemTagValue GemTable is not valid!")
    return 0
  end
  local GemConfig = GemTable[GemID]
  if not GemConfig then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetGemTagValue GemID invalid! GemID: %d", GemID)
    return 0
  end
  local GemTag = GemConfig.GemTag
  local CharacterGemTag = CharacterClientConfig.GemTags
  if not CharacterGemTag then
    return 0
  end
  local CharacterGemTagIDMap = {}
  for _, CharacterGemTagID in pairs(CharacterGemTag) do
    CharacterGemTagIDMap[CharacterGemTagID] = true
  end
  local Value = 0
  for _, GemTagID in pairs(GemTag) do
    if CharacterGemTagIDMap[GemTagID] then
      local TagInfo = GemTagConfig[GemTagID]
      if not TagInfo then
        _SP.Logger.LogWarn("s_CSM_PDD_GemData:GetGemTagValue GemTagID invalid! GemTagID: %d", GemTagID)
      else
        Value = Value + TagInfo.TagValue
      end
    end
  end
  return Value
end

function s_CSM_PDD_GemData:IsWantedPoster()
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

function s_CSM_PDD_GemData:GetCurrentTeamAffixesByCharacterID(CharacterInstID)
  local Affixes = {}
  local GemTable = {}
  local isWantedPoster = self:IsWantedPoster()
  if isWantedPoster then
    GemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)
  else
    GemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemTable)
  end
  if not GemTable then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetCurrentTeamAffixesByCharacterID GemTable is not valid!")
    return Affixes
  end
  local TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  if not TeamDataSystem then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetCurrentTeamAffixesByCharacterID TeamDataSystem invalid")
    return Affixes
  end
  local CharacterInstIDs = TeamDataSystem:GetCurrentTeamCharacterIDsConst()
  local CharacterIndex = 0
  for k, v in pairs(CharacterInstIDs) do
    if v == CharacterInstID then
      CharacterIndex = k
      break
    end
  end
  local CurrentTeamIndex = TeamDataSystem:GetCurrentTeamID()
  if CharacterIndex <= 0 then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetCurrentTeamAffixesByCharacterID Can't find CharacterInstID in current team! CharacterInstID: %d, TeamIndex: %d", CharacterInstID, CurrentTeamIndex)
    return Affixes
  end
  local TeamGemData = self._allTeamGemData[CurrentTeamIndex]
  if not TeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetCurrentTeamAffixesByCharacterID TeamIndex invalid! CurrentTeamIndex: %d", CurrentTeamIndex)
    return Affixes
  end
  local CharacterGemData = TeamGemData[CharacterIndex]
  if not CharacterGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:GetCurrentTeamAffixesByCharacterID CharacterIndex invalid! CharacterIndex: %d", CharacterIndex)
    return Affixes
  end
  for _, GemSlot in pairs(CharacterGemData) do
    local GemID = GemSlot.GemID
    if GemID > 0 then
      local GemState = GemSlot.GemState
      if GemState == _SP.MsgEnum.EnmGemState.EMPTY or GemState == _SP.MsgEnum.EnmGemState.VALID then
        local GemConfig = GemTable[GemID]
        if GemConfig then
          local GemAffixes = GemConfig.GemAffixID
          for _, AffixID in pairs(GemAffixes) do
            table.insert(Affixes, AffixID)
          end
        end
      end
    end
  end
  return Affixes
end

function s_CSM_PDD_GemData:_getEmptyGemSlot(CharacterGemData)
  for SlotIndex, GemSlot in pairs(CharacterGemData) do
    if GemSlot.GemID <= 0 then
      return SlotIndex
    end
  end
end

function s_CSM_PDD_GemData:_getCharacterIDToIndex(CharacterIDs)
  local CharacterIDToIndex = {}
  for k, v in pairs(CharacterIDs) do
    CharacterIDToIndex[v] = k
  end
  return CharacterIDToIndex
end

function s_CSM_PDD_GemData:ApplyRecommendGem(TeamIndex, teamType)
  local TmpTeam = teamType or 0
  _SP.Logger.LogFormat("s_CSM_PDD_GemData:ApplyRecommendGem TeamIndex: %d", TeamIndex)
  local TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  local ConstTeamData
  if 0 ~= TmpTeam then
    ConstTeamData = TeamDataSystem:GetTeamDataConst_Temp(TmpTeam, TeamIndex)
  else
    ConstTeamData = TeamDataSystem:GetTeamConst(TeamIndex)
  end
  if not ConstTeamData then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyRecommendGem TeamIndex invalid. No such team. TeamIndex: %d", TeamIndex)
    self:ShowErrorMsg(1700000039)
    return false
  end
  local CharacterIDs = ConstTeamData.character_ids
  local CharacterIDToIndex = self:_getCharacterIDToIndex(CharacterIDs)
  local rows = {}
  for _, CharacterID in ipairs(CharacterIDs) do
    local row = self.GemRecommendTable[CharacterID]
    if row then
      table.insert(rows, {CharacterID = CharacterID, Row = row})
    end
  end
  if 0 == #rows then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyRecommendGem No character matched. TeamIndex: %d", TeamIndex)
    self:ShowErrorMsg(1700000039)
    return false
  end
  table.sort(rows, function(a, b)
    return (a.Row.Property or 0) > (b.Row.Property or 0)
  end)
  local TeamGemData = {}
  _SP.DeepCopyTable(self._templateTeamGemData, TeamGemData)
  local equipped = {}
  local used = {}
  local BagData = self:GetSubModuleOtherSystem("BagData")
  if not BagData then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyRecommendGem BagData invalid")
    self:ShowErrorMsg(1700000039)
    return false
  end
  
  local function tryEquipFromList(entry, gemList)
    if not gemList then
      return
    end
    local CharacterID = entry.CharacterID
    local row = entry.Row
    local CharacterIndex = CharacterIDToIndex[CharacterID]
    if not CharacterIndex then
      return
    end
    local rowMaxNum = row.MaxNum or 0
    for _, GemID in ipairs(gemList) do
      local equippedNum = equipped[CharacterID] or 0
      if rowMaxNum <= equippedNum then
        break
      end
      local bagNum = BagData:GetItemNumByID(GemID) or 0
      local usedNum = used[GemID] or 0
      if bagNum - usedNum > 0 then
        local SlotIndex = self:_getEmptyGemSlot(TeamGemData[CharacterIndex])
        if not SlotIndex then
          break
        end
        if self:_canApplyGem(CharacterIDs, TeamGemData, CharacterIndex, SlotIndex, GemID) then
          TeamGemData[CharacterIndex][SlotIndex].GemID = GemID
          equipped[CharacterID] = equippedNum + 1
          used[GemID] = usedNum + 1
        end
      end
    end
  end
  
  for _, entry in ipairs(rows) do
    tryEquipFromList(entry, entry.Row.RecommendGema)
  end
  for _, entry in ipairs(rows) do
    local equippedNum = equipped[entry.CharacterID] or 0
    local maxNum = entry.Row.MaxNum or 0
    if equippedNum < maxNum then
      tryEquipFromList(entry, entry.Row.RecommendGem2)
    end
  end
  self:_getTempTeamGemState(CharacterIDs, TeamGemData)
  local ServerGemData = self:_toServerData(TeamGemData)
  if 0 ~= TmpTeam then
    TeamDataSystem:SetGemData_TmpTeam(TeamIndex, TmpTeam, ServerGemData)
  else
    TeamDataSystem:SetGemData(TeamIndex, ServerGemData)
  end
  return true
end

function s_CSM_PDD_GemData:ShowErrorMsg(err)
  if self:GetOtherSubModule("Popup") then
    local errcode = tonumber(err)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(errcode)
  else
    _SP.Logger.Log("s_CSM_PDD_GemData:ShowErrorMsg Word check failed, but Popup module not found.")
  end
end

function s_CSM_PDD_GemData:TeamGemDataToServerData(TeamGemData)
  return self:_toServerData(TeamGemData)
end

function s_CSM_PDD_GemData:_toServerData(TeamGemData)
  local character_gem_data = {}
  if not TeamGemData then
    return character_gem_data
  end
  for CharacterIndex, CharacterGemData in ipairs(TeamGemData) do
    local gem_slots = {}
    character_gem_data[CharacterIndex] = {gem_slots = gem_slots}
    for GemSlotIndex, GemSlotData in ipairs(CharacterGemData) do
      gem_slots[GemSlotIndex] = {
        gem_itemid = GemSlotData.GemID,
        gem_state = GemSlotData.GemState
      }
    end
  end
  return character_gem_data
end

function s_CSM_PDD_GemData:GetGemCostMax()
  self:_updateMaxCost()
  return self.MaxCost
end

function s_CSM_PDD_GemData:ApplyGem_WantedPoster(TeamType, TeamIndex, CharacterIndex, SlotIndex, GemID, ExchangeCharacterIndex, ExchangeSlotIndex)
  local TmpTeam = TeamType or 0
  local CurrentTeamGemData = {}
  if 0 ~= TmpTeam then
    CurrentTeamGemData = self._allTeamGemData_Tmp[TmpTeam][TeamIndex]
  end
  if not CurrentTeamGemData then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyGem_WantedPoster TeamIndex invalid. No such team gem data. TeamIndex: %d", TeamIndex)
    return false
  end
  local TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  if not TeamDataSystem then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyGem_WantedPoster TeamDataSystem invalid")
    return false
  end
  local ConstTeamData = TeamDataSystem:GetTeamDataConst_Temp(TmpTeam, TeamIndex)
  if not ConstTeamData then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyGem_WantedPoster TeamIndex invalid. No such team. TeamIndex: %d", TeamIndex)
    return false
  end
  local NewTeamGemData = {}
  if nil ~= ExchangeCharacterIndex and 0 ~= ExchangeCharacterIndex and nil ~= ExchangeSlotIndex then
    _SP.DeepCopyTable(CurrentTeamGemData, NewTeamGemData)
    local ExchangeGemID = 0
    if nil ~= NewTeamGemData[CharacterIndex] and nil ~= NewTeamGemData[CharacterIndex][SlotIndex] then
      ExchangeGemID = NewTeamGemData[CharacterIndex][SlotIndex].GemID
      NewTeamGemData[CharacterIndex][SlotIndex].GemID = GemID
    end
    if nil ~= NewTeamGemData[ExchangeCharacterIndex] and nil ~= NewTeamGemData[ExchangeCharacterIndex][ExchangeSlotIndex] then
      NewTeamGemData[ExchangeCharacterIndex][ExchangeSlotIndex].GemID = ExchangeGemID
    end
  else
    NewTeamGemData = self:_getGemDataAfterApply(CurrentTeamGemData, CharacterIndex, SlotIndex, GemID)
  end
  self:_getWantedPosterTeamGemState(ConstTeamData.characters, NewTeamGemData)
  local ServerGemData = self:_toServerData(NewTeamGemData)
  TeamDataSystem:SetGemData_TmpTeam(TeamIndex, TmpTeam, ServerGemData, true)
end

function s_CSM_PDD_GemData:_getWantedPosterTeamGemState(Characters, TeamGemData)
  for CharacterSlot, CharacterID in pairs(Characters) do
    local CharacterGemData = TeamGemData[CharacterSlot]
    if not CharacterGemData then
    else
      for GemIndex, GemSlot in pairs(CharacterGemData) do
        local GemID = GemSlot.GemID
        if GemID <= 0 then
          GemSlot.GemState = _SP.MsgEnum.EnmGemState.EMPTY
        elseif 0 == CharacterID then
          GemSlot.GemState = _SP.MsgEnum.EnmGemState.INVALID
        else
          local isValid = true
          GemSlot.GemState = isValid and _SP.MsgEnum.EnmGemState.VALID or _SP.MsgEnum.EnmGemState.INVALID
        end
      end
    end
  end
end

function s_CSM_PDD_GemData:RegisterOnTmpTeamGemDataChange(luaobject, callback, ...)
  return self.OnTmpTeamGemDataChangeDelegate:Register(luaobject, callback, ...)
end

function s_CSM_PDD_GemData:UnRegisterOnTmpTeamGemDataChange(bindId)
  self.OnTmpTeamGemDataChangeDelegate:UnRegister(bindId)
end

function s_CSM_PDD_GemData:UpdateGemDataRsp_TmpTeam(msgData)
  if 0 ~= msgData.result then
    _SP.Logger.Log("s_CSM_PDD_GemData:UpdateGemDataRsp_TmpTeam failed. result: %d", msgData.result)
    return
  end
  self:UpdateCurTmpGemData(msgData)
end

function s_CSM_PDD_GemData:UpdateGemDataNtf_TmpTeam(msgData)
  if msgData.team_type ~= _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED then
    _SP.Logger.Log("s_CSM_PDD_GemData:UpdateGemDataNtf_TmpTeam : team_type not WantedPoster")
    return
  end
  _SP.Logger.Log("s_CSM_PDD_GemData:UpdateGemDataNtf_TmpTeam:UpdateGemDataNtf_TmpTeam")
  self:UpdateCurTmpGemData(msgData)
end

function s_CSM_PDD_GemData:UpdateCurTmpGemData(msgData)
  local gemData = msgData.tmp_team_data.team_data
  self:UpdateGemData(self.SubModuleConfig.Const.TEMP_TEAM_INDEX, gemData)
  local team_type = msgData.team_type
  local teamData = msgData.tmp_team_data
  local src = teamData.team_src.src
  self:InitGemData_Tmp(team_type, src, teamData.team_data)
  self:UpdateGemData(self.SubModuleConfig.Const.TEMP_TEAM_INDEX, teamData.team_data)
  local param = {team_type = team_type, team_Index = src}
  self.OnTmpTeamGemDataChangeDelegate:Broadcast(param)
end

function s_CSM_PDD_GemData:CheckTmpGemChange(team_type, team_src, msgData)
  if team_type == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED then
    local gemData = msgData.cur_team.team_data
    self:UpdateGemData(self.SubModuleConfig.Const.TEMP_TEAM_INDEX, gemData)
    local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
    if WantedPosterGameplayModule and WantedPosterGameplayModule:GetWantedMode() == _SP.DataManager.DataEnumTypeConfig.WantedModeType.HilbertHotel then
      local team_type = team_type
      local teamData = msgData
      local src = team_src
      self:InitGemData_Tmp(team_type, src, teamData)
      local param = {team_type = team_type, team_Index = src}
      self.OnTmpTeamGemDataChangeDelegate:Broadcast(param)
    end
  end
end

return s_CSM_PDD_GemData
