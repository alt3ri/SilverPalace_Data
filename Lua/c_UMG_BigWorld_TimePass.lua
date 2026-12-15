local c_UMG_BigWorld_TimePass = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigWorld_TimePass:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Time_Old = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Time_New = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TimePass = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("TimePass", 1000100015)
end

function c_UMG_BigWorld_TimePass:OnUnInitialize()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.AnimTimer = nil
end

function c_UMG_BigWorld_TimePass:OnCoreTick(deltaTime)
  if self.AnimTimer then
    self.AnimTimer:TickEvent(deltaTime)
  end
end

function c_UMG_BigWorld_TimePass:OnShow()
  self:UpdateWeatherIcon()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.AnimTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.AnimTimer:Bind(self, self.PlayAngleAnim)
  self.AnimTimer:Start(false, 1)
  self:StopAnimation("Angle")
end

function c_UMG_BigWorld_TimePass:UpdateWeatherIcon()
  local GameTimeControlUISystem = self:GetSubModuleSystem("GameTimeControlUI")
  local GameBigWorldTimeModule = GameTimeControlUISystem.GameBigWorldTimeModule
  if not GameBigWorldTimeModule then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:InitCurrentTime GameBigWorldTimeModule not found")
    return
  end
  local CurrentGamePeriod = GameBigWorldTimeModule:GetCurrentGameTimePeriod()
  local CurrentGameWeather = GameBigWorldTimeModule:GetCurrentGameWeather()
  local GameWeatherTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeather)
  if GameWeatherTable then
    for _, v in pairs(GameWeatherTable) do
      if v.PeriodID == CurrentGamePeriod and v.Weather_Type == CurrentGameWeather then
        GameTimeControlUISystem:SetIconAsync(v.Icon, self, self.WidgetBP, "Img_Weather")
        break
      end
    end
  end
end

function c_UMG_BigWorld_TimePass:PlayAngleAnim()
  self:PlayAnimation("Angle")
end

function c_UMG_BigWorld_TimePass:OnHidden()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function c_UMG_BigWorld_TimePass:SetGameTime(NewTime, PassTime)
  if nil == NewTime or nil == PassTime then
    _SP.Logger.LogWarn("c_UMG_BigWorld_TimePass:SetGameTime : Invalid passed game time")
    return
  end
  _SP.Logger.Log("c_UMG_BigWorld_TimePass:SetGameTime : NewTime=%q, , PassTime=%q", NewTime, PassTime)
  local NewTimeHour = NewTime // 60 % 24
  local NewTimeMinute = NewTime % 60
  local PassDay = NewTime // 1440
  local OldTime = NewTime - PassTime
  local OldTimeHour = OldTime // 60
  local OldTimeMinute = OldTime % 60
  local OldTimeStr_H = ""
  local OldTimeStr_M = ""
  if OldTimeHour < 10 then
    OldTimeStr_H = "0" .. OldTimeHour
  else
    OldTimeStr_H = tostring(OldTimeHour)
  end
  if OldTimeMinute < 10 then
    OldTimeStr_M = "0" .. OldTimeMinute
  else
    OldTimeStr_M = tostring(OldTimeMinute)
  end
  local OldTimeStr = OldTimeStr_H .. ":" .. OldTimeStr_M
  self:SetWidgetLuaBindingValue("Time_Old", OldTimeStr)
  local NewTimeStr_H = ""
  local NewTimeStr_M = ""
  if NewTimeHour < 10 then
    NewTimeStr_H = "0" .. NewTimeHour
  else
    NewTimeStr_H = tostring(NewTimeHour)
  end
  if NewTimeMinute < 10 then
    NewTimeStr_M = "0" .. NewTimeMinute
  else
    NewTimeStr_M = tostring(NewTimeMinute)
  end
  local NewTimeStr = NewTimeStr_H .. ":" .. NewTimeStr_M
  if 0 == PassDay then
    self:SetWidgetLuaBindingValue("Time_New", NewTimeStr)
  elseif 1 == PassDay then
    self:SetWidgetLuaBindingLocalizedText("Time_New", 1000100012, nil, NewTimeStr)
  else
    self:SetWidgetLuaBindingLocalizedText("Time_New", 1000100013, nil, PassDay, NewTimeStr)
  end
end

function c_UMG_BigWorld_TimePass:PassDay(NewTime, PassTime)
  local OldTime = NewTime - PassTime
  local PassDay = 0
  while OldTime <= 0 do
    PassDay = PassDay + 1
    OldTime = OldTime + 1440
  end
  return OldTime, PassDay
end

return c_UMG_BigWorld_TimePass
