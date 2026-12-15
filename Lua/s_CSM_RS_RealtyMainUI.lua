local TalentDataSystem = require("Module.CommonSubModule.SubModule_PlayerDetailData.ModuleSystem.Team.s_CSM_PDD_AutoFightTeam").TalentDataSystem
local s_CSM_RS_RealtyMainUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RS_RealtyMainUI:OnConstruct(waitingList)
end

function s_CSM_RS_RealtyMainUI:OnInitialize(waitingList)
  self.HouseModule = self:GetOtherSubModule("House")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  self:_ResetClaimIncomeState()
  self.HouseInfoList = {}
  self.CurrTargetID = 0
  self.CurrTargetIDList = {}
  self.CurrGroupID = 0
  self.LastTargetID = 0
  self.HouseGroupDataList = {}
  self.SelectedQuestItemIndex = -1
  self.SelectedAreaIndex = -1
  self.TargetMapID = nil
  self.CurrMapID = nil
  self.CurrZoneID = nil
  self.MaxManagementGrade = -1
  self.MapExplorationManger = self:GetOtherSubModule("MapExplorationManger")
  self.SystemActiveParams = nil
  self.ERewardType = {Item = 1, Attr = 2}
  self.EHouseDispatchType = {
    Empty = 1,
    Dispatching = 2,
    Reward = 3
  }
  self.P_MapData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  self.C_House = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)
  self.ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  self.P_HouseGrade = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseGradeTable)
  self.C_HouseZone = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZone)
  self.P_HouseLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseLevelTable)
  self.NavType = _SP.DataManager.DataEnumTypeConfig.NavType.House
  self.NavModule = self:GetOtherSubModule("NavigationSubModule")
  self.HouseZoneIDList = {}
  self.HouseZoneDataList = {}
  self.HouseZoneMapID2DataList = {}
  self.TargetGroupRewardResponse = {}
  self.TargetRewardAniDisplayState = false
  self.HouseMapID2SubRegionIDs = {}
  self.MainRegionIDList = {}
  self.HouseIconNavMap = {}
  self.SwitchAreaHouseIconNavMap = {}
  self.BlockID2ControllerIDTable = {}
  self.SubRegionPictureMap = {}
  self.SwitchAreaHouseIconControllerIDMap = {}
  self.OnZoneSwitchDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseIconLoadedFinishDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSwitchAreaHouseIconLoadedFinishDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:PreprocessStaticData()
  self:RegisterHouseDelegateEvent()
end

function s_CSM_RS_RealtyMainUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_RS_RealtyMainUI:OnActive()
  self:BuildCurrentTargetIDList()
end

function s_CSM_RS_RealtyMainUI:OnClear(waitingList)
  self.TargetRewardAniDisplayState = false
  self:_ResetClaimIncomeState()
end

function s_CSM_RS_RealtyMainUI:OnUnInitialize()
  self.TargetRewardAniDisplayState = false
  self:_ResetClaimIncomeState()
  self:UnRegisterHouseDelegateEvent()
end

function s_CSM_RS_RealtyMainUI:PreprocessStaticData()
  self:BuildHouseGroupDataList()
  self:BuildLastTargetID()
  self:BuildHouseInfoList()
  self:CalcMaxManagementGrade()
  self:BuildHouseZoneDataList()
  self:BuildCurrentTargetIDList()
  self:BuildHouseMapID2SubRegionIDs()
  self:GenHouseIconNavMap()
  self:GenSwitchAreaHouseIconNavMap()
end

function s_CSM_RS_RealtyMainUI:RegisterHouseDelegateEvent()
  self.OnTargetGroupChangeDeleID = self.HouseModule:RegisterTargetGroupChangeDelegate(self, self.BuildCurrentTargetIDList)
  self._ClaimIncomeResponseDelegateID = self.HouseModule:RegisterClaimIncomeResponseDelegate(self, self._OnClaimIncomeResponse)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self._ClaimIncomeDisconnectedHandlerID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._ResetClaimIncomeState)
end

function s_CSM_RS_RealtyMainUI:UnRegisterHouseDelegateEvent()
  if self._ClaimIncomeResponseDelegateID then
    self.HouseModule:UnRegisterClaimIncomeResponseDelegate(self._ClaimIncomeResponseDelegateID)
    self._ClaimIncomeResponseDelegateID = nil
  end
  if self._ClaimIncomeDisconnectedHandlerID then
    _SP.NetWork:UnRegisterNetHandler(self._ClaimIncomeDisconnectedHandlerID)
    self._ClaimIncomeDisconnectedHandlerID = nil
  end
  if self.OnTargetGroupChangeDeleID then
    self.HouseModule:UnRegisterTargetGroupChangeDelegate(self.OnTargetGroupChangeDeleID)
    self.OnTargetGroupChangeDeleID = nil
  end
  if self.OnZoneSwitchDelegate then
    self.OnZoneSwitchDelegate:RemoveAll()
    self.OnZoneSwitchDelegate = nil
  end
  if self.OnHouseIconLoadedFinishDelegate then
    self.OnHouseIconLoadedFinishDelegate:RemoveAll()
    self.OnHouseIconLoadedFinishDelegate = nil
  end
  if self.OnSwitchAreaHouseIconLoadedFinishDelegate then
    self.OnSwitchAreaHouseIconLoadedFinishDelegate:RemoveAll()
    self.OnSwitchAreaHouseIconLoadedFinishDelegate = nil
  end
end

function s_CSM_RS_RealtyMainUI:Req_ClaimAllIncome()
  if self._ClaimIncomeStage then
    return false
  end
  if self.HouseModule:IsInClaimCD() then
    return self.HouseModule:Req_HouseIncome()
  end
  if self.HouseModule:GetTotalCurrentIncome() <= 0 then
    if self.IntelCenterModule:GetTotalPendingIncome() > 0 then
      return self:_Req_ClaimIntelIncome()
    end
    return self.HouseModule:Req_HouseIncome()
  end
  self._ClaimIncomeStage = _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins
  self.bContinueClaimIntelIncome = true
  if not self.HouseModule:Req_HouseIncome() then
    self:_ResetClaimIncomeState()
    return false
  end
  return true
end

function s_CSM_RS_RealtyMainUI:_Req_ClaimIntelIncome()
  self.bContinueClaimIntelIncome = false
  if self.IntelCenterModule:GetTotalPendingIncome() <= 0 then
    self:_ResetClaimIncomeState()
    return false
  end
  self._ClaimIncomeStage = _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin
  if not self.IntelCenterModule:Req_ClaimIntelIncome() then
    self:_ResetClaimIncomeState()
    return false
  end
  return true
end

function s_CSM_RS_RealtyMainUI:_OnClaimIncomeResponse(MoneyType, Result)
  if not self._ClaimIncomeStage or self._ClaimIncomeStage ~= MoneyType then
    return
  end
  if 0 == Result and MoneyType == _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins and self.bContinueClaimIntelIncome then
    self:_Req_ClaimIntelIncome()
  else
    self:_ResetClaimIncomeState()
  end
