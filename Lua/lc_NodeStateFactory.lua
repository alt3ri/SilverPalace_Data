local M = {}
local PATH_BASE = "/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase"
local PATH_CLUE = "/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeState_Clue"
local PATH_CONCLUSION = "/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeState_Conclusion"
local PATH_ADD_BTN = "/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeState_AddButton"
local PATH_SAVE_POINT = "/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeState_SavePoint"
local PATH_ENDING = "/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeState_Ending"
local PATH_BOARD = "/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeState_Board"
local PATH_DEDUCE_BTN = "/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeState_DeduceBtn"
local classCache = {}

local function getClass(path)
  if not classCache[path] then
    classCache[path] = _SP.MakeClass(path)
  end
  return classCache[path]
end

local function pathForNodeType(NodeCfg)
  local e = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  local nt = NodeCfg.NodeType
  if nt == e.Clue then
    return PATH_CLUE
  elseif nt == e.Conclusion then
    return PATH_CONCLUSION
  elseif nt == e.AddButton then
    return PATH_ADD_BTN
  elseif nt == e.SavePoint then
    return PATH_SAVE_POINT
  elseif nt == e.Ending then
    return PATH_ENDING
  elseif nt == e.Board then
    return PATH_BOARD
  elseif nt == e.DeduceBtn then
    return PATH_DEDUCE_BTN
  end
  return PATH_BASE
end

function M.NewNodeState(WidgetIndex, NodeCfg, PositionX, PositionY, SizeX, SizeY)
  local path = pathForNodeType(NodeCfg)
  local Cls = getClass(path)
  return Cls.New(WidgetIndex, NodeCfg, PositionX, PositionY, SizeX, SizeY)
end

return M
