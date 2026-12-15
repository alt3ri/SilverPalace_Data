local s_CSM_PDD_ConstellationData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_ConstellationData:OnConstruct(waitingList)
  self.OutsideAttributeSystem = self:GetSubModuleOtherSystem("CharacterOutsideAttribute")
  self.ConstellationQueryEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CONSTELLATION_QUERY_RSP.cmd, self, self.Response_QueryConstellation)
  self.ConstellationActiveEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CONSTELLATION_ACTIVE_RSP.cmd, self, self.Response_ActiveConstellation)
  self.ConstellationData = {}
  self.CharacterConstellationInfo = {}
  self.P_ConstellationTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ConstellationTable)
  self.C_ConstellationTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ConstellationTable)
  self.P_CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable)
  self:InitCharacterConstellationInfo()
  self.ConstellationActiveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ConstellationDataChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ConstellationWaitingList = nil
end

function s_CSM_PDD_ConstellationData:OnInitialize(waitingList)
end

function s_CSM_PDD_ConstellationData:OnInitializeNetworkData(waitingList)
  if not _SP.NetWork:IsNetMode() then
    local points = {}
    for i = 1, self:GetMaxConstellationLevel() do
      points[#points + 1] = 0
    end
    local msg = {
      result = 0,
      constellation_elems = {}
    }
    local characterList = self.ParentSubModule:GetCharacterDataMap()
    if nil ~= characterList then
      for instID, value in pairs(characterList) do
        msg.constellation_elems[instID] = points
      end
    end
    self:Response_QueryConstellation(msg)
    return
  end
  self.ConstellationWaitingList = waitingList:RegisterWaitingList("PlayerDetailData_ConstellationData")
  self:Request_QueryConstellation()
end

function s_CSM_PDD_ConstellationData:OnActive()
end

function s_CSM_PDD_ConstellationData:OnClear(waitingList)
end

function s_CSM_PDD_ConstellationData:OnUnInitialize()
  self.ConstellationData = {}
  self.CharacterConstellationInfo = {}
  self.ReqActiveCachePointIndex = nil
  if self.ConstellationWaitingList then
    self.ConstellationWaitingList:OnWaitingOver()
    self.ConstellationWaitingList = nil
  end
  if self.ConstellationQueryEventId then
    _SP.NetWork:UnRegisterNetHandler(self.ConstellationQueryEventId)
    self.ConstellationQueryEventId = nil
  end
  if self.ConstellationActiveEventId then
    _SP.NetWork:UnRegisterNetHandler(self.ConstellationActiveEventId)
    self.ConstellationActiveEventId = nil
  end
end

function s_CSM_PDD_ConstellationData:Request_QueryConstellation()
  if not _SP.NetWork:IsNetMode() then
    return
  end
  _SP.Logger.Log("s_CSM_PDD_ConstellationData:Request_QueryConstellation")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CONSTELLATION_QUERY_REQ, {}, false)
end

function s_CSM_PDD_ConstellationData:_OnEstablish()
  self:Request_QueryConstellation()
end

function s_CSM_PDD_ConstellationData:Response_QueryConstellation(msg)
  _SP.Logger.Log("s_CSM_PDD_ConstellationData:Response_QueryConstellation")
  if self.ConstellationWaitingList then
    self.ConstellationWaitingList:OnWaitingOver()
    self.ConstellationWaitingList = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_ConstellationData:Response_QueryConstellation", _SP.NetWork:GetErrorMessage(msg.result))
    return
  end
  for i = 1, #msg.constellation_elems do
    local curConstellationData = msg.constellation_elems[i]
    self:InitCharacterConstellationData(curConstellationData.unique_id, curConstellationData.points)
  end
  self.ReqActiveCachePointIndex = nil
end

