local lt_BW_IIUI_Controller_Crosshair = {}

function lt_BW_IIUI_Controller_Crosshair:OnConstruct(WidgetBP, ParentController)
  self.WidgetBP = WidgetBP
  self.ParentController = ParentController
  self.bIsShow = false
  self.bHovered = false
  self.ViewModel = ParentController.ViewModel
  self.InspectItemUISystem = ParentController:GetSubModuleSystem("InspectItemUISystem")
  self.WidgetBP.CanvasPanel_Tip:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function lt_BW_IIUI_Controller_Crosshair:OnDestruct()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function lt_BW_IIUI_Controller_Crosshair:OnHovered_CluePoint()
  if not self.bHovered then
    self.bHovered = true
    self.WidgetBP.CanvasPanel_Tip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:StopAnimation(self.WidgetBP.Hover_Out)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Hover_In)
    self.WidgetBP:StopAnimation(self.WidgetBP.Tip_Out)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Tip_In)
  end
end

function lt_BW_IIUI_Controller_Crosshair:OnUnhovered_CluePoint()
  if self.bHovered then
    self.bHovered = false
    self.WidgetBP:StopAnimation(self.WidgetBP.Hover_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Hover_Out)
    self.WidgetBP:StopAnimation(self.WidgetBP.Tip_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Tip_Out)
  end
end

function lt_BW_IIUI_Controller_Crosshair:Reset()
  self.WidgetBP.CanvasPanel_Tip:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Hover_Out, self.WidgetBP.Hover_Out:GetEndTime())
end

function lt_BW_IIUI_Controller_Crosshair:Show()
  if not self.bIsShow then
    self.bIsShow = true
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_Out)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function lt_BW_IIUI_Controller_Crosshair:Hide()
  if self.bIsShow then
    self.bIsShow = false
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
  end
end

function lt_BW_IIUI_Controller_Crosshair:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.WidgetBP.CanvasPanel_Tip:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return lt_BW_IIUI_Controller_Crosshair
