local SM_BW_House = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_House.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/SMC_BW_House"):New()
SM_BW_House.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/SL_BW_House"):New()

function SM_BW_House:OnConstruct(MainModuleConfig)
  self.Delegate_HouseV2ChangeState = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_HouseV2BuyFailed = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_HouseV2LevelUp = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_HouseV2ClaimIncome = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_ClaimIncomeResponse = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_HouseV2LevelUpNTF = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_HouseV2CanBuyNTF = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_HouseV2NeedOpenNTF = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_HouseV2CoinChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_IntelIncomeChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.houseEvent = {}
  for eventName, v in pairs(self.SubModuleConfig.HouseEvent) do
    self.houseEvent[v] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  self:ProcessTableData()
end

function SM_BW_House:ProcessTableData()
  self.MapTable = {}
  self:InitZoneInfo()
  self.ZoneTable = {}
  self:InitBlockInfo()
  self._houseCurveMap = {}
  self:InitHouseCurveInfo()
  self.HouseToMapTable = {}
  self:InitHouseMapInfo()
  self.SortedMapIDList = {}
  self.MapID2SortedSubRegionIDList = {}
  self:InitMapOrderInfo()
end

function SM_BW_House:InitBlockInfo()
  local BlockData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseBlock)
  local ZoneTable = {}
  for BlockID, EachBlockInfo in pairs(BlockData) do
    local ZoneID = EachBlockInfo.ZoneID
    if not ZoneTable[ZoneID] then
      ZoneTable[ZoneID] = {}
    end
    table.insert(ZoneTable[ZoneID], BlockID)
  end
  self.ZoneTable = ZoneTable
end

function SM_BW_House:InitZoneInfo()
  local ZoneData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZone)
  local MapTable = {}
  for ZoneID, EachZoneInfo in pairs(ZoneData) do
    local MapID = EachZoneInfo.MapID
    if not MapTable[MapID] then
      MapTable[MapID] = {}
    end
    table.insert(MapTable[MapID], ZoneID)
  end
  self.MapTable = MapTable
end

function SM_BW_House:InitHouseMapInfo()
  local BlockData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseBlock)
  local ZoneData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZone)
  if not BlockData or not ZoneData then
    return
  end
  for _, BlockInfo in pairs(BlockData) do
    local ZoneRow = ZoneData[BlockInfo.ZoneID]
    local MapID = ZoneRow and ZoneRow.MapID
    if MapID and BlockInfo.HouseGroup then
      for _, HouseID in ipairs(BlockInfo.HouseGroup) do
        self.HouseToMapTable[HouseID] = MapID
      end
    end
  end
end

function SM_BW_House:InitMapOrderInfo()
  local C_HouseMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseMap)
  if not C_HouseMap then
    _SP.Logger.LogCfgError("C_HouseMap", nil, nil, "[SM_BW_House:InitMapOrderInfo] C_HouseMap table not found")
    return
  end
  local TempMap2OrderRows = {}
  for _, Row in pairs(C_HouseMap) do
    local MapID = Row.MapID
    local SubRegionID = Row.SubRegionID
    local SubRegionOrder = Row.SubRegionOrder
    if MapID and SubRegionID and SubRegionOrder then
      if not TempMap2OrderRows[MapID] then
        TempMap2OrderRows[MapID] = {}
      end
      local List = TempMap2OrderRows[MapID]
      List[#List + 1] = {Order = SubRegionOrder, SubRegionID = SubRegionID}
    end
  end
  local SortedMapIDList = {}
  for MapID in pairs(TempMap2OrderRows) do
    SortedMapIDList[#SortedMapIDList + 1] = MapID
  end
  table.sort(SortedMapIDList)
  local MapID2SortedSubRegionIDList = {}
  for _, MapID in ipairs(SortedMapIDList) do
    local Rows = TempMap2OrderRows[MapID]
    table.sort(Rows, function(a, b)
      return a.Order < b.Order
    end)
    local SubRegionIDList = {}
    for _, Row in ipairs(Rows) do
      SubRegionIDList[#SubRegionIDList + 1] = Row.SubRegionID
    end
    MapID2SortedSubRegionIDList[MapID] = SubRegionIDList
  end
  self.SortedMapIDList = SortedMapIDList
  self.MapID2SortedSubRegionIDList = MapID2SortedSubRegionIDList
end

function SM_BW_House:InitHouseCurveInfo()
  local HouseCurveData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseCurve)
  if not HouseCurveData then
    return
  end
  local CurveMap = {}
  for _, RowData in pairs(HouseCurveData) do
    local StartKey = RowData.IsStartHouse and RowData.StartID or -RowData.StartID
    local EndKey = RowData.IsEndHouse and RowData.EndID or -RowData.EndID
    if not CurveMap[StartKey] then
      CurveMap[StartKey] = {}
    end
    CurveMap[StartKey][EndKey] = RowData.CurveID
  end
  self._houseCurveMap = CurveMap
end

function SM_BW_House:OnInitialize(MainModuleConfig)
  self.AdvSys = self:GetSubModuleSystem("HouseV2")
  self.HouseGradeSys = self:GetSubModuleSystem("HouseGrade")
  self.HouseTargetSys = self:GetSubModuleSystem("HouseTarget")
  self.HousePropertySys = self:GetSubModuleSystem("HouseProperty")
  self.HouseDispatchSys = self:GetSubModuleSystem("HouseDispatch")
  self.Systems = {
    self.AdvSys,
    self.HouseGradeSys,
    self.HousePropertySys,
    self.HouseDispatchSys,
    self.HouseTargetSys
  }
  self.HouseSystemInfoSys = self:GetSubModuleSystem("HouseSystemInfo")
  self.HouseShopSys = self:GetSubModuleSystem("HouseShop")
  self.HouseCameraSys = self:GetSubModuleSystem("HouseCamera")
  self.HousePlayerGroundStreamingSys = self:GetSubModuleSystem("HousePlayerGroundStreaming")
end

function SM_BW_House:GetFurnitureCountByItemID(ItemID)
  local InventorySystem = self:GetSubModuleSystem("FurnitureInventory")
  return nil ~= InventorySystem and InventorySystem:GetFurnitureCountByItemID(ItemID) or 0
end

function SM_BW_House:Req_FurnitureGetInventory()
  local InventorySystem = self:GetSubModuleSystem("FurnitureInventory")
  return nil ~= InventorySystem and InventorySystem:Req_FurnitureGetInventory() or false
end

function SM_BW_House:GetFurnitureInventorySnapshot()
  local InventorySystem = self:GetSubModuleSystem("FurnitureInventory")
  return nil ~= InventorySystem and InventorySystem:GetFurnitureInventorySnapshot() or nil
end

function SM_BW_House:RegisterFurnitureInventoryChangedDelegate(LuaObject, Callback, ...)
  local InventorySystem = self:GetSubModuleSystem("FurnitureInventory")
  if nil ~= InventorySystem then
    return InventorySystem:RegisterFurnitureInventoryChangedDelegate(LuaObject, Callback, ...)
  end
end

function SM_BW_House:UnRegisterFurnitureInventoryChangedDelegate(BindID)
  local InventorySystem = self:GetSubModuleSystem("FurnitureInventory")
  if nil ~= InventorySystem then
    InventorySystem:UnRegisterFurnitureInventoryChangedDelegate(BindID)
  end
end

function SM_BW_House:OnUnInitialize()
  self.AdvSys = nil
  self.HouseGradeSys = nil
  self.HouseTargetSys = nil
  self.HousePropertySys = nil
  self.HouseDispatchSys = nil
  self.Systems = nil
  self.HouseSystemInfoSys = nil
  self.HouseShopSys = nil
  self.HouseCameraSys = nil
  self.HousePlayerGroundStreamingSys = nil
  for _, v in pairs(self.houseEvent) do
    v:RemoveAll()
  end
  self.houseEvent = {}
  if self.Delegate_HouseV2CanBuyNTF then
    self.Delegate_HouseV2CanBuyNTF:RemoveAll()
    self.Delegate_HouseV2CanBuyNTF = nil
  end
  if self.Delegate_HouseV2NeedOpenNTF then
    self.Delegate_HouseV2NeedOpenNTF:RemoveAll()
    self.Delegate_HouseV2NeedOpenNTF = nil
  end
  if self.Delegate_HouseV2LevelUpNTF then
    self.Delegate_HouseV2LevelUpNTF:RemoveAll()
    self.Delegate_HouseV2LevelUpNTF = nil
  end
  if self.Delegate_HouseV2ChangeState then
    self.Delegate_HouseV2ChangeState:RemoveAll()
    self.Delegate_HouseV2ChangeState = nil
  end
  if self.Delegate_HouseV2BuyFailed then
    self.Delegate_HouseV2BuyFailed:RemoveAll()
    self.Delegate_HouseV2BuyFailed = nil
  end
  if self.Delegate_HouseV2LevelUp then
    self.Delegate_HouseV2LevelUp:RemoveAll()
    self.Delegate_HouseV2LevelUp = nil
  end
  if self.Delegate_HouseV2ClaimIncome then
    self.Delegate_HouseV2ClaimIncome:RemoveAll()
    self.Delegate_HouseV2ClaimIncome = nil
  end
  if self.Delegate_ClaimIncomeResponse then
    self.Delegate_ClaimIncomeResponse:RemoveAll()
    self.Delegate_ClaimIncomeResponse = nil
  end
  if self.Delegate_HouseV2CoinChanged then
    self.Delegate_HouseV2CoinChanged:RemoveAll()
    self.Delegate_HouseV2CoinChanged = nil
  end
  if self.Delegate_IntelIncomeChanged then
    self.Delegate_IntelIncomeChanged:RemoveAll()
    self.Delegate_IntelIncomeChanged = nil
  end
  self.MapTable = nil
  self.ZoneTable = nil
  self.HouseToMapTable = nil
end

function SM_BW_House:NeedAutoTickSystem()
  return true
end

function SM_BW_House:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogWarn("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    local TID = self.SubModuleConfig.ServerErrorTextTable[error_code]
    local ErrorMessage
    if TID then
      ErrorMessage = _SP.MultiLanguageManager:GetLanguageTransData(TID)
    else
      ErrorMessage = _SP.NetWork:GetErrorMessage(error_code)
    end
    PopupModule:ShowToastWidget(ErrorMessage)
  end
end

function SM_BW_House:GetHouseV2Data(houseID)
  if not self.AdvSys then
    return nil
  end
  local housedata = self.AdvSys:GetHouseData(houseID)
  if not housedata then
    return nil
  end
  return housedata
end

function SM_BW_House:GetHouseV2State(houseID)
  if not self.AdvSys then
    return UE.ESPHouseItemState.None
  end
  return self.AdvSys:GetHouseState(houseID)
end

function SM_BW_House:ForceSetHouseState(houseID, state)
  if not self.AdvSys then
    return
  end
  self.AdvSys:ForceSetHouseState(houseID, state)
end

function SM_BW_House:GetHouseV2Money()
  if not self.AdvSys then
    return 0
  end
  return self.AdvSys.HouseSumMoney
end

function SM_BW_House:CheckHouseV2Event(ByGM)
  if not self.AdvSys then
    return
  end
  self.AdvSys:CheckNeedOpenHouse()
  self.AdvSys:RefreshHousePriceEvent(ByGM)
end

function SM_BW_House:GetHouseV2Event(type)
  return self.houseEvent[type] or nil
end

function SM_BW_House:BroadcastHouseV2Event(type, ...)
  local event = self.houseEvent[type]
  if event then
    event:Broadcast(...)
  end
end

function SM_BW_House:GetHouseV2NearbyList()
  if not self.AdvSys then
    return
  end
  return _SP.SPUtil.MakeDeepConst(self.AdvSys:GetNearbyHouseList())
end

function SM_BW_House:Req_HouseV2Buy(houseID)
  if type(houseID) ~= "number" or houseID <= 0 or 0 ~= houseID % 1 or houseID ~= houseID or houseID == math.huge or houseID == -math.huge then
    _SP.Logger.LogWarn("SM_BW_House:Req_HouseV2Buy invalid HouseID=%s", tostring(houseID))
    return false
  end
  if not self.AdvSys then
    return false
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  local RealtySystem = self:GetOtherSubModule("RealtySystem")
  local HouseData = self.AdvSys:GetHouseData(houseID)
  local houseType = HouseData and HouseData.HouseType or 0
  local TrackResultType = RealtySystem and RealtySystem.SubModuleConfig.TrackResultType
  if not self.AdvSys:CheckBuyHouseMoney(houseID) then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.HouseBuyCurrencyNotEnough)
    end
    if RealtySystem and TrackResultType then
      RealtySystem:TrackDataReport_House_Transaction(houseID, houseType, TrackResultType.CurrencyNotEnough)
    end
    return false
  end
  if not self.AdvSys:CheckBuyHouseAttribute(houseID) then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.HouseBuyAttributeNotEnough)
    end
    if RealtySystem and TrackResultType then
      RealtySystem:TrackDataReport_House_Transaction(houseID, houseType, TrackResultType.AttrNotEnough)
    end
    return false
  end
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.RealtySystem) then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.HouseSystemLocked)
    end
    if RealtySystem and TrackResultType then
      RealtySystem:TrackDataReport_House_Transaction(houseID, houseType, TrackResultType.SystemLocked)
    end
    return false
  end
  self.PendingBuyHouseID = houseID
  self.AdvSys:Req_ChangeHouseState(houseID, UE.ESPHouseItemState.ToBeOpened)
  return true
