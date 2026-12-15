local s_CSM_RS_RealtyPatrol = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RS_RealtyPatrol:OnConstruct(waitingList)
  self.HouseID = 0
  self.CharacterWorkType = 0
  self.PatrolUIDataList = {}
  self.ElementRequirementList = {}
  self.IdentityRequirementList = {}
  self.PatrolRawardItemList = {}
  self.DispatchTime = 0
  self.SlotNum = 0
  self.HouseDispatchMap = {}
end

function s_CSM_RS_RealtyPatrol:OnInitialize(waitingList)
  self.HouseModule = self:GetOtherSubModule("House")
  if not self.HouseModule then
    _SP.Logger.LogError("s_CSM_RS_RealtyPatrol:OnInitialize HouseModule is nil!")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self:_initDispatchConfig()
end

function s_CSM_RS_RealtyPatrol:OnUnInitialize()
  self.HouseID = nil
  self.CharacterWorkType = nil
  self.PatrolUIDataList = nil
  self.ElementRequirementList = nil
  self.IdentityRequirementList = nil
  self.PatrolRawardItemList = nil
  self.DispatchTime = nil
  self.SlotNum = nil
  self.HouseModule = nil
  self.PlayerDetailDataModule = nil
end

function s_CSM_RS_RealtyPatrol:OnActive(WaitingList)
end

function s_CSM_RS_RealtyPatrol:OnClear(WaitingList)
end

function s_CSM_RS_RealtyPatrol:InitPatrolUIDataByHouse(HouseID)
  _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:InitPatrolUIDataByHouse HouseID: %s", HouseID)
  HouseID = tonumber(HouseID) or 0
  self.HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  if not self.HouseV2Data then
    _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:InitPatrolUIDataByHouse self.HouseModule:GetHouseV2Data(HouseID) is nil! HouseID: %s", HouseID)
    return false
  end
  local WorkType = self.ParentSubModule.SubModuleConfig.HouseTypeToWorkType[self.HouseV2Data.HouseType]
  if nil == WorkType then
    _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:InitPatrolUIDataByHouse self.HouseV2Data.HouseType invalid! HouseType: %s", self.HouseV2Data.HouseType)
    return false
  end
  self:SetCharacterWorkType(WorkType)
  self:SetHourseID(HouseID)
  self:_ProcessPatrolUIData()
  return true
end

function s_CSM_RS_RealtyPatrol:OpenCharacterListView(HouseID, bReturnPatrolOverviewOnClose)
  self.bReturnPatrolOverviewOnClose = true == bReturnPatrolOverviewOnClose
  _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:OpenCharacterListView HouseID: %s", HouseID)
  HouseID = tonumber(HouseID) or 0
  self.HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  if not self.HouseV2Data then
    _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:OpenCharacterListView self.HouseModule:GetHouseV2Data(HouseID) is nil! HouseID: %s", HouseID)
    return
  end
  local WorkType = self.ParentSubModule.SubModuleConfig.HouseTypeToWorkType[self.HouseV2Data.HouseType]
  if nil == WorkType then
    _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:OpenCharacterListView self.HouseV2Data.HouseType invalid! HouseType: %s", self.HouseV2Data.HouseType)
    return
  end
  self:SetCharacterWorkType(WorkType)
  self:SetHourseID(HouseID)
  self:_ProcessPatrolUIData()
  self.ViewModel:OpenWidget("UMG_RealtySystem_CharacterList")
end

function s_CSM_RS_RealtyPatrol:GetReturnPatrolOverviewOnClose()
  return self.bReturnPatrolOverviewOnClose == true
end

function s_CSM_RS_RealtyPatrol:ClearReturnPatrolOverviewOnClose()
  self.bReturnPatrolOverviewOnClose = false
end

