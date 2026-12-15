local c_UMG_RealEstate_Buy_House_Mian_Mobile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealEstate_Buy_House_Mian_Mobile:OnInitialize()
  self.BuyBtnBindEvents = {}
  self.HouseInfoWidgetSystem = self.ParentSubModule:GetSubModuleSystem("HouseInfoWidgetSystem")
  self.HouseModule = self:GetOtherSubModule("House")
  self:BindBtnEvents()
end

function c_UMG_RealEstate_Buy_House_Mian_Mobile:OnUnInitialize()
  self:UnBindBtnEvents()
end

function c_UMG_RealEstate_Buy_House_Mian_Mobile:OnShow()
  local PurchaseTxt = _SP.MultiLanguageManager:GetLanguageTransData(1920100013)
  self.WidgetBP.Txt_Purchase:SetText(_SP.RichTextUtil.TryRichTextConversation(PurchaseTxt))
  self.WidgetBP.Btn_Close_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.HandleKey_Btn_Mouse:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealEstate_Buy_House_Mian_Mobile:OnHidden()
end

function c_UMG_RealEstate_Buy_House_Mian_Mobile:BindBtnEvents()
  self:UnBindBtnEvents()
  local BuyBtn = self.WidgetBP.Btn_Buy_ClickArea
  self.BuyBtnBindEvents = {
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(BuyBtn.OnClicked, self, self.OnBtnClicked)
  }
end

function c_UMG_RealEstate_Buy_House_Mian_Mobile:UnBindBtnEvents()
  if _SP.SPUtil.CountTableNum(self.BuyBtnBindEvents) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BuyBtnBindEvents.OnBtnClicked)
  end
  self.BuyBtnBindEvents = nil
end

function c_UMG_RealEstate_Buy_House_Mian_Mobile:OnBtnClicked(DelegateID)
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseState = self.HouseInfoWidgetSystem:GetHouseState(HouseID)
  if HouseState == UE.ESPHouseItemState.ToBeOpened or HouseState == UE.ESPHouseItemState.Opening then
    return
  end
  local HouseBuyData = self.HouseInfoWidgetSystem:GetHouseBuyData()
  if not HouseBuyData then
    return
  end
  local HouseData = self.HouseModule:GetHouseV2Data(HouseID) or {}
  local EnoughCoin = self.HouseModule:IsSatisfyHouseBuyPrice(HouseID)
  local PopupModule = self:GetOtherSubModule("Popup")
  if not EnoughCoin then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Insufficient)
    if HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Central then
      PopupModule:ShowToastWidgetByID(1920100108)
    else
      PopupModule:ShowToastWidgetByID(1920100087)
    end
    return
  end
  self.HouseInfoWidgetSystem:StartBuyHouse(self.HouseInfoWidgetSystem:GetFocusOnHouseId())
end

return c_UMG_RealEstate_Buy_House_Mian_Mobile
