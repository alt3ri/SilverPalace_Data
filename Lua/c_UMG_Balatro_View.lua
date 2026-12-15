local c_UMG_Balatro_View = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_View:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
end

function c_UMG_Balatro_View:OnUnInitialize()
end

function c_UMG_Balatro_View:OnShow()
end

function c_UMG_Balatro_View:OnHidden()
end

function c_UMG_Balatro_View:BindEvent_Btn_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_Balatro_Run")
end

return c_UMG_Balatro_View
