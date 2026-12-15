local BaseStatePath = "Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/FSM/lt_CSM_CBN_BaseState"
local QueuePath = "Module/MainModule_BigWorld/SM_BW_CaseUI/ModuleSystem/UIStep/lt_BW_CUI_StepQueue"

local function GetCaseConstNumber(key)
  local t = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConfig)
  if t and nil ~= t[key] then
    return tonumber(t[key])
  end
  return nil
end

local function GetCaseConstNumberList(key)
  local t = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConfig)
  local raw = t and t[key]
  local out = {}
  if nil == raw then
    return out
  end
  for piece in tostring(raw):gmatch("[^#]+") do
    local n = tonumber(piece)
    if n then
      out[#out + 1] = n
    end
  end
  return out
end

local function GetZoomAlphaByClueCount(clueCount)
  local values = GetCaseConstNumberList("ZoomByClueNumber")
  if 0 == #values then
    return nil
  end
  local count = clueCount and math.floor(clueCount) or 0
  if count <= 0 then
    return nil
  end
  local idx = math.max(1, math.min(count, #values))
  return values[idx]
end

local StartState = _SP.MakeClass(BaseStatePath)

function StartState:OnEnter(CaseID)
  _SP.Logger.LogFormat("[CBN_ClueBoardMain] StartState:OnEnter - \232\191\155\229\133\165\229\188\128\229\167\139\231\138\182\230\128\129,CaseID: %s", tostring(CaseID))
  self.FSM:ChangeState(self.MainController.StateType.UIOp)
end

function StartState:OnExit()
end

local UIOpState = _SP.MakeClass(BaseStatePath)

function UIOpState:OnEnter(...)
  _SP.Logger.LogFormat("[CBN_ClueBoardMain] UIOpState:OnEnter - \232\191\155\229\133\165UI\230\147\141\228\189\156\231\138\182\230\128\129")
  self.MainController:RefreshGamepadInputPromptsVisibility()
  self.MainController:SetDragClueHideBtnLocate(false)
  local BoardController = self.MainController:GetCurrentBoardController()
  self.MainController:UpdateZoom()
  self.MainController:SetZoomBarVisible(true)
  if BoardController and BoardController.RegisterCaseTitlePanMovement then
    BoardController:RegisterCaseTitlePanMovement()
  end
  if self.MainController.IsStartState then
    self.MainController.IsStartState = false
  end
  if self.MainController:GetResumeFromSidebar() then
    self.MainController:SetResumeFromSidebar(nil)
    if BoardController and BoardController:GetSelectedNodeID() then
      if BoardController.GamepadNavigation then
        BoardController.GamepadNavigation:RebuildNavigationGraph()
        if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
          _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] UIOpState:OnEnter \228\187\142Sidebar\232\191\148\229\155\158 -> SetFocusToNode NodeID=%d", BoardController:GetSelectedNodeID())
          BoardController.GamepadNavigation:SetFocusToNode(BoardController:GetSelectedNodeID())
        end
      end
      return
    end
  end
  if BoardController and BoardController.GamepadNavigation then
    BoardController.GamepadNavigation:RebuildNavigationGraph()
    self:ApplyOpenFocus(BoardController)
  end
end

function UIOpState:ApplyOpenFocus(BoardController)
  local target = BoardController:GetPriorityTarget(true)
  BoardController:SetOpenFocusTarget(target)
  self:_SetNextNavigationToPriorityAddBtn(BoardController, target)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] UIOpState:OnEnter -> SetGamepadFocusOnPriorityTarget")
    BoardController:SetGamepadFocusOnPriorityTarget(true)
  end
end

function UIOpState:_SetNextNavigationToPriorityAddBtn(BoardController, target)
  target = target or BoardController.GetPriorityTarget and BoardController:GetPriorityTarget()
  if not target then
    return
  end
  local targetAddBtnID
  if target.type == "AddBtn" then
    targetAddBtnID = target.addBtnID
  elseif target.type == "DeduceBtn" then
    targetAddBtnID = target.deduceBtnID
  end
  if not targetAddBtnID then
    return
  end
  local ClueBoardLayout = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_ClutBoradNewLayout")
  local layoutNodeId = ClueBoardLayout.ResolveAddBtnLayoutNodeId(targetAddBtnID)
  if not layoutNodeId then
    return
  end
  local AddBtnWidget = BoardController:GetWidget("Node_" .. layoutNodeId)
  if not (AddBtnWidget and AddBtnWidget.Btn_ClickArea) or not BoardController:GetClueBoardDragPanel() then
    return
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] UIOpState:OnEnter - SetNextNavigationTo Node_%d", layoutNodeId)
  _SP.UIManager:SetNextNavigationTo(AddBtnWidget.Btn_ClickArea_Gamepad)