end

function SM_BW_House:Req_HouseV2Opening(houseID)
  if not self.AdvSys then
    return
  end
  self.AdvSys:Req_ChangeHouseState(houseID, UE.ESPHouseItemState.Opening)
end

function SM_BW_House:Rep_HouseV2LevelUp(houseID)
  if not self.AdvSys then
    return false
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  local RealtySystem = self:GetOtherSubModule("RealtySystem")
  local HouseData = self.AdvSys:GetHouseData(houseID)
  local SubModuleConfig = RealtySystem and RealtySystem.SubModuleConfig
  local TrackResultType = SubModuleConfig and SubModuleConfig.TrackResultType
  if not HouseData then
    return false
  end
  if not HouseData:IsOpening() then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.HouseNotOpen)
    end
    return false
  end
  if HouseData:IsAtMaxLevel() then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.HouseLevelMax)
    end
    if RealtySystem and TrackResultType then
      RealtySystem:TrackDataReport_House_LevelUp(houseID, HouseData.HouseType, TrackResultType.IsMaxLevel)
    end
    return false
  end
  if not self:IsSatisfyHouseUpgradeRequiredGrade(houseID) then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.GradeNotEnough)
    end
    if RealtySystem and TrackResultType then
      RealtySystem:TrackDataReport_House_LevelUp(houseID, HouseData.HouseType, TrackResultType.ServerError)
    end
    return false
  end
  if not self:IsSatisfyHouseUpgradeAttribute(houseID) then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.HouseBuyAttributeNotEnough)
    end
    if RealtySystem and TrackResultType then
      RealtySystem:TrackDataReport_House_LevelUp(houseID, HouseData.HouseType, TrackResultType.AttrNotEnough)
    end
    return false
  end
  if not HouseData:CheckLevelUpCost(self.AdvSys.HouseSumMoney) then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.HouseLevelUpMoneyNotEnough)
    end
    if RealtySystem and TrackResultType then
      RealtySystem:TrackDataReport_House_LevelUp(houseID, HouseData.HouseType, TrackResultType.CurrencyNotEnough)
    end
    return false
  end
  self.PendingUpgradeHouseID = houseID
  self.AdvSys:Req_HouseLevelUp(houseID)
  return true
end

function SM_BW_House:RegisterHouseV2LevelUpDelegate(luaObject, callback)
  return self.Delegate_HouseV2LevelUp:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterHouseV2LevelUpDelegate(bindID)
  if self.Delegate_HouseV2LevelUp then
    self.Delegate_HouseV2LevelUp:UnRegister(bindID)
  end
end

function SM_BW_House:RegisterHouseV2ChangeStateDelegate(luaObject, callback)
  return self.Delegate_HouseV2ChangeState:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterHouseV2ChangeStateDelegate(bindID)
  if self.Delegate_HouseV2ChangeState then
    self.Delegate_HouseV2ChangeState:UnRegister(bindID)
  end
end

function SM_BW_House:RegisterHouseV2BuyFailedDelegate(luaObject, callback)
  return self.Delegate_HouseV2BuyFailed:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterHouseV2BuyFailedDelegate(bindID)
  if self.Delegate_HouseV2BuyFailed then
    self.Delegate_HouseV2BuyFailed:UnRegister(bindID)
  end
end

function SM_BW_House:RegisterHouseV2CoinChangedDelegate(luaObject, callback)
  return self.Delegate_HouseV2CoinChanged:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterHouseV2CoinChangedDelegate(bindID)
  if self.Delegate_HouseV2CoinChanged then
    self.Delegate_HouseV2CoinChanged:UnRegister(bindID)
  end
end

function SM_BW_House:RegisterHouseV2EventNTF(type, luaObject, callback)
  local event = self.houseEvent[type]
  if not event then
    return 0
  end
  return event:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterHouseV2EventNTF(type, bindID)
  local event = self.houseEvent[type]
  if not event then
    return 0
  end
  event:UnRegister(bindID)
end

