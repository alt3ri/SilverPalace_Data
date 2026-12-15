local BaseStatePath = "Module/MainModule_BigWorld/SM_BW_CaseUI/ModuleSystem/FSM/lt_BW_CUI_BaseState"
local QueuePath = "Module/MainModule_BigWorld/SM_BW_CaseUI/ModuleSystem/UIStep/lt_BW_CUI_StepQueue"
local StartState = _SP.MakeClass(BaseStatePath)

function StartState:OnEnter(CaseID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] StartState:OnEnter - \232\191\155\229\133\165\229\188\128\229\167\139\231\138\182\230\128\129,CaseID: %s", tostring(CaseID))
  self.FSM:ChangeState(self.MainController.StateType.UIOp)
end

function StartState:OnExit()
end

local UIOpState = _SP.MakeClass(BaseStatePath)

function UIOpState:OnEnter(...)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] UIOpState:OnEnter - \232\191\155\229\133\165UI\230\147\141\228\189\156\231\138\182\230\128\129")
  local BoardController = self.MainController:GetCurrentBoardController()
  if BoardController and BoardController.WidgetBP.TouchEventPanel then
    self.TouchEventBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(BoardController.WidgetBP.TouchEventPanel.OnTouchedStart, self, self.OnTouchStarted)
    self.TouchEventBindID2 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(BoardController.WidgetBP.TouchEventPanel.OnTouchedMove, self, self.OnTouchMoved)
    self.TouchEventBindID3 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(BoardController.WidgetBP.TouchEventPanel.OnTouchedEnd, self, self.OnTouchEnded)
    self.MouseWheelBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(BoardController.WidgetBP.TouchEventPanel.OnWheelEvent, self, self.OnMouseWheel)
  end
  self.MainController:UpdateZoom()
  if self.MainController.IsStartState then
    self.MainController.IsStartState = false
    _SP.UIManager:SetNextNavigationTo(BoardController.WidgetBP.Btn_ClickArea_Play_Gameplay)
  else
    local CurrentFocusedID = self.MainController.CaseUISys:GetSelectedAddBtn()
    if CurrentFocusedID then
      local AddBtnName = "Node_" .. CurrentFocusedID
      local AddBtnWidget = BoardController:GetWidget(AddBtnName)
      if AddBtnWidget and AddBtnWidget.Btn_ClickArea and BoardController.ZoomMgr then
        _SP.UIManager:SetNextNavigationTo(AddBtnWidget.Btn_ClickArea_Gamepad)
      end
    else
      local CurrentFocusedWidget = self.MainController.CaseUISys:GetCurrentFocusedWidget()
      if CurrentFocusedWidget and CurrentFocusedWidget.Btn_ClickArea_Gamepad then
        _SP.UIManager:SetNextNavigationTo(CurrentFocusedWidget.Btn_ClickArea_Gamepad)
      end
    end
  end
end

function UIOpState:OnTouchStarted(DelegateID, TouchInfo, TouchPos)
  local BoardController = self.MainController:GetCurrentBoardController()
  if BoardController then
    BoardController.ZoomMgr.CanDrag = true
  end
  self.MainController:SetWidgetLuaBindingValue("TouchVisibility", UE.ESlateVisibility.HitTestInvisible)
  if self.MainController.bCaselistIsShow then
    self.MainController:CloseCaseList()
  end
  if self.MainController.bSidebarIsShow then
    self.MainController:CloseSidebar()
  end
end

function UIOpState:OnTouchMoved(DelegateID, TouchInfo, TouchPos)
  local BoardController = self.MainController:GetCurrentBoardController()
  if BoardController and BoardController.ZoomMgr then
    local ZoomMgr = BoardController.ZoomMgr
    local WidgetBP = BoardController.WidgetBP
    if ZoomMgr.CanDrag then
      local Geometry = WidgetBP.TouchEventPanel:GetCachedGeometry()
      local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.CurrentStayPos)
      local LocalLastPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.LastStayPos)
      local MouseOffset = LocalPos - LocalLastPos
      local MouseOffsetRatio = MouseOffset / ZoomMgr.TargetOriginSize
      ZoomMgr:DoMove(MouseOffsetRatio)
    end
  end
  return UE.UWidgetBlueprintLibrary.Handled()
end

function UIOpState:OnTouchEnded(DelegateID, TouchInfo, TouchPos)
  local BoardController = self.MainController:GetCurrentBoardController()
  self.MainController:SetWidgetLuaBindingValue("TouchVisibility", UE.ESlateVisibility.Visible)
  if not BoardController or not BoardController.ZoomMgr.CanDrag then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  BoardController.ZoomMgr.CanDrag = false
  return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
end

function UIOpState:OnMouseWheel(DelegateID, KeyName, WheelValue, MousePosition, bIgnoreMousePos)
  local BoardController = self.MainController:GetCurrentBoardController()
  if not BoardController or not BoardController.ZoomMgr then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local ZoomMgr = BoardController.ZoomMgr
  local Geometry = BoardController.WidgetBP.TouchEventPanel:GetCachedGeometry()
  local IsUnderMouse = UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, MousePosition)
  if not IsUnderMouse and not bIgnoreMousePos then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local localSize = ZoomMgr.TargetOriginSize
  local MousePos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, MousePosition)
  local MousePosRatio = MousePos / localSize
  ZoomMgr:DoZoomInOut(WheelValue, MousePosRatio)
  self.MainController:UpdateZoom()
  return UE.UWidgetBlueprintLibrary.Handled()
