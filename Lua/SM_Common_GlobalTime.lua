local SM_Common_GlobalTime = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GlobalTime.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GlobalTime/SMC_Common_GlobalTime"):New()
SM_Common_GlobalTime.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GlobalTime/SL_Common_GlobalTime"):New()

function SM_Common_GlobalTime:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("GlobalTime:OnInitialize")
end

function SM_Common_GlobalTime:NeedAutoTickSystem()
  return true
end

function SM_Common_GlobalTime:OnUnInitialize()
  _SP.Logger.Log("GlobalTime:OnUnInitialize")
end

function SM_Common_GlobalTime:RequestGlobalTimeDilation(Type, Duration, DilationValue, LuaObj)
  if 1 ~= Type and 2 ~= Type then
    _SP.Logger.LogError("RequestGlobalTimeDilation Type Error " .. tostring(LuaObj.SubSystemName))
    return
  end
  local TimeDilationKey = self.SubSystems.GlobalTimeSystem:RequestGlobalTimeDilation(Type, Duration, DilationValue)
  _SP.Logger.Log("GlobalTime:RequestGlobalTimeDilation " .. tostring(Type) .. " Duration:" .. Duration .. " DilationValue:" .. DilationValue .. " LuaObj:" .. tostring(LuaObj.SubSystemName) .. " TimeDilationKey:" .. TimeDilationKey)
  return TimeDilationKey
end

function SM_Common_GlobalTime:RequestCancelGlobalTimeDilation(TimeDilationKey, LuaObj)
  _SP.Logger.Log("GlobalTime:RequestCancelGlobalTimeDilation LuaObj:" .. tostring(LuaObj.SubSystemName) .. " TimeDilationKey:" .. TimeDilationKey)
  self.SubSystems.GlobalTimeSystem:RequestCancelGlobalTimeDilation(TimeDilationKey)
end

function SM_Common_GlobalTime:RegisterCoreTickFunction(Type, LuaObj, CallbackFunction)
  if 1 ~= Type and 2 ~= Type then
    _SP.Logger.LogError("RegisterCoreTickFunction Type Error " .. tostring(LuaObj.SubSystemName))
    return
  end
  local Handle = self.SubSystems.GlobalTimeSystem:RegisterCoreTickFunction(Type, LuaObj, CallbackFunction)
  _SP.Logger.Log("GlobalTime:RegisterCoreTickFunction " .. tostring(Type) .. " LuaObj:" .. tostring(LuaObj.SubSystemName) .. " Handle:" .. Handle)
  return Handle
end

function SM_Common_GlobalTime:UnRegisterCoreTickFunction(Handle, LuaObj)
  _SP.Logger.Log("GlobalTime:UnRegisterCoreTickFunction LuaObj:" .. tostring(LuaObj.SubSystemName) .. " Handle:" .. Handle)
  self.SubSystems.GlobalTimeSystem:UnRegisterCoreTickFunction(Handle)
end

function SM_Common_GlobalTime:QueryFixedDilationValue(DilationType)
  return self.SubSystems.GlobalTimeSystem:QueryFixedDilationValue(DilationType)
end

function SM_Common_GlobalTime:QueryCurrentDilationValue()
  return self.SubSystems.GlobalTimeSystem:QueryCurrentDilationValue()
end

function SM_Common_GlobalTime:GetSPGameTimeInSeconds()
  return self.SubSystems.GlobalTimeSystem:GetSPGameTimeInSeconds()
end

function SM_Common_GlobalTime:GetSPServerGameTimeInSeconds()
  return self.SubSystems.GlobalTimeSystem:GetSPServerGameTimeInSeconds()
end

function SM_Common_GlobalTime:RequestGamePause()
  return self.SubSystems.GlobalTimeSystem:RequestGamePause()
end

function SM_Common_GlobalTime:CancelGamePause()
  return self.SubSystems.GlobalTimeSystem:CancelGamePause()
end

function SM_Common_GlobalTime:IsGamePaused()
  return self.SubSystems.GlobalTimeSystem:IsGamePaused()
end

return SM_Common_GlobalTime