function SM_BW_House:IsSatisfyHouseBuyPrice(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    _SP.Logger.Log("[SM_BW_House:IsSatisfyHouseBuyProperty] HouseData is nil for HouseID: %d", HouseID)
    return true
  end
  return self.AdvSys:CheckBuyHouseMoney(HouseID)
end

function SM_BW_House:GetHousePriceMoneyType(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if HouseData and HouseData.PriceMoneyType then
    return HouseData.PriceMoneyType
  end
  local HouseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  return self.SubModuleConfig.GetHousePriceMoneyType(HouseTableRow and HouseTableRow.PriceMoneyType)
end

function SM_BW_House:GetHousePriceMoneyAmount(HouseID)
  return _SP.NetWork:GetMoneyAmount(self:GetHousePriceMoneyType(HouseID)) or 0
end

function SM_BW_House:GetHouseUpgradeMoneyType(HouseID)
  return self.SubModuleConfig.HouseUpgradeMoneyType
end

function SM_BW_House:GetHousePriceRichImgID(HouseID)
  return self.SubModuleConfig.GetHousePriceRichImgID(self:GetHousePriceMoneyType(HouseID))
end

function SM_BW_House:GetCurrencyBarItemList()
  return self.SubModuleConfig.CurrencyBarItemList
end

function SM_BW_House:CheckCanBuyHouse(HouseID)
  local bMoneyOk = self:IsSatisfyHouseBuyPrice(HouseID)
  local bConditionOK = self:IsSatisfyHouseBuyUnlockCondition(HouseID)
  if bMoneyOk and bConditionOK then
    return 0
  elseif not bMoneyOk and bConditionOK then
    return 1
  elseif bMoneyOk and not bConditionOK then
    return 2
  else
    return 3
  end
end

function SM_BW_House:IsSatisfyHouseUpgradePrice(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    _SP.Logger.Log("[SM_BW_House:IsSatisfyHouseUpgradePrice] HouseData is nil for HouseID: %d", HouseID)
    return true
  end
  return HouseData:CheckLevelUpCost(self.AdvSys.HouseSumMoney)
end

function SM_BW_House:IsSatisfyHouseUpgradeRequiredGrade(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    _SP.Logger.Log("[SM_BW_House:IsSatisfyHouseUpgradeRequiredGrade] HouseData is nil for HouseID: %d", HouseID)
    return true
  end
  return self:GetCurrentGrade() >= (HouseData.LevelUpRequiredGrade or 0)
end

function SM_BW_House:GetUpgradeRequiredAttribute(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    return nil
  end
  local levelTblInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseLevelTable)
  if not levelTblInfo then
    return nil
  end
  local nextLevel = (HouseData.Level or 0) + 1
  for _, levelInfo in pairs(levelTblInfo) do
    if levelInfo.GroupID == HouseData.LevelGroup and levelInfo.Level == nextLevel then
      local NeedAttribute = levelInfo.NeedAttribute
      if not NeedAttribute or next(NeedAttribute) == nil then
        return nil
      end
      return NeedAttribute
    end
  end
  return nil
end

function SM_BW_House:IsSatisfyHouseUpgradeAttribute(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    _SP.Logger.Log("[SM_BW_House:IsSatisfyHouseUpgradeAttribute] HouseData is nil for HouseID: %d", HouseID)
    return true
  end
  local NeedAttribute = self:GetUpgradeRequiredAttribute(HouseID)
  if not NeedAttribute then
    return true
  end
  for PropertyID, NeedNum in pairs(NeedAttribute) do
    local CurValue = self:GetPropertyValue(PropertyID)
    if NeedNum > CurValue then
      return false
    end
  end
  return true
end

function SM_BW_House:CanHouseLevelUp(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    return false
  end
  if not HouseData:IsPrimaryHouse() then
    return false
  end
  if not HouseData:IsOpening() then
    return false
  end
  if HouseData:IsAtMaxLevel() then
    return false
  end
  if not self:IsSatisfyHouseUpgradePrice(HouseID) then
    return false
  end
  if not self:IsSatisfyHouseUpgradeRequiredGrade(HouseID) then
    return false
  end
  if not self:IsSatisfyHouseUpgradeAttribute(HouseID) then
    return false
  end
  return true
end

function SM_BW_House:IsOwnedHouse(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    _SP.Logger.Log("[SM_BW_House:IsOwnedHouse] HouseData is nil for HouseID: %d", HouseID)
    return false
  end
  return HouseData.State > UE.ESPHouseItemState.ToBePurchased
end

function SM_BW_House:IsUnlockHouse(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    _SP.Logger.Log("[SM_BW_House:IsUnlockHouse] HouseData is nil for HouseID: %d", HouseID)
    return false
  end
  return HouseData.State >= UE.ESPHouseItemState.ToBePurchased
end

function SM_BW_House:GetHouseLevel(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  return HouseData and HouseData.Level or 0
end

function SM_BW_House:GetSingleIncomePerSecond(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    _SP.Logger.Log("[SM_BW_House:GetSingleIncomePerSecond] HouseData is nil for HouseID: %d", HouseID)
    return 0
  end
  return HouseData.IncomePerSecond
end

function SM_BW_House:GetSingleIncomePerMinute(HouseID)
  local HouseData = self:GetHouseV2Data(HouseID)
  if not HouseData then
    _SP.Logger.Log("[SM_BW_House:GetSingleIncomePerMinute] HouseData is nil for HouseID: %d", HouseID)
    return 0
  end
  return HouseData.IncomePerMinute
end

function SM_BW_House:Req_HouseUnlock(HouseID)
  self.HouseSystemInfoSys:Req_HouseUnlock(HouseID)
end

function SM_BW_House:RegisterClaimDispatchRewardDelegate(luaObject, callback)
  return self.HouseSystemInfoSys:RegisterClaimDispatchRewardDelegate(luaObject, callback)
end

function SM_BW_House:UnRegisterClaimDispatchRewardDelegate(bindID)
  self.HouseSystemInfoSys:UnRegisterClaimDispatchRewardDelegate(bindID)
end

function SM_BW_House:RegisterBatchClaimDispatchRewardDelegate(luaObject, callback)
  return self.HouseSystemInfoSys:RegisterBatchClaimDispatchRewardDelegate(luaObject, callback)
end

function SM_BW_House:UnRegisterBatchClaimDispatchRewardDelegate(bindID)
  self.HouseSystemInfoSys:UnRegisterBatchClaimDispatchRewardDelegate(bindID)
end

function SM_BW_House:GetLatestServerHouseSysInfoSnapshot()
  if not self.HouseSystemInfoSys then
    return nil
  end
  return self.HouseSystemInfoSys:GetLatestServerHouseSysInfoSnapshot()
end

function SM_BW_House:GetLatestServerHouseInfoSnapshot(HouseID)
  if not self.HouseSystemInfoSys then
    return nil
  end
  return self.HouseSystemInfoSys:GetLatestServerHouseInfoSnapshot(HouseID)
end

function SM_BW_House:RegisterExpChangeDelegate(luaObject, callback, ...)
  return self.HouseGradeSys.ExpChangeDelegate:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterExpChangeDelegate(HandleID)
  self.HouseGradeSys.ExpChangeDelegate:UnRegister(HandleID)
end

function SM_BW_House:RegisterGradeUpDelegate(luaObject, callback, ...)
  return self.HouseGradeSys.GradeUpDelegate:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterGradeUpDelegate(HandleID)
  self.HouseGradeSys.GradeUpDelegate:UnRegister(HandleID)
end

function SM_BW_House:GetCurrentGrade()
  return self.HouseGradeSys.CurrentGrade
end

function SM_BW_House:GetCurrentExp()
  return self.HouseGradeSys.CurrentExp
end

function SM_BW_House:GetCurrentMaxExp()
  return self.HouseGradeSys:GetCurrentMaxExp()
end

function SM_BW_House:Req_GradeUp()
  local PopupModule = self:GetOtherSubModule("Popup")
  local MaxExp = self.HouseGradeSys:GetCurrentMaxExp()
  if 0 == MaxExp then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.GradeMaxLevel)
    end
    return false
  end
  if MaxExp > self:GetCurrentExp() then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.GradeExpNotEnough)
    end
    return false
  end
  self.HouseGradeSys:Req_GradeUp()
  return true
end

function SM_BW_House:GetCurrentTargetInfoConst()
  if not self.HouseTargetSys then
    return {}
  end
  return self.HouseTargetSys:GetCurrentTargetInfoConst()
end

function SM_BW_House:GetTargetDescription(TargetID)
  if not self.HouseTargetSys then
    return ""
  end
  return self.HouseTargetSys:GetDescription(TargetID)
end

function SM_BW_House:GetTargetProgressInfo(TargetID)
  if not self.HouseTargetSys then
    return false, 0, 0
  end
  return self.HouseTargetSys:GetTargetProgressInfo(TargetID)
end

function SM_BW_House:GetTargetValue(TargetID)
  if not self.HouseTargetSys then
    return 0
  end
  return self.HouseTargetSys:GetTargetValue(TargetID)
end

function SM_BW_House:RegisterTargetValueChangeDelegate(lua_object, callback, ...)
  return self.HouseTargetSys.TargetValueChangeDelegate:Register(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterTargetValueChangeDelegate(HandleID)
  self.HouseTargetSys.TargetValueChangeDelegate:UnRegister(HandleID)
end

function SM_BW_House:RegisterTargetSatisfactionChangeDelegate(lua_object, callback, ...)
  return self.HouseTargetSys.TargetSatisfactionChangeDelegate:Register(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterTargetSatisfactionChangeDelegate(HandleID)
  self.HouseTargetSys.TargetSatisfactionChangeDelegate:UnRegister(HandleID)
end

function SM_BW_House:RegisterTargetGroupChangeDelegate(lua_object, callback, ...)
  return self.HouseTargetSys.TargetGroupChangeDelegate:Register(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterTargetGroupChangeDelegate(HandleID)
  self.HouseTargetSys.TargetGroupChangeDelegate:UnRegister(HandleID)
end

function SM_BW_House:RegisterTargetRewardResponseDelegate(lua_object, callback, ...)
  return self.HouseTargetSys.TargetGroupRewardResponseDelegate:Register(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterTargetRewardResponseDelegate(HandleID)
  self.HouseTargetSys.TargetGroupRewardResponseDelegate:UnRegister(HandleID)
end

function SM_BW_House:ShouldShowTargetArrow(TargetID)
  if not self.HouseTargetSys then
    _SP.Logger.LogWarn("SM_BW_House:ShouldShowTargetArrow HouseTargetSys \230\156\170\229\176\177\231\187\170\239\188\140TargetID:" .. tostring(TargetID))
    return false
  end
  return self.HouseTargetSys:ShouldShowArrow(TargetID)
end

function SM_BW_House:OnTargetClicked(TargetID)
  if not self.HouseTargetSys then
    _SP.Logger.LogWarn("SM_BW_House:OnTargetClicked HouseTargetSys \230\156\170\229\176\177\231\187\170\239\188\140TargetID:" .. tostring(TargetID))
    return
  end
  self.HouseTargetSys:OnTargetClicked(TargetID)
end

function SM_BW_House:BroadcastTargetJumpRegion(ZoneID)
  if not self.HouseTargetSys then
    return
  end
  self.HouseTargetSys:BroadcastJumpRegion(ZoneID)
end

function SM_BW_House:BroadcastTargetJumpHouse(HouseID)
  if not self.HouseTargetSys then
    return
  end
  self.HouseTargetSys:BroadcastJumpHouse(HouseID)
end

function SM_BW_House:RegisterTargetJumpRegionDelegate(lua_object, callback, ...)
  if not self.HouseTargetSys then
    _SP.Logger.LogWarn("SM_BW_House:RegisterTargetJumpRegionDelegate HouseTargetSys \230\156\170\229\176\177\231\187\170")
    return nil
  end
  return self.HouseTargetSys:RegisterTargetJumpRegionDelegate(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterTargetJumpRegionDelegate(HandleID)
  if self.HouseTargetSys then
    self.HouseTargetSys:UnRegisterTargetJumpRegionDelegate(HandleID)
  end
end

function SM_BW_House:RegisterTargetJumpHouseDelegate(lua_object, callback, ...)
  if not self.HouseTargetSys then
    _SP.Logger.LogWarn("SM_BW_House:RegisterTargetJumpHouseDelegate HouseTargetSys \230\156\170\229\176\177\231\187\170")
    return nil
  end
  return self.HouseTargetSys:RegisterTargetJumpHouseDelegate(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterTargetJumpHouseDelegate(HandleID)
  if self.HouseTargetSys then
    self.HouseTargetSys:UnRegisterTargetJumpHouseDelegate(HandleID)
  end
end

function SM_BW_House:Req_FinishTargetGroup()
  if not self.HouseTargetSys:IsCurrentTargetGroupAllSatisfied() then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.TargetGroupNotFinished)
    end
    return false
  end
  self.HouseTargetSys:Req_FinishTargetGroup()
  return true
end

function SM_BW_House:IsTargetSatisfied(TargetID)
  return self.HouseTargetSys:IsSatisfied(TargetID)
end

function SM_BW_House:ShowTargetReward(TargetInfo)
  self.HouseTargetSys.TargetGroupRewardResponseDelegate:Broadcast(TargetInfo)
end

function SM_BW_House:RegisterHousePropertyChangeDelegate(lua_object, callback, ...)
  return self.HousePropertySys.PropertyChangeDelegate:Register(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterHousePropertyChangeDelegate(HandleID)
  self.HousePropertySys.PropertyChangeDelegate:UnRegister(HandleID)
end

function SM_BW_House:GetPropertyValue(PropertyType)
  return self.HousePropertySys:GetPropertyValue(PropertyType)
end

function SM_BW_House:GetPropertyIcon(PropertyType)
  local PropertyData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HousePropertyIconTable)
  local PropertyInfo = PropertyData[PropertyType]
  return PropertyInfo and PropertyInfo.IconPath or ""
end

function SM_BW_House:GetHousePreviewAttribute(HouseID)
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  if not HouseData or not HouseData.Attribute then
    return {}
  end
  local Result = {}
  for AttrType, AttrValue in pairs(HouseData.Attribute) do
    if tonumber(AttrValue) and tonumber(AttrValue) > 0 then
      table.insert(Result, {
        AttrType,
        tonumber(AttrValue)
      })
    end
  end
  return Result
end

function SM_BW_House:IsSatisfyHouseBuyProperty(HouseID)
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  if not HouseData then
    _SP.Logger.LogCfgError("P_HouseTable", HouseID, nil, "[SM_BW_House:IsSatisfyHouseBuyProperty] HouseData is nil for HouseID: %s", tostring(HouseID))
    return true
  end
  local RequireProperty = HouseData.AttrRequired
  if not RequireProperty or next(RequireProperty) == nil then
    return true
  end
  for PropertyID, NeedNum in pairs(RequireProperty) do
    local CurValue = self:GetPropertyValue(PropertyID)
    if NeedNum > CurValue then
      return false
    end
  end
  return true
end

function SM_BW_House:IsSatisfyHouseBuyUnlockCondition(HouseID)
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  if not HouseData then
    _SP.Logger.LogWarn("SM_BW_House:IsSatisfyHouseBuyUnlockCondition HoueData is nil HouseID:%s", HouseID)
    return true
  end
  local UnlockCondition = HouseData.UnlockCondition
  if not UnlockCondition then
    return true
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule then
    return GlobalEventModule:IsUnlockConditionReached(UnlockCondition)
  end
  return true
end

function SM_BW_House:GatAllDispatchInfoConst()
  return self.HouseDispatchSys:GatAllDispatchInfoConst()
end

function SM_BW_House:RegisterDispatchFinishedDelegate(lua_object, callback, ...)
  return self.HouseDispatchSys.DispatchFinishedDelegate:Register(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterDispatchFinishedDelegate(HandleID)
  self.HouseDispatchSys.DispatchFinishedDelegate:UnRegister(HandleID)
end

function SM_BW_House:StartDispatch(HouseID, CharacterUIDList)
  self.HouseDispatchSys:StartDispatch(HouseID, CharacterUIDList)
end

function SM_BW_House:CancelDispatch(HouseID)
  self.HouseDispatchSys:CancelDispatch(HouseID)
end

function SM_BW_House:GetDispatchReward(HouseID)
  return self.HouseDispatchSys:GetReward(HouseID)
end

function SM_BW_House:IsDispatchHouse(HouseID)
  return self.HouseDispatchSys:IsDispatchHouse(HouseID)
end

function SM_BW_House:IsDispatchingHouse(HouseID)
  return self.HouseDispatchSys:IsDispatchingHouse(HouseID)
end

function SM_BW_House:IsDispatchFinished(HouseID)
  return self.HouseDispatchSys:IsDispatchFinished(HouseID)
end

function SM_BW_House:GetDispatchInfoConst(HouseID)
  return self.HouseDispatchSys:GetDispatchInfoConst(HouseID)
end

function SM_BW_House:GetHouseDispatchEffectInfoConst(HouseID, CharacterTable)
  return self.HouseDispatchSys:GetHouseDispatchEffectInfoConst(HouseID, CharacterTable)
end

function SM_BW_House:GetTotalDispatchNumber()
  return self.HouseDispatchSys:GetTotalDispatchNumber()
end

function SM_BW_House:IsCharacterDispatching(InstID)
  return self.HouseDispatchSys:IsCharacterDispatching(InstID)
end

function SM_BW_House:RegisterOnDispatchChanged(lua_object, callback, ...)
  return self.HouseDispatchSys:RegisterOnDispatchChanged(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterOnDispatchChanged(HandleID)
  self.HouseDispatchSys:UnRegisterOnDispatchChanged(HandleID)
end

function SM_BW_House:GetCurrentDispatchInfo()
  return self.HouseDispatchSys:GetCurrentDispatchInfo()
end

function SM_BW_House:GetCurrentDispatchCount(bIsCentral)
  return self.HouseDispatchSys:GetCurrentDispatchCount(bIsCentral)
end

function SM_BW_House:GetCurrentHouseCount(bIsCentral)
  return self.HouseDispatchSys:GetCurrentHouseCount(bIsCentral)
end

function SM_BW_House:Req_BatchDispatchCharacter(DispatchList)
  self.HouseDispatchSys:Req_BatchDispatchCharacter(DispatchList)
end

function SM_BW_House:Req_BatchClaimDispatchReward()
  local AllDispatchInfo = self.HouseDispatchSys:GetCurrentDispatchInfo()
  local bHasReward = false
  for _, DispatchInfo in pairs(AllDispatchInfo) do
    if DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
      bHasReward = true
      break
    end
  end
  if not bHasReward then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.NoDispatchReward)
    end
    return false
  end
  self.HouseDispatchSys:Req_BatchClaimDispatchReward()
  return true
end

function SM_BW_House:Req_ReDispatchFromSnapshot()
  local Snapshot = self.HouseDispatchSys:GetLastDispatchSnapshotConst()
  local DispatchList = {}
  for HouseID, CharList in pairs(Snapshot) do
    if #CharList > 0 then
      local EachCharList = {}
      for _, CharUID in ipairs(CharList) do
        table.insert(EachCharList, CharUID)
      end
      table.insert(DispatchList, {house_id = HouseID, char_uid = EachCharList})
    end
  end
  if #DispatchList <= 0 then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.NoDispatchSnapshot)
    end
    return false
  end
  self.HouseDispatchSys:Req_BatchDispatchCharacter(DispatchList)
  return true
end

function SM_BW_House:GetCharacterGlobalEffectList(charID, houseID, effectTypeFilterList)
  return self.HouseDispatchSys:GetCharacterGlobalEffectList(charID, houseID, effectTypeFilterList)
end

function SM_BW_House:GetCharacterGlobalEffectListByInstID(instID, houseID, effectTypeFilterList)
  return self.HouseDispatchSys:GetCharacterGlobalEffectListByInstID(instID, houseID, effectTypeFilterList)
end

function SM_BW_House:GetCharacterEffectDisplayByInstID(instID, houseID, targetTypeFilter)
  return self.HouseDispatchSys:GetCharacterEffectDisplayByInstID(instID, houseID, targetTypeFilter)
end

function SM_BW_House:GetFragmentCount(HouseID)
  return self.HouseDispatchSys:GetFragmentCount(HouseID)
end

function SM_BW_House:GetFragmentLimitNum(HouseID)
  return self.HouseDispatchSys:GetFragmentLimitNum(HouseID)
end

function SM_BW_House:GetAllFragmentMetaConst()
  return self.HouseDispatchSys:GetAllFragmentMetaConst()
end

function SM_BW_House:IsFragmentFull(HouseID)
  return self.HouseDispatchSys:IsFragmentFull(HouseID)
end

function SM_BW_House:GetFragmentRewardListByHouseID(HouseID)
  return self.HouseDispatchSys:GetFragmentRewardListByHouseID(HouseID)
end

function SM_BW_House:GetFragmentDescListByHouseID(HouseID)
  return self.HouseDispatchSys:GetFragmentDescListByHouseID(HouseID)
end

function SM_BW_House:GetIntelFragmentSourceListByHouseID(IntelHouseID)
  return self.HouseDispatchSys:GetIntelFragmentSourceListByHouseID(IntelHouseID)
end

function SM_BW_House:GetBlockInfoByHouseID(HouseID)
  return self.HouseDispatchSys:GetBlockInfoByHouseID(HouseID)
end

function SM_BW_House:GetHouseInformImagePath(HouseID)
  return "/Game/UI/VX/VX_Demo/VX_Old_MaterialInstance/HouseInformation/MI_UIFX_RealEstate_Tittle_Iocn"
end

function SM_BW_House:OpenHouseDetailByID(HouseID)
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.RealtySystem) then
    return
  end
  local BlockData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseBlock)
  local TargetBlockID, TargetZoneID
  for BlockID, BlockInfo in pairs(BlockData) do
    if BlockInfo.HouseGroup then
      for _, HID in ipairs(BlockInfo.HouseGroup) do
        if HID == HouseID then
          TargetBlockID = BlockID
          TargetZoneID = BlockInfo.ZoneID
          break
        end
      end
    end
    if TargetBlockID then
      break
    end
  end
  if not TargetBlockID or not TargetZoneID then
    _SP.Logger.LogCfgError("C_HouseBlock", HouseID, "HouseGroup", "SM_BW_House:OpenHouseDetailByID cannot find Block for HouseID=%s", tostring(HouseID))
    return
  end
  self.HouseCameraSys:StartTransitionLogic()
  _SP.SystemFunctionController:SwitchDependentGroup("RealtySystemDetailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystemDetailUI", {
    ZoneID = TargetZoneID,
    BlockID = TargetBlockID,
    IsJump = true
  })
end

function SM_BW_House:PushHouseUnlockSideTip(HouseID)
  local ItemsidePanelModule = _SP.ModuleManager.CurrentModule.SubModules.ItemsidePanel
  if not ItemsidePanelModule then
    return
  end
  local TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.HouseUnlock
  local Item = {id = HouseID, TipType = TipType}
  ItemsidePanelModule:PushNewSideTip({Item})
end

function SM_BW_House:GetHouseMapID(HouseID)
  return self.HouseToMapTable[HouseID] or 0
end

function SM_BW_House:GetRegionFinishRate(MapID)
  local OwnedHouseCount, TotalHouseCount = self:GetRegionHouseCount(MapID)
  if 0 == TotalHouseCount then
    return 0
  end
  return OwnedHouseCount / TotalHouseCount
end

function SM_BW_House:GetRegionHouseIDListByHouseType(MapID, HouseType)
  local HouseIDList = {}
  local ZoneIDList = self.MapTable[MapID] or {}
  for _, ZoneID in pairs(ZoneIDList) do
    local BlockIDList = self.ZoneTable[ZoneID] or {}
    for _, BlockID in pairs(BlockIDList) do
      local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, BlockID) or {}
      local HouseGroup = BlockData.HouseGroup or {}
      for _, HouseID in pairs(HouseGroup) do
        local HouseV2Data = self:GetHouseV2Data(HouseID)
        if HouseV2Data and HouseV2Data.HouseType == HouseType then
          table.insert(HouseIDList, HouseID)
        end
      end
    end
  end
  return HouseIDList
end

function SM_BW_House:GetRegionFinishRateByHouseType(MapID, HouseType)
  local HouseIDList = self:GetRegionHouseIDListByHouseType(MapID, HouseType)
  local PurchasedCount = 0
  local HouseTypeCount = _SP.SPUtil.CountTableNum(HouseIDList)
  for _, HouseID in pairs(HouseIDList) do
    if self:IsOwnedHouse(HouseID) then
      PurchasedCount = PurchasedCount + 1
    end
  end
  local HouseTypeFinishRate = HouseTypeCount > 0 and PurchasedCount / HouseTypeCount or 0
  return PurchasedCount, HouseTypeCount, HouseTypeFinishRate
end

function SM_BW_House:_GetZoneHouseCount(ZoneID)
  local BlockList = self.ZoneTable[ZoneID]
  if not BlockList then
    return 0, 0
  end
  local BlockData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseBlock)
  if not BlockData then
    _SP.Logger.LogCfgError("C_HouseBlock", nil, nil, "[SM_BW_House:_GetZoneHouseCount] Cannot get C_HouseBlock table")
    return 0, 0
  end
  local TotalHouseCount = 0
  local OwnedHouseCount = 0
  for _, BlockID in ipairs(BlockList) do
    local BlockInfo = BlockData[BlockID]
    if BlockInfo and BlockInfo.HouseGroup then
      for _, HouseID in ipairs(BlockInfo.HouseGroup) do
        TotalHouseCount = TotalHouseCount + 1
        if self:IsOwnedHouse(HouseID) then
          OwnedHouseCount = OwnedHouseCount + 1
        end
      end
    end
  end
  return OwnedHouseCount, TotalHouseCount
end

function SM_BW_House:GetRegionHouseCount(MapID)
  local ZoneList = self.MapTable[MapID]
  if not ZoneList or 0 == #ZoneList then
    _SP.Logger.LogCfgError("C_HouseZone", MapID, "MapID", "[SM_BW_House:GetRegionHouseCount] MapID %s has no zones", tostring(MapID))
    return 0, 0
  end
  local BlockData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseBlock)
  if not BlockData then
    _SP.Logger.LogCfgError("C_HouseBlock", nil, nil, "[SM_BW_House:GetRegionHouseCount] Cannot get C_HouseBlock table")
    return 0, 0
  end
  local HouseData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTable)
  if not HouseData then
    _SP.Logger.LogCfgError("P_HouseTable", nil, nil, "[SM_BW_House:GetRegionHouseCount] Cannot get P_HouseTable")
    return 0, 0
  end
  local InteriorHouseType = _SP.CommonEnumType.EnmHouseType.Interior
  local TotalHouseCount = 0
  local OwnedHouseCount = 0
  for _, ZoneID in ipairs(ZoneList) do
    local BlockList = self.ZoneTable[ZoneID] or {}
    for _, BlockID in ipairs(BlockList) do
      local BlockInfo = BlockData[BlockID]
      if BlockInfo and BlockInfo.HouseGroup then
        for _, HouseID in ipairs(BlockInfo.HouseGroup) do
          local HouseInfo = HouseData[HouseID]
          if not HouseInfo then
            _SP.Logger.LogCfgError("P_HouseTable", HouseID, "ID", "[SM_BW_House:GetRegionHouseCount] Missing house config for HouseID %s", tostring(HouseID))
          elseif not HouseInfo.HouseType then
            _SP.Logger.LogCfgError("P_HouseTable", HouseID, "HouseType", "[SM_BW_House:GetRegionHouseCount] Missing HouseType for HouseID %s", tostring(HouseID))
          elseif HouseInfo.HouseType ~= InteriorHouseType then
            TotalHouseCount = TotalHouseCount + 1
            if self:IsOwnedHouse(HouseID) then
              OwnedHouseCount = OwnedHouseCount + 1
            end
          end
        end
      end
    end
  end
  return OwnedHouseCount, TotalHouseCount
end

function SM_BW_House:GetFirstUnfinishedZoneIDByMapID(MapID)
  local ZoneList = self.MapTable[MapID]
  if not ZoneList or 0 == #ZoneList then
    _SP.Logger.LogCfgError("C_HouseZone", MapID, "MapID", "[SM_BW_House:GetFirstUnfinishedZoneIDByMapID] MapID %s has no zones", tostring(MapID))
    return nil
  end
  for _, ZoneID in ipairs(ZoneList) do
    local Owned, Total = self:_GetZoneHouseCount(ZoneID)
    if Total > 0 and Owned < Total then
      return ZoneID
    end
  end
  return nil
end

function SM_BW_House:GetCurrentZoneBlockListConst(ZoneID)
  local ZoneData = self.ZoneTable[ZoneID]
  if not ZoneData then
    return {}
  end
  return _SP.SPUtil.MakeDeepConst(ZoneData)
end

function SM_BW_House:GetCurrentMapZoneListConst(MapID)
  return _SP.SPUtil.MakeDeepConst(self.MapTable[MapID]) or {}
end

function SM_BW_House:GetDefaultOpenZoneIDAndMapID()
  local MapExplorationManger = self:GetOtherSubModule("MapExplorationManger")
  local LastUnlockedZoneID, LastUnlockedSubRegionID
  for _, MapID in ipairs(self.SortedMapIDList) do
    local SubRegionIDList = self.MapID2SortedSubRegionIDList[MapID]
    if SubRegionIDList then
      for _, SubRegionID in ipairs(SubRegionIDList) do
        local IsSubRegionUnlocked = MapExplorationManger and MapExplorationManger:IsSubRegionUnLock(SubRegionID)
        if IsSubRegionUnlocked then
          local ZoneIDListInSubRegion = self.MapTable[SubRegionID]
          if ZoneIDListInSubRegion and #ZoneIDListInSubRegion > 0 then
            LastUnlockedZoneID = ZoneIDListInSubRegion[1]
            LastUnlockedSubRegionID = SubRegionID
            for _, ZoneID in ipairs(ZoneIDListInSubRegion) do
              local Owned, Total = self:_GetZoneHouseCount(ZoneID)
              if Total > 0 and Owned < Total then
                return ZoneID, SubRegionID
              end
            end
          end
        end
      end
    end
  end
  return LastUnlockedZoneID, LastUnlockedSubRegionID
end

function SM_BW_House:GetCurrentZoneIDAndMapID()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  local CurrentMapID = WorldRegionModule:GetCurrentMapID()
  local ZoneData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZone)
  local ZonePointData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZonePoint)
  local ZoneList = self.MapTable[CurrentMapID]
  if not ZoneList then
    local DefaultZoneID = self.SubModuleConfig.DefaultZoneID
    local DefaultZoneData = ZoneData[DefaultZoneID]
    local DefaultMapID = DefaultZoneData and DefaultZoneData.MapID
    return DefaultZoneID, DefaultMapID
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  local DirectionX, DirectionY, DirectionZ = RoleManagerModule:GetCharacterDirection()
  local CurrentDirection = _SP.BaseType.FVector:new(DirectionX, DirectionY, 0)
  local LocationX, LocationY, LocationZ = RoleManagerModule:GetCharacterLocation()
  local CurrentLocation = _SP.BaseType.FVector:new(LocationX, LocationY, 0)
  local BestID
  local WeightStrength = self.SubModuleConfig.ZoneIDWeightStrength
  local NearZero = self.SubModuleConfig.NearZero
  local MinWeightDistance = math.huge
  for _, ZoneID in pairs(ZoneList) do
    local ZonePointRow = ZonePointData[ZoneID]
    local ZoneRow = ZoneData[ZoneID]
    local PositionInfo = ZonePointRow and ZonePointRow.CameraLocation or ZoneRow and ZoneRow.CameraLocation
    if PositionInfo then
      local PositionInfo2D = _SP.BaseType.FVector:new(PositionInfo.x, PositionInfo.y, 0)
      local EachDot, EachDistance = self.HouseCameraSys:GetDotAndDistanceInfo(CurrentLocation, CurrentDirection, PositionInfo2D)
      if NearZero > EachDistance then
        BestID = ZoneID
        MinWeightDistance = 0
        break
      end
      local DirectionWeight = 1 / (EachDot * (WeightStrength - 1) + 1)
      DirectionWeight = math.max(DirectionWeight, WeightStrength)
      local WeightDistance = EachDistance * DirectionWeight
      if MinWeightDistance > WeightDistance then
        BestID = ZoneID
        MinWeightDistance = WeightDistance
      end
    end
  end
  local ZoneID = BestID or self.SubModuleConfig.DefaultZoneID
  local MapID = ZoneData[ZoneID] and ZoneData[ZoneID].MapID or 0
  return ZoneID, MapID
end

function SM_BW_House:GetNearestZoneIDInSubRegion(SubRegionID)
  local ZoneList = self.MapTable[SubRegionID]
  if not ZoneList or 0 == #ZoneList then
    return nil
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  local LocationX, LocationY, LocationZ = RoleManagerModule:GetCharacterLocation()
  local CurrentLocation = _SP.BaseType.FVector:new(LocationX, LocationY, 0)
  local ZoneData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZone)
  local ZonePointData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZonePoint)
  local BestID
  local MinDistance = math.huge
  for _, ZoneID in pairs(ZoneList) do
    local ZonePointRow = ZonePointData[ZoneID]
    local ZoneRow = ZoneData[ZoneID]
    local PositionInfo = ZonePointRow and ZonePointRow.CameraLocation or ZoneRow and ZoneRow.CameraLocation
    if PositionInfo then
      local PositionInfo2D = _SP.BaseType.FVector:new(PositionInfo.x, PositionInfo.y, 0)
      local DX = PositionInfo2D.x - CurrentLocation.x
      local DY = PositionInfo2D.y - CurrentLocation.y
      local Distance = DX * DX + DY * DY
      if MinDistance > Distance then
        BestID = ZoneID
        MinDistance = Distance
      end
    end
  end
  return BestID
end

function SM_BW_House:GetHistoricalCurrencyAmount()
  return self.AdvSys.AccIncome
end

function SM_BW_House:HasHouseV2Income()
  if not self.AdvSys then
    return false
  end
  return self.AdvSys.HasIncome
end

function SM_BW_House:GetLastIncomeTime()
  return self.AdvSys.LastClaimTime
end

function SM_BW_House:GetIncomeAccLimitTime()
  return self.AdvSys:GetIncomeAccLimitTime()
end

function SM_BW_House:GetTotalIncomePerSecond()
  if not self.AdvSys then
    return 0
  end
  return self.AdvSys:GetTotalIncomePerSecond()
end

function SM_BW_House:GetTotalIncomePerMinute()
  if not self.AdvSys then
    return 0
  end
  return self.AdvSys:GetTotalIncomePerMinute()
end

function SM_BW_House:GetTotalCurrentIncome()
  if not self.AdvSys then
    return {}
  end
  return self.AdvSys:GetTotalCurrentIncome()
end

function SM_BW_House:GetClaimCDRemainSeconds()
  if not self.AdvSys then
    return 0
  end
  local CommonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseCommTable) or {}
  local CDKey = _SP.DataManager.DataEnumTypeConfig.HouseCommType.HouseIncomeClaimCD
  local ClaimCD = CommonTable[CDKey] and CommonTable[CDKey].Value or 0
  if ClaimCD <= 0 then
    return 0
  end
  local CurrentTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
  if not CurrentTime then
    return 0
  end
  local LastClaimTime = self.AdvSys.LastClaimTime or 0
  local RemainSeconds = ClaimCD - (CurrentTime - LastClaimTime)
  return math.max(math.ceil(RemainSeconds), 0)
end

function SM_BW_House:IsInClaimCD()
  return self:GetClaimCDRemainSeconds() > 0
end

function SM_BW_House:Req_HouseIncome()
  if not self.AdvSys then
    return false
  end
  local CommonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseCommTable)
  local CDKey = _SP.DataManager.DataEnumTypeConfig.HouseCommType.HouseIncomeClaimCD
  local ClaimCD = CommonTable[CDKey] and CommonTable[CDKey].Value or 0
  local CurrentTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
  local LastClaimTime = self.AdvSys.LastClaimTime or 0
  if ClaimCD > 0 and ClaimCD > CurrentTime - LastClaimTime then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.IncomeClaimCD)
    end
    return false
  end
  local TotalIncome = self.AdvSys:GetTotalCurrentIncome()
  if not TotalIncome or TotalIncome <= 0 then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.NoIncome)
    end
    return false
  end
  self.AdvSys:Req_HouseIncome()
  return true
