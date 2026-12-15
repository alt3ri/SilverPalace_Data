local c_UMG_Common_Countdown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local OneDayTime = 86400
local OneHourTime = 3600
local OneMinTime = 60
local LanguageID = {
  NoTimeLimit = 1030000221,
  NotStarted = 1030000301,
  Ended = 1030000302,
  Ending = 1030000303,
  CyclePending = 1030000606,
  CycleRemain = 1030000605
}
local CountdownIconPath = "/Game/UI/Common/Atlas/Sprites/Common/Icon/S/T_Common_Icon_S_Countdown.T_Common_Icon_S_Countdown"
local CycleCountdownIconPath = "/Game/UI/Common/Atlas/Sprites/Common/Icon/S/T_Common_Icon_S_CycleCountdown.T_Common_Icon_S_CycleCountdown"

function c_UMG_Common_Countdown:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Time_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Time_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.StartTime = 0
  self.EndTime = 0
  self.RefreshCountdown = 0
  self.RefreshTimer = nil
  self.CoreTickHandle = nil
  self.CountdownColor = nil
  self.NextResetTime = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Common_Countdown:OnUnInitialize()
  self:_StopTimer()
  self.CountdownColor = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Common_Countdown:SetTime(StartTime, EndTime, NextResetTime)
  self.StartTime = tonumber(StartTime) or 0
  self.EndTime = tonumber(EndTime) or 0
  self.NextResetTime = tonumber(NextResetTime) or nil
  self:_RefreshIcon()
  self:_Refresh()
  self:_RefreshTimerState()
end

function c_UMG_Common_Countdown:Stop()
  self:_StopTimer()
end

function c_UMG_Common_Countdown:OnCoreTick(DeltaTime)
  if self.RefreshTimer and self.RefreshTimer:IsStart() then
    self.RefreshTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Common_Countdown:_OnTimer()
  self.RefreshCountdown = self.RefreshCountdown - 1
  if self.RefreshCountdown <= 0 then
    self:_Refresh()
    self:_RefreshTimerState()
  end
end

function c_UMG_Common_Countdown:_StartTimer(Interval)
  Interval = tonumber(Interval) or 1
  if self.RefreshTimer and self.RefreshTimer:IsStart() then
    if self.RefreshTimer.Time == Interval then
      return
    end
    self:_StopTimer()
  end
  self.RefreshTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.RefreshTimer:Bind(self, self._OnTimer)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.RefreshTimer:Start(true, Interval)
end

function c_UMG_Common_Countdown:_StopTimer()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.RefreshTimer then
    self.RefreshTimer:UnBind()
    self.RefreshTimer = nil
  end
end

function c_UMG_Common_Countdown:_RefreshTimerState()
  if self:_NeedRefresh(self:_GetServerTime()) then
    local Interval = self.RefreshTimer and self.RefreshTimer.Time or 1
    self:_StartTimer(Interval)
  else
    self:_StopTimer()
  end
end

function c_UMG_Common_Countdown:_NeedRefresh(CurrTime)
  if self.NextResetTime then
    return self.NextResetTime > 0 and CurrTime > 0 and CurrTime < self.NextResetTime
  end
  return self.EndTime > 0 and CurrTime > 0 and CurrTime < self.EndTime
end

function c_UMG_Common_Countdown:_Refresh()
  local CurrTime = self:_GetServerTime()
  local TimeStr, NextInterval = self:_BuildTimeStr(CurrTime)
  self:_SetTimeText(TimeStr)
  self:_ApplyCountdownColor(CurrTime)
  self.RefreshCountdown = NextInterval
  if 1 == NextInterval then
    self:_StartTimer(0.5)
  else
    self:_StartTimer(1)
  end
end

