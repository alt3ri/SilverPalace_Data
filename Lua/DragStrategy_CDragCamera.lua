local DragStrategy_CDragCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategy_DragCamera")

function DragStrategy_CDragCamera:OnButtonClicked()
  self._dialogue:Next_Button_OnButtonClicked()
end

function DragStrategy_CDragCamera:OnShowOptions()
end

function DragStrategy_CDragCamera:OnHideOptions()
end

return DragStrategy_CDragCamera
