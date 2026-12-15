local lt_BW_H_BaseState = {}

function lt_BW_H_BaseState:OnConstruct(StateType)
  self.StateType = StateType
end

function lt_BW_H_BaseState:SetFSM(FSM)
  self.FSM = FSM
end

function lt_BW_H_BaseState:OnEnter(...)
end

function lt_BW_H_BaseState:OnExit()
end

function lt_BW_H_BaseState:OnUpdate(DeltaTime)
end

return lt_BW_H_BaseState