end

function UIOpState:OnExit()
  local BoardController = self.MainController:GetCurrentBoardController()
  if BoardController and BoardController.UnregisterCaseTitlePanMovement then
    BoardController:UnregisterCaseTitlePanMovement()
  end
end

function UIOpState:OnUpdate(DeltaTime)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local BoardController = self.MainController:GetCurrentBoardController()
  if not BoardController or not BoardController:GetClueBoardDragPanel() then
    return
  end
  local gz = self.MainController.ParentSubModule.SubModuleConfig.GamepadZoomState
  if self.MainController.GamepadZoomState == gz.LT then
    BoardController:ApplyClueBoardWheelZoom(-1)
  elseif self.MainController.GamepadZoomState == gz.RT then
    BoardController:ApplyClueBoardWheelZoom(1)
  end
end

local UIAnimState = _SP.MakeClass(BaseStatePath)

function UIAnimState:OnEnter(StepList)
  local steps = StepList or {}
  if not self.StepQueue then
    self.StepQueue = _SP.MakeClass(QueuePath).New()
  end
  for _, ActionList in ipairs(steps) do
    self.StepQueue:PushStepActionList(ActionList)
  end
  self._deferStageAdvanceResolve = 0 == #steps
  self.MainController:CloseSidebar()
  self.MainController:SetWidgetLuaBindingValue("MaskVisibility", UE.ESlateVisibility.Visible)
  if self.MainController:IsDeduceStageAdvanceBypass() and self.MainController:HasPendingClueScenario() then
    self.MainController:SetWidgetLuaBindingValue("MaskVisibility", UE.ESlateVisibility.Collapsed)
  end
  self.MainController.ParentSubModule.Delegate_UIAnimStateEnter:Broadcast()
  _SP.UIManager:DisableInput("CaseUIAnimState")
end

local SnapApplyPath = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/ClueBoardDynamic/lt_CSM_CBN_BoardSnapshotApply"

local function shouldKeepStageAdvanceUIAnimSession(board)
  if not board or not board:GetStageAdvanceUIAnimPending() then
    return false
  end
  local pending = board:GetPendingUIAnimStepList()
  if pending and #pending > 0 then
    return true
  end
  if board:GetUIAnimPendingLineAnimIndices() then
    return true
  end
  if board:GetDeferFlushStageAdvanceUntilLineAnims() then
    return true
  end
  return board:GetSuppressStageAdvanceFlushOnUIAnimExit() == true
end

local function flushStageAdvanceUIAnimIfNeeded(mainController)
  local board = mainController:GetCurrentBoardController()
  if board and board:GetStageAdvanceUIAnimPending() then
    local lc = board:GetLogicalConnectionNodeState()
    if lc and lc.TryPlayUIAnimLineAnims then
      lc:TryPlayUIAnimLineAnims()
    end
    if lc and lc.HasPendingUIAnimLineAnims and lc:HasPendingUIAnimLineAnims() then
      board:SetDeferFlushStageAdvanceUntilLineAnims(true)
      return false
    end
    local SnapApply = require(SnapApplyPath)
    SnapApply.FlushDeferStageAdvanceUIAnim(board)
  end
  return true
