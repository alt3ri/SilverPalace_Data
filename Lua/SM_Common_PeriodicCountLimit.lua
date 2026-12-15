local SM_Common_PeriodicCountLimit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PeriodicCountLimit.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PeriodicCountLimit/SMC_Common_PeriodicCountLimit"):New()
SM_Common_PeriodicCountLimit.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PeriodicCountLimit/SL_Common_PeriodicCountLimit"):New()

function SM_Common_PeriodicCountLimit:OnConstruct(MainModuleConfig)
  self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("PeriodicCountLimit")
  self.LimitDataSystem = self:GetSubModuleSystem("LimitData")
end

function SM_Common_PeriodicCountLimit:OnInitialize(MainModuleConfig)
end

function SM_Common_PeriodicCountLimit:OnUnInitialize()
  self.TempTablePool:Clear(not self:GetEnableDebug())
end

function SM_Common_PeriodicCountLimit:GetLimitGroupTable(try)
  return self.LimitDataSystem:GetLimitGroupTable(try)
end

function SM_Common_PeriodicCountLimit:GetLimitGroupConfig(limit_group_id, try)
  return self.LimitDataSystem:GetLimitGroupConfig(limit_group_id, try)
end

function SM_Common_PeriodicCountLimit:GetMaxCount(limit_group_id, try)
  return self.LimitDataSystem:GetMaxCount(limit_group_id, try)
end

function SM_Common_PeriodicCountLimit:GetCurrentCountMap()
  return self.LimitDataSystem:GetCurrentCountMap()
end

function SM_Common_PeriodicCountLimit:GetCurrentCount(limit_group_id)
  return self.LimitDataSystem:GetCurrentCount(limit_group_id)
end

function SM_Common_PeriodicCountLimit:GetRemainCount(limit_group_id)
  return self.LimitDataSystem:GetRemainCount(limit_group_id)
end

function SM_Common_PeriodicCountLimit:RegisterCountChangedDelegate(lua_object, callback, ...)
  return self.LimitDataSystem:RegisterCountChangedDelegate(lua_object, callback, ...)
end

function SM_Common_PeriodicCountLimit:UnRegisterCountChangedDelegate(bind_id)
  self.LimitDataSystem:UnRegisterCountChangedDelegate(bind_id)
end

function SM_Common_PeriodicCountLimit:BorrowTempTable(no_log)
  return self.TempTablePool:BorrowTempTable(not self:GetEnableDebug() or no_log)
end

function SM_Common_PeriodicCountLimit:ReturnTempTable(temp_table, no_log)
  self.TempTablePool:ReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_PeriodicCountLimit:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(error_code)
  end
end

return SM_Common_PeriodicCountLimit
