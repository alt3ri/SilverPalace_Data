local s_BW_H_HouseDispatch = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_H_HouseDispatch:OnConstruct()
  self._currentDispatchInfo = {}
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  self._lastDispatchSnapshot = {}
  self.DispatchFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDispatchChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._globalEffectCharaSkillMap = {}
  local HouseEffectType = _SP.DataManager.DataEnumTypeConfig.HouseEffectType
  local config = self.SubModuleConfig
  self._effectTypeTable = {
    [HouseEffectType.BuildingCategory] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/EffectType/EffectTypeBuildingCategory"):New(),
    [HouseEffectType.SpecificBuilding] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/EffectType/EffectTypeSpecificBuilding"):New(),
    [HouseEffectType.Occupancy] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/EffectType/EffectTypeOccupancy"):New(),
    [HouseEffectType.Passive] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/EffectType/EffectTypePassive"):New()
  }
  for _, handler in pairs(self._effectTypeTable) do
    handler.SubModuleConfig = config
  end
end

function s_BW_H_HouseDispatch:OnInitialize()
  self:_initGlobalEffectDataTable()
  local FragmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseFragment)
  self:_initFragmentIndexTable(FragmentTable)
  self:_initFragmentRewardMap(FragmentTable)
  self:_initFragmentDescMap()
  self:_initHouseToBlockMap()
end

function s_BW_H_HouseDispatch:OnUnInitialize()
  self._currentDispatchInfo = {}
  self._lastDispatchSnapshot = {}
  self._globalEffectCharaSkillMap = {}
  self._effectTypeTable = {}
  if self.OnDispatchChanged then
    self.OnDispatchChanged:RemoveAll()
    self.OnDispatchChanged = nil
  end
  self._fragIdToHouseId = nil
  self._houseFragmentMeta = nil
  self._houseFragmentRewardMap = nil
  self._houseFragmentDescMap = nil
  self._intelFragmentSourceMap = nil
  self._houseToBlockMap = nil
end

function s_BW_H_HouseDispatch:_initGlobalEffectDataTable()
  self._globalEffectCharaSkillMap = {}
  local GlobalEffectData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseGlobalEffectTable)
  if not GlobalEffectData then
    return
  end
  for _, EachRow in pairs(GlobalEffectData) do
    local CharaID = EachRow.CharaID
    if not self._globalEffectCharaSkillMap[CharaID] then
      self._globalEffectCharaSkillMap[CharaID] = {}
    end
    table.insert(self._globalEffectCharaSkillMap[CharaID], EachRow.ID)
  end
end

function s_BW_H_HouseDispatch:_initFragmentIndexTable(FragmentTable)
  self._fragIdToHouseId = {}
  self._houseFragmentMeta = {}
  if not FragmentTable then
    return
  end
  for FragID, Row in pairs(FragmentTable) do
    self._fragIdToHouseId[FragID] = Row.HouseID
    self._houseFragmentMeta[Row.HouseID] = {
      frag_id = FragID,
      LimitNum = Row.LimitNum or 0,
      count = 0
    }
  end
end

function s_BW_H_HouseDispatch:_initHouseToBlockMap()
  self._houseToBlockMap = {}
  local BlockTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseBlock)
  if not BlockTable then
    return
  end
  for BlockID, Row in pairs(BlockTable) do
    local BlockRow = Row
    local HouseGroup = BlockRow.HouseGroup
    if HouseGroup then
      for _, HouseID in ipairs(HouseGroup) do
        self._houseToBlockMap[HouseID] = {
          ZoneID = BlockRow.ZoneID,
          BlockID = BlockID
        }
      end
    end
  end
end

