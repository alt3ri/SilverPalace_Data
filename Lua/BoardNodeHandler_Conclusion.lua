local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandlerBase")
local M = setmetatable({}, {__index = Base})

function M.New(owner)
  return setmetatable({owner = owner}, {__index = M})
end

function M:ShowConclusionNode(ConclusionID)
  local o = self.owner
  local NodeID = o:_GetNodeByConclusionID(ConclusionID)
  o.LayoutMgr:ShowConclusionNode(ConclusionID, NodeID, o)
end

return M
