local SMC = require("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/SMC_BW_HuntProcessBoardUI")
local M = {}

function M.ResolveFixedColumnSlots(phases, maxColumns)
  phases = phases or {}
  maxColumns = maxColumns or SMC.DetectiveNotebookLayoutConstants.MaxColumnCount
  local n = math.min(#phases, maxColumns)
  local Out = {}
  for slot = 1, maxColumns do
    if slot > n then
      Out[slot] = {phase = nil, collapsed = true}
    else
      Out[slot] = {
        phase = phases[n - slot + 1],
        collapsed = false
      }
    end
  end
  return Out
end

function M.ResolveFixedThreeSlots(phases)
  return M.ResolveFixedColumnSlots(phases, SMC.DetectiveNotebookLayoutConstants.MaxColumnCount)
end

return M