end

function s_CSM_RS_RealtyMainUI:CancelContinueClaimIncome()
  self.bContinueClaimIntelIncome = false
end

function s_CSM_RS_RealtyMainUI:_ResetClaimIncomeState()
  self._ClaimIncomeStage = nil
  self.bContinueClaimIntelIncome = false
end

function s_CSM_RS_RealtyMainUI:RegisterZoneSwitchDelegate(lua_object, callback, ...)
  return self.OnZoneSwitchDelegate:Register(lua_object, callback, ...)
end

function s_CSM_RS_RealtyMainUI:UnRegisterZoneSwitchDelegate(HandleID)
  self.OnZoneSwitchDelegate:UnRegister(HandleID)
end

function s_CSM_RS_RealtyMainUI:BroadcastZoneSwitchEvent(CurrZoneID, TargetAreaIndex, TargetMapID)
  self.OnZoneSwitchDelegate:Broadcast(CurrZoneID, TargetAreaIndex, TargetMapID)
end

function s_CSM_RS_RealtyMainUI:RegisterHouseIconLoadedFinishDelegate(lua_object, callback, ...)
  return self.OnHouseIconLoadedFinishDelegate:Register(lua_object, callback, ...)
end

function s_CSM_RS_RealtyMainUI:UnRegisterHouseIconLoadedFinishDelegate(HandleID)
  self.OnHouseIconLoadedFinishDelegate:UnRegister(HandleID)
end

function s_CSM_RS_RealtyMainUI:RegisterSwitchAreaHouseIconLoadedFinishDelegate(lua_object, callback, ...)
  return self.OnSwitchAreaHouseIconLoadedFinishDelegate:Register(lua_object, callback, ...)
end

function s_CSM_RS_RealtyMainUI:UnRegisterSwitchAreaHouseIconLoadedFinishDelegate(HandleID)
  if self.OnSwitchAreaHouseIconLoadedFinishDelegate then
    self.OnSwitchAreaHouseIconLoadedFinishDelegate:UnRegister(HandleID)
  end
end

function s_CSM_RS_RealtyMainUI:BuildCurrentTargetIDList(NewGroupID)
  local TargetIDList = {}
  local CurrentTargetInfoConst = self.HouseModule:GetCurrentTargetInfoConst()
  for EachTargetID, TargetInfo in pairs(CurrentTargetInfoConst) do
    TargetIDList[#TargetIDList + 1] = EachTargetID
    self.CurrGroupID = TargetInfo.TargetGroupID
  end
  table.sort(TargetIDList)
  self.CurrTargetIDList = TargetIDList
end

function s_CSM_RS_RealtyMainUI:GetCurrentTargetIDList()
  return self.CurrTargetIDList
end

function s_CSM_RS_RealtyMainUI:BuildLastTargetID()
  local LastTargetID = 0
  local TargetTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTargetTable) or {}
  for TargetID, _ in pairs(TargetTable) do
    local NumericTargetID = tonumber(TargetID)
    if NumericTargetID and LastTargetID < NumericTargetID then
      LastTargetID = NumericTargetID
    end
  end
  self.LastTargetID = LastTargetID
end

function s_CSM_RS_RealtyMainUI:BuildHouseGroupDataList()
  local HouseGroupDataList = {}
  local HouseGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseGroupTable)
  for index, groupData in pairs(HouseGroupTable) do
    local HouseGroupData = {
      ItemReward = self:FilterItemRewardList(groupData.ItemReward or {}),
      AttributeReward = self:FilterAttrRewardList(groupData.AttributeReward or {}),
      FindHouse = groupData.FindHouse,
      TaskId = groupData.TaskId
    }
    HouseGroupData.TotalReward = self:AddTotalRewardList(HouseGroupData)
    HouseGroupDataList[groupData.ID] = HouseGroupData
  end
  self.HouseGroupDataList = HouseGroupDataList
end

function s_CSM_RS_RealtyMainUI:GetHouseGroupDataList()
  return self.HouseGroupDataList
end

function s_CSM_RS_RealtyMainUI:GetSingleHouseGroupData(GroupID)
  local SingleHouseGroupReward = self.HouseGroupDataList[GroupID]
  if not SingleHouseGroupReward then
    _SP.Logger.LogFormat("s_CSM_RS_RealtyMainUI GetSingleHouseGroupData \230\137\190\228\184\141\229\136\176\229\175\185\229\186\148\231\155\174\230\160\135\231\187\132ID,ID:%s", GroupID)
    return nil
  end
  return SingleHouseGroupReward
end

function s_CSM_RS_RealtyMainUI:GetCurrentHouseGroupData()
  local HouseGroupData
  HouseGroupData = self.HouseGroupDataList[self.CurrGroupID]
  if not HouseGroupData then
    _SP.Logger.LogWarn("s_CSM_RS_RealtyMainUI GetCurrentHouseGroupData HouseGroupID\228\184\186%s\230\151\182\239\188\140\230\151\160\229\175\185\229\186\148\231\155\174\230\160\135\231\187\132\230\149\176\230\141\174", self.CurrGroupID)
  end
  return HouseGroupData
end

function s_CSM_RS_RealtyMainUI:_HasTargetGroupReward(HouseGroupData)
  if _SP.SPUtil.CountTableNum(HouseGroupData.TotalReward or {}) > 0 then
    return true
  end
  if (tonumber(HouseGroupData.FindHouse) or 0) > 0 then
    return true
  end
  return (tonumber(HouseGroupData.TaskId) or 0) > 0
end

function s_CSM_RS_RealtyMainUI:IsCurrentTargetGroupFinalStage()
  local CurrentHouseGroupData = self:GetCurrentHouseGroupData()
  if not CurrentHouseGroupData then
    return false
  end
  return not self:_HasTargetGroupReward(CurrentHouseGroupData)
end

function s_CSM_RS_RealtyMainUI:SetTargetRewardAniDisplayState(bIsDisplaying)
  self.TargetRewardAniDisplayState = bIsDisplaying and true or false
end

function s_CSM_RS_RealtyMainUI:GetTargetRewardAniDisplayState()
  return self.TargetRewardAniDisplayState == true
end

function s_CSM_RS_RealtyMainUI:FilterItemRewardList(ItemReward)
  local ResultList = {}
  for index, reward in pairs(ItemReward or {}) do
    local ItemID, ItemCount, ItemIconPath = table.unpack(_SP.SPUtil.split(reward, "="))
    if self.ItemUITable then
      local ItemUIInfo = self.ItemUITable[tonumber(ItemID)] or {}
      ItemIconPath = ItemUIInfo.Icon
    end
    ResultList[index] = {
      ItemID = tonumber(ItemID),
      Count = tonumber(ItemCount),
      IconPath = ItemIconPath,
      RewardType = self.ERewardType.Item
    }
  end
  return ResultList
end

