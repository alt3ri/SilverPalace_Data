local c_UMG_HUD_Countdown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DigitToStr = {}
for i = 0, 99 do
  DigitToStr[i] = string.format("%02d", i)
end
local floor = math.floor

function c_UMG_HUD_Countdown:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CountdownSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TextCountdown_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextCountdown_Red_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Time = 0
  self.bInRed = false
  self.WidgetBinding.CountdownSwitcher_ActiveWidgetIndex = 0
  self.WidgetBinding.TextCountdown_Text = ""
  self.WidgetBinding.TextCountdown_Red_Text = ""
end

function c_UMG_HUD_Countdown:OnUnInitialize()
end

function c_UMG_HUD_Countdown:OnShow()
  self:SetTime(self.Time)
end

function c_UMG_HUD_Countdown:OnHidden()
end

function c_UMG_HUD_Countdown:TurnRed()
  if self.bInRed then
    return
  end
  self.bInRed = true
  self.WidgetBinding.CountdownSwitcher_ActiveWidgetIndex = 1
  self:PlayAnimation("Countdown_Red")
end

function c_UMG_HUD_Countdown:TurnWhite()
  if not self.bInRed then
    return
  end
  self.bInRed = false
  self.WidgetBinding.CountdownSwitcher_ActiveWidgetIndex = 0
  self:StopAnimation("Countdown_Red")
  self:StopAnimation("Countdown_Red_Loop")
end

local TempStrList = {
  1,
  ":",
  2,
  ".",
  3
}

function c_UMG_HUD_Countdown:SetTime(LastTime)
  self.Time = LastTime
  if not self.bIsShow then
    return
  end
  local TempVal = LastTime % 3600
  local m = floor(TempVal / 60)
  local s = floor(TempVal) % 60
  local ms = floor(LastTime * 100) % 100
  TempStrList[1] = DigitToStr[m]
  TempStrList[3] = DigitToStr[s]
  TempStrList[5] = DigitToStr[ms]
  local LastTimeStr = table.concat(TempStrList)
  self.WidgetBinding.TextCountdown_Red_Text = LastTimeStr
  self.WidgetBinding.TextCountdown_Text = LastTimeStr
end

function c_UMG_HUD_Countdown:Countdown_Red_OnAnimationEnd()
  self:PlayAnimation("Countdown_Red_Loop", 0, 0)
end

return c_UMG_HUD_Countdown