function s_CSM_RS_RealtyPatrol:_initDispatchConfig()
  local P_HouseDispatchTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable)
  if not P_HouseDispatchTable then
    _SP.Logger.LogCfgError("P_HouseDispatchTable", nil, nil, "[RealtyPatrol] s_CSM_RS_RealtyPatrol:_initDispatchConfig P_HouseDispatchTable is nil!")
    return
  end
  for HouseID, P_HouseDispatchTableRow in pairs(P_HouseDispatchTable) do
    local HouseDispatch = {}
    HouseDispatch.HouseID = tonumber(HouseID) or 0
    HouseDispatch.SlotNum = tonumber(P_HouseDispatchTableRow.SlotNum) or 0
    HouseDispatch.DispatchTime = tonumber(P_HouseDispatchTableRow.DispatchTime) or 0
    HouseDispatch.DispatchItem = {}
    HouseDispatch.DispatchAttribute = {}
    HouseDispatch.DispatchIdentity = {}
    HouseDispatch.DispatchElement = {}
    for _, OriginalStr in pairs(P_HouseDispatchTableRow.DispatchItem or {}) do
      local ItemData = _SP.SPUtil.split(OriginalStr, "=")
      if 2 == #ItemData then
        table.insert(HouseDispatch.DispatchItem, {
          ItemID = tonumber(ItemData[1]),
          Count = tonumber(ItemData[2])
        })
      else
        _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:_initDispatchConfig P_HouseDispatchTableRow.DispatchItem invalid! HouseID:%s,", HouseID)
      end
    end
    if P_HouseDispatchTableRow.DispatchAttribute and 3 == #P_HouseDispatchTableRow.DispatchAttribute then
      for AttrID, Num in pairs(P_HouseDispatchTableRow.DispatchAttribute) do
        AttrID = tonumber(AttrID) or 0
        Num = tonumber(Num) or 0
        if Num > 0 then
          local C_HousePropertyIconTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HousePropertyIconTable, AttrID)
          if C_HousePropertyIconTableRow then
            table.insert(HouseDispatch.DispatchAttribute, {
              ItemID = tonumber(C_HousePropertyIconTableRow.itemid) or -1,
              Count = Num
            })
          end
        end
      end
    end
    for _, OriginalStr in pairs(P_HouseDispatchTableRow.DispatchIdentity or {}) do
      local IdentityData = _SP.SPUtil.split(OriginalStr, "=")
      if 2 == #IdentityData then
        table.insert(HouseDispatch.DispatchIdentity, {
          Identity = tonumber(IdentityData[1]),
          Count = tonumber(IdentityData[2])
        })
      else
        _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:_initDispatchConfig P_HouseDispatchTableRow.DispatchIdentity invalid! HouseID:%s,", HouseID)
      end
    end
    for _, OriginalStr in pairs(P_HouseDispatchTableRow.DispatchElement or {}) do
      local ElementData = _SP.SPUtil.split(OriginalStr, "=")
      if 2 == #ElementData then
        table.insert(HouseDispatch.DispatchElement, {
          ElementType = tonumber(ElementData[1]),
          Count = tonumber(ElementData[2])
        })
      else
        _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:_initDispatchConfig P_HouseDispatchTableRow.DispatchElement invalid! HouseID:%s,", HouseID)
      end
    end
    self.HouseDispatchMap[HouseID] = HouseDispatch
  end
end

function s_CSM_RS_RealtyPatrol:SetCharacterWorkType(CharacterWorkType)
  self.CharacterWorkType = CharacterWorkType
end

function s_CSM_RS_RealtyPatrol:SetHourseID(HouseID)
  self.HouseID = HouseID
end