function s_CSM_RS_RealtyMainUI:FilterAttrRewardList(AttrReward)
  local ResultList = {}
  for index, enumType in pairs(_SP.CommonEnumType.HousePropertyTypeEnum) do
    local Attr = AttrReward[enumType]
    if Attr then
      ResultList[enumType] = {
        Count = Attr,
        IconPath = self.HouseModule:GetPropertyIcon(enumType),
        RewardType = self.ERewardType.Attr
      }
    end
  end
  return ResultList
end

function s_CSM_RS_RealtyMainUI:AddTotalRewardList(HouseGroupData)
  local TotalRewardList = {}
  local HouseGroupRewards = {
    HouseGroupData.ItemReward,
    HouseGroupData.AttributeReward
  }
  for i, rewards in pairs(HouseGroupRewards) do
    local Offset = 0
    for k = 1, i - 1 do
      Offset = Offset + #(HouseGroupRewards[k] or {})
    end
    for j, reward in pairs(rewards) do
      TotalRewardList[Offset + j] = reward
    end
  end
  return TotalRewardList
end

function s_CSM_RS_RealtyMainUI:GetFilterTargetGroupRewardResponse(TargetInfo)
  local RewardResponse = {}
  local Items = TargetInfo.items or {}
  for Index, Item in pairs(Items) do
    if self.ItemUITable then
      local ItemID = tonumber(Item.item_id)
      local ItemUIInfo = self.ItemUITable[ItemID] or {}
      local ItemIconPath = ItemUIInfo.Icon
      table.insert(RewardResponse, {
        item_id = ItemID,
        icon_path = ItemIconPath,
        count = Item.count,
        reward_type = self.ERewardType.Item
      })
    end
  end
  local AttrValues = {
    [_SP.CommonEnumType.HousePropertyTypeEnum.Famous] = TargetInfo.attr_fame or 0,
    [_SP.CommonEnumType.HousePropertyTypeEnum.Positive] = TargetInfo.attr_positive or 0,
    [_SP.CommonEnumType.HousePropertyTypeEnum.Passenger] = TargetInfo.attr_passenger or 0
  }
  for AttrType, AttrValue in pairs(AttrValues) do
    local AttrIconPath = self.HouseModule:GetPropertyIcon(AttrType)
    if AttrValue > 0 then
      table.insert(RewardResponse, {
        icon_path = AttrIconPath,
        count = AttrValue,
        reward_type = self.ERewardType.Attr
      })
    end
  end
  return RewardResponse
end

function s_CSM_RS_RealtyMainUI:BuildHouseInfoList()
  local C_House = self.C_House or {}
  local HouseInfoList = {}
  for _, C_HouseData in pairs(C_House) do
    local HouseID = C_HouseData.ID
    local HouseInfo = {
      HouseID = HouseID,
      SequenceID = C_HouseData.SequenceID,
      ShopAddressNum = C_HouseData.ShopAddressNum,
      MapID = C_HouseData.MapID,
      ShopAddress = self:GetLocalShopAddressFromIDs(C_HouseData.ShopAddress),
      ShopAddressSub = self:GetLocalShopAddressFromIDs(C_HouseData.ShopAddressSub),
      ShopAddressNote = self:GetLocalShopAddressFromIDs(C_HouseData.ShopAddressNote),
      RealEstateName = self:GetShopAddressFromIDs(C_HouseData.RealEstateName),
      OwnerName = self:GetShopAddressFromIDs(C_HouseData.OwnerName),
      BusinessName = self:GetShopAddressFromIDs(C_HouseData.BusinessName),
      WorldID = self:GetHouseWorldID(C_HouseData.MapID),
      ImagePath = C_HouseData.ImagePath,
      FullShopAddress = self:GetLocalShopFullAddress(C_HouseData),
      FullShopAddressSub = self:GetLocalShopFullAddress(C_HouseData, true),
      HouseIconPath = self.HouseModule:GetHouseIconPath(HouseID),
      DetailImagePath = C_HouseData.DetailImagePath
    }
    local P_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
    if P_HouseData then
      HouseInfo.Attribute = P_HouseData.Attribute
      HouseInfo.AttrRequired = P_HouseData.AttrRequired
      HouseInfo.LevelGroup = P_HouseData.LevelGroup
      HouseInfo.SlotNum = self:_GetSlotNum(P_HouseData)
      HouseInfo.HouseType = P_HouseData.HouseType
    end
    HouseInfoList[HouseID] = HouseInfo
  end
  self.HouseInfoList = HouseInfoList
end

function s_CSM_RS_RealtyMainUI:GetHouseInfoList()
  return self.HouseInfoList
end

function s_CSM_RS_RealtyMainUI:GetHouseInfoByID(HouseID)
  return self.HouseInfoList[HouseID]
end

