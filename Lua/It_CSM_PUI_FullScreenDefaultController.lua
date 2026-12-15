local It_CSM_PUI_FullScreenDefaultController = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/OperationTip/lt_CSM_PUI_OperationUIControllerBase")

function It_CSM_PUI_FullScreenDefaultController:OnConstruct_Extend()
  self.UniFallView_Keyboard = self.WidgetBP.Operation_Keyboard
  self.UniFallView_Gamepad = self.WidgetBP.Operation_Gamepad.UniFallView_OperateText
  if self.UniFallView_Keyboard then
    self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.UniFallView_Keyboard.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  end
  if self.UniFallView_Gamepad then
    self.OnEntryInitializedHandle_Gamepad = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.UniFallView_Gamepad.BP_OnEntryInitialized, self, self.OnEntryInitialized_Gamepad)
  end
  self.WidgetBP.Operation_Gamepad:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function It_CSM_PUI_FullScreenDefaultController:OnDestruct_Extend()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle_Gamepad)
end

function It_CSM_PUI_FullScreenDefaultController:UpdateOperationOnKeyboard()
  if self.UniFallView_Keyboard and self.OperationList_Keyboard then
    self.UniFallView_Keyboard:BP_ResetItems(#self.OperationList_Keyboard)
  end
end

function It_CSM_PUI_FullScreenDefaultController:UpdateOperationOnGamepad()
  if self.UniFallView_Gamepad and self.OperationList_Gamepad then
    self.UniFallView_Gamepad:BP_ResetItems(#self.OperationList_Gamepad)
    if 0 == #self.OperationList_Gamepad then
      self.WidgetBP.Operation_Gamepad:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.WidgetBP.Operation_Gamepad:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function It_CSM_PUI_FullScreenDefaultController:OnInputDeviceChanged(InputDeviceType)
  if 1 == InputDeviceType then
    self:UpdateOperationOnKeyboard()
    self.WidgetBP.WidgetSwitcher_Device:SetActiveWidgetIndex(0)
  elseif 2 == InputDeviceType then
    self:UpdateOperationOnGamepad()
    self.WidgetBP.WidgetSwitcher_Device:SetActiveWidgetIndex(1)
  else
    self.WidgetBP.WidgetSwitcher_Device:SetActiveWidgetIndex(2)
  end
end

function It_CSM_PUI_FullScreenDefaultController:OnEntryInitialized(DelegateID, DataIndex, Widget)
  local CurOperation = self.OperationList_Keyboard[DataIndex + 1]
  if not CurOperation or not CurOperation.DescID then
    return
  end
  if Widget.UMG_InputPrompt then
    Widget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local TransText = _SP.MultiLanguageManager:GetLanguageTransData(CurOperation.DescID)
  local Text, ActivePasterTypes = _SP.RichTextUtil.TryRichTextConversation(TransText)
  Widget.SPRichTextBlock_Content:SetText(Text)
end

function It_CSM_PUI_FullScreenDefaultController:OnEntryInitialized_Gamepad(DelegateID, DataIndex, Widget)
  local CurOperation = self.OperationList_Gamepad[DataIndex + 1]
  if not CurOperation or not CurOperation.DescID and not CurOperation.DescStr then
    return
  end
  local Text = ""
  if CurOperation.DescStr then
    Text = CurOperation.DescStr
  else
    local TransText = _SP.MultiLanguageManager:GetLanguageTransData(CurOperation.DescID)
    Text = _SP.RichTextUtil.TryRichTextConversation(TransText)
  end
  Widget.SPRichText_OperateText:SetText(Text)
end

return It_CSM_PUI_FullScreenDefaultController