end

local function forceCollapseUIAnimShellIfStale(mainController, board)
  if not board.bInUIAnimState then
    return
  end
  mainController:SetWidgetLuaBindingValue("MaskVisibility", UE.ESlateVisibility.Collapsed)
  mainController.ParentSubModule.Delegate_UIAnimStateExit:Broadcast()
  _SP.UIManager:EnableInput("CaseUIAnimState")
end

local function flushRemainingStageScenarioGates(mainController)
  if not mainController or not mainController.FlushRemainingStageScenarioGates then
    return
  end
  mainController:FlushRemainingStageScenarioGates()
end

local function tryFinishUIAnimAfterDeferredStageFlush(mainController)
  if not mainController then
    return
  end
  local board = mainController:GetCurrentBoardController()
  if not board or board:GetDeferFlushStageAdvanceUntilLineAnims() or board:GetStageAdvanceUIAnimPending() then
    return
  end
  local lc = board:GetLogicalConnectionNodeState()
  if lc and lc.HasPendingUIAnimLineAnims and lc:HasPendingUIAnimLineAnims() then
    return
  end
  local pendingSteps = board:GetPendingUIAnimStepList()
  if pendingSteps and #pendingSteps > 0 then
    return
  end
  local sched = board:GetAutoPutScheduler()
  if sched and (sched:IsWaitingStageLineAnim() or sched:GetLineDrawPending() > 0 or sched:IsAutoPutInFlight()) then
    return
  end
  local fsm = mainController.FSM
  local uiAnimType = mainController.StateType and mainController.StateType.UIAnim
  if not fsm or fsm.CurrentStateType ~= uiAnimType then
    forceCollapseUIAnimShellIfStale(mainController, board)
    return
  end
  local uiState = fsm.CurrentState
  if not uiState then
    return
  end
  if uiState._deferStageAdvanceResolve then
    uiState._deferStageAdvanceResolve = false
  end
  if not flushStageAdvanceUIAnimIfNeeded(mainController) then
    return
  end
  flushRemainingStageScenarioGates(mainController)
  local pid = mainController.PendingStagePerformID
  mainController.PendingStagePerformID = nil
  if pid then
    mainController.ParentSubModule.Delegate_EnterDramaState:Broadcast(pid)
  else
    mainController.FSM:ChangeState(mainController.StateType.UIOp)
  end
end

function UIAnimState:OnExit()
  self._deferStageAdvanceResolve = false
  local BoardController = self.MainController:GetCurrentBoardController()
  local keepSession = shouldKeepStageAdvanceUIAnimSession(BoardController)
  if BoardController and BoardController:GetSuppressStageAdvanceFlushOnUIAnimExit() then
    BoardController:ClearSuppressStageAdvanceFlushOnUIAnimExit()
  end
  self.StepQueue:AbortAll()
  self.MainController:SetWidgetLuaBindingValue("MaskVisibility", UE.ESlateVisibility.Collapsed)
  self.MainController.ParentSubModule.Delegate_UIAnimStateExit:Broadcast()
  _SP.UIManager:EnableInput("CaseUIAnimState")
end

function UIAnimState:OnAnimationFinished()
  flushStageAdvanceUIAnimIfNeeded(self.MainController)
  flushRemainingStageScenarioGates(self.MainController)
  self.MainController:SetWidgetLuaBindingValue("MaskVisibility", UE.ESlateVisibility.Collapsed)
  self.StepQueue:AbortAll()
  self.MainController.ParentSubModule.Delegate_UIAnimStateExit:Broadcast()
  _SP.UIManager:EnableInput("CaseUIAnimState")
end

