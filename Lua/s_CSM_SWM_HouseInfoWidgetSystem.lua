local s_CSM_SWM_HouseInfoWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_HouseInfoWidgetSystem:OnConstruct(WaitingList)
  self.HouseBuyWidgetDataLUT = {}
  self.OnBuySuccessDelegate = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_SWM_HouseInfoWidgetSystem:OnInitialize(WaitingList)
  local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
  if HouseSubModule then
    self.OnUpdateHouseStateHandle = HouseSubModule:RegisterHouseV2ChangeStateDelegate(self, self.OnBuyStateChanged)
  end
end

function s_CSM_SWM_HouseInfoWidgetSystem:OnUnInitialize()
  if self.OnUpdateHouseStateHandle then
    local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
    if HouseSubModule then
      HouseSubModule:UnRegisterHouseV2ChangeStateDelegate(self.OnUpdateHouseStateHandle)
      self.OnUpdateHouseStateHandle = nil
    end
  end
  if self.OnBuySuccessDelegate:IsBinded() then
    self.OnBuySuccessDelegate:UnBind()
  end
end

function s_CSM_SWM_HouseInfoWidgetSystem:GetHouseState(InHouseId)
  local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
  return HouseSubModule:GetHouseV2State(InHouseId)
end

function s_CSM_SWM_HouseInfoWidgetSystem:GetHouseBuyData()
  local HouseId = self:GetFocusOnHouseId()
  if nil == HouseId or HouseId <= 0 then
    return nil
  end
  local BuyWidgetData = self.HouseBuyWidgetDataLUT[HouseId]
  if nil == BuyWidgetData then
    local C_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseId)
    local P_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseId)
    if nil ~= C_HouseData and nil ~= P_HouseData then
      BuyWidgetData = {}
      BuyWidgetData.HousePrice = P_HouseData.Price
      local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
      BuyWidgetData.PriceMoneyType = HouseSubModule:GetHousePriceMoneyType(HouseId)
      BuyWidgetData.TextIDAddress = C_HouseData.AddressTextID
      BuyWidgetData.TextIDHouseType = C_HouseData.ShopTypeTextID
      BuyWidgetData.TextIDPropertyInfo = C_HouseData.OwnedTextID
      BuyWidgetData.TrackTaskID = C_HouseData.TrackTaskID
      BuyWidgetData.IconPath = C_HouseData.IconPath
      BuyWidgetData.ShopAddress = C_HouseData.ShopAddress
      BuyWidgetData.ShopAddressNum = C_HouseData.ShopAddressNum
      BuyWidgetData.ShopAddressNote = C_HouseData.ShopAddressNote
      BuyWidgetData.ShopAddressSub = C_HouseData.ShopAddressSub
      BuyWidgetData.RealEstateName = C_HouseData.RealEstateName
      BuyWidgetData.OwnerName = C_HouseData.OwnerName
      BuyWidgetData.BusinessName = C_HouseData.BusinessName
      BuyWidgetData.MapID = C_HouseData.MapID
      BuyWidgetData.HouseType = P_HouseData.HouseType
      self.HouseBuyWidgetDataLUT[HouseId] = BuyWidgetData
    else
      _SP.Logger.LogError("s_CSM_SWM_HouseInfoWidgetSystem:GetHouseBuyData, Empty house data, house id: %d", HouseId)
    end
  end
  return BuyWidgetData
end

function s_CSM_SWM_HouseInfoWidgetSystem:GetFormattedPrice(value)
  local left, mid, right = tostring(value):match("^([^%d]*)(%d+)(.-)$")
  if not mid then
    return tostring(value)
  end
  mid = mid:reverse():gsub("(%d%d%d)", "%1,"):reverse()
  mid = mid:gsub("^,", "")
  return left .. mid .. right
end

function s_CSM_SWM_HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseRegionSubModule = self.ParentSubModule:GetOtherSubModule("HouseRegion")
  return HouseRegionSubModule:GetFocusHouseID()
end

function s_CSM_SWM_HouseInfoWidgetSystem:StartBuyHouse(HouseId)
  local HouseRegionSubModule = self.ParentSubModule:GetOtherSubModule("HouseRegion")
  HouseRegionSubModule:StartBuyHouse(HouseId)
end

function s_CSM_SWM_HouseInfoWidgetSystem:FinishBuyHouse()
  local HouseRegionSubModule = self.ParentSubModule:GetOtherSubModule("HouseRegion")
  _SP.Logger.Log("s_CSM_SWM_HouseInfoWidgetSystem>>>FinishBuyHouse")
  HouseRegionSubModule:FinishBuyHouse()
end

function s_CSM_SWM_HouseInfoWidgetSystem:RegisterBuySuccessDelegate(luaObject, callback)
  self.OnBuySuccessDelegate:Bind(luaObject, callback)
end

function s_CSM_SWM_HouseInfoWidgetSystem:UnregisterBuySuccessDelegate()
  self.OnBuySuccessDelegate:UnBind()
end

function s_CSM_SWM_HouseInfoWidgetSystem:GetHouseIconPath()
  local HouseID = self:GetFocusOnHouseId()
  local HouseSubModule = self.ParentSubModule:GetOtherSubModule("House")
  return HouseSubModule:GetHouseIconPath(HouseID)
end

function s_CSM_SWM_HouseInfoWidgetSystem:OnBuyStateChanged(HouseID, CurrentState)
  if CurrentState == UE.ESPHouseItemState.ToBeOpened or CurrentState == UE.ESPHouseItemState.Opening then
    local HouseBuyData = self:GetHouseBuyData()
    if not HouseBuyData then
      return
    end
    local HouseData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)[HouseID]
    local SequenceID = HouseData.SequenceID
    if SequenceID and 0 ~= SequenceID then
      return
    end
    self.OnBuySuccessDelegate:Execute(HouseID, CurrentState)
  end
end

return s_CSM_SWM_HouseInfoWidgetSystem
