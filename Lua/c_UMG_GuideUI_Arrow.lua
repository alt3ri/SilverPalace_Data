local c_UMG_GuideUI_Arrow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_Arrow:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SizeBox_Arrow_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_Arrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_GuideUI_Arrow:OnUnInitialize()
end

function c_UMG_GuideUI_Arrow:OnShow()
  self:UpdateArrowUIInfo()
end

function c_UMG_GuideUI_Arrow:OnHidden()
end

function c_UMG_GuideUI_Arrow:UpdateArrowUIInfo()
  local HighlightMainLua = self.ViewModel:GetWidgetLuaObject("UMG_GuideUI_HighlightMain")
  if not HighlightMainLua then
    return
  end
  local StartControllerID = HighlightMainLua:GetSlotController(1)
  local EndControllerID = HighlightMainLua:GetSlotController(2)
  if not StartControllerID or not EndControllerID then
    return
  end
  local StartWidgetObject = self.ViewModel:GetWidgetLuaObjectByID(StartControllerID)
  local EndWidgetObject = self.ViewModel:GetWidgetLuaObjectByID(EndControllerID)
  if not StartWidgetObject or not EndWidgetObject then
    return
  end
  local StartPos = StartWidgetObject:GetHighLightSlotPos()
  local EndPos = EndWidgetObject:GetHighLightSlotPos()
  local DeltaX = EndPos.x - StartPos.x
  local DeltaY = EndPos.y - StartPos.y
  local Length = math.sqrt(DeltaX * DeltaX + DeltaY * DeltaY)
  self.WidgetBinding.SizeBox_Arrow_WidthOverride = Length
  local Rad = UE.UKismetMathLibrary.Atan2(DeltaY, DeltaX)
  self.WidgetBinding.SizeBox_Arrow_SetRenderTransformAngle = math.deg(Rad)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.SizeBox_Arrow)
  Slot:SetPosition(_SP.TypeConversion.toUEVector2D(StartPos))
  local StartTargetWidget = StartWidgetObject:GetHighlightWidget()
  local EndTargetWidget = EndWidgetObject:GetHighlightWidget()
  self.WidgetBP.SplineWidgetContainer:SetSplineStartAndEndPosition(StartTargetWidget, 0.5, 0.5, 0, 0, EndTargetWidget, 0.5, 0.5, 0, 0)
  self:PlayAnimation("Fade_Loop", 0, 0)
end

return c_UMG_GuideUI_Arrow