function s_CSM_PDD_ConstellationData:Request_ActiveConstellation(characterInstID, pointIndex)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_ConstellationData:Request_ActiveConstellation, characterInstID : %d, pointIndex : %d", characterInstID, pointIndex)
  if not _SP.NetWork:IsNetMode() then
    self.ReqActiveCachePointIndex = pointIndex
    local msg = {
      result = 0,
      constellation_elem = {
        unique_id = characterInstID,
        points = {}
      }
    }
    for i = 1, pointIndex do
      msg.constellation_elem.points[i] = i
    end
    self:Response_ActiveConstellation(msg)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CONSTELLATION_ACTIVE_REQ, {unique_id = characterInstID, point = pointIndex}, true)
  self.ReqActiveCachePointIndex = pointIndex
end

function s_CSM_PDD_ConstellationData:Response_ActiveConstellation(msg)
  _SP.Logger.Log("s_CSM_PDD_ConstellationData:Response_ActiveConstellation")
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_PDD_ConstellationData:Response_ActiveConstellation", msg.result)
  else
    self:RefreshCharacterConstellationData(msg.constellation_elem.unique_id, msg.constellation_elem.points)
    self.ConstellationActiveDelegate:Broadcast(msg.constellation_elem.unique_id, self.ReqActiveCachePointIndex)
  end
  self.ReqActiveCachePointIndex = nil
end

function s_CSM_PDD_ConstellationData:InitCharacterConstellationData(characterInstID, points)
  if not points then
    if not self.ConstellationData[characterInstID] then
      points = {}
      for i = 1, self:GetMaxConstellationLevel() do
        points[i] = 0
      end
      self.ConstellationData[characterInstID] = points
    end
  else
    self.ConstellationData[characterInstID] = _SP.DeepCopyTable(points, {})
  end
end

function s_CSM_PDD_ConstellationData:RefreshCharacterConstellationData(characterInstID, points)
  local curConstellationData = self.ConstellationData[characterInstID]
  if not curConstellationData then
    return
  end
  if not points then
    _SP.Logger.LogError("s_CSM_PDD_ConstellationData:RefreshCharacterConstellationData points is nil.")
    return
  end
  for i = 1, #points do
    curConstellationData[i] = points[i]
  end
end

function s_CSM_PDD_ConstellationData:InitCharacterConstellationInfo()
  for index, constellationInfo in pairs(self.P_ConstellationTable) do
    if not self.CharacterConstellationInfo[constellationInfo.CharacterID] then
      self.CharacterConstellationInfo[constellationInfo.CharacterID] = {}
    end
    self.CharacterConstellationInfo[constellationInfo.CharacterID][constellationInfo.Point] = constellationInfo.ID
  end
end

function s_CSM_PDD_ConstellationData:IsAutoFightCharacterInstID(characterInstID)
  return self.ParentSubModule:GuessCharacterDataSource(characterInstID) == _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.AutoFight
end

