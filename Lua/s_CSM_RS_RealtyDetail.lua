local s_CSM_RS_RealtyDetail = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RS_RealtyDetail:OnConstruct()
end

function s_CSM_RS_RealtyDetail:OnInitialize()
end

function s_CSM_RS_RealtyDetail:OnUnInitialize()
end

function s_CSM_RS_RealtyDetail:GetHouseID(LuaObject, InputHouseID)
  local HouseID
  if InputHouseID and 0 ~= InputHouseID then
    HouseID = InputHouseID
  else
    HouseID = LuaObject.CustomViewTabList[LuaObject.CurSelectCustomViewIndex].HouseID
  end
  return HouseID
end

function s_CSM_RS_RealtyDetail:RefreshRightHeadInfo(LuaObject, MiddleName, InputHouseID, TextLevel, IsMaxLevel)
  local HouseID = self:GetHouseID(LuaObject, InputHouseID)
  local HouseData = LuaObject.RealtyMainUISystem:GetHouseInfoList()[HouseID]
  local PropertyNameID = LuaObject.HouseModule:GetHousePropertyOwnerName(HouseID)
  local PropertyNameStr = _SP.MultiLanguageManager:GetLanguageTransData(PropertyNameID)
  LuaObject:RenderDetailsCommonHeadInfo(MiddleName, HouseData.BusinessName, 1920100182, PropertyNameStr)
  LuaObject:RenderDetailsCommonHeadLevel(MiddleName, TextLevel, LuaObject.RealtySystemModule.SubModuleConfig.TextID_HouseSingleLevel, nil ~= TextLevel)
  local IconPath = LuaObject.HouseModule:GetHouseIconPath(HouseID)
  local UMG_RS_Show_Widget = "UMG_RS_Details_" .. MiddleName
  LuaObject._CurExpectedHeadIconPath = IconPath
  LuaObject.HeadIconLoader:LoadIcon(IconPath, LuaObject, LuaObject.OnLoadHeadIcon, IconPath, LuaObject.WidgetBP[UMG_RS_Show_Widget].UMG_RS_Show, "Icon_Realty")
end

function s_CSM_RS_RealtyDetail:RefreshPurchasedState(LuaObject, MiddleName, InputHouseID)
  local HouseID = self:GetHouseID(LuaObject, InputHouseID)
  local IsPurchased = LuaObject.HouseModule:IsOwnedHouse(HouseID)
  LuaObject:RenderDetailsCommonPurchasedToggle(MiddleName, IsPurchased)
  return IsPurchased
end

