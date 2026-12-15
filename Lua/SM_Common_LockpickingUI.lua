local SM_Common_LockpickingUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_LockpickingUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LockpickingUI/SMC_Common_LockpickingUI"):New()
SM_Common_LockpickingUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LockpickingUI/SL_Common_LockpickingUI"):New()

function SM_Common_LockpickingUI:OnConstruct(MainModuleConfig)
  self.FlowSystem = self:GetFlowSystem()
end

function SM_Common_LockpickingUI:OnInitialize(MainModuleConfig)
end

function SM_Common_LockpickingUI:OnUnInitialize()
  self.FlowSystem = nil
end

function SM_Common_LockpickingUI:GetFlowSystem()
  return self:GetSubModuleSystem("FlowSystem")
end

return SM_Common_LockpickingUI
