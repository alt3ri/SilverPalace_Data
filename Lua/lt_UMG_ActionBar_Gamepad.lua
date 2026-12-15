local UIActionBarGamepadStyle = _SP.MakeClass("Global/GlobalSystem/UIManager/ActionBar/lt_ActionBar_StyleBase")

function UIActionBarGamepadStyle:OnInit()
  self.ActionWidget = self.ManagerSystem:GetDefaultActionBarWidget()
  if not self.ActionWidget or not self.ActionWidget.InputPrompt_List then
    return
  end
  if self.OnEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle)
    self.OnEntryInitializedHandle = nil
  end
  self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.ActionWidget.InputPrompt_List.BP_OnEntryInitialized, self, self.OnUMGInputPromptTextInitialized)
  self:InitializeEntryList_Base(self.ActionWidget.InputPrompt_List)
end

function UIActionBarGamepadStyle:OnUnInit()
  if self.OnEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle)
    self.OnEntryInitializedHandle = nil
  end
  self.ActionWidget = nil
  self.EntryList = nil
end

function UIActionBarGamepadStyle:UpdateVisibility()
  if self.ActionWidget then
    local Visibility = self:ShouldShow_Base() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    if self.ActionWidget:GetVisibility() ~= Visibility then
      self.ActionWidget:SetVisibility(Visibility)
    end
  end
end

return UIActionBarGamepadStyle