function s_BW_H_HouseDispatch:_initFragmentDescMap()
  self._houseFragmentDescMap = {}
  local DescTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseFragmentDesc)
  if not DescTable then
    return
  end
  for _, Row in pairs(DescTable) do
    local DescRow = Row
    local HouseID = DescRow.HouseID
    if HouseID then
      self._houseFragmentDescMap[HouseID] = self._houseFragmentDescMap[HouseID] or {}
      local List = self._houseFragmentDescMap[HouseID]
      List[#List + 1] = {
        LimitNum = DescRow.LimitNum,
        Description = DescRow.Description,
        UnLockIcon = DescRow.UnLockIcon
      }
    end
  end
  for _, List in pairs(self._houseFragmentDescMap) do
    table.sort(List, function(a, b)
      return a.LimitNum < b.LimitNum
    end)
  end
end

function s_BW_H_HouseDispatch:_initFragmentRewardMap(FragmentTable)
  self._houseFragmentRewardMap = {}
  local DispatchTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable)
  if not DispatchTable or not FragmentTable then
    return
  end
  for HouseID, DispatchRow in pairs(DispatchTable) do
    local FragmentIDList = DispatchRow.FragmentID or {}
    local TotalWeight = 0
    for _, Entry in ipairs(FragmentIDList) do
      local Parts = _SP.SPUtil.split(Entry, "=")
      TotalWeight = TotalWeight + (tonumber(Parts[3]) or 0)
    end
    if TotalWeight > 0 then
      local RewardList = {}
      for _, Entry in ipairs(FragmentIDList) do
        local Parts = _SP.SPUtil.split(Entry, "=")
        local FragID = tonumber(Parts[1])
        local Count = tonumber(Parts[2]) or 0
        local Weight = tonumber(Parts[3]) or 0
        if FragID and 0 ~= FragID then
          local FragRow = FragmentTable[FragID]
          if FragRow then
            table.insert(RewardList, {
              ItemID = FragRow.Itemid,
              Count = Count,
              IsExtra = false,
              IsFragment = true,
              FragHouseID = FragRow.HouseID,
              Probability = Weight / TotalWeight
            })
          end
        end
      end
      if #RewardList > 0 then
        self._houseFragmentRewardMap[HouseID] = RewardList
      end
    end
  end
  self._intelFragmentSourceMap = {}
  for PatrolHouseID, RewardList in pairs(self._houseFragmentRewardMap) do
    for _, Reward in ipairs(RewardList) do
      if Reward.IsFragment and Reward.FragHouseID then
        local IntelHouseID = Reward.FragHouseID
        self._intelFragmentSourceMap[IntelHouseID] = self._intelFragmentSourceMap[IntelHouseID] or {}
        local SourceList = self._intelFragmentSourceMap[IntelHouseID]
        SourceList[#SourceList + 1] = {
          PatrolHouseID = PatrolHouseID,
          ItemID = Reward.ItemID,
          Count = Reward.Count,
          Probability = Reward.Probability
        }
      end
    end
  end
end

function s_BW_H_HouseDispatch:_processSingleDispatchHouse(HouseSingleInfo, HouseDispatchData)
  local EachDispatchInfo
  local CurrentHouseID = HouseSingleInfo.house_id
  if self._currentDispatchInfo[CurrentHouseID] then
    EachDispatchInfo = self._currentDispatchInfo[CurrentHouseID]
  else
    EachDispatchInfo = {}
    EachDispatchInfo.HouseID = CurrentHouseID
  end
  local StartDispatchTime = HouseSingleInfo.dispatch_time
  EachDispatchInfo.StartDispatchTime = StartDispatchTime
  local DispatchDuration = HouseDispatchData.DispatchTime or 0
  local DispatchEndTime
  if 0 ~= StartDispatchTime then
    DispatchEndTime = StartDispatchTime + DispatchDuration
  else
    DispatchEndTime = 0
  end
  EachDispatchInfo.EndDispatchTime = DispatchEndTime
  EachDispatchInfo.DispatchedCharacterList = {}
  _SP.CopyTable(HouseSingleInfo.char_uid, EachDispatchInfo.DispatchedCharacterList)
  local CurrentTime = self.GlobalTimeSystemCPP:GetSPServerGameTime()
  local DispatchCharacters = HouseSingleInfo.char_uid
  if #DispatchCharacters <= 0 then
    EachDispatchInfo.DispatchState = _SP.CommonEnumType.HouseDispatchTypeEnum.Empty
  elseif 0 ~= DispatchDuration and DispatchEndTime < CurrentTime then
    local OldDispatchState = EachDispatchInfo.DispatchState
    local RewardStata = _SP.CommonEnumType.HouseDispatchTypeEnum.Reward
    if OldDispatchState and OldDispatchState ~= RewardStata then
      self.DispatchFinishedDelegate:Broadcast(CurrentHouseID)
    end
    EachDispatchInfo.DispatchState = RewardStata
  else
    EachDispatchInfo.DispatchState = _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching
  end
  self._currentDispatchInfo[CurrentHouseID] = EachDispatchInfo
