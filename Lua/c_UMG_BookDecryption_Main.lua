local c_UMG_BookDecryption_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BookDecryption_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_PCOrPhone = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self:SetWidgetLuaBindingValue("Switcher_PCOrPhone", 0)
end

function c_UMG_BookDecryption_Main:OnUnInitialize()
end

function c_UMG_BookDecryption_Main:OnShow()
  self.ViewModel:OpenWidget("UMG_BookDecryption_Content")
end

function c_UMG_BookDecryption_Main:OnHidden()
  self.ViewModel:CloseWidget("UMG_BookDecryption_Content")
end

function c_UMG_BookDecryption_Main:Button_Close_OnClicked()
  local UMG_BookDecryption_Content = self.ViewModel:GetWidgetLuaObject("UMG_BookDecryption_Content")
  if not UMG_BookDecryption_Content then
    return
  end
  UMG_BookDecryption_Content:OnEndInspect()
end

function c_UMG_BookDecryption_Main:Button_Close_OnHover()
  local UMG_BookDecryption_Content = self.ViewModel:GetWidgetLuaObject("UMG_BookDecryption_Content")
  if UMG_BookDecryption_Content then
    UMG_BookDecryption_Content:ClearCursor()
  end
end

function c_UMG_BookDecryption_Main:Button_Close_OnUnHover()
  local UMG_BookDecryption_Content = self.ViewModel:GetWidgetLuaObject("UMG_BookDecryption_Content")
  if UMG_BookDecryption_Content and not UMG_BookDecryption_Content:CheckIfShowContent() then
    UMG_BookDecryption_Content:SetCursor()
    UMG_BookDecryption_Content:UpdateCursor()
  end
end

return c_UMG_BookDecryption_Main