function s_CSM_RS_RealtyPatrol:_ProcessPatrolUIData()
  local P_HouseDispatchTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable, self.HouseID)
  if not P_HouseDispatchTableRow then
    _SP.Logger.LogCfgError("P_HouseDispatchTable", self.HouseID, nil, "[RealtyPatrol] s_CSM_RS_RealtyPatrol:_ProcessPatrolUIData self.P_HouseDispatchTable[HouseID] is nil! HouseID: %s", self.HouseID)
    return
  end
  self.ElementRequirementList = {}
  self.IdentityRequirementList = {}
  self.PatrolRawardItemList = {}
  for _, ElementData in pairs(P_HouseDispatchTableRow.DispatchElement or {}) do
    local ElementData = _SP.SPUtil.split(ElementData, "=")
    if 2 == #ElementData then
      table.insert(self.ElementRequirementList, {
        ElementType = tonumber(ElementData[1]),
        Count = tonumber(ElementData[2])
      })
    else
      _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:_ProcessPatrolUIData P_HouseDispatchTable.DispatchElement invalid! HouseID:%s,", self.HouseID)
    end
  end
  for _, IdentityData in pairs(P_HouseDispatchTableRow.DispatchIdentity or {}) do
    local IdentityData = _SP.SPUtil.split(IdentityData, "=")
    if 2 == #IdentityData then
      table.insert(self.IdentityRequirementList, {
        Identity = tonumber(IdentityData[1]),
        Count = tonumber(IdentityData[2])
      })
    else
      _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:_ProcessPatrolUIData P_HouseDispatchTable.DispatchElement invalid! HouseID:%s,", self.HouseID)
    end
  end
  for _, ItemData in pairs(P_HouseDispatchTableRow.DispatchItem or {}) do
    local ItemData = _SP.SPUtil.split(ItemData, "=")
    if 2 == #ItemData then
      table.insert(self.PatrolRawardItemList, {
        ItemID = tonumber(ItemData[1]),
        Count = tonumber(ItemData[2])
      })
    else
      _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:_ProcessPatrolUIData P_HouseDispatchTable.DispatchItem invalid! HouseID:%s,", self.HouseID)
    end
  end
  local FragList = self.ParentSubModule:GetFragmentRewardListByHouseID(self.HouseID)
  for _, FragReward in ipairs(FragList) do
    table.insert(self.PatrolRawardItemList, FragReward)
  end
  self.DispatchTime = P_HouseDispatchTableRow.DispatchTime
  self.SlotNum = P_HouseDispatchTableRow.SlotNum
  self.PatrolUIDataList = {}
  local CharacterDataMap = self.PlayerDetailDataModule:GetCharacterDataMap()
  for InstID, CharacterData in pairs(CharacterDataMap) do
    local CharacterInstID = InstID
    local CharacterID = CharacterData.character_id
    local CharacterLevel = CharacterData.level
    local CharacterElement_Type = CharacterData.Element_Type
    local CharacterIdentity_Type = CharacterData.Identity_Type
    local IsSatisfied = false
    if 0 == #self.ElementRequirementList and 0 == #self.IdentityRequirementList then
      IsSatisfied = true
    else
      for _, ElementRequirement in pairs(self.ElementRequirementList) do
        if CharacterElement_Type == ElementRequirement.ElementType then
          IsSatisfied = true
          break
        end
      end
      for _, IdentityRequirement in pairs(self.IdentityRequirementList) do
        if CharacterIdentity_Type == IdentityRequirement.Identity then
          IsSatisfied = true
          break
        end
      end
    end
    if IsSatisfied then
      local PatrolUIData = {}
      PatrolUIData.CharacterInstID = CharacterInstID
      PatrolUIData.CharacterID = CharacterID
      PatrolUIData.CharacterLevel = CharacterLevel
      PatrolUIData.CharacterElement_Type = CharacterElement_Type
      PatrolUIData.CharacterIdentity_Type = CharacterIdentity_Type
      local HouseDispatchSystem = self.HouseModule:GetSubModuleSystem("HouseDispatch")
      PatrolUIData.EffectTitle, PatrolUIData.EffectDesc = HouseDispatchSystem:GetCharacterEffectDisplayByInstID(CharacterInstID, self.HouseID, nil)
      PatrolUIData.IsSatisfiedCondition = PatrolUIData.EffectDesc ~= ""
      local GlobalEffectList = HouseDispatchSystem:GetCharacterGlobalEffectListByInstID(CharacterInstID, self.HouseID) or {}
      PatrolUIData.PatrolRawardItemList = {}
      local HouseEffectValue = _SP.DataManager.DataEnumTypeConfig.HouseEffectValue
      for _, SkillInfo in pairs(GlobalEffectList) do
        if SkillInfo.IsActive and SkillInfo.EffectTargetType == HouseEffectValue.Reward then
          for _, RewardItem in pairs(SkillInfo.EffectValue or {}) do
            if "table" == type(RewardItem) and RewardItem.ItemID then
              table.insert(PatrolUIData.PatrolRawardItemList, {
                ItemID = RewardItem.ItemID,
                Count = RewardItem.Count
              })
            elseif type(RewardItem) == "string" then
              local itemIDStr, countStr = string.match(RewardItem, "^(%d+)=(%d+)$")
              if itemIDStr then
                table.insert(PatrolUIData.PatrolRawardItemList, {
                  ItemID = tonumber(itemIDStr),
                  Count = tonumber(countStr)
                })
              end
            end
          end
        end
      end
      PatrolUIData.CharacterWorkState = self:GetCharacterWorkState(CharacterInstID)
      table.insert(self.PatrolUIDataList, PatrolUIData)
    end
  end
  table.sort(self.PatrolUIDataList, function(a, b)
    if a.CharacterWorkState ~= b.CharacterWorkState then
      if self.CharacterWorkType == self.ParentSubModule.SubModuleConfig.ECharacterWorkType.Patrol then
        if self.ParentSubModule.SubModuleConfig.EPatrolStateSort[a.CharacterWorkState] ~= nil and self.ParentSubModule.SubModuleConfig.EPatrolStateSort[b.CharacterWorkState] ~= nil then
          return self.ParentSubModule.SubModuleConfig.EPatrolStateSort[a.CharacterWorkState] < self.ParentSubModule.SubModuleConfig.EPatrolStateSort[b.CharacterWorkState]
        else
          _SP.Logger.LogWarn("s_CSM_RS_RealtyPatrol:_ProcessPatrolUIData: CharacterWorkState invalid! a.CharacterWorkState:%s b.CharacterWorkState:%s", a.CharacterWorkState, b.CharacterWorkState)
          return false
        end
      elseif nil ~= self.ParentSubModule.SubModuleConfig.EStationStateSort[a.CharacterWorkState] and nil ~= self.ParentSubModule.SubModuleConfig.EStationStateSort[b.CharacterWorkState] then
        return self.ParentSubModule.SubModuleConfig.EStationStateSort[a.CharacterWorkState] < self.ParentSubModule.SubModuleConfig.EStationStateSort[b.CharacterWorkState]
      else
        _SP.Logger.LogWarn("s_CSM_RS_RealtyPatrol:_ProcessPatrolUIData: CharacterWorkState invalid! a.CharacterWorkState:%s b.CharacterWorkState:%s", a.CharacterWorkState, b.CharacterWorkState)
        return false
      end
    elseif a.CharacterLevel ~= b.CharacterLevel then
      return a.CharacterLevel > b.CharacterLevel
    elseif a.CharacterID ~= b.CharacterID then
      return a.CharacterID > b.CharacterID
    else
      _SP.Logger.LogWarn("s_CSM_RS_RealtyPatrol:_ProcessPatrolUIData: CharacterID invalid! a.CharacterID:%s b.CharacterID:%s", a.CharacterID, b.CharacterID)
      return false
    end
  end)
