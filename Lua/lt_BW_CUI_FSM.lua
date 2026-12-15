local lt_BW_CUI_FSM = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/FSM/Base/lt_BW_H_FSM")
local BaseStatePath = require("Module/MainModule_BigWorld/SM_BW_CaseUI/ModuleSystem/FSM/lt_BW_CUI_States")

function lt_BW_CUI_FSM:OnConstruct(Name, MainController, StateType)
  self.Super.Super:OnConstruct(Name)
  self:AddState(BaseStatePath.StartState.New(StateType.Start, MainController))
  self:AddState(BaseStatePath.UIOpState.New(StateType.UIOp, MainController))
  self:AddState(BaseStatePath.UIAnimState.New(StateType.UIAnim, MainController))
  self:AddState(BaseStatePath.DragClueState.New(StateType.DragClue, MainController))
  self:AddState(BaseStatePath.DramaState.New(StateType.Drama, MainController))
  self:AddState(BaseStatePath.FirstOpenState.New(StateType.FirstOpen, MainController))
end

return lt_BW_CUI_FSM
