local c_UMG_GachaUI_Ceremony = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_Ceremony:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Ceremony_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Prompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_Prompt_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.Log("c_UMG_GachaUI_Ceremony:OnInitialize self.WidgetBP.DeltaYFactor %s", tostring(self.WidgetBP.DeltaYFactor))
  self.DeltaYFactor = self.WidgetBP.DeltaYFactor
  _SP.Logger.Log("c_UMG_GachaUI_Ceremony:OnInitialize self.WidgetBP.DeltaYFactor_Gamepad %s", tostring(self.WidgetBP.DeltaYFactor_Gamepad))
  self.DeltaYFactor_Gamepad = self.WidgetBP.DeltaYFactor_Gamepad
  self.DeltaYFactor_Gamepad = math.max(self.DeltaYFactor_Gamepad, 0.01)
  self.DeltaYFactor_Gamepad = math.min(self.DeltaYFactor_Gamepad, 0.99)
  self.OnDragDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface.OnDrag, self, self.OnDragging)
  self.OnDragStartDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface.OnStartExecute, self, self.OnDragStart)
  self:SetWidgetLuaBindingLocalizedText("Input_Prompt_1_WBPText", 1000001021)
end

function c_UMG_GachaUI_Ceremony:OnUnInitialize()
  if self.OnDragDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragDeleID)
    self.OnDragDeleID = nil
  end
  if self.OnDragStartDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragStartDeleID)
    self.OnDragStartDeleID = nil
  end
end

function c_UMG_GachaUI_Ceremony:OnShow()
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_GachaUI_Ceremony:OnHidden()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
end

function c_UMG_GachaUI_Ceremony:OnInputDeviceChanged(DeviceType)
  if 1 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("Txt_Ceremony_Text", 1972000013)
    self:SetWidgetLuaBindingLocalizedText("Input_Prompt_WBPText", 1000001451)
    self:SetWidgetLuaBindingValue("Input_Prompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Txt_Tips_Text", 1972000014)
  elseif 2 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("Txt_Ceremony_Text", 1972000016)
    self:SetWidgetLuaBindingLocalizedText("Input_Prompt_WBPText", 1000001008)
    self:SetWidgetLuaBindingValue("Input_Prompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Txt_Tips_Text", 1972000015)
  elseif 3 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("Txt_Ceremony_Text", 1972000013)
    self:SetWidgetLuaBindingValue("Input_Prompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("Txt_Tips_Text", 1972000014)
  end
end

function c_UMG_GachaUI_Ceremony:BindEvent_Btn_Ceremony_OnClicked()
  _SP.Logger.LogFormat("c_UMG_GachaUI_Ceremony:BindEvent_Btn_Ceremony_OnClicked")
  self.ParentSubModule:BroadcastCeremonyShootDelegate()
end

function c_UMG_GachaUI_Ceremony:Turn()
  _SP.Logger.LogFormat("c_UMG_GachaUI_Ceremony:Turn")
  self.ParentSubModule:BroadcastCeremonyTurnDelegate()
end

function c_UMG_GachaUI_Ceremony:OnDragStart(DelegateID, OffsetX, OffsetY, DragReason)
  _SP.Logger.LogFormat("c_UMG_GachaUI_Ceremony:OnDragStart OffsetX:%s OffsetY:%s", tostring(OffsetX), tostring(OffsetY))
  self._DeltaY = 0
  self._CanTurn = true
end

function c_UMG_GachaUI_Ceremony:OnDragging(DelegateID, OffsetX, OffsetY, DragReason)
  _SP.Logger.LogFormat("c_UMG_GachaUI_Ceremony:OnDragging OffsetX:%s OffsetY:%s", tostring(OffsetX), tostring(OffsetY))
  if not self._CanTurn then
    return
  end
  self._DeltaY = self._DeltaY + OffsetY
  _SP.Logger.LogFormat("c_UMG_GachaUI_Ceremony:OnDragging self._DeltaY:%s", tostring(self._DeltaY))
  if self._DeltaY >= 0 then
    return
  end
  if math.abs(self._DeltaY) > math.abs(self.DeltaYFactor * 50) then
    self:Turn()
    self._CanTurn = false
  end
end

function c_UMG_GachaUI_Ceremony:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space then
      self:BindEvent_Btn_Ceremony_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
      if UIInputEvent.AxisValue.Y >= self.DeltaYFactor_Gamepad then
        self:Turn()
      end
      return true
    end
  end
  return false
end

return c_UMG_GachaUI_Ceremony
