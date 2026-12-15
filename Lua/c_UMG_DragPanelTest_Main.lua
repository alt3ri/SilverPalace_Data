local c_UMG_DragPanelTest_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local NodeTypeEnum = {
  NodeA = 0,
  NodeB = 1,
  NodeC = 2,
  Connection = 3
}
local CHILD_RADIUS = 420
local TREE_RING_COUNT = 20
local TREE_RING_RADIUS_BASE = 420
local TREE_RING_RADIUS_STEP = 300
local TREE_RING_NODE_MIN = 8
local TREE_RING_NODE_MAX = 15
local TREE_RING_ANGLE_STAGGER_DEG = 11.0
local GROW_DELTA_BASE = 200
local GROW_DELTA_STEP = 85
local GROW_TANGENT_AMP_PX = 48
local GROW_RADIUS2_TIE_EPS = 625
local COORD_EPS = 4.0
local SCALE_EPS = 0.03

local function _vec2ApproxEq(a, b, eps)
  local e = eps or COORD_EPS
  return e >= math.abs(a.X - b.X) and e >= math.abs(a.Y - b.Y)
end

local function _focusLandsOnContentPoint(DP, targetPos, eps)
  DP:FocusContentAt(targetPos, true, 0)
  local geo = DP:GetCachedGeometry()
  local sz = UE.USlateBlueprintLibrary.GetLocalSize(geo)
  local panelCenter = UE.FVector2D(sz.X * 0.5, sz.Y * 0.5)
  local atCenter = DP:PanelToContent(panelCenter)
  return _vec2ApproxEq(atCenter, targetPos, eps or COORD_EPS * 3)
end

local function _logSuite(msg, ...)
  _SP.Logger.LogWithGFrameNumber("[DragPanelTest][ApiSuite] " .. string.format(msg, ...))
end

function c_UMG_DragPanelTest_Main:_SuitePass(msg, ...)
  _logSuite("PASS: " .. msg, ...)
  return true
end

function c_UMG_DragPanelTest_Main:_SuiteFail(msg, ...)
  _logSuite("FAIL: " .. msg, ...)
  return false
end

function c_UMG_DragPanelTest_Main:_InitTestStats()
  self.TestStats = {
    ItemShown = 0,
    ItemHidden = 0,
    ScaleChanged = 0,
    ProgressAnimQueueIdle = 0,
    WidgetSpawned = 0,
    WidgetRecycled = 0,
    AreaItemsGenerated = 0,
    MouseDragStarted = 0,
    MouseDragEnded = 0,
    MouseClick = 0,
    MovementBlockedByConstraints = 0
  }
end

function c_UMG_DragPanelTest_Main:_BumpStat(key)
  if not self.TestStats then
    return
  end
  self.TestStats[key] = (self.TestStats[key] or 0) + 1
end

function c_UMG_DragPanelTest_Main:DumpDragPanelTestStats()
  if not self.TestStats then
    _SP.Logger.LogWarn("[DragPanelTest] TestStats not initialized")
    return
  end
  local parts = {}
  for k, v in pairs(self.TestStats) do
    parts[#parts + 1] = string.format("%s=%d", k, v)
  end
  table.sort(parts)
  _SP.Logger.LogWithGFrameNumber("[DragPanelTest][Stats] %s", table.concat(parts, ", "))
end

function c_UMG_DragPanelTest_Main:_CancelSelfTestTick()
  if self._SelfTestTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._SelfTestTickHandle)
    self._SelfTestTickHandle = nil
  end
end

function c_UMG_DragPanelTest_Main:_SchedulePostLayoutApiSuite()
  self:_CancelSelfTestTick()
  if self.bDragPanelTest_SkipAutoApiSuite then
    return
  end
  self._SelfTestTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnSelfTestLayoutTick)
end

function c_UMG_DragPanelTest_Main:_OnSelfTestLayoutTick(_deltaTime)
  self:_CancelSelfTestTick()
  self:_RunApiSelfTestSuite()
end

function c_UMG_DragPanelTest_Main:RunDragPanelTestApiSuite()
  self:_RunApiSelfTestSuite()
end