function UIAnimState:OnUpdate(DeltaTime)
  if self._deferStageAdvanceResolve then
    local BoardController = self.MainController:GetCurrentBoardController()
    local sched = BoardController and BoardController:GetAutoPutScheduler()
    local pending = BoardController and BoardController:GetPendingUIAnimStepList()
    if BoardController and BoardController:GetStageAdvanceUIAnimPending() then
      if pending and #pending > 0 then
        self._deferStageAdvanceResolve = false
        self.StepQueue:Clear()
        for _, ActionList in ipairs(pending) do
          self.StepQueue:PushStepActionList(ActionList)
        end
      elseif BoardController:GetDeferFlushStageAdvanceUntilLineAnims() then
        return
      else
        local lc = BoardController:GetLogicalConnectionNodeState()
        if lc and lc.HasPendingUIAnimLineAnims and lc:HasPendingUIAnimLineAnims() then
          return
        end
      end
    elseif sched and sched:IsWaitingStageLineAnim() and sched:GetLineDrawPending() > 0 and pending and #pending > 0 then
      self._deferStageAdvanceResolve = false
      self.StepQueue:Clear()
      for _, ActionList in ipairs(pending) do
        self.StepQueue:PushStepActionList(ActionList)
      end
    else
      self._deferStageAdvanceResolve = false
      flushStageAdvanceUIAnimIfNeeded(self.MainController)
      flushRemainingStageScenarioGates(self.MainController)
      local pid = self.MainController.PendingStagePerformID
      self.MainController.PendingStagePerformID = nil
      if pid then
        self.MainController.ParentSubModule.Delegate_EnterDramaState:Broadcast(pid)
      else
        self.FSM:ChangeState(self.MainController.StateType.UIOp)
      end
      return
    end
  end
  local bFinishAll = self.StepQueue:TickStep(DeltaTime)
  if bFinishAll then
    if not flushStageAdvanceUIAnimIfNeeded(self.MainController) then
      return
    end
    flushRemainingStageScenarioGates(self.MainController)
    if self.MainController.PendingStagePerformID then
      local PerformID = self.MainController.PendingStagePerformID
      self.MainController.PendingStagePerformID = nil
      _SP.Logger.LogFormat("[CBN_ClueBoardMain] UIAnimState - UIAnim\229\174\140\230\136\144,\232\191\155\229\133\165\230\188\148\229\135\186\231\138\182\230\128\129,\230\188\148\229\135\186ID: %d", PerformID)
      self.MainController.ParentSubModule.Delegate_EnterDramaState:Broadcast(PerformID)
    else
      self.FSM:ChangeState(self.MainController.StateType.UIOp)
    end
  end
end

local DragClueState = _SP.MakeClass(BaseStatePath)

function DragClueState:_ApplyDragClueZoom()
  local bc = self.MainController.BoardController
  if not bc then
    return
  end
  local activeID = self.MainController:GetActiveDragAddBtnID() or bc:GetSelectedAddBtn()
  local clueCount = 0
  if activeID then
    local _, total = self.MainController:GetCurrentAddBtnClueStatus(activeID)
    clueCount = total or 0
  end
  local zoomAlpha = GetZoomAlphaByClueCount(clueCount)
  if zoomAlpha then
    _SP.Logger.LogFormat("[CBN_ClueBoardMain] DragClueState \230\139\150\230\139\189\231\188\169\230\148\190 AddBtnID=%s clueCount=%d alpha=%.2f", tostring(activeID), clueCount, zoomAlpha)
    bc:ApplyClueBoardZoomToAlpha(zoomAlpha)
  end
end

