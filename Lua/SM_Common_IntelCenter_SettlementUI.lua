local SM_Common_IntelCenter_SettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_IntelCenter_SettlementUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SMC_Common_IntelCenter_SettlementUI"):New()
SM_Common_IntelCenter_SettlementUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SL_Common_IntelCenter_SettlementUI"):New()

function SM_Common_IntelCenter_SettlementUI:OnConstruct(MainModuleConfig)
  self.SettlementFlowSystem = self:GetSubModuleSystem("SettlementFlow")
end

function SM_Common_IntelCenter_SettlementUI:OnInitialize(MainModuleConfig)
end

function SM_Common_IntelCenter_SettlementUI:OnUnInitialize()
  self.SettlementFlowSystem = nil
end

function SM_Common_IntelCenter_SettlementUI:NeedAutoTickSystem()
  return false
end

function SM_Common_IntelCenter_SettlementUI:GetCurrentSettlementProxy()
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:GetCurrentProxy() or nil
end

function SM_Common_IntelCenter_SettlementUI:GetCurrentSettlementStep()
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:GetCurrentStep() or nil
end

function SM_Common_IntelCenter_SettlementUI:GetCurrentSettlementController()
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:GetCurrentStepController() or nil
end

function SM_Common_IntelCenter_SettlementUI:CreateCommonSettlementStep(step_id)
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:CreateCommonStep(step_id) or nil
end

function SM_Common_IntelCenter_SettlementUI:GotoNextSettlementStep()
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:GotoNextStep() or false
end

function SM_Common_IntelCenter_SettlementUI:ExitSettlementFlow()
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:ExitSettlementFlow() or false
end

function SM_Common_IntelCenter_SettlementUI:RegisterSettlementStepActiveDelegate(lua_object, callback, ...)
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:RegisterStepActiveDelegate(lua_object, callback, ...) or nil
end

function SM_Common_IntelCenter_SettlementUI:UnRegisterSettlementStepActiveDelegate(bind_id)
  local flow = self.SettlementFlowSystem
  if nil ~= flow then
    flow:UnRegisterStepActiveDelegate(bind_id)
  end
end

function SM_Common_IntelCenter_SettlementUI:RegisterSettlementStepActiveFinishDelegate(lua_object, callback, ...)
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:RegisterStepActiveFinishDelegate(lua_object, callback, ...) or nil
end

function SM_Common_IntelCenter_SettlementUI:UnRegisterSettlementStepActiveFinishDelegate(bind_id)
  local flow = self.SettlementFlowSystem
  if nil ~= flow then
    flow:UnRegisterStepActiveFinishDelegate(bind_id)
  end
end

function SM_Common_IntelCenter_SettlementUI:RegisterSettlementStepDeActiveDelegate(lua_object, callback, ...)
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:RegisterStepDeActiveDelegate(lua_object, callback, ...) or nil
end

function SM_Common_IntelCenter_SettlementUI:UnRegisterSettlementStepDeActiveDelegate(bind_id)
  local flow = self.SettlementFlowSystem
  if nil ~= flow then
    flow:UnRegisterStepDeActiveDelegate(bind_id)
  end
end

function SM_Common_IntelCenter_SettlementUI:RegisterSettlementStepDeActiveFinishDelegate(lua_object, callback, ...)
  local flow = self.SettlementFlowSystem
  return nil ~= flow and flow:RegisterStepDeActiveFinishDelegate(lua_object, callback, ...) or nil
end

function SM_Common_IntelCenter_SettlementUI:UnRegisterSettlementStepDeActiveFinishDelegate(bind_id)
  local flow = self.SettlementFlowSystem
  if nil ~= flow then
    flow:UnRegisterStepDeActiveFinishDelegate(bind_id)
  end
end

function SM_Common_IntelCenter_SettlementUI:BorrowTempTable(no_log)
  if self.TempTablePool == nil then
    self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("IntelCenterSettlementUI")
  end
  return self.TempTablePool:BorrowTempTable(not self:GetEnableDebug() or no_log)
end

function SM_Common_IntelCenter_SettlementUI:ReturnTempTable(temp_table, no_log)
  if self.TempTablePool == nil then
    return
  end
  self.TempTablePool:ReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_IntelCenter_SettlementUI:RecursiveReturnTempTable(temp_table, no_log)
  if self.TempTablePool == nil then
    return
  end
  self.TempTablePool:RecursiveReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

return SM_Common_IntelCenter_SettlementUI