end

function SM_BW_House:RegisterHouseV2ClaimIncomeDelegate(luaObject, callback)
  return self.Delegate_HouseV2ClaimIncome:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterHouseV2ClaimIncomeDelegate(bindID)
  if self.Delegate_HouseV2ClaimIncome then
    self.Delegate_HouseV2ClaimIncome:UnRegister(bindID)
  end
end

function SM_BW_House:RegisterClaimIncomeResponseDelegate(luaObject, callback)
  return self.Delegate_ClaimIncomeResponse:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterClaimIncomeResponseDelegate(bindID)
  if self.Delegate_ClaimIncomeResponse then
    self.Delegate_ClaimIncomeResponse:UnRegister(bindID)
  end
end

function SM_BW_House:Req_ShopInfo()
  self.HouseShopSys:Req_ShopInfo()
end

function SM_BW_House:Req_ShopBuy(ItemID, Num)
  local PopupModule = self:GetOtherSubModule("Popup")
  local GoodsInfo = self.HouseShopSys:GetGoodsInfoByItemID(ItemID)
  if not GoodsInfo then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.ShopGoodsNotExist)
    end
    return false
  end
  if Num > GoodsInfo.RemainCnt then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.ShopGoodsBuyCntNotEnough)
    end
    return false
  end
  local TotalPrice = GoodsInfo.Price * Num
  if TotalPrice > self.AdvSys.HouseSumMoney then
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.ShopCurrencyNotEnough)
    end
    return false
  end
  self.HouseShopSys:Req_ShopBuy(ItemID, Num)
  return true