function s_CSM_RS_RealtyMainUI:GetHouseInfoListByType(HouseType, bSort, bIsOwned)
  local HouseList = {}
  for _, HouseInfo in pairs(self.HouseInfoList) do
    if HouseInfo.HouseType == HouseType then
      if true == bIsOwned then
        if self.HouseModule:IsOwnedHouse(HouseInfo.HouseID) then
          HouseList[#HouseList + 1] = HouseInfo
        end
      else
        HouseList[#HouseList + 1] = HouseInfo
      end
    end
  end
  if bSort then
    table.sort(HouseList, function(a, b)
      return (a.HouseID or 0) < (b.HouseID or 0)
    end)
  end
  return HouseList
end

function s_CSM_RS_RealtyMainUI:GetLocalShopAddressFromIDs(TextID)
  local ShopAddress = ""
  if nil ~= TextID then
    if type(TextID) ~= "table" then
      ShopAddress = _SP.RichTextUtil.TryRichTextConversation(string.format("<Address %s></Address>", TextID))
    else
      ShopAddress = _SP.RichTextUtil.TryRichTextConversation(string.format("<Address %s></Address>", table.concat(TextID, "|")))
    end
  end
  return ShopAddress
end

function s_CSM_RS_RealtyMainUI:GetLocalShopFullAddress(HouseInfo, bIsSub)
  local ShopAddressList, ShopFullAddress = {}, ""
  local ShopAddress = bIsSub and HouseInfo.ShopAddressSub or HouseInfo.ShopAddress
  if ShopAddress then
    if type(ShopAddress) == "table" then
      ShopAddressList = _SP.SPUtil.clone(ShopAddress)
    else
      ShopAddressList[#ShopAddressList + 1] = ShopAddress
    end
    local ShopAddressSuffixList = {}
    local ShopAddressNum, ShopAddressNote = HouseInfo.ShopAddressNum, HouseInfo.ShopAddressNote
    if ShopAddressNum then
      table.insert(ShopAddressSuffixList, "{" .. ShopAddressNum .. "}")
    end
    if ShopAddressNote then
      table.insert(ShopAddressSuffixList, ShopAddressNote)
    end
    table.insert(ShopAddressList, table.concat(ShopAddressSuffixList))
    local ShopAddressListText = string.format("<Address %s></Address>", table.concat(ShopAddressList, "|"))
    ShopFullAddress = _SP.RichTextUtil.TryRichTextConversation(ShopAddressListText)
    _SP.Logger.LogFormat("s_CSM_RS_RealtyMainUI>>>GetLocalShopFullAddress>>>ShopAddressSuffixList:%s>>>ShopFullAddress:%s>>>bIsSub:%s", ShopAddressSuffixList, ShopFullAddress, bIsSub)
  end
  return ShopFullAddress
end

function s_CSM_RS_RealtyMainUI:GetShopAddressFromIDs(TextID)
  local ShopAddress = ""
  if nil ~= TextID then
    if type(TextID) ~= "table" then
      ShopAddress = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(TextID))
    else
      local ShopAddressList = {}
      for index = 1, #TextID do
        ShopAddressList[#ShopAddressList + 1] = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(TextID[index]))
      end
      ShopAddress = table.concat(ShopAddressList)
    end
  end
  return ShopAddress
end

function s_CSM_RS_RealtyMainUI:GetHouseWorldID(MapID)
  local WorldID = 100
  if self.P_MapData ~= nil then
    local MapData = self.P_MapData[MapID]
    WorldID = MapData and MapData.WorldID
  end
  return WorldID
end

function s_CSM_RS_RealtyMainUI:CalcMaxManagementGrade()
  local MaxManagementGrade = 0
  local HouseCommTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseCommTable) or {}
  for _, HouseComm in pairs(HouseCommTable) do
    if HouseComm.Key == _SP.DataManager.DataEnumTypeConfig.HouseCommType.HouseSysMaxLevel then
      MaxManagementGrade = HouseComm.Value
    end
  end
  self.MaxManagementGrade = MaxManagementGrade
end

function s_CSM_RS_RealtyMainUI:GetMaxManagementGrade()
  return self.MaxManagementGrade
end

function s_CSM_RS_RealtyMainUI:_GetSlotNum(HouseData)
  local Pattern = "^Slot%d+CountLevel$"
  local SlotNum = 0
  for Key, Value in pairs(HouseData) do
    if type(Key) == "string" and string.match(Key, Pattern) and Value > 0 then
      SlotNum = SlotNum + 1
    end
  end
  return SlotNum
end

function s_CSM_RS_RealtyMainUI:GetHouseLevelGroupInfo(LevelGroupID)
end

function s_CSM_RS_RealtyMainUI:SetSelectedQuestItemIndex(Index)
  self.SelectedQuestItemIndex = Index
  self.CurrTargetID = self.CurrTargetIDList[Index]
end

function s_CSM_RS_RealtyMainUI:GetSelectedQuestItemIndex()
  return self.SelectedQuestItemIndex, self.CurrTargetID
end

function s_CSM_RS_RealtyMainUI:GetDispatchStateCount()
  local AllDispatchInfo = self.HouseModule:GatAllDispatchInfoConst()
  local DispatchStateCountMap = {}
  for _, data in pairs(AllDispatchInfo) do
    local DispatchState = data.DispatchState
    local PrevDispatchStateCount = DispatchStateCountMap[DispatchState] or 0
    DispatchStateCountMap[DispatchState] = PrevDispatchStateCount + 1
  end
  return DispatchStateCountMap, _SP.SPUtil.CountTableNum(AllDispatchInfo)
end

function s_CSM_RS_RealtyMainUI:GetHouseZoneCount()
  local HouseZoneCount = _SP.SPUtil.CountTableNum(self.C_HouseZone)
  if 0 == HouseZoneCount then
    _SP.Logger.LogWarn("s_CSM_RS_RealtyMainUI C_HouseZone\232\161\168\233\149\191\229\186\166\228\184\1860")
  end
  return HouseZoneCount
end

function s_CSM_RS_RealtyMainUI:BuildHouseZoneDataList()
  self:FilterHouseZoneDataList()
  self:UpdateHouseUnlockState()
end

function s_CSM_RS_RealtyMainUI:FilterHouseZoneDataList()
  self.HouseZoneIDList = {}
  self.HouseZoneDataList = {}
  self.HouseZoneMapID2DataList = {}
  local IDArray = {}
  for _, data in pairs(self.C_HouseZone or {}) do
    local ZoneData = _SP.SPUtil.clone(data)
    local MapID, ZoneName = ZoneData.MapID, ZoneData.ZoneName
    local MapNameID = self:GetMapName(MapID)
    ZoneData.MapNameID = MapNameID
    ZoneData.RealName = ZoneName and ZoneName or MapNameID
    local BlockIDList = self.HouseModule:GetCurrentZoneBlockListConst(data.ID)
    ZoneData.HouseType2BlockIDMap = self:GetHouseType2BlockIDMap(BlockIDList)
    local TopPriorityHouseType, TopPriorityBlockID = self:GetTopPriorityHouseTypeByTypeMap(ZoneData.HouseType2BlockIDMap)
    ZoneData.TopPriorityHouseType = TopPriorityHouseType
    ZoneData.TopPriorityBlockID = TopPriorityBlockID
    ZoneData.TopPriorityHouseID = self:_GetRepresentativeHouseIDByBlockID(TopPriorityBlockID)
    self.HouseZoneDataList[data.ID] = ZoneData
    IDArray[#IDArray + 1] = data.ID
  end
  table.sort(IDArray)
  for _, ID in ipairs(IDArray) do
    local ZoneData = self.HouseZoneDataList[ID]
    self.HouseZoneIDList[#self.HouseZoneIDList + 1] = ID
    local MapID = ZoneData.MapID
    if not self.HouseZoneMapID2DataList[MapID] then
      self.HouseZoneMapID2DataList[MapID] = {}
    end
    local Bucket = self.HouseZoneMapID2DataList[MapID]
    Bucket[#Bucket + 1] = _SP.SPUtil.clone(ZoneData)
  end
  if _SP.SPUtil.CountTableNum(self.HouseZoneDataList) <= 0 then
    _SP.Logger.LogWarn("s_CSM_RS_RealtyMainUI FilterHouseZoneDataList \230\151\160\230\179\149\232\142\183\229\143\150\229\136\176C_HouseZone\231\154\132\230\149\176\230\141\174")
  end
end

function s_CSM_RS_RealtyMainUI:GetMapName(MapID)
  local SubRegionData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, MapID) or {}
  return SubRegionData.NameID
end

function s_CSM_RS_RealtyMainUI:GetHouseZoneData(ZoneID)
  if ZoneID then
    return self.HouseZoneDataList[ZoneID]
  else
    return self.HouseZoneDataList
  end
end

function s_CSM_RS_RealtyMainUI:GetHouseZoneMapID2Data(MapID)
  if MapID then
    return self.HouseZoneMapID2DataList[MapID]
  else
    return self.HouseZoneMapID2DataList
  end
end

function s_CSM_RS_RealtyMainUI:IsZoneUnlocked(ZoneID)
  local ZoneData = self:GetHouseZoneData(ZoneID)
  if not ZoneData then
    return false
  end
  local MapID = ZoneData.MapID
  if not MapID then
    return false
  end
  return self.MapExplorationManger and self.MapExplorationManger:IsSubRegionUnLock(MapID) or false
end

function s_CSM_RS_RealtyMainUI:GetZoneTopPriorityHouseType(ZoneID)
  local ZoneData = self:GetHouseZoneData(ZoneID)
  if not ZoneData then
    return nil, nil, nil
  end
  return ZoneData.TopPriorityHouseType, ZoneData.TopPriorityHouseID, ZoneData.TopPriorityBlockID
end

function s_CSM_RS_RealtyMainUI:GetZonePriorityHouseIconInfo(ZoneID)
  local ZoneData = self:GetHouseZoneData(ZoneID)
  if not ZoneData then
    return nil, nil, nil, false
  end
  local HouseTypeEnum = _SP.DataManager.DataEnumTypeConfig.HouseType
  local PriorityList = {
    HouseTypeEnum.Interior,
    HouseTypeEnum.Intel,
    HouseTypeEnum.Landmark,
    HouseTypeEnum.Central,
    HouseTypeEnum.Surround
  }
  local BlockDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseBlock)
  if not BlockDataTable then
    _SP.Logger.LogCfgError("C_HouseBlock", nil, nil, "s_CSM_RS_RealtyMainUI:GetZonePriorityHouseIconInfo \230\151\160\230\179\149\232\142\183\229\143\150 C_HouseBlock \232\161\168")
    return nil, nil, nil, false
  end
  local FallbackHouseID, FallbackHouseType
  for _, HouseType in ipairs(PriorityList) do
    local BlockIDList = ZoneData.HouseType2BlockIDMap and ZoneData.HouseType2BlockIDMap[HouseType]
    if _SP.SPUtil.CountTableNum(BlockIDList) > 0 then
      for _, BlockID in ipairs(BlockIDList) do
        local BlockData = BlockDataTable[BlockID]
        local HouseGroup = BlockData and BlockData.HouseGroup or nil
        if _SP.SPUtil.CountTableNum(HouseGroup) > 0 then
          for _, HouseID in ipairs(HouseGroup) do
            if not FallbackHouseID then
              FallbackHouseID = HouseID
              FallbackHouseType = HouseType
            end
            if self.HouseModule:IsOwnedHouse(HouseID) then
              local IconPath = self:GetHouseIconPath(HouseID)
              if IconPath and "" ~= IconPath then
                return IconPath, HouseID, HouseType, true
              end
            end
          end
        end
      end
    end
  end
  if FallbackHouseID then
    return self:GetHouseIconPath(FallbackHouseID), FallbackHouseID, FallbackHouseType, false
  end
  return nil, nil, nil, false
end

function s_CSM_RS_RealtyMainUI:GetHouseZoneIDIndex(ZoneID)
  local ZoneIDIndex = 0
  for Index, ID in pairs(self.HouseZoneIDList) do
    if ZoneID == ID then
      ZoneIDIndex = Index
      break
    end
  end
  return ZoneIDIndex
end

function s_CSM_RS_RealtyMainUI:GetHouseZoneIDList()
  return self.HouseZoneIDList
end

function s_CSM_RS_RealtyMainUI:UpdateHouseUnlockState()
  if _SP.SPUtil.CountTableNum(self.HouseZoneDataList) > 0 then
    for _, data in pairs(self.HouseZoneDataList) do
      local bIsUnlocked = self.MapExplorationManger:IsSubRegionUnLock(data.MapID)
      data.bIsUnlocked = bIsUnlocked
    end
  end
end

function s_CSM_RS_RealtyMainUI:SetSelectedAreaIndex(Index)
  if nil == Index then
    _SP.Logger.LogWarn("s_CSM_RS_RealtyMainUI SetSelectedAreaIndex \229\133\165\229\143\130\228\184\186 nil \229\183\178\229\133\156\229\186\149\228\184\186 -1")
    Index = -1
  end
  self.SelectedAreaIndex = Index
end

function s_CSM_RS_RealtyMainUI:GetSelectedAreaIndex()
  return self.SelectedAreaIndex
end

function s_CSM_RS_RealtyMainUI:SetTargetMapID(MapID)
  self.TargetMapID = MapID
end

function s_CSM_RS_RealtyMainUI:GetTargetMapID()
  return self.TargetMapID
end

function s_CSM_RS_RealtyMainUI:SetCurrMapID(MapID)
  self.CurrMapID = MapID
end

function s_CSM_RS_RealtyMainUI:GetCurrMapID()
  return self.CurrMapID
end

function s_CSM_RS_RealtyMainUI:SetCurrZoneID(ZoneID)
  self.CurrZoneID = ZoneID
end

function s_CSM_RS_RealtyMainUI:GetCurrZoneID()
  return self.CurrZoneID
end

function s_CSM_RS_RealtyMainUI:SyncCurrentZoneState(ZoneID, AreaIndex, MapID, ActiveParams)
  local ZoneData = self:GetHouseZoneData(ZoneID)
  if not ZoneData then
    _SP.Logger.LogWarn("s_CSM_RS_RealtyMainUI SyncCurrentZoneState \230\156\170\230\137\190\229\136\176 ZoneID=%s \229\175\185\229\186\148\231\154\132\229\140\186\229\159\159\230\149\176\230\141\174", tostring(ZoneID))
    return false
  end
  local TargetAreaIndex = AreaIndex or self:GetAreaIndexByZoneID(ZoneID)
  local TargetMapID = MapID or ZoneData.MapID or self:GetMapIDByZoneID(ZoneID)
  if not TargetAreaIndex or not TargetMapID then
    _SP.Logger.LogWarn("s_CSM_RS_RealtyMainUI SyncCurrentZoneState \229\140\186\229\159\159\231\138\182\230\128\129\228\184\141\229\174\140\230\149\180 ZoneID=%s AreaIndex=%s MapID=%s", tostring(ZoneID), tostring(TargetAreaIndex), tostring(TargetMapID))
    return false
  end
  local ParamsBackup = _SP.SPUtil.clone(ActiveParams or self.SystemActiveParams) or {}
  ParamsBackup.TargetHouseID = nil
  ParamsBackup.TargetAreaIndex = TargetAreaIndex
  ParamsBackup.TargetMapID = TargetMapID
  ParamsBackup.TargetZoneID = ZoneID
  self.SelectedAreaIndex = TargetAreaIndex
  self.TargetMapID = TargetMapID
  self.CurrMapID = TargetMapID
  self.CurrZoneID = ZoneID
  self.SystemActiveParams = ParamsBackup
  return true
end

function s_CSM_RS_RealtyMainUI:SetSystemActiveParams(ActiveParams)
  if ActiveParams and ActiveParams.TargetZoneID then
    return self:SyncCurrentZoneState(ActiveParams.TargetZoneID, nil, nil, ActiveParams)
  end
  local ParamsBackup = _SP.SPUtil.clone(ActiveParams) or {}
  ParamsBackup.TargetHouseID = nil
  self.SystemActiveParams = ParamsBackup
end

function s_CSM_RS_RealtyMainUI:GetSystemActiveParams()
  return self.SystemActiveParams
end

function s_CSM_RS_RealtyMainUI:GetCurrentZoneIDByAreaIndex(AreaIndex, TargetMapID)
  AreaIndex = AreaIndex or self.SelectedAreaIndex
  local MapID = TargetMapID or self.TargetMapID
  if MapID then
    local HouseZoneMapID2DataList = self.HouseZoneMapID2DataList[MapID] or {}
    local HouseZoneData = HouseZoneMapID2DataList[AreaIndex] or {}
    return HouseZoneData.ID or 0
  end
  return 0
end

function s_CSM_RS_RealtyMainUI:GetAreaIndexByZoneID(ZoneID)
  local AreaIndex
  for MapID, HouseZoneMapID2DataList in pairs(self.HouseZoneMapID2DataList) do
    for Index, Data in pairs(HouseZoneMapID2DataList) do
      if Data.ID == ZoneID then
        AreaIndex = Index
        break
      end
    end
  end
  if nil == AreaIndex then
    _SP.Logger.LogWarn("s_CSM_RS_RealtyMainUI GetAreaIndexByZoneID \230\156\170\230\137\190\229\136\176 ZoneID=%s \229\175\185\229\186\148\231\154\132 AreaIndex", tostring(ZoneID))
  end
  return AreaIndex
end

function s_CSM_RS_RealtyMainUI:GetZoneIDAndAreaIndexBy2DPos(Zone2DPos, MapID)
  local ZoneID, AreaIndex
  local HouseZoneMapID2DataList = self.HouseZoneMapID2DataList[MapID] or {}
  for Index, Data in pairs(HouseZoneMapID2DataList) do
    if Data.Zone2DPos == Zone2DPos then
      ZoneID = Data.ID
      AreaIndex = Index
      break
    end
  end
  return ZoneID, AreaIndex
end

function s_CSM_RS_RealtyMainUI:GetMapIDByZoneID(ZoneID)
  local ZoneData = self.HouseZoneDataList[ZoneID]
  return ZoneData and ZoneData.MapID or nil
end

function s_CSM_RS_RealtyMainUI:GetZoneIDByMapID(MapID)
  local HouseZoneMapID2DataList = self:GetHouseZoneMapID2Data(MapID)
  if not HouseZoneMapID2DataList then
    return nil
  end
  for _, ZoneData in pairs(HouseZoneMapID2DataList) do
    if ZoneData and ZoneData.ID then
      return ZoneData.ID
    end
  end
  return nil
end

function s_CSM_RS_RealtyMainUI:GetLatestUnlockAreaID()
  for _, ID in ipairs(self.HouseZoneIDList) do
    local ZoneData = self.HouseZoneDataList[ID]
    if ZoneData and ZoneData.bIsUnlocked == true then
      return ID
    end
  end
  return nil
end

function s_CSM_RS_RealtyMainUI:GetSatisfiedTargetIDList()
  local TargetIDList = {}
  local CurrentTargetInfoConst = self.HouseModule:GetCurrentTargetInfoConst()
  for TargetID, TargetInfo in pairs(CurrentTargetInfoConst) do
    if TargetInfo.bIsTargetSatisfied then
      TargetIDList[#TargetIDList + 1] = TargetID
    end
  end
  return TargetIDList
end

function s_CSM_RS_RealtyMainUI:GetHouseIconPath(HouseID)
  return self.HouseModule:GetHouseIconPath(HouseID)
end

function s_CSM_RS_RealtyMainUI:GetDynamicHouseWidgetPanelInfo()
  local WidgetPanelInfo = {
    [_SP.DataManager.DataEnumTypeConfig.HouseType.Surround] = {
      WidgetName = "UMG_RealtySystem_NearbyEstate",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/MainInterface/UMG_RealtySystem_NearbyEstate.UMG_RealtySystem_NearbyEstate_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/c_UMG_RealtySystem_NearbyEstate"
    },
    [_SP.DataManager.DataEnumTypeConfig.HouseType.Central] = {
      WidgetName = "UMG_RealtySystem_PrimaryEstate",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/MainInterface/UMG_RealtySystem_PrimaryEstate.UMG_RealtySystem_PrimaryEstate_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/c_UMG_RealtySystem_PrimaryEstate"
    },
    [_SP.DataManager.DataEnumTypeConfig.HouseType.Landmark] = {
      WidgetName = "UMG_RealtySystem_Landmark",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/MainInterface/UMG_RealtySystem_Landmark.UMG_RealtySystem_Landmark_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/c_UMG_RealtySystem_Landmark"
    },
    [_SP.DataManager.DataEnumTypeConfig.HouseType.Intel] = {
      WidgetName = "UMG_RealtySystem_IntelEstate",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/MainInterface/UMG_RealtySystem_IntelEstate.UMG_RealtySystem_IntelEstate_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/c_UMG_RealtySystem_IntelEstate"
    },
    [_SP.DataManager.DataEnumTypeConfig.HouseType.Interior] = {
      WidgetName = "UMG_RealtySystem_InteriorEstate",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/MainInterface/UMG_RealtySystem_InteriorEstate.UMG_RealtySystem_InteriorEstate_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/c_UMG_RealtySystem_InteriorEstate"
    }
  }
  return WidgetPanelInfo
end

function s_CSM_RS_RealtyMainUI:GetTopPriorityHouseTypeByTypeMap(HouseType2BlockIDMap)
  local HouseTypeEnum = _SP.DataManager.DataEnumTypeConfig.HouseType
  local PriorityList = {
    HouseTypeEnum.Interior,
    HouseTypeEnum.Intel,
    HouseTypeEnum.Landmark,
    HouseTypeEnum.Central,
    HouseTypeEnum.Surround
  }
  for _, HouseType in ipairs(PriorityList) do
    local BlockIDList = HouseType2BlockIDMap and HouseType2BlockIDMap[HouseType]
    if _SP.SPUtil.CountTableNum(BlockIDList) > 0 then
      return HouseType, BlockIDList[1]
    end
  end
  return nil, nil
end

function s_CSM_RS_RealtyMainUI:_GetRepresentativeHouseIDByBlockID(BlockID)
  if not BlockID then
    return nil
  end
  local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, BlockID)
  local HouseGroup = BlockData and BlockData.HouseGroup or nil
  if _SP.SPUtil.CountTableNum(HouseGroup) <= 0 then
    return nil
  end
  return HouseGroup[1]
end

function s_CSM_RS_RealtyMainUI:GetHouseType2BlockIDMap(BlockList)
  local HouseType2BlockIDMap = {}
  for Index, BlockID in ipairs(BlockList) do
    local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, BlockID) or {}
    local HouseGroupLen = _SP.SPUtil.CountTableNum(BlockData.HouseGroup)
    if 1 == HouseGroupLen then
      local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, BlockData.HouseGroup[1])
      if HouseData then
        local HouseType = HouseData.HouseType
        if not HouseType2BlockIDMap[HouseType] then
          HouseType2BlockIDMap[HouseType] = {}
        end
        table.insert(HouseType2BlockIDMap[HouseType], BlockID)
      end
    elseif HouseGroupLen > 1 then
      if not HouseType2BlockIDMap[_SP.DataManager.DataEnumTypeConfig.HouseType.Surround] then
        HouseType2BlockIDMap[_SP.DataManager.DataEnumTypeConfig.HouseType.Surround] = {}
      end
      table.insert(HouseType2BlockIDMap[_SP.DataManager.DataEnumTypeConfig.HouseType.Surround], BlockID)
    end
  end
  return HouseType2BlockIDMap
end

function s_CSM_RS_RealtyMainUI:GetDynamicHouseIconActiveIndex(IconType, DispatchState, HouseState)
  local HouseIconActiveIndex, HouseState2ActiveIndex = 0, {}
  if IconType == _SP.DataManager.DataEnumTypeConfig.HouseType.Central then
    local CentralState = self.SubModuleConfig.BottomCentralState
    HouseState2ActiveIndex = {
      [UE.ESPHouseItemState.None] = CentralState.NotFound,
      [UE.ESPHouseItemState.Lock] = CentralState.NotFound,
      [UE.ESPHouseItemState.ToBePurchased] = CentralState.NotPurchased,
      [UE.ESPHouseItemState.Opening] = CentralState.NotAssigned
    }
    if DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching then
      HouseIconActiveIndex = CentralState.Assigned
    elseif DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
      HouseIconActiveIndex = CentralState.Assigned
    else
      HouseIconActiveIndex = HouseState2ActiveIndex[HouseState] or CentralState.NotFound
    end
  elseif IconType == _SP.DataManager.DataEnumTypeConfig.HouseType.Landmark then
    local LandmarkState = self.SubModuleConfig.BottomLandmarkState
    HouseState2ActiveIndex = {
      [UE.ESPHouseItemState.None] = LandmarkState.NotFound,
      [UE.ESPHouseItemState.Lock] = LandmarkState.NotFound,
      [UE.ESPHouseItemState.ToBePurchased] = LandmarkState.NotPurchased,
      [UE.ESPHouseItemState.Opening] = LandmarkState.NotDeployed
    }
    if DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching then
      HouseIconActiveIndex = LandmarkState.Deploying
    elseif DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
      HouseIconActiveIndex = LandmarkState.Deployed
    else
      HouseIconActiveIndex = HouseState2ActiveIndex[HouseState] or LandmarkState.NotFound
    end
  elseif IconType == _SP.DataManager.DataEnumTypeConfig.HouseType.Intel then
    local IntelState = self.SubModuleConfig.BottomIntelState
    HouseState2ActiveIndex = {
      [UE.ESPHouseItemState.None] = IntelState.NotPurchased,
      [UE.ESPHouseItemState.Lock] = IntelState.NotPurchased,
      [UE.ESPHouseItemState.ToBePurchased] = IntelState.NotPurchased,
      [UE.ESPHouseItemState.ToBeOpened] = IntelState.NotAssigned,
      [UE.ESPHouseItemState.Opening] = IntelState.NotAssigned
    }
    if DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching then
      HouseIconActiveIndex = IntelState.Assigned
    elseif DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
      HouseIconActiveIndex = IntelState.Assigned
    else
      HouseIconActiveIndex = HouseState2ActiveIndex[HouseState] or IntelState.NotPurchased
    end
  end
  return HouseIconActiveIndex
end

function s_CSM_RS_RealtyMainUI:GetIsNeedShowLevelUpRewardUI(OldGrade, CurrGrade)
  local OldGradeData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseGradeTable, OldGrade)
  local CurrGradeData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseGradeTable, CurrGrade)
  local LevelUpRewards = {}
  if OldGradeData and CurrGradeData then
    for Key, Value in pairs(CurrGradeData) do
      local OldValue = OldGradeData[Key]
      if OldValue then
        if OldValue ~= Value and "HouseExp" ~= Key and "ID" ~= Key then
          local Rewards = {
            Attr = Key,
            OldValue = OldValue,
            CurrValue = Value
          }
          table.insert(LevelUpRewards, Rewards)
        end
      else
        local Rewards = {Attr = Key, CurrValue = Value}
        table.insert(LevelUpRewards, Rewards)
      end
    end
  end
  return OldGrade ~= CurrGrade, LevelUpRewards
