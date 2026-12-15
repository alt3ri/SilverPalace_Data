local s_UT_DP_DragPanelTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LOG_PREFIX = "[DragPanelTest][Suite]"
local NodeTypeEnum = {
  NodeA = 0,
  NodeB = 1,
  NodeC = 2,
  Connection = 3
}
local COORD_EPS = 4.0
local COORD_EPS_ANIM = 16.0
local SCALE_EPS = 0.03
local SCALE_EPS_ANIM = 0.06
local TEST_CASE_LIST = {
  {
    CaseId = "Coord_RoundTrip",
    DisplayName = "\229\157\144\230\160\135 Panel\226\134\148Content \229\190\128\232\191\148"
  },
  {
    CaseId = "Layout_MappingGetters",
    DisplayName = "\229\184\131\229\177\128\230\152\160\229\176\132 Getter \233\135\143\229\186\166"
  },
  {
    CaseId = "Scale_ClampMinMax",
    DisplayName = "\231\188\169\230\148\190 Min/Max \233\146\179\229\136\182"
  },
  {
    CaseId = "Scale_IncreaseDecrease",
    DisplayName = "\231\188\169\230\148\190 Increase/Decrease"
  },
  {
    CaseId = "Scale_PivotZoom",
    DisplayName = "\230\158\162\232\189\180\231\188\169\230\148\190(\231\130\185\228\184\141\229\138\168)"
  },
  {
    CaseId = "Scale_ZeroNegativeGuard",
    DisplayName = "\231\188\169\230\148\190 0/\232\180\159\230\149\176 \229\174\136\229\141\171\233\146\179\229\136\182"
  },
  {
    CaseId = "Focus_RootCenter",
    DisplayName = "FocusContentAt \230\160\185\226\134\146\232\167\134\229\191\131"
  },
  {
    CaseId = "Focus_OffCenterChild",
    DisplayName = "FocusContentAt \231\166\187\229\191\131\229\173\144\232\138\130\231\130\185"
  },
  {
    CaseId = "Align_AnchorTopLeft",
    DisplayName = "\229\175\185\233\189\144 \229\134\133\229\174\185\231\130\185\226\134\146\232\167\134\229\143\163\229\183\166\228\184\138"
  },
  {
    CaseId = "Snap_ContentBoundsCenter",
    DisplayName = "Snap \229\134\133\229\174\185\232\190\185\231\149\140\226\134\146\232\167\134\229\191\131"
  },
  {
    CaseId = "ResetView_Restore",
    DisplayName = "ResetView \229\164\141\228\189\141"
  },
  {
    CaseId = "SetTargetOffset_RoundTrip",
    DisplayName = "\230\151\167\229\188\143 Offset \229\190\128\232\191\148"
  },
  {
    CaseId = "PanByAxis_Accumulate",
    DisplayName = "PanViewByAxis \231\180\175\229\138\160\229\185\179\231\167\187"
  },
  {
    CaseId = "Constraint_FarOutsideClamped",
    DisplayName = "\232\182\133\231\149\140\229\175\185\231\132\166\232\162\171\229\174\137\229\133\168\229\140\186\233\146\179\229\136\182"
  },
  {
    CaseId = "GatherContentBounds_Valid",
    DisplayName = "GatherContentBounds \230\156\137\230\149\136"
  },
  {
    CaseId = "ManualContentBounds_SetClear",
    DisplayName = "\230\137\139\229\138\168\229\134\133\229\174\185\232\190\185\231\149\140 \232\174\190\231\189\174/\230\184\133\233\153\164"
  },
  {
    CaseId = "AllowPlayerDrag_Toggle",
    DisplayName = "AllowPlayerDrag \229\188\128\229\133\179"
  },
  {
    CaseId = "AllowMouseWheelZoom_Toggle",
    DisplayName = "\230\187\154\232\189\174\231\188\169\230\148\190\229\188\128\229\133\179"
  },
  {
    CaseId = "InputMode_Flags",
    DisplayName = "InputMode \228\189\141\230\142\169\231\160\129\231\187\132\229\144\136"
  },
  {
    CaseId = "Anim_PanZoom_Single",
    DisplayName = "\229\138\168\231\148\187 \229\141\149\230\174\181 PanZoom \232\144\189\231\130\185"
  },
  {
    CaseId = "Anim_PanZoom_Chain",
    DisplayName = "\229\138\168\231\148\187 \228\184\164\230\174\181\233\147\190\229\188\143 PanZoom"
  },
  {
    CaseId = "Anim_MoveItem",
    DisplayName = "\229\138\168\231\148\187 MoveItem \232\138\130\231\130\185\228\189\141\231\167\187"
  },
  {
    CaseId = "Anim_ZeroDuration",
    DisplayName = "\229\138\168\231\148\187 Duration=0 \231\158\172\230\151\182"
  },
  {
    CaseId = "Anim_ClearQueue",
    DisplayName = "\229\138\168\231\148\187 \230\184\133\231\169\186\233\152\159\229\136\151"
  },
  {
    CaseId = "Anim_RemoveCommand",
    DisplayName = "\229\138\168\231\148\187 \231\167\187\233\153\164\230\140\135\229\174\154\229\145\189\228\187\164"
  },
  {
    CaseId = "Anim_InterruptByInput",
    DisplayName = "\229\138\168\231\148\187 \231\142\169\229\174\182\232\190\147\229\133\165\230\137\147\230\150\173"
  },
  {
    CaseId = "IC_AddRemove",
    DisplayName = "\230\157\161\231\155\174 Add/Remove \232\174\161\230\149\176"
  },
  {
    CaseId = "IC_LogicalPos_RoundTrip",
    DisplayName = "\233\128\187\232\190\145\229\157\144\230\160\135 Set/Get \229\190\128\232\191\148"
  },
  {
    CaseId = "IC_Connection_Endpoints",
    DisplayName = "\232\191\158\231\186\191\231\171\175\231\130\185 Set/Get"
  },
  {
    CaseId = "IC_WidgetID_RoundTrip",
    DisplayName = "Widget\226\134\148ItemID \229\190\128\232\191\148"
  },
  {
    CaseId = "IC_SlotLayout_Override",
    DisplayName = "\230\157\161\231\155\174\230\167\189\229\184\131\229\177\128\232\166\134\231\155\150"
  },
  {
    CaseId = "IC_ExcludeAutoDestroy",
    DisplayName = "\230\157\161\231\155\174\230\142\146\233\153\164\232\135\170\229\138\168\233\148\128\230\175\129"
  },
  {
    CaseId = "IC_FocusItemAt",
    DisplayName = "FocusItemAt \229\175\185\231\132\166\230\157\161\231\155\174"
  },
  {
    CaseId = "IC_NotifyBoundsChanged",
    DisplayName = "\233\128\154\231\159\165\229\134\133\229\174\185\232\190\185\231\149\140\229\143\152\230\155\180"
  },
  {
    CaseId = "Virt_FarOffscreenCulled",
    DisplayName = "\232\153\154\230\139\159\229\140\150 \232\191\156\229\177\143\229\164\150\232\162\171\229\137\148\233\153\164"
  },
  {
    CaseId = "Virt_BulkSpawnInView",
    DisplayName = "\232\153\154\230\139\159\229\140\150 \232\167\134\229\134\133\230\137\185\233\135\143\231\148\159\230\136\144"
  },
  {
    CaseId = "Virt_ScrollReveal",
    DisplayName = "\232\153\154\230\139\159\229\140\150 \230\187\154\229\138\168\230\143\173\231\164\186\229\155\158\230\148\182"
  },
  {
    CaseId = "Virt_IntersectCullQuery",
    DisplayName = "\232\153\154\230\139\159\229\140\150 Cull \231\155\184\228\186\164\230\159\165\232\175\162"
  },
  {
    CaseId = "Edge_InvalidItemId",
    DisplayName = "\232\190\185\231\149\140 \233\157\158\230\179\149 ItemId \228\184\141\229\180\169"
  },
  {
    CaseId = "Edge_DegenerateConnection",
    DisplayName = "\232\190\185\231\149\140 \233\155\182\233\149\191\232\191\158\231\186\191"
  },
  {
    CaseId = "Edge_ExtremeCoordinates",
    DisplayName = "\232\190\185\231\149\140 \230\158\129\229\164\167\229\157\144\230\160\135"
  },
  {
    CaseId = "Edge_RapidAddRemove",
    DisplayName = "\232\190\185\231\149\140 \233\171\152\233\162\145\229\162\158\229\136\160"
  },
  {
    CaseId = "Run_InstantApiSuite",
    DisplayName = "\226\152\133 \232\183\145\229\133\168\233\131\168\231\158\172\230\151\182 API \232\135\170\230\163\128"
  },
  {
    CaseId = "Cleanup_Restore",
    DisplayName = "\226\152\133 \230\184\133\231\144\134\229\185\182\229\164\141\228\189\141\232\167\134\229\155\190"
  }
}