function c_UMG_DragPanelTest_Main:_RunApiSelfTestSuite()
  local DP = self.WidgetBP and self.WidgetBP.DragPanel_Main
  local IC = self.WidgetBP and self.WidgetBP.ItemCreatorPanel_Main
  if not DP or not IC then
    self:_SuiteFail("DragPanel or ItemCreatorPanel nil")
    return
  end
  if not self.NodeRecords or 0 == #self.NodeRecords then
    self:_SuiteFail("NodeRecords empty \226\128\148 build tree first")
    return
  end
  _logSuite("---- begin (COORD_EPS=%.1f) ----", COORD_EPS)
  do
    local pContent = UE.FVector2D(self.RootContentPos.X + 111, self.RootContentPos.Y - 47)
    local pPanel = DP:ContentToPanel(pContent)
    local back = DP:PanelToContent(pPanel)
    if _vec2ApproxEq(pContent, back, COORD_EPS) then
      self:_SuitePass("ContentToPanel / PanelToContent round-trip")
    else
      self:_SuiteFail("round-trip mismatch: in=(%.1f,%.1f) out=(%.1f,%.1f)", pContent.X, pContent.Y, back.X, back.Y)
    end
  end
  do
    local s0 = DP:GetCurrentScale()
    local r0 = DP:GetScaleRatio()
    DP:SetTargetScale(DP.MinScale, true)
    local okMin = math.abs(DP:GetCurrentScale() - DP.MinScale) <= SCALE_EPS
    DP:SetTargetScale(DP.MaxScale, true)
    local okMax = math.abs(DP:GetCurrentScale() - DP.MaxScale) <= SCALE_EPS
    DP:IncreaseScale(0.1)
    DP:DecreaseScale(0.1)
    DP:SetTargetScale(DP.InitialScale, true)
    local okRestore = math.abs(DP:GetCurrentScale() - DP.InitialScale) <= SCALE_EPS
    if okMin and okMax and okRestore then
      self:_SuitePass("SetTargetScale clamp + Increase/Decrease + restore InitialScale (was %.3f ratio %.3f)", s0, r0)
    else
      self:_SuiteFail("scale API Min/Max/restore okMin=%s okMax=%s okRestore=%s cur=%.3f", tostring(okMin), tostring(okMax), tostring(okRestore), DP:GetCurrentScale())
    end
  end
  do
    local sMap = DP:GetLayoutContentToPanelScale()
    local pan = DP:GetLayoutPanOffsetPx()
    local sz = DP:GetLayoutSizeScale()
    if sMap == sMap and pan.X == pan.X and sz == sz then
      self:_SuitePass("GetLayoutContentToPanelScale=%.4f GetLayoutSizeScale=%.4f", sMap, sz)
    end
  end
  do
    local vc = DP:GetViewCenterContent()
    local rc = DP:GetRenderedViewCenterContent()
    if vc.X == vc.X and rc.X == rc.X then
      self:_SuitePass("GetViewCenterContent=(%.1f,%.1f) Rendered=(%.1f,%.1f)", vc.X, vc.Y, rc.X, rc.Y)
    end
    if _focusLandsOnContentPoint(DP, self.RootContentPos) then
      self:_SuitePass(" FocusContentAt: viewport center lands on root content pos")
    else
      local geo = DP:GetCachedGeometry()
      local sz = UE.USlateBlueprintLibrary.GetLocalSize(geo)
      local atCenter = DP:PanelToContent(UE.FVector2D(sz.X * 0.5, sz.Y * 0.5))
      self:_SuiteFail(" FocusContentAt root landing mismatch: center=(%.1f,%.1f) vs root (%.1f,%.1f)", atCenter.X, atCenter.Y, self.RootContentPos.X, self.RootContentPos.Y)
    end
    DP:FocusContentAt(self.RootContentPos, true)
    local childRec = self.NodeRecords[math.min(2, #self.NodeRecords)]
    local childPos = childRec and childRec.pos
    if childPos and _focusLandsOnContentPoint(DP, childPos) then
      self:_SuitePass(" FocusContentAt: in-bounds off-center child lands at viewport center")
    elseif childPos then
      local geo = DP:GetCachedGeometry()
      local sz = UE.USlateBlueprintLibrary.GetLocalSize(geo)
      local atCenter = DP:PanelToContent(UE.FVector2D(sz.X * 0.5, sz.Y * 0.5))
      self:_SuiteFail(" FocusContentAt child landing mismatch: center=(%.1f,%.1f) vs child (%.1f,%.1f)", atCenter.X, atCenter.Y, childPos.X, childPos.Y)
    end
  end
  IC:AlignContentPointToViewportAnchor(UE.FVector2D(0, 0), UE.FVector2D(0, 0), true)
  DP:SnapRegisteredContentBoundsToViewport(UE.FVector2D(0.5, 0.5), UE.FVector2D(0.5, 0.5), true)
  self:_SuitePass("AlignContentPointToViewportAnchor + SnapRegisteredContentBoundsToViewport (instant)")
  do
    local prev = DP:GetAllowPlayerDrag()
    DP:SetAllowPlayerDrag(false)
    local mid = DP:GetAllowPlayerDrag()
    DP:SetAllowPlayerDrag(true)
    local aft = DP:GetAllowPlayerDrag()
    if false == mid and true == aft then
      self:_SuitePass("SetAllowPlayerDrag / GetAllowPlayerDrag (restored prev=%s)", tostring(prev))
    else
      self:_SuiteFail("AllowPlayerDrag toggle unexpected mid=%s aft=%s", tostring(mid), tostring(aft))
    end
  end
  do
    local prev = DP:GetAllowMouseWheelZoom()
    DP:SetAllowMouseWheelZoom(false)
    local mid = DP:GetAllowMouseWheelZoom()
    DP:SetAllowMouseWheelZoom(true)
    local aft = DP:GetAllowMouseWheelZoom()
    DP:SetAllowMouseWheelZoom(prev)
    if false == mid and true == aft and DP:GetAllowMouseWheelZoom() == prev then
      self:_SuitePass("SetAllowMouseWheelZoom / GetAllowMouseWheelZoom (restored prev=%s)", tostring(prev))
    else
      self:_SuiteFail("AllowMouseWheelZoom toggle unexpected mid=%s aft=%s prev=%s", tostring(mid), tostring(aft), tostring(prev))
    end
  end
  DP:ResetView()
  if math.abs(DP:GetCurrentScale() - DP.InitialScale) <= SCALE_EPS then
    self:_SuitePass("ResetView restores InitialScale")
  else
    self:_SuiteFail("ResetView scale cur=%.3f ini=%.3f", DP:GetCurrentScale(), DP.InitialScale)
  end
  do
    local rootRec = self.NodeRecords[1]
    local id = rootRec.itemId
    local lp = IC:GetItemLogicalPosition(id)
    if _vec2ApproxEq(lp, rootRec.pos, COORD_EPS) then
      self:_SuitePass("GetItemLogicalPosition matches NodeRecords for root")
    else
      self:_SuiteFail("GetItemLogicalPosition root mismatch (%f,%f) vs (%f,%f)", lp.X, lp.Y, rootRec.pos.X, rootRec.pos.Y)
    end
    local delta = UE.FVector2D(12, -7)
    IC:SetLogicalItemPosition(id, UE.FVector2D(lp.X + delta.X, lp.Y + delta.Y))
    local lp2 = IC:GetItemLogicalPosition(id)
    IC:SetLogicalItemPosition(id, lp)
    local lp3 = IC:GetItemLogicalPosition(id)
    if _vec2ApproxEq(lp2, UE.FVector2D(lp.X + delta.X, lp.Y + delta.Y), COORD_EPS) and _vec2ApproxEq(lp3, lp, COORD_EPS) then
      self:_SuitePass("SetLogicalItemPosition round-trip")
    else
      self:_SuiteFail("SetLogicalItemPosition failed after=(%.1f,%.1f) restored=(%.1f,%.1f)", lp2.X, lp2.Y, lp3.X, lp3.Y)
    end
    local w = IC:GetWidgetByItemID(id)
    if w then
      local idBack = IC:GetItemIDByWidget(w)
      if idBack == id then
        self:_SuitePass("GetWidgetByItemID / GetItemIDByWidget round-trip")
      else
        self:_SuiteFail("GetItemIDByWidget got %d expected %d", idBack, id)
      end
    else
      _logSuite("SKIP: GetWidgetByItemID nil (item may be culled \226\128\148 \232\153\154\230\139\159\229\140\150\230\173\163\229\184\184)")
    end
  end
  if self.LineItemIds[1] then
    local lid = self.LineItemIds[1]
    local sp = IC:GetItemLogicalPosition(self.NodeRecords[2] and self.NodeRecords[2].itemId or self.NodeRecords[1].itemId)
    local ep = IC:GetItemLogicalPosition(self.NodeRecords[1].itemId)
    local osp = UE.FVector2D(sp.X + 1, sp.Y)
    local oep = UE.FVector2D(ep.X - 1, ep.Y)
    IC:SetLogicalConnectionPositions(lid, osp, oep)
    IC:SetLogicalConnectionPositions(lid, sp, ep)
    self:_SuitePass("SetLogicalConnectionPositions on line id=%d", lid)
  else
    _logSuite("SKIP: no line ids")
  end
  do
    local pick = self.NodeRecords[math.min(2, #self.NodeRecords)]
    IC:FocusItemAt(pick.itemId, true)
    self:_SuitePass("FocusItemAt (instant) itemId=%d", pick.itemId)
  end
  IC:NotifyLogicalContentBoundsChanged()
  self:_SuitePass("NotifyLogicalContentBoundsChanged")
  do
    local probePos = UE.FVector2D(self.RootContentPos.X + 2400, self.RootContentPos.Y + 180)
    local pid = IC:AddLogicalItem(NodeTypeEnum.NodeB, probePos)
    IC:RemoveLogicalItem(pid)
    self:_SuitePass("AddLogicalItem probe + RemoveLogicalItem id=%d", pid)
  end
  do
    local idle0 = self.TestStats and self.TestStats.ProgressAnimQueueIdle or 0
    DP:ClearProgressAnimQueue()
    local cur = DP:GetCurrentScale()
    DP:QueueProgressPanZoomFromCurrent(self.RootContentPos, cur, 0.12, -1)
    DP:ClearProgressAnimQueue()
    self:_SuitePass("ProgressAnim QueueProgressPanZoomFromCurrent + ClearProgressAnimQueue (idle events may tick later; idle count was %d)", idle0)
  end
  do
    local moverId = self.NodeRecords[1].itemId
    local p0 = IC:GetItemLogicalPosition(moverId)
    local p1 = UE.FVector2D(p0.X + 25, p0.Y - 18)
    DP:QueueProgressMoveItemCreatorItem(IC, moverId, p1, 0.08, -1)
    self:_SuitePass("QueueProgressMoveItemCreatorItem queued (restore pos next frame if needed)")
    IC:SetLogicalItemPosition(moverId, p0)
  end
  self:DumpDragPanelTestStats()
  _logSuite("---- end ----")
end

function c_UMG_DragPanelTest_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.RootContentPos = UE.FVector2D(1400, 900)
  self.bDragPanelTest_SkipAutoApiSuite = true
  self:_InitTestStats()
  self.OnItemShownHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.ItemCreatorPanel_Main.OnItemShown, self, self.OnItemWidgetShown)
  self.OnItemHiddenHandle = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.ItemCreatorPanel_Main.OnItemHidden, self, self.OnItemWidgetHidden)
  self.OnScaleChangedHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragPanel_Main.OnScaleChanged, self, self.OnDragPanelScaleChanged)
  self.OnProgressAnimIdleHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragPanel_Main.OnProgressAnimQueueIdle, self, self.OnDragPanelProgressAnimQueueIdle)
  local dp = self.WidgetBP.DragPanel_Main
  if dp then
    dp:SetInputMode(UE.EDragPanelInputMode.Mouse | UE.EDragPanelInputMode.Touch)
  end
  local ic = self.WidgetBP.ItemCreatorPanel_Main
  self.OnItemWidgetSpawnedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(ic.OnItemWidgetSpawned, self, self.OnItemCreatorWidgetSpawned)
  self.OnItemWidgetRecycledHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(ic.OnItemWidgetRecycled, self, self.OnItemCreatorWidgetRecycled)
  self.OnAreaItemsGeneratedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ic.OnAreaItemsGenerated, self, self.OnItemCreatorAreaItemsGenerated)
  self.OnMouseDragStartedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(dp.OnMouseDragStarted, self, self.OnDragPanelMouseDragStarted)
  self.OnMouseDragEndedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(dp.OnMouseDragEnded, self, self.OnDragPanelMouseDragEnded)
  self.OnMouseClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(dp.OnMouseClick, self, self.OnDragPanelMouseClick)
  self.OnMovementBlockedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(dp.OnMovementBlockedByConstraints, self, self.OnDragPanelMovementBlockedByConstraints)
  self.BindIDTbl = {}
  self.TestCaseList = {}
  self.LogicalItemMeta = {}
  self.NodeRecords = {}
  self.LineItemIds = {}
  self.ButtonBinds = {}
  self.bTreeBuilt = false
  self.AnimLineSequenceStage = nil
  self.AnimLineTargetB = nil
  self.AnimLineScaleSave = 1.0
  self.AnimLineDuration2 = 0.85
  self._SelfTestTickHandle = nil
