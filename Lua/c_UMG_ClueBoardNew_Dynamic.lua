local c_UMG_ClueBoardNew_Dynamic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local lt_CSM_CBN_BoardSnapshotApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/ClueBoardDynamic/lt_CSM_CBN_BoardSnapshotApply")
local lt_CSM_CBN_States = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/FSM/lt_CSM_CBN_States")
local lc_NodeState_LogicalConnection = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeState_LogicalConnection")
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
local lt_CSM_CBN_CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local lt_CSM_CBN_AutoPutScheduler = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_AutoPutScheduler")
local lt_CSM_CBN_GamepadNavigation = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_GamepadNavigation")
local lt_CSM_CBN_CaseEndingUI = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseEndingUI")
local lt_CSM_CBN_MainStageAnim = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lt_CSM_CBN_MainStageAnim")
local LayoutMgrClass = _SP.MakeClass("/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_ClutBoradNewLayout")
local BoardUMGTypeEnum = _SP.DataManager.DataEnumTypeConfig.BoardUMGType
local BoardNodeHandler_Clue = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandler_Clue")
local BoardNodeHandler_Conclusion = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandler_Conclusion")
local BoardNodeHandler_AddBtn = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandler_AddBtn")
local BoardNodeHandler_SavePoint = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandler_SavePoint")
local BoardNodeHandler_MainStage = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandler_MainStage")
local BoardNodeHandler_Ending = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandler_Ending")
local BoardNodeHandler_DeduceBtn = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/BoardNodes/BoardNodeHandler_DeduceBtn")
local SPUtil = require("Util.SPUtil")
local ZOOM_SCALE_RATE = 0.02
local OPEN_FOCUS_ANIM_DELAY = 0.3

local function ApplyCaseUITableToClueBoardDragPanel(drag, cfg)
  local smin, smax = cfg.ScaleMin, cfg.ScaleMax
  if nil == smin or nil == smax then
    return
  end
  if smin >= smax then
    _SP.Logger.LogWarn("[CBN_ClueBoardDynamic] C_CaseUITable ScaleMin/ScaleMax \230\151\160\230\149\136 (ScaleMax<=ScaleMin)\239\188\140\232\183\179\232\191\135 DragPanel \231\188\169\230\148\190\232\190\185\231\149\140")
    return
  end
  drag.MinScale = smin
  drag.MaxScale = smax
  local alpha = cfg.Alpha
  if nil == alpha then
    alpha = 0
  end
  alpha = UE.UKismetMathLibrary.FClamp(alpha, 0, 1)
  local scale0 = smin + (smax - smin) * alpha
  drag:SetTargetScale(scale0, true)
end

function c_UMG_ClueBoardNew_Dynamic:OnInitialize()
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] OnInitialize - \229\138\168\230\128\129\230\161\136\228\187\182\230\157\191\229\136\157\229\167\139\229\140\150\229\188\128\229\167\139")
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.CaseSys = self.CaseModule:GetSubModuleSystem("Case")
  self._LogicalConnectionIndices = {}
  self._CachedLineListForConnections = nil
  self.AddBtnMap = {}
  self.GamepadAddBtnBindMap = {}
  self.DeduceBtnMap = {}
  self.CaseMainStageWidget = nil
  self.bInUIAnimState = false
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.LayoutMgr = LayoutMgrClass.New(self.WidgetBP.Board_ItemCreator_Panel)
  self.LayoutMgr._BoardDynamic = self
  self._BoardHandlers = {
    Clue = BoardNodeHandler_Clue.New(self),
    Conclusion = BoardNodeHandler_Conclusion.New(self),
    AddBtn = BoardNodeHandler_AddBtn.New(self),
    SavePoint = BoardNodeHandler_SavePoint.New(self),
    MainStage = BoardNodeHandler_MainStage.New(self),
    Ending = BoardNodeHandler_Ending.New(self),
    DeduceBtn = BoardNodeHandler_DeduceBtn.New(self)
  }
  self._ClueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable) or {}
  self.MainStageUILoadHandleTable = {}
  self._BoardUmgLoadHandleTable = {}
  self._LastZoomTargetAlpha = nil
  self._ClueBoardCommonBoard = nil
  self._DeferConclusionAddBtnUntilUIAnim = false
  self._PrevAddBtnNodeMap = nil
  self._PendingFocusAddBtnAfterPutClueID = nil
  self._LogicalConnectionNodeState = lc_NodeState_LogicalConnection.CreateForBoard(self)
  self._UIAnimExistingNodeIds = nil
  self._UIAnimNewNodeWidgetIndices = nil
  self._UIAnimSilentEmptyNodeWidgetIndices = nil
  self._PendingUIAnimStepList = nil
  self._UIAnimPendingLineAnimIndices = nil
  self._UIAnimOnItemShownHandle = nil
  self._UIAnimNewAddBtnIds = nil
  self._PendingStageAdvanceID = nil
  self._StageGateBoundaryPos = nil
  self._PendingStageAdvanceIDSet = nil
  self._DeferredClientStagePreAdvanceSet = nil
  self._DeferredStageAdvanceSeq = nil
  self._BuiltStageAdvanceIDSet = nil
  self._IsServerStageAdvancePending = nil
  self._StageAdvanceUIAnimPending = nil
  self._SuppressStageAdvanceFlushOnUIAnimExit = false
  self._UIAnimAllNodesCreated = nil
  self._UIAnimExistingLineIndices = nil
  self._UIAnimPendingDotIndices = nil
  self._NonStagePendingLineCommonIn = nil
  self._NonStageLineCommonInHandle = nil
  self._DisplayedLineSegmentKeys = nil
  self._EstablishedLineWidgetIndices = nil
  self._PrevDisplayedSegmentKeys = nil
  self._LineAnimOnlyNewSegments = nil
  self._DeferFlushStageAdvanceUntilLineAnims = false
  self._AutoPutScheduler = lt_CSM_CBN_AutoPutScheduler.New(self)
  self.GamepadNavigation = lt_CSM_CBN_GamepadNavigation.New(self)
  self._PendingNavRebuild = false
  self._bOpenFocusAnimActive = nil
  self._bOpenFocusAnimFirstFrame = nil
  self._OpenFocusAnimDelayRemaining = nil
  self._OpenFocusTarget = nil
end

function c_UMG_ClueBoardNew_Dynamic:_GetClueBoardShellLua()
  return self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
end

function c_UMG_ClueBoardNew_Dynamic:_GetBoardDataSys()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("BoardData") or nil
end

function c_UMG_ClueBoardNew_Dynamic:_GetDragSys()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("ClueDrag") or nil
end

function c_UMG_ClueBoardNew_Dynamic:GetStageAdvanceUIAnimPending()
  return self._StageAdvanceUIAnimPending == true
end

function c_UMG_ClueBoardNew_Dynamic:IsInDragClue()
  local shellLua = self:_GetClueBoardShellLua()
  return shellLua and shellLua.FSM and shellLua.StateType and shellLua.FSM.CurrentStateType == shellLua.StateType.DragClue
end

function c_UMG_ClueBoardNew_Dynamic:GetDeferFlushStageAdvanceUntilLineAnims()
  return self._DeferFlushStageAdvanceUntilLineAnims == true
end

function c_UMG_ClueBoardNew_Dynamic:SetDeferFlushStageAdvanceUntilLineAnims(bDefer)
  self._DeferFlushStageAdvanceUntilLineAnims = bDefer and true or false
end

function c_UMG_ClueBoardNew_Dynamic:GetPendingUIAnimStepList()
  return self._PendingUIAnimStepList
end

function c_UMG_ClueBoardNew_Dynamic:GetUIAnimPendingLineAnimIndices()
  return self._UIAnimPendingLineAnimIndices
end

function c_UMG_ClueBoardNew_Dynamic:GetSuppressStageAdvanceFlushOnUIAnimExit()
  return self._SuppressStageAdvanceFlushOnUIAnimExit == true
end

function c_UMG_ClueBoardNew_Dynamic:ClearSuppressStageAdvanceFlushOnUIAnimExit()
  self._SuppressStageAdvanceFlushOnUIAnimExit = false
end

function c_UMG_ClueBoardNew_Dynamic:GetLogicalConnectionNodeState()
  return self._LogicalConnectionNodeState
end

function c_UMG_ClueBoardNew_Dynamic:GetAutoPutScheduler()
  return self._AutoPutScheduler
end

function c_UMG_ClueBoardNew_Dynamic:GetSelectedNodeID()
  return self._SelectedNodeID
end

function c_UMG_ClueBoardNew_Dynamic:GetCurrentCaseIDForBoard()
  return self.ParentSubModule:GetCurrentCaseID() or 0
end

function c_UMG_ClueBoardNew_Dynamic:GetCaseUIConfigForBoard(CaseID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CaseID)
end

function c_UMG_ClueBoardNew_Dynamic:GetCaseWidgetStyleRow(caseID)
  local caseId = caseID or self:GetCurrentCaseIDForBoard()
  if self._CaseWidgetStyleRowCacheCaseID == caseId and self._CaseWidgetStyleRowCache ~= nil then
    return self._CaseWidgetStyleRowCache
  end
  if not self.CaseSys then
    return nil
  end
  local ct = self.CaseSys:GetCaseType(caseId)
  local row = lt_CSM_CBN_CaseWidgetTable.FindWidgetUITableRowByCaseType(ct)
  if row then
    self._CaseWidgetStyleRowCacheCaseID = caseId
    self._CaseWidgetStyleRowCache = row
  end
  return row
end

function c_UMG_ClueBoardNew_Dynamic:_GetClueBoardImagePath(ClueID)
  local cfg = self._ClueCfgMap[ClueID]
  local smc = self.ParentSubModule.SubModuleConfig
  if cfg and cfg.CardImagePath then
    return cfg.CardImagePath
  end
  return string.format(smc.ClueBoardImagePath, ClueID, ClueID)
end

function c_UMG_ClueBoardNew_Dynamic:_SetSelectedAddBtn(AddBtnID)
  local drag = self:_GetDragSys()
  if drag and drag.SetSelectedAddBtn then
    drag:SetSelectedAddBtn(AddBtnID)
  end
end

function c_UMG_ClueBoardNew_Dynamic:GetSelectedAddBtn()
  local drag = self:_GetDragSys()
  if drag and drag.GetSelectedAddBtn then
    return drag:GetSelectedAddBtn()
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:IsDragClueSelectedAddBtn(AddBtnID)
  local drag = self:_GetDragSys()
  local selNodeId = drag and drag.GetSelectedNodeId and drag:GetSelectedNodeId() or nil
  if not selNodeId then
    return false
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = AddButtonTable and AddButtonTable[AddBtnID]
  local nodeId = row and tonumber(row.NodeID)
  return nil ~= nodeId and nodeId == selNodeId
end

function c_UMG_ClueBoardNew_Dynamic:_GetNodeByClueID(ClueID)
  local bd = self:_GetBoardDataSys()
  if bd and bd.GetNodeByClueID then
    return bd:GetNodeByClueID(ClueID)
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:GetNodeByClueID(ClueID)
  return self:_GetNodeByClueID(ClueID)
end

function c_UMG_ClueBoardNew_Dynamic:_GetNodeByConclusionID(ConclusionID)
  local bd = self:_GetBoardDataSys()
  if bd and bd.GetNodeByConclusionID then
    return bd:GetNodeByConclusionID(ConclusionID)
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:OnUnInitialize()
  lt_CSM_CBN_MainStageAnim.Clear(self)
  if self._ClueBoardDragPanelMouseClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ClueBoardDragPanelMouseClickHandle)
    self._ClueBoardDragPanelMouseClickHandle = nil
  end
  if self._ClueBoardDragPanelScaleChangedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ClueBoardDragPanelScaleChangedHandle)
    self._ClueBoardDragPanelScaleChangedHandle = nil
  end
  self:UnregisterCaseTitlePanMovement()
  if self._FocusAddBtnFastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._FocusAddBtnFastTickHandle)
    self._FocusAddBtnFastTickHandle = nil
  end
  if self._AutoPutScheduler then
    self._AutoPutScheduler:Reset()
    self._AutoPutScheduler = nil
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if self.RedDotPerformBindID and RedDotUIModule then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotPerformBindID)
    self.RedDotPerformBindID = nil
  end
  self._FocusAddBtnPendingID = nil
  if self.MainStageUILoadHandleTable then
    for _, h in pairs(self.MainStageUILoadHandleTable) do
      if h and h.ReleaseAll then
        h:ReleaseAll()
      end
    end
    self.MainStageUILoadHandleTable = nil
  end
  if self._BoardUmgLoadHandleTable then
    for _, h in pairs(self._BoardUmgLoadHandleTable) do
      h:ReleaseAll()
    end
    self._BoardUmgLoadHandleTable = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self._ClueBoardCommonBoard = nil
  self._CaseWidgetStyleRowCacheCaseID = nil
  self._CaseWidgetStyleRowCache = nil
end