end

function s_BW_H_HouseDispatch:UpdateHouseDispatchInfo(HouseList)
  if not HouseList then
    return
  end
  local HouseDispatchData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable)
  for _, EachHouseSingleInfo in pairs(HouseList) do
    local EachHouseId = EachHouseSingleInfo.house_id
    local EachHouseDispatchData = HouseDispatchData[EachHouseId]
    if EachHouseDispatchData then
      self:_processSingleDispatchHouse(EachHouseSingleInfo, EachHouseDispatchData)
    end
  end
end

function s_BW_H_HouseDispatch:OnOtherHouseInfoChange(HouseInfo, bSilent)
  local HouseDispatchData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable)
  local EachHouseId = HouseInfo.house_id
  local EachHouseDispatchData = HouseDispatchData[EachHouseId]
  if EachHouseDispatchData then
    self:_processSingleDispatchHouse(HouseInfo, EachHouseDispatchData)
    local InfoList = {HouseInfo}
    if not bSilent then
      self:BroadcastDispatchChanged(InfoList)
    end
    return InfoList
  end
  return {}
end

function s_BW_H_HouseDispatch:OnOtherHouseListInfoChange(HouseListInfo, bSilent)
  if not HouseListInfo then
    return {}
  end
  local InfoList = {}
  local HouseDispatchData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable)
  for _, EachHouseSingleInfo in pairs(HouseListInfo) do
    local EachHouseId = EachHouseSingleInfo.house_id
    local EachHouseDispatchData = HouseDispatchData[EachHouseId]
    if EachHouseDispatchData then
      self:_processSingleDispatchHouse(EachHouseSingleInfo, EachHouseDispatchData)
      table.insert(InfoList, EachHouseSingleInfo)
    end
  end
  if #InfoList > 0 and not bSilent then
    self:BroadcastDispatchChanged(InfoList)
  end
  return InfoList
end

function s_BW_H_HouseDispatch:OnOtherHouseSysInfoChange(HouseSysInfo)
  if not HouseSysInfo or not HouseSysInfo.fragment_list then
    return
  end
  for _, Entry in ipairs(HouseSysInfo.fragment_list) do
    local HouseID = self._fragIdToHouseId and self._fragIdToHouseId[Entry.frag_id]
    if HouseID and self._houseFragmentMeta[HouseID] then
      self._houseFragmentMeta[HouseID].count = Entry.count
    end
  end
end

function s_BW_H_HouseDispatch:StartDispatch(HouseID, CharacterUIDList)
  local req = {house_id = HouseID, char_uid = CharacterUIDList}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DISPATCH_CHARACTER_TO_HOUSE_REQ, req, false)
end

function s_BW_H_HouseDispatch:CancelDispatch(HouseID)
  local req = {house_id = HouseID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EXIT_CHARACTER_FROM_HOUSE_REQ, req, false)
end

function s_BW_H_HouseDispatch:GetReward(HouseID)
  local req = {house_id = HouseID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CLAIM_DISPATCH_REWARD_REQ, req, false)