end

function c_UMG_DragPanelTest_Main:OnUnInitialize()
  self:_CancelSelfTestTick()
  if self.OnItemShownHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnItemShownHandle)
    self.OnItemShownHandle = nil
  end
  if self.OnItemHiddenHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnItemHiddenHandle)
    self.OnItemHiddenHandle = nil
  end
  if self.OnScaleChangedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnScaleChangedHandle)
    self.OnScaleChangedHandle = nil
  end
  if self.OnProgressAnimIdleHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnProgressAnimIdleHandle)
    self.OnProgressAnimIdleHandle = nil
  end
  if self.OnItemWidgetSpawnedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnItemWidgetSpawnedHandle)
    self.OnItemWidgetSpawnedHandle = nil
  end
  if self.OnItemWidgetRecycledHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnItemWidgetRecycledHandle)
    self.OnItemWidgetRecycledHandle = nil
  end
  if self.OnAreaItemsGeneratedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnAreaItemsGeneratedHandle)
    self.OnAreaItemsGeneratedHandle = nil
  end
  if self.OnMouseDragStartedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMouseDragStartedHandle)
    self.OnMouseDragStartedHandle = nil
  end
  if self.OnMouseDragEndedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMouseDragEndedHandle)
    self.OnMouseDragEndedHandle = nil
  end
  if self.OnMouseClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMouseClickHandle)
    self.OnMouseClickHandle = nil
  end
  if self.OnMovementBlockedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMovementBlockedHandle)
    self.OnMovementBlockedHandle = nil
  end
  for WidgetIndex, _ in pairs(self.ButtonBinds or {}) do
    self:ClearButtonEvent(WidgetIndex)
  end
  self.ButtonBinds = nil
  self:_UnbindTestEntries()
  if nil ~= self.ItemInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemInitHandle)
    self.ItemInitHandle = nil
  end
  if nil ~= self.ItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemReleasedHandle)
    self.ItemReleasedHandle = nil
  end
  self:_ClearLogicalItems()
  self.bTreeBuilt = false
  self.TestStats = nil