function c_UMG_ClueBoardNew_Dynamic:OnShow()
  local CurrentCaseID = self:GetCurrentCaseIDForBoard()
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] OnShow - \229\138\168\230\128\129\230\161\136\228\187\182\230\157\191\229\188\128\229\167\139\230\152\190\231\164\186,CaseID: %d", CurrentCaseID)
  self:InitClueBoardDragPanel()
  local shell = self:_GetClueBoardShellLua()
  if shell and shell.UpdateZoom then
    shell:UpdateZoom()
  end
  self.NodeBtnBindIDMap = {}
  self.GamepadNodeBtnBindIDMap = {}
  self:ResetBoardItemCreator()
  self:InitCaseUI()
  if self.GamepadNavigation then
    self._PendingNavRebuild = true
  end
  if not self.TickHandle then
    self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  self.BindID_BoardSnapshotUpdated = self.ParentSubModule.Delegate_BoardSnapshotUpdated:Register(self, self.OnBoardSnapshotUpdated)
  self.BindID_CluePutOnBoard = self.CaseModule.Delegate_CluePutOnBoard:Register(self, self.OnCluePutOnBoard)
  self.BindID_AddBtnSelected = self.ParentSubModule.Delegate_AddBtnSelected:Register(self, self.OnAddBtnSelected)
  self.BindID_AddBtnDisappear = self.ParentSubModule.AddBtnDisappearEvent:Register(self, self.OnAddBtnDisappear)
  self.BindID_UIAnimStateEnter = self.ParentSubModule.Delegate_UIAnimStateEnter:Register(self, self.OnUIAnimStateEnter)
  self.BindID_UIAnimStateExit = self.ParentSubModule.Delegate_UIAnimStateExit:Register(self, self.OnUIAnimStateExit)
  self.BindID_CaseUpdateForSavePoint = self.CaseModule.Delegate_CaseUpdate:Register(self, self._OnRefreshSavePointLockView)
  self.BindID_CaseUpdateForMainStage = self.CaseModule.Delegate_CaseUpdate:Register(self, self._OnCaseUpdateRefreshMainStageComplete)
  self.BindID_StageAdvanceForSavePoint = self.CaseModule.Delegate_StageAdvance:Register(self, self._OnCaseStageAdvanced)
  self.BindID_CaseBackForDynamic = self.CaseModule.Delegate_CaseBackSuccess:Register(self, self.OnCaseBackSuccess)
  self:RefreshAllSavePointLockView()
  self:_RefreshAutoPutQueueAndStartPump()
  self._bOpenFocusAnimActive = true
  self._bOpenFocusAnimFirstFrame = true
  self._OpenFocusAnimDelayRemaining = OPEN_FOCUS_ANIM_DELAY
  self._OpenFocusTarget = nil
end

function c_UMG_ClueBoardNew_Dynamic:_RefreshAutoPutQueueAndStartPump()
  local sched = self._AutoPutScheduler
  if not sched then
    return
  end
  local caseId = self:GetCurrentCaseIDForBoard()
  sched:RefreshQueue(caseId and self.CaseSys:GetCaseData(caseId))
  sched:StartPump()
end

function c_UMG_ClueBoardNew_Dynamic:_TryFlushDeferCluePutPresentation()
  if self._StageAdvanceUIAnimPending then
    return
  end
  local sched = self._AutoPutScheduler
  if sched and sched:_IsAutoPutPumpBlocked() then
    return
  end
  if self._DeferConclusionAddBtnUntilUIAnim then
    lt_CSM_CBN_BoardSnapshotApply.FlushDeferUIAnim(self)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_OnAutoPutDeferPumpTick()
  local sched = self._AutoPutScheduler
  if not sched then
    return
  end
  sched:_ClearDeferPumpTick()
  if sched._pendingStageAdvanceCheck then
    sched._pendingStageAdvanceCheck = false
  end
  self:_TryFlushDeferCluePutPresentation()
  if sched:_IsAutoPutPumpBlocked() then
    sched:RequestPumpAfterUIAnim()
    return
  end
  if not self.bInUIAnimState then
    self:_EnterAutoPutPacingUIAnim()
    sched:RequestPumpAfterUIAnim()
    return
  end
  sched:_TryPumpAfterPutResolved()
end

function c_UMG_ClueBoardNew_Dynamic:_EnterAutoPutPacingUIAnim()
  local panel = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  if not panel or not panel.FSM then
    return
  end
  panel.FSM:ChangeState(panel.StateType.UIAnim, {})
end

function c_UMG_ClueBoardNew_Dynamic:BeginUIAnimLineDrawSync(lineDrawStepCount)
  if self._AutoPutScheduler then
    self._AutoPutScheduler:OnLineDrawSyncBegin(lineDrawStepCount)
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnUIAnimLineDrawStepCompleted(_edgeType)
  if self._AutoPutScheduler then
    self._AutoPutScheduler:OnLineDrawStepCompleted()
  end
  self:MaybeCompleteDeferredStageAdvanceFlush()
end

function c_UMG_ClueBoardNew_Dynamic:MaybeCompleteDeferredStageAdvanceFlush()
  if not self._DeferFlushStageAdvanceUntilLineAnims then
    return
  end
  if not self._StageAdvanceUIAnimPending then
    self._DeferFlushStageAdvanceUntilLineAnims = false
    return
  end
  local lc = self._LogicalConnectionNodeState
  if lc and lc.HasPendingUIAnimLineAnims and lc:HasPendingUIAnimLineAnims() then
    return
  end
  self._DeferFlushStageAdvanceUntilLineAnims = false
  lt_CSM_CBN_BoardSnapshotApply.FlushDeferStageAdvanceUIAnim(self)
  if not self._StageAdvanceUIAnimPending and not self._DeferFlushStageAdvanceUntilLineAnims then
    local sched = self._AutoPutScheduler
    if sched and (sched._waitingStageLineAnim or (sched._lineDrawPending or 0) > 0) then
      sched._waitingStageLineAnim = false
      sched._lineDrawPending = 0
    end
  end
  local panel = self:_GetClueBoardShellLua()
  if panel and lt_CSM_CBN_States.TryFinishUIAnimAfterDeferredStageFlush then
    lt_CSM_CBN_States.TryFinishUIAnimAfterDeferredStageFlush(panel)
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnCoreTick(DeltaTime)
  if self._PendingNavRebuild then
    if self.GamepadNavigation then
      self.GamepadNavigation:RebuildNavigationGraph()
      if self.GamepadNavigation:HasGraphNodes() then
        self._PendingNavRebuild = false
        if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and not self.GamepadNavigation:GetCurrentFocusNodeID() then
          _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] OnCoreTick _PendingNavRebuild -> SetGamepadFocusOnPriorityTarget")
          self:SetGamepadFocusOnPriorityTarget(true)
        end
      end
    else
      self._PendingNavRebuild = false
    end
  end
  if self._bOpenFocusAnimActive then
    if self._bOpenFocusAnimFirstFrame then
      self:_FocusMainStageInstant()
      self._bOpenFocusAnimFirstFrame = false
    else
      self._OpenFocusAnimDelayRemaining = self._OpenFocusAnimDelayRemaining - DeltaTime
      if self._OpenFocusAnimDelayRemaining <= 0 then
        self:FocusBoardOnTarget(self._OpenFocusTarget or self:GetPriorityTarget(true), false)
        self._OpenFocusTarget = nil
        self._bOpenFocusAnimActive = nil
        if self.TickHandle then
          _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
          self.TickHandle = nil
        end
      end
    end
    return
  end
  if self.CaseMainStageWidget and self.CaseMainStageWidget.WidgetBP then
    if self.CaseMainStageWidget.WidgetBP.Visibility == UE.ESlateVisibility.Collapsed then
      _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] OnCoreTick - CaseMainStageWidget Visibility: %s", self.CaseMainStageWidget.WidgetBP.Visibility)
      self.CaseMainStageWidget.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if not self._PendingNavRebuild and self.TickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
      self.TickHandle = nil
    end
    local DragSys = self:_GetDragSys()
    if DragSys then
      if self:IsInDragClue() then
        return
      end
      local sel = DragSys:GetAddBtnIdForFocusBoard()
      if not sel or self:IsAddBtnSlotOvertaken(sel) then
        return
      end
      self:FocusOnAddBtn(sel)
    end
  end
end

function c_UMG_ClueBoardNew_Dynamic:_ClearUIAnimState()
  if self._UIAnimOnItemShownHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._UIAnimOnItemShownHandle)
    self._UIAnimOnItemShownHandle = nil
  end
  self._UIAnimExistingNodeIds = nil
  self._UIAnimNewNodeWidgetIndices = nil
  self._UIAnimSilentEmptyNodeWidgetIndices = nil
  self._UIAnimLineDrawEndNodeIds = nil
  self._UIAnimPendingLineAnimIndices = nil
  self._UIAnimExistingLineIndices = nil
  self._UIAnimPendingDotIndices = nil
  self._UIAnimLineDrawVisibleDotIndices = nil
  self._UIAnimRevealedEndNodeIds = nil
  self._UIAnimAllNodesCreated = nil
  self._PendingUIAnimStepList = nil
  self._UIAnimNewAddBtnIds = nil
  self._StageAdvanceUIAnimPending = nil
  self._SuppressStageAdvanceFlushOnUIAnimExit = false
  self._PendingStageAdvanceID = nil
  self._StageGateBoundaryPos = nil
  self._PendingStageAdvanceIDSet = nil
  self._DeferredClientStagePreAdvanceSet = nil
  self._DeferredStageAdvanceSeq = nil
  self._BuiltStageAdvanceIDSet = nil
  self._IsServerStageAdvancePending = nil
  self._DeferConclusionAddBtnUntilUIAnim = false
  self._DeferFlushStageAdvanceUntilLineAnims = false
  self._EstablishedLineWidgetIndices = nil
  self._DisplayedLineSegmentKeys = nil
  self._PrevDisplayedSegmentKeys = nil
  self._LineAnimOnlyNewSegments = nil
end

function c_UMG_ClueBoardNew_Dynamic:ShowUIAnimLineDotForNode(nodeWidgetName, dotKind)
  if not nodeWidgetName then
    return
  end
  if not self._StageAdvanceUIAnimPending then
    local dotW
    if "pre" == dotKind then
      dotW = self:GetWidgetPreDot(nodeWidgetName)
    else
      dotW = self:GetWidgetPostDot(nodeWidgetName)
    end
    if dotW then
      dotW:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    return
  end
  local nodeObj = self:GetWidgetObj(nodeWidgetName)
  local dotIdx
  if "pre" == dotKind then
    dotIdx = nodeObj and nodeObj.PreDotIndex
  else
    dotIdx = nodeObj and nodeObj.PostDotIndex
  end
  if not dotIdx then
    return
  end
  self._UIAnimLineDrawVisibleDotIndices = self._UIAnimLineDrawVisibleDotIndices or {}
  self._UIAnimLineDrawVisibleDotIndices[dotIdx] = true
  local dotW
  if "pre" == dotKind then
    dotW = self:GetWidgetPreDot(nodeWidgetName)
  else
    dotW = self:GetWidgetPostDot(nodeWidgetName)
  end
  if dotW then
    dotW:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self._UIAnimPendingDotIndices then
      self._UIAnimPendingDotIndices[dotIdx] = nil
    end
    self._UIAnimLineDrawVisibleDotIndices[dotIdx] = nil
  else
    if self.LayoutMgr and self.LayoutMgr._FlushPendingItemShown then
      self.LayoutMgr:_FlushPendingItemShown(dotIdx)
      if "pre" == dotKind then
        dotW = self:GetWidgetPreDot(nodeWidgetName)
      else
        dotW = self:GetWidgetPostDot(nodeWidgetName)
      end
      if dotW then
        dotW:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        if self._UIAnimPendingDotIndices then
          self._UIAnimPendingDotIndices[dotIdx] = nil
        end
        self._UIAnimLineDrawVisibleDotIndices[dotIdx] = nil
        return
      end
    end
    _SP.Logger.LogWarn("[CBN_DOT_DEBUG] ShowUIAnimLineDotForNode dotW is nil node=%s kind=%s dotIdx=%s", tostring(nodeWidgetName), dotKind, tostring(dotIdx))
  end
end

function c_UMG_ClueBoardNew_Dynamic:RevealUIAnimEndNodeOnLineReach(endNodeId)
  if not endNodeId or 0 == endNodeId then
    return false
  end
  if not self._StageAdvanceUIAnimPending then
    return false
  end
  if not self._UIAnimNewNodeWidgetIndices then
    return false
  end
  self._UIAnimRevealedEndNodeIds = self._UIAnimRevealedEndNodeIds or {}
  if self._UIAnimRevealedEndNodeIds[endNodeId] then
    return false
  end
  local lg = self.LayoutMgr
  local key = "Node_" .. tostring(endNodeId)
  local widx = lg and lg.ClueBoardNodeNameToIndex and lg.ClueBoardNodeNameToIndex[key]
  if not widx or not self._UIAnimNewNodeWidgetIndices[widx] then
    return false
  end
  local clueMap, conMap
  if lt_CSM_CBN_BoardSnapshotApply and lt_CSM_CBN_BoardSnapshotApply.GetSnapMaps then
    clueMap, conMap = lt_CSM_CBN_BoardSnapshotApply.GetSnapMaps(self, self.CaseID)
  end
  local clueData = clueMap and clueMap[endNodeId]
  local conData = conMap and conMap[endNodeId]
  if clueData and clueData.ClueID then
    self:ShowClueNode(clueData.ClueID, clueData.bOnBoard)
  elseif conData and conData.ConclusionID then
    self:ShowConclusionOrEndingNode(conData.ConclusionID)
  else
    return false
  end
  self._UIAnimNewNodeWidgetIndices[widx] = nil
  self._UIAnimRevealedEndNodeIds[endNodeId] = true
  return true
end

