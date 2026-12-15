local NearbyEstateContext = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/EstateContextBase")

function NearbyEstateContext:OnConstruct(Controller)
  self.Controller = Controller
  self.EntryBindIDs = {}
  self.HouseType = _SP.CommonEnumType.EnmHouseType.Surround
  self.MiddleName = "NearbyEstate"
  self.SlotName = "Slot_NearbyEstate"
  self.TopNavIndex = 3
end

function NearbyEstateContext:_BuildHeadInfoArgs(HouseID)
  return {
    InputHouseID = self.Controller.CurSurroundID
  }
end

function NearbyEstateContext:OnInit()
  local Controller = self.Controller
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_RS_Item_Attribute.UniFallView_Attr.BP_OnEntryInitialized, self, self.RefreshAttrList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_RS_Item_Require.UniFallView_Require.BP_OnEntryInitialized, self, self.RefreshRequireAttrList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_RS_Item_Attribute_1.UniFallView_Attr.BP_OnEntryInitialized, self, self.RefreshOwnedAttrList)
end

function NearbyEstateContext:OnShow()
  local Controller = self.Controller
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_RS_Show.Btn_Location, 1)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_RS_Show.Btn_Location)
end

function NearbyEstateContext:OnHidden()
  local Controller = self.Controller
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_RS_Show.Btn_Location)
end

function NearbyEstateContext:ShowNotPurchased(HouseID)
  local Controller = self.Controller
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  local IsEnoughMoney = Controller.HouseModule:IsSatisfyHouseBuyPrice(Controller.CurSurroundID)
  local IsEnoughCondition = Controller.HouseModule:IsSatisfyHouseBuyUnlockCondition(Controller.CurSurroundID)
  Controller:RenderNearbyPurchaseTipVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_Tip_Purchase:WBPSetState(1)
  if IsEnoughMoney and IsEnoughCondition then
    Controller:RenderNearbyPurchaseTipVisibility(UE.ESlateVisibility.Collapsed)
  elseif IsEnoughMoney then
    Controller:RenderNearbyPurchaseTipText(SubModuleConfig.TextID_InvestConditionNotEnough)
  elseif IsEnoughCondition then
    Controller:RenderNearbyPurchaseTipText(SubModuleConfig.TextID_CurrencyNotEnough)
  else
    Controller:RenderNearbyPurchaseTipText(SubModuleConfig.TextID_InvestCurrencyNotEnough)
  end
  Controller:_RefreshSWBtnNotpurchased("UMG_RS_Details_NearbyEstate", Controller.CurSurroundID)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_NearbyEstate, 1, false)
end

function NearbyEstateContext:ShowPurchased(HouseID)
  local Controller = self.Controller
  local CurIncome = Controller.HouseModule:GetSingleIncomePerMinute(Controller.CurSurroundID)
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  local MinuteText = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_PerMinute)
  Controller:RenderNearbyPurchasedEarnings("+" .. CurIncome .. MinuteText, SubModuleConfig.TextID_InvestmentIncome)
  Controller:RenderNearbyPurchasedAttrTitle(SubModuleConfig.TextID_AttrUp)
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, Controller.CurSurroundID)
  local OwnedAttrList = Controller.RealtyDetailSystem:FilterZeroAttr(HouseData and HouseData.Attribute or nil)
  Controller.NearbyEstateOwnedAttrList = OwnedAttrList
  Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_RS_Item_Attribute_1:SetVisibility(0 == #OwnedAttrList and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  Controller:SetEntryList(Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_RS_Item_Attribute_1.UniFallView_Attr, #OwnedAttrList)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_NearbyEstate, 2, false)
end

function NearbyEstateContext:RefreshAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.Controller.NearbyEstateAttrList[LuaIndex]
  self.Controller.RealtyDetailSystem:RefreshAttrList(self.Controller, AttrInfo, Widget, LuaIndex)
end

function NearbyEstateContext:RefreshRequireAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.Controller.NearbyEstateRequireList[LuaIndex]
  self.Controller.RealtyDetailSystem:RefreshRequireAttrList(self.Controller, AttrInfo, Widget, LuaIndex)
end

function NearbyEstateContext:RefreshOwnedAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.Controller.NearbyEstateOwnedAttrList and self.Controller.NearbyEstateOwnedAttrList[LuaIndex]
  self.Controller.RealtyDetailSystem:RefreshOwnedAttrList(self.Controller, AttrInfo, Widget, LuaIndex)
end

function NearbyEstateContext:RefreshTrackButtonText(ButtonText)
  self.Controller.WidgetBP.UMG_RS_Details_NearbyEstate.UMG_RS_Show.Btn_Location:WBPSetText(ButtonText)
end

return NearbyEstateContext