end

function s_CSM_RS_RealtyPatrol:GetCharacterWorkState(CharacterID)
  local HouseDispatchTypeEnum = _SP.CommonEnumType.HouseDispatchTypeEnum
  local HouseTypeToWorkType = self.ParentSubModule.SubModuleConfig.HouseTypeToWorkType
  local ECharacterWorkType = self.ParentSubModule.SubModuleConfig.ECharacterWorkType
  local ECharacterWorkState = self.ParentSubModule.SubModuleConfig.ECharacterWorkState
  local OccupiedHouseID
  local AllDispatchInfo = self.HouseModule:GatAllDispatchInfoConst() or {}
  for _, DispatchInfo in pairs(AllDispatchInfo) do
    if DispatchInfo.DispatchState == HouseDispatchTypeEnum.Dispatching or DispatchInfo.DispatchState == HouseDispatchTypeEnum.Reward then
      for _, EachCharacterInstID in pairs(DispatchInfo.DispatchedCharacterList or {}) do
        if EachCharacterInstID == CharacterID then
          OccupiedHouseID = DispatchInfo.HouseID
          break
        end
      end
    end
    if nil ~= OccupiedHouseID then
      break
    end
  end
  if nil == OccupiedHouseID then
    return ECharacterWorkState.Free
  end
  if OccupiedHouseID == self.HouseID then
    local SelfWorkType = HouseTypeToWorkType[self.HouseV2Data.HouseType]
    if nil == SelfWorkType then
      _SP.Logger.LogWarn("s_CSM_RS_RealtyPatrol:GetCharacterWorkState: self.HouseV2Data.HouseType is valid! HouseType:%s HouseID:%s", self.HouseV2Data.HouseType, self.HouseID)
      return ECharacterWorkState.Patrol
    end
    if SelfWorkType == ECharacterWorkType.Patrol then
      return ECharacterWorkState.Patrol
    end
    return ECharacterWorkState.SelfStationed
  end
  local HouseV2Data = self.HouseModule:GetHouseV2Data(OccupiedHouseID)
  if not HouseV2Data then
    _SP.Logger.LogWarn("[RealtyPatrol] s_CSM_RS_RealtyPatrol:GetCharacterWorkState self.HouseModule:GetHouseV2Data(HouseID) is nil! HouseID: %s", OccupiedHouseID)
    return ECharacterWorkState.Patrol
  end
  local WorkType = HouseTypeToWorkType[HouseV2Data.HouseType]
  if nil == WorkType then
    _SP.Logger.LogWarn("s_CSM_RS_RealtyPatrol:GetCharacterWorkState: HouseV2Data.HouseType is valid! HouseType:%s HouseID:%s", HouseV2Data.HouseType, OccupiedHouseID)
    return ECharacterWorkState.Patrol
  end
  if WorkType == ECharacterWorkType.Patrol then
    return ECharacterWorkState.Patrol
  end
  return ECharacterWorkState.Stationed