function c_UMG_Common_Countdown:_BuildTimeStr(CurrTime)
  if self.NextResetTime then
    return self:_BuildCycleTimeStr(CurrTime)
  end
  if CurrTime <= 0 or self.EndTime <= 0 then
    return _SP.MultiLanguageManager:GetLanguageTransData(LanguageID.NoTimeLimit), 0
  end
  if self.StartTime > 0 and CurrTime < self.StartTime then
    return _SP.MultiLanguageManager:GetLanguageTransData(LanguageID.NotStarted), self.StartTime - CurrTime
  end
  if CurrTime >= self.EndTime then
    return _SP.MultiLanguageManager:GetLanguageTransData(LanguageID.Ended), 0
  end
  local DiffSeconds = self.EndTime - CurrTime
  local Days = math.floor(DiffSeconds / OneDayTime)
  local Hours = math.floor(DiffSeconds % OneDayTime / OneHourTime)
  local Minutes = math.floor(DiffSeconds % OneHourTime / OneMinTime)
  local Seconds = DiffSeconds % OneMinTime
  local TimeStr, NextInterval
  if Days > 0 then
    TimeStr = string.format("<Time d=%d h=%d></Time>", Days, Hours)
    NextInterval = DiffSeconds % OneHourTime
  elseif Hours > 0 then
    TimeStr = string.format("<Time h=%d m=%d></Time>", Hours, Minutes)
    NextInterval = DiffSeconds % OneMinTime
  elseif Minutes > 0 then
    TimeStr = string.format("<Time m=%d s=%d></Time>", Minutes, Seconds)
    NextInterval = 1
  else
    TimeStr = _SP.MultiLanguageManager:GetLanguageTransData(LanguageID.Ending)
    NextInterval = 1
  end
  return _SP.RichTextUtil.TryRichTextConversation(TimeStr), NextInterval
end

function c_UMG_Common_Countdown:_BuildCycleTimeStr(CurrTime)
  if not (not (CurrTime <= 0) and self.NextResetTime) or self.NextResetTime <= 0 then
    return _SP.MultiLanguageManager:GetLanguageTransData(LanguageID.NoTimeLimit), 0
  end
  local DiffSeconds = math.max(0, self.NextResetTime - CurrTime)
  if DiffSeconds < OneMinTime then
    return _SP.MultiLanguageManager:GetLanguageTransData(LanguageID.CyclePending), 1
  end
  local Days = math.floor(DiffSeconds / OneDayTime)
  local Hours = math.floor(DiffSeconds % OneDayTime / OneHourTime)
  local Minutes = math.floor(DiffSeconds % OneHourTime / OneMinTime)
  local Seconds = DiffSeconds % OneMinTime
  local TimeStr, NextInterval
  if Days > 0 then
    TimeStr = string.format("<Time d=%d h=%d></Time>", Days, Hours)
    NextInterval = DiffSeconds % OneHourTime
  elseif Hours > 0 then
    TimeStr = string.format("<Time h=%d m=%d></Time>", Hours, Minutes)
    NextInterval = DiffSeconds % OneMinTime
  else
    TimeStr = string.format("<Time m=%d s=%d></Time>", Minutes, Seconds)
    NextInterval = 1
  end
  local Content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(LanguageID.CycleRemain), _SP.RichTextUtil.TryRichTextConversation(TimeStr))
  return Content, NextInterval
end

function c_UMG_Common_Countdown:_SetTimeText(Text)
  if self.WidgetBP and self.WidgetBP.Txt_Time then
    self.WidgetBinding.Txt_Time_Text = Text
    self:SetWidgetLuaBindingValue("Txt_Time_Text", Text)
  end
end

function c_UMG_Common_Countdown:_ApplyCountdownColor(CurrTime)
  local CountdownWidget = self.WidgetBP
  if not CountdownWidget or not CountdownWidget.Txt_Time then
    return
  end
  local ColorConfig = self:_GetCountdownColorConfig()
  if not ColorConfig then
    return
  end
  local linearColor
  if self.EndTime <= 0 then
    linearColor = _SP.UIUtil.HexToFLinearColor(ColorConfig.Default)
  else
    local TargetTime = self.NextResetTime or self.EndTime
    local DiffSeconds = CurrTime > 0 and math.max(0, TargetTime - CurrTime) or 0
    if DiffSeconds < OneHourTime then
      linearColor = _SP.UIUtil.HexToFLinearColor(ColorConfig.LessThanOneHour)
    else
      linearColor = _SP.UIUtil.HexToFLinearColor(ColorConfig.Normal)
    end
  end
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = linearColor
  CountdownWidget.Txt_Time:SetDefaultColorAndOpacity(SlateColor)
  self.WidgetBinding.Img_Time_ColorAndOpacity = linearColor
end

function c_UMG_Common_Countdown:_GetCountdownColorConfig()
  if self.CountdownColor then
    return self.CountdownColor
  end
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.CountdownColor = PlatformUIModule:GetActivityTitleCountdownColor()
  end
  return self.CountdownColor
end

function c_UMG_Common_Countdown:_GetServerTime()
  return _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or 0
end

function c_UMG_Common_Countdown:_RefreshIcon()
  local IconPath = self.NextResetTime and CycleCountdownIconPath or CountdownIconPath
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon)
end

function c_UMG_Common_Countdown:OnLoadIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_Time_SetBrushFromTexture", Texture)
end

return c_UMG_Common_Countdown
