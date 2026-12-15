local UIActionBarGamepadPopupStyle = _SP.MakeClass("Global/GlobalSystem/UIManager/ActionBar/lt_ActionBar_StyleBase")

function UIActionBarGamepadPopupStyle:OnInit()
  self.ManagerSystem:CreatePopupActionBarWidget(self)
end

function UIActionBarGamepadPopupStyle:OnPopupWidgetCreated(PopupWidget)
  self.PopupWidget = PopupWidget
  self:_SetupPopupWidget()
end

function UIActionBarGamepadPopupStyle:_SetupPopupWidget()
  if not self.PopupWidget or not self.PopupWidget.InputPrompt_List then
    return
  end
  if self.OnEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle)
    self.OnEntryInitializedHandle = nil
  end
  self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.PopupWidget.InputPrompt_List.BP_OnEntryInitialized, self, self.OnUMGInputPromptTextInitialized)
  self:_AddToSlotWidget()
  self:InitializeEntryList_Base(self.PopupWidget.InputPrompt_List)
end

function UIActionBarGamepadPopupStyle:OnUnInit()
  self:_RemoveFromSlotWidget()
  if self.OnEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle)
    self.OnEntryInitializedHandle = nil
  end
  self.ManagerSystem:DestroyPopupActionBarWidget(self)
  self.SlotWidget = nil
  self.PopupWidget = nil
  self.EntryList = nil
end

function UIActionBarGamepadPopupStyle:SetSlotWidget(SlotWidget)
  if not SlotWidget then
    return
  end
  self.SlotWidget = SlotWidget
  self:_AddToSlotWidget()
end

function UIActionBarGamepadPopupStyle:UpdateVisibility()
  if self.PopupWidget then
    local Visibility = self:ShouldShow_Base() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    if self.PopupWidget:GetVisibility() ~= Visibility then
      self.PopupWidget:SetVisibility(Visibility)
    end
  end
end

function UIActionBarGamepadPopupStyle:_AddToSlotWidget()
  if self.PopupWidget and self.SlotWidget and self.SlotWidget.AddChild then
    self.SlotWidget:AddChild(self.PopupWidget)
  end
end

function UIActionBarGamepadPopupStyle:_RemoveFromSlotWidget()
  if self.PopupWidget and self.PopupWidget:IsValid() then
    if self.SlotWidget and self.SlotWidget:IsValid() and self.SlotWidget.RemoveChild then
      self.SlotWidget:RemoveChild(self.PopupWidget)
    end
    self.PopupWidget:RemoveFromParent()
  end
end

return UIActionBarGamepadPopupStyle