end

function s_CSM_RS_RealtyMainUI:GetDispatchLimit()
  local CurrentGrade = self.HouseModule:GetCurrentGrade()
  local DispatchLimit = 0
  local P_HouseGradeTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseGradeTable, CurrentGrade)
  if P_HouseGradeTableRow then
    if P_HouseGradeTableRow.DispatchLimit then
      DispatchLimit = P_HouseGradeTableRow.DispatchLimit
    else
      _SP.Logger.LogCfgError("P_HouseGradeTable", CurrentGrade, "DispatchLimit", "s_CSM_RS_RealtyMainUI:GetDispatchLimit: P_HouseGradeTableRow.DispatchLimit is nil! CurrentGrade:%s", CurrentGrade)
    end
  else
    _SP.Logger.LogCfgError("P_HouseGradeTable", CurrentGrade, nil, "s_CSM_RS_RealtyMainUI:GetDispatchLimit: P_HouseGradeTableRow.DispatchLimit is nil! CurrentGrade:%s", CurrentGrade)
  end
  return DispatchLimit
end

function s_CSM_RS_RealtyMainUI:BuildHouseMapID2SubRegionIDs()
  local HouseMapID2SubRegionIDs = {}
  local SubRegionPictureMap = {}
  local C_HouseMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseMap) or {}
  for _, HouseMapData in pairs(C_HouseMap) do
    local MapID = HouseMapData.MapID
    if MapID then
      if not HouseMapID2SubRegionIDs[MapID] then
        HouseMapID2SubRegionIDs[MapID] = {}
      end
      if not SubRegionPictureMap[MapID] then
        SubRegionPictureMap[MapID] = {}
      end
      local SubRegionID, SubRegionOrder = HouseMapData.SubRegionID, HouseMapData.SubRegionOrder
      if SubRegionID then
        if SubRegionOrder and not HouseMapID2SubRegionIDs[MapID][SubRegionOrder] then
          table.insert(HouseMapID2SubRegionIDs[MapID], SubRegionOrder, SubRegionID)
        else
          table.insert(HouseMapID2SubRegionIDs[MapID], SubRegionID)
        end
        SubRegionPictureMap[MapID][SubRegionID] = HouseMapData.SubRegionPicture
      end
    end
  end
  local MainRegionIDList = {}
  for MapID, SubRegions in pairs(HouseMapID2SubRegionIDs) do
    table.insert(MainRegionIDList, MapID)
  end
  table.sort(MainRegionIDList)
  self.HouseMapID2SubRegionIDs = HouseMapID2SubRegionIDs
  self.MainRegionIDList = MainRegionIDList
  self.SubRegionPictureMap = SubRegionPictureMap
