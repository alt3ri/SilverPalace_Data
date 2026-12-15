local lt_BW_H_HouseBuyState = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/FSM/Base/lt_BW_H_BaseState")

function lt_BW_H_HouseBuyState:OnConstruct(StateType, HouseBuyMgr)
  self.StateType = StateType
  self.HouseBuyMgr = HouseBuyMgr
  self.HouseTrans = HouseBuyMgr.HouseTrans
end

return lt_BW_H_HouseBuyState
