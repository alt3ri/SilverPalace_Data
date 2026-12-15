local c_UMG_Common_ToastArea = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ToastArea:OnInitialize()
  self.ViewModel:OpenWidget(self.WidgetName)
  local ToastWidget = self.ViewModel:GetWidgetBlueprintObject("UMG_Common_Toast")
  if ToastWidget then
    self.WidgetBP.NamedSlot_Toast:AddChild(ToastWidget)
  end
end

function c_UMG_Common_ToastArea:OnUnInitialize()
end

function c_UMG_Common_ToastArea:OnShow()
end

function c_UMG_Common_ToastArea:OnHidden()
end

return c_UMG_Common_ToastArea