function DragClueState:OnEnter(...)
  _SP.Logger.LogFormat("[CBN_ClueBoardMain] DragClueState:OnEnter - \232\191\155\229\133\165\230\139\150\229\138\168\231\186\191\231\180\162\231\138\182\230\128\129")
  if self.MainController.SetDragExitAsFull then
    self.MainController:SetDragExitAsFull(false)
  end
  self.MainController:SetZoomBarVisible(false)
  self.MainController:OpenClueDragMain()
  self:_ApplyDragClueZoom()
  if self.MainController.BoardController then
    local bc = self.MainController.BoardController
    if self.MainController.IsRecallEnterDrag and self.MainController:IsRecallEnterDrag() then
      self.MainController:SetRecallEnterDrag(false)
      local recallAddBtnID = self.MainController:GetActiveDragAddBtnID()
      if not recallAddBtnID then
        local target = bc:GetPriorityTarget()
        if target and target.type == "AddBtn" then
          recallAddBtnID = target.addBtnID
        elseif target and target.type == "DeduceBtn" then
          recallAddBtnID = target.deduceBtnID
        end
      end
      for aid, wbp in pairs(bc.AddBtnMap or {}) do
        local vis = wbp and wbp.GetVisibility and tostring(wbp:GetVisibility()) or "?"
        local anim = wbp and wbp.Btn_Out and "\230\156\137Btn_Out" or "\230\151\160Btn_Out"
        _SP.Logger.LogFormat("[CBN_ClueUndo] OnEnter\230\146\164\228\184\139\229\136\134\230\148\175 AddBtnID=%d \229\143\175\232\167\129\230\128\167=%s %s", aid, vis, anim)
      end
      if recallAddBtnID and bc.FocusOnClueColumn then
        _SP.Logger.LogFormat("[CBN_ClueUndo] DragClueState:OnEnter \230\146\164\228\184\139\232\129\154\231\132\166\231\186\191\231\180\162\229\136\151 AddBtnID=%s", tostring(recallAddBtnID))
        bc:FocusOnClueColumn(recallAddBtnID)
      else
        _SP.Logger.LogWarn("[CBN_ClueUndo] DragClueState:OnEnter \230\146\164\228\184\139\232\191\155\229\133\165\230\139\150\230\139\189\230\128\129\228\189\134\230\151\160 AddBtnID/FocusOnClueColumn")
      end
    else
      local target = bc:GetPriorityTarget()
      local activeID = self.MainController:GetActiveDragAddBtnID()
      if not activeID and target and target.type == "AddBtn" then
        activeID = target.addBtnID
      end
      if activeID and bc.FocusOnClueColumn then
        _SP.Logger.LogFormat("[CBN_DragClose] DragClueState:OnEnter \232\191\155\229\133\165\230\139\150\230\139\189\230\128\129\232\129\154\231\132\166\231\186\191\231\180\162\229\136\151 AddBtnID=%s", tostring(activeID))
        bc:FocusOnClueColumn(activeID)
      elseif target and target.type == "AddBtn" then
        bc:FocusOnAddBtn(target.addBtnID)
      end
    end
  end
  self.MainController:RefreshGamepadInputPromptsVisibility()
  self.MainController:SetDragClueHideBtnLocate(true)
  if self.MainController.BoardController then
    local bc = self.MainController.BoardController
    bc:SetTouchable(false)
    self.MainController:SetWidgetLuaBindingValue("DragTestVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.MainController:CloseSidebar()
  self.MainController:ClearSidebarWidget()
  self.DragEdgeOffset = GetCaseConstNumber("DragEdgeOffset")
  local boardCtrl = self.MainController.BoardController
  local bcNav = boardCtrl and boardCtrl.GamepadNavigation
  if bcNav then
    bcNav:RebuildNavigationGraph()
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] DragClueState:OnEnter \233\135\141\229\187\186\230\148\182\231\170\132\229\175\188\232\136\170\229\155\190 (hasNodes=%s activeID=%s)", tostring(bcNav:HasGraphNodes()), tostring(self.MainController:GetActiveDragAddBtnID() or boardCtrl:GetSelectedAddBtn()))
  end
end

