local c_UMG_Track_Countdown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Track_Countdown:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WarningTime = 5
end

function c_UMG_Track_Countdown:OnUnInitialize()
end

function c_UMG_Track_Countdown:OnShow()
  self:StopAnimation("Countdown_Red_Loop")
  self:PlayAnimation("Common_In")
  self.Time_RedMark = false
end

function c_UMG_Track_Countdown:OnHidden()
  self:PlayAnimation("Common_Out")
end

function c_UMG_Track_Countdown:SetLostTargetCountDownTime(RemainTime)
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1760100004)
  self:SetWidgetLuaBindingLocalizedText("Txt_Time_Text", 1760100005, nil, string.format("%.2f", RemainTime))
  if RemainTime <= self.WarningTime and not self.Time_RedMark then
    self.Time_RedMark = true
    self:PlayAnimation("Countdown_Red_Loop", 0, 0)
  end
end

return c_UMG_Track_Countdown