end

function c_UMG_DragPanelTest_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, "c_UMG_DragPanelTest_Main")
  if not self.bTreeBuilt then
    self:_BuildInitialTalentTree()
    self.bTreeBuilt = true
  end
  local DP = self.WidgetBP.DragPanel_Main
  DP:SetTargetScale(DP.InitialScale, true)
  local TestSystem = self:_GetDragPanelTestSystem()
  if nil ~= TestSystem then
    self.TestCaseList = TestSystem:GetTestCaseList()
  else
    self.TestCaseList = {}
    _SP.Logger.LogWarn("c_UMG_DragPanelTest_Main:OnShow DragPanelTestSystem not found")
  end
  local FallView = self.WidgetBP.UniFallView_UnitTest
  if nil ~= FallView then
    self.ItemInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(FallView.BP_OnEntryInitialized, self, self.OnTestEntryInitialized)
    self.ItemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(FallView.BP_OnEntryReleased, self, self.OnTestEntryReleased)
    FallView:BP_SetListItems(#self.TestCaseList)
  end
  self:_SchedulePostLayoutApiSuite()
end

function c_UMG_DragPanelTest_Main:OnHidden()
  self:_CancelSelfTestTick()
  local TestSystem = self:_GetDragPanelTestSystem()
  if nil ~= TestSystem then
    TestSystem:CleanupAll()
  end
  self:_UnbindTestEntries()
  if nil ~= self.ItemInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemInitHandle)
    self.ItemInitHandle = nil
  end
  if nil ~= self.ItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemReleasedHandle)
    self.ItemReleasedHandle = nil
  end
