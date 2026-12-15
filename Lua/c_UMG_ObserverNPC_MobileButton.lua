local c_UMG_ObserverNPC_MobileButton = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ObserverNPC_MobileButton:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_LeftButton_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GenericTouchWidget_LT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_RightButton_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GenericTouchWidget_RT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Zoom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Zoom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Overlay_LeftButton_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Overlay_RightButton_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Overlay_Zoom_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.GenericTouchWidget_LT_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.GenericTouchWidget_RT_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.bIsOpen = false
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
  self.CaseInspectInputSystem = self:GetSubModuleSystem("CaseInspectInput")
  self.OneUIStateChangeHandle = self.InspectItemUISystem.OnUIStateChangeMultiDelegate:Register(self, self.OnUIStateChange)
  self.OnHideUIHandle = self.InspectItemUISystem:RegisterOnHideUIMultiDelegate(self, self.OnHideUI)
  self.ECaseInspectInputEnum = self.ParentSubModule.SubModuleConfig.ECaseInspectInputEnum
  self.bPressZoomButton = false
end

function c_UMG_ObserverNPC_MobileButton:OnUnInitialize()
  self.InspectItemUISystem.OnUIStateChangeMultiDelegate:UnRegister(self.OneUIStateChangeHandle)
  if self.OnHideUIHandle then
    self.InspectItemUISystem:UnRegisterOnHideUIMultiDelegate(self.OnHideUIHandle)
    self.OnHideUIHandle = nil
  end
end

function c_UMG_ObserverNPC_MobileButton:OnShow()
  self:CheckOpenHandle()
  self:InitToolBtn()
end

function c_UMG_ObserverNPC_MobileButton:OnHidden()
  self.WidgetBinding.GenericTouchWidget_LT_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.GenericTouchWidget_RT_Visibility = UE.ESlateVisibility.Collapsed
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if MobileOperationModule then
    MobileOperationModule:CloseMoveHandle()
  end
  if self.bPressZoomButton then
    self.CaseInspectInputSystem:TryReleaseZoomButton()
    self.bPressZoomButton = false
  end
end

function c_UMG_ObserverNPC_MobileButton:InitToolBtn()
  local ToolBtn = self.ViewModel:GetWidgetLuaObject("UMG_BW_IIUI_Searchlight_Btn")
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Overlay_Tool, self.WidgetBP, self.ControllerID, ToolBtn.WidgetBP, ToolBtn.ControllerID)
end

function c_UMG_ObserverNPC_MobileButton:SetToolBtnShow(bShow)
  if bShow then
    self.ViewModel:OpenWidget("UMG_BW_IIUI_Searchlight_Btn")
  else
    self.ViewModel:CloseWidget("UMG_BW_IIUI_Searchlight_Btn")
  end
end

function c_UMG_ObserverNPC_MobileButton:OnUIStateChange(UIState)
  if UIState == self.InspectItemUISystem.SubModuleConfig.CaseInspectState.ObserveNPC or UIState == self.InspectItemUISystem.SubModuleConfig.CaseInspectState.Enjoyment or UIState == self.InspectItemUISystem.SubModuleConfig.CaseInspectState.InvestigateScene then
    self.bIsOpen = true
    self.ViewModel:OpenWidget(self.WidgetName)
  else
    self.bIsOpen = false
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_ObserverNPC_MobileButton:OnHideUI(bIsHideUI)
  if bIsHideUI then
    if self.bIsOpen then
      self.ViewModel:CloseWidget(self.WidgetName)
    end
  elseif self.bIsOpen then
    self.ViewModel:OpenWidget(self.WidgetName)
  end
end

function c_UMG_ObserverNPC_MobileButton:CheckOpenHandle()
  self.WidgetBinding.Overlay_LeftButton_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Overlay_RightButton_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Overlay_Zoom_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.GenericTouchWidget_LT_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.GenericTouchWidget_RT_Visibility = UE.ESlateVisibility.Collapsed
  local CurUIState = self.InspectItemUISystem:GetCurUIState()
  local InputMap = self.ParentSubModule.SubModuleConfig.CaseInspectStateInputMap[CurUIState]
  if not InputMap then
    return
  end
  local CurCameraMode = self.InspectItemUISystem:GetCurCameraMode()
  if InputMap[self.ECaseInspectInputEnum.PrevCamera] or InputMap[self.ECaseInspectInputEnum.NextCamera] or InputMap[self.ECaseInspectInputEnum.MoveCamera] or InputMap[self.ECaseInspectInputEnum.MoveCameraInViewport] then
    if CurCameraMode and CurCameraMode == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.CylinderCamera or CurUIState == self.ParentSubModule.SubModuleConfig.CaseInspectState.InvestigateScene then
      local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
      if MobileOperationModule then
        MobileOperationModule:OpenMoveHandle()
      end
    elseif CurCameraMode and CurCameraMode == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera then
      self.WidgetBinding.Overlay_LeftButton_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Overlay_RightButton_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.GenericTouchWidget_LT_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.GenericTouchWidget_RT_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
  end
  if InputMap[self.ECaseInspectInputEnum.ZoomCamera] then
    self.WidgetBinding.Overlay_Zoom_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
end

function c_UMG_ObserverNPC_MobileButton:BindEvent_Button_Zoom_OnPressed()
  if not self.bPressZoomButton then
    self.CaseInspectInputSystem:TryPressZoomButton()
    self.bPressZoomButton = true
  end
end

function c_UMG_ObserverNPC_MobileButton:BindEvent_Button_Zoom_OnReleased()
  if self.bPressZoomButton then
    self.CaseInspectInputSystem:TryReleaseZoomButton()
    self.bPressZoomButton = false
  end
end

return c_UMG_ObserverNPC_MobileButton