function c_UMG_ClueBoardNew_Dynamic:RevealAllPendingUIAnimNewNodes()
  local newSet = self._UIAnimNewNodeWidgetIndices
  if not newSet or not next(newSet) then
    return 0
  end
  local lg = self.LayoutMgr
  if not lg or not lg.ClueBoardNodeNameToIndex then
    return 0
  end
  local idxToNodeId = {}
  for name, widx in pairs(lg.ClueBoardNodeNameToIndex) do
    local nodeId = tonumber(name:match("^Node_(%d+)$"))
    if nodeId then
      idxToNodeId[widx] = nodeId
    end
  end
  local clueMap, conMap = lt_CSM_CBN_BoardSnapshotApply.GetSnapMaps(self, self.CaseID)
  local revealed = 0
  for widx, _ in pairs(newSet) do
    local nodeId = idxToNodeId[widx]
    if nodeId then
      local clueData = clueMap and clueMap[nodeId]
      local conData = conMap and conMap[nodeId]
      if clueData and clueData.ClueID then
        self:ShowClueNode(clueData.ClueID, clueData.bOnBoard)
        newSet[widx] = nil
        revealed = revealed + 1
      elseif conData and conData.ConclusionID then
        self:ShowConclusionOrEndingNode(conData.ConclusionID)
        newSet[widx] = nil
        revealed = revealed + 1
      end
    end
  end
  return revealed
end

function c_UMG_ClueBoardNew_Dynamic:EnsureStageAdvanceLineWidgetsVisible()
  local layoutMgr = self.LayoutMgr
  for _, widx in ipairs(self._LogicalConnectionIndices or {}) do
    local wbp = layoutMgr and layoutMgr:GetLineWidget(widx)
    if wbp then
      self:_SetLineFinalState(wbp)
      self:_MarkLineWidgetEstablished(widx)
    end
  end
end

function c_UMG_ClueBoardNew_Dynamic:_MarkLineWidgetEstablished(WidgetIndex)
  self._EstablishedLineWidgetIndices = self._EstablishedLineWidgetIndices or {}
  self._EstablishedLineWidgetIndices[WidgetIndex] = true
end

function c_UMG_ClueBoardNew_Dynamic:_ResetLineToPreAnimState(WidgetBP)
  if not WidgetBP then
    return
  end
  if WidgetBP.StopAnimation then
    if WidgetBP.Anim_Line_In then
      WidgetBP:StopAnimation(WidgetBP.Anim_Line_In)
    end
    if WidgetBP.Common_In then
      WidgetBP:StopAnimation(WidgetBP.Common_In)
    end
  end
  if WidgetBP.SetRenderOpacity then
    WidgetBP:SetRenderOpacity(0)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_SetLineFinalState(WidgetBP)
  if not WidgetBP then
    return
  end
  if WidgetBP.SetRenderOpacity then
    WidgetBP:SetRenderOpacity(1)
  end
  if WidgetBP.SetVisibility then
    WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_PlayLineGrowIn(WidgetBP)
  if not WidgetBP then
    return
  end
  if WidgetBP.StopAnimation then
    if WidgetBP.Common_In then
      WidgetBP:StopAnimation(WidgetBP.Common_In)
    end
    if WidgetBP.Anim_Line_In then
      WidgetBP:StopAnimation(WidgetBP.Anim_Line_In)
    end
  end
  local img = WidgetBP.Image_Line
  if img and img.SetRenderScale then
    img:SetRenderScale(UE.FVector2D(0, 1))
  end
  if WidgetBP.SetRenderOpacity then
    WidgetBP:SetRenderOpacity(1)
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if WidgetBP.Anim_Line_In then
    WidgetBP:PlayAnimation(WidgetBP.Anim_Line_In)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_PlayLineCommonIn(WidgetBP)
  if not WidgetBP then
    return
  end
  if WidgetBP.StopAnimation and WidgetBP.Anim_Line_In then
    WidgetBP:StopAnimation(WidgetBP.Anim_Line_In)
  end
  local img = WidgetBP.Image_Line
  if img and img.SetRenderScale then
    img:SetRenderScale(UE.FVector2D(1, 1))
  end
  if WidgetBP.SetRenderOpacity then
    WidgetBP:SetRenderOpacity(1)
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if WidgetBP.Common_In then
    WidgetBP:PlayAnimation(WidgetBP.Common_In)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_OnPendingLineAnimShown(WidgetIndex, WidgetBP)
  if self._EstablishedLineWidgetIndices and self._EstablishedLineWidgetIndices[WidgetIndex] then
    self._UIAnimPendingLineAnimIndices[WidgetIndex] = nil
    self:_PlayLineGrowIn(WidgetBP)
    self:MaybeCompleteDeferredStageAdvanceFlush()
    return
  end
  if WidgetBP.StopAnimation then
    if WidgetBP.Common_In then
      WidgetBP:StopAnimation(WidgetBP.Common_In)
    end
    if WidgetBP.Anim_Line_In then
      WidgetBP:StopAnimation(WidgetBP.Anim_Line_In)
    end
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if WidgetBP.SetRenderOpacity then
    WidgetBP:SetRenderOpacity(1)
  end
  local img = WidgetBP.Image_Line
  if img and img.SetRenderScale then
    img:SetRenderScale(UE.FVector2D(0, 1))
  end
  if WidgetBP.Anim_Line_In then
    WidgetBP:PlayAnimation(WidgetBP.Anim_Line_In)
  end
  self._UIAnimPendingLineAnimIndices[WidgetIndex] = nil
  self:_MarkLineWidgetEstablished(WidgetIndex)
  self:MaybeCompleteDeferredStageAdvanceFlush()
end

function c_UMG_ClueBoardNew_Dynamic:OnLogicalLineWidgetShown(WidgetIndex, WidgetBP)
  if self._UIAnimPendingLineAnimIndices and self._UIAnimPendingLineAnimIndices[WidgetIndex] then
    self:_OnPendingLineAnimShown(WidgetIndex, WidgetBP)
    return
  end
  if not self._EstablishedLineWidgetIndices or not self._EstablishedLineWidgetIndices[WidgetIndex] then
    return
  end
  self:_PlayLineCommonIn(WidgetBP)
  self:MaybeCompleteDeferredStageAdvanceFlush()
end

function c_UMG_ClueBoardNew_Dynamic:OnLogicalLineWidgetHidden(WidgetIndex)
  if not self._EstablishedLineWidgetIndices or not self._EstablishedLineWidgetIndices[WidgetIndex] then
    return
  end
  if self._UIAnimPendingLineAnimIndices then
    self._UIAnimPendingLineAnimIndices[WidgetIndex] = nil
  end
end

function c_UMG_ClueBoardNew_Dynamic:ResetBoardItemCreator()
  self._CachedLineListForConnections = nil
  self:_ClearUIAnimState()
  if self._NonStageLineCommonInHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._NonStageLineCommonInHandle)
    self._NonStageLineCommonInHandle = nil
  end
  self._NonStagePendingLineCommonIn = nil
  if self._LogicalConnectionNodeState then
    self._LogicalConnectionNodeState:ClearLogicalConnections()
  end
  self:ClearMainBtnBind()
  self:CloseAllAddBtns()
  self:CloseAllDeduceBtns()
  self:ClearNodeBind()
  self:UnbindAllAddBtns()
  self:UnbindAllDeduceBtns()
  if self.BindID_StoryClick then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_StoryClick)
    self.BindID_StoryClick = nil
  end
  if self.BindID_MainStageBoardClickArea then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID_MainStageBoardClickArea)
    self.BindID_MainStageBoardClickArea = nil
  end
  self.LineNodeMap = {}
  if self.CaseMainStageWidget and self.CaseMainStageWidget.WidgetName then
    self.ViewModel:CloseWidget(self.CaseMainStageWidget.WidgetName)
    self.CaseMainStageWidget = nil
  end
  self._ClueBoardCommonBoard = nil
  if self.LayoutMgr then
    self.LayoutMgr:ClearAllLogicalItems()
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnHidden()
  if self.TickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
    self.TickHandle = nil
  end
  if self._FocusAddBtnFastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._FocusAddBtnFastTickHandle)
    self._FocusAddBtnFastTickHandle = nil
  end
  if self._FocusDeduceBtnFastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._FocusDeduceBtnFastTickHandle)
    self._FocusDeduceBtnFastTickHandle = nil
  end
  self._FocusDeduceBtnPendingID = nil
  self._FocusAddBtnPendingID = nil
  self._PrevAddBtnNodeMap = nil
  self._PendingFocusAddBtnAfterPutClueID = nil
  self._bOpenFocusAnimActive = nil
  self._bOpenFocusAnimFirstFrame = nil
  self._OpenFocusAnimDelayRemaining = nil
  self._OpenFocusTarget = nil
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if self.RedDotPerformBindID and RedDotUIModule then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotPerformBindID)
    self.RedDotPerformBindID = nil
  end
  self:ResetBoardItemCreator()
  if self.GamepadNavigation then
    self.GamepadNavigation:SafeDestroy()
    self._PendingNavRebuild = true
  end
  if self.BindID_BoardSnapshotUpdated then
    self.ParentSubModule.Delegate_BoardSnapshotUpdated:UnRegister(self.BindID_BoardSnapshotUpdated)
    self.BindID_BoardSnapshotUpdated = nil
  end
  self.CaseModule.Delegate_CluePutOnBoard:UnRegister(self.BindID_CluePutOnBoard)
  self.ParentSubModule.Delegate_AddBtnSelected:UnRegister(self.BindID_AddBtnSelected)
  self.ParentSubModule.AddBtnDisappearEvent:UnRegister(self.BindID_AddBtnDisappear)
  self.ParentSubModule.Delegate_UIAnimStateEnter:UnRegister(self.BindID_UIAnimStateEnter)
  self.ParentSubModule.Delegate_UIAnimStateExit:UnRegister(self.BindID_UIAnimStateExit)
  if self.BindID_CaseUpdateForSavePoint then
    self.CaseModule.Delegate_CaseUpdate:UnRegister(self.BindID_CaseUpdateForSavePoint)
    self.BindID_CaseUpdateForSavePoint = nil
  end
  if self.BindID_CaseUpdateForMainStage then
    self.CaseModule.Delegate_CaseUpdate:UnRegister(self.BindID_CaseUpdateForMainStage)
    self.BindID_CaseUpdateForMainStage = nil
  end
  if self.BindID_StageAdvanceForSavePoint then
    self.CaseModule.Delegate_StageAdvance:UnRegister(self.BindID_StageAdvanceForSavePoint)
    self.BindID_StageAdvanceForSavePoint = nil
  end
  if self.BindID_CaseBackForDynamic then
    self.CaseModule.Delegate_CaseBackSuccess:UnRegister(self.BindID_CaseBackForDynamic)
    self.BindID_CaseBackForDynamic = nil
  end
end

function c_UMG_ClueBoardNew_Dynamic:GetMainStageWidget()
  return self:GetWidget("MainStage")
end

function c_UMG_ClueBoardNew_Dynamic:FocusToWidget(_TargetWidget_BP)
end

function c_UMG_ClueBoardNew_Dynamic:GetClueBoardDragPanel()
  return self.WidgetBP and self.WidgetBP.ClueBoardDragPanel or nil
end

function c_UMG_ClueBoardNew_Dynamic:InitClueBoardDragPanel()
  if self._ClueBoardDragPanelMouseClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ClueBoardDragPanelMouseClickHandle)
    self._ClueBoardDragPanelMouseClickHandle = nil
  end
  if self._ClueBoardDragPanelScaleChangedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ClueBoardDragPanelScaleChangedHandle)
    self._ClueBoardDragPanelScaleChangedHandle = nil
  end
  local drag = self:GetClueBoardDragPanel()
  if not drag then
    _SP.Logger.LogWarn("[CBN_ClueBoardDynamic] InitClueBoardDragPanel - ClueBoardDragPanel nil")
    return
  end
  local caseID = self:GetCurrentCaseIDForBoard()
  local cfg = self:GetCaseUIConfigForBoard(caseID)
  if not cfg then
    _SP.Logger.LogWarn("[CBN_ClueBoardDynamic] InitClueBoardDragPanel - CaseUIConfig nil, CaseID=%d", caseID)
    return
  end
  ApplyCaseUITableToClueBoardDragPanel(drag, cfg)
  if drag.OnMouseClick then
    self._ClueBoardDragPanelMouseClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(drag.OnMouseClick, self, self.OnClueBoardDragPanelMouseClick)
  end
  self._ClueBoardDragPanelScaleChangedHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(drag.OnScaleChanged, self, self.OnClueBoardDragPanelScaleChanged)
end

function c_UMG_ClueBoardNew_Dynamic:SetBoardPlayerDragEnabled(bEnabled)
  local drag = self:GetClueBoardDragPanel()
  if not drag or not drag.SetAllowPlayerDrag then
    return
  end
  local bAllow = bEnabled and true or false
  if drag.GetAllowPlayerDrag and drag:GetAllowPlayerDrag() == bAllow then
    return
  end
  drag:SetAllowPlayerDrag(bAllow)
  drag:SetAllowMouseWheelZoom(bAllow)
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] SetBoardPlayerDragEnabled=%s", tostring(bAllow))
end

function c_UMG_ClueBoardNew_Dynamic:OnClueBoardDragPanelMouseClick(_)
  if self.bInUIAnimState then
    return
  end
  local shell = self:_GetClueBoardShellLua()
  if shell then
    shell:CloseSidebar()
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnClueBoardDragPanelScaleChanged(_, _currentScale, _scaleRatio)
  local shell = self:_GetClueBoardShellLua()
  if shell and shell.UpdateZoom then
    shell:UpdateZoom()
  end
end

function c_UMG_ClueBoardNew_Dynamic:RegisterCaseTitlePanMovement()
  if self._ClueBoardDragPanelPanStartedHandle then
    return
  end
  local drag = self:GetClueBoardDragPanel()
  if not drag or not drag.OnPanMovementStarted then
    return
  end
  self._ClueBoardDragPanelPanStartedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(drag.OnPanMovementStarted, self, self.OnClueBoardDragPanelPanStarted)
