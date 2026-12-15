local s_SB_ABW_Execute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_SB_ABW_Execute.ExecuteState = {
  NORMAL = 0,
  STUN = 1,
  ERROR = 2,
  CAN_EXECUTE = 3
}

function s_SB_ABW_Execute:OnConstruct(waitingList)
  self.OnExecuteStateUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.LastState = s_SB_ABW_Execute.ExecuteState.NORMAL
  self.AshleyStage1SubType = _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage1
end

function s_SB_ABW_Execute:OnInitialize(waitingList)
end

function s_SB_ABW_Execute:OnActive()
end

function s_SB_ABW_Execute:OnCoreTick()
  local Battlefield_ashleyboss = self.ParentSubModule:GetOtherSubModule("BattleFieldModule"):GetCurrentBattleField()
  if nil == Battlefield_ashleyboss or Battlefield_ashleyboss.BattleFieldSubType ~= self.AshleyStage1SubType then
    return
  end
  if Battlefield_ashleyboss.CanBeExecuted and Battlefield_ashleyboss.IsStun then
    local executeState = s_SB_ABW_Execute.ExecuteState.NORMAL
    local isStun = Battlefield_ashleyboss:IsStun()
    local canBeExecuted = Battlefield_ashleyboss:CanBeExecuted()
    if isStun and canBeExecuted then
      executeState = s_SB_ABW_Execute.ExecuteState.CAN_EXECUTE
    elseif isStun and not canBeExecuted then
      executeState = s_SB_ABW_Execute.ExecuteState.STUN
    elseif not isStun and not canBeExecuted then
      executeState = s_SB_ABW_Execute.ExecuteState.NORMAL
    elseif not isStun and canBeExecuted then
      executeState = s_SB_ABW_Execute.ExecuteState.ERROR
    end
    if executeState ~= self.LastState then
      self.LastState = executeState
      self.OnExecuteStateUpdate:Broadcast(executeState)
    end
  end
end

function s_SB_ABW_Execute:OnClear(waitingList)
end

function s_SB_ABW_Execute:OnUnInitialize()
  self.OnExecuteStateUpdate:RemoveAll()
  self.OnExecuteStateUpdate = nil
end

return s_SB_ABW_Execute