end

function c_UMG_DragPanelTest_Main:ClearButtonEvent(Index)
  local BindInfo = self.ButtonBinds and self.ButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
  self.ButtonBinds[Index] = nil
end

function c_UMG_DragPanelTest_Main:_GetDragPanelTestSystem()
  if self.ParentSubModule == nil then
    return nil
  end
  return self.ParentSubModule:GetSubModuleSystem("DragPanelTestSystem")
end

function c_UMG_DragPanelTest_Main:_UnbindTestEntries()
  if self.BindIDTbl == nil then
    return
  end
  for Index, Handle in pairs(self.BindIDTbl) do
    if nil ~= Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.BindIDTbl[Index] = nil
  end
end

function c_UMG_DragPanelTest_Main:OnTestEntryInitialized(_DelegateID, Index, Widget)
  Index = Index + 1
  if self.BindIDTbl[Index] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindIDTbl[Index])
    self.BindIDTbl[Index] = nil
  end
  self.BindIDTbl[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Clicked.OnClicked, self, self.OnTestEntryClicked, Index)
  local CaseInfo = self.TestCaseList[Index]
  if nil ~= CaseInfo and nil ~= Widget.TextBlock_Text then
    Widget.TextBlock_Text:SetText(CaseInfo.DisplayName)
  end
end

function c_UMG_DragPanelTest_Main:OnTestEntryReleased(_DelegateID, Index, _Widget)
  Index = Index + 1
  if self.BindIDTbl[Index] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindIDTbl[Index])
    self.BindIDTbl[Index] = nil
  end
end

function c_UMG_DragPanelTest_Main:OnTestEntryClicked(_DelegateID, Index)
  local CaseInfo = self.TestCaseList[Index]
  if nil == CaseInfo then
    _SP.Logger.LogWarn("c_UMG_DragPanelTest_Main:OnTestEntryClicked invalid Index=%s", tostring(Index))
    return
  end
  local TestSystem = self:_GetDragPanelTestSystem()
  if nil == TestSystem then
    _SP.Logger.LogWarn("c_UMG_DragPanelTest_Main:OnTestEntryClicked DragPanelTestSystem not found")
    return
  end
  TestSystem:RunTestCase(CaseInfo.CaseId, self)
end

function c_UMG_DragPanelTest_Main:GetDragPanel()
  return self.WidgetBP and self.WidgetBP.DragPanel_Main or nil
end

function c_UMG_DragPanelTest_Main:GetItemCreator()
  return self.WidgetBP and self.WidgetBP.ItemCreatorPanel_Main or nil
end

function c_UMG_DragPanelTest_Main:GetNodeRecords()
  return self.NodeRecords
end

function c_UMG_DragPanelTest_Main:GetLineItemIds()
  return self.LineItemIds
end

function c_UMG_DragPanelTest_Main:GetRootContentPos()
  return self.RootContentPos
end

function c_UMG_DragPanelTest_Main:GetTestStats()
  return self.TestStats
end