end

function s_BW_H_HouseDispatch:Req_BatchDispatchCharacter(DispatchList)
  local reqBody = {dispatch_list = DispatchList}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATCH_DISPATCH_CHARACTER_REQ, reqBody, false)
end

function s_BW_H_HouseDispatch:Req_BatchClaimDispatchReward()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATCH_CLAIM_DISPATCH_REWARD_REQ, {}, false)
end

function s_BW_H_HouseDispatch:GatAllDispatchInfoConst()
  return _SP.SPUtil.MakeDeepConst(self._currentDispatchInfo)
end

function s_BW_H_HouseDispatch:IsDispatchHouse(HouseID)
  local HouseDispatchData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable)
  if not HouseDispatchData[HouseID] then
    return false
  end
  return true
end

function s_BW_H_HouseDispatch:IsDispatchingHouse(HouseID)
  local DispatchInfo = self._currentDispatchInfo[HouseID]
  if not DispatchInfo then
    return false
  end
  return DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching
end

function s_BW_H_HouseDispatch:IsDispatchFinished(HouseID)
  local DispatchInfo = self._currentDispatchInfo[HouseID]
  if not DispatchInfo then
    return false
  end
  local EndTime = DispatchInfo.EndDispatchTime or 0
  if 0 ~= EndTime then
    local CurrentTime = self.GlobalTimeSystemCPP:GetSPServerGameTime()
    return EndTime <= CurrentTime
  end
  return false
end

function s_BW_H_HouseDispatch:GetDispatchInfoConst(HouseID)
  local NeedBroadCast = false
  local DispatchInfo = self._currentDispatchInfo[HouseID]
  if not DispatchInfo then
    return {}
  end
  local HouseV2Data = self.ParentSubModule:GetHouseV2Data(HouseID)
  if not HouseV2Data then
    return {}
  end
  local CharacterList = DispatchInfo.DispatchedCharacterList
  local DispatchEndTime = DispatchInfo.EndDispatchTime or 0
  local CurrentTime = self.GlobalTimeSystemCPP:GetSPServerGameTime()
  if #CharacterList <= 0 then
    DispatchInfo.DispatchState = _SP.CommonEnumType.HouseDispatchTypeEnum.Empty
  elseif HouseV2Data:IsLandMarkHouse() and 0 ~= DispatchEndTime then
    local OldDispatchState = DispatchInfo.DispatchState
    local RewardState = DispatchEndTime <= CurrentTime and _SP.CommonEnumType.HouseDispatchTypeEnum.Reward or _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching
    if OldDispatchState and OldDispatchState ~= RewardState then
      NeedBroadCast = true
      DispatchInfo.DispatchState = RewardState
    end
  else
    DispatchInfo.DispatchState = _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching
  end
  self._currentDispatchInfo[HouseID] = DispatchInfo
  if NeedBroadCast then
    self.DispatchFinishedDelegate:Broadcast(HouseID)
  end
  return _SP.SPUtil.MakeDeepConst(DispatchInfo)
end

function s_BW_H_HouseDispatch:GetHouseDispatchEffectInfoConst(HouseID, CharacterTable)
  local HouseDispatchData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable)
  local HouseDispatchInfo = HouseDispatchData[HouseID]
  if not HouseDispatchInfo then
    _SP.Logger.Log("s_BW_H_HouseDispatch:GetHouseDispatchEffectInfoConst \230\137\190\228\184\141\229\136\176\230\136\191\228\186\167\230\180\190\233\129\163\230\149\176\230\141\174\239\188\140HouseID:" .. tostring(HouseID))
    return {}
  end
  local ResData = {}
  ResData.HouseID = HouseID
  ResData.DispatchPropertyList = self:_calculateDispatchPropertyList(HouseDispatchInfo)
  local CurrentIdentityInfo, CurrentElementInfo = self:_calculateSatisfyIdentityAndElement(CharacterTable)
  ResData.DispatchIdentityList = self:_calculateDispatchIdentityList(HouseDispatchInfo, CurrentIdentityInfo)
  ResData.DispatchElementList = self:_calculateDispatchElementList(HouseDispatchInfo, CurrentElementInfo)
  ResData.PropertyIncreaseList = HouseDispatchInfo.DispatchElement
  return ResData
