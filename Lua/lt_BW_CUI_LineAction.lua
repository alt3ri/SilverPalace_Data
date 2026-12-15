local lt_BW_CUI_LineAction = {}

function lt_BW_CUI_LineAction:OnConstruct(InterpTime, LineWidget, StartPosition, EndPosition)
  self.LineWidget = LineWidget
  local Length = UE.UKismetMathLibrary.VSize2D(EndPosition - StartPosition)
  self.TweenAction = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/lt_Common_MapUI_TweenAction").New(InterpTime, 0, Length, self, self.OnUpdate)
  LineWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.IsVisible = false
end

function lt_BW_CUI_LineAction:UpdateStep(DeltaTime)
  if not self.IsVisible then
    self.LineWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IsVisible = true
  end
  return self.TweenAction:TickAction(DeltaTime)
end

function lt_BW_CUI_LineAction:OnUpdate(Alpha, CurValue)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.LineWidget)
  local CurSize = Slot:GetSize()
  CurSize.X = CurValue
  CurSize.Y = 20
  Slot:SetSize(CurSize)
end

function lt_BW_CUI_LineAction:UnInitialize()
end

return lt_BW_CUI_LineAction
