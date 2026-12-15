local c_UMG_BW_IIUI_PureEnjoyment = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_PureEnjoyment:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TopButtonList_HorizontalBox_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_RichText_Skip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_RichText_Visibility_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_RichText_Visibility_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_Btn_Close_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.WidgetBinding.TopButtonList_HorizontalBox_Skip_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.TopButtonList_RichText_Skip_Text = ""
  self.WidgetBinding.TopButtonList_RichText_Visibility_Text = ""
  self.WidgetBinding.TopButtonList_RichText_Visibility_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.TopButtonList_Btn_Close_Wgs_Function_ActiveWidgetIndex = 1
  self.WidgetBinding.TopButtonList_Btn_Close_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("TopButtonList_RichText_Skip_Text", 1080100011)
  self:SetWidgetLuaBindingLocalizedText("TopButtonList_RichText_Visibility_Text", 1080100010)
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
  self.CaseInspectInputSystem = self:GetSubModuleSystem("CaseInspectInput")
end

function c_UMG_BW_IIUI_PureEnjoyment:OnUnInitialize()
end

function c_UMG_BW_IIUI_PureEnjoyment:OnShow()
  self:AddOperation()
end

function c_UMG_BW_IIUI_PureEnjoyment:OnHidden()
  self:RemoveOperation()
end

function c_UMG_BW_IIUI_PureEnjoyment:Open()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_BW_IIUI_PureEnjoyment:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BW_IIUI_PureEnjoyment:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_IIUI_PureEnjoyment:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationList_Keyboard, OperationList_Gamepad = self.CaseInspectInputSystem:GetOperationTipList()
  OperationList_Gamepad[#OperationList_Gamepad + 1] = {DescID = 1080100027}
  Controller:SetOperationOnKeyboard(OperationList_Keyboard)
  Controller:SetOperationOnGamepad(OperationList_Gamepad)
end

function c_UMG_BW_IIUI_PureEnjoyment:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_BW_IIUI_PureEnjoyment:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if self.CaseInspectInputSystem:CheckInput(bIsTrigger, UIInputEvent.InputLogicKey, 0, 0, UIInputEvent.AxisValue, UIInputEvent.NavInputKey) then
    return true
  end
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 1 == CurrentInputDevice and bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      self:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
      return true
    end
  elseif 2 == CurrentInputDevice and not bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      self:BindEvent_TopButtonList_Button_ShowUI_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
      return true
    end
  elseif 2 == CurrentInputDevice and bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      _SP.AudioUtil.PlayAudioAt2DSync(14005)
      return true
    end
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B and self.WidgetBinding.TopButtonList_Btn_Close_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
      _SP.AudioUtil.PlayAudioAt2DSync(14012)
      return true
    end
  end
  return false
end

function c_UMG_BW_IIUI_PureEnjoyment:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
  if self.TransitionID then
    return
  end
  self.TransitionID = _SP.UIManager:StartTransition(_SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.BlackBoard, 0.5, "c_UMG_BW_IIUI_PureEnjoyment:OnClose")
  if self.TransitionID then
    _SP.UIManager:SetTransitionDelegate(self.TransitionID, self, self.OnCloseFadeInComplete, nil)
  else
    self:OnCloseFadeInComplete()
  end
end

function c_UMG_BW_IIUI_PureEnjoyment:OnCloseFadeInComplete()
  if self.TransitionID then
    _SP.UIManager:EndTransition(self.TransitionID, nil, "c_UMG_BW_IIUI_PureEnjoyment:OnCloseFadeInFinished")
    self.TransitionID = nil
  end
  self.InspectItemUISystem:TryExitEnjoymentMode()
end

function c_UMG_BW_IIUI_PureEnjoyment:BindEvent_TopButtonList_Button_ShowUI_OnClicked()
  self.InspectItemUISystem:HideUI()
end

function c_UMG_BW_IIUI_PureEnjoyment:TryExitPopup()
  self.InspectItemUISystem:TryExitEnjoymentMode()
end

function c_UMG_BW_IIUI_PureEnjoyment:CloseExitPopup()
end

return c_UMG_BW_IIUI_PureEnjoyment
