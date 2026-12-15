local SM_Common_MonthCardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_MonthCardUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MonthCardUI/SMC_Common_MonthCardUI"):New()
SM_Common_MonthCardUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MonthCardUI/SL_Common_MonthCardUI"):New()

function SM_Common_MonthCardUI:OnConstruct(MainModuleConfig)
end

function SM_Common_MonthCardUI:OnInitialize(MainModuleConfig)
end

function SM_Common_MonthCardUI:OnUnInitialize()
end

function SM_Common_MonthCardUI:SetMonthCardRewardUIShow(bShow)
  if bShow then
    _SP.Logger.Log("SM_Common_MonthCardUI:SetMonthCardRewardUIShow true")
    self:OpenWidget("UMG_MonthCard_ClaimPopup_MallUI")
  else
    _SP.Logger.Log("SM_Common_MonthCardUI:SetMonthCardRewardUIShow false")
    self:CloseWidget("UMG_MonthCard_ClaimPopup_MallUI")
  end
end

function SM_Common_MonthCardUI:OnClickCloseMonthCardMainUI()
  local MainUI_Lua = self:GetViewModel():GetWidgetLuaObject("MonthCard_Main")
  if not MainUI_Lua then
    _SP.Logger.LogWarn(string.format("SM_Common_MonthCardUI:MarkMonthCardMainUIShow() GetWidgetLuaObject MonthCard_Main failed"))
    return
  end
  MainUI_Lua:OnClickCloseMonthCardMainUI()
end

function SM_Common_MonthCardUI:MakeSureCloseMonthCardMainUI()
  local MainUI_Lua = self:GetViewModel():GetWidgetLuaObject("MonthCard_Main")
  if not MainUI_Lua then
    _SP.Logger.LogWarn(string.format("SM_Common_MonthCardUI:MakeSureCloseMonthCardMainUI() GetWidgetLuaObject MonthCard_Main failed"))
    return
  end
  MainUI_Lua:EndAnimOutEvent()
end

function SM_Common_MonthCardUI:MarkMonthCardMainUIShow(bShow, SubStoreId)
  local MainUI_Lua = self:GetViewModel():GetWidgetLuaObject("MonthCard_Main")
  if not MainUI_Lua then
    _SP.Logger.LogWarn(string.format("SM_Common_MonthCardUI:MarkMonthCardMainUIShow() GetWidgetLuaObject MonthCard_Main failed"))
    return
  end
  if bShow then
    _SP.Logger.Log("SM_Common_MonthCardUI:MarkMonthCardMainUIShow true")
    MainUI_Lua:Init(SubStoreId)
  else
    _SP.Logger.Log("SM_Common_MonthCardUI:MarkMonthCardMainUIShow true")
    MainUI_Lua:UnInit()
  end
end

function SM_Common_MonthCardUI:SetMonthCardRulesUIShow(bShow)
  local SysMonthCardUI = self:GetSubModuleSystem("MonthCardUI")
  if not SysMonthCardUI then
    return
  end
  if bShow then
    SysMonthCardUI:OnRulesPopupSystemEnter()
  else
    SysMonthCardUI:OnPopupSystemExit()
  end
end

return SM_Common_MonthCardUI