end

function s_BW_H_HouseDispatch:GetTotalDispatchNumber()
  local TotalNumber = 0
  for _, DispatchInfo in pairs(self._currentDispatchInfo) do
    if DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching then
      TotalNumber = TotalNumber + #DispatchInfo.DispatchedCharacterList
    end
  end
  return TotalNumber
end

function s_BW_H_HouseDispatch:IsCharacterDispatching(InstID)
  for _, DispatchInfo in pairs(self._currentDispatchInfo) do
    if DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching or DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
      for _, EachCharacterInstID in pairs(DispatchInfo.DispatchedCharacterList) do
        if EachCharacterInstID == InstID then
          return true, DispatchInfo.HouseID
        end
      end
    end
  end
  return false, -1
end

function s_BW_H_HouseDispatch:GetCurrentDispatchInfo()
  return _SP.DeepCopyTable(self._currentDispatchInfo, {})
end

function s_BW_H_HouseDispatch:GetCurrentDispatchCount(bIsCentral)
  local CurrentDispatchCount = 0
  for HouseID, DispatchInfo in pairs(self._currentDispatchInfo) do
    if DispatchInfo.DispatchState ~= _SP.CommonEnumType.HouseDispatchTypeEnum.Empty then
      local P_HouseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
      if not P_HouseTableRow then
        _SP.Logger.LogCfgError("P_HouseTable", HouseID, nil, "s_BW_H_HouseDispatch:GetCurrentDispatchCount, P_HouseTableRow is nil, HouseID id=%s", HouseID)
        return 0
      end
      local HouseType = P_HouseTableRow.HouseType
      local ShouldCount = false
      if true == bIsCentral then
        if HouseType == _SP.CommonEnumType.EnmHouseType.Central then
          ShouldCount = true
        end
      elseif HouseType == _SP.CommonEnumType.EnmHouseType.LandMark then
        ShouldCount = true
      end
      if ShouldCount then
        CurrentDispatchCount = CurrentDispatchCount + 1
      end
    end
  end
  return CurrentDispatchCount
end

function s_BW_H_HouseDispatch:GetCurrentHouseCount(bIsCentral)
  local CurrentHouseCount = 0
  for HouseID, DispatchInfo in pairs(self._currentDispatchInfo) do
    local P_HouseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
    if not P_HouseTableRow then
      _SP.Logger.LogCfgError("P_HouseTable", HouseID, nil, "s_BW_H_HouseDispatch:GetCurrentHouseCount, P_HouseTableRow is nil, HouseID id=%s", HouseID)
      return 0
    end
    local IsOpening = false
    local HouseV2Data = self.ParentSubModule:GetHouseV2Data(HouseID)
    if HouseV2Data and HouseV2Data:IsOpening() then
      IsOpening = true
    end
    if IsOpening then
      local HouseType = P_HouseTableRow.HouseType
      local ShouldCount = false
      if true == bIsCentral then
        if HouseType == _SP.CommonEnumType.EnmHouseType.Central then
          ShouldCount = true
        end
      elseif HouseType == _SP.CommonEnumType.EnmHouseType.LandMark then
        ShouldCount = true
      end
      if ShouldCount then
        CurrentHouseCount = CurrentHouseCount + 1
      end
    end
  end
  return CurrentHouseCount
end

function s_BW_H_HouseDispatch:RegisterOnDispatchChanged(luaObject, callback, ...)
  return self.OnDispatchChanged:Register(luaObject, callback, ...)
end

