local lt_BW_H_FSM = {}

function lt_BW_H_FSM:OnConstruct(Name)
  self.States = {}
  self.CurrentStateType = nil
  self.Name = Name or "lt_BW_H_FSM"
end

function lt_BW_H_FSM:AddState(State)
  local StateType = State.StateType
  if self.States[StateType] ~= nil then
    return
  end
  self.States[StateType] = State
  State:SetFSM(self)
end

function lt_BW_H_FSM:SetBeginState(BeginStateType, ...)
  if self.States[BeginStateType] == nil then
    _SP.Logger.LogError("%s:SetBeginState, State not found, StateType: %d", self.Name, BeginStateType)
    return
  end
  self:ChangeState(BeginStateType, ...)
end

function lt_BW_H_FSM:ChangeState(StateType, ...)
  local NewState = self.States[StateType]
  if nil == NewState then
    _SP.Logger.LogError("%s:ChangeState, State not found, StateType: %d", self.Name, StateType)
    return
  end
  if nil ~= self.CurrentStateType then
    self.States[self.CurrentStateType]:OnExit()
  end
  local PrevStateType = self.CurrentStateType
  self.CurrentStateType = StateType
  self.CurrentState = NewState
  if self.Name ~= "ClueBoardNewFSM" then
    _SP.Logger.LogFormat("%s:ChangeState, CurrentState: %q, PrevState: %q", self.Name, StateType, PrevStateType)
  end
  self.States[self.CurrentStateType]:OnEnter(...)
end

function lt_BW_H_FSM:UpdateFSM(DeltaTime)
  if self.CurrentState == nil then
    return
  end
  self.CurrentState:OnUpdate(DeltaTime)
end

function lt_BW_H_FSM:UnInitialize()
  if self.CurrentStateType ~= nil and self.States[self.CurrentStateType] then
    self.States[self.CurrentStateType]:OnExit()
    _SP.Logger.LogFormat("%s:UnInitialize, CurrentState: %q", self.Name, self.CurrentStateType)
  end
end

return lt_BW_H_FSM