function s_CSM_RS_RealtyDetail:RefreshRightNotPurchasedInfo(LuaObject, MiddleName, InputHouseID)
  local HouseID = self:GetHouseID(LuaObject, InputHouseID)
  local SubModuleConfig = LuaObject.RealtySystemModule.SubModuleConfig
  LuaObject:RenderDetailsCommonNotPurchasedTitles(MiddleName, SubModuleConfig.TextID_AttrUp, SubModuleConfig.TextID_BuyRequirement, SubModuleConfig.TextID_Price)
  LuaObject:RenderDetailsCommonNotPurchasedConditionalTitles(MiddleName, SubModuleConfig.TextID_PatrolReward, SubModuleConfig.TextID_DispatchReward, SubModuleConfig.TextID_InitialIncome)
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  LuaObject:RenderDetailsCommonNotPurchasedTipHide(MiddleName)
  local PriceWidget = LuaObject.WidgetBP["UMG_RS_Details_" .. MiddleName].UMG_RS_Item_Price
  local PriceMoneyType = LuaObject.HouseModule:GetHousePriceMoneyType(HouseID)
  local CoinCount = LuaObject.HouseModule:GetHousePriceMoneyAmount(HouseID)
  local Price = HouseData and tonumber(HouseData.Price) or 0
  local Color = CoinCount < Price and PriceWidget.TextColor[2] or PriceWidget.TextColor[1]
  LuaObject:RenderDetailsCommonNotPurchasedPrice(MiddleName, LuaObject.HouseModule:FormatNumber(Price), Color)
  local CurrencyIconPath = LuaObject:GetIconPathByCurrencyType(PriceMoneyType)
  LuaObject.IconLoader:LoadIcon(CurrencyIconPath, LuaObject, LuaObject.OnLoadIcon, nil, PriceWidget, "Icon_Currency")
  LuaObject:RefreshTopCurrencyByHouse(HouseID)
  local IsTracked = LuaObject.NavModule:IsInNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.House, HouseID)
  local ButtonText = IsTracked and SubModuleConfig.TextID_CancelTrack or SubModuleConfig.TextID_Track
  LuaObject.WidgetBP["UMG_RS_Details_" .. MiddleName].Btn:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(ButtonText))
  local PurchaseBtn = LuaObject.WidgetBP["UMG_RS_Details_" .. MiddleName].Btn_Purchase
  if PurchaseBtn then
    PurchaseBtn:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_Buy))
  end
  local HouseInfo = LuaObject.HouseModule:GetHouseV2Data(HouseID)
  local InitialIncome = HouseInfo and HouseInfo.BaseIncome or 0
  if 0 == InitialIncome then
    InitialIncome = HouseInfo and HouseInfo.LevelBaseIncome or 0
  end
  local MinuteText = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_PerMinute)
  LuaObject:RenderDetailsCommonNotPurchasedEarningsValue(MiddleName, "+" .. InitialIncome .. MinuteText)
  LuaObject:RenderDetailsCommonNotPurchasedEarningsState(MiddleName, SubModuleConfig.EItemEarningsState.NotPurchased)
  local Attribute = HouseData.Attribute
  local HouseV2Data = LuaObject.HouseModule:GetHouseV2Data(HouseID)
  if HouseV2Data:IsCentralHouse() then
    Attribute = HouseV2Data.Properties
  end
  local AttrList = self:FilterZeroAttr(Attribute)
  LuaObject[MiddleName .. "AttrList"] = AttrList
  LuaObject.WidgetBP["UMG_RS_Details_" .. MiddleName].UMG_RS_Item_Attribute:SetVisibility(0 == #AttrList and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  LuaObject:SetEntryList(LuaObject.WidgetBP["UMG_RS_Details_" .. MiddleName].UMG_RS_Item_Attribute.UniFallView_Attr, #AttrList)
  local RequireList = self:FilterZeroAttr(HouseData.AttrRequired)
  LuaObject[MiddleName .. "RequireList"] = RequireList
  LuaObject.WidgetBP["UMG_RS_Details_" .. MiddleName].UMG_RS_Item_Require:SetVisibility(0 == #RequireList and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  LuaObject:SetEntryList(LuaObject.WidgetBP["UMG_RS_Details_" .. MiddleName].UMG_RS_Item_Require.UniFallView_Require, #RequireList)
end

function s_CSM_RS_RealtyDetail:FilterZeroAttr(AttrList)
  if not AttrList or 0 == AttrList[1] then
    return {}
  end
  local NewAttrList = {}
  for Index, AttrValue in pairs(AttrList) do
    if tonumber(AttrValue) > 0 then
      table.insert(NewAttrList, {
        Index,
        tonumber(AttrValue)
      })
    end
  end
  return NewAttrList
end

function s_CSM_RS_RealtyDetail:RefreshAttrList(LuaObject, AttrInfo, Widget, LuaIndex)
  if not AttrInfo then
    return
  end
  local IconPath = LuaObject.RealtySystemModule.SubModuleConfig.HouseAttrUpIconPath[AttrInfo[1]]
  LuaObject.IconLoader:LoadIcon(IconPath, LuaObject, LuaObject.OnLoadIcon, nil, Widget, "Img_Attribute")
  local Color = Widget.TextColor[1]
  Widget.Text_Num:SetColorAndOpacity(Color)
  Widget.Text_Num:SetText(AttrInfo[2])
end

function s_CSM_RS_RealtyDetail:RefreshOwnedAttrList(LuaObject, AttrInfo, Widget, LuaIndex)
  if not AttrInfo then
    return
  end
  local IconPath = LuaObject.RealtySystemModule.SubModuleConfig.HouseAttrIconPath[AttrInfo[1]]
  LuaObject.IconLoader:LoadIcon(IconPath, LuaObject, LuaObject.OnLoadIcon, nil, Widget, "Img_Attribute")
  Widget.Text_Num:SetColorAndOpacity(Widget.TextColor[1])
  Widget.Text_Num:SetText(AttrInfo[2])
end

function s_CSM_RS_RealtyDetail:RefreshRequireAttrList(LuaObject, AttrInfo, Widget, LuaIndex)
  if not AttrInfo then
    return
  end
  local AttrValue = AttrInfo[2]
  local IconPath = LuaObject.RealtySystemModule.SubModuleConfig.HouseAttrIconPath[LuaIndex]
  LuaObject.IconLoader:LoadIcon(IconPath, LuaObject, LuaObject.OnLoadIcon, nil, Widget, "Img_Attribute")
  if Widget.Text_Num then
    local CurAttrValue = LuaObject.HouseModule:GetPropertyValue(AttrInfo[1]) or 0
    local Color = AttrValue > CurAttrValue and Widget.TextColor[2] or Widget.TextColor[1]
    Widget.Text_Num:SetColorAndOpacity(Color)
    Widget.Text_Num:SetText(AttrValue)
  end
end

function s_CSM_RS_RealtyDetail:GetCurrentLandMarkState(LuaObject, HouseID)
  local HouseState = LuaObject.HouseModule:GetHouseV2State(HouseID)
  local DispatchInfo = LuaObject.HouseModule:GetDispatchInfoConst(HouseID)
  local LandmarkState
  local SubModuleConfig = LuaObject.RealtySystemModule.SubModuleConfig
  if HouseState == UE.ESPHouseItemState.Lock then
    LandmarkState = SubModuleConfig.BottomLandmarkState.NotFound
  elseif HouseState == UE.ESPHouseItemState.ToBePurchased then
    LandmarkState = SubModuleConfig.BottomLandmarkState.NotPurchased
  else
    LandmarkState = SubModuleConfig.DispatchStateToLandmarkState[DispatchInfo.DispatchState]
  end
  return LandmarkState
end

function s_CSM_RS_RealtyDetail:RefreshReightIncome(HouseID, Widgets)
end

function s_CSM_RS_RealtyDetail:RefreshRightSellPrice(HouseID, Widgets)
end

function s_CSM_RS_RealtyDetail:RefreshRightTips(HouseID, Widgets)
end

function s_CSM_RS_RealtyDetail:RefreshRightTrack(HouseID, Widgets)
end

function s_CSM_RS_RealtyDetail:GetHouseInteriorTableInfo(InteriorID)
  local HouseInteriorTable, InteriorInfo = self:_GetHouseInteriorTable(), {}
  if HouseInteriorTable then
    for _, Info in pairs(HouseInteriorTable) do
      if Info.HouseID == InteriorID then
        InteriorInfo = Info
        break
      end
    end
  end
  return InteriorInfo
end

function s_CSM_RS_RealtyDetail:_GetHouseInteriorTable()
  if not self._HouseInteriorTable then
    self._HouseInteriorTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTable)
  end
  return self._HouseInteriorTable
end

function s_CSM_RS_RealtyDetail:_GetGlobalEventModule()
  if not self.GlobalEventModule then
    self.GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  end
  return self.GlobalEventModule
end

return s_CSM_RS_RealtyDetail
