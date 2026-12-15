local lt_BW_CUI_CameraMoveAction = {}

local function PreprocessWidgetVisibility(Widget)
  if Widget then
    local Visibility = Widget:GetVisibility()
    if Visibility == UE.ESlateVisibility.Collapsed then
      local OriginalOpacity = Widget:GetRenderOpacity()
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget:SetRenderOpacity(0)
      return {
        Widget = Widget,
        OriginalVisibility = UE.ESlateVisibility.Collapsed,
        OriginalOpacity = OriginalOpacity
      }
    end
  end
  return nil
end

local function RestoreWidgetState(StateInfo)
  if StateInfo and StateInfo.Widget then
    StateInfo.Widget:SetVisibility(StateInfo.OriginalVisibility)
    StateInfo.Widget:SetRenderOpacity(1)
  end
end

function lt_BW_CUI_CameraMoveAction:OnConstruct(ZoomMgr, TargetWidget, InterpTime, EndPointWidgetList)
  self.ZoomMgr = ZoomMgr
  self.TargetWidget = TargetWidget
  self.EndPointWidgetList = EndPointWidgetList
  self.InterpTime = InterpTime or 0.3
  self.bIsFinished = false
  self.bIsStarted = false
  self.DelayTime = 0.0
  self.DelayDuration = 0.1
  self.WidgetStateList = {}
  if self.TargetWidget then
    local StateInfo = PreprocessWidgetVisibility(self.TargetWidget)
    if StateInfo then
      table.insert(self.WidgetStateList, StateInfo)
    end
  end
  if self.EndPointWidgetList then
    for _, EndPointWidget in ipairs(self.EndPointWidgetList) do
      local StateInfo = PreprocessWidgetVisibility(EndPointWidget)
      if StateInfo then
        table.insert(self.WidgetStateList, StateInfo)
      end
    end
  end
end

function lt_BW_CUI_CameraMoveAction:UpdateStep(DeltaTime)
  if not self.bIsStarted then
    self.DelayTime = self.DelayTime + DeltaTime
    if self.DelayTime >= self.DelayDuration then
      self.bIsStarted = true
      if self.ZoomMgr then
        local ActualInterpTime = math.max(0, self.InterpTime - self.DelayDuration)
        if self.EndPointWidgetList and #self.EndPointWidgetList > 0 then
          self.ZoomMgr:SetOffsetByMultipleLineEndPoints(self.EndPointWidgetList, true, ActualInterpTime)
        elseif self.TargetWidget then
          self.ZoomMgr:SetOffsetByTargetWidght(self.TargetWidget, true, ActualInterpTime)
        end
      end
    else
      return 0
    end
  end
  if self.ZoomMgr and not self.ZoomMgr:IsInTween() and self.bIsStarted then
    if not self.bIsFinished then
      for _, StateInfo in ipairs(self.WidgetStateList) do
        RestoreWidgetState(StateInfo)
      end
      self.WidgetStateList = {}
    end
    self.bIsFinished = true
    return 1
  end
  if self.bIsFinished then
    return 1
  end
  if self.bIsStarted then
    return 0.9
  end
  return 0
end

function lt_BW_CUI_CameraMoveAction:UnInitialize()
  if not self.bIsFinished and self.WidgetStateList then
    for _, StateInfo in ipairs(self.WidgetStateList) do
      RestoreWidgetState(StateInfo)
    end
  end
  self.ZoomMgr = nil
  self.TargetWidget = nil
  self.EndPointWidgetList = nil
  self.bIsFinished = false
  self.bIsStarted = false
  self.DelayTime = 0.0
  self.WidgetStateList = {}
end

return lt_BW_CUI_CameraMoveAction
