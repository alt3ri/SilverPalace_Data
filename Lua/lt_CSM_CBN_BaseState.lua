local lt_CSM_CBN_BaseState = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/FSM/Base/lt_BW_H_BaseState")

function lt_CSM_CBN_BaseState:OnConstruct(StateType, MainController)
  self.Super:OnConstruct(StateType)
  self.MainController = MainController
  self.CaseModule = _SP.ModuleManager.CurrentModule:GetSubModule("CaseModule")
  self.CaseSys = self.CaseModule and self.CaseModule:GetSubModuleSystem("Case") or nil
end

return lt_CSM_CBN_BaseState