end

function s_CSM_RS_RealtyPatrol:GetHourseID()
  return self.HouseID
end

function s_CSM_RS_RealtyPatrol:GetCharacterWorkType()
  return self.CharacterWorkType
end

function s_CSM_RS_RealtyPatrol:GetPatrolUIDataList()
  return _SP.DeepCopyTable(self.PatrolUIDataList, {})
end

function s_CSM_RS_RealtyPatrol:GetElementRequirementList()
  return _SP.DeepCopyTable(self.ElementRequirementList, {})
end

function s_CSM_RS_RealtyPatrol:GetIdentityRequirementList()
  return _SP.DeepCopyTable(self.IdentityRequirementList, {})
end

function s_CSM_RS_RealtyPatrol:GetPatrolRawardItemList()
  return _SP.DeepCopyTable(self.PatrolRawardItemList, {})
end

function s_CSM_RS_RealtyPatrol:GetDispatchTime()
  return self.DispatchTime
end

function s_CSM_RS_RealtyPatrol:GetSlotNum()
  return self.SlotNum
end

function s_CSM_RS_RealtyPatrol:PatrolUIDataUpdate()
  self:_ProcessPatrolUIData()
end

function s_CSM_RS_RealtyPatrol:GetHouseDispatchByHouseID(HouseID)
  HouseID = tonumber(HouseID) or 0
  if self.HouseDispatchMap[HouseID] then
    return _SP.DeepCopyTable(self.HouseDispatchMap[HouseID], {})
  else
    _SP.Logger.LogWarn("s_CSM_RS_RealtyPatrol:GetHouseDispatchByHouseID: HouseDispatch is nil! HouseID:%s", HouseID)
    return nil
  end
end

function s_CSM_RS_RealtyPatrol:GetHouseDispatch()
  return _SP.DeepCopyTable(self.HouseDispatchMap, {})
end

function s_CSM_RS_RealtyPatrol:GetHouseDispatch()
  return _SP.DeepCopyTable(self.HouseDispatchMap, {})
end

return s_CSM_RS_RealtyPatrol
