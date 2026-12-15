local c_UMG_DetectiveGuideUI_CharacterGuideBook = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuideUI_CharacterGuideBook:OnInitialize()
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook:OnUnInitialize()
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook:OnShow()
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook:OnHidden()
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook:AddContentToSlotPlay(InWidget, ControllerID)
  if not InWidget then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_CharacterGuideBook:AddContentToSlotPlay() InWidget is nil")
    return
  end
  self:RemoveSlotPlayContent()
  self.WidgetBP.Slot_Play:ClearChildren()
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Play, self.WidgetBP, self.ControllerID, InWidget, ControllerID)
  self.SlotPlayWidget = InWidget
  self.SlotPlayControllerID = ControllerID
end

function c_UMG_DetectiveGuideUI_CharacterGuideBook:RemoveSlotPlayContent()
  local OldWidget = self.SlotPlayWidget
  local OldControllerID = self.SlotPlayControllerID
  self.SlotPlayWidget = nil
  self.SlotPlayControllerID = nil
  if not OldControllerID or not UE.UKismetSystemLibrary.IsValid(OldWidget) then
    return
  end
  if OldWidget:GetParent() ~= self.WidgetBP.Slot_Play then
    return
  end
  _SP.UIUtil.RemoveChildFromPanel(self.WidgetBP.Slot_Play, OldWidget, OldControllerID)
end

return c_UMG_DetectiveGuideUI_CharacterGuideBook