end

function c_UMG_ClueBoardNew_Dynamic:UnregisterCaseTitlePanMovement()
  if self._ClueBoardDragPanelPanStartedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ClueBoardDragPanelPanStartedHandle)
    self._ClueBoardDragPanelPanStartedHandle = nil
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnClueBoardDragPanelPanStarted()
  local shell = self:_GetClueBoardShellLua()
  if shell and shell.SetCaseTitleExpanded then
    shell:SetCaseTitleExpanded(false)
  end
  if shell then
    shell:CloseSidebar()
  end
end

function c_UMG_ClueBoardNew_Dynamic:GetClueBoardZoomAlpha01()
  local drag = self:GetClueBoardDragPanel()
  local cfg = self:GetCaseUIConfigForBoard(self:GetCurrentCaseIDForBoard())
  if not drag or not cfg then
    return nil
  end
  local smin, smax = cfg.ScaleMin, cfg.ScaleMax
  if smin >= smax then
    return 0
  end
  local s = drag:GetCurrentScale()
  return UE.UKismetMathLibrary.FClamp((s - smin) / (smax - smin), 0, 1)
end

function c_UMG_ClueBoardNew_Dynamic:ApplyClueBoardZoomDeltaAlpha(dAlpha)
  local drag = self:GetClueBoardDragPanel()
  local cfg = self:GetCaseUIConfigForBoard(self:GetCurrentCaseIDForBoard())
  if not (drag and cfg) or not dAlpha then
    return
  end
  local smin, smax = cfg.ScaleMin, cfg.ScaleMax
  if smin >= smax then
    return
  end
  local cur = self:GetClueBoardZoomAlpha01()
  if nil == cur then
    return
  end
  local newAlpha = UE.UKismetMathLibrary.FClamp(cur + dAlpha, 0, 1)
  local newScale = smin + (smax - smin) * newAlpha
  drag:SetTargetScale(newScale, true)
end

function c_UMG_ClueBoardNew_Dynamic:ApplyClueBoardWheelZoom(WheelValue)
  if not WheelValue or 0 == WheelValue then
    return
  end
  self:ApplyClueBoardZoomDeltaAlpha(WheelValue * ZOOM_SCALE_RATE)
end

function c_UMG_ClueBoardNew_Dynamic:ApplyClueBoardZoomToAlpha(alpha, bInstant)
  local drag = self:GetClueBoardDragPanel()
  local cfg = self:GetCaseUIConfigForBoard(self:GetCurrentCaseIDForBoard())
  if not drag or not cfg then
    return
  end
  local smin, smax = cfg.ScaleMin, cfg.ScaleMax
  local targetAlpha = UE.UKismetMathLibrary.FClamp(alpha, 0, 1)
  if self._LastZoomTargetAlpha == nil then
    self._LastZoomTargetAlpha = targetAlpha
  end
  local oldAlpha = self._LastZoomTargetAlpha
  if nil ~= oldAlpha and math.abs(targetAlpha - oldAlpha) > 0.001 then
    if targetAlpha > oldAlpha then
      _SP.AudioUtil.PlayAudioAt2DSync(14004)
    elseif targetAlpha < oldAlpha then
      _SP.AudioUtil.PlayAudioAt2DSync(14002)
    end
  end
  self._LastZoomTargetAlpha = targetAlpha
  local targetScale = smin + (smax - smin) * targetAlpha
  drag:SetTargetScale(targetScale, not not bInstant)
end

function c_UMG_ClueBoardNew_Dynamic:ApplyDragPanelTouchPanByLocalDelta(LocalMouseDelta)
  local drag = self:GetClueBoardDragPanel()
  if not drag or not LocalMouseDelta then
    return
  end
  local cur = drag:GetCurrentOffset()
  drag:SetTargetOffset(UE.FVector2D(cur.X - LocalMouseDelta.X, cur.Y - LocalMouseDelta.Y), false)
end

function c_UMG_ClueBoardNew_Dynamic:FocusDragPanelOnWidgetCenter(targetWidget, bInstant)
  local drag = self:GetClueBoardDragPanel()
  if not drag or not targetWidget then
    return
  end
  local geo = targetWidget:GetCachedGeometry()
  local sz = UE.USlateBlueprintLibrary.GetLocalSize(geo)
  local centerLocal = UE.FVector2D(sz.X * 0.5, sz.Y * 0.5)
  local abs = UE.USlateBlueprintLibrary.LocalToAbsolute(geo, centerLocal)
  local dragGeo = drag:GetCachedGeometry()
  local panelLocal = UE.USlateBlueprintLibrary.AbsoluteToLocal(dragGeo, abs)
  local contentPos = drag:PanelToContent(panelLocal)
  drag:FocusContentAt(contentPos, bInstant, 0.0)
end

function c_UMG_ClueBoardNew_Dynamic:FocusOnContentPosition(contentPosX, contentPosY, bInstant)
  local drag = self:GetClueBoardDragPanel()
  if not drag then
    return
  end
  _SP.Logger.LogFormat("[CBN_FOCUS] ContentPosition pos=(%.1f,%.1f), bInstant=%s", contentPosX, contentPosY, tostring(bInstant))
  drag:FocusContentAt(UE.FVector2D(contentPosX, contentPosY), bInstant, 0.0)
end

function c_UMG_ClueBoardNew_Dynamic:PlayAddBtnAnimOut(AddBtnID)
  local widget = self.AddBtnMap[AddBtnID]
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] PlayAddBtnAnimOut AddBtnID=%d AddBtnMap\229\145\189\228\184\173=%s Btn_Out=%s", AddBtnID, widget and "\230\156\137" or "\230\151\160", widget and widget.Btn_Out and "\230\156\137" or "\230\151\160")
  if widget and widget.Btn_Out then
    widget:PlayAnimation(widget.Btn_Out)
  end
end

function c_UMG_ClueBoardNew_Dynamic:ResolveAddBtnRegisteredId(AddBtnID)
  if not (AddBtnID and self.AddBtnMap) or self.AddBtnMap[AddBtnID] then
    return nil
  end
  local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = AddButtonTable and AddButtonTable[AddBtnID]
  local nodeId = row and tonumber(row.NodeID)
  if not nodeId or not (nodeId > 0) then
    return nil
  end
  for registeredID, _ in pairs(self.AddBtnMap) do
    local rRow = AddButtonTable[registeredID]
    if rRow and tonumber(rRow.NodeID) == nodeId then
      return registeredID
    end
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:NotifyDeduceBtnRegistered()
  local panel = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_Panel")
  if panel and panel.SetPendingDeduceTakeoverAddBtnID then
    panel:SetPendingDeduceTakeoverAddBtnID(nil)
  end
  if panel and panel.RefreshBtnLocateBadge then
    panel:RefreshBtnLocateBadge()
  end
  self:_RefocusAfterDeduceBtnRegistered(panel)
end

function c_UMG_ClueBoardNew_Dynamic:_RefocusAfterDeduceBtnRegistered(panel)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if not (panel and panel.FSM and panel.StateType) or panel.FSM.CurrentStateType ~= panel.StateType.UIOp then
    return
  end
  local target = self:GetPriorityTarget()
  if not target or target.type ~= "DeduceBtn" then
    return
  end
  local nav = self.GamepadNavigation
  local focusNodeID = nav and nav.GetCurrentFocusNodeID and nav:GetCurrentFocusNodeID() or nil
  if nil ~= focusNodeID and focusNodeID ~= target.nodeID then
    return
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] DeduceBtn \230\179\168\229\134\140\229\174\140\230\136\144 -> \231\132\166\231\130\185\228\187\141\229\156\168\229\133\177\231\148\168\230\167\189\228\189\141 NodeID=%s\239\188\140\232\161\165\232\129\154\231\132\166\230\137\139\230\159\132+\233\149\156\229\164\180\229\136\176\230\142\168\230\188\148\230\140\137\233\146\174 DeduceBtnID=%d", tostring(focusNodeID), target.deduceBtnID)
  self:SetGamepadFocusOnPriorityTarget()
end

function c_UMG_ClueBoardNew_Dynamic:PlayAddBtnAnimBackIn(AddBtnID)
  local widget = self.AddBtnMap[AddBtnID]
  _SP.Logger.LogFormat("[CBN_AddBtn_Diff] PlayAddBtnAnimBackIn AddBtnID=%d AddBtnMap\229\145\189\228\184\173=%s Btn_Back_In=%s", AddBtnID, widget and "\230\156\137" or "\230\151\160", widget and widget.Btn_Back_In and "\230\156\137" or "\230\151\160")
  if not widget then
    local registeredId = self:ResolveAddBtnRegisteredId(AddBtnID)
    if registeredId then
      widget = self.AddBtnMap[registeredId]
      _SP.Logger.LogFormat("[CBN_AddBtn_Diff] PlayAddBtnAnimBackIn \230\156\170\229\145\189\228\184\173AddBtnMap AddBtnID=%d -> \229\155\158\232\144\189\229\144\140Node\229\183\178\230\179\168\229\134\140 %d", AddBtnID, registeredId)
    else
      for _, wbp in pairs(self.AddBtnMap or {}) do
        if wbp and wbp.Btn_Back_In and wbp.GetVisibility then
          local vis = wbp:GetVisibility()
          if vis == UE.ESlateVisibility.Collapsed or vis == UE.ESlateVisibility.Hidden then
            widget = wbp
            break
          end
        end
      end
      if widget then
        _SP.Logger.LogFormat("[CBN_AddBtn_Diff] PlayAddBtnAnimBackIn \232\183\168Node\229\133\156\229\186\149\230\129\162\229\164\141 AddBtnID=%d -> \229\183\178\230\179\168\229\134\140\229\143\175\232\167\129AddBtn", AddBtnID)
      end
    end
  end
  if not widget or not widget.Btn_Back_In then
    _SP.Logger.LogFormat("[CBN_AddBtn_Anim] PlayAddBtnAnimBackIn \230\151\160Widget/\230\151\160Btn_Back_In \232\183\179\232\191\135 AddBtnID=%d(\229\164\154\229\136\134\230\148\175\229\144\140\230\167\189\230\156\170\230\179\168\229\134\140\230\131\133\229\134\181)", AddBtnID)
    return nil
  end
  if widget.IsAnimationPlaying and widget:IsAnimationPlaying(widget.Btn_Back_In) then
    _SP.Logger.LogFormat("[CBN_AddBtn_Anim] PlayAddBtnAnimBackIn \232\183\179\232\191\135\233\135\141\229\164\141\230\146\173\230\148\190 AddBtnID=%d Widget=%s (Btn_Back_In \230\173\163\229\156\168\230\146\173)", AddBtnID, tostring(widget.GetName and widget:GetName() or "?"))
    return widget
  end
  local visBefore = widget.GetVisibility and tostring(widget:GetVisibility()) or "?"
  local vis = widget:GetVisibility()
  if vis and vis ~= UE.ESlateVisibility.SelfHitTestInvisible and vis ~= UE.ESlateVisibility.Visible then
    widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  _SP.Logger.LogFormat("[CBN_AddBtn_Anim] PlayAddBtnAnimBackIn \230\146\173\230\148\190 AddBtnID=%d Widget=%s \229\143\175\232\167\129\230\128\167=%s->%s", AddBtnID, tostring(widget.GetName and widget:GetName() or "?"), visBefore, "SelfHitTestInvisible")
  widget:PlayAnimation(widget.Btn_Back_In)
  return widget
end

function c_UMG_ClueBoardNew_Dynamic:PlayAddBtnNormalOut(AddBtnID)
  local widget = self.AddBtnMap[AddBtnID]
  if widget and widget.Normal_Btn_Out then
    widget:PlayAnimation(widget.Normal_Btn_Out)
  end
end

function c_UMG_ClueBoardNew_Dynamic:PlayAddBtnNormalOutReverse(AddBtnID)
  local widget = self.AddBtnMap[AddBtnID]
  if widget and widget.Normal_Btn_Out then
    widget:PlayAnimationReverse(widget.Normal_Btn_Out)
  end
end