function s_UT_DP_DragPanelTestSystem:OnConstruct()
  self._Timers = {}
  self._TempItemIds = {}
  self.CurrentCase = nil
  self._Baseline = nil
  self._Ctx = nil
end

function s_UT_DP_DragPanelTestSystem:OnUnInitialize()
  self:CleanupAll()
  self._Ctx = nil
end

function s_UT_DP_DragPanelTestSystem:_Log(msg, ...)
  if select("#", ...) > 0 then
    _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. string.format(msg, ...))
  else
    _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. tostring(msg))
  end
end

function s_UT_DP_DragPanelTestSystem:_Pass(msg, ...)
  self:_Log("PASS [" .. tostring(self.CurrentCase) .. "] " .. msg, ...)
  return true
end

function s_UT_DP_DragPanelTestSystem:_Fail(msg, ...)
  self:_Log("FAIL [" .. tostring(self.CurrentCase) .. "] " .. msg, ...)
  return false
end

local function _vec2ApproxEq(a, b, eps)
  eps = eps or COORD_EPS
  return eps >= math.abs(a.X - b.X) and eps >= math.abs(a.Y - b.Y)
end

function s_UT_DP_DragPanelTestSystem:OnCoreTick(DeltaTime)
  local Timers = self._Timers
  if nil == Timers then
    return
  end
  for i = 1, #Timers do
    if self._Timers ~= Timers then
      return
    end
    local Timer = Timers[i]
    if nil ~= Timer and Timer:IsStart() then
      Timer:TickEvent(DeltaTime)
    end
  end
  if self._Timers == Timers then
    for i = #Timers, 1, -1 do
      if not Timers[i]:IsStart() then
        table.remove(Timers, i)
      end
    end
  end
end

function s_UT_DP_DragPanelTestSystem:_ScheduleDelay(Delay, Method, ...)
  local Timer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  Timer:Bind(self, Method, ...)
  Timer:Start(false, Delay or 0)
  self._Timers = self._Timers or {}
  table.insert(self._Timers, Timer)
  return Timer
end

function s_UT_DP_DragPanelTestSystem:_ClearTimers()
  self._Timers = {}
end

function s_UT_DP_DragPanelTestSystem:_DP()
  return self._Ctx and self._Ctx:GetDragPanel() or nil
end

function s_UT_DP_DragPanelTestSystem:_IC()
  return self._Ctx and self._Ctx:GetItemCreator() or nil
end

function s_UT_DP_DragPanelTestSystem:_Records()
  return self._Ctx and self._Ctx:GetNodeRecords() or {}
end

function s_UT_DP_DragPanelTestSystem:_Lines()
  return self._Ctx and self._Ctx:GetLineItemIds() or {}
end

function s_UT_DP_DragPanelTestSystem:_RootPos()
  return self._Ctx and self._Ctx:GetRootContentPos() or UE.FVector2D(0, 0)
end

function s_UT_DP_DragPanelTestSystem:_Stats()
  return self._Ctx and self._Ctx:GetTestStats() or {}
end

function s_UT_DP_DragPanelTestSystem:_AddTempItem(cfg, pos, label)
  local IC = self:_IC()
  if nil == IC then
    return nil
  end
  local id = IC:AddLogicalItem(cfg, pos)
  table.insert(self._TempItemIds, id)
  if label and self._Ctx then
    self._Ctx:SetItemLabel(id, label, cfg)
  end
  return id
end

function s_UT_DP_DragPanelTestSystem:_RemoveTempItem(id)
  local IC = self:_IC()
  if IC and id then
    IC:RemoveLogicalItem(id)
  end
  for i = #self._TempItemIds, 1, -1 do
    if self._TempItemIds[i] == id then
      table.remove(self._TempItemIds, i)
    end
  end
  if self._Ctx and id then
    self._Ctx:ClearItemLabel(id)
  end
end

function s_UT_DP_DragPanelTestSystem:_ClearTempItems()
  local IC = self:_IC()
  for _, id in ipairs(self._TempItemIds) do
    if IC then
      IC:RemoveLogicalItem(id)
    end
    if self._Ctx then
      self._Ctx:ClearItemLabel(id)
    end
  end
  self._TempItemIds = {}
end

function s_UT_DP_DragPanelTestSystem:_CaptureBaseline(DP)
  if self._Baseline ~= nil or nil == DP then
    return
  end
  self._Baseline = {
    InitialScale = DP.InitialScale,
    MinScale = DP.MinScale,
    MaxScale = DP.MaxScale,
    bAllowPlayerDrag = DP:GetAllowPlayerDrag(),
    bAllowMouseWheelZoom = DP:GetAllowMouseWheelZoom(),
    InputMode = DP.InputMode,
    bSnapCancelOnInput = DP.bSnapCancelOnInput,
    bApplyScaleInterpolation = DP.bApplyScaleInterpolation,
    bApplyViewCenterInterpolation = DP.bApplyViewCenterInterpolation
  }
end

function s_UT_DP_DragPanelTestSystem:_RestoreBaseline(DP)
  local b = self._Baseline
  if nil == b or nil == DP then
    return
  end
  DP.bSnapCancelOnInput = b.bSnapCancelOnInput
  DP.bApplyScaleInterpolation = b.bApplyScaleInterpolation
  DP.bApplyViewCenterInterpolation = b.bApplyViewCenterInterpolation
  DP.InputMode = b.InputMode
  DP:SetAllowPlayerDrag(b.bAllowPlayerDrag)
  DP:SetAllowMouseWheelZoom(b.bAllowMouseWheelZoom)
  DP:SetContentBoundsForDamping(UE.FVector2D(0, 0), UE.FVector2D(0, 0), false)
end

function s_UT_DP_DragPanelTestSystem:CleanupAll()
  self:_ClearTimers()
  self:_ClearTempItems()
  local DP = self:_DP()
  if nil ~= DP then
    DP:ClearProgressAnimQueue()
    self:_RestoreBaseline(DP)
    DP:SetTargetScale(DP.InitialScale, true)
  end
  self.CurrentCase = nil
end

function s_UT_DP_DragPanelTestSystem:GetTestCaseList()
  return TEST_CASE_LIST
end