function DragClueState:OnExit()
  _SP.Logger.LogFormat("[CBN_DragClose] DragClueState:OnExit")
  local mc = self.MainController
  mc:RefreshGamepadInputPromptsVisibility()
  local activeID = mc:GetActiveDragAddBtnID()
  _SP.Logger.LogFormat("[CBN_DragClose] DragClueState:OnExit activeID=%s", tostring(activeID))
  local restoredWidgets = {}
  local bExitAsFull = mc.ConsumeDragExitAsFull and mc:ConsumeDragExitAsFull() or false
  if activeID and mc.BoardController then
    local placed, total = mc:GetCurrentAddBtnClueStatus(activeID)
    _SP.Logger.LogFormat("[CBN_DragClose] DragClueState:OnExit \232\174\161\230\149\176\230\159\165\232\175\162 AddBtnID=%d placed=%d total=%d \230\148\190\230\187\161\230\160\135\232\174\176=%s", activeID, placed, total, tostring(bExitAsFull))
    if bExitAsFull then
      _SP.Logger.LogFormat("[CBN_DragClose] DragClueState:OnExit \230\148\190\230\187\161\230\160\135\232\174\176\229\145\189\228\184\173 AddBtnID=%s placed=%d/%d -> \228\184\141\230\146\173\229\133\165\229\156\186(\229\190\133\229\155\158\229\140\133\230\148\182\230\157\159)", tostring(activeID), placed, total)
    elseif total > 0 and total <= placed then
      _SP.Logger.LogFormat("[CBN_DragClose] DragClueState:OnExit \230\148\190\230\187\161 AddBtnID=%s placed=%d/%d -> \229\136\134\230\161\163\232\181\176\229\144\145: %s", tostring(activeID), placed, total, mc.RefreshDeduceBtnVisibility and "+\229\136\183\230\150\176\230\142\168\230\188\148\230\140\137\233\146\174\230\152\190\233\154\144" or "+\229\133\179\233\151\173AddBtn(\232\128\129\230\142\168\232\191\155\233\147\190\232\183\175)")
      mc.BoardController:CloseAddBtn(activeID)
      local dragSys = mc.ParentSubModule and mc.ParentSubModule:GetSubModuleSystem("ClueDrag")
      if dragSys and dragSys.RefreshSystemAddBtnData then
        dragSys:RefreshSystemAddBtnData(mc:GetCurrentCaseID())
        mc.ParentSubModule.Delegate_ClueBoardNew_SessionUIRefresh:Broadcast()
      end
      if mc.RefreshDeduceBtnVisibility then
        mc:RefreshDeduceBtnVisibility()
      end
    else
      _SP.Logger.LogFormat("[CBN_DragClose] DragClueState:OnExit \230\156\170\230\148\190\230\187\161 AddBtnID=%s placed=%d/%d -> AddBtn \233\135\141\231\142\176", tostring(activeID), placed, total)
      local playedWidget = mc.BoardController:PlayAddBtnAnimBackIn(activeID)
      if playedWidget then
        restoredWidgets[playedWidget] = true
      end
    end
  end
  if mc.BoardController and mc.BoardController.AddBtnMap then
    for aid, wbp in pairs(mc.BoardController.AddBtnMap) do
      local vis = wbp and wbp.GetVisibility and wbp:GetVisibility() or nil
      local bSameNodeAsFull = bExitAsFull and activeID and mc.BoardController.IsAddBtnOnSameNode and mc.BoardController:IsAddBtnOnSameNode(aid, activeID) or false
      if aid ~= activeID and not bSameNodeAsFull and not restoredWidgets[wbp] and (vis == UE.ESlateVisibility.Collapsed or vis == UE.ESlateVisibility.Hidden) then
        local w = mc.BoardController:PlayAddBtnAnimBackIn(aid)
        if w then
          restoredWidgets[w] = true
        end
      end
    end
  end
  mc:SetActiveDragAddBtnID(nil)
  if mc.BoardController then
    mc.BoardController:SetTouchable(true)
    mc:SetWidgetLuaBindingValue("DragTestVisibility", UE.ESlateVisibility.Collapsed)
  end
  mc:CloseClueDragMain()
  mc:SetZoomBarVisible(true)
  mc:SetDragClueHideBtnLocate(false)
  self.DeltaRatio = nil
