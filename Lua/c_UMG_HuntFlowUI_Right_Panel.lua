local c_UMG_HuntFlowUI_Right_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntFlowUI_Right_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Entrance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.RightPanelSystem = self:GetSubModuleSystem("RightPanelSystem")
  if not self.RightPanelSystem then
    _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel:OnInitialize RightPanelSystem is nil")
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel:OnInitialize PopupModule is nil")
    return
  end
  self.PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
  if not self.PopupSystem then
    _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel:OnInitialize PopupSystem is nil")
    return
  end
  self.IsNeedScrollBar = false
  self.BindScrollBarChanged = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DetectiveNotebookSlot.ScrollBox.OnScrollBarVisibilityChanged, self, self.OnScrollBarVisibilityChanged)
  self:SetWidgetLuaBindingValue("Image_Icon_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Collapsed)
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_HuntFlowUI_Right_Panel:OnInputDeviceChanged(DeviceType)
  if self.HuntNodeDetail then
    self.HuntNodeDetail:ShowDeviceKey()
  end
end

function c_UMG_HuntFlowUI_Right_Panel:OnScrollBarVisibilityChanged()
  local TempVal = self.WidgetBP.DetectiveNotebookSlot.ScrollBox:GetViewFraction()
  self.IsNeedScrollBar = 1 ~= TempVal
end

function c_UMG_HuntFlowUI_Right_Panel:OnUnInitialize()
  self.RightPanelSystem = nil
  if self.HuntNodeDetail then
    self.HuntNodeDetail:OnDestroy()
    self.HuntNodeDetail = nil
  end
  self.PopupSystem = nil
  if self.BindScrollBarChanged then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindScrollBarChanged)
    self.BindScrollBarChanged = nil
  end
  self.IsNeedScrollBar = nil
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
end

function c_UMG_HuntFlowUI_Right_Panel:Common_In_OnAnimationEnd()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.IsNeedScrollBar and 0 or 1, true)
end

function c_UMG_HuntFlowUI_Right_Panel:OnShow()
end

function c_UMG_HuntFlowUI_Right_Panel:OnHidden()
end

function c_UMG_HuntFlowUI_Right_Panel:OnLoadData(NodeID)
  if not self.HuntNodeDetail then
    self.HuntNodeDetail = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/HuntNodeDetail/lt_Common_HuntNodeDetail").New(self.ParentSubModule, self.WidgetBP.DetectiveNotebookSlot)
  end
  local Cfg, Type = self.RightPanelSystem:JudgeNodeIDType(NodeID)
  if not Cfg or 0 == Type then
    _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel:OnLoadData Cfg is nil")
    return
  end
  if self.HuntNodeDetail and self.HuntNodeDetail.OpenNodeDetail then
    self.HuntNodeDetail:OpenNodeDetail(NodeID, Type)
  else
    _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel:OnLoadData error")
  end
  if 2 == Type then
    local NameID = Cfg.CardNameID or 0
    self:SetWidgetLuaBindingLocalizedText("TextBlock_Name_Text", NameID)
    self:SetWidgetLuaBindingValue("HorizontalBox_Entrance_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("LimitedText_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self.DisplayData = self.RightPanelSystem:BuildDisplayDataByNodeID(NodeID)
  if not self.DisplayData then
    _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel:OnShow DisplayData is nil")
    return
  end
  local NodeNameID = self.DisplayData.NodeNameID
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Name_Text", NodeNameID)
  local IsBoss = self.DisplayData.IsBossNode
  if IsBoss then
    local IsBossUnlock, IsBossCompleted = self.RightPanelSystem:GetBossStageState()
    self:SetWidgetLuaBindingValue("HorizontalBox_Entrance_Visibility", not (not IsBossUnlock or IsBossCompleted) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("LimitedText_Visibility", IsBossUnlock and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("LimitedText_Text_Limited_Text", 1831100038)
  else
    local IsOpen = self.RightPanelSystem:IsDisplayTrackBtn(NodeID)
    self:SetWidgetLuaBindingValue("HorizontalBox_Entrance_Visibility", IsOpen and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("LimitedText_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:UpdateButtonText()
end

function c_UMG_HuntFlowUI_Right_Panel:UpdateButtonText()
  local CurHuntTrackNodeID = self.DisplayData.CurHuntTrackNodeID
  local NodeID = self.DisplayData.NodeID
  if CurHuntTrackNodeID == NodeID then
    self:SetWidgetLuaBindingLocalizedText("Btn_Left_Text_Info_Text", 1831100029)
  else
    self:SetWidgetLuaBindingLocalizedText("Btn_Left_Text_Info_Text", 1831100028)
  end
end

function c_UMG_HuntFlowUI_Right_Panel:BindEvent_Btn_Close_ButtonClickedEvent()
  self.RightPanelSystem:CloseRightPanel()
end

function c_UMG_HuntFlowUI_Right_Panel:BindEvent_Btn_FullClose_OnClicked()
  self.RightPanelSystem:CloseRightPanel()
end

function c_UMG_HuntFlowUI_Right_Panel:BindEvent_Btn_Left_ButtonClickedEvent()
  local NodeID = self.DisplayData.NodeID
  local CurTrackNodeID = self.DisplayData.CurHuntTrackNodeID
  if NodeID == CurTrackNodeID then
    self:ChangeTrackNode(NodeID, nil)
    return
  end
  if 0 ~= CurTrackNodeID then
    self:OpenTrackConfirmPopup(NodeID)
    return
  end
  self:ChangeTrackNode(nil, NodeID)
end

function c_UMG_HuntFlowUI_Right_Panel:ChangeTrackNode(RemoveNodeID, AddNodeID)
  self.RightPanelSystem:ChangeTrackNode(RemoveNodeID, AddNodeID)
  if RemoveNodeID and not AddNodeID then
    self.DisplayData.CurHuntTrackNodeID = 0
  end
  self:UpdateButtonText()
  if AddNodeID then
    self.RightPanelSystem:CloseRightPanel()
  end
end

function c_UMG_HuntFlowUI_Right_Panel:OpenTrackConfirmPopup(NodeID)
  self.PopupSystem:OnOpenDialog({
    content = self:GetLocalizedText(1831100024),
    confirmCallBack = self.OnTrackConfirm,
    luaObject = self
  })
end

function c_UMG_HuntFlowUI_Right_Panel:OnTrackConfirm()
  local NodeID = self.DisplayData.NodeID
  local CurHuntTrackNodeID = self.DisplayData.CurHuntTrackNodeID
  if 0 ~= NodeID then
    self:ChangeTrackNode(CurHuntTrackNodeID, NodeID)
  end
end

function c_UMG_HuntFlowUI_Right_Panel:GetLocalizedText(TextID)
  if nil == TextID or 0 == TextID or "" == TextID then
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
end

function c_UMG_HuntFlowUI_Right_Panel:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  _SP.Logger.Log("[c_UMG_HuntFlowUI_Right_Panel] OnKeyHappened_UIManager")
  if false == bIsTrigger then
    return false
  end
  if not self.HuntNodeDetail then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    self.HuntNodeDetail:OnClickItem(nil, 1)
    return true
  end
  return false
end

return c_UMG_HuntFlowUI_Right_Panel