function s_UT_DP_DragPanelTestSystem:_Run_Coord_RoundTrip()
  local DP = self:_DP()
  local root = self:_RootPos()
  local samples = {
    UE.FVector2D(root.X, root.Y),
    UE.FVector2D(root.X + 137, root.Y - 89),
    UE.FVector2D(root.X - 640, root.Y + 410)
  }
  local allOk = true
  for _, c in ipairs(samples) do
    local back = DP:PanelToContent(DP:ContentToPanel(c))
    if not _vec2ApproxEq(c, back, COORD_EPS) then
      allOk = false
      self:_Fail("\229\190\128\232\191\148\229\164\177\233\133\141 in=(%.1f,%.1f) out=(%.1f,%.1f)", c.X, c.Y, back.X, back.Y)
    end
  end
  if allOk then
    self:_Pass("%d \228\184\170\233\135\135\230\160\183\231\130\185 Content\226\134\148Panel \229\190\128\232\191\148\228\184\128\232\135\180", #samples)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Layout_MappingGetters()
  local DP = self:_DP()
  local sMap = DP:GetLayoutContentToPanelScale()
  local pan = DP:GetLayoutPanOffsetPx()
  local sz = DP:GetLayoutSizeScale()
  DP:SetTargetScale(DP.MaxScale, true)
  local sMapMax = DP:GetLayoutContentToPanelScale()
  DP:SetTargetScale(DP.InitialScale, true)
  if sMap == sMap and sz == sz and pan.X == pan.X and sMap <= sMapMax then
    self:_Pass("C2P=%.4f SizeScale=%.4f Pan=(%.1f,%.1f) \230\148\190\229\164\167\229\144\142C2P=%.4f", sMap, sz, pan.X, pan.Y, sMapMax)
  else
    self:_Fail("\229\184\131\229\177\128\230\152\160\229\176\132 Getter \229\188\130\229\184\184 C2P=%.4f max=%.4f", sMap, sMapMax)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Scale_ClampMinMax()
  local DP = self:_DP()
  DP:SetTargetScale(DP.MinScale - 5.0, true)
  local okMin = math.abs(DP:GetCurrentScale() - DP.MinScale) <= SCALE_EPS
  DP:SetTargetScale(DP.MaxScale + 5.0, true)
  local okMax = math.abs(DP:GetCurrentScale() - DP.MaxScale) <= SCALE_EPS
  DP:SetTargetScale(DP.InitialScale, true)
  if okMin and okMax then
    self:_Pass("\228\189\142\228\186\142 Min \233\146\179\229\136\176 %.3f\239\188\140\233\171\152\228\186\142 Max \233\146\179\229\136\176 %.3f", DP.MinScale, DP.MaxScale)
  else
    self:_Fail("\233\146\179\229\136\182\229\164\177\232\180\165 okMin=%s okMax=%s cur=%.3f", tostring(okMin), tostring(okMax), DP:GetCurrentScale())
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Scale_IncreaseDecrease()
  local DP = self:_DP()
  DP:SetTargetScale(DP.InitialScale, true)
  local s0 = DP:GetCurrentScale()
  DP:IncreaseScale(0.2)
  local up = DP:GetCurrentScale()
  DP:DecreaseScale(0.2)
  local back = DP:GetCurrentScale()
  DP:SetTargetScale(DP.InitialScale, true)
  if up > s0 + SCALE_EPS and up > back then
    self:_Pass("Increase %.3f\226\134\146%.3f \229\144\142 Decrease\226\134\146%.3f", s0, up, back)
  else
    self:_Fail("Increase/Decrease \230\151\160\230\149\136 s0=%.3f up=%.3f back=%.3f", s0, up, back)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Scale_PivotZoom()
  local DP = self:_DP()
  DP:SetTargetScale(DP.InitialScale, true)
  local geo = DP:GetCachedGeometry()
  local sz = UE.USlateBlueprintLibrary.GetLocalSize(geo)
  local pivot = UE.FVector2D(sz.X * 0.25, sz.Y * 0.75)
  local contentAtPivot0 = DP:PanelToContent(pivot)
  DP:IncreaseScaleAt(0.3, pivot)
  local contentAtPivot1 = DP:PanelToContent(pivot)
  DP:SetTargetScale(DP.InitialScale, true)
  if _vec2ApproxEq(contentAtPivot0, contentAtPivot1, COORD_EPS * 2) then
    self:_Pass("\230\158\162\232\189\180\229\164\132\229\134\133\229\174\185\231\130\185\231\188\169\230\148\190\229\137\141\229\144\142\228\184\141\229\138\168 (%.1f,%.1f)", contentAtPivot0.X, contentAtPivot0.Y)
  else
    self:_Fail("\230\158\162\232\189\180\230\188\130\231\167\187 before=(%.1f,%.1f) after=(%.1f,%.1f)", contentAtPivot0.X, contentAtPivot0.Y, contentAtPivot1.X, contentAtPivot1.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Scale_ZeroNegativeGuard()
  local DP = self:_DP()
  DP:SetTargetScale(0, true)
  local okZero = DP:GetCurrentScale() >= DP.MinScale - SCALE_EPS
  DP:SetTargetScale(-3.0, true)
  local okNeg = DP:GetCurrentScale() >= DP.MinScale - SCALE_EPS
  DP:SetTargetScale(DP.InitialScale, true)
  if okZero and okNeg then
    self:_Pass("\231\188\169\230\148\190 0/\232\180\159\230\149\176 \232\162\171\233\146\179\229\136\176 >= MinScale(%.3f)", DP.MinScale)
  else
    self:_Fail("\231\188\169\230\148\190\229\174\136\229\141\171\229\164\177\232\180\165 okZero=%s okNeg=%s cur=%.3f", tostring(okZero), tostring(okNeg), DP:GetCurrentScale())
  end
end

function s_UT_DP_DragPanelTestSystem:_FocusLandsOn(DP, targetPos, eps)
  DP:FocusContentAt(targetPos, true)
  local geo = DP:GetCachedGeometry()
  local sz = UE.USlateBlueprintLibrary.GetLocalSize(geo)
  local atCenter = DP:PanelToContent(UE.FVector2D(sz.X * 0.5, sz.Y * 0.5))
  return _vec2ApproxEq(atCenter, targetPos, eps or COORD_EPS * 3), atCenter
end

function s_UT_DP_DragPanelTestSystem:_Run_Focus_RootCenter()
  local DP = self:_DP()
  local ok, atCenter = self:_FocusLandsOn(DP, self:_RootPos())
  if ok then
    self:_Pass("\230\160\185\232\138\130\231\130\185\229\175\185\233\189\144\232\167\134\229\143\163\228\184\173\229\191\131")
  else
    self:_Fail("\230\160\185\232\138\130\231\130\185\230\156\170\232\144\189\228\184\173\229\191\131 center=(%.1f,%.1f)", atCenter.X, atCenter.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Focus_OffCenterChild()
  local DP = self:_DP()
  local records = self:_Records()
  if #records < 2 then
    self:_Fail("\232\138\130\231\130\185\228\184\141\232\182\179\239\188\140\229\133\136\230\158\132\230\160\145")
    return
  end
  DP:FocusContentAt(self:_RootPos(), true)
  local childPos = records[math.min(3, #records)].pos
  local ok, atCenter = self:_FocusLandsOn(DP, childPos)
  if ok then
    self:_Pass("\231\166\187\229\191\131\229\173\144\232\138\130\231\130\185\229\175\185\233\189\144\232\167\134\229\143\163\228\184\173\229\191\131 (%.1f,%.1f)", childPos.X, childPos.Y)
  else
    self:_Fail("\229\173\144\232\138\130\231\130\185\230\156\170\232\144\189\228\184\173\229\191\131 center=(%.1f,%.1f) vs (%.1f,%.1f)", atCenter.X, atCenter.Y, childPos.X, childPos.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Align_AnchorTopLeft()
  local DP = self:_DP()
  local target = self:_RootPos()
  DP:AlignContentPointToViewportAnchor(target, UE.FVector2D(0, 0), true)
  local atTopLeft = DP:PanelToContent(UE.FVector2D(0, 0))
  if _vec2ApproxEq(atTopLeft, target, COORD_EPS * 3) then
    self:_Pass("\229\134\133\229\174\185\231\130\185\229\175\185\233\189\144\229\136\176\232\167\134\229\143\163\229\183\166\228\184\138\232\167\146 (%.1f,%.1f)", target.X, target.Y)
  else
    self:_Fail("\229\183\166\228\184\138\229\175\185\233\189\144\229\164\177\233\133\141 got=(%.1f,%.1f) want=(%.1f,%.1f)", atTopLeft.X, atTopLeft.Y, target.X, target.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Snap_ContentBoundsCenter()
  local DP = self:_DP()
  DP:SnapRegisteredContentBoundsToViewport(UE.FVector2D(0.5, 0.5), UE.FVector2D(0.5, 0.5), true)
  local omin, omax, hasBounds = DP:GatherContentBounds()
  if hasBounds then
    local center = UE.FVector2D((omin.X + omax.X) * 0.5, (omin.Y + omax.Y) * 0.5)
    local geo = DP:GetCachedGeometry()
    local sz = UE.USlateBlueprintLibrary.GetLocalSize(geo)
    local atCenter = DP:PanelToContent(UE.FVector2D(sz.X * 0.5, sz.Y * 0.5))
    if _vec2ApproxEq(atCenter, center, COORD_EPS * 6) then
      self:_Pass("\229\134\133\229\174\185\232\190\185\231\149\140\228\184\173\229\191\131\229\144\184\233\153\132\229\136\176\232\167\134\229\143\163\228\184\173\229\191\131 (%.1f,%.1f)", center.X, center.Y)
    else
      self:_Fail("Snap \229\164\177\233\133\141 center=(%.1f,%.1f) view=(%.1f,%.1f)", center.X, center.Y, atCenter.X, atCenter.Y)
    end
  else
    self:_Pass("Snap \232\176\131\231\148\168\230\151\160\229\134\133\229\174\185\232\190\185\231\149\140\239\188\136\231\169\186\230\160\145\239\188\140\228\184\141\230\138\155\233\148\153\229\141\179\233\128\154\232\191\135\239\188\137")
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_ResetView_Restore()
  local DP = self:_DP()
  DP:SetTargetScale(DP.MaxScale, true)
  DP:FocusContentAt(UE.FVector2D(self:_RootPos().X + 800, self:_RootPos().Y + 600), true)
  DP:ResetView()
  local okScale = math.abs(DP:GetCurrentScale() - DP.InitialScale) <= SCALE_EPS
  local vc = DP:GetViewCenterContent()
  local okOffset = _vec2ApproxEq(vc, UE.FVector2D(0, 0), COORD_EPS * 4)
  if okScale and okOffset then
    self:_Pass("ResetView \229\164\141\228\189\141 InitialScale \228\184\142\233\155\182\229\185\179\231\167\187")
  else
    self:_Fail("ResetView \229\188\130\229\184\184 scale=%.3f vc=(%.1f,%.1f)", DP:GetCurrentScale(), vc.X, vc.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_SetTargetOffset_RoundTrip()
  local DP = self:_DP()
  local off = UE.FVector2D(123, -77)
  DP:SetTargetOffset(off, true)
  local cur = DP:GetCurrentOffset()
  DP:SetTargetOffset(UE.FVector2D(0, 0), true)
  local back = DP:GetCurrentOffset()
  if _vec2ApproxEq(cur, off, COORD_EPS * 4) and _vec2ApproxEq(back, UE.FVector2D(0, 0), COORD_EPS * 4) then
    self:_Pass("SetTargetOffset \229\134\153\229\133\165\229\185\182\229\164\141\233\155\182 cur=(%.1f,%.1f)", cur.X, cur.Y)
  else
    self:_Fail("Offset \229\190\128\232\191\148\229\164\177\233\133\141 cur=(%.1f,%.1f) back=(%.1f,%.1f)", cur.X, cur.Y, back.X, back.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_PanByAxis_Accumulate()
  local DP = self:_DP()
  DP:FocusContentAt(self:_RootPos(), true)
  local before = DP:GetViewCenterContent()
  DP:PanViewByAxis(UE.FVector2D(1, 1), 400, 0.5)
  local after = DP:GetViewCenterContent()
  if after.X > before.X + 1.0 and after.Y > before.Y + 1.0 then
    self:_Pass("PanViewByAxis \231\180\175\229\138\160\229\185\179\231\167\187 (%.1f,%.1f)\226\134\146(%.1f,%.1f)", before.X, before.Y, after.X, after.Y)
  else
    self:_Fail("PanViewByAxis \230\156\170\231\148\159\230\149\136 before=(%.1f,%.1f) after=(%.1f,%.1f)", before.X, before.Y, after.X, after.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Constraint_FarOutsideClamped()
  local DP = self:_DP()
  local stats = self:_Stats()
  local blocked0 = stats.MovementBlockedByConstraints or 0
  local omin, omax, hasBounds = DP:GatherContentBounds()
  local far = UE.FVector2D((omax.X or 0) + 100000, (omax.Y or 0) + 100000)
  DP:FocusContentAt(far, true)
  local vc = DP:GetViewCenterContent()
  if hasBounds then
    local clamped = vc.X < far.X - 1000 and vc.Y < far.Y - 1000
    if clamped then
      self:_Pass("\232\182\133\231\149\140\229\175\185\231\132\166\232\162\171\229\174\137\229\133\168\229\140\186\233\146\179\229\136\182 want=(%.0f,%.0f) got=(%.1f,%.1f) blocked\206\148=%d", far.X, far.Y, vc.X, vc.Y, (stats.MovementBlockedByConstraints or 0) - blocked0)
    else
      self:_Fail("\230\156\170\232\167\129\233\146\179\229\136\182 got=(%.1f,%.1f)", vc.X, vc.Y)
    end
  else
    self:_Pass("\230\151\160\229\134\133\229\174\185\232\190\185\231\149\140\239\188\136\231\169\186\230\160\145\239\188\137\239\188\155FocusContentAt \228\184\141\230\138\155\233\148\153")
  end
  DP:FocusContentAt(self:_RootPos(), true)
end

function s_UT_DP_DragPanelTestSystem:_Run_GatherContentBounds_Valid()
  local DP = self:_DP()
  local omin, omax, hasBounds = DP:GatherContentBounds()
  if hasBounds and omax.X > omin.X and omax.Y > omin.Y then
    self:_Pass("\229\134\133\229\174\185 AABB \230\156\137\230\149\136 min=(%.0f,%.0f) max=(%.0f,%.0f)", omin.X, omin.Y, omax.X, omax.Y)
  else
    self:_Fail("\229\134\133\229\174\185 AABB \230\151\160\230\149\136 has=%s", tostring(hasBounds))
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_ManualContentBounds_SetClear()
  local DP = self:_DP()
  local root = self:_RootPos()
  DP:SetContentBoundsForDamping(UE.FVector2D(root.X - 50, root.Y - 50), UE.FVector2D(root.X + 50, root.Y + 50), true)
  DP:SetContentBoundsForDamping(UE.FVector2D(0, 0), UE.FVector2D(0, 0), false)
  self:_Pass("\230\137\139\229\138\168\229\134\133\229\174\185\232\190\185\231\149\140 \232\174\190\231\189\174/\230\184\133\233\153\164 \228\184\141\230\138\155\233\148\153")
end

function s_UT_DP_DragPanelTestSystem:_Run_AllowPlayerDrag_Toggle()
  local DP = self:_DP()
  DP:SetAllowPlayerDrag(false)
  local mid = DP:GetAllowPlayerDrag()
  DP:SetAllowPlayerDrag(true)
  local aft = DP:GetAllowPlayerDrag()
  if false == mid and true == aft then
    self:_Pass("AllowPlayerDrag false\226\134\146true \230\173\163\231\161\174\232\175\187\229\155\158")
  else
    self:_Fail("AllowPlayerDrag \229\188\130\229\184\184 mid=%s aft=%s", tostring(mid), tostring(aft))
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_AllowMouseWheelZoom_Toggle()
  local DP = self:_DP()
  local prev = DP:GetAllowMouseWheelZoom()
  DP:SetAllowMouseWheelZoom(false)
  local mid = DP:GetAllowMouseWheelZoom()
  DP:SetAllowMouseWheelZoom(true)
  local aft = DP:GetAllowMouseWheelZoom()
  DP:SetAllowMouseWheelZoom(prev)
  if false == mid and true == aft and DP:GetAllowMouseWheelZoom() == prev then
    self:_Pass("AllowMouseWheelZoom false\226\134\146true \230\173\163\231\161\174\232\175\187\229\155\158 (prev=%s)", tostring(prev))
  else
    self:_Fail("AllowMouseWheelZoom \229\188\130\229\184\184 mid=%s aft=%s prev=%s", tostring(mid), tostring(aft), tostring(prev))
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_InputMode_Flags()
  local DP = self:_DP()
  DP:SetInputMode(UE.EDragPanelInputMode.Mouse | UE.EDragPanelInputMode.Touch | UE.EDragPanelInputMode.Gamepad)
  local hasMouse = DP:IsInputModeEnabled(UE.EDragPanelInputMode.Mouse)
  local hasTouch = DP:IsInputModeEnabled(UE.EDragPanelInputMode.Touch)
  local hasPad = DP:IsInputModeEnabled(UE.EDragPanelInputMode.Gamepad)
  DP:SetInputMode(UE.EDragPanelInputMode.Mouse)
  local onlyMouse = DP:IsInputModeEnabled(UE.EDragPanelInputMode.Mouse) and not DP:IsInputModeEnabled(UE.EDragPanelInputMode.Touch)
  if hasMouse and hasTouch and hasPad and onlyMouse then
    self:_Pass("InputMode \231\187\132\229\144\136\231\153\189\229\144\141\229\141\149\228\184\142\229\141\149\233\128\154\233\129\147\229\136\164\229\174\154\230\173\163\231\161\174")
  else
    self:_Fail("InputMode \229\188\130\229\184\184 M=%s T=%s G=%s onlyM=%s", tostring(hasMouse), tostring(hasTouch), tostring(hasPad), tostring(onlyMouse))
  end
end

function s_UT_DP_DragPanelTestSystem:_PickInBoundsTarget(index)
  local records = self:_Records()
  if index <= #records then
    return records[index].pos
  end
  local root = self:_RootPos()
  return UE.FVector2D(root.X + 220, root.Y - 160)
end

function s_UT_DP_DragPanelTestSystem:_Run_Anim_PanZoom_Single()
  local DP = self:_DP()
  DP:FocusContentAt(self:_RootPos(), true)
  DP:ClearProgressAnimQueue()
  self._Anim = {
    target = self:_PickInBoundsTarget(2),
    idle0 = self:_Stats().ProgressAnimQueueIdle or 0
  }
  DP:QueueProgressPanZoomFromCurrent(self._Anim.target, DP:GetCurrentScale(), 0.45, -1)
  self:_ScheduleDelay(0.8, self._Anim_PanZoomSingle_Check)
end

function s_UT_DP_DragPanelTestSystem:_Anim_PanZoomSingle_Check()
  if self.CurrentCase ~= "Anim_PanZoom_Single" then
    return
  end
  local DP = self:_DP()
  local cur = DP:GetRenderedViewCenterContent()
  local idleGrew = (self:_Stats().ProgressAnimQueueIdle or 0) > self._Anim.idle0
  if _vec2ApproxEq(cur, self._Anim.target, COORD_EPS_ANIM) and idleGrew then
    self:_Pass("\229\141\149\230\174\181 PanZoom \232\144\189\231\130\185 (%.1f,%.1f) \228\184\148\233\152\159\229\136\151\231\169\186\233\151\178\232\167\166\229\143\145", cur.X, cur.Y)
  else
    self:_Fail("\229\141\149\230\174\181 PanZoom \229\188\130\229\184\184 cur=(%.1f,%.1f) want=(%.1f,%.1f) idleGrew=%s", cur.X, cur.Y, self._Anim.target.X, self._Anim.target.Y, tostring(idleGrew))
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Anim_PanZoom_Chain()
  local DP = self:_DP()
  DP:FocusContentAt(self:_RootPos(), true)
  DP:ClearProgressAnimQueue()
  self._Anim = {
    a = self:_PickInBoundsTarget(2),
    b = self:_PickInBoundsTarget(math.min(5, #self:_Records())),
    idle0 = self:_Stats().ProgressAnimQueueIdle or 0
  }
  DP:QueueProgressPanZoomFromCurrent(self._Anim.a, DP:GetCurrentScale(), 0.4, -1)
  self:_ScheduleDelay(0.55, self._Anim_Chain_Stage2)
  self:_ScheduleDelay(1.15, self._Anim_Chain_Check)
end

function s_UT_DP_DragPanelTestSystem:_Anim_Chain_Stage2()
  if self.CurrentCase ~= "Anim_PanZoom_Chain" then
    return
  end
  local DP = self:_DP()
  DP:QueueProgressPanZoomFromCurrent(self._Anim.b, DP:GetCurrentScale(), 0.4, -1)
end

function s_UT_DP_DragPanelTestSystem:_Anim_Chain_Check()
  if self.CurrentCase ~= "Anim_PanZoom_Chain" then
    return
  end
  local DP = self:_DP()
  local cur = DP:GetRenderedViewCenterContent()
  local idleDelta = (self:_Stats().ProgressAnimQueueIdle or 0) - self._Anim.idle0
  if _vec2ApproxEq(cur, self._Anim.b, COORD_EPS_ANIM) and idleDelta >= 1 then
    self:_Pass("\228\184\164\230\174\181\233\147\190\229\188\143 PanZoom \231\187\136\231\130\185 (%.1f,%.1f) idle\206\148=%d", cur.X, cur.Y, idleDelta)
  else
    self:_Fail("\233\147\190\229\188\143 PanZoom \229\188\130\229\184\184 cur=(%.1f,%.1f) want=(%.1f,%.1f) idle\206\148=%d", cur.X, cur.Y, self._Anim.b.X, self._Anim.b.Y, idleDelta)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Anim_MoveItem()
  local DP = self:_DP()
  local IC = self:_IC()
  local root = self:_RootPos()
  local p0 = UE.FVector2D(root.X + 300, root.Y + 300)
  local id = self:_AddTempItem(NodeTypeEnum.NodeB, p0, "MoveAnim")
  self._Anim = {
    id = id,
    target = UE.FVector2D(p0.X + 260, p0.Y - 180)
  }
  DP:QueueProgressMoveItemCreatorItem(IC, id, self._Anim.target, 0.45, -1)
  self:_ScheduleDelay(0.8, self._Anim_MoveItem_Check)
end

function s_UT_DP_DragPanelTestSystem:_Anim_MoveItem_Check()
  if self.CurrentCase ~= "Anim_MoveItem" then
    return
  end
  local IC = self:_IC()
  local cur = IC:GetItemLogicalPosition(self._Anim.id)
  if _vec2ApproxEq(cur, self._Anim.target, COORD_EPS_ANIM) then
    self:_Pass("MoveItem \229\138\168\231\148\187\229\144\142\232\144\189\231\130\185 (%.1f,%.1f)", cur.X, cur.Y)
  else
    self:_Fail("MoveItem \232\144\189\231\130\185\229\188\130\229\184\184 cur=(%.1f,%.1f) want=(%.1f,%.1f)", cur.X, cur.Y, self._Anim.target.X, self._Anim.target.Y)
  end
  self:_RemoveTempItem(self._Anim.id)
end

function s_UT_DP_DragPanelTestSystem:_Run_Anim_ZeroDuration()
  local DP = self:_DP()
  DP:FocusContentAt(self:_RootPos(), true)
  DP:ClearProgressAnimQueue()
  local target = self:_PickInBoundsTarget(2)
  self._Anim = {target = target}
  DP:QueueProgressPanZoomFromCurrent(target, DP:GetCurrentScale(), 0, -1)
  self:_ScheduleDelay(0.15, self._Anim_Zero_Check)
end

function s_UT_DP_DragPanelTestSystem:_Anim_Zero_Check()
  if self.CurrentCase ~= "Anim_ZeroDuration" then
    return
  end
  local DP = self:_DP()
  local cur = DP:GetRenderedViewCenterContent()
  if _vec2ApproxEq(cur, self._Anim.target, COORD_EPS_ANIM) then
    self:_Pass("Duration=0 \232\191\145\228\188\188\231\158\172\230\151\182\232\144\189\231\130\185 (%.1f,%.1f)", cur.X, cur.Y)
  else
    self:_Fail("Duration=0 \230\156\170\232\144\189\231\130\185 cur=(%.1f,%.1f) want=(%.1f,%.1f)", cur.X, cur.Y, self._Anim.target.X, self._Anim.target.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Anim_ClearQueue()
  local DP = self:_DP()
  DP:FocusContentAt(self:_RootPos(), true)
  DP:ClearProgressAnimQueue()
  local start = DP:GetRenderedViewCenterContent()
  local target = self:_PickInBoundsTarget(4)
  self._Anim = {start = start, target = target}
  DP:QueueProgressPanZoomFromCurrent(target, DP:GetCurrentScale(), 2.0, -1)
  DP:ClearProgressAnimQueue()
  self:_ScheduleDelay(0.4, self._Anim_Clear_Check)
end

function s_UT_DP_DragPanelTestSystem:_Anim_Clear_Check()
  if self.CurrentCase ~= "Anim_ClearQueue" then
    return
  end
  local DP = self:_DP()
  local cur = DP:GetRenderedViewCenterContent()
  local stayed = _vec2ApproxEq(cur, self._Anim.start, COORD_EPS_ANIM * 2)
  if stayed then
    self:_Pass("ClearProgressAnimQueue \229\144\142\229\129\156\230\173\162\230\188\130\231\167\187 cur=(%.1f,%.1f)", cur.X, cur.Y)
  else
    self:_Fail("\230\184\133\233\152\159\229\136\151\229\144\142\228\187\141\230\188\130\231\167\187 cur=(%.1f,%.1f) start=(%.1f,%.1f)", cur.X, cur.Y, self._Anim.start.X, self._Anim.start.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Anim_RemoveCommand()
  local DP = self:_DP()
  DP:ClearProgressAnimQueue()
  local id = DP:AllocateProgressAnimCommandId()
  local cmd = UE.FDragPanelAnimCommand()
  cmd.CommandId = id
  cmd.Type = UE.EDragPanelAnimCommandType.PanZoom
  cmd.Duration = 2.0
  cmd.StartViewCenter = DP:GetViewCenterContent()
  cmd.TargetViewCenter = self:_PickInBoundsTarget(3)
  cmd.StartScale = DP:GetCurrentScale()
  cmd.TargetScale = DP:GetCurrentScale()
  DP:QueueProgressPanZoom(cmd)
  local removed = DP:RemoveProgressAnimCommand(id)
  DP:ClearProgressAnimQueue()
  if removed then
    self:_Pass("RemoveProgressAnimCommand \231\167\187\233\153\164 id=%d \230\136\144\229\138\159", id)
  else
    self:_Fail("RemoveProgressAnimCommand \229\164\177\232\180\165 id=%d", id)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Anim_InterruptByInput()
  local DP = self:_DP()
  DP:FocusContentAt(self:_RootPos(), true)
  DP:ClearProgressAnimQueue()
  DP.bSnapCancelOnInput = false
  DP:QueueProgressPanZoomFromCurrent(self:_PickInBoundsTarget(4), DP:GetCurrentScale(), 1.5, -1)
  self:_ScheduleDelay(0.25, self._Anim_Interrupt_Do)
end

function s_UT_DP_DragPanelTestSystem:_Anim_Interrupt_Do()
  if self.CurrentCase ~= "Anim_InterruptByInput" then
    return
  end
  local DP = self:_DP()
  DP:InterruptProgressAnimForPlayerInput()
  local snapped = DP:GetRenderedViewCenterContent()
  self._Anim = {snapped = snapped}
  self:_ScheduleDelay(0.3, self._Anim_Interrupt_Check)
end

function s_UT_DP_DragPanelTestSystem:_Anim_Interrupt_Check()
  if self.CurrentCase ~= "Anim_InterruptByInput" then
    return
  end
  local DP = self:_DP()
  local now = DP:GetRenderedViewCenterContent()
  if _vec2ApproxEq(now, self._Anim.snapped, COORD_EPS_ANIM * 2) then
    self:_Pass("InterruptProgressAnimForPlayerInput \230\137\147\230\150\173\229\144\142\232\167\134\229\143\163\229\129\156\233\169\187 (%.1f,%.1f)", now.X, now.Y)
  else
    self:_Fail("\230\137\147\230\150\173\229\144\142\228\187\141\230\188\130\231\167\187 now=(%.1f,%.1f) snapped=(%.1f,%.1f)", now.X, now.Y, self._Anim.snapped.X, self._Anim.snapped.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_IC_AddRemove()
  local DP = self:_DP()
  DP:FocusContentAt(self:_RootPos(), true)
  local root = self:_RootPos()
  self._ICState = {
    spawned0 = self:_Stats().WidgetSpawned or 0,
    id = self:_AddTempItem(NodeTypeEnum.NodeC, UE.FVector2D(root.X + 30, root.Y + 30), "AddRemove")
  }
  self:_ScheduleDelay(0.3, self._IC_AddRemove_CheckShown)
end

function s_UT_DP_DragPanelTestSystem:_IC_AddRemove_CheckShown()
  if self.CurrentCase ~= "IC_AddRemove" then
    return
  end
  local IC = self:_IC()
  local w = IC:GetWidgetByItemID(self._ICState.id)
  self._ICState.shown = nil ~= w
  self:_RemoveTempItem(self._ICState.id)
  self:_ScheduleDelay(0.3, self._IC_AddRemove_CheckHidden)
end

function s_UT_DP_DragPanelTestSystem:_IC_AddRemove_CheckHidden()
  if self.CurrentCase ~= "IC_AddRemove" then
    return
  end
  local IC = self:_IC()
  local gone = IC:GetWidgetByItemID(self._ICState.id) == nil
  local spawnedGrew = (self:_Stats().WidgetSpawned or 0) > self._ICState.spawned0
  if self._ICState.shown and gone and spawnedGrew then
    self:_Pass("\230\157\161\231\155\174\229\156\168\232\167\134\229\134\133\231\148\159\230\136\144\227\128\129\231\167\187\233\153\164\229\144\142\229\155\158\230\148\182\239\188\136WidgetSpawned \229\162\158\233\149\191\239\188\137")
  else
    self:_Fail("Add/Remove \229\188\130\229\184\184 shown=%s gone=%s spawnedGrew=%s", tostring(self._ICState.shown), tostring(gone), tostring(spawnedGrew))
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_IC_LogicalPos_RoundTrip()
  local IC = self:_IC()
  local root = self:_RootPos()
  local id = self:_AddTempItem(NodeTypeEnum.NodeB, UE.FVector2D(root.X + 500, root.Y), "PosRT")
  local p0 = IC:GetItemLogicalPosition(id)
  local p1 = UE.FVector2D(p0.X + 33, p0.Y - 21)
  IC:SetLogicalItemPosition(id, p1)
  local got = IC:GetItemLogicalPosition(id)
  self:_RemoveTempItem(id)
  if _vec2ApproxEq(got, p1, COORD_EPS) then
    self:_Pass("\233\128\187\232\190\145\229\157\144\230\160\135 Set/Get \229\190\128\232\191\148 (%.1f,%.1f)", got.X, got.Y)
  else
    self:_Fail("\233\128\187\232\190\145\229\157\144\230\160\135\229\190\128\232\191\148\229\164\177\233\133\141 got=(%.1f,%.1f) want=(%.1f,%.1f)", got.X, got.Y, p1.X, p1.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_IC_Connection_Endpoints()
  local IC = self:_IC()
  local root = self:_RootPos()
  local sp = UE.FVector2D(root.X, root.Y)
  local ep = UE.FVector2D(root.X + 400, root.Y + 200)
  local lid = IC:AddLogicalConnection(NodeTypeEnum.Connection, ep, sp)
  table.insert(self._TempItemIds, lid)
  IC:SetLogicalConnectionPositions(lid, UE.FVector2D(sp.X + 10, sp.Y), UE.FVector2D(ep.X - 10, ep.Y))
  IC:SetLogicalConnectionPositions(lid, sp, ep)
  self:_RemoveTempItem(lid)
  if lid and lid > 0 then
    self:_Pass("\232\191\158\231\186\191\229\136\155\229\187\186\229\185\182\228\184\164\230\172\161 SetLogicalConnectionPositions id=%d", lid)
  else
    self:_Fail("\232\191\158\231\186\191\229\136\155\229\187\186\229\164\177\232\180\165 id=%s", tostring(lid))
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_IC_WidgetID_RoundTrip()
  local DP = self:_DP()
  local IC = self:_IC()
  local records = self:_Records()
  if 0 == #records then
    self:_Fail("\230\151\160\232\138\130\231\130\185")
    return
  end
  DP:FocusContentAt(records[1].pos, true)
  self._ICState = {
    id = records[1].itemId
  }
  self:_ScheduleDelay(0.3, self._IC_WidgetID_Check)
end

function s_UT_DP_DragPanelTestSystem:_IC_WidgetID_Check()
  if self.CurrentCase ~= "IC_WidgetID_RoundTrip" then
    return
  end
  local IC = self:_IC()
  local id = self._ICState.id
  local w = IC:GetWidgetByItemID(id)
  if nil == w then
    self:_Fail("\230\160\185\232\138\130\231\130\185 Widget \228\184\186\231\169\186\239\188\136\230\156\170\231\148\159\230\136\144\239\188\137id=%d", id)
    return
  end
  local idBack = IC:GetItemIDByWidget(w)
  if idBack == id then
    self:_Pass("Widget\226\134\148ItemID \229\190\128\232\191\148 id=%d", id)
  else
    self:_Fail("Widget\226\134\148ItemID \229\164\177\233\133\141 got=%d want=%d", idBack, id)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_IC_SlotLayout_Override()
  local IC = self:_IC()
  local root = self:_RootPos()
  local id = self:_AddTempItem(NodeTypeEnum.NodeA, UE.FVector2D(root.X + 120, root.Y + 120), "SlotLayout")
  IC:SetLogicalItemSlotLayout(id, false, true, UE.FVector2D(80, 80), true, UE.FVector2D(0, 0))
  IC:SetLogicalItemSlotLayout(id, true, false, UE.FVector2D(0, 0), false, UE.FVector2D(0.5, 0.5))
  self:_RemoveTempItem(id)
  self:_Pass("SetLogicalItemSlotLayout \228\184\164\231\187\132\229\143\130\230\149\176\228\184\141\230\138\155\233\148\153 id=%d", id)
end

function s_UT_DP_DragPanelTestSystem:_Run_IC_ExcludeAutoDestroy()
  local IC = self:_IC()
  local root = self:_RootPos()
  local id = self:_AddTempItem(NodeTypeEnum.NodeB, UE.FVector2D(root.X + 90, root.Y - 90), "Exclude")
  IC:SetItemExcludeFromAutoDestroy(id, true)
  IC:SetItemExcludeFromAutoDestroy(id, false)
  self:_RemoveTempItem(id)
  self:_Pass("SetItemExcludeFromAutoDestroy true/false \228\184\141\230\138\155\233\148\153 id=%d", id)
end

function s_UT_DP_DragPanelTestSystem:_Run_IC_FocusItemAt()
  local DP = self:_DP()
  local IC = self:_IC()
  local records = self:_Records()
  if #records < 2 then
    self:_Fail("\232\138\130\231\130\185\228\184\141\232\182\179")
    return
  end
  DP:FocusContentAt(self:_RootPos(), true)
  local rec = records[math.min(4, #records)]
  IC:FocusItemAt(rec.itemId, true)
  local geo = DP:GetCachedGeometry()
  local sz = UE.USlateBlueprintLibrary.GetLocalSize(geo)
  local atCenter = DP:PanelToContent(UE.FVector2D(sz.X * 0.5, sz.Y * 0.5))
  if _vec2ApproxEq(atCenter, rec.pos, 80.0) then
    self:_Pass("FocusItemAt \229\176\134\230\157\161\231\155\174 id=%d \230\139\137\232\191\145\232\167\134\229\191\131 (%.1f,%.1f)", rec.itemId, atCenter.X, atCenter.Y)
  else
    self:_Fail("FocusItemAt \229\164\177\233\133\141 center=(%.1f,%.1f) item=(%.1f,%.1f)", atCenter.X, atCenter.Y, rec.pos.X, rec.pos.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_IC_NotifyBoundsChanged()
  local IC = self:_IC()
  IC:NotifyLogicalContentBoundsChanged()
  self:_Pass("NotifyLogicalContentBoundsChanged \228\184\141\230\138\155\233\148\153")
end

function s_UT_DP_DragPanelTestSystem:_Run_Virt_FarOffscreenCulled()
  local DP = self:_DP()
  local root = self:_RootPos()
  DP:FocusContentAt(root, true)
  self._ICState = {
    id = self:_AddTempItem(NodeTypeEnum.NodeC, UE.FVector2D(root.X + 60000, root.Y + 60000), "FarCull")
  }
  self:_ScheduleDelay(0.35, self._Virt_FarCull_Check)
end

function s_UT_DP_DragPanelTestSystem:_Virt_FarCull_Check()
  if self.CurrentCase ~= "Virt_FarOffscreenCulled" then
    return
  end
  local IC = self:_IC()
  local culled = IC:GetWidgetByItemID(self._ICState.id) == nil
  self:_RemoveTempItem(self._ICState.id)
  if culled then
    self:_Pass("\232\191\156\229\177\143\229\164\150\230\157\161\231\155\174\232\162\171\229\137\148\233\153\164\239\188\136\230\151\160\229\174\158\228\190\139 Widget\239\188\137")
  else
    self:_Fail("\232\191\156\229\177\143\229\164\150\230\157\161\231\155\174\228\187\141\230\140\129\230\156\137\229\174\158\228\190\139\239\188\136\230\156\170\229\137\148\233\153\164\239\188\137")
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Virt_BulkSpawnInView()
  local DP = self:_DP()
  local root = self:_RootPos()
  DP:FocusContentAt(root, true)
  self._ICState = {
    spawned0 = self:_Stats().WidgetSpawned or 0,
    ids = {}
  }
  for i = 1, 12 do
    local ang = (i - 1) * 30.0
    local rad = math.rad(ang)
    local pos = UE.FVector2D(root.X + math.cos(rad) * 120, root.Y + math.sin(rad) * 120)
    self._ICState.ids[i] = self:_AddTempItem((i - 1) % 3, pos, string.format("Bulk%d", i))
  end
  self:_ScheduleDelay(0.5, self._Virt_Bulk_Check)
end

function s_UT_DP_DragPanelTestSystem:_Virt_Bulk_Check()
  if self.CurrentCase ~= "Virt_BulkSpawnInView" then
    return
  end
  local IC = self:_IC()
  local spawnedDelta = (self:_Stats().WidgetSpawned or 0) - self._ICState.spawned0
  local visible = 0
  for _, id in ipairs(self._ICState.ids) do
    if IC:GetWidgetByItemID(id) ~= nil then
      visible = visible + 1
    end
  end
  if visible >= 1 then
    self:_Pass("\232\167\134\229\134\133\230\137\185\233\135\143\231\148\159\230\136\144 \229\143\175\232\167\129=%d/%d WidgetSpawned\206\148=%d", visible, #self._ICState.ids, spawnedDelta)
  else
    self:_Fail("\232\167\134\229\134\133\230\137\185\233\135\143\230\156\170\231\148\159\230\136\144 \229\143\175\232\167\129=0 WidgetSpawned\206\148=%d", spawnedDelta)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Virt_ScrollReveal()
  local DP = self:_DP()
  local root = self:_RootPos()
  self._ICState = {
    center = UE.FVector2D(root.X + 2600, root.Y),
    ids = {},
    spawned0 = 0
  }
  for i = 1, 6 do
    local pos = UE.FVector2D(self._ICState.center.X, self._ICState.center.Y + (i - 3) * 70)
    self._ICState.ids[i] = self:_AddTempItem((i - 1) % 3, pos, string.format("Far%d", i))
  end
  DP:FocusContentAt(root, true)
  self:_ScheduleDelay(0.3, self._Virt_Scroll_Move)
end

function s_UT_DP_DragPanelTestSystem:_Virt_Scroll_Move()
  if self.CurrentCase ~= "Virt_ScrollReveal" then
    return
  end
  self._ICState.spawned0 = self:_Stats().WidgetSpawned or 0
  self:_DP():FocusContentAt(self._ICState.center, true)
  self:_ScheduleDelay(0.5, self._Virt_Scroll_Check)
end

function s_UT_DP_DragPanelTestSystem:_Virt_Scroll_Check()
  if self.CurrentCase ~= "Virt_ScrollReveal" then
    return
  end
  local IC = self:_IC()
  local visible = 0
  for _, id in ipairs(self._ICState.ids) do
    if IC:GetWidgetByItemID(id) ~= nil then
      visible = visible + 1
    end
  end
  local spawnedDelta = (self:_Stats().WidgetSpawned or 0) - self._ICState.spawned0
  if visible >= 1 then
    self:_Pass("\230\187\154\229\138\168\230\143\173\231\164\186\232\191\156\231\171\175\231\176\135 \229\143\175\232\167\129=%d/%d \230\150\176\231\148\159\230\136\144\206\148=%d", visible, #self._ICState.ids, spawnedDelta)
  else
    self:_Fail("\230\187\154\229\138\168\229\144\142\232\191\156\231\171\175\231\176\135\230\156\170\230\143\173\231\164\186 \229\143\175\232\167\129=0 \206\148=%d", spawnedDelta)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Virt_IntersectCullQuery()
  local DP = self:_DP()
  local IC = self:_IC()
  local root = self:_RootPos()
  DP:FocusContentAt(root, true)
  local nearEntry = UE.FItemCreatorLogicalEntry()
  nearEntry.SlotType = UE.EItemCreatorSlotType.Item
  nearEntry.ConfigIndex = NodeTypeEnum.NodeB
  nearEntry.Position = UE.FVector2D(root.X, root.Y)
  local nearHit = IC:DoesLogicalEntryIntersectVirtualizationCull(nearEntry)
  local farEntry = UE.FItemCreatorLogicalEntry()
  farEntry.SlotType = UE.EItemCreatorSlotType.Item
  farEntry.ConfigIndex = NodeTypeEnum.NodeB
  farEntry.Position = UE.FVector2D(root.X + 80000, root.Y + 80000)
  local farHit = IC:DoesLogicalEntryIntersectVirtualizationCull(farEntry)
  if nearHit and not farHit then
    self:_Pass("Cull \231\155\184\228\186\164\230\159\165\232\175\162\239\188\154\232\167\134\229\191\131\231\155\184\228\186\164=true\239\188\140\232\191\156\231\171\175=false")
  else
    self:_Fail("Cull \231\155\184\228\186\164\230\159\165\232\175\162\229\188\130\229\184\184 near=%s far=%s", tostring(nearHit), tostring(farHit))
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Edge_InvalidItemId()
  local IC = self:_IC()
  local bad = 2147480000
  IC:GetItemLogicalPosition(bad)
  IC:SetLogicalItemPosition(bad, UE.FVector2D(1, 1))
  IC:SetLogicalConnectionPositions(bad, UE.FVector2D(0, 0), UE.FVector2D(1, 1))
  IC:GetWidgetByItemID(bad)
  IC:SetItemExcludeFromAutoDestroy(bad, true)
  IC:FocusItemAt(bad, true)
  IC:RemoveLogicalItem(bad)
  self:_Pass("\233\157\158\230\179\149 ItemId \229\133\168\229\165\151\230\142\165\229\143\163\232\176\131\231\148\168\228\184\141\229\180\169\230\186\131")
end

function s_UT_DP_DragPanelTestSystem:_Run_Edge_DegenerateConnection()
  local IC = self:_IC()
  local p = UE.FVector2D(self:_RootPos().X + 200, self:_RootPos().Y + 200)
  local lid = IC:AddLogicalConnection(NodeTypeEnum.Connection, p, p)
  table.insert(self._TempItemIds, lid)
  IC:NotifyLogicalContentBoundsChanged()
  self:_RemoveTempItem(lid)
  self:_Pass("\233\155\182\233\149\191\232\191\158\231\186\191\239\188\136start==end\239\188\137\229\136\155\229\187\186/\231\167\187\233\153\164\228\184\141\229\180\169\230\186\131 id=%d", lid)
end

function s_UT_DP_DragPanelTestSystem:_Run_Edge_ExtremeCoordinates()
  local IC = self:_IC()
  local p = UE.FVector2D(1.0E7, -1.0E7)
  local id = self:_AddTempItem(NodeTypeEnum.NodeC, p, "Extreme")
  local got = IC:GetItemLogicalPosition(id)
  self:_RemoveTempItem(id)
  if _vec2ApproxEq(got, p, 1.0) then
    self:_Pass("\230\158\129\229\164\167\229\157\144\230\160\135\229\134\153\229\133\165\229\185\182\232\175\187\229\155\158 (%.0f,%.0f)", got.X, got.Y)
  else
    self:_Fail("\230\158\129\229\164\167\229\157\144\230\160\135\232\175\187\229\155\158\229\164\177\233\133\141 got=(%.0f,%.0f) want=(%.0f,%.0f)", got.X, got.Y, p.X, p.Y)
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Edge_RapidAddRemove()
  local IC = self:_IC()
  local root = self:_RootPos()
  for i = 1, 40 do
    local id = IC:AddLogicalItem((i - 1) % 3, UE.FVector2D(root.X + i * 7, root.Y + i * 5))
    IC:RemoveLogicalItem(id)
  end
  self:_Pass("\233\171\152\233\162\145 40 \230\172\161 Add/Remove \228\184\141\229\180\169\230\186\131")
end

function s_UT_DP_DragPanelTestSystem:_Run_Run_InstantApiSuite()
  if self._Ctx and self._Ctx.RunInstantApiSuite then
    self._Ctx:RunInstantApiSuite()
    self:_Pass("\229\183\178\232\189\172\229\143\145\230\142\167\229\136\182\229\153\168\231\158\172\230\151\182 API \232\135\170\230\163\128\239\188\136\232\175\166\232\167\129 [ApiSuite] \230\151\165\229\191\151\239\188\137")
  else
    self:_Fail("\230\142\167\229\136\182\229\153\168\230\156\170\230\143\144\228\190\155 RunInstantApiSuite")
  end
end

function s_UT_DP_DragPanelTestSystem:_Run_Cleanup_Restore()
  self:CleanupAll()
  local DP = self:_DP()
  if DP then
    DP:FocusContentAt(self:_RootPos(), true)
  end
  self:_Pass("\229\183\178\230\184\133\231\144\134\228\184\180\230\151\182\230\157\161\231\155\174/\229\138\168\231\148\187/\229\177\158\230\128\167\229\185\182\229\164\141\228\189\141\232\167\134\229\155\190")
end

local CASE_DISPATCH = {
  Coord_RoundTrip = "_Run_Coord_RoundTrip",
  Layout_MappingGetters = "_Run_Layout_MappingGetters",
  Scale_ClampMinMax = "_Run_Scale_ClampMinMax",
  Scale_IncreaseDecrease = "_Run_Scale_IncreaseDecrease",
  Scale_PivotZoom = "_Run_Scale_PivotZoom",
  Scale_ZeroNegativeGuard = "_Run_Scale_ZeroNegativeGuard",
  Focus_RootCenter = "_Run_Focus_RootCenter",
  Focus_OffCenterChild = "_Run_Focus_OffCenterChild",
  Align_AnchorTopLeft = "_Run_Align_AnchorTopLeft",
  Snap_ContentBoundsCenter = "_Run_Snap_ContentBoundsCenter",
  ResetView_Restore = "_Run_ResetView_Restore",
  SetTargetOffset_RoundTrip = "_Run_SetTargetOffset_RoundTrip",
  PanByAxis_Accumulate = "_Run_PanByAxis_Accumulate",
  Constraint_FarOutsideClamped = "_Run_Constraint_FarOutsideClamped",
  GatherContentBounds_Valid = "_Run_GatherContentBounds_Valid",
  ManualContentBounds_SetClear = "_Run_ManualContentBounds_SetClear",
  AllowPlayerDrag_Toggle = "_Run_AllowPlayerDrag_Toggle",
  AllowMouseWheelZoom_Toggle = "_Run_AllowMouseWheelZoom_Toggle",
  InputMode_Flags = "_Run_InputMode_Flags",
  Anim_PanZoom_Single = "_Run_Anim_PanZoom_Single",
  Anim_PanZoom_Chain = "_Run_Anim_PanZoom_Chain",
  Anim_MoveItem = "_Run_Anim_MoveItem",
  Anim_ZeroDuration = "_Run_Anim_ZeroDuration",
  Anim_ClearQueue = "_Run_Anim_ClearQueue",
  Anim_RemoveCommand = "_Run_Anim_RemoveCommand",
  Anim_InterruptByInput = "_Run_Anim_InterruptByInput",
  IC_AddRemove = "_Run_IC_AddRemove",
  IC_LogicalPos_RoundTrip = "_Run_IC_LogicalPos_RoundTrip",
  IC_Connection_Endpoints = "_Run_IC_Connection_Endpoints",
  IC_WidgetID_RoundTrip = "_Run_IC_WidgetID_RoundTrip",
  IC_SlotLayout_Override = "_Run_IC_SlotLayout_Override",
  IC_ExcludeAutoDestroy = "_Run_IC_ExcludeAutoDestroy",
  IC_FocusItemAt = "_Run_IC_FocusItemAt",
  IC_NotifyBoundsChanged = "_Run_IC_NotifyBoundsChanged",
  Virt_FarOffscreenCulled = "_Run_Virt_FarOffscreenCulled",
  Virt_BulkSpawnInView = "_Run_Virt_BulkSpawnInView",
  Virt_ScrollReveal = "_Run_Virt_ScrollReveal",
  Virt_IntersectCullQuery = "_Run_Virt_IntersectCullQuery",
  Edge_InvalidItemId = "_Run_Edge_InvalidItemId",
  Edge_DegenerateConnection = "_Run_Edge_DegenerateConnection",
  Edge_ExtremeCoordinates = "_Run_Edge_ExtremeCoordinates",
  Edge_RapidAddRemove = "_Run_Edge_RapidAddRemove",
  Run_InstantApiSuite = "_Run_Run_InstantApiSuite",
  Cleanup_Restore = "_Run_Cleanup_Restore"
}

function s_UT_DP_DragPanelTestSystem:RunTestCase(CaseId, Context)
  self._Ctx = Context or self._Ctx
  self:CleanupAll()
  local DP = self:_DP()
  local IC = self:_IC()
  if nil == DP or nil == IC then
    self.CurrentCase = CaseId
    self:_Fail("DragPanel \230\136\150 ItemCreator \228\184\186\231\169\186\239\188\140\230\151\160\230\179\149\232\191\144\232\161\140")
    self.CurrentCase = nil
    return
  end
  self:_CaptureBaseline(DP)
  self.CurrentCase = CaseId
  self:_Log("START case=%s", tostring(CaseId))
  local methodName = CASE_DISPATCH[CaseId]
  if nil == methodName or nil == self[methodName] then
    self:_Fail("\230\156\170\231\159\165 CaseId=%s", tostring(CaseId))
    return
  end
  self[methodName](self)
end

return s_UT_DP_DragPanelTestSystem
