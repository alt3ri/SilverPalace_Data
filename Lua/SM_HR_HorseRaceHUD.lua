local SM_HR_HorseRaceHUD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_HR_HorseRaceHUD.SubModuleConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceHUD/SMC_HR_HorseRaceHUD"):New()
SM_HR_HorseRaceHUD.SystemListConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRaceHUD/SL_HR_HorseRaceHUD"):New()

function SM_HR_HorseRaceHUD:OnConstruct()
  self.OnHorseRaceSprintChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHorseRaceDriftChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_HR_HorseRaceHUD:OnInitialize(MainModuleConfig)
  self.HorseRaceGameplayModule = self:GetOtherSubModule("HorseRaceGameplay")
  self.bPlayStartAnimation = false
  local FunctionHandleParams = {
    {
      SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceHUD_RankList,
      WidgetName = "UMG_HorseRace_Time_Player"
    },
    {
      SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceHUD_StaminaBar,
      WidgetName = "UMG_HorseRace_Speed"
    },
    {
      SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceHUD_PlayerInfo,
      WidgetName = "UMG_HorseRace_Time_Lap"
    },
    {
      SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceHUD_Jump,
      WidgetName = "UMG_HorseRace_Jump"
    }
  }
  for _, FunctionHandleParam in pairs(FunctionHandleParams) do
    self:InitializeSystemFunctionHandle(FunctionHandleParam)
  end
end

function SM_HR_HorseRaceHUD:OnUnInitialize()
end

function SM_HR_HorseRaceHUD:PlayStartAnimation()
  self.bPlayStartAnimation = true
  local HorseRaceHudSystem = self:GetSubModuleSystem("HorseRaceHUD")
  if HorseRaceHudSystem then
    HorseRaceHudSystem:InitData()
    HorseRaceHudSystem.MultiDelegate_InitDataFinish:Broadcast()
  end
end

function SM_HR_HorseRaceHUD:OnSystemFunctionActive(Params, SystemFunctionType)
  if self.bPlayStartAnimation then
    self:GetViewModel():OpenWidget("UMG_HorseRace_Start")
    self.bPlayStartAnimation = false
  end
  if self:CheckShouldOpenUI(SystemFunctionType) then
    local Proxy = self:GetSystemFunctionHandleProxy(SystemFunctionType)
    if nil == Proxy then
      return
    end
    Proxy:OpenWidget(self, Proxy.FunctionHandleParam)
  else
    local Proxy = self:GetSystemFunctionHandleProxy(SystemFunctionType)
    if nil == Proxy then
      return
    end
    Proxy:OnSystemFunctionActiveFinish()
  end
end

function SM_HR_HorseRaceHUD:CheckShouldOpenUI(SystemFunctionType)
  if not self.HorseRaceGameplayModule then
    return false
  end
  local TrackID = self.HorseRaceGameplayModule:GetTrackID()
  local CurTrackInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack, TrackID)
  if not CurTrackInfo or not CurTrackInfo.TrackType then
    return false
  end
  if CurTrackInfo.TrackType == _SP.DataManager.DataEnumTypeConfig.ETrackType.Task and (SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceHUD_RankList or SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceHUD_PlayerInfo) then
    return false
  end
  return true
end

function SM_HR_HorseRaceHUD:ConvertSecondsToHorseRaceTimeStr(InMilliSeconds)
  if type(InMilliSeconds) ~= "number" or InMilliSeconds < 0 then
    _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement:ConvertSecondsToHorseRaceTimeStr Param is not number")
    return "--:--:---"
  end
  local TempVal = InMilliSeconds / 1000
  local m = math.floor(TempVal / 60)
  local s = math.floor(TempVal % 60)
  local ms = math.floor(InMilliSeconds % 1000)
  return string.format("%02d:%02d.%03d", m, s, ms)
end

function SM_HR_HorseRaceHUD:RegisterOnHorseRaceSprintChanged(LuaObject, Callback, ...)
  return self.OnHorseRaceSprintChanged:Register(LuaObject, Callback, ...)
end

function SM_HR_HorseRaceHUD:UnRegisterOnHorseRaceSprintChanged(Handle)
  self.OnHorseRaceSprintChanged:UnRegister(Handle)
end

function SM_HR_HorseRaceHUD:RegisterOnHorseRaceDriftChanged(LuaObject, Callback, ...)
  return self.OnHorseRaceDriftChanged:Register(LuaObject, Callback, ...)
end

function SM_HR_HorseRaceHUD:UnRegisterOnHorseRaceDriftChanged(Handle)
  self.OnHorseRaceDriftChanged:UnRegister(Handle)
end

return SM_HR_HorseRaceHUD
