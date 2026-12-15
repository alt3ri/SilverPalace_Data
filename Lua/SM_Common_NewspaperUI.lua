local SM_Common_NewspaperUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_NewspaperUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_NewspaperUI/SMC_Common_NewspaperUI"):New()
SM_Common_NewspaperUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_NewspaperUI/SL_Common_NewspaperUI"):New()
local POPUP_WIDGET_NAME = "UMG_NewsPaper_Popup"

function SM_Common_NewspaperUI:OnInitialize(MainModuleConfig)
end

function SM_Common_NewspaperUI:OnUnInitialize()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil ~= Newspaper and nil ~= Newspaper.EndComposition then
    Newspaper:EndComposition()
  end
end

function SM_Common_NewspaperUI:OpenNewspaperPopup(Data)
  local ViewModel = self:GetViewModel()
  if nil == ViewModel then
    _SP.Logger.LogWarn("[SM_Common_NewspaperUI:OpenNewspaperPopup] ViewModel is nil")
    return
  end
  local Popup = ViewModel:GetWidgetLuaObject(POPUP_WIDGET_NAME)
  if nil == Popup or nil == Popup.SetPopupData then
    _SP.Logger.LogWarn("[SM_Common_NewspaperUI:OpenNewspaperPopup] popup controller missing")
    return
  end
  Popup:SetPopupData(Data)
  self:OpenWidget(POPUP_WIDGET_NAME)
end

return SM_Common_NewspaperUI
