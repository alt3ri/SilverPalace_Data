local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandlerBase")
local ClueBoardLayout = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_ClutBoradNewLayout")
local M = setmetatable({}, {__index = Base})

local function closeAddBtnIfHidden(self, addBtnId, addBtnNodeMap, bCloseNoAnim)
  if addBtnNodeMap[addBtnId] then
    return
  end
  if bCloseNoAnim then
    self:CloseAddBtnNoAnim(addBtnId)
  else
    self:CloseAddBtn(addBtnId)
  end
end

function M.New(owner)
  return setmetatable({owner = owner}, {__index = M})
end

function M:InitAddBtns(AddBtnNodeMap, bCloseNoAnim)
  AddBtnNodeMap = AddBtnNodeMap or {}
  local o = self.owner
  local preKeys = {}
  for k, _ in pairs(o.AddBtnMap or {}) do
    preKeys[#preKeys + 1] = tostring(k)
  end
  local openKeys = {}
  local closeKeys = {}
  for k, v in pairs(AddBtnNodeMap) do
    if v then
      openKeys[#openKeys + 1] = tostring(k)
    end
  end
  for k, _ in pairs(o.AddBtnMap or {}) do
    if not AddBtnNodeMap[k] then
      closeKeys[#closeKeys + 1] = tostring(k)
    end
  end
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] InitAddBtns \231\142\176\230\156\137AddBtnMap=[%s] \229\190\133\229\188\128=[%s] \229\190\133\229\133\179=[%s] bCloseNoAnim=%s", #preKeys > 0 and table.concat(preKeys, ",") or "(\231\169\186)", #openKeys > 0 and table.concat(openKeys, ",") or "(\231\169\186)", #closeKeys > 0 and table.concat(closeKeys, ",") or "(\231\169\186)", tostring(bCloseNoAnim))
  for addBtnId, _ in pairs(o.AddBtnMap or {}) do
    closeAddBtnIfHidden(self, addBtnId, AddBtnNodeMap, bCloseNoAnim)
  end
  if o._PrevAddBtnNodeMap then
    for addBtnId, v in pairs(o._PrevAddBtnNodeMap) do
      if v then
        closeAddBtnIfHidden(self, addBtnId, AddBtnNodeMap, bCloseNoAnim)
      end
    end
  end
  for addBtnId, v in pairs(AddBtnNodeMap) do
    if v then
      self:InitSingleAddBtn(addBtnId)
    end
  end
  local afterKeys = {}
  for k, _ in pairs(o.AddBtnMap or {}) do
    afterKeys[#afterKeys + 1] = tostring(k)
  end
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] InitAddBtns \232\176\131\231\148\168\229\144\142AddBtnMap=[%s]", #afterKeys > 0 and table.concat(afterKeys, ",") or "(\231\169\186)")
end

function M:OnGamepadAddBtnHovered(DelegateID, AddBtnID)
  local o = self.owner
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local Shell = o:_GetClueBoardShellLua()
  if Shell then
    Shell:CloseSidebar()
  end
  self:FocusOnAddBtn(AddBtnID)
  o:_SetSelectedAddBtn(AddBtnID)
end

function M:OnAddBtnSelected(AddBtnID)
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] OnAddBtnSelected - AddBtn\232\162\171\233\128\137\228\184\173: %d", AddBtnID)
  local o = self.owner
  if o and o.IsInDragClue and o:IsInDragClue() then
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] OnAddBtnSelected - \230\139\150\230\139\189\230\128\129\232\183\179\232\191\135 FocusOnAddBtn: %d", AddBtnID)
    return
  end
  self:FocusOnAddBtn(AddBtnID)
end

function M:OnAddBtnDisappear(AddBtnID)
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] OnAddBtnDisappear - AddBtn\230\182\136\229\164\177: %d", AddBtnID)
  self:CloseAddBtn(AddBtnID)
end

function M:FocusOnAddBtn(AddBtnID, bInstant)
  if not AddBtnID then
    return
  end
  self:_TryFocusItemCreatorOnAddBtn(AddBtnID, false, bInstant)
end