end

function s_CSM_RS_RealtyMainUI:GetHouseMapID2SubRegionIDs()
  return self.HouseMapID2SubRegionIDs, self.MainRegionIDList
end

function s_CSM_RS_RealtyMainUI:_CalcNavScore(Source, Target, DirX, DirY, Weight)
  local DX = Target.X - Source.X
  local DY = Target.Y - Source.Y
  local ForwardDist = DX * DirX + DY * DirY
  if ForwardDist <= 0 then
    return math.huge
  end
  local SideDist = math.abs(DX * DirY - DY * DirX)
  return ForwardDist + SideDist * Weight
end

function s_CSM_RS_RealtyMainUI:_BuildNavMapForZone(Nodes, OffAxisPenalty)
  local NavMap = {}
  for i = 1, #Nodes do
    local Source = Nodes[i]
    NavMap[Source.ID] = {}
    local BestScores = {
      Up = math.huge,
      Down = math.huge,
      Left = math.huge,
      Right = math.huge
    }
    for j = 1, #Nodes do
      if i ~= j then
        local Target = Nodes[j]
        local RightScore = self:_CalcNavScore(Source, Target, 1, 0, OffAxisPenalty)
        if RightScore < BestScores.Right then
          BestScores.Right = RightScore
          NavMap[Source.ID].Right = Target.ID
        end
        local LeftScore = self:_CalcNavScore(Source, Target, -1, 0, OffAxisPenalty)
        if LeftScore < BestScores.Left then
          BestScores.Left = LeftScore
          NavMap[Source.ID].Left = Target.ID
        end
        local DownScore = self:_CalcNavScore(Source, Target, 0, 1, OffAxisPenalty)
        if DownScore < BestScores.Down then
          BestScores.Down = DownScore
          NavMap[Source.ID].Down = Target.ID
        end
        local UpScore = self:_CalcNavScore(Source, Target, 0, -1, OffAxisPenalty)
        if UpScore < BestScores.Up then
          BestScores.Up = UpScore
          NavMap[Source.ID].Up = Target.ID
        end
      end
    end
  end
  return NavMap
