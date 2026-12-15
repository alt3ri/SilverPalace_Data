local c_UMG_Activity_Common_Title = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Activity_Common_Title:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CountdownController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Countdown)
  if not self.CountdownController then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_Title:OnInitialize() CountdownController is nil")
  end
end

function c_UMG_Activity_Common_Title:OnUnInitialize()
  self.CountdownController = nil
end

function c_UMG_Activity_Common_Title:OnShow()
end

function c_UMG_Activity_Common_Title:OnHidden()
end

function c_UMG_Activity_Common_Title:SetContentByActivityID(ActivityID, NextResetTime)
  ActivityID = tonumber(ActivityID)
  if not ActivityID or ActivityID <= 0 or 0 ~= ActivityID % 1 then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_Title:SetContentByActivityID Invalid ActivityID")
    return false
  end
  local ActivityRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_NewActivityTable, ActivityID)
  if not ActivityRow then
    _SP.Logger.LogCfgError("P_NewActivityTable", ActivityID, nil, "c_UMG_Activity_Common_Title:SetContentByActivityID Activity config is nil, ActivityID:%d", ActivityID)
    return false
  end
  local ActivityModule = self:GetOtherSubModule("Activity")
  local ActivityData = ActivityModule and ActivityModule:GetActivityData(ActivityID)
  if not ActivityData then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_Title:SetContentByActivityID Activity data is nil, ActivityID:%d", ActivityID)
    return false
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", ActivityRow.Name)
  local DescID = ActivityRow.Desc
  local bHasDescription = nil ~= DescID and 0 ~= DescID and "" ~= DescID
  if bHasDescription then
    self:SetWidgetLuaBindingLocalizedText("Text_Subtitle_Text", DescID)
  else
    self:SetWidgetLuaBindingValue("Text_Subtitle_Text", "")
  end
  self.WidgetBP.Text_Subtitle:SetVisibility(bHasDescription and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  if self.CountdownController then
    self.CountdownController:SetTime(ActivityData.StartTime, ActivityData.EndTime, NextResetTime)
  end
  return true
end

function c_UMG_Activity_Common_Title:SetContent(NameID, DescID, StartTime, EndTime, bHideSubtitle, NextResetTime)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", NameID)
  self:SetWidgetLuaBindingLocalizedText("Text_Subtitle_Text", DescID)
  self.WidgetBP.Text_Subtitle:SetVisibility(bHideSubtitle and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  if self.CountdownController then
    self.CountdownController:SetTime(StartTime, EndTime, NextResetTime)
  end
end

return c_UMG_Activity_Common_Title