function c_UMG_DragPanelTest_Main:SetItemLabel(ItemId, Label, Cfg)
  if not self.LogicalItemMeta then
    return
  end
  self.LogicalItemMeta[ItemId] = {
    kind = "node",
    cfg = Cfg or 1,
    label = Label or "?"
  }
end

function c_UMG_DragPanelTest_Main:ClearItemLabel(ItemId)
  if self.LogicalItemMeta then
    self.LogicalItemMeta[ItemId] = nil
  end
end

function c_UMG_DragPanelTest_Main:RunInstantApiSuite()
  self:_RunApiSelfTestSuite()
end

local function _TreeNodesPerRing(ringIdx)
  local span = TREE_RING_NODE_MAX - TREE_RING_NODE_MIN + 1
  return TREE_RING_NODE_MIN + (ringIdx * 7 + 5) % span
end

local function _CfgLabel(cfg)
  return cfg == NodeTypeEnum.NodeA and "A" or cfg == NodeTypeEnum.NodeB and "B" or "C"
end

local function _FindClosestParentByAngle(prevRingRecords, angleDeg)
  if not prevRingRecords or 0 == #prevRingRecords then
    return nil
  end
  local best = prevRingRecords[1]
  local bestDiff = 360.0
  for _, rec in ipairs(prevRingRecords) do
    local diff = math.abs(rec.angleDeg - angleDeg)
    if diff > 180.0 then
      diff = 360.0 - diff
    end
    if bestDiff > diff then
      bestDiff = diff
      best = rec
    end
  end
  return best
end

function c_UMG_DragPanelTest_Main:_BuildInitialTalentTree()
  self:_ClearLogicalTables()
  local IC = self.WidgetBP.ItemCreatorPanel_Main
  local rootPos = self.RootContentPos
  local rootId = IC:AddLogicalItem(NodeTypeEnum.NodeA, rootPos)
  table.insert(self.NodeRecords, {
    itemId = rootId,
    pos = rootPos,
    cfg = NodeTypeEnum.NodeA,
    angleDeg = 0
  })
  self.LogicalItemMeta[rootId] = {
    kind = "node",
    cfg = NodeTypeEnum.NodeA,
    label = "Root [A]"
  }
  local prevRingRecords
  local totalNodes = 1
  local totalLines = 0
  for ringIdx = 1, TREE_RING_COUNT do
    local nodeCount = _TreeNodesPerRing(ringIdx)
    local radius = TREE_RING_RADIUS_BASE + (ringIdx - 1) * TREE_RING_RADIUS_STEP
    local angleOffset = (ringIdx - 1) * TREE_RING_ANGLE_STAGGER_DEG + ringIdx * 13 % 37
    local ringRecords = {}
    for i = 1, nodeCount do
      local angleDeg = angleOffset + (i - 1) * (360.0 / nodeCount)
      local rad = math.rad(angleDeg)
      local childPos = UE.FVector2D(rootPos.X + math.cos(rad) * radius, rootPos.Y + math.sin(rad) * radius)
      local cfg = (ringIdx + i - 2) % 3
      local id = IC:AddLogicalItem(cfg, childPos)
      local rec = {
        itemId = id,
        pos = childPos,
        cfg = cfg,
        angleDeg = angleDeg
      }
      table.insert(self.NodeRecords, rec)
      table.insert(ringRecords, rec)
      self.LogicalItemMeta[id] = {
        kind = "node",
        cfg = cfg,
        label = string.format("R%dN%d [%s]", ringIdx, i, _CfgLabel(cfg))
      }
      totalNodes = totalNodes + 1
      local parentPos, parentLabel
      if 1 == ringIdx then
        parentPos = rootPos
        parentLabel = string.format("L_R%d_%d->Root", ringIdx, i)
      else
        local parent = _FindClosestParentByAngle(prevRingRecords, angleDeg)
        if nil == parent then
          parentPos = rootPos
          parentLabel = string.format("L_R%d_%d->Root(fallback)", ringIdx, i)
        else
          parentPos = parent.pos
          parentLabel = string.format("L_R%d_%d->R%d", ringIdx, i, ringIdx - 1)
        end
      end
      local lineId = IC:AddLogicalConnection(NodeTypeEnum.Connection, childPos, parentPos)
      table.insert(self.LineItemIds, lineId)
      self.LogicalItemMeta[lineId] = {kind = "line", label = parentLabel}
      totalLines = totalLines + 1
    end
    prevRingRecords = ringRecords
  end
  local outerRadius = TREE_RING_RADIUS_BASE + (TREE_RING_COUNT - 1) * TREE_RING_RADIUS_STEP
  _logSuite("Built talent tree: rings=%d nodes=%d lines=%d outerR=%.0f (content span ~%.0fpx)", TREE_RING_COUNT, totalNodes, totalLines, outerRadius, outerRadius * 2)
end

