local c_UMG_Mail_Toast = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Mail_Toast:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_ToastTips = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_Mail_Toast:OnUnInitialize()
end

function c_UMG_Mail_Toast:OnShow()
  local args = {
    WidgetBP = self.WidgetBP.UMG_Common_Toast,
    AnimationName = "Common_In"
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_Mail_Toast:OnHidden()
  local args = {
    WidgetBP = self.WidgetBP.UMG_Common_Toast,
    AnimationName = "Common_Out"
  }
  self:PlayUserWidgetAnimation(args)
end

return c_UMG_Mail_Toast
