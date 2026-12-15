local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandlerBase")
local ClueBoardLayout = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_ClutBoradNewLayout")
local M = setmetatable({}, {__index = Base})

local function closeDeduceBtnIfHidden(self, deduceBtnId, deduceBtnNodeMap, bCloseNoAnim)
  if deduceBtnNodeMap[deduceBtnId] then
    return
  end
  if bCloseNoAnim then
    self:CloseDeduceBtnNoAnim(deduceBtnId)
  else
    self:CloseDeduceBtn(deduceBtnId)
  end
end

function M.New(owner)
  return setmetatable({owner = owner}, {__index = M})
end

function M:InitDeduceBtns(DeduceBtnNodeMap, bCloseNoAnim)
  DeduceBtnNodeMap = DeduceBtnNodeMap or {}
  local o = self.owner
  local preKeys = {}
  for k, _ in pairs(o.DeduceBtnMap or {}) do
    preKeys[#preKeys + 1] = tostring(k)
  end
  local openKeys = {}
  for k, v in pairs(DeduceBtnNodeMap) do
    if v then
      openKeys[#openKeys + 1] = tostring(k)
    end
  end
  _SP.Logger.LogFormat("[CBN_Deduce] InitDeduceBtns \231\142\176\230\156\137DeduceBtnMap=[%s] \229\190\133\229\188\128=[%s]", #preKeys > 0 and table.concat(preKeys, ",") or "(\231\169\186)", #openKeys > 0 and table.concat(openKeys, ",") or "(\231\169\186)")
  for deduceBtnId, _ in pairs(o.DeduceBtnMap or {}) do
    closeDeduceBtnIfHidden(self, deduceBtnId, DeduceBtnNodeMap, bCloseNoAnim)
  end
  for deduceBtnId, v in pairs(DeduceBtnNodeMap) do
    if v then
      self:InitSingleDeduceBtn(deduceBtnId)
    end
  end
  local afterKeys = {}
  for k, _ in pairs(o.DeduceBtnMap or {}) do
    afterKeys[#afterKeys + 1] = tostring(k)
  end
  _SP.Logger.LogFormat("[CBN_Deduce] InitDeduceBtns \232\176\131\231\148\168\229\144\142DeduceBtnMap=[%s]", #afterKeys > 0 and table.concat(afterKeys, ",") or "(\231\169\186)")
  local missing = {}
  for deduceBtnId, v in pairs(DeduceBtnNodeMap) do
    if v and not o.DeduceBtnMap[deduceBtnId] then
      missing[#missing + 1] = tostring(deduceBtnId)
    end
  end
  if #missing > 0 then
    _SP.Logger.LogWarn("[CBN_Deduce] InitDeduceBtns \232\176\131\231\148\168\229\144\142\228\187\141\230\156\137\230\156\170\230\179\168\229\134\140\230\142\168\230\188\148\230\140\137\233\146\174=[%s] (\229\143\175\232\131\189 AddLogicalItem \229\164\177\232\180\165/WidgetBP=nil\239\188\140DeduceBtnMap \231\188\186\229\164\177\229\175\188\232\135\180\230\140\137\233\146\174\228\184\141\229\143\175\232\167\129)", table.concat(missing, ","))
  end
end

function M:InitSingleDeduceBtn(DeduceBtnID)
  _SP.Logger.LogFormat("[CBN_Deduce] InitSingleDeduceBtn AddBtnID=%d(\230\142\168\230\188\148\230\140\137\233\146\174ID)", DeduceBtnID)
  self.owner.LayoutMgr:InitSingleDeduceBtn(DeduceBtnID, self.owner)
end

function M:CloseDeduceBtnNoAnim(DeduceBtnID)
  local o = self.owner
  _SP.Logger.LogFormat("[CBN_Deduce] CloseDeduceBtnNoAnim AddBtnID=%d(\230\142\168\230\188\148\230\140\137\233\146\174ID)", DeduceBtnID)
  self:UnbindSingleDeduceBtn(DeduceBtnID)
  if o.LayoutMgr and o.LayoutMgr.RemoveDeduceBtnLogicalItemByDeduceBtnId then
    o.LayoutMgr:RemoveDeduceBtnLogicalItemByDeduceBtnId(DeduceBtnID, o)
  end
end

function M:CloseDeduceBtn(DeduceBtnID)
  self:CloseDeduceBtnNoAnim(DeduceBtnID)
end

function M:UnbindSingleDeduceBtn(DeduceBtnID)
  local o = self.owner
  local ln = ClueBoardLayout.ResolveAddBtnLayoutNodeId(DeduceBtnID)
  local node = o.LayoutMgr and ln and o.LayoutMgr:GetWidgetObj("Node_" .. ln)
  if node and node.WidgetType == _SP.DataManager.DataEnumTypeConfig.BoardNodeType.DeduceBtn and node.UnbindBoardNodePresentationBinds then
    node:UnbindBoardNodePresentationBinds()
  end
end

function M:UnbindAllDeduceBtns()
  local o = self.owner
  local e = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  if o.LayoutMgr and o.LayoutMgr.ClueBoardWidgetCache then
    for _, node in pairs(o.LayoutMgr.ClueBoardWidgetCache) do
      if node.WidgetType == e.DeduceBtn and node.UnbindBoardNodePresentationBinds then
        node:UnbindBoardNodePresentationBinds()
      end
    end
  end
  o.DeduceBtnMap = {}
end

function M:CloseAllDeduceBtns()
  local o = self.owner
  local ids = {}
  for k, _ in pairs(o.DeduceBtnMap or {}) do
    ids[#ids + 1] = k
  end
  for i = 1, #ids do
    self:CloseDeduceBtnNoAnim(ids[i])
  end
end

function M:FocusOnDeduceBtn(DeduceBtnID, bInstant)
  if not DeduceBtnID then
    return
  end
  self:_TryFocusItemCreatorOnDeduceBtn(DeduceBtnID, false, bInstant)
end

function M:FocusOnDeduceBtnByLayout(DeduceBtnID, bInstant)
  local o = self.owner
  local layoutMgr = o.LayoutMgr
  if not (DeduceBtnID and layoutMgr) or not layoutMgr.CalculateDeduceBtnPosition then
    return false
  end
  local pos = layoutMgr:CalculateDeduceBtnPosition(DeduceBtnID)
  if not pos then
    return false
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] \230\142\168\230\188\148\230\140\137\233\146\174\230\140\137\229\184\131\229\177\128\231\144\134\232\174\186\229\157\144\230\160\135\232\129\154\231\132\166 DeduceBtnID=%d pos=(%.1f,%.1f) bInstant=%s", DeduceBtnID, pos.X, pos.Y, tostring(bInstant))
  o:FocusOnContentPosition(pos.X, pos.Y, bInstant)
  return true
end

function M:_TryFocusItemCreatorOnDeduceBtn(DeduceBtnID, bIsRetry, bInstant)
  local o = self.owner
  local layoutMgr = o.LayoutMgr
  if not layoutMgr then
    return
  end
  local layoutNode = ClueBoardLayout.ResolveAddBtnLayoutNodeId(DeduceBtnID)
  if not layoutNode then
    return
  end
  local key = "Node_" .. tostring(layoutNode)
  local widgetIndex = layoutMgr.ClueBoardNodeNameToIndex[key]
  if nil == widgetIndex then
    if not bIsRetry then
      if o._FocusDeduceBtnFastTickHandle then
        _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(o._FocusDeduceBtnFastTickHandle)
        o._FocusDeduceBtnFastTickHandle = nil
      end
      o._FocusDeduceBtnPendingID = DeduceBtnID
      o._FocusDeduceBtnFastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self._OnFocusDeduceBtnDeferredTick)
    else
      _SP.Logger.LogWarn("[CBN_Deduce] FocusOnDeduceBtn - \230\151\160 ItemCreator \233\128\187\232\190\145\233\161\185: %s", key)
    end
    return
  end
  local nodeState = layoutMgr.ClueBoardWidgetCache[widgetIndex]
  if nodeState then
    local fx = nodeState.PositionX
    local fy = nodeState.PositionY
    _SP.Logger.LogFormat("[CBN_FOCUS] \231\177\187\229\158\139=DeduceBtn, DeduceBtnID=%d, pos=(%.1f,%.1f), bInstant=%s", DeduceBtnID, fx, fy, tostring(bInstant))
    o:FocusOnContentPosition(fx, fy, bInstant)
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and o.GamepadNavigation and o.GamepadNavigation.HasNode and o.GamepadNavigation:HasNode(layoutNode) then
      o.GamepadNavigation:SetFocusToNode(layoutNode)
    end
  else
    _SP.Logger.LogWarn("[CBN_Deduce] FocusOnDeduceBtn - nodeState \228\184\186 nil, \230\151\160\230\179\149\229\157\144\230\160\135\232\129\154\231\132\166, DeduceBtnID=%d WidgetIndex=%s", DeduceBtnID, tostring(widgetIndex))
  end
end

function M:_OnFocusDeduceBtnDeferredTick()
  local o = self.owner
  if o._FocusDeduceBtnFastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(o._FocusDeduceBtnFastTickHandle)
    o._FocusDeduceBtnFastTickHandle = nil
  end
  local id = o._FocusDeduceBtnPendingID
  o._FocusDeduceBtnPendingID = nil
  if id then
    self:_TryFocusItemCreatorOnDeduceBtn(id, true, nil)
  end
end

function M:FocusOnClueColumn(AddBtnID, bInstant)
  if not AddBtnID then
    return
  end
  self:_TryFocusClueColumn(AddBtnID, false, bInstant)
end

function M:_TryFocusClueColumn(AddBtnID, bIsRetry, bInstant)
  local o = self.owner
  local layoutMgr = o.LayoutMgr
  _SP.Logger.LogFormat("[CBN_Deduce] _TryFocusClueColumn AddBtnID=%d bIsRetry=%s LayoutMgr=%s hasMethod=%s", AddBtnID, tostring(bIsRetry), layoutMgr and "\230\156\137" or "nil", layoutMgr and layoutMgr.CalculateDeduceBtnPosition and "\230\156\137" or "nil")
  if not layoutMgr or not layoutMgr.CalculateDeduceBtnPosition then
    return
  end
  local pos
  if layoutMgr.CalculateClueColumnCenterPosition then
    pos = layoutMgr:CalculateClueColumnCenterPosition(AddBtnID)
  else
    pos = layoutMgr:CalculateDeduceBtnPosition(AddBtnID)
  end
  _SP.Logger.LogFormat("[CBN_Deduce] CalculateDeduceBtnPosition \232\191\148\229\155\158 AddBtnID=%d pos=%s", AddBtnID, pos and string.format("(%.1f,%.1f)", pos.X, pos.Y) or "nil")
  if not pos then
    if not bIsRetry then
      if o._FocusClueColumnFastTickHandle then
        _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(o._FocusClueColumnFastTickHandle)
        o._FocusClueColumnFastTickHandle = nil
      end
      o._FocusClueColumnPendingID = AddBtnID
      o._FocusClueColumnFastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self._OnFocusClueColumnDeferredTick)
    else
      _SP.Logger.LogWarn("[CBN_Deduce] FocusOnClueColumn - \230\151\160\229\184\131\229\177\128\229\157\144\230\160\135, AddBtnID=%d", AddBtnID)
    end
    return
  end
  _SP.Logger.LogFormat("[CBN_FOCUS] \231\177\187\229\158\139=ClueColumn, AddBtnID=%d, pos=(%.1f,%.1f), bInstant=%s", AddBtnID, pos.X, pos.Y, tostring(bInstant))
  o:FocusOnContentPosition(pos.X, pos.Y, bInstant)
end

function M:_OnFocusClueColumnDeferredTick()
  local o = self.owner
  if o._FocusClueColumnFastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(o._FocusClueColumnFastTickHandle)
    o._FocusClueColumnFastTickHandle = nil
  end
  local id = o._FocusClueColumnPendingID
  o._FocusClueColumnPendingID = nil
  if id then
    self:_TryFocusClueColumn(id, true, nil)
  end
end

return M