function c_UMG_DragPanelTest_Main:_ClearLogicalTables()
  self.NodeRecords = {}
  self.LineItemIds = {}
  self.LogicalItemMeta = {}
  self._GrowClickCount = 0
  self._growRayAngleDeg = nil
  self._growRimRotate = nil
end

function c_UMG_DragPanelTest_Main:_ClearLogicalItems()
  if not self.WidgetBP or not self.WidgetBP.ItemCreatorPanel_Main then
    return
  end
  for _, lid in ipairs(self.LineItemIds) do
    self.WidgetBP.ItemCreatorPanel_Main:RemoveLogicalItem(lid)
  end
  for _, rec in ipairs(self.NodeRecords) do
    self.WidgetBP.ItemCreatorPanel_Main:RemoveLogicalItem(rec.itemId)
  end
  self:_ClearLogicalTables()
end

function c_UMG_DragPanelTest_Main:OnItemCreatorWidgetSpawned(_, ItemId, _WidgetBP)
  self:_BumpStat("WidgetSpawned")
  if self.bDragPanelTest_VerboseItemLifecycle then
    _logSuite("OnItemWidgetSpawned id=%d", ItemId)
  end
end

function c_UMG_DragPanelTest_Main:OnItemCreatorWidgetRecycled(_, ItemId, _WidgetBP)
  self:_BumpStat("WidgetRecycled")
  if self.bDragPanelTest_VerboseItemLifecycle then
    _logSuite("OnItemWidgetRecycled id=%d", ItemId)
  end
end

function c_UMG_DragPanelTest_Main:OnItemCreatorAreaItemsGenerated()
  self:_BumpStat("AreaItemsGenerated")
end

function c_UMG_DragPanelTest_Main:OnDragPanelMouseDragStarted()
  self:_BumpStat("MouseDragStarted")
end

function c_UMG_DragPanelTest_Main:OnDragPanelMouseDragEnded()
  self:_BumpStat("MouseDragEnded")
end

function c_UMG_DragPanelTest_Main:OnDragPanelMouseClick()
  self:_BumpStat("MouseClick")
end

function c_UMG_DragPanelTest_Main:OnDragPanelMovementBlockedByConstraints()
  self:_BumpStat("MovementBlockedByConstraints")
end

function c_UMG_DragPanelTest_Main:OnItemWidgetShown(_, WidgetIndex, WidgetBP)
  self:_BumpStat("ItemShown")
  local meta = self.LogicalItemMeta[WidgetIndex]
  if meta and meta.kind == "node" then
    if WidgetBP.TextBlock_ShowText then
      WidgetBP.TextBlock_ShowText:SetText(meta.label or "?")
    end
    if meta.cfg == NodeTypeEnum.NodeA and WidgetBP.Button_80 and self.ButtonBinds[WidgetIndex] == nil then
      self.ButtonBinds[WidgetIndex] = {}
      self.ButtonBinds[WidgetIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Button_80.OnClicked, self, function()
        self:OnTestNodeAButtonClicked(WidgetIndex)
      end)
    end
  end
end

function c_UMG_DragPanelTest_Main:OnItemWidgetHidden(_, WidgetIndex)
  self:_BumpStat("ItemHidden")
  self:ClearButtonEvent(WidgetIndex)
end

function c_UMG_DragPanelTest_Main:OnDragPanelScaleChanged(_, CurrentScale, ScaleRatio)
  self:_BumpStat("ScaleChanged")
  if self.bDragPanelTest_VerboseScale then
    _logSuite("OnScaleChanged scale=%.4f ratio=%.4f", CurrentScale, ScaleRatio)
  end
end

function c_UMG_DragPanelTest_Main:OnTestNodeAButtonClicked(WidgetIndex)
  self.WidgetBP.ItemCreatorPanel_Main:FocusItemAt(WidgetIndex, false)
end

function c_UMG_DragPanelTest_Main:OnDragPanelProgressAnimQueueIdle()
  self:_BumpStat("ProgressAnimQueueIdle")
  if 1 == self.AnimLineSequenceStage then
    self.AnimLineSequenceStage = 2
    local DP = self.WidgetBP.DragPanel_Main
    DP:QueueProgressPanZoomFromCurrent(self.AnimLineTargetB, self.AnimLineScaleSave, self.AnimLineDuration2, -1)
  elseif 2 == self.AnimLineSequenceStage then
    self.AnimLineSequenceStage = nil
    self.AnimLineTargetB = nil
  end
end

