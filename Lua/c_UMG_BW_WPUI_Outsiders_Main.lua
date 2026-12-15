local c_UMG_BW_WPUI_Outsiders_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Outsiders_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_WantedName = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WPUISystem = self:GetSubModuleSystem("WantedPosterEnterUI")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.CurrencyCreateHandle = nil
end

function c_UMG_BW_WPUI_Outsiders_Main:OnUnInitialize()
end

function c_UMG_BW_WPUI_Outsiders_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("Text_WantedName", 1910000052)
  local WPE_Content = "UMG_BW_WPUI_Content"
  local WPE_Content_LuaObject = self.ViewModel:GetWidgetLuaObject(WPE_Content)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.NSlot_PC_Content, self.WidgetBP, self.ControllerID, WPE_Content_LuaObject.WidgetBP, WPE_Content_LuaObject.ControllerID)
  self.WidgetBP.NSlot_PC_Content:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.ViewModel:OpenWidget(WPE_Content)
  if self.WPUISystem:IsWPHasNewSub() then
    local WPE_Tips = "UMG_BW_WPUI_Tips"
    local WPE_Tips_LuaObject = self.ViewModel:GetWidgetLuaObject(WPE_Tips)
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.NSlot_PC_Tips, self.WidgetBP, self.ControllerID, WPE_Tips_LuaObject.WidgetBP, WPE_Tips_LuaObject.ControllerID)
    self.WidgetBP.NSlot_PC_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.ViewModel:OpenWidget(WPE_Tips)
  end
  self:CreateCurrencyWidget()
  self:AddOperation()
end

function c_UMG_BW_WPUI_Outsiders_Main:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  self:ClearCurrencyWidget()
  self:RemoveOperation()
end

function c_UMG_BW_WPUI_Outsiders_Main:OnShowCurrencyWidget()
  local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Overlay_CurrencyList_1, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  UMG_Common_CurrencyList:OnShowRuleBtn("WantedPoster")
  UMG_Common_CurrencyList.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_WPUI_Outsiders_Main:CreateCurrencyWidget()
  if self.PopupModule then
    self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_BW_WPUI_Outsiders_Main:OnShow popup is nil")
  end
end

function c_UMG_BW_WPUI_Outsiders_Main:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_BW_WPUI_Outsiders_Main:Close_Btn_OnButtonClicked()
  self.WPUISystem:Exit()
end

function c_UMG_BW_WPUI_Outsiders_Main:Button_Tips_OnButtonClicked()
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo("WantedPoster")
  end
end

function c_UMG_BW_WPUI_Outsiders_Main:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_WPUI_Outsiders_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.PCMain_Slot:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1080100013},
    {DescID = 1080100011}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_BW_WPUI_Outsiders_Main:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_BW_WPUI_Outsiders_Main
