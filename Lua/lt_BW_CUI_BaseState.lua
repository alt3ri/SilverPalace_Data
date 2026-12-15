local lt_BW_CUI_BaseState = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/FSM/Base/lt_BW_H_BaseState")

function lt_BW_CUI_BaseState:OnConstruct(StateType, MainController)
  self.Super:OnConstruct(StateType)
  self.MainController = MainController
  self.CaseModule = _SP.ModuleManager.CurrentModule:GetSubModule("CaseModule")
  self.CaseSys = self.CaseModule:GetSubModuleSystem("Case")
  self.CaseUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("CaseUIModule")
  self.CaseUISys = self.CaseUIModule:GetSubModuleSystem("CaseUI")
end

return lt_BW_CUI_BaseState