end

function SM_BW_House:Req_ShopRefresh()
  local RefreshCost = self.HouseShopSys:GetRefreshCost()
  if RefreshCost > self.AdvSys.HouseSumMoney then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.ClientValidationText.ShopCurrencyNotEnough)
    end
    return false
  end
  return self.HouseShopSys:Req_ShopRefresh()
end

function SM_BW_House:GetShopDataConst()
  return self.HouseShopSys:GetShopDataConst()
end

function SM_BW_House:GetVipLevel()
  return self.HouseShopSys:GetVipLevel()
end

function SM_BW_House:GetVipExp()
  return self.HouseShopSys:GetVipExp()
end

function SM_BW_House:GetRefreshCost()
  return self.HouseShopSys:GetRefreshCost()
end

function SM_BW_House:RegisterGoodsInfoChangeDelegate(lua_object, callback, ...)
  return self.HouseShopSys.GoodsInfoChangeDelegate:Register(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterGoodsInfoChangeDelegate(HandleID)
  self.HouseShopSys.GoodsInfoChangeDelegate:UnRegister(HandleID)
end

function SM_BW_House:RegisterVipInfoChangeDelegate(lua_object, callback, ...)
  return self.HouseShopSys.VipInfoChangeDelegate:Register(lua_object, callback, ...)
end

function SM_BW_House:UnRegisterVipInfoChangeDelegate(HandleID)
  self.HouseShopSys.VipInfoChangeDelegate:UnRegister(HandleID)
end

function SM_BW_House:BeginRealtySession()
  if self.HousePlayerGroundStreamingSys then
    self.HousePlayerGroundStreamingSys:BeginRealtySession()
  end
end

function SM_BW_House:EndRealtySession(Reason)
  if self.HousePlayerGroundStreamingSys then
    self.HousePlayerGroundStreamingSys:EndRealtySession(Reason)
  end
end

function SM_BW_House:GetOrbCurveID(isStartHouse, startID, isEndHouse, endID)
  if not startID or not endID then
    return 0
  end
  local StartKey = isStartHouse and startID or -startID
  local EndKey = isEndHouse and endID or -endID
  local InnerMap = self._houseCurveMap[StartKey]
  if InnerMap then
    return InnerMap[EndKey] or 0
  end
  return 0
end

function SM_BW_House:StartTransitionLogic()
  self.HouseCameraSys:StartTransitionLogic()
end

function SM_BW_House:MoveCameraWhenEnterHouseSystem(ZoneID)
  self.HouseCameraSys:MoveCameraWhenEnterHouseSystem(ZoneID)
end

function SM_BW_House:MoveCameraWhenExitHouseSystem()
  self.HouseCameraSys:MoveCameraWhenExitHouseSystem()
end

function SM_BW_House:MoveCameraFromZoneToZone(FromZoneID, ToZoneID)
  self.HouseCameraSys:MoveCameraFromZoneToZone(FromZoneID, ToZoneID)
end

function SM_BW_House:MoveCameraFromZoneToZoneForHouseJump(FromZoneID, ToZoneID)
  if self.HouseCameraSys.ClearNotNeedTransition then
    self.HouseCameraSys:ClearNotNeedTransition()
  end
  self.HouseCameraSys:MoveCameraFromZoneToZone(FromZoneID, ToZoneID, true, "HouseJump")
end

function SM_BW_House:MoveCameraFromZoneToHouse(FromZoneID, ToHouseID)
  self.HouseCameraSys:MoveCameraFromZoneToHouse(FromZoneID, ToHouseID)
end

function SM_BW_House:MoveCameraFromHouseToHouse(FromHouseID, ToHouseID, CurZoneID)
  self.HouseCameraSys:MoveCameraFromHouseToHouse(FromHouseID, ToHouseID, CurZoneID)
end

function SM_BW_House:MoveCameraFromHouseToZone(FromHouseID, ToZoneID)
  self.HouseCameraSys:MoveCameraFromHouseToZone(FromHouseID, ToZoneID)
end

function SM_BW_House:GetActiveCameraTransitionID()
  return self.HouseCameraSys and self.HouseCameraSys.ActiveTransitionID or nil
end

function SM_BW_House:RegisterCameraMoveStartedDelegate(luaObject, callback, ...)
  if not self.HouseCameraSys then
    _SP.Logger.LogWarn("[SM_BW_House:RegisterCameraMoveStartDelegate] HouseCameraSys is nil")
    return 0
  end
  return self.HouseCameraSys.CameraMoveStartedDelegate:Register(luaObject, callback, ...)
end

function SM_BW_House:UnRegisterCameraMoveStartedDelegate(bindID)
  if self.HouseCameraSys and self.HouseCameraSys.CameraMoveStartedDelegate then
    self.HouseCameraSys.CameraMoveStartedDelegate:UnRegister(bindID)
  end
end

function SM_BW_House:RegisterCameraMoveFinishedDelegate(luaObject, callback, ...)
  if not self.HouseCameraSys then
    _SP.Logger.LogWarn("[SM_BW_House:RegisterCameraMoveFinishedDelegate] HouseCameraSys is nil")
    return 0
  end
  return self.HouseCameraSys.CameraMoveFinishedDelegate:Register(luaObject, callback, ...)
end

function SM_BW_House:UnRegisterCameraMoveFinishedDelegate(bindID)
  if self.HouseCameraSys and self.HouseCameraSys.CameraMoveFinishedDelegate then
    self.HouseCameraSys.CameraMoveFinishedDelegate:UnRegister(bindID)
  end
end

function SM_BW_House:SetNotNeedTransition(SetNotNeedTransition)
  self.HouseCameraSys:SetNotNeedTransition(SetNotNeedTransition)
end

function SM_BW_House:GetHouseIconID(HouseID, _)
  local IconID
  local HouseV2Data = self:GetHouseV2Data(HouseID)
  if not HouseV2Data then
    _SP.Logger.Log("[SM_BW_House:GetHouseIconID] HouseV2Data is nil for HouseID: %d", HouseID)
    return
  end
  local State = HouseV2Data.State
  local HouseType = HouseV2Data and HouseV2Data.HouseType or _SP.CommonEnumType.EnmHouseType.Surround
  if State <= UE.ESPHouseItemState.ToBeOpened then
    IconID = self.SubModuleConfig.HouseTypeToMapNotOwnedID[HouseType]
  else
    IconID = self.SubModuleConfig.HouseTypeToMapOwnedID[HouseType]
  end
  return IconID
end

function SM_BW_House:GetHouseIconPath(HouseID)
  local IconID = self:GetHouseIconID(HouseID)
  if not IconID then
    return
  end
  local IconRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, IconID)
  local IconPath = IconRow and IconRow.IconPath or nil
  return IconPath
