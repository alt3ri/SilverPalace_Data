local c_UMG_House_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_House_Main:OnInitialize()
  self.ClosePanelBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Top.UMG_Common_Close_Btn.Close_Btn.OnClicked, self, self.ClosePanel)
  self.PopupModule = self:GetOtherSubModule("Popup")
end

function c_UMG_House_Main:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.ClosePanelBind)
end

function c_UMG_House_Main:OnShow()
  self:OnShowSta()
  self:InitTop()
  self:ShowStaticText()
  self.UMG_House_Main_Panel = self.ViewModel:GetWidgetBlueprintObject("UMG_House_Main_Panel")
  self.WidgetBP.PC_View:AddChild(self.UMG_House_Main_Panel)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(self.UMG_House_Main_Panel)
  Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self.ViewModel:OpenWidget("UMG_House_Main_Panel")
  self:CreateCurrencyWidget()
end

function c_UMG_House_Main:ClosePanel()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_House_Main:CreateCurrencyWidget()
  if self.PopupModule then
    self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowSta)
  else
    _SP.Logger.LogError("c_UMG_BW_WPUI_Up_Tab:OnShow popup is nil")
  end
end

function c_UMG_House_Main:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_House_Main:OnShowSta()
  if self.PopupModule then
    local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag("UMG_Common_CurrencyList")
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
    UMG_Common_CurrencyList.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local currencyTypeList = {}
    currencyTypeList[1] = _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
    currencyTypeList[2] = _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins
    UMG_Common_CurrencyList:OnShowListCurrency(currencyTypeList)
  end
end

function c_UMG_House_Main:OnHidden()
  self:ClearCurrencyWidget()
end

function c_UMG_House_Main:ShowStaticText()
  self.WidgetBP.UMG_Common_Top.UMG_Common_Title.Title_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100015))
end

function c_UMG_House_Main:InitTop()
  local SystemIconPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_house.icon_title_house"
  local SystemTextIconPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_house_text.icon_title_house_text"
  self.SystemIconLoadDelegateId = _SP.LoadManager:AsyncLoadAsset(SystemIconPath, self, self.OnSystemIconLoad, {}, "BigWorld")
  self.SystemTextIconLoadDelegateId = _SP.LoadManager:AsyncLoadAsset(SystemTextIconPath, self, self.OnSystemIconLoad, {}, "BigWorld")
end

function c_UMG_House_Main:OnSystemIconLoad(DelegateID, Object, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_House_Main:OnSystemIconLoad load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
  elseif nil == Object then
    _SP.Logger.LogError("c_UMG_House_Main:OnSystemIconLoad Object is nil, DelegateID=%s", tostring(DelegateID))
  end
  if self.SystemIconLoadDelegateId and DelegateID == self.SystemIconLoadDelegateId then
    if nil ~= Object then
      self.WidgetBP.UMG_Common_Top.UMG_Common_Title.Title_Icon:SetBrushFromTexture(Object)
    end
    _SP.LoadManager:ReleaseLoadHandle(self.SystemIconLoadDelegateId)
    self.SystemIconLoadDelegateId = nil
  elseif self.SystemTextIconLoadDelegateId and DelegateID == self.SystemTextIconLoadDelegateId then
    if nil ~= Object then
      self.WidgetBP.UMG_Common_Top.UMG_Common_Title.Title_Img:SetBrushFromTexture(Object)
    end
    _SP.LoadManager:ReleaseLoadHandle(self.SystemTextIconLoadDelegateId)
    self.SystemTextIconLoadDelegateId = nil
  end
end

return c_UMG_House_Main
