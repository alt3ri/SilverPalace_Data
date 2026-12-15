local c_UMG_QTE_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QTE_Main:OnInitialize()
end

function c_UMG_QTE_Main:OnUnInitialize()
end

function c_UMG_QTE_Main:OnShow()
end

function c_UMG_QTE_Main:OnHidden()
end

function c_UMG_QTE_Main:SetData(WidgetName, SlotName)
  _SP.UIUtil.AddFullChildToCanvas(self.ViewModel:GetWidgetBlueprintObject(WidgetName), self.WidgetBP[SlotName])
  self.ViewModel:OpenWidget(WidgetName)
end

return c_UMG_QTE_Main