function c_UMG_ClueBoardNew_Dynamic:CloseAddBtn(AddBtnID)
  self._BoardHandlers.AddBtn:CloseAddBtn(AddBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:IsAddBtnSlotOvertaken(addBtnId)
  local layoutNodeId = self:_ResolveAddBtnNodeId(addBtnId)
  local layoutMgr = self.LayoutMgr
  local widgetIndex = layoutNodeId and layoutMgr and layoutMgr.ClueBoardNodeNameToIndex and layoutMgr.ClueBoardNodeNameToIndex["Node_" .. tostring(layoutNodeId)] or nil
  local nodeState = widgetIndex and layoutMgr.ClueBoardWidgetCache and layoutMgr.ClueBoardWidgetCache[widgetIndex] or nil
  if not nodeState or not nodeState.WidgetType then
    return false
  end
  return nodeState.WidgetType ~= _SP.DataManager.DataEnumTypeConfig.BoardNodeType.AddButton
end

function c_UMG_ClueBoardNew_Dynamic:IsAddBtnPendingDeduceTakeover(addBtnId)
  if not addBtnId then
    return false
  end
  local panel = self:_GetClueBoardShellLua()
  local pendingId = panel and panel.GetPendingDeduceTakeoverAddBtnID and panel:GetPendingDeduceTakeoverAddBtnID() or nil
  if not pendingId then
    return false
  end
  return self:IsAddBtnOnSameNode(addBtnId, pendingId)
end

function c_UMG_ClueBoardNew_Dynamic:IsAddBtnFocusable(addBtnId)
  if not addBtnId then
    return false
  end
  if self:IsAddBtnSlotOvertaken(addBtnId) then
    return false
  end
  if self:IsAddBtnPendingDeduceTakeover(addBtnId) then
    return false
  end
  local widget = self.AddBtnMap and self.AddBtnMap[addBtnId]
  if not widget then
    return true
  end
  local vis = widget.GetVisibility and widget:GetVisibility() or nil
  if vis == UE.ESlateVisibility.Collapsed or vis == UE.ESlateVisibility.Hidden then
    return false
  end
  return true
end

function c_UMG_ClueBoardNew_Dynamic:_GetPriorityDeduceBtnId()
  local deduceMap = self.DeduceBtnMap
  if not deduceMap then
    return nil
  end
  local drag = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("ClueDrag")
  local preferred = drag and drag.GetAddBtnIdForFocusBoard and drag:GetAddBtnIdForFocusBoard() or nil
  if preferred and deduceMap[preferred] then
    return preferred
  end
  local picked
  for id, wbp in pairs(deduceMap) do
    if wbp and (not picked or id < picked) then
      picked = id
    end
  end
  if picked then
    return picked
  end
  local panel = self:_GetClueBoardShellLua()
  local pendingId = panel and panel.GetPendingDeduceTakeoverAddBtnID and panel:GetPendingDeduceTakeoverAddBtnID() or nil
  if pendingId then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] \230\142\168\230\188\148\230\140\137\233\146\174\230\156\170\230\179\168\229\134\140\239\188\140\230\140\137\229\190\133\230\142\165\231\174\161\230\148\190\230\187\161\230\167\189\228\189\141\232\167\163\230\158\144\228\188\152\229\133\136\231\186\167 DeduceBtnID=%d", pendingId)
  end
  return pendingId
end

function c_UMG_ClueBoardNew_Dynamic:GetPriorityTarget(bIgnoreSelection)
  local caseData = self.CaseSys and self.CaseID and self.CaseSys:GetCaseData(self.CaseID)
  if caseData then
    local conList = caseData:GetConclusionListByStage()
    local conclusionCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable) or {}
    local maxEndingNodeID
    for _, cid in ipairs(conList) do
      local row = conclusionCfgMap[cid]
      local fin = row and row.IsFinalConclusion
      if true == fin or 1 == fin then
        local nid = self:_GetNodeByConclusionID(cid)
        if nid and (not maxEndingNodeID or maxEndingNodeID < nid) then
          maxEndingNodeID = nid
        end
      end
    end
    if maxEndingNodeID then
      return {type = "EndingNode", nodeID = maxEndingNodeID}
    end
  end
  local drag = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("ClueDrag")
  local addBtnId
  if bIgnoreSelection then
    local list = drag and drag.GetCurrentAddBtnList and drag:GetCurrentAddBtnList() or nil
    for _, aid in ipairs(list or {}) do
      if not addBtnId or aid < addBtnId then
        addBtnId = aid
      end
    end
  else
    addBtnId = drag and drag.GetAddBtnIdForFocusBoard and drag:GetAddBtnIdForFocusBoard() or nil
  end
  if addBtnId and self:IsAddBtnFocusable(addBtnId) then
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] \233\149\156\229\164\180\232\129\154\231\132\166 AddBtnID=%d (\230\149\176\230\141\174\233\169\177\229\138\168, \230\157\165\232\135\170GetAddBtnIdForFocusBoard)", addBtnId)
    return {type = "AddBtn", addBtnID = addBtnId}
  end
  if addBtnId then
    local list = drag and drag.GetCurrentAddBtnList and drag:GetCurrentAddBtnList() or nil
    for _, aid in ipairs(list or {}) do
      if aid ~= addBtnId and self:IsAddBtnFocusable(aid) then
        _SP.Logger.LogFormat("[CBN_AddBtn_Diff] GetPriorityTarget \233\128\137\228\184\173AddBtn=%d \228\184\141\229\143\175\232\129\154\231\132\166 -> \229\144\140\233\152\182\230\174\181\229\143\175\232\129\154\231\132\166 AddBtnID=%d", addBtnId, aid)
        return {type = "AddBtn", addBtnID = aid}
      end
    end
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] GetPriorityTarget \232\183\179\232\191\135\228\184\141\229\143\175\232\129\154\231\132\166 AddBtnID=%d(\230\167\189\228\189\141\229\183\178\230\148\182\230\157\159/\230\142\167\228\187\182\233\154\144\232\151\143) -> \231\187\167\231\187\173\230\140\137\230\142\168\230\188\148\230\140\137\233\146\174\231\173\137\228\189\142\228\188\152\229\133\136\231\186\167\232\167\163\230\158\144", addBtnId)
  end
  local deduceBtnId = self:_GetPriorityDeduceBtnId()
  if deduceBtnId then
    local deduceLayoutNode = self:_ResolveAddBtnNodeId(deduceBtnId)
    _SP.Logger.LogFormat("[CBN_Deduce] \233\149\156\229\164\180\232\129\154\231\132\166 DeduceBtnID=%d layoutNode=%s (\230\149\176\230\141\174\233\169\177\229\138\168)", deduceBtnId, tostring(deduceLayoutNode))
    return {
      type = "DeduceBtn",
      deduceBtnID = deduceBtnId,
      nodeID = deduceLayoutNode
    }
  end
  local conList = caseData and caseData:GetConclusionListByStage()
  if conList and #conList > 0 then
    local maxNodeID
    for _, cid in ipairs(conList) do
      local nid = self:_GetNodeByConclusionID(cid)
      if nid and (not maxNodeID or maxNodeID < nid) then
        maxNodeID = nid
      end
    end
    if maxNodeID then
      return {
        type = "ConclusionNode",
        nodeID = maxNodeID
      }
    end
  end
  return {type = "MainStage"}
end

function c_UMG_ClueBoardNew_Dynamic:FocusBoardOnPriorityTarget(bInstant)
  self:FocusBoardOnTarget(self:GetPriorityTarget(), bInstant)
end

function c_UMG_ClueBoardNew_Dynamic:SetOpenFocusTarget(target)
  self._OpenFocusTarget = target
end

function c_UMG_ClueBoardNew_Dynamic:FocusBoardOnTarget(target, bInstant)
  if not target then
    return
  end
  if target.type == "EndingNode" then
    local nodeState = self:GetWidgetObj("Node_" .. target.nodeID)
    if nodeState then
      local fx = nodeState.PositionX + nodeState:Width() * 0.5
      local fy = nodeState.PositionY
      _SP.Logger.LogFormat("[CBN_FOCUS] \231\177\187\229\158\139=EndingNode, NodeID=%d, pos=(%.1f,%.1f), bInstant=%s", target.nodeID, fx, fy, tostring(bInstant))
      self:FocusOnContentPosition(fx, fy, bInstant)
    end
  elseif target.type == "AddBtn" then
    _SP.Logger.LogFormat("[CBN_FOCUS] \231\177\187\229\158\139=AddBtn, AddBtnID=%d, bInstant=%s", target.addBtnID, tostring(bInstant))
    self:_SetSelectedAddBtn(target.addBtnID)
    self:FocusOnAddBtn(target.addBtnID, bInstant)
  elseif target.type == "DeduceBtn" then
    _SP.Logger.LogFormat("[CBN_FOCUS] \231\177\187\229\158\139=DeduceBtn, DeduceBtnID=%d, bInstant=%s", target.deduceBtnID, tostring(bInstant))
    local bFocusedByLayout = self:IsAddBtnSlotOvertaken(target.deduceBtnID) == false and self:FocusOnDeduceBtnByLayout(target.deduceBtnID, bInstant)
    if not bFocusedByLayout then
      self:FocusOnDeduceBtn(target.deduceBtnID, bInstant)
    end
  elseif target.type == "ConclusionNode" then
    local nodeState = self:GetWidgetObj("Node_" .. target.nodeID)
    if nodeState then
      local fx = nodeState.PositionX + nodeState:Width() * 0.5
      local fy = nodeState.PositionY
      _SP.Logger.LogFormat("[CBN_FOCUS] \231\177\187\229\158\139=ConclusionNode, NodeID=%d, pos=(%.1f,%.1f), bInstant=%s", target.nodeID, fx, fy, tostring(bInstant))
      self:FocusOnContentPosition(fx, fy, bInstant)
    end
  elseif target.type == "MainStage" then
    local mainState = self:GetWidgetObj("MainStage")
    if mainState then
      local fx = mainState.PositionX + mainState:Width() * 0.5
      local fy = mainState.PositionY
      _SP.Logger.LogFormat("[CBN_FOCUS] \231\177\187\229\158\139=MainStage, pos=(%.1f,%.1f), bInstant=%s", fx, fy, tostring(bInstant))
      self:FocusOnContentPosition(fx, fy, bInstant)
    end
  end
end

function c_UMG_ClueBoardNew_Dynamic:_ResolveAddBtnNodeId(addBtnId)
  if not addBtnId then
    return nil
  end
  local addBtnTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
  local row = addBtnTable and addBtnTable[addBtnId]
  local nodeId = row and tonumber(row.NodeID)
  if nodeId and nodeId > 0 then
    return nodeId
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:IsAddBtnOnSameNode(addBtnId, otherAddBtnId)
  local nodeId = self:_ResolveAddBtnNodeId(addBtnId)
  if not nodeId then
    return false
  end
  return nodeId == self:_ResolveAddBtnNodeId(otherAddBtnId)
end

function c_UMG_ClueBoardNew_Dynamic:FocusOnDefaultAddBtn()
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() or not self.GamepadNavigation then
    return
  end
  local drag = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("ClueDrag")
  local addBtnId = drag and drag:GetAddBtnIdForFocusBoard()
  if addBtnId and self.GamepadNavigation:HasGraphNodes() then
    local nodeId = self:_ResolveAddBtnNodeId(addBtnId)
    if nodeId then
      _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] FocusOnDefaultAddBtn -> AddBtnID=%d NodeID=%d", addBtnId, nodeId)
      self.GamepadNavigation:SetFocusToNode(nodeId)
      return
    end
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] FocusOnDefaultAddBtn -> AddBtnID=%d \230\151\160\230\179\149\232\189\172\230\141\162\228\184\186 NodeID\239\188\140\233\153\141\231\186\167", addBtnId)
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] FocusOnDefaultAddBtn -> \230\151\160 AddBtn\239\188\140\233\153\141\231\186\167\229\136\176 FocusFirstNavigable")
  self.GamepadNavigation:FocusFirstNavigable()
end

function c_UMG_ClueBoardNew_Dynamic:SetGamepadFocusOnPriorityTarget(bIgnoreSelection)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() or not self.GamepadNavigation then
    return
  end
  local target = self:GetPriorityTarget(bIgnoreSelection)
  if not target then
    _SP.Logger.LogError("[CBN_FOCUS] \231\177\187\229\158\139=PriorityTarget not found")
    return
  end
  _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] SetGamepadFocusOnPriorityTarget -> type=%s nodeID=%s addBtnID=%s deduceBtnID=%s", target.type, tostring(target.nodeID), tostring(target.addBtnID), tostring(target.deduceBtnID))
  if target.type == "EndingNode" then
    self.GamepadNavigation:SetFocusToNode(target.nodeID)
  elseif target.type == "AddBtn" then
    local nodeId = self:_ResolveAddBtnNodeId(target.addBtnID)
    if nodeId then
      self.GamepadNavigation:SetFocusToNode(nodeId)
    end
  elseif target.type == "DeduceBtn" then
    local nodeId = target.nodeID or self:_ResolveAddBtnNodeId(target.deduceBtnID)
    if nodeId then
      local bFocusedByLayout = self:IsAddBtnSlotOvertaken(target.deduceBtnID) == false and self:FocusOnDeduceBtnByLayout(target.deduceBtnID, false)
      self.GamepadNavigation:SetFocusToNode(nodeId, bFocusedByLayout)
    end
  elseif target.type == "ConclusionNode" then
    self.GamepadNavigation:SetFocusToNode(target.nodeID)
  elseif target.type == "MainStage" then
    self.GamepadNavigation:SetFocusToNode(0)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_FocusMainStageInstant()
  local mainState = self:GetWidgetObj("MainStage")
  if mainState then
    local fx = mainState.PositionX + mainState:Width() * 0.5
    local fy = mainState.PositionY
    _SP.Logger.LogFormat("[CBN_FOCUS] \231\177\187\229\158\139=MainStage(Instant), pos=(%.1f,%.1f), bInstant=true", fx, fy)
    self:FocusOnContentPosition(fx, fy, true)
  end
end

function c_UMG_ClueBoardNew_Dynamic:ApplyDragPanelPanMoveRatio(deltaRatio)
  local drag = self:GetClueBoardDragPanel()
  local cfg = self:GetCaseUIConfigForBoard(self:GetCurrentCaseIDForBoard())
  if not (drag and cfg) or not deltaRatio then
    return
  end
  local moveDelta = UE.FVector2D(-deltaRatio.X * cfg.BoardSize.x, -deltaRatio.Y * cfg.BoardSize.y)
  local cur = drag:GetCurrentOffset()
  drag:SetTargetOffset(UE.FVector2D(cur.X + moveDelta.X, cur.Y + moveDelta.Y), false)
end