function s_BW_H_HouseDispatch:UnRegisterOnDispatchChanged(bindID)
  self.OnDispatchChanged:UnRegister(bindID)
end

function s_BW_H_HouseDispatch:BroadcastDispatchChanged(InfoList)
  if InfoList and #InfoList > 0 then
    self.OnDispatchChanged:Broadcast(InfoList)
  end
end

function s_BW_H_HouseDispatch:SaveDispatchSnapshot(ClaimedHouseIDList)
  self._lastDispatchSnapshot = {}
  for _, HouseID in ipairs(ClaimedHouseIDList) do
    local DispatchInfo = self._currentDispatchInfo[HouseID]
    if DispatchInfo and DispatchInfo.DispatchedCharacterList and #DispatchInfo.DispatchedCharacterList > 0 then
      local CharList = _SP.DeepCopyTable(DispatchInfo.DispatchedCharacterList, {})
      self._lastDispatchSnapshot[HouseID] = CharList
    end
  end
end

function s_BW_H_HouseDispatch:GetLastDispatchSnapshotConst()
  return _SP.SPUtil.MakeDeepConst(self._lastDispatchSnapshot)
end

function s_BW_H_HouseDispatch:GetFragmentCount(HouseID)
  local Meta = self._houseFragmentMeta and self._houseFragmentMeta[HouseID]
  return Meta and Meta.count or 0
end

function s_BW_H_HouseDispatch:GetFragmentLimitNum(HouseID)
  local Meta = self._houseFragmentMeta and self._houseFragmentMeta[HouseID]
  return Meta and Meta.LimitNum or 0
end

function s_BW_H_HouseDispatch:GetAllFragmentMetaConst()
  return _SP.SPUtil.MakeDeepConst(self._houseFragmentMeta or {})
end

function s_BW_H_HouseDispatch:IsFragmentFull(HouseID)
  local LimitNum = self:GetFragmentLimitNum(HouseID)
  return LimitNum > 0 and LimitNum <= self:GetFragmentCount(HouseID)
end

function s_BW_H_HouseDispatch:GetFragmentRewardListByHouseID(HouseID)
  return self._houseFragmentRewardMap and self._houseFragmentRewardMap[HouseID] or {}
end

function s_BW_H_HouseDispatch:GetFragmentDescListByHouseID(HouseID)
  return self._houseFragmentDescMap and self._houseFragmentDescMap[HouseID] or {}
end

function s_BW_H_HouseDispatch:GetIntelFragmentSourceListByHouseID(IntelHouseID)
  return self._intelFragmentSourceMap and self._intelFragmentSourceMap[IntelHouseID] or {}
end

function s_BW_H_HouseDispatch:GetBlockInfoByHouseID(HouseID)
  return self._houseToBlockMap and self._houseToBlockMap[HouseID]
end

function s_BW_H_HouseDispatch:_calculateDispatchPropertyList(HouseDispatchInfo)
  local PropertyList = {}
  local PropertyData = HouseDispatchInfo.DispatchAttribute
  if not PropertyData or 0 == PropertyData[1] then
    return PropertyList
  end
  for EachProperty, EachNeedValue in ipairs(PropertyData) do
    EachProperty = tonumber(EachProperty)
    EachNeedValue = tonumber(EachNeedValue)
    local CurrentValue = self.ParentSubModule:GetPropertyValue(EachProperty)
    local EachPropertyInfo = {
      PropertyType = EachProperty,
      NeedValue = EachNeedValue,
      OwnedValue = CurrentValue,
      IsSatisfied = EachNeedValue <= CurrentValue
    }
    table.insert(PropertyList, EachPropertyInfo)
  end
  return PropertyList
end