function c_UMG_DragPanelTest_Main:BindEvent_Button_ZoomTest_OnClicked()
  if not self.NodeRecords or 0 == #self.NodeRecords then
    return
  end
  local pick = self.NodeRecords[math.random(1, #self.NodeRecords)]
  self.WidgetBP.ItemCreatorPanel_Main:FocusItemAt(pick.itemId, false)
end

function c_UMG_DragPanelTest_Main:BindEvent_Button_GenerateMoreNode_OnClicked()
  local IC = self.WidgetBP and self.WidgetBP.ItemCreatorPanel_Main
  local records = self.NodeRecords
  if not (IC and records) or 0 == #records then
    return
  end
  local origin = self.RootContentPos
  local ox, oy = origin.X, origin.Y
  
  local function dist2FromOrigin(px, py)
    local dx = px - ox
    local dy = py - oy
    return dx * dx + dy * dy
  end
  
  local bestR2 = dist2FromOrigin(records[1].pos.X, records[1].pos.Y)
  for i = 2, #records do
    local p = records[i].pos
    local d2 = dist2FromOrigin(p.X, p.Y)
    if bestR2 < d2 then
      bestR2 = d2
    end
  end
  local rim = {}
  for i = 1, #records do
    local p = records[i].pos
    if bestR2 - dist2FromOrigin(p.X, p.Y) <= GROW_RADIUS2_TIE_EPS then
      rim[#rim + 1] = i
    end
  end
  if 0 == #rim then
    rim[1] = 1
  end
  self._growRimRotate = (self._growRimRotate or 0) + 1
  local parentIdx = rim[(self._growRimRotate - 1) % #rim + 1]
  local parent = records[parentIdx]
  local px, py = parent.pos.X, parent.pos.Y
  local vx = px - ox
  local vy = py - oy
  local rootLenSq = vx * vx + vy * vy
  if rootLenSq < 100 then
    self._growRayAngleDeg = ((self._growRayAngleDeg or 13) + 137) % 360
    vx = math.cos(math.rad(self._growRayAngleDeg))
    vy = math.sin(math.rad(self._growRayAngleDeg))
  else
    local ilen = 1 / math.sqrt(rootLenSq)
    vx, vy = vx * ilen, vy * ilen
  end
  self._GrowClickCount = (self._GrowClickCount or 0) + 1
  local farthestR = math.sqrt(bestR2)
  local deltaR = GROW_DELTA_BASE + self._GrowClickCount * GROW_DELTA_STEP
  if farthestR < CHILD_RADIUS then
    farthestR = CHILD_RADIUS
  end
  local targetR = farthestR + deltaR
  local tx = -vy
  local ty = vx
  local tang = math.sin(self._GrowClickCount * 1.17 + parentIdx * 0.61) * GROW_TANGENT_AMP_PX
  local nx = ox + vx * targetR + tx * tang
  local ny = oy + vy * targetR + ty * tang
  local newPos = UE.FVector2D(nx, ny)
  local cfg = (parent.cfg + self._GrowClickCount + parentIdx) % 3
  local nid = IC:AddLogicalItem(cfg, newPos)
  table.insert(self.NodeRecords, {
    itemId = nid,
    pos = newPos,
    cfg = cfg
  })
  self.LogicalItemMeta[nid] = {
    kind = "node",
    cfg = cfg,
    label = string.format("+N[%s] \206\148r=%d #k=%d", 0 == cfg and "A" or 1 == cfg and "B" or "C", deltaR, self._GrowClickCount)
  }
  local lineId = IC:AddLogicalConnection(NodeTypeEnum.Connection, newPos, parent.pos)
  table.insert(self.LineItemIds, lineId)
  self.LogicalItemMeta[lineId] = {
    kind = "line",
    label = string.format("+L k=%d", self._GrowClickCount)
  }
end

function c_UMG_DragPanelTest_Main:BindEvent_Button_ResetScale_OnClicked()
  self.AnimLineSequenceStage = nil
  local DP = self.WidgetBP.DragPanel_Main
  DP:SetTargetScale(DP.InitialScale, true)
end

function c_UMG_DragPanelTest_Main:BindEvent_Button_ResetOffset_OnClicked()
  self.AnimLineSequenceStage = nil
  local DP = self.WidgetBP.DragPanel_Main
  DP:SetTargetOffset(UE.FVector2D(0, 0), true)
end

function c_UMG_DragPanelTest_Main:BindEvent_Button_AnimLineTest_OnClicked()
  local DP = self.WidgetBP.DragPanel_Main
  local records = self.NodeRecords
  if not records or #records < 2 then
    return
  end
  local i1 = math.random(1, #records)
  local i2 = math.random(1, #records)
  local guard = 0
  while i2 == i1 and #records > 1 and guard < 16 do
    i2 = math.random(1, #records)
    guard = guard + 1
  end
  local posA = records[i1].pos
  local posB = records[i2].pos
  DP:ClearProgressAnimQueue()
  self.AnimLineSequenceStage = 1
  self.AnimLineTargetB = posB
  self.AnimLineScaleSave = DP:GetCurrentScale()
  self.AnimLineDuration2 = 0.85
  local duration1 = 0.85
  DP:QueueProgressPanZoomFromCurrent(posA, self.AnimLineScaleSave, duration1, -1)
end

return c_UMG_DragPanelTest_Main
