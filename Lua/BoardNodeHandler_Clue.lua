local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandlerBase")
local M = setmetatable({}, {__index = Base})

function M.New(owner)
  return setmetatable({owner = owner}, {__index = M})
end

function M:ShowClueNode(ClueID, bOnBoard)
  local o = self.owner
  local NodeID = o:_GetNodeByClueID(ClueID)
  if not NodeID then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowClueNode - \230\156\170\230\137\190\229\136\176ClueID\229\175\185\229\186\148\231\154\132NodeID,ClueID: %d", ClueID)
    return
  end
  o.LayoutMgr:ShowClueNode(ClueID, NodeID, bOnBoard, o)
end

return M