function s_BW_H_HouseDispatch:_calculateSatisfyIdentityAndElement(CharacterTable)
  local CurrentIdentityInfo = {}
  local CurrentElementInfo = {}
  local CharacterTableData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable)
  for EachCharacterID, _ in pairs(CharacterTable) do
    local Identity = CharacterTableData[EachCharacterID].Identity_Type
    local Element = CharacterTableData[EachCharacterID].Element_Type
    if not CurrentIdentityInfo[Identity] then
      CurrentIdentityInfo[Identity] = 0
    end
    CurrentIdentityInfo[Identity] = CurrentIdentityInfo[Identity] + 1
    if not CurrentElementInfo[Element] then
      CurrentElementInfo[Element] = 0
    end
    CurrentElementInfo[Element] = CurrentElementInfo[Element] + 1
  end
  return CurrentIdentityInfo, CurrentElementInfo
end

function s_BW_H_HouseDispatch:_calculateDispatchIdentityList(HouseDispatchInfo, CurrentIdentityInfo)
  local IdentityList = {}
  local IdentityData = HouseDispatchInfo.DispatchIdentity
  if not IdentityData or 0 == IdentityData[1] then
    return IdentityList
  end
  for _, EachIdentityData in ipairs(IdentityData) do
    local EachIdentityDataList = _SP.SPUtil.split(EachIdentityData, "=")
    local EachIdentityID = tonumber(EachIdentityDataList[1])
    local EachNeedNumber = tonumber(EachIdentityDataList[2])
    local CurrentNumber = CurrentIdentityInfo[EachIdentityID] or 0
    local EachIdentityInfo = {
      IdentityID = EachIdentityID,
      NeedNumber = EachNeedNumber,
      OwnedNumber = CurrentNumber,
      IsSatisfied = EachNeedNumber <= CurrentNumber
    }
    table.insert(IdentityList, EachIdentityInfo)
  end
  return IdentityList
end

function s_BW_H_HouseDispatch:_calculateDispatchElementList(HouseDispatchInfo, CurrentElementInfo)
  local ElementList = {}
  local ElementData = HouseDispatchInfo.DispatchElement
  if not ElementData then
    return ElementList
  end
  local ElementDataList = _SP.SPUtil.split(ElementData, "=")
  for EachElementID, EachNeedNumber in pairs(ElementDataList) do
    EachElementID = tonumber(EachElementID)
    EachNeedNumber = tonumber(EachNeedNumber)
    local CurrentNumber = CurrentElementInfo[EachElementID] or 0
    local EachElementInfo = {
      ElementID = EachElementID,
      NeedNumber = EachNeedNumber,
      OwnedNumber = CurrentNumber,
      IsSatisfied = EachNeedNumber <= CurrentNumber
    }
    table.insert(ElementList, EachElementInfo)
  end
  return ElementList
end

function s_BW_H_HouseDispatch:_getEffectValueByCharLevel(effectRow, charLevel)
  if charLevel >= 80 then
    return effectRow.EffectValue5
  elseif charLevel >= 60 then
    return effectRow.EffectValue4
  elseif charLevel >= 40 then
    return effectRow.EffectValue3
  elseif charLevel >= 20 then
    return effectRow.EffectValue2
  else
    return effectRow.EffectValue1
  end
end

