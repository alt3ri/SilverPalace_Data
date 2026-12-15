local c_UMG_StatusBar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StatusBar:OnInitialize()
end

function c_UMG_StatusBar:OnUnInitialize()
end

function c_UMG_StatusBar:AddBarWidget(Widget)
  self.WidgetBP.Overlay_Bar:AddChild(Widget)
end

return c_UMG_StatusBar
