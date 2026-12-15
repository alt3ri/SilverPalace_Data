local DragStrategy_E1DragCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategy_DragCamera")

function DragStrategy_E1DragCamera:OnButtonClicked()
  _SP.Logger.Log("[Linc] DragStrategy_E1DragCamera:OnButtonClicked")
  self._dialogue:Next_Button_OnButtonClicked()
end

function DragStrategy_E1DragCamera:OnShowOptions()
  self:SetZoomInputActive(false)
end

function DragStrategy_E1DragCamera:OnHideOptions()
  self:SetZoomInputActive(true)
end

return DragStrategy_E1DragCamera
