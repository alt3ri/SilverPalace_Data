local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandlerBase")
local M = setmetatable({}, {__index = Base})

function M.New(owner)
  return setmetatable({owner = owner}, {__index = M})
end

function M:ShowAllSavePointNodes()
  local o = self.owner
  local eBoardNodeType = o.ParentSubModule.SubModuleConfig.BoardNodeType
  if not o.LayoutMgr or not o.LayoutMgr.ClueBoardWidgetCache then
    return
  end
  for _, NodeObj in pairs(o.LayoutMgr.ClueBoardWidgetCache) do
    if NodeObj.WidgetType == eBoardNodeType.SavePoint then
      o.LayoutMgr:ShowSavePointNode(NodeObj.NodeName, o)
    end
  end
end

return M
