local c_UMG_ConfirmAndPauseUI_TimeSlot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_TimeSlot:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Overlay_Time_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.ConfirmAndPauseUISystem = self:GetSubModuleSystem("ConfirmAndPauseUI")
end

function c_UMG_ConfirmAndPauseUI_TimeSlot:OnUnInitialize()
end

function c_UMG_ConfirmAndPauseUI_TimeSlot:OnShow()
  local GetRemainingTimeInSeconds = self:GetRemainingTimeInSeconds()
  if 0 == GetRemainingTimeInSeconds then
    self.WidgetBinding.Overlay_Time_Visibility = UE.ESlateVisibility.Hidden
  else
    self.WidgetBinding.Overlay_Time_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:SetCountdownText(self:GetRemainingTimeInSeconds())
  end
end

function c_UMG_ConfirmAndPauseUI_TimeSlot:OnHidden()
end

function c_UMG_ConfirmAndPauseUI_TimeSlot:GetRemainingTimeInSeconds()
  if self.ConfirmAndPauseUISystem:GetPauseType() == _SP.DataManager.DataEnumTypeConfig.PauseType.WantedPoster then
    local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
    if WantedPosterGameplayModule then
      local RemainingTime = WantedPosterGameplayModule:GetRemainingTime()
      if RemainingTime and RemainingTime > 0 then
        return RemainingTime
      else
        RemainingTime = WantedPosterGameplayModule:GetEndlessRemainTime()
        if RemainingTime and RemainingTime > 0 then
          return RemainingTime
        end
      end
    end
  end
  return 0
end

function c_UMG_ConfirmAndPauseUI_TimeSlot:SetCountdownText(Seconds)
  Seconds = Seconds or 0
  local TempVal = Seconds % 3600
  local m = math.floor(TempVal / 60)
  local s = math.floor(TempVal % 60)
  local ms = math.floor(Seconds * 100 % 100)
  local CountdownText = string.format("%02d:%02d:%02d", m, s, ms)
  self:SetWidgetLuaBindingValue("Text_Time_Text", CountdownText)
end

return c_UMG_ConfirmAndPauseUI_TimeSlot