end

function DragClueState:OnUpdate(DeltaTime)
end

local DramaState = _SP.MakeClass(BaseStatePath)

function DramaState:OnEnter(...)
  local PerformID = select(1, ...) or self.MainController.CurrentPerformID
  local sm = self.MainController.ParentSubModule
  if PerformID and PerformID > 0 and sm and sm.OpenCaseVideo then
    self.FSM:SetLocked(true)
    sm:OpenCaseVideo(PerformID)
  else
    _SP.Logger.LogWarn("[CBN_ClueBoardFSM] DramaState:OnEnter no valid PerformID or OpenCaseVideo unavailable, fallback to UIOp.")
    self.FSM:ChangeState(self.MainController.StateType.UIOp)
  end
end

function DramaState:OnExit()
  self.FSM:SetLocked(false)
  self.MainController.CurrentPerformID = nil
  local mc = self.MainController
  local sm = mc.ParentSubModule
  if sm then
    sm:CloseWidget("UMG_ClueBoardNew_CaseVideo")
  end
  local bc = mc.BoardController
  if bc and bc.RefreshClueBoardPlayTagVisibility then
    bc:RefreshClueBoardPlayTagVisibility()
  end
  if bc and bc.RefreshClueBoardCompleteState then
    bc:RefreshClueBoardCompleteState()
  end
end

function DramaState:OnUpdate(DeltaTime)
end

local FirstOpenState = _SP.MakeClass(BaseStatePath)
local FIRST_OPEN_INPUT_KEY = "ClueBoardNew_FirstOpen"
local FIRST_OPEN_PLAY_REASON = "ClueBoardNew:FirstOpen"

function FirstOpenState:OnEnter(CaseID, ScenarioID, InitialPerformID)
  _SP.Logger.LogFormat("[CBN_ClueBoardFSM] FirstOpenState:OnEnter CaseID=%s ScenarioID=%s InitialPerformID=%s", tostring(CaseID), tostring(ScenarioID), tostring(InitialPerformID))
  self._CaseID = CaseID
  self._PendingScenarioID = ScenarioID
  self._InitialPerformID = InitialPerformID
  self._InputDisabled = false
  local MC = self.MainController
  MC.ParentSubModule:MarkCaseBoardOpened(CaseID)
  if not MC.ScenarioSys then
    _SP.Logger.LogWarn("[CBN_ClueBoardFSM] FirstOpen no ScenarioSys, fallback to InitialPerformID or UIOp.")
    if InitialPerformID and InitialPerformID > 0 then
      self:_PlayInitialPerform()
    else
      self.FSM:ChangeState(MC.StateType.UIOp)
    end
    return
  end
  if ScenarioID and ScenarioID > 0 then
    local ScenarioType = MC.ScenarioSys:GetScenarioType(ScenarioID)
    local ETypeD = _SP.DataManager.DataEnumTypeConfig.ScenarioType.D
    if ScenarioType == ETypeD then
      _SP.Logger.LogWarn("[CBN_ClueBoardFSM] FirstOpen refuses D-type scenario (no end callback). CaseID=%s ScenarioID=%s", tostring(CaseID), tostring(ScenarioID))
      if InitialPerformID and InitialPerformID > 0 then
        self:_PlayInitialPerform()
      else
        self.FSM:ChangeState(MC.StateType.UIOp)
      end
      return
    end
    _SP.UIManager:DisableInput(FIRST_OPEN_INPUT_KEY)
    self._InputDisabled = true
    MC:CloseSidebar()
    local PlayerParams = MC.ScenarioSys:GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = {ScenarioID}
    PlayerParams.PlayReason = FIRST_OPEN_PLAY_REASON
    PlayerParams.LuaObj = self
    PlayerParams.LuaCallBack = FirstOpenState.OnScenarioPlayEnd
    MC.ScenarioSys:ControllerPlay(PlayerParams)
    return
  end
  if InitialPerformID and InitialPerformID > 0 then
    self:_PlayInitialPerform()
    return
  end
  self.FSM:ChangeState(MC.StateType.UIOp)
