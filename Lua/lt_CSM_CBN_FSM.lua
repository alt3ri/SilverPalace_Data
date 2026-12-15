local LT_BW_H_FSM_PATH = "Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/FSM/Base/lt_BW_H_FSM"
local lt_BW_H_FSM_Base = require(LT_BW_H_FSM_PATH)
local lt_CSM_CBN_FSM = _SP.MakeClass(LT_BW_H_FSM_PATH)
local BaseStatePath = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/FSM/lt_CSM_CBN_States")

local function resolveStateName(EnumTable, StateNum)
  if nil == StateNum then
    return "nil"
  end
  if type(EnumTable) ~= "table" then
    return tostring(StateNum)
  end
  for Key, Val in pairs(EnumTable) do
    if Val == StateNum then
      return tostring(Key)
    end
  end
  return tostring(StateNum)
end

function lt_CSM_CBN_FSM:OnConstruct(Name, MainController, StateType)
  lt_BW_H_FSM_Base.OnConstruct(self, Name)
  self.MainController = MainController
  self._StateTypeEnum = StateType
  self._bLocked = false
  self:AddState(BaseStatePath.StartState.New(StateType.Start, MainController))
  self:AddState(BaseStatePath.UIOpState.New(StateType.UIOp, MainController))
  self:AddState(BaseStatePath.UIAnimState.New(StateType.UIAnim, MainController))
  self:AddState(BaseStatePath.DragClueState.New(StateType.DragClue, MainController))
  self:AddState(BaseStatePath.DramaState.New(StateType.Drama, MainController))
  self:AddState(BaseStatePath.FirstOpenState.New(StateType.FirstOpen, MainController))
  self:AddState(BaseStatePath.TruthReviewState.New(StateType.TruthReview, MainController))
  self:AddState(BaseStatePath.SwitchCaseState.New(StateType.SwitchCase, MainController))
  self:AddState(BaseStatePath.SidebarState.New(StateType.Sidebar, MainController))
end

function lt_CSM_CBN_FSM:ChangeState(StateType, ...)
  if self._bLocked then
    local ResolvedName = resolveStateName(self._StateTypeEnum, StateType)
    _SP.Logger.LogFormat("[CBN_ClueBoardFSM] ChangeState \232\162\171\233\148\129\229\174\154, \229\191\189\231\149\165 -> %s (nextType=%s)", ResolvedName, tostring(StateType))
    return
  end
  local PrevNum = self.CurrentStateType
  local PrevName = resolveStateName(self._StateTypeEnum, PrevNum)
  local NextName = resolveStateName(self._StateTypeEnum, StateType)
  _SP.Logger.LogFormat("[CBN_ClueBoardFSM] ChangeState %s -> %s (prevType=%s, nextType=%s)", PrevName, NextName, tostring(PrevNum), tostring(StateType))
  lt_BW_H_FSM_Base.ChangeState(self, StateType, ...)
  if self.CurrentStateType == StateType and self.MainController and self.MainController.OnFSMStateEntered then
    self.MainController:OnFSMStateEntered(StateType)
  end
end

function lt_CSM_CBN_FSM:SetLocked(bLocked)
  self._bLocked = bLocked
  _SP.Logger.LogFormat("[CBN_ClueBoardFSM] SetLocked=%s", tostring(bLocked))
end

function lt_CSM_CBN_FSM:IsLocked()
  return self._bLocked == true
end

return lt_CSM_CBN_FSM
