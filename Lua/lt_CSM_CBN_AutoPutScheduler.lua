local M = {}

function M.New(board)
  return setmetatable({
    _board = board,
    _queue = {},
    _inFlightClueId = nil,
    _waitingStageLineAnim = false,
    _lineDrawPending = 0,
    _passiveLineDrawPending = 0,
    _pendingStageAdvanceCheck = false,
    _deferPumpTickHandle = nil,
    _pendingPumpAfterUIAnim = false
  }, {__index = M})
end

function M:Reset()
  self:_ClearDeferPumpTick()
  self._queue = {}
  self._inFlightClueId = nil
  self._waitingStageLineAnim = false
  self._lineDrawPending = 0
  self._passiveLineDrawPending = 0
  self._pendingStageAdvanceCheck = false
  self._pendingPumpAfterUIAnim = false
end

function M:_ClearDeferPumpTick()
  if self._deferPumpTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._deferPumpTickHandle)
    self._deferPumpTickHandle = nil
  end
end

function M:RefreshQueue(caseData)
  if not caseData then
    self._queue = {}
    return
  end
  local _, autoPutClues = caseData:GetAutoPutClues()
  local onHand = self._board.CaseSys.SubModuleConfig.ClueState.OnHand
  local seen = {}
  local queue = {}
  for _, clueId in ipairs(autoPutClues or {}) do
    if not seen[clueId] then
      seen[clueId] = true
      local clue = caseData.Clues[clueId]
      if clue and clue.ClueState == onHand and clueId ~= self._inFlightClueId then
        queue[#queue + 1] = clueId
      end
    end
  end
  self._queue = queue
end

function M:StartPump()
  self:_PumpNext()
end

function M:TryResumePump()
  if self._inFlightClueId ~= nil then
    return
  end
  if self:_IsAutoPutPumpBlocked() then
    return
  end
  if 0 == #self._queue then
    return
  end
  self:_PumpNext()
end

function M:IsAutoPutInFlight()
  return self._inFlightClueId ~= nil
end

function M:HasRemainingAutoPut()
  return self._inFlightClueId ~= nil or #self._queue > 0 or self._pendingStageAdvanceCheck == true or true == self._pendingPumpAfterUIAnim
end

function M:GetInFlightClueId()
  return self._inFlightClueId
end

function M:IsWaitingStageLineAnim()
  return self._waitingStageLineAnim == true
end

function M:GetLineDrawPending()
  return self._lineDrawPending or 0
end

function M:_IsAutoPutPumpBlocked()
  if self._waitingStageLineAnim then
    return true
  end
  if self._board._StageAdvanceUIAnimPending then
    return true
  end
  if self._board.bInUIAnimState then
    return true
  end
  return false
end

function M:_PumpNext()
  if self._inFlightClueId ~= nil then
    return
  end
  if self:_IsAutoPutPumpBlocked() then
    return
  end
  if 0 == #self._queue then
    return
  end
  local clueId = self._queue[1]
  table.remove(self._queue, 1)
  self._inFlightClueId = clueId
  self._board.CaseSys:ReqPutClueOnBoard(clueId, 0)
end

function M:_ScheduleDeferPumpCheck()
  self:_ClearDeferPumpTick()
  self._deferPumpTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self._board, self._board._OnAutoPutDeferPumpTick)
end

function M:_TryPumpAfterPutResolved()
  if self:_IsAutoPutPumpBlocked() then
    self._pendingPumpAfterUIAnim = true
    return
  end
  self._pendingStageAdvanceCheck = false
  self._pendingPumpAfterUIAnim = false
  self:_PumpNext()
end

function M:OnUIAnimIdleResumePump()
  if not self._pendingPumpAfterUIAnim and 0 == #self._queue then
    return
  end
  if self:_IsAutoPutPumpBlocked() then
    return
  end
  self._pendingPumpAfterUIAnim = false
  self._pendingStageAdvanceCheck = false
  self:_PumpNext()
end

function M:RequestPumpAfterUIAnim()
  self._pendingPumpAfterUIAnim = true
end

function M:OnAutoPutCluePutSuccess(caseId, clueId)
  if self._inFlightClueId ~= clueId then
    return
  end
  self._inFlightClueId = nil
  self._pendingStageAdvanceCheck = true
  self:_ScheduleDeferPumpCheck()
end

function M:OnStageAdvanceForAutoPut()
  if not self._pendingStageAdvanceCheck then
    return
  end
  self._pendingStageAdvanceCheck = false
  if self._waitingStageLineAnim then
    return
  end
  self._waitingStageLineAnim = true
  self:_ClearDeferPumpTick()
  self._passiveLineDrawPending = 0
  self._lineDrawPending = 0
end

function M:OnLineDrawSyncBegin(lineDrawStepCount)
  local count = lineDrawStepCount or 0
  if self._waitingStageLineAnim then
    if count > 0 then
      self._lineDrawPending = count
    else
      self._lineDrawPending = 0
      self:_OnLineDrawAllCompleted()
      return
    end
    if self._lineDrawPending <= 0 then
      self:_OnLineDrawAllCompleted()
    end
  else
    self._passiveLineDrawPending = count
    if count <= 0 then
      self:OnUnrelatedLineDrawIdle()
    end
  end
end

function M:OnLineDrawStepCompleted()
  if self._waitingStageLineAnim then
    if self._lineDrawPending <= 0 then
      return
    end
    self._lineDrawPending = self._lineDrawPending - 1
    if self._lineDrawPending <= 0 then
      self:_OnLineDrawAllCompleted()
    end
    return
  end
  if self._passiveLineDrawPending <= 0 then
    return
  end
  self._passiveLineDrawPending = self._passiveLineDrawPending - 1
  if self._passiveLineDrawPending <= 0 then
    self:OnUnrelatedLineDrawIdle()
  end
end

function M:_OnLineDrawAllCompleted()
  self._waitingStageLineAnim = false
  self._lineDrawPending = 0
  if self._board._TryFlushDeferCluePutPresentation then
    self._board:_TryFlushDeferCluePutPresentation()
  end
  self:RequestPumpAfterUIAnim()
  if not self:_IsAutoPutPumpBlocked() then
    self:OnUIAnimIdleResumePump()
  end
end

function M:OnUnrelatedLineDrawIdle()
  if self:_IsAutoPutPumpBlocked() or self._inFlightClueId then
    return
  end
  if #self._queue > 0 then
    self:_PumpNext()
  end
end

return M