function s_CSM_PDD_ConstellationData:GetAffixesFromConstellation(characterInstIDList)
  local affixList = {}
  for k = 1, #characterInstIDList do
    local characterInstID = characterInstIDList[k]
    if self:IsAutoFightCharacterInstID(characterInstID) then
      affixList[characterInstID] = {}
      _SP.Logger.LogFormat("s_CSM_PDD_ConstellationData:GetAffixesFromConstellation InstID:%s skipped for AutoFight data source", tostring(characterInstID))
    else
      local characterID = self.ParentSubModule:GetCharacterIDByInstID(characterInstID)
      local points = self.ConstellationData[characterInstID]
      local pointAffixList = {}
      if not self.CharacterConstellationInfo[characterID] then
        _SP.Logger.Log("s_CSM_PDD_ConstellationData:GetAffixesFromConstellation CharacterConstellationInfo is nil, characterID : %d", characterID)
        return affixList
      end
      if not points then
        _SP.Logger.Log("s_CSM_PDD_ConstellationData:GetAffixesFromConstellation points is nil, characterID : %d", characterID)
        return affixList
      end
      for i = 1, #points do
        if 0 ~= points[i] then
          local pointID = self.CharacterConstellationInfo[characterID][i]
          local curConstellationInfo = self.P_ConstellationTable[pointID]
          if curConstellationInfo and curConstellationInfo.AffixID then
            for j = 1, #curConstellationInfo.AffixID do
              pointAffixList[#pointAffixList + 1] = curConstellationInfo.AffixID[j]
            end
          end
        end
      end
      affixList[characterInstID] = pointAffixList
    end
  end
  return affixList
end

function s_CSM_PDD_ConstellationData:GetSkillExtraLevelFromConstellation(characterInstID, outSkillTypeLevelMap)
  if self:IsAutoFightCharacterInstID(characterInstID) then
    return outSkillTypeLevelMap
  end
  local points = self.ConstellationData[characterInstID]
  if nil == points then
    return outSkillTypeLevelMap
  end
  local characterID = self.ParentSubModule:GetCharacterIDByInstID(characterInstID)
  if characterID <= 0 then
    return outSkillTypeLevelMap
  end
  for i = 1, #points do
    if 0 ~= points[i] then
      local pointID = self.CharacterConstellationInfo[characterID][i]
      local constellationConfig = self.P_ConstellationTable[pointID]
      if constellationConfig and constellationConfig.SkillType and constellationConfig.SkillLevel then
        if type(outSkillTypeLevelMap) ~= "table" then
          outSkillTypeLevelMap = {}
        end
        for index, skill_type in ipairs(constellationConfig.SkillType) do
          outSkillTypeLevelMap[skill_type] = (outSkillTypeLevelMap[skill_type] or 0) + (constellationConfig.SkillLevel[index] or 0)
        end
      end
    end
  end
  return outSkillTypeLevelMap
end

function s_CSM_PDD_ConstellationData:RefreshConstellationAttribute(characterInstID)
  if self:IsAutoFightCharacterInstID(characterInstID) then
    self.OutsideAttributeSystem:SetAttributeValueMap(characterInstID, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Constellation, nil)
    return
  end
  local points = self.ConstellationData[characterInstID]
  if nil == points then
    self.OutsideAttributeSystem:SetAttributeValueMap(characterInstID, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Constellation, nil)
    return
  end
  local characterID = self.ParentSubModule:GetCharacterIDByInstID(characterInstID)
  if characterID <= 0 then
    self.OutsideAttributeSystem:SetAttributeValueMap(characterInstID, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Constellation, nil)
    return
  end
  local attrEnumToValueMap
  for i = 1, #points do
    if 0 ~= points[i] then
      local pointID = self.CharacterConstellationInfo[characterID][i]
      local constellationConfig = self.P_ConstellationTable[pointID]
      if constellationConfig and constellationConfig.AttributeType and constellationConfig.AttributeValue then
        for attr_index, attr_name in ipairs(constellationConfig.AttributeType) do
          local attr_enum = self.ParentSubModule.OutsideAttribute:GetAttributeEnum(attr_name)
          local attr_value = constellationConfig.AttributeValue[attr_index]
          if nil ~= attr_enum and nil ~= attr_value then
            if nil == attrEnumToValueMap then
              attrEnumToValueMap = self.ParentSubModule:BorrowTempTable()
            end
            attrEnumToValueMap[attr_enum] = (attrEnumToValueMap[attr_enum] or 0) + attr_value
          end
        end
      end
    end
  end
  self.OutsideAttributeSystem:SetAttributeValueMap(characterInstID, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Constellation, attrEnumToValueMap)
  if nil ~= attrEnumToValueMap then
    self.ParentSubModule:ReturnTempTable(attrEnumToValueMap)
  end
end

function s_CSM_PDD_ConstellationData:RegisterCharacterConstellationActive(luaObject, luaCallback, ...)
  return self.ConstellationActiveDelegate:Register(luaObject, luaCallback, ...)
end

function s_CSM_PDD_ConstellationData:UnRegisterCharacterConstellationActive(bindID)
  self.ConstellationActiveDelegate:UnRegister(bindID)
end

function s_CSM_PDD_ConstellationData:BroadcastConstellationDataChanged(inst_id)
  self.ConstellationDataChangedDelegate:Broadcast(inst_id)
end

function s_CSM_PDD_ConstellationData:RegisterConstellationDataChangedDelegate(lua_object, callback, ...)
  return self.ConstellationDataChangedDelegate:Register(lua_object, callback, ...)
end

function s_CSM_PDD_ConstellationData:UnRegisterConstellationDataChangedDelegate(bind_id)
  self.ConstellationDataChangedDelegate:UnRegister(bind_id)
end

function s_CSM_PDD_ConstellationData:GetCharacterConstellationDisplayInfo(characterID)
  local displayInfo = {}
  local curConstellationInfo = self.CharacterConstellationInfo[characterID]
  if not curConstellationInfo then
    return displayInfo
  end
  for pointIndex, pointID in pairs(curConstellationInfo) do
    displayInfo[#displayInfo + 1] = self.C_ConstellationTable[pointID]
  end
  return displayInfo
end

function s_CSM_PDD_ConstellationData:GetCharacterConstellationLevel(characterInstID)
  local points = self.ConstellationData[characterInstID]
  if points then
    for i = #points, 1, -1 do
      if 0 ~= points[i] then
        return i
      end
    end
  end
  return 0
end

function s_CSM_PDD_ConstellationData:BuildConstellationDataByLevel(character_id, constellation_level)
  local constellation_info = self.CharacterConstellationInfo[character_id]
  if nil == constellation_info then
    _SP.Logger.LogWarn("s_CSM_PDD_ConstellationData:BuildConstellationDataByLevel: Character config not found by character id = %s", tostring(character_id))
    return nil
  end
  local target_level = math.max(0, math.min(math.tointeger(constellation_level) or 0, self:GetMaxConstellationLevel()))
  local result = {
    level = target_level,
    points = {},
    affix_id_list = {},
    skill_extra_level_map = {},
    attribute_value_map = {}
  }
  for point_index = 1, target_level do
    local point_id = constellation_info[point_index]
    local config = nil ~= point_id and self.P_ConstellationTable[point_id] or nil
    if nil ~= config then
      result.points[point_index] = point_index
      for _, affix_id in ipairs(config.AffixID or {}) do
        result.affix_id_list[#result.affix_id_list + 1] = affix_id
      end
      for index, skill_type in ipairs(config.SkillType or {}) do
        result.skill_extra_level_map[skill_type] = (result.skill_extra_level_map[skill_type] or 0) + ((config.SkillLevel or {})[index] or 0)
      end
      for index, attr_name in ipairs(config.AttributeType or {}) do
        local attr_enum = self.ParentSubModule.OutsideAttribute:GetAttributeEnum(attr_name)
        local attr_value = (config.AttributeValue or {})[index]
        if nil ~= attr_enum and nil ~= attr_value then
          result.attribute_value_map[attr_enum] = (result.attribute_value_map[attr_enum] or 0) + attr_value
        end
      end
    end
  end
  return result
end

function s_CSM_PDD_ConstellationData:GetSkillExtraLevelByConstellationLevel(character_id, constellation_level, skill_type)
  local constellation_info = self.CharacterConstellationInfo[character_id]
  if nil == constellation_info then
    _SP.Logger.LogWarn("s_CSM_PDD_ConstellationData:GetSkillExtraLevelByConstellationLevel: Character config not found by character id = %s", tostring(character_id))
    return 0
  end
  local target_level = math.max(0, math.min(math.tointeger(constellation_level) or 0, self:GetMaxConstellationLevel()))
  local extra_level = 0
  for point_index = 1, target_level do
    local point_id = constellation_info[point_index]
    local config = nil ~= point_id and self.P_ConstellationTable[point_id] or nil
    if nil ~= config then
      for index, configured_skill_type in ipairs(config.SkillType or {}) do
        if configured_skill_type == skill_type then
          extra_level = extra_level + ((config.SkillLevel or {})[index] or 0)
        end
      end
    end
  end
  return extra_level
end

function s_CSM_PDD_ConstellationData:GetMaxConstellationLevel()
  local P_CharacterConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterConstConfig)
  if nil == P_CharacterConstConfig then
    _SP.Logger.LogCfgError("P_CharacterConstConfig", nil, nil, "CharacterData.InitCharacterConst: P_CharacterConstConfig not found !")
    return 0
  end
  return _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CharacterConstConfig, "MaxConstellationLevel") or 0
end

function s_CSM_PDD_ConstellationData:GetActiveConstellationAudioInfo(characterID, pointIndex)
  local constellationData = self.CharacterConstellationInfo[characterID]
  if not constellationData then
    _SP.Logger.LogError("s_CSM_PDD_ConstellationData:GetActiveConstellationAudioInfo constellationData is nil. characterID : %d", characterID)
    return -1, -1
  end
  local pointID = constellationData[pointIndex]
  if not pointID then
    _SP.Logger.LogError("s_CSM_PDD_ConstellationData:GetActiveConstellationAudioInfo pointID is nil. characterID : %d, pointIndex : %d", characterID, pointIndex)
    return -1, -1
  end
  local constellationInfo = self.C_ConstellationTable[pointID]
  if not constellationInfo then
    _SP.Logger.LogError("s_CSM_PDD_ConstellationData:GetActiveConstellationAudioInfo constellationInfo is nil. pointID : %d", pointID)
    return -1, -1
  end
  return constellationInfo.VoiceID, constellationInfo.VoiceWeight
end

function s_CSM_PDD_ConstellationData:IsActiveConstellationCostEnough(characterID)
  local characterInfo = self.P_CharacterTable[characterID]
  if not characterInfo then
    _SP.Logger.LogError("s_CSM_PDD_ConstellationData:IsActiveConstellationCostEnough constellationData is nil. characterID : %d", characterID)
    return false
  end
  return self.ParentSubModule:GetItemCount(characterInfo.Awaken_Item_Id) > 0
end

function s_CSM_PDD_ConstellationData:GetActiveConstellationCostInfo(characterID)
  local characterInfo = self.P_CharacterTable[characterID]
  if not characterInfo then
    _SP.Logger.LogError("s_CSM_PDD_ConstellationData:IsActiveConstellationCostEnough constellationData is nil. characterID : %d", characterID)
    return nil
  end
  local costItemInfo = {
    ItemID = characterInfo.Awaken_Item_Id,
    NeedNum = 1,
    OwnNum = self.ParentSubModule:GetItemCount(characterInfo.Awaken_Item_Id)
  }
  return costItemInfo
end

function s_CSM_PDD_ConstellationData:GetConstellationState(characterInstID, pointIndex)
  local characterID = self.ParentSubModule:GetCharacterIDByInstID(characterInstID)
  local points = self.ConstellationData[characterInstID]
  if not points or not points[pointIndex] then
    _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_ConstellationData:GetConstellationState point is deactivated. characterID : %d, pointIndex : %d", characterID, pointIndex)
    return UE.EConstellationState.Deactivated
  end
  if 0 ~= points[pointIndex] then
    return UE.EConstellationState.Activated
  elseif pointIndex == self:GetCharacterConstellationLevel(characterInstID) + 1 and self:IsActiveConstellationCostEnough(characterID) then
    return UE.EConstellationState.WaitToActivate
  else
    return UE.EConstellationState.Deactivated
  end
end

function s_CSM_PDD_ConstellationData:AddTempConstellationData(constellation_info)
  local constellation_data = self.ConstellationData[constellation_info.unique_id]
  if nil ~= constellation_data then
    return
  end
  constellation_data = {}
  for i = 1, self:GetMaxConstellationLevel() do
    constellation_data[i] = 0
  end
  self.ConstellationData[constellation_info.unique_id] = constellation_data
  self:UpdateTempConstellationData(constellation_info)
end

function s_CSM_PDD_ConstellationData:UpdateTempConstellationData(constellation_info)
  self:RefreshCharacterConstellationData(constellation_info.unique_id, constellation_info.points)
  self:RefreshConstellationAttribute(constellation_info.unique_id)
end

function s_CSM_PDD_ConstellationData:RemoveTempConstellationData(inst_id)
  self.ConstellationData[inst_id] = nil
  self:RefreshConstellationAttribute(inst_id)
end

return s_CSM_PDD_ConstellationData
