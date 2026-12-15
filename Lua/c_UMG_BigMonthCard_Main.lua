local c_UMG_BigMonthCard_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_Main:OnInitialize()
end

function c_UMG_BigMonthCard_Main:OnUnInitialize()
end

function c_UMG_BigMonthCard_Main:OnShow()
end

function c_UMG_BigMonthCard_Main:OnHidden()
end

function c_UMG_BigMonthCard_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  local UMG_BigMonthCard_LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard")
  if UMG_BigMonthCard_LuaObject then
    UMG_BigMonthCard_LuaObject.bExitFromKey = true
    UMG_BigMonthCard_LuaObject:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
    return true
  end
  return false
end

return c_UMG_BigMonthCard_Main
