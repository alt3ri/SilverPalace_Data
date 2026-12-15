local c_UMG_Login_LimitAge = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Login_LimitAge:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LimitAgeTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitAgeContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitAgeButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("LimitAgeTitle", 1010000074)
  self:SetWidgetLuaBindingLocalizedText("LimitAgeContent", 1010000075)
  self:SetWidgetLuaBindingLocalizedText("LimitAgeButtonConfirm", 1000100044)
end

function c_UMG_Login_LimitAge:OnUnInitialize()
end

function c_UMG_Login_LimitAge:OnShow()
  local BtnRefuse = self.WidgetBP and self.WidgetBP.Btn_refuse
  if BtnRefuse then
    BtnRefuse:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Login_LimitAge:OnHidden()
end

function c_UMG_Login_LimitAge:OnClickConfirm()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Login_LimitAge:BindEvent_Btn_AnnouncementConfirm_ButtonClickedEvent()
  self:OnClickConfirm()
end

return c_UMG_Login_LimitAge