function c_UMG_ClueBoardNew_Dynamic:InitCaseUI()
  self.CaseID = self:GetCurrentCaseIDForBoard()
  if self.CaseID and self.CaseID > 0 and self.CaseModule then
    local caseObj = self.CaseModule:GetCaseData(self.CaseID)
    if caseObj then
      caseObj:LogClueBoardStageDebug("InitClueBoard")
    end
  end
  if self.LayoutMgr then
    local ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap = lt_CSM_CBN_BoardSnapshotApply.GetSnapMaps(self, self.CaseID)
    LineList = LineList or {}
    self.LayoutMgr:InitCaseLayout(self.CaseID, {
      ClueDataMap = ClueDataMap,
      ConclusionDataMap = ConclusionDataMap,
      LineList = LineList,
      AddBtnNodeMap = AddBtnNodeMap
    })
    lt_CSM_CBN_BoardSnapshotApply.ApplySnapFull(self, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, true, false)
  end
end

function c_UMG_ClueBoardNew_Dynamic:GetNodeObj(NodeType, NodeName)
  local Result
  for _, NodeObj in pairs(self.LayoutMgr.ClueBoardWidgetCache) do
    if NodeObj.WidgetType == NodeType and NodeObj.NodeName == NodeName then
      Result = NodeObj
      break
    end
  end
  return Result
end

function c_UMG_ClueBoardNew_Dynamic:OnBoardSnapshotUpdated(CaseID, PutClueID, reason)
  lt_CSM_CBN_BoardSnapshotApply.OnBoardSnapshotUpdated(self, CaseID, PutClueID, reason)
  if self.GamepadNavigation then
    self.GamepadNavigation:RebuildNavigationGraph()
    if self:IsInDragClue() and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      local clueBase = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardNew_ClueBase")
      if (PutClueID or not self.GamepadNavigation:HasGraphNodes()) and clueBase and clueBase.FocusHandClueList then
        _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] OnBoardSnapshotUpdated \230\139\150\230\139\189\230\128\129\230\148\190\231\189\174/\229\155\190\231\169\186 -> \231\132\166\231\130\185\229\155\158\230\137\139\231\137\140\229\136\151\232\161\168 ClueID=%s", tostring(PutClueID))
        clueBase:FocusHandClueList()
      end
    end
  end
end

function c_UMG_ClueBoardNew_Dynamic:InitMainStageWidget()
  self._BoardHandlers.MainStage:InitMainStageWidget()
end

function c_UMG_ClueBoardNew_Dynamic:RefreshPlayButton()
  if not self.WidgetBP or not self._ClueBoardCommonBoard then
    return
  end
  self:_ApplyClueBoardPlayTagFromPanel(self._ClueBoardCommonBoard, self.CaseID)
end

function c_UMG_ClueBoardNew_Dynamic:OnCluePutOnBoard(CaseID, ClueID)
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] OnCluePutOnBoard - CaseID: %d, ClueID: %d", CaseID, ClueID)
  if CaseID ~= self.CaseID then
    return
  end
  if self._AutoPutScheduler then
    self._AutoPutScheduler:OnAutoPutCluePutSuccess(CaseID, ClueID)
  end
  self:RefreshPlayButton()
end

function c_UMG_ClueBoardNew_Dynamic:ShowAllSavePointNodes()
  self._BoardHandlers.SavePoint:ShowAllSavePointNodes()
end

function c_UMG_ClueBoardNew_Dynamic:GetWidgetPreDot(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if WidgetObj then
    return WidgetObj:GetPreDot()
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:GetWidgetPostDot(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if WidgetObj then
    return WidgetObj:GetPostDot()
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:GetWidgetObj(WidgetName)
  if self.LayoutMgr then
    return self.LayoutMgr:GetWidgetObj(WidgetName)
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:GetNodeGrid(nodeId)
  local name = 0 == nodeId and "MainStage" or "Node_" .. nodeId
  local st = self:GetWidgetObj(name)
  if not st then
    return nil, nil
  end
  return st.Row, st.Column
end

function c_UMG_ClueBoardNew_Dynamic:GetWidget(WidgetName)
  local WidgetObj = self:GetWidgetObj(WidgetName)
  if WidgetObj then
    if WidgetObj.WidgetBP then
      return WidgetObj.WidgetBP
    end
    if self.LayoutMgr and self.LayoutMgr._FlushPendingItemShown then
      local widgetIndex = self.LayoutMgr.ClueBoardNodeNameToIndex and self.LayoutMgr.ClueBoardNodeNameToIndex[WidgetName]
      if widgetIndex then
        self.LayoutMgr:_FlushPendingItemShown(widgetIndex)
      end
    end
    return WidgetObj.WidgetBP
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:FindClueWidgetInBoard(ClueID)
  if not ClueID then
    return nil
  end
  local nodeId = self:_GetNodeByClueID(ClueID)
  if not nodeId then
    return nil
  end
  local widget = self:GetWidget("Node_" .. tostring(nodeId))
  if widget and widget.Btn_ClickArea then
    return widget.Btn_ClickArea
  end
  return widget
end

function c_UMG_ClueBoardNew_Dynamic:FindFirstEmptyClueWidgetInBoard()
  local _, _, _, addBtnNodeMap = lt_CSM_CBN_BoardSnapshotApply.GetSnapMaps(self, self.CaseID)
  local addBtnIds = {}
  for addBtnId, enabled in pairs(addBtnNodeMap or {}) do
    if enabled then
      addBtnIds[#addBtnIds + 1] = addBtnId
    end
  end
  if 0 == #addBtnIds then
    for addBtnId, _ in pairs(self.AddBtnMap or {}) do
      addBtnIds[#addBtnIds + 1] = addBtnId
    end
  end
  table.sort(addBtnIds)
  for _, addBtnId in ipairs(addBtnIds) do
    local widget = self.AddBtnMap and self.AddBtnMap[addBtnId]
    if widget then
      if widget.Btn_ClickArea then
        return widget.Btn_ClickArea
      end
      return widget
    end
  end
  return nil
end

function c_UMG_ClueBoardNew_Dynamic:ClueOnClick(DelegateID, ClueID)
  if self.bInUIAnimState then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] ClueOnClick - ClueID: %d", ClueID)
  self.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(ClueID, self.ParentSubModule.SubModuleConfig.DetailsType.Clue)
end

function c_UMG_ClueBoardNew_Dynamic:ClueOnHovered_Gamepad(DelegateID, ClueID)
  local WidgetBP = self:GetWidget("Node_" .. ClueID)
  if not WidgetBP then
    return
  end
  local Shell = self:_GetClueBoardShellLua()
  if Shell then
    Shell:CloseSidebar()
  end
  self:FocusDragPanelOnWidgetCenter(WidgetBP.Btn_ClickArea, true)
end

function c_UMG_ClueBoardNew_Dynamic:ConclusionOnClick(DelegateID, ConclusionID)
  if self.bInUIAnimState then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] ConclusionOnClick - ConclusionID: %d", ConclusionID)
  self.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(ConclusionID, self.ParentSubModule.SubModuleConfig.DetailsType.Conclusion)
end

function c_UMG_ClueBoardNew_Dynamic:StoryOnClick(DelegateID)
  self._BoardHandlers.MainStage:StoryOnClick(DelegateID)
end

function c_UMG_ClueBoardNew_Dynamic:StoryOnHover_Gamepad()
  self._BoardHandlers.MainStage:StoryOnHover_Gamepad()
end

function c_UMG_ClueBoardNew_Dynamic:ClearMainBtnBind()
  self._BoardHandlers.MainStage:ClearMainBtnBind()
end

function c_UMG_ClueBoardNew_Dynamic:OnLoadBoardImage(Texture, WidgetBP, ImageName)
  if not Texture then
    return
  end
  local Image = WidgetBP[ImageName]
  Image:SetBrushFromTexture(Texture, false)
end

function c_UMG_ClueBoardNew_Dynamic:ClearNodeBind()
  if self.LayoutMgr and self.LayoutMgr.ClueBoardWidgetCache then
    for _, node in pairs(self.LayoutMgr.ClueBoardWidgetCache) do
      if node.UnbindBoardNodePresentationBinds then
        node:UnbindBoardNodePresentationBinds()
      end
    end
  end
  self.NodeBtnBindIDMap = self.NodeBtnBindIDMap or {}
  for _, BindID in pairs(self.NodeBtnBindIDMap) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.NodeBtnBindIDMap = {}
  for NodeID, BindInfo in pairs(self.GamepadNodeBtnBindIDMap or {}) do
    if BindInfo.OnClicked then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindInfo.OnClicked)
    end
    if BindInfo.OnHovered then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindInfo.OnHovered)
    end
  end
  self.GamepadNodeBtnBindIDMap = {}
end

function c_UMG_ClueBoardNew_Dynamic:SetTouchable(bIsTouchable)
  self.WidgetBP.Board:SetVisibility(bIsTouchable and UE.ESlateVisibility.Visible or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ClueBoardNew_Dynamic:ShowClueNode(ClueID, bOnBoard)
  self._BoardHandlers.Clue:ShowClueNode(ClueID, bOnBoard)
end

function c_UMG_ClueBoardNew_Dynamic:ShowConclusionNode(ConclusionID)
  self._BoardHandlers.Conclusion:ShowConclusionNode(ConclusionID)
end

function c_UMG_ClueBoardNew_Dynamic:ShowConclusionOrEndingNode(ConclusionID)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable, ConclusionID)
  local fin = row and row.IsFinalConclusion
  local isFinal = true == fin or 1 == fin
  if isFinal then
    self._BoardHandlers.Ending:ShowEndingNode(ConclusionID)
  else
    self._BoardHandlers.Conclusion:ShowConclusionNode(ConclusionID)
  end
end

function c_UMG_ClueBoardNew_Dynamic:ShowNode(NodeID)
  local WidgetBP = self:GetWidget("Node_" .. NodeID)
  if not WidgetBP then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ShowNode - Config Failed, NodeID: %d", NodeID)
    return
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local clickArea = WidgetBP.Btn_ClickArea
  if not clickArea or not clickArea.OnClicked then
    _SP.Logger.LogWarn("[CBN_ClueBoardDynamic] ShowNode - \230\151\160 Btn_ClickArea NodeID=%s", tostring(NodeID))
    return
  end
  local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(clickArea.OnClicked, self, self.ClueFocusTest, NodeID)
end

function c_UMG_ClueBoardNew_Dynamic:ClueFocusTest(_, NodeID)
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] ClueFocusTest - NodeID: %d", NodeID)
  local WidgetBP = self:GetWidget("Node_" .. NodeID)
  if not WidgetBP then
    _SP.Logger.LogError("[CBN_ClueBoardDynamic] ClueFocusTest - \230\156\170\230\137\190\229\136\176WidgetBP,NodeID: %d", NodeID)
    return
  end
  self:FocusToWidget(WidgetBP)
end

function c_UMG_ClueBoardNew_Dynamic:InitAddBtns(AddBtnNodeMap, bCloseNoAnim)
  self._BoardHandlers.AddBtn:InitAddBtns(AddBtnNodeMap, bCloseNoAnim)
end