function s_BW_H_HouseDispatch:_getCharacterGlobalEffectListImpl(charID, charLevel, houseID, effectTypeFilterList)
  local SkillList = {}
  local SkillIDList = self._globalEffectCharaSkillMap[charID]
  if not SkillIDList then
    return SkillList
  end
  local dispatchCount = 0
  local DispatchInfo = self._currentDispatchInfo[houseID]
  if DispatchInfo and DispatchInfo.DispatchedCharacterList then
    dispatchCount = #DispatchInfo.DispatchedCharacterList
  end
  local intelBuildType
  local houseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, houseID)
  if houseTableRow and houseTableRow.IntelBuildType then
    intelBuildType = houseTableRow.IntelBuildType
  end
  local context = {
    houseID = houseID,
    dispatchCount = dispatchCount,
    intelBuildType = intelBuildType
  }
  local FilterSet
  if effectTypeFilterList and #effectTypeFilterList > 0 then
    FilterSet = {}
    for _, effectType in ipairs(effectTypeFilterList) do
      FilterSet[effectType] = true
    end
  end
  local EffectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseGlobalEffectTable)
  local levelIndex
  if charLevel >= 80 then
    levelIndex = 5
  elseif charLevel >= 60 then
    levelIndex = 4
  elseif charLevel >= 40 then
    levelIndex = 3
  elseif charLevel >= 20 then
    levelIndex = 2
  else
    levelIndex = 1
  end
  for _, SkillID in ipairs(SkillIDList) do
    local EffectRow = EffectTable[SkillID]
    if EffectRow then
      local EffectType = EffectRow.EffectType
      local Handler = self._effectTypeTable[EffectType]
      local IsActive = false
      if Handler then
        IsActive = Handler:IsEffective(EffectRow, context)
      else
        _SP.Logger.LogWarn("s_BW_H_HouseDispatch:_getCharacterGlobalEffectListImpl \230\156\170\230\179\168\229\134\140\231\154\132 EffectType=%d, SkillID=%d", EffectType, SkillID)
      end
      local IsVisible = true
      if FilterSet then
        IsVisible = true == FilterSet[EffectType]
      end
      local EffectValueArr = self:_getEffectValueByCharLevel(EffectRow, charLevel)
      local EffectValue = Handler and Handler:ParseEffectValue(EffectValueArr) or {}
      local Description = Handler and Handler:GetDescription(EffectRow, EffectValue, levelIndex) or ""
      local SkillInfo = {
        IsActive = IsActive,
        IsVisible = IsVisible,
        EffectTargetType = EffectRow.EffectTargetType,
        EffectValue = EffectValue,
        Description = Description,
        EffectType = EffectType,
        EffectRow = EffectRow,
        EffectTitle = Handler and Handler:GetTitle(EffectRow, levelIndex) or ""
      }
      table.insert(SkillList, SkillInfo)
    end
  end
  return SkillList
end

function s_BW_H_HouseDispatch:GetCharacterGlobalEffectList(charID, houseID, effectTypeFilterList)
  local PlayerDetailData = self:GetOtherSubModule("PlayerDetailDataModule")
  local instID = PlayerDetailData:GetInstIDByCharacterID(charID)
  local charLevel = PlayerDetailData:GetCharacterLevel(instID)
  return self:_getCharacterGlobalEffectListImpl(charID, charLevel, houseID, effectTypeFilterList)
end

function s_BW_H_HouseDispatch:GetCharacterGlobalEffectListByInstID(instID, houseID, effectTypeFilterList)
  local PlayerDetailData = self:GetOtherSubModule("PlayerDetailDataModule")
  local charID = PlayerDetailData:GetCharacterIDByInstID(instID)
  local charLevel = PlayerDetailData:GetCharacterLevel(instID)
  return self:_getCharacterGlobalEffectListImpl(charID, charLevel, houseID, effectTypeFilterList)
end

function s_BW_H_HouseDispatch:GetCharacterEffectDisplayByInstID(instID, houseID, targetTypeFilter)
  local EffectList = self:GetCharacterGlobalEffectListByInstID(instID, houseID, nil) or {}
  for _, SkillInfo in ipairs(EffectList) do
    local TargetMatch = nil == targetTypeFilter or SkillInfo.EffectTargetType == targetTypeFilter
    if SkillInfo.IsActive and SkillInfo.Description and SkillInfo.Description ~= "" and TargetMatch then
      return SkillInfo.EffectTitle or "", SkillInfo.Description
    end
  end
  if self.ParentSubModule:IsIntelHouse(houseID) then
    return "", _SP.MultiLanguageManager:GetLanguageTransData(1890000089)
  else
    return "", _SP.MultiLanguageManager:GetLanguageTransData(1890000052)
  end
end

return s_BW_H_HouseDispatch