end

function SM_BW_House:CanTeleportToHouseInterior(house_id)
  house_id = tonumber(house_id)
  if nil == house_id or house_id <= 0 or not self:IsOwnedHouse(house_id) then
    return false
  end
  local house_butler_module = self:GetOtherSubModule("HomesteadButler")
  if nil == house_butler_module then
    return false
  end
  return house_butler_module:IsTeleportToHouseButlerSkillUnlocked(house_id) == true
end

function SM_BW_House:TeleportToHouseInterior(house_id)
  if not self:CanTeleportToHouseInterior(house_id) then
    return false
  end
  _SP.SystemFunctionController:SetSystemParam("HouseInteriorUseTeleportSkill", true)
  local accepted = self:EnterHouseInterior(house_id)
  if not accepted then
    _SP.SystemFunctionController:SetSystemParam("HouseInteriorUseTeleportSkill", nil)
  end
  return accepted
end

function SM_BW_House:EnterHouseInterior(house_id)
  house_id = tonumber(house_id)
  if nil == house_id or house_id <= 0 then
    return false
  end
  local house_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTable)
  local map_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HomeDecorationMapTable)
  if nil == house_table or nil == map_table then
    return false
  end
  local map_id
  for map_key, map_row in pairs(map_table) do
    local config_id = tonumber(map_row.ID or map_key)
    local house_row = nil ~= config_id and house_table[config_id] or nil
    if nil == house_row and nil ~= config_id then
      for _, row in pairs(house_table) do
        if tonumber(row.ID) == config_id then
          house_row = row
          break
        end
      end
    end
    local row_house_id = nil ~= house_row and tonumber(house_row.HouseID) or nil
    local row_map_id = tonumber(map_row.MapId)
    if row_house_id == house_id and nil ~= row_map_id and row_map_id > 0 then
      map_id = row_map_id
    end
  end
  if nil == map_id then
    return false
  end
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  if nil == world_region_module then
    return false
  end
  return world_region_module:TravelToMap(map_id) == true
