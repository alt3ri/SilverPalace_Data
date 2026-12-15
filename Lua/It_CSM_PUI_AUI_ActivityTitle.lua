local It_CSM_PUI_AUI_ActivityTitle = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_AUI_ActivityTitle:OnConstruct_Extend()
  self.CountdownController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Countdown)
  if not self.CountdownController then
    _SP.Logger.LogWarn("It_CSM_PUI_AUI_ActivityTitle:OnConstruct_Extend() CountdownController is nil")
  end
end

function It_CSM_PUI_AUI_ActivityTitle:OnDestruct_Extend()
end

function It_CSM_PUI_AUI_ActivityTitle:SetContent(NameID, DescID, StartTime, EndTime, bHideSubtitle, NextResetTime)
  self.WidgetBP.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(NameID))
  self.WidgetBP.Text_Subtitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(DescID))
  self.WidgetBP.Text_Subtitle:SetVisibility(bHideSubtitle and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  if self.CountdownController then
    self.CountdownController:SetTime(StartTime, EndTime, NextResetTime)
  end
end

return It_CSM_PUI_AUI_ActivityTitle