end

function FirstOpenState:_PlayInitialPerform()
  local MC = self.MainController
  if not self._InitialPerformID or self._InitialPerformID <= 0 then
    self:_FallbackToUIOp()
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardFSM] FirstOpenState _PlayInitialPerform PerformID=%d", self._InitialPerformID)
  MC.ParentSubModule.Delegate_EnterDramaState:Broadcast(self._InitialPerformID)
end

function FirstOpenState:OnScenarioPlayEnd()
  _SP.Logger.LogFormat("[CBN_ClueBoardFSM] FirstOpenState:OnScenarioPlayEnd CaseID=%s ScenarioID=%s", tostring(self._CaseID), tostring(self._PendingScenarioID))
  if self._InitialPerformID and self._InitialPerformID > 0 then
    self:_PlayInitialPerform()
  else
    self:_FallbackToUIOp()
  end
end

function FirstOpenState:_FallbackToUIOp()
  if not self.FSM then
    return
  end
  if self.FSM.CurrentStateType ~= self.MainController.StateType.FirstOpen then
    return
  end
  self.FSM:ChangeState(self.MainController.StateType.UIOp)
end

function FirstOpenState:OnExit()
  _SP.Logger.LogFormat("[CBN_ClueBoardFSM] FirstOpenState:OnExit CaseID=%s", tostring(self._CaseID))
  if self._InputDisabled then
    _SP.UIManager:EnableInput(FIRST_OPEN_INPUT_KEY)
    self._InputDisabled = false
  end
  self._PendingScenarioID = nil
  self._InitialPerformID = nil
  self._CaseID = nil
end

function FirstOpenState:OnUpdate(_)
end

local TruthReviewState = _SP.MakeClass(BaseStatePath)

function TruthReviewState:OnEnter(...)
  _SP.Logger.LogFormat("[CBN_ClueBoardMain] TruthReviewState:OnEnter")
  self.MainController:CloseSidebar()
  self.MainController:EnterTruthReviewOverlay()
end

function TruthReviewState:OnExit()
  self.MainController:ExitTruthReviewOverlay()
end

function TruthReviewState:OnUpdate(DeltaTime)
end

local SwitchCaseState = _SP.MakeClass(BaseStatePath)

function SwitchCaseState:OnEnter(...)
  _SP.Logger.LogFormat("[CBN_ClueBoardMain] SwitchCaseState:OnEnter")
  self.MainController:CloseSidebar()
  self.MainController.ViewModel:OpenWidget("UMG_ClueBoardNew_SwitchCase")
end

function SwitchCaseState:OnExit()
  _SP.Logger.LogFormat("[CBN_ClueBoardMain] SwitchCaseState:OnExit")
  self.MainController.ViewModel:CloseWidget("UMG_ClueBoardNew_SwitchCase")
end

local SidebarState = _SP.MakeClass(BaseStatePath)

function SidebarState:OnEnter(...)
  _SP.Logger.LogFormat("[CBN_ClueBoardMain] SidebarState:OnEnter")
  self.MainController:RefreshGamepadInputPromptsVisibility()
end

function SidebarState:OnExit()
  _SP.Logger.LogFormat("[CBN_ClueBoardMain] SidebarState:OnExit")
  self.MainController:SetResumeFromSidebar(true)
end

return {
  StartState = StartState,
  UIOpState = UIOpState,
  UIAnimState = UIAnimState,
  DragClueState = DragClueState,
  DramaState = DramaState,
  FirstOpenState = FirstOpenState,
  TruthReviewState = TruthReviewState,
  SwitchCaseState = SwitchCaseState,
  SidebarState = SidebarState,
  TryFinishUIAnimAfterDeferredStageFlush = tryFinishUIAnimAfterDeferredStageFlush
}