end

function SM_BW_House:GetHousePropertyOwnerName(HouseID)
  local C_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
  if not C_HouseData then
    return 0
  end
  if self:IsOwnedHouse(HouseID) then
    return C_HouseData.OwnerName
  end
  return C_HouseData.RealEstateName
end

function SM_BW_House:GetHouseBusinessName(HouseID)
  local C_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
  if not C_HouseData or not C_HouseData.BusinessName then
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(C_HouseData.BusinessName)
end

function SM_BW_House:GetHouseAddress(HouseID, bIsSub)
  local C_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
  if not C_HouseData then
    return ""
  end
  local ShopAddressList, ShopFullAddress = {}, ""
  local ShopAddress = bIsSub and C_HouseData.ShopAddressSub or C_HouseData.ShopAddress
  if ShopAddress then
    if type(ShopAddress) == "table" then
      ShopAddressList = _SP.SPUtil.clone(ShopAddress)
    else
      ShopAddressList[#ShopAddressList + 1] = ShopAddress
    end
    local ShopAddressSuffixList = {}
    local ShopAddressNum, ShopAddressNote = C_HouseData.ShopAddressNum, C_HouseData.ShopAddressNote
    if ShopAddressNum then
      table.insert(ShopAddressSuffixList, "{" .. ShopAddressNum .. "}")
    end
    if ShopAddressNote then
      table.insert(ShopAddressSuffixList, ShopAddressNote)
    end
    table.insert(ShopAddressList, table.concat(ShopAddressSuffixList))
    local ShopAddressListText = string.format("<Address %s></Address>", table.concat(ShopAddressList, "|"))
    ShopFullAddress = _SP.RichTextUtil.TryRichTextConversation(ShopAddressListText)
  end
  return ShopFullAddress
end

function SM_BW_House:FormatNumber(number)
  if not number or type(number) ~= "number" then
    return "0"
  end
  local absNum = math.abs(number)
  local sign = number < 0 and "-" or ""
  if absNum < 1000000000 then
    local str = tostring(math.floor(absNum))
    local formatted = ""
    local len = #str
    for i = 1, len do
      formatted = formatted .. str:sub(i, i)
      if 0 == (len - i) % 3 and i ~= len then
        formatted = formatted .. ","
      end
    end
    return sign .. formatted
  end
  local units = {
    {value = 1.0E24, unit = "Sp"},
    {value = 1.0E21, unit = "Sx"},
    {value = 1.0E18, unit = "Qi"},
    {value = 1.0E15, unit = "Qa"},
    {value = 1.0E12, unit = "T"},
    {value = 1.0E9, unit = "B"}
  }
  for _, unitInfo in ipairs(units) do
    if absNum >= unitInfo.value then
      local formattedValue = absNum / unitInfo.value
      return string.format("%s%.2f%s", sign, formattedValue, unitInfo.unit)
    end
  end
  return string.format("%s%.2f", sign, number)
end

function SM_BW_House:IsIntelHouse(HouseID)
  local house = self.AdvSys:GetHouseData(HouseID)
  if house then
    return house:IsIntelHouse()
  end
  return false
end

function SM_BW_House:GetHouseIntelBuildType(HouseID)
  local houseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  if houseTableRow and houseTableRow.IntelBuildType then
    return houseTableRow.IntelBuildType
  end
  return nil
end

function SM_BW_House:IsDispatchSlotUnlocked(HouseID, slotIndex)
  local IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  if not IntelCenterModule then
    return 1 == slotIndex
  end
  local intelLevel = IntelCenterModule:GetIntelLevel()
  local houseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  if not houseTableRow then
    return 1 == slotIndex
  end
  if 1 == slotIndex then
    local requiredLevel = houseTableRow.Slot1CountLevel or 0
    return intelLevel >= requiredLevel
  elseif 2 == slotIndex then
    local requiredLevel = houseTableRow.Slot2CountLevel or 0
    return intelLevel >= requiredLevel
  end
  return false
end

function SM_BW_House:Req_ClaimIntelIncome()
  self.AdvSys:Req_ClaimIntelIncome()
end

function SM_BW_House:GetTotalIntelIncome()
  return self.AdvSys:GetTotalIntelIncome()
end

function SM_BW_House:HasIntelIncome()
  return self.AdvSys:HasIntelIncome()
end

function SM_BW_House:GetIntelIncomePerMinute(HouseID)
  local HouseV2Data = self:GetHouseV2Data(HouseID)
  return HouseV2Data and HouseV2Data.IntelIncomePerMinute or 0
end

function SM_BW_House:GetHouseCoinsToIntelCoinRate()
  if not self.AdvSys then
    return 0
  end
  return self.AdvSys:GetHouseCoinsToIntelCoinRate()
end

function SM_BW_House:GetDispatchedIntelCoinRatePercent(HouseID)
  local pct = 0
  local DispatchInfo = self:GetDispatchInfoConst(HouseID)
  local DispatchedCharacterList = DispatchInfo and DispatchInfo.DispatchedCharacterList or nil
  if not DispatchedCharacterList then
    return 0
  end
  local IntelCoinRateType = _SP.DataManager.DataEnumTypeConfig.HouseEffectValue.IntelCoinRate
  for _, instID in pairs(DispatchedCharacterList) do
    local effects = self:GetCharacterGlobalEffectListByInstID(instID, HouseID) or {}
    for _, e in pairs(effects) do
      if e.IsActive and e.EffectTargetType == IntelCoinRateType and e.EffectValue and e.EffectValue[1] then
        pct = pct + (tonumber(e.EffectValue[1]) or 0)
      end
    end
  end
  return pct
end

function SM_BW_House:GetEffectiveIntelIncomePerMinute(HouseID)
  local base = self:GetIntelIncomePerMinute(HouseID)
  local pct = self:GetDispatchedIntelCoinRatePercent(HouseID)
  return base * (1 + pct / 100)
end

function SM_BW_House:_BuildHouseTrackEventData(HouseID, HouseType)
  local EventData = _SP.TrackSystem:GetEventDataFromPool()
  EventData.system_level = tonumber(self:GetCurrentGrade())
  EventData.house_scene_id = self:GetHouseMapID(HouseID)
  EventData.house_id = tonumber(HouseID)
  EventData.house_type = tostring(HouseType)
  return EventData
end

function SM_BW_House:TrackDataReport_House_TrackClick(HouseID, HouseType)
  local Config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(Config.Event_ID.Click, Config.CategoryType.HouseSystem, Config.SubCategoryType.House_Track_Click, self:_BuildHouseTrackEventData(HouseID, HouseType))
end

function SM_BW_House:TrackDataReport_House_UntrackClick(HouseID, HouseType)
  local Config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(Config.Event_ID.Click, Config.CategoryType.HouseSystem, Config.SubCategoryType.House_Untrack_Click, self:_BuildHouseTrackEventData(HouseID, HouseType))
end

function SM_BW_House:RegisterIntelIncomeChangedDelegate(luaObject, callback)
  return self.Delegate_IntelIncomeChanged:Register(luaObject, callback)
end

function SM_BW_House:UnRegisterIntelIncomeChangedDelegate(bindID)
  if self.Delegate_IntelIncomeChanged then
    self.Delegate_IntelIncomeChanged:UnRegister(bindID)
  end
end

return SM_BW_House