function M:_TryFocusItemCreatorOnAddBtn(AddBtnID, bIsRetry, bInstant)
  local o = self.owner
  local layoutMgr = o.LayoutMgr
  local panel = o.WidgetBP and o.WidgetBP.Board_ItemCreator_Panel
  if not layoutMgr or not panel then
    return
  end
  local layoutNode = ClueBoardLayout.ResolveAddBtnLayoutNodeId(AddBtnID)
  if not layoutNode then
    return
  end
  local key = "Node_" .. tostring(layoutNode)
  local widgetIndex = layoutMgr.ClueBoardNodeNameToIndex[key]
  if nil == widgetIndex then
    if not bIsRetry then
      if o._FocusAddBtnFastTickHandle then
        _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(o._FocusAddBtnFastTickHandle)
        o._FocusAddBtnFastTickHandle = nil
      end
      o._FocusAddBtnPendingID = AddBtnID
      o._FocusAddBtnFastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self._OnFocusAddBtnDeferredTick)
    else
      _SP.Logger.LogWarn("[CBN_AddBtn_Diff] FocusOnAddBtn - \230\151\160 ItemCreator \233\128\187\232\190\145\233\161\185: %s", key)
    end
    return
  end
  local nodeState = layoutMgr.ClueBoardWidgetCache[widgetIndex]
  if nodeState then
    local fx = nodeState.PositionX + 100
    local fy = nodeState.PositionY - 10
    _SP.Logger.LogFormat("[CBN_FOCUS] \231\177\187\229\158\139=AddBtn, AddBtnID=%d, pos=(%.1f,%.1f), bInstant=%s", AddBtnID, fx, fy, tostring(bInstant))
    o:FocusOnContentPosition(fx, fy, bInstant)
  else
    _SP.Logger.LogWarn("[CBN_AddBtn_Diff] FocusOnAddBtn - nodeState \228\184\186 nil, \230\151\160\230\179\149\229\157\144\230\160\135\232\129\154\231\132\166, AddBtnID=%d WidgetIndex=%s", AddBtnID, tostring(widgetIndex))
  end
end

function M:_OnFocusAddBtnDeferredTick()
  local o = self.owner
  if o._FocusAddBtnFastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(o._FocusAddBtnFastTickHandle)
    o._FocusAddBtnFastTickHandle = nil
  end
  local id = o._FocusAddBtnPendingID
  o._FocusAddBtnPendingID = nil
  if id and (not o.IsInDragClue or not o:IsInDragClue()) then
    self:_TryFocusItemCreatorOnAddBtn(id, true, nil)
  else
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] _OnFocusAddBtnDeferredTick \230\139\150\230\139\189\230\128\129\232\183\179\232\191\135\229\155\158\230\139\137 AddBtn=%s", tostring(id))
  end
end

function M:InitSingleAddBtn(AddBtnID)
  self.owner.LayoutMgr:InitSingleAddBtn(AddBtnID, self.owner)
end

function M:CloseAddBtnNoAnim(AddBtnID)
  local o = self.owner
  self:UnbindSingleAddBtn(AddBtnID)
  if o.LayoutMgr and o.LayoutMgr.RemoveAddButtonLogicalItemByAddBtnId then
    o.LayoutMgr:RemoveAddButtonLogicalItemByAddBtnId(AddBtnID, o)
  end
end

function M:CloseAddBtn(AddBtnID)
  self:CloseAddBtnNoAnim(AddBtnID)
end

function M:UnbindSingleAddBtn(AddBtnID)
  local o = self.owner
  local ln = ClueBoardLayout.ResolveAddBtnLayoutNodeId(AddBtnID)
  local node = o.LayoutMgr and ln and o.LayoutMgr:GetWidgetObj("Node_" .. ln)
  if node and node.WidgetType == _SP.DataManager.DataEnumTypeConfig.BoardNodeType.AddButton and node.UnbindBoardNodePresentationBinds then
    node:UnbindBoardNodePresentationBinds()
  end
  local BindMap = o.GamepadAddBtnBindMap[AddBtnID]
  if BindMap then
    for EventType, BindID in pairs(BindMap) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
      end
    end
    o.GamepadAddBtnBindMap[AddBtnID] = nil
  end
end

function M:UnbindAllAddBtns()
  local o = self.owner
  local e = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
  if o.LayoutMgr and o.LayoutMgr.ClueBoardWidgetCache then
    for _, node in pairs(o.LayoutMgr.ClueBoardWidgetCache) do
      if node.WidgetType == e.AddButton and node.UnbindBoardNodePresentationBinds then
        node:UnbindBoardNodePresentationBinds()
      end
    end
  end
  for GamepadAddBtnID, BindMap in pairs(o.GamepadAddBtnBindMap or {}) do
    if BindMap then
      for EventType, BindID in pairs(BindMap) do
        if BindID then
          _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
        end
      end
    end
  end
  o.GamepadAddBtnBindMap = {}
  o.AddBtnMap = {}
end

function M:CloseAllAddBtns()
  local o = self.owner
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] CloseAllAddBtns - \229\188\128\229\167\139\228\187\142 ItemCreator \231\167\187\233\153\164\230\137\128\230\156\137 AddBtn")
  local ids = {}
  for k, _ in pairs(o.AddBtnMap or {}) do
    ids[#ids + 1] = k
  end
  for i = 1, #ids do
    self:CloseAddBtnNoAnim(ids[i])
  end
end

return M