end

function s_CSM_RS_RealtyMainUI:GenHouseIconNavMap()
  local BlockDataList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseBlock) or {}
  local Zones, HouseIconNavMap = {}, {}
  for _, RowData in pairs(BlockDataList) do
    local ZoneID = RowData.ZoneID
    if not Zones[ZoneID] then
      Zones[ZoneID] = {}
    end
    local PosX, PosY = table.unpack(RowData.Block2DPos)
    table.insert(Zones[ZoneID], {
      ID = RowData.ID,
      X = PosX or 0,
      Y = PosY or 0
    })
  end
  for ZoneID, Nodes in pairs(Zones) do
    local ZoneNavMap = self:_BuildNavMapForZone(Nodes, 2)
    for NodeID, NavData in pairs(ZoneNavMap) do
      HouseIconNavMap[NodeID] = NavData
    end
  end
  _SP.Logger.LogFormat("s_CSM_RS_RealtyMainUI GenHouseIconNavMap HouseIconNavMap:%s", _SP.SPUtil.print_r_dump(HouseIconNavMap))
  self.HouseIconNavMap = HouseIconNavMap
end

function s_CSM_RS_RealtyMainUI:GetHouseIconNavMap()
  return self.HouseIconNavMap
end

function s_CSM_RS_RealtyMainUI:GenSwitchAreaHouseIconNavMap()
  local SwitchAreaHouseIconNavMap, Maps = {}, {}
  for MapID, ZoneDataList in pairs(self.HouseZoneMapID2DataList) do
    if not Maps[MapID] then
      Maps[MapID] = {}
    end
    for Index, ZoneData in pairs(ZoneDataList) do
      local PosX, PosY = table.unpack(ZoneData.ZoneNamePos)
      table.insert(Maps[MapID], Index, {
        ID = ZoneData.ID,
        X = PosX or 0,
        Y = PosY or 0
      })
    end
  end
  for MapID, Nodes in pairs(Maps) do
    local Map2ZoneNavMap = self:_BuildNavMapForZone(Nodes, 3)
    for ZoneID, NavData in pairs(Map2ZoneNavMap) do
      SwitchAreaHouseIconNavMap[ZoneID] = NavData
    end
  end
  self.SwitchAreaHouseIconNavMap = SwitchAreaHouseIconNavMap