end

function UIOpState:OnExit()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEventBindID1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEventBindID2)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEventBindID3)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.MouseWheelBindID1)
end

function UIOpState:OnUpdate(DeltaTime)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if self.MainController.GamepadZoomState == self.MainController.ParentSubModule.SubModuleConfig.GamepadZoomState.LT then
      self:OnMouseWheel(-1, "None", -1, _SP.TypeConversion.toUEVector2D(_SP.BaseType.FVector2D.One()), true)
    elseif self.MainController.GamepadZoomState == self.MainController.ParentSubModule.SubModuleConfig.GamepadZoomState.RT then
      self:OnMouseWheel(-1, "None", 1, _SP.TypeConversion.toUEVector2D(_SP.BaseType.FVector2D.One()), true)
    end
  end
end

local UIAnimState = _SP.MakeClass(BaseStatePath)

function UIAnimState:OnEnter(StepList)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] UIAnimState:OnEnter - \232\191\155\229\133\165UI\229\138\168\231\148\187\231\138\182\230\128\129,Step\230\149\176\233\135\143: %d", #StepList)
  if not self.StepQueue then
    self.StepQueue = _SP.MakeClass(QueuePath).New()
  end
  for _, ActionList in ipairs(StepList) do
    self.StepQueue:PushStepActionList(ActionList)
  end
  if self.MainController.bSidebarIsShow then
    self.MainController:CloseSidebar()
    self.MainController.bSidebarIsShow = false
  end
  self.MainController:SetWidgetLuaBindingValue("MaskVisibility", UE.ESlateVisibility.Visible)
  if self.MainController.ParentSubModule.Delegate_UIAnimStateEnter then
    self.MainController.ParentSubModule.Delegate_UIAnimStateEnter:Broadcast()
  end
  _SP.UIManager:DisableInput("CaseUIAnimState")
end

function UIAnimState:OnExit()
  self:OnAnimationFinished()
end

function UIAnimState:OnAnimationFinished()
  self.MainController:SetWidgetLuaBindingValue("MaskVisibility", UE.ESlateVisibility.Collapsed)
  self.StepQueue:AbortAll()
  if self.MainController.ParentSubModule.Delegate_UIAnimStateExit then
    self.MainController.ParentSubModule.Delegate_UIAnimStateExit:Broadcast()
  end
  _SP.UIManager:EnableInput("CaseUIAnimState")
end

function UIAnimState:OnUpdate(DeltaTime)
  local bFinishAll = self.StepQueue:TickStep(DeltaTime)
  if bFinishAll then
    if self.MainController.PendingStagePerformID then
      local PerformID = self.MainController.PendingStagePerformID
      self.MainController.PendingStagePerformID = nil
      _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] UIAnimState - UIAnim\229\174\140\230\136\144,\232\191\155\229\133\165\230\188\148\229\135\186\231\138\182\230\128\129,\230\188\148\229\135\186ID: %d", PerformID)
      if self.MainController.ParentSubModule.Delegate_EnterDramaState then
        self.MainController.ParentSubModule.Delegate_EnterDramaState:Broadcast(PerformID)
      end
    else
      self.FSM:ChangeState(self.MainController.StateType.UIOp)
    end
  end
end

local DragClueState = _SP.MakeClass(BaseStatePath)

function DragClueState:OnEnter(...)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] DragClueState:OnEnter - \232\191\155\229\133\165\230\139\150\229\138\168\231\186\191\231\180\162\231\138\182\230\128\129")
  self.MainController:OpenClueDragMain()
  if self.MainController.BoardController then
    self.MainController.BoardController:SetTouchable(false)
    self.MainController:SetWidgetLuaBindingValue("DragTestVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.MainController:SetWidgetLuaBindingValue("LowLayerVisibility", UE.ESlateVisibility.Collapsed)
  end
  if self.MainController.bSidebarIsShow then
    self.MainController:CloseSidebar()
  end
  self.MainController:ClearSidebarWidget()
  self.DragEdgeOffset = self.CaseUISys.DragEdgeOffset
end

function DragClueState:OnExit()
  if self.MainController.BoardController then
    self.MainController.BoardController:SetTouchable(true)
    self.MainController:SetWidgetLuaBindingValue("DragTestVisibility", UE.ESlateVisibility.Collapsed)
    self.MainController:SetWidgetLuaBindingValue("LowLayerVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.MainController:CloseClueDragMain()
  self.DeltaRatio = nil
end

function DragClueState:OnUpdate(DeltaTime)
  if self.DeltaRatio then
    self.MainController.BoardController.ZoomMgr:DoMove(self.DeltaRatio)
  end
end

local DramaState = _SP.MakeClass(BaseStatePath)

function DramaState:OnEnter(...)
  self.MainController.ViewModel:OpenWidget("UMG_View_Case_Main")
end

function DramaState:OnExit()
end

function DramaState:OnUpdate(DeltaTime)
end

local FirstOpenState = _SP.MakeClass(BaseStatePath)

function FirstOpenState:OnEnter(...)
  self.MainController.FSM:ChangeState(self.MainController.StateType.Drama)
end

function FirstOpenState:OnExit()
end

function FirstOpenState:OnUpdate(DeltaTime)
end

return {
  StartState = StartState,
  UIOpState = UIOpState,
  UIAnimState = UIAnimState,
  DragClueState = DragClueState,
  DramaState = DramaState,
  FirstOpenState = FirstOpenState
}