function c_UMG_ClueBoardNew_Dynamic:OnGamepadAddBtnHovered(DelegateID, AddBtnID)
  self._BoardHandlers.AddBtn:OnGamepadAddBtnHovered(DelegateID, AddBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:OnAddBtnSelected(AddBtnID)
  self._BoardHandlers.AddBtn:OnAddBtnSelected(AddBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:OnAddBtnDisappear(AddBtnID)
  self._BoardHandlers.AddBtn:OnAddBtnDisappear(AddBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:FocusOnAddBtn(AddBtnID, bInstant)
  self._BoardHandlers.AddBtn:FocusOnAddBtn(AddBtnID, bInstant)
end

function c_UMG_ClueBoardNew_Dynamic:_TryFocusItemCreatorOnAddBtn(AddBtnID, bIsRetry)
  self._BoardHandlers.AddBtn:_TryFocusItemCreatorOnAddBtn(AddBtnID, bIsRetry)
end

function c_UMG_ClueBoardNew_Dynamic:_OnFocusAddBtnDeferredTick()
  self._BoardHandlers.AddBtn:_OnFocusAddBtnDeferredTick()
end

function c_UMG_ClueBoardNew_Dynamic:InitSingleAddBtn(AddBtnID)
  self._BoardHandlers.AddBtn:InitSingleAddBtn(AddBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:CloseAddBtnNoAnim(AddBtnID)
  self._BoardHandlers.AddBtn:CloseAddBtnNoAnim(AddBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:CloseAddBtn(AddBtnID)
  self._BoardHandlers.AddBtn:CloseAddBtn(AddBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:UnbindSingleAddBtn(AddBtnID)
  self._BoardHandlers.AddBtn:UnbindSingleAddBtn(AddBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:RemoveAddButtonFromItemCreator(AddBtnID)
  if not self.LayoutMgr or not self.LayoutMgr.RemoveAddButtonLogicalItemByAddBtnId then
    return false
  end
  self:UnbindSingleAddBtn(AddBtnID)
  return self.LayoutMgr:RemoveAddButtonLogicalItemByAddBtnId(AddBtnID, self) == true
end

function c_UMG_ClueBoardNew_Dynamic:UnbindAllAddBtns()
  self._BoardHandlers.AddBtn:UnbindAllAddBtns()
end

function c_UMG_ClueBoardNew_Dynamic:UnbindAllDeduceBtns()
  self._BoardHandlers.DeduceBtn:UnbindAllDeduceBtns()
end

function c_UMG_ClueBoardNew_Dynamic:CloseAllAddBtns()
  self._BoardHandlers.AddBtn:CloseAllAddBtns()
end

function c_UMG_ClueBoardNew_Dynamic:InitDeduceBtns(DeduceBtnNodeMap, bCloseNoAnim)
  self._BoardHandlers.DeduceBtn:InitDeduceBtns(DeduceBtnNodeMap, bCloseNoAnim)
  if self.GamepadNavigation then
    self.GamepadNavigation:RebuildNavigationGraph()
  end
end

function c_UMG_ClueBoardNew_Dynamic:InitSingleDeduceBtn(DeduceBtnID)
  self._BoardHandlers.DeduceBtn:InitSingleDeduceBtn(DeduceBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:CloseDeduceBtn(DeduceBtnID)
  self._BoardHandlers.DeduceBtn:CloseDeduceBtn(DeduceBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:CloseDeduceBtnNoAnim(DeduceBtnID)
  self._BoardHandlers.DeduceBtn:CloseDeduceBtnNoAnim(DeduceBtnID)
end

function c_UMG_ClueBoardNew_Dynamic:FocusOnDeduceBtn(DeduceBtnID, bInstant)
  self._BoardHandlers.DeduceBtn:FocusOnDeduceBtn(DeduceBtnID, bInstant)
end

function c_UMG_ClueBoardNew_Dynamic:FocusOnDeduceBtnByLayout(DeduceBtnID, bInstant)
  return self._BoardHandlers.DeduceBtn:FocusOnDeduceBtnByLayout(DeduceBtnID, bInstant) == true
end

function c_UMG_ClueBoardNew_Dynamic:FocusOnClueColumn(AddBtnID, bInstant)
  if not AddBtnID then
    return
  end
  self._BoardHandlers.DeduceBtn:FocusOnClueColumn(AddBtnID, bInstant)
end

function c_UMG_ClueBoardNew_Dynamic:CloseAllDeduceBtns()
  self._BoardHandlers.DeduceBtn:CloseAllDeduceBtns()
end

function c_UMG_ClueBoardNew_Dynamic:OnDeduceBtnClicked(DeduceBtnID)
  local panel = self:_GetClueBoardShellLua()
  if panel and panel.OnDeduceBtnClicked then
    panel:OnDeduceBtnClicked(DeduceBtnID)
  else
    _SP.Logger.LogWarn("[CBN_ClueBoardDynamic] OnDeduceBtnClicked - \233\157\162\230\157\191\230\156\170\230\143\144\228\190\155\229\164\132\231\144\134, DeduceBtnID=%d", DeduceBtnID or -1)
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnLoadCaseMainStageWidget(MainStageWidgetBP, CaseID)
  self._BoardHandlers.MainStage:OnLoadCaseMainStageWidget(MainStageWidgetBP, CaseID)
end

function c_UMG_ClueBoardNew_Dynamic:LoadCaseMainStageWidget(CaseID)
  self._BoardHandlers.MainStage:LoadCaseMainStageWidget(CaseID)
end

function c_UMG_ClueBoardNew_Dynamic:OnCaseMainStageWidgetCreatedFromUILoadHandle(_, WidgetList, CaseID, MainStageWidgetBP)
  self._BoardHandlers.MainStage:OnCaseMainStageWidgetCreatedFromUILoadHandle(_, WidgetList, CaseID, MainStageWidgetBP)
end

function c_UMG_ClueBoardNew_Dynamic:OnCaseMainStageWidgetCreated(WidgetList, CaseID, MainStageWidgetBP)
  self._BoardHandlers.MainStage:OnCaseMainStageWidgetCreated(WidgetList, CaseID, MainStageWidgetBP)
end

function c_UMG_ClueBoardNew_Dynamic:MountMainStageWidget(MainStageController, MainStageWidgetBP)
  self._BoardHandlers.MainStage:MountMainStageWidget(MainStageController, MainStageWidgetBP)
end

function c_UMG_ClueBoardNew_Dynamic:ApplyClueBoardMainStageShellChrome(mainStageShellBp, caseID)
  if not (mainStageShellBp and caseID) or 0 == caseID then
    return
  end
  local commonBoard = mainStageShellBp.UMG_Common_Board
  if not commonBoard then
    return
  end
  local caseBoardMain = self.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  caseBoardMain:ApplySwitcherContentFromCaseID(commonBoard, caseID, self.IconLoader, self)
  caseBoardMain:ApplyCommonBoardCaseNameTitle(commonBoard, self.ViewModel, caseID)
  if commonBoard.Switcher_TitleState then
    commonBoard.Switcher_TitleState:SetActiveWidgetIndex(0)
  end
  if commonBoard.Img_PinLeft then
    commonBoard.Img_PinLeft:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if commonBoard.Img_PinRight then
    commonBoard.Img_PinRight:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self._ClueBoardCommonBoard = commonBoard
  self:_ApplyClueBoardPlayTagFromPanel(commonBoard, caseID)
  self:_ApplyCaseWidgetStyleForBoard(commonBoard, caseID)
  self:_ApplyCaseFlowerDecoOnCommonBoard(commonBoard, caseID)
  self:_ApplyClueBoardCompleteState(commonBoard, caseID)
  commonBoard.Panel_RegionProg:SetVisibility(UE.ESlateVisibility.Collapsed)
  if commonBoard.Common_In then
    commonBoard:PlayAnimation(commonBoard.Common_In)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_ApplyClueBoardPlayTagFromPanel(commonBoard, caseID)
  if not commonBoard or not commonBoard.PlayTag then
    return
  end
  local panel = self:_GetClueBoardShellLua()
  local hasPerform = panel and panel.CurrentPerformID ~= nil
  if not hasPerform and caseID and caseID > 0 then
    local performIDs = self:CollectCasePerformIDs(caseID)
    hasPerform = #performIDs > 0
  end
  commonBoard.PlayTag:SetVisibility(hasPerform and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_ClueBoardNew_Dynamic:RefreshClueBoardPlayTagVisibility()
  if self._ClueBoardCommonBoard then
    self:_ApplyClueBoardPlayTagFromPanel(self._ClueBoardCommonBoard, self.CaseID)
  end
end

function c_UMG_ClueBoardNew_Dynamic:RefreshClueBoardCompleteState()
  if self._ClueBoardCommonBoard then
    self:_ApplyClueBoardCompleteState(self._ClueBoardCommonBoard, self.CaseID)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_ApplyCaseFlowerDecoOnCommonBoard(commonBoard, caseID)
  if not commonBoard or not commonBoard.Img_DecoText then
    return
  end
  local row = self:GetCaseUIConfigForBoard(caseID)
  local fontPath = row and row.CaseFlowerFont
  if not fontPath or "" == fontPath then
    commonBoard.Img_DecoText:SetVisibility(UE.ESlateVisibility.Collapsed)
    if commonBoard.Panel_Title then
      commonBoard.Panel_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    return
  end
  commonBoard.Img_DecoText:SetVisibility(UE.ESlateVisibility.Collapsed)
  if commonBoard.Panel_Title then
    commonBoard.Panel_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.IconLoader then
    self.IconLoader:LoadIcon(fontPath, self, self._OnCaseFlowerFontLoaded, commonBoard)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_ApplyClueBoardCompleteState(commonBoard, caseID)
  if not commonBoard or not commonBoard.Switcher_Complete then
    return
  end
  local caseBoardMain = self.ParentSubModule:GetSubModuleSystem("CaseBoardMain")
  local caseSys = caseBoardMain and caseBoardMain.CaseSys
  local caseType = caseSys and caseSys:GetCaseType(caseID)
  if caseType == _SP.DataManager.DataEnumTypeConfig.CaseType.Main then
    commonBoard.Switcher_Complete:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local caseObj = self.CaseModule:GetCaseData(caseID)
  local bMultiEnding = caseSys and caseSys:IsCaseMultiEnding(caseID) or false
  if not lt_CSM_CBN_CaseEndingUI.IsCompleteTagVisible(caseObj, caseID, bMultiEnding) then
    commonBoard.Switcher_Complete:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if bMultiEnding then
    local text = _SP.MultiLanguageManager:GetLanguageTransData(1755100066)
    commonBoard.UMG_CompleteDeduction.SPTxt_Tag:SetText(text)
    local idx = caseBoardMain:GetSwitcherContentIndexForCaseType(_SP.DataManager.DataEnumTypeConfig.CaseType.Deduction)
    commonBoard.Switcher_Complete:SetActiveWidgetIndex(idx)
  else
    local idx = caseBoardMain:GetSwitcherContentIndexForCaseType(_SP.DataManager.DataEnumTypeConfig.CaseType.Side)
    commonBoard.Switcher_Complete:SetActiveWidgetIndex(idx)
  end
  commonBoard.Switcher_Complete:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ClueBoardNew_Dynamic:_OnCaseFlowerFontLoaded(Texture, commonBoard)
  if not commonBoard or not commonBoard.Img_DecoText then
    return
  end
  if not Texture then
    commonBoard.Img_DecoText:SetVisibility(UE.ESlateVisibility.Collapsed)
    if commonBoard.Panel_Title then
      commonBoard.Panel_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    return
  end
  commonBoard.Img_DecoText:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  commonBoard.Img_DecoText:SetBrushFromTexture(Texture, false)
  if commonBoard.Panel_Title then
    commonBoard.Panel_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_Dynamic:_ApplyCaseWidgetStyleForBoard(commonBoard, caseID)
  if not (commonBoard and self.IconLoader) or not self.CaseSys then
    return
  end
  local styleRow = lt_CSM_CBN_CaseWidgetTable.GetStyleRowWithMainCaseOverrides(caseID, self.CaseSys)
  if not styleRow then
    return
  end
  lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
    styleRow = styleRow,
    boardUmgType = BoardUMGTypeEnum.Board,
    widgetBP = commonBoard,
    iconLoader = self.IconLoader,
    owner = self,
    onUmgPath = self.OnBoardUmgPathLoaded
  })
end

local lt_UMGPathWidgetLuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_Common_UMGPathWidget"

function c_UMG_ClueBoardNew_Dynamic:OnBoardUmgPathLoaded(_mapping, slot, umgPath)
  local WidgetName = string.format("Brd_%s", tostring(_mapping and _mapping.BoardUMGType or ""))
  local WidgetList = {
    {
      WidgetName = WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = umgPath,
      ZOrder = 0,
      LuaFile = lt_UMGPathWidgetLuaFile
    }
  }
  local umgType = _mapping and _mapping.BoardUMGType
  if nil == umgType then
    return
  end
  local oldHandle = self._BoardUmgLoadHandleTable[umgType]
  if oldHandle then
    oldHandle:ReleaseAll()
  end
  local UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
  self._BoardUmgLoadHandleTable[umgType] = UILoadHandle
  UILoadHandle:UnBindWidgetCreatedEvent()
  UILoadHandle:BindWidgetCreatedEvent(self, self.OnBoardUmgPathWidgetCreated, WidgetList, slot)
  UILoadHandle:LoadWidget()
  UILoadHandle:CreateWidget()
end

function c_UMG_ClueBoardNew_Dynamic:OnBoardUmgPathWidgetCreated(_, WidgetList, slot)
  local WidgetName = WidgetList[1].WidgetName
  local Controller = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if not Controller or not slot then
    return
  end
  slot:ClearChildren()
  slot:AddChild(Controller.WidgetBP)
  Controller.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ClueBoardNew_Dynamic:OnUIAnimStateEnter()
  self.bInUIAnimState = true
  if self._StageAdvanceUIAnimPending then
    return
  end
  if self._DeferConclusionAddBtnUntilUIAnim then
    lt_CSM_CBN_BoardSnapshotApply.FlushDeferUIAnim(self)
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnUIAnimStateExit()
  self.bInUIAnimState = false
  if self._AutoPutScheduler then
    self._AutoPutScheduler:OnUIAnimIdleResumePump()
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] OnUIAnimStateExit -> SetGamepadFocusOnPriorityTarget")
    self:SetGamepadFocusOnPriorityTarget()
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnUIAnimItemShown(_, WidgetIndex, WidgetBP)
  if self._UIAnimPendingLineAnimIndices and self._UIAnimPendingLineAnimIndices[WidgetIndex] then
    self:_OnPendingLineAnimShown(WidgetIndex, WidgetBP)
    return
  end
  local dotOwner = self.LayoutMgr and self.LayoutMgr.DotToWidgetObjCache and self.LayoutMgr.DotToWidgetObjCache[WidgetIndex]
  if dotOwner then
    dotOwner:OnDotShown(WidgetBP, WidgetIndex)
    if self._UIAnimPendingDotIndices and self._UIAnimPendingDotIndices[WidgetIndex] then
      local showByLine = self._UIAnimLineDrawVisibleDotIndices and self._UIAnimLineDrawVisibleDotIndices[WidgetIndex]
      if showByLine then
        WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self._UIAnimPendingDotIndices[WidgetIndex] = nil
        self._UIAnimLineDrawVisibleDotIndices[WidgetIndex] = nil
      else
        _SP.Logger.LogFormat("[CBN_DOT] OnUIAnimItemShown dot collpased node=%s dotIdx=%d pending\230\156\170\230\160\135\232\174\176visible(showByLine=false)", tostring(dotOwner.NodeName), WidgetIndex)
        WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    else
      local bNewNodeDot = self._UIAnimNewNodeWidgetIndices and self._UIAnimNewNodeWidgetIndices[dotOwner.WidgetIndex]
      if not bNewNodeDot and self._UIAnimSilentEmptyNodeWidgetIndices then
        bNewNodeDot = self._UIAnimSilentEmptyNodeWidgetIndices[dotOwner.WidgetIndex]
      end
      if bNewNodeDot then
        _SP.Logger.LogFormat("[CBN_DOT] OnUIAnimItemShown dot \230\150\176\229\187\186\232\138\130\231\130\185\230\167\189\230\138\152\229\143\160 node=%s dotIdx=%d (\231\186\191\229\177\158\230\156\170\230\157\165\233\152\182\230\174\181)", tostring(dotOwner.NodeName), WidgetIndex)
        WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    return
  end
  if not self._UIAnimExistingNodeIds then
    return
  end
  if self._UIAnimExistingNodeIds[WidgetIndex] then
    return
  end
  if self._UIAnimExistingLineIndices and self._UIAnimExistingLineIndices[WidgetIndex] then
    return
  end
  if self._EstablishedLineWidgetIndices and self._EstablishedLineWidgetIndices[WidgetIndex] then
    WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    return
  end
  if self._UIAnimSilentEmptyNodeWidgetIndices and self._UIAnimSilentEmptyNodeWidgetIndices[WidgetIndex] then
    WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if not self._UIAnimAllNodesCreated then
    WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    self._UIAnimNewNodeWidgetIndices = self._UIAnimNewNodeWidgetIndices or {}
    self._UIAnimNewNodeWidgetIndices[WidgetIndex] = true
  elseif self._UIAnimPendingDotIndices and self._UIAnimPendingDotIndices[WidgetIndex] then
    local showByLine = self._UIAnimLineDrawVisibleDotIndices and self._UIAnimLineDrawVisibleDotIndices[WidgetIndex]
    if showByLine then
      WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self._UIAnimPendingDotIndices[WidgetIndex] = nil
      self._UIAnimLineDrawVisibleDotIndices[WidgetIndex] = nil
    else
      WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif self._StageAdvanceUIAnimPending then
    WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    self._UIAnimNewNodeWidgetIndices = self._UIAnimNewNodeWidgetIndices or {}
    self._UIAnimNewNodeWidgetIndices[WidgetIndex] = true
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnNonStageLineCommonInItemShown(_, WidgetIndex, WidgetBP)
  if not self._NonStagePendingLineCommonIn then
    return
  end
  if not self._NonStagePendingLineCommonIn[WidgetIndex] then
    return
  end
  self._NonStagePendingLineCommonIn[WidgetIndex] = nil
  if WidgetBP.SetRenderOpacity then
    WidgetBP:SetRenderOpacity(1)
  end
  if WidgetBP.Common_In then
    WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    WidgetBP:PlayAnimation(WidgetBP.Common_In)
  end
  self:_MarkLineWidgetEstablished(WidgetIndex)
  if not next(self._NonStagePendingLineCommonIn) then
    self._NonStagePendingLineCommonIn = nil
    if self._NonStageLineCommonInHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._NonStageLineCommonInHandle)
      self._NonStageLineCommonInHandle = nil
    end
  end
end

function c_UMG_ClueBoardNew_Dynamic:RefreshAllSavePointLockView()
  if not self.LayoutMgr or not self.LayoutMgr.ClueBoardWidgetCache then
    return
  end
  local eBoardNodeType = self.ParentSubModule.SubModuleConfig.BoardNodeType
  for _, NodeObj in pairs(self.LayoutMgr.ClueBoardWidgetCache) do
    if NodeObj.WidgetType == eBoardNodeType.SavePoint and NodeObj.ApplySavePointVisibility then
      NodeObj:ApplySavePointVisibility(self, NodeObj.NodeName)
    end
  end
end

function c_UMG_ClueBoardNew_Dynamic:_OnCaseStageAdvanced(CaseID, StageID)
  local isServerStage = self.CaseSys and self.CaseSys:GetCaseStageConfig_P(StageID)
  local cfgC = not isServerStage and self.CaseSys and self.CaseSys:GetCaseStageConfig_C(StageID)
  _SP.Logger.LogFormat("[CBN_POSTLINE] _OnCaseStageAdvanced recv CaseID=%d StageID=%s curCase=%s isServerStage=%s serverStageID_C=%s", tostring(CaseID), tostring(StageID), tostring(self:GetCurrentCaseIDForBoard()), tostring(nil ~= isServerStage), tostring(cfgC and cfgC.ServerStageID or 0))
  if self:GetCurrentCaseIDForBoard() ~= CaseID then
    return
  end
  self._PendingStageAdvanceID = StageID
  if StageID and StageID > 0 then
    self._PendingStageAdvanceIDSet = self._PendingStageAdvanceIDSet or {}
    self._PendingStageAdvanceIDSet[StageID] = true
    if not self._IsServerStageAdvancePending and isServerStage then
      self._IsServerStageAdvancePending = true
    end
    if not isServerStage then
      local cfgC = self.CaseSys and self.CaseSys:GetCaseStageConfig_C(StageID)
      if cfgC and cfgC.ServerStageID and cfgC.ServerStageID > 0 then
        self._DeferredClientStagePreAdvanceSet = self._DeferredClientStagePreAdvanceSet or {}
        self._DeferredStageAdvanceSeq = (self._DeferredStageAdvanceSeq or 0) + 1
        self._DeferredClientStagePreAdvanceSet[StageID] = self._DeferredStageAdvanceSeq
      end
    end
  end
  if self._AutoPutScheduler then
    self._AutoPutScheduler:OnStageAdvanceForAutoPut()
  end
  self:RefreshAllSavePointLockView()
  local caseData = self.CaseSys:GetCaseData(CaseID)
  if self._AutoPutScheduler and caseData then
    self._AutoPutScheduler:RefreshQueue(caseData)
    self._AutoPutScheduler:TryResumePump()
  end
  self:RefreshPerformSetting(CaseID)
  self:_TryRefreshMainStageComplete(CaseID)
end

function c_UMG_ClueBoardNew_Dynamic:_TryRefreshMainStageComplete(CaseID)
  if self:GetCurrentCaseIDForBoard() ~= CaseID then
    return
  end
  local mainStageWidget = self.CaseMainStageWidget
  if not mainStageWidget or not mainStageWidget.WidgetBP then
    return
  end
  local handler = self._BoardHandlers and self._BoardHandlers.MainStage
  if not handler or not handler.RefreshMainStageCompleteAnimation then
    return
  end
  handler:RefreshMainStageCompleteAnimation(mainStageWidget.WidgetBP, CaseID)
end

function c_UMG_ClueBoardNew_Dynamic:RefreshPerformSetting(CaseID)
  if not CaseID or CaseID <= 0 then
    return
  end
  self.ParentSubModule:RefreshCaseNewPerformRedDot(CaseID, self:CollectCasePerformIDs(CaseID))
end

function c_UMG_ClueBoardNew_Dynamic:CollectCasePerformIDs(CaseID)
  local performIDs = {}
  if not CaseID or CaseID <= 0 then
    return performIDs
  end
  local caseData = self.CaseSys and self.CaseSys:GetCaseData(CaseID)
  if not caseData or not caseData.RefreshCaseInfo then
    return performIDs
  end
  local seen = {}
  for _, stageCfg in ipairs(caseData:RefreshCaseInfo() or {}) do
    self:_AppendPerformID(performIDs, seen, stageCfg.StagePerformID)
    if not stageCfg.StagePerformID or stageCfg.StagePerformID <= 0 then
      self:_AppendSubStagePerformIDs(performIDs, seen, CaseID, stageCfg.ServerStageID)
    end
  end
  local caseRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, math.floor(CaseID))
  self:_AppendPerformID(performIDs, seen, caseRow and caseRow.InitialPerformID)
  return performIDs
end

function c_UMG_ClueBoardNew_Dynamic:_AppendPerformID(performIDs, seen, performID)
  if not performID or performID <= 0 or seen[performID] then
    return
  end
  seen[performID] = true
  performIDs[#performIDs + 1] = performID
end

function c_UMG_ClueBoardNew_Dynamic:_AppendSubStagePerformIDs(performIDs, seen, CaseID, ServerStageID)
  if not ServerStageID or ServerStageID <= 0 then
    return
  end
  local routeDataSys = self.ParentSubModule and self.ParentSubModule.GetSubModuleSystem and self.ParentSubModule:GetSubModuleSystem("CaseRouteData")
  if not routeDataSys or not routeDataSys.GetClientStageIDsByServerStageID then
    return
  end
  local CaseStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
  local cands = routeDataSys:GetClientStageIDsByServerStageID(CaseID, ServerStageID)
  for _, cid in ipairs(cands or {}) do
    local subCfg = cid and CaseStageTable and CaseStageTable[cid]
    if subCfg then
      self:_AppendPerformID(performIDs, seen, subCfg.StagePerformID)
    end
  end
end

function c_UMG_ClueBoardNew_Dynamic:_OnRefreshSavePointLockView(CaseID)
  if self:GetCurrentCaseIDForBoard() ~= CaseID then
    return
  end
  self:RefreshAllSavePointLockView()
end

function c_UMG_ClueBoardNew_Dynamic:_OnCaseUpdateRefreshMainStageComplete(CaseID)
  self:_TryRefreshMainStageComplete(CaseID)
end

function c_UMG_ClueBoardNew_Dynamic:_IsCaseBackPerformActive()
  local panel = self:_GetClueBoardShellLua()
  return nil ~= panel and nil ~= panel.IsCaseBackPerformActive and panel:IsCaseBackPerformActive()
end

function c_UMG_ClueBoardNew_Dynamic:RebuildBoardAfterCaseBack(CaseID, bFullRebuild)
  if self:GetCurrentCaseIDForBoard() ~= CaseID then
    return
  end
  local bd = self:_GetBoardDataSys()
  if bd and bd.Invalidate then
    bd:Invalidate(CaseID)
  end
  self._DeferConclusionAddBtnUntilUIAnim = false
  self._StageAdvanceUIAnimPending = nil
  self._PendingFocusAddBtnAfterPutClueID = nil
  self._PendingSnapshotReason = nil
  if self._AutoPutScheduler then
    self._AutoPutScheduler:Reset()
  end
  if bFullRebuild then
    self:_ClearUIAnimState()
    self.bInUIAnimState = false
    self:ResetBoardItemCreator()
    self:InitCaseUI()
    self:InitClueBoardDragPanel()
    self:RefreshAllSavePointLockView()
    local drag = self:_GetDragSys()
    if drag then
      drag:RefreshSystemAddBtnData(CaseID)
    end
    if self.GamepadNavigation then
      self.GamepadNavigation:ClearPersistentState()
      self.GamepadNavigation:RebuildNavigationGraph()
      if not self:_IsCaseBackPerformActive() then
        self:FocusOnDefaultAddBtn()
      end
    end
    return
  end
  local ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap = lt_CSM_CBN_BoardSnapshotApply.GetSnapMaps(self, CaseID)
  LineList = LineList or {}
  lt_CSM_CBN_BoardSnapshotApply.ApplySnapFull(self, ClueDataMap, ConclusionDataMap, LineList, AddBtnNodeMap, false, true)
  self:RefreshAllSavePointLockView()
  local drag = self:_GetDragSys()
  if drag then
    drag:RefreshSystemAddBtnData(CaseID)
  end
  if self.GamepadNavigation then
    self.GamepadNavigation:ClearPersistentState()
    self.GamepadNavigation:RebuildNavigationGraph()
    if not self:_IsCaseBackPerformActive() then
      self:FocusOnDefaultAddBtn()
    end
  end
end

function c_UMG_ClueBoardNew_Dynamic:OnCaseBackSuccess(CaseID)
  if self:GetCurrentCaseIDForBoard() ~= CaseID then
    return
  end
  local panel = self:_GetClueBoardShellLua()
  if panel and panel.IsCaseBackPendingOrPerforming and panel:IsCaseBackPendingOrPerforming() then
    return
  end
  self:RebuildBoardAfterCaseBack(CaseID, true)
end

function c_UMG_ClueBoardNew_Dynamic:BindMainStageRedDot(WidgetBP, CaseID)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule and WidgetBP.UMG_Common_Board then
    if self.RedDotPerformBindID then
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotPerformBindID)
      self.RedDotPerformBindID = nil
    end
    self.RedDotPerformBindID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_NewPerformance, WidgetBP.UMG_Common_Board.UMG_Common_RedDot, CaseID)
  end
end

function c_UMG_ClueBoardNew_Dynamic:SetNodeSelectedByDetail(ID, detailsType)
  local dt = self.ParentSubModule.SubModuleConfig.DetailsType
  local nodeID
  if detailsType == dt.Clue then
    nodeID = self:_GetNodeByClueID(ID)
  elseif detailsType == dt.Conclusion or detailsType == dt.Ending then
    nodeID = self:_GetNodeByConclusionID(ID)
  elseif detailsType == dt.Story then
    nodeID = 0
  end
  if nil == nodeID then
    return
  end
  self:ClearNodeSelected()
  self._SelectedNodeID = nodeID
  self._SelectedNodeType = detailsType
  local widgetBP
  if 0 == nodeID then
    local shellNode = self.LayoutMgr and self.LayoutMgr:GetWidgetObj("MainStage")
    if shellNode and shellNode.WidgetBP then
      widgetBP = shellNode.WidgetBP.UMG_Common_Board
    end
  else
    widgetBP = self:GetWidget("Node_" .. tostring(nodeID))
  end
  if widgetBP and widgetBP.Select then
    widgetBP:PlayAnimation(widgetBP.Select)
  end
end

function c_UMG_ClueBoardNew_Dynamic:ClearNodeSelected()
  local nodeID = self._SelectedNodeID
  if nil == nodeID then
    return
  end
  self._SelectedNodeID = nil
  self._SelectedNodeType = nil
  local widgetBP
  if 0 == nodeID then
    local shellNode = self.LayoutMgr and self.LayoutMgr:GetWidgetObj("MainStage")
    if shellNode and shellNode.WidgetBP then
      widgetBP = shellNode.WidgetBP.UMG_Common_Board
    end
  else
    widgetBP = self:GetWidget("Node_" .. tostring(nodeID))
  end
  if widgetBP and widgetBP.Select then
    widgetBP:PlayAnimationReverse(widgetBP.Select)
  end
end

return c_UMG_ClueBoardNew_Dynamic