end

function s_CSM_RS_RealtyMainUI:GetSwitchAreaHouseIconNavMap()
  return self.SwitchAreaHouseIconNavMap
end

function s_CSM_RS_RealtyMainUI:SetBlockControllerID(BlockID, ControllerID)
  self.BlockID2ControllerIDTable[BlockID] = ControllerID
  local CurrentZoneID = self:GetCurrentZoneIDByAreaIndex()
  _SP.Logger.LogFormat("s_CSM_RS_RealtyMainUI:SetBlockControllerID BlockID:%s, ControllerID:%s, CurrentZoneID:%s", BlockID, ControllerID, CurrentZoneID)
  local BlockList = self.HouseModule:GetCurrentZoneBlockListConst(CurrentZoneID) or {}
  if _SP.SPUtil.CountTableNum(self.BlockID2ControllerIDTable) == _SP.SPUtil.CountTableNum(BlockList) and self.OnHouseIconLoadedFinishDelegate then
    self.OnHouseIconLoadedFinishDelegate:Broadcast(CurrentZoneID)
  end
end

function s_CSM_RS_RealtyMainUI:ClearBlockControllerIDTable()
  self.BlockID2ControllerIDTable = {}
end

function s_CSM_RS_RealtyMainUI:GetBlockControllerIDTable()
  return self.BlockID2ControllerIDTable
end

function s_CSM_RS_RealtyMainUI:SetSwitchAreaHouseIconControllerID(ZoneID, ControllerID, MapID)
  if MapID then
    if not self.SwitchAreaHouseIconControllerIDMap[MapID] then
      self.SwitchAreaHouseIconControllerIDMap[MapID] = {}
    end
    table.insert(self.SwitchAreaHouseIconControllerIDMap[MapID], ControllerID)
    local ZoneDataList = self.HouseZoneMapID2DataList[MapID] or {}
    if _SP.SPUtil.CountTableNum(ZoneDataList) == _SP.SPUtil.CountTableNum(self.SwitchAreaHouseIconControllerIDMap[MapID]) and self.OnSwitchAreaHouseIconLoadedFinishDelegate then
      self.OnSwitchAreaHouseIconLoadedFinishDelegate:Broadcast(MapID)
    end
  end
end

function s_CSM_RS_RealtyMainUI:ClearSwitchAreaHouseIconControllerIDMap(MapID)
  if MapID then
    self.SwitchAreaHouseIconControllerIDMap[MapID] = nil
  else
    self.SwitchAreaHouseIconControllerIDMap = {}
  end
end

function s_CSM_RS_RealtyMainUI:GetSubRegionPicture(MainRegionID, SubRegionID)
  local MainRegionMap = self.SubRegionPictureMap[MainRegionID]
  if MainRegionMap then
    return MainRegionMap[SubRegionID]
  end
  return nil
end

return s_CSM_RS_RealtyMainUI
