local DragStrategy_GDragCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategy_DragCamera")

function DragStrategy_GDragCamera:OnButtonClicked()
  self._dialogue:Next_Button_OnButtonClicked()
end

function DragStrategy_GDragCamera:OnShowOptions()
end

function DragStrategy_GDragCamera:OnHideOptions()
end

return DragStrategy_GDragCamera
