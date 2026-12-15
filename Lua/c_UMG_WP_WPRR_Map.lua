local c_UMG_WP_WPRR_Map = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRR_Map:OnConstruct()
  self.bCtrlPressed = false
end

function c_UMG_WP_WPRR_Map:OnInitialize()
  self.MapView = self.WidgetBP.UMG_MapView
  self.WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  self.MapID = self.WorldRegion:GetCurrentWorldID()
  self.bNeedSetOffSet = true
  self.roleManager = self:GetOtherSubModule("RoleManager")
  self.MapDataSubModule = self:GetOtherSubModule("MapSubModule")
  self.MapSubModule = self:GetOtherSubModule("WantedMap")
  self.MapUIModule = self:GetOtherSubModule("MapUISubModule")
  self.MapUISys = self.MapUIModule:GetSubModuleSystem("MapUI")
  self.BigMapSys = self.ParentSubModule.SubSystems.BigMap
  if self.MapSubModule then
    self.MapSys = self.MapSubModule.SubSystems.WantedMap
    self.MapViewMgr = self.MapUISys:CreateMapViewMgr(self.MapID, _SP.DataManager.DataEnumTypeConfig.MapType.BigMap, self.MapView)
    self.MapViewMgr:SetTagParent(self.WidgetBP.CanvasPanel_TagPool)
    self.MapViewMgr:SetTrackTagParent(self.WidgetBP.CanvasPanel_TrackTagPool)
    self.BigMapSys:SetMapViewMgr(self.MapViewMgr)
    self:UpdateViewSize()
  end
  self.BindID_BigMapActive = self.BigMapSys.BigMapActive:Register(self, self.OnBigMapActive)
  self.TouchEventBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedStart, self, self.OnTouchStarted)
  self.TouchEventBindID2 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedMove, self, self.OnTouchMoved)
  self.TouchEventBindID3 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedEnd, self, self.OnTouchEnded)
  self.MouseWheelBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(self.WidgetBP.TouchEventWidget.OnWheelEvent, self, self.OnMouseWheel)
  self.PointerBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Pointer.Button_Track.OnClicked, self, self.PointerOnClick)
end

function c_UMG_WP_WPRR_Map:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEventBindID1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEventBindID2)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEventBindID3)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.PointerBindID)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.MouseWheelBindID1)
  if self.BindID_BigMapActive then
    self.BigMapSys.BigMapActive:UnRegister(self.BindID_BigMapActive)
    self.BindID_BigMapActive = nil
  end
  if self.Bind_ID_DebugCtrlKey then
    self.MapDataSubModule.Delegate_DebugCtrlClick:UnRegister(self.Bind_ID_DebugCtrlKey)
    self.Bind_ID_DebugCtrlKey = nil
  end
  if self.DebugCtrlPressedHandle then
    self.InputSystem:UnBindLogicKeyEvent(self.DebugCtrlPressedHandle)
    self.DebugCtrlPressedHandle = nil
  end
  if self.DebugCtrlReleasedHandle then
    self.InputSystem:UnBindLogicKeyEvent(self.DebugCtrlReleasedHandle)
    self.DebugCtrlReleasedHandle = nil
  end
  if self.BindID_BigMapUpdate then
    self.BigMapSys.BigMapUpdate:UnRegister(self.BindID_BigMapUpdate)
    self.BindID_BigMapUpdate = nil
  end
end

function c_UMG_WP_WPRR_Map:OnShow()
  self.Bind_ID_DebugCtrlKey = self.MapDataSubModule.Delegate_DebugCtrlClick:Register(self, self.TryRegDebugCtrlKey)
  self:TryRegDebugCtrlKey()
  local MapStatus = self.MapViewMgr.MapStatus
  self:UpdateStartingPoint()
  local Transform = self.roleManager:GetCharacterTransform()
  self.RolePosition = Transform.translation
  local RoleRotator = Transform.Rotation:ToRotator()
  self.WidgetBP.Pointer.Pointer:SetRenderTransformAngle(RoleRotator.Yaw + 90)
  if self.InputSystem ~= nil then
    local inputAction = _SP.DataManager.DataEnumTypeConfig.InputAction
    self.InputSystem:BindInputStateAndInputActionForOtherSystem(inputAction.CloseMap, true, self, self.CloseBigMap)
  end
end

function c_UMG_WP_WPRR_Map:OnHidden()
  self.BigMapSys:ClearCurrentSelectTags()
  if self.InputSystem ~= nil then
    local inputAction = _SP.DataManager.DataEnumTypeConfig.InputAction
    self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(inputAction.CloseMap, true, self)
  end
end

function c_UMG_WP_WPRR_Map:CloseBigMap()
  self:CloseWidget()
end

function c_UMG_WP_WPRR_Map:PointerOnClick()
  self.MapViewMgr.MapTileMgr:MoveToCenterPos(self.RolePosition.X, self.RolePosition.Y, self.ViewSize, self.ViewPos, true)
end

function c_UMG_WP_WPRR_Map:OnBigMapActive(WaitingList)
  if self.MapViewMgr then
    local WaitHandle = WaitingList:RegisterWaitingList("BigMapActive")
    self.MapViewMgr:SetWaitingHandle(WaitHandle)
    self.MapDataSubModule:BuildBigMapSystemData()
    if self.MapViewMgr and self.ParentSubModule.JumpWorldID and self.ParentSubModule.JumpTagType and self.ParentSubModule.JumpTagID then
      local TagData = self.MapSystem:GetTagData(self.ParentSubModule.JumpWorldID, self.ParentSubModule.JumpTagType, self.ParentSubModule.JumpTagID)
      if TagData then
        self.MapViewMgr.MapTileMgr:MoveToCenterPos(TagData.WorldLocation.X, TagData.WorldLocation.Y, self.ViewSize, self.ViewPos)
        self.MapViewMgr:Refresh(0.01, self.ViewPos, self.ViewSize)
        self.bNeedSetOffSet = false
      end
      self.NeedJump = true
    else
    end
  end
  self.BindID_BigMapUpdate = self.BigMapSys.BigMapUpdate:Register(self, self.BigMapUpdate)
end

function c_UMG_WP_WPRR_Map:BigMapUpdate(DeltaTime)
  if not self.roleManager then
    return
  end
  self:UpdateViewSize()
  local Transform = self.roleManager:GetCharacterTransform()
  self.RolePosition = Transform.translation
  if self.bNeedSetOffSet then
    self.MapViewMgr.MapTileMgr:MoveToCenterPos(self.RolePosition.X, self.RolePosition.Y, self.ViewSize, self.ViewPos)
    self.bNeedSetOffSet = false
  end
  if self.MapViewMgr then
    self.MapViewMgr:RefreshMapView(DeltaTime)
    self.MapViewMgr:Refresh(DeltaTime, self.ViewPos, self.ViewSize)
    self:UpdatePointer(self.RolePosition)
    self:UpdateStartingPoint()
  end
end

function c_UMG_WP_WPRR_Map:UpdateStartingPoint()
  local Pos, Rot = self.MapSubModule:GetStartPointMapPosAndAngle(self.MapViewMgr.MapStatus)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_WP_WPRR_Map_Startingpoint)
  Slot:SetPosition(Pos)
  self.WidgetBP.UMG_WP_WPRR_Map_Startingpoint:SetRenderTransformAngle(Rot)
end

function c_UMG_WP_WPRR_Map:UpdatePointer(Position)
  if self.MapViewMgr then
    local tagWidget = self.WidgetBP.Pointer
    local InEllipse, Offset, TargetAngle = self.MapView:CalcRectIndicator(Position)
    if InEllipse then
      tagWidget.Panel_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
      tagWidget.Panel_Track:SetVisibility(UE.ESlateVisibility.Collapsed)
      tagWidget.Button_Track:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      tagWidget.Panel_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      tagWidget.Panel_Track:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      tagWidget.Button_Track:SetVisibility(UE.ESlateVisibility.Visible)
    end
    local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(tagWidget)
    Slot:SetPosition(Offset)
    tagWidget.Panel_Track:SetRenderTransformAngle(TargetAngle - 90)
  end
end

function c_UMG_WP_WPRR_Map:UpdateViewSize()
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld())
  local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  self.ViewSize = ViewportSize / ViewportScale
  self.ViewPos = self.ViewSize / 2
  if self.MapViewMgr then
    self.MapViewMgr.ViewSize = self.ViewSize
    self.MapView:SetSpecifyMapWidgetSize(self.ViewSize)
  end
end

function c_UMG_WP_WPRR_Map:OnTouchStarted(DelegateID, TouchInfo, TouchPos)
  if self.MapView:IsInTween() then
    return
  end
  local Geometry = self.MapView.Frame:GetTickSpaceGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, TouchPos) then
    return
  end
  self.MapView.CanDrag = true
  return
end

function c_UMG_WP_WPRR_Map:OnTouchMoved(DelegateID, TouchInfo, TouchPos)
  if not self.MapView.CanDrag then
    return
  end
  local Geometry = self.MapView.Frame:GetTickSpaceGeometry()
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.CurrentStayPos)
  local LocalLastPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.LastStayPos)
  local MouseOffset = LocalPos - LocalLastPos
  local LocalSize = self.MapView.MapImageOriginSize
  local Delta = MouseOffset / LocalSize
  self.MapView:DoMove(Delta)
  return
end

function c_UMG_WP_WPRR_Map:OnTouchEnded(DelegateID, TouchInfo, TouchPos)
  if self.bCtrlPressed then
    self:DebugCheckNeedTeleport(TouchPos)
  end
  if self.MapView:IsInTween() then
    return
  end
  if not self.MapView.CanDrag then
    return
  end
  self.MapView.CanDrag = false
  return
end

function c_UMG_WP_WPRR_Map:OnMouseWheel(DelegateID, KeyName, WheelValue, MousePosition)
  if self.MapView:IsInTween() then
    return
  end
  if WheelValue > 0 then
  else
  end
  local Geometry = self.MapView.Frame:GetTickSpaceGeometry()
  local IsUnder = UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, MousePosition)
  if not IsUnder then
    return
  end
  local LocalSize = self.MapView.MapImageOriginSize
  local LocalMousePos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, MousePosition)
  local Location = LocalMousePos / LocalSize
  self.MapView:DoZoomInOut(WheelValue, Location)
  self:UpdateZoom()
  return
end

function c_UMG_WP_WPRR_Map:UpdateZoom(TargetAlpha)
  local Alpha = TargetAlpha or self.MapView:GetAlpha()
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Zoom", Alpha)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Zoom0", Alpha)
end

function c_UMG_WP_WPRR_Map:CloseWidget()
  local WantedPosterViewBuild = self:GetOtherSubModule("WantedPosterViewBuild")
  local ViewBuildEntry = WantedPosterViewBuild:GetSubModuleSystem("ViewBuildEntry")
  ViewBuildEntry:TryExitSystem()
end

function c_UMG_WP_WPRR_Map:DebugCheckNeedTeleport(TouchPos)
  if not self.MapDataSubModule or not self.MapDataSubModule.bDebugCtrlClick then
    return
  end
  if not self.bCtrlPressed then
    return
  end
  if not self.roleManager then
    _SP.Logger.LogError("c_UMG_WP_WPRR_Map:DebugCheckNeedTeleport roleManager is nil")
    return
  end
  local Geometry = self.MapView.Frame:GetTickSpaceGeometry()
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchPos)
  local X, Y = self.MapViewMgr.MapStatus:PosMapToWorld(LocalPos.X, LocalPos.Y)
  local WorldPos = UE.FVector(X, Y, 0)
  local Start = UE.FVector(X, Y, 10000000)
  local End = UE.FVector(X, Y, -10000000)
  local OK, HitRes = UE.UKismetSystemLibrary.LineTraceSingle(_SP.GetWorld(), Start, End, UE.ECollisionChannel.ECC_WorldStatic, false)
  if OK then
    WorldPos.Z = HitRes.Location.Z
  end
  local CurTransform = self.roleManager:GetCharacterTransform()
  local Transform = _SP.TypeConversion.NewTransform(_SP.TypeConversion.toLuaVector(WorldPos), _SP.TypeConversion.toLuaRotator(CurTransform.Rotation:ToRotator()))
  local TransmitSystem = self.WorldRegion:GetSubModuleSystem("TransmitSystem")
  if TransmitSystem then
    TransmitSystem:DebugTransmit(Transform)
  end
  _SP.Logger.LogFormat("c_UMG_BigMap_Main:DebugCheckNeedTeleport TargetPos: %s", tostring(WorldPos))
end

function c_UMG_WP_WPRR_Map:TryRegDebugCtrlKey()
  if not self.MapDataSubModule or not self.MapDataSubModule.bDebugCtrlClick then
    return
  end
  if not self.DebugCtrlPressedHandle then
    self.DebugCtrlPressedHandle = self.InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.UISystem, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_LeftCtrl, UE.ESPInputTriggerType.Pressed, self, self.OnCtrlKeyPressed)
  end
  if not self.DebugCtrlReleasedHandle then
    self.DebugCtrlReleasedHandle = self.InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.UISystem, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_LeftCtrl, UE.ESPInputTriggerType.Released, self, self.OnCtrlKeyReleased)
  end
end

function c_UMG_WP_WPRR_Map:OnCtrlKeyPressed()
  self.bCtrlPressed = true
  _SP.Logger.Log("c_UMG_BigMap_Main:OnCtrlKeyPressed")
end

function c_UMG_WP_WPRR_Map:OnCtrlKeyReleased()
  self.bCtrlPressed = false
  _SP.Logger.Log("c_UMG_BigMap_Main:OnCtrlKeyReleased")
end

function c_UMG_WP_WPRR_Map:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
    return self:OnGamepadLS(UIInputEvent.AxisValue)
  end
  return false
end

function c_UMG_WP_WPRR_Map:OnGamepadLS(MoveVec)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return false
  end
  if self.MapView == nil or nil == self.MapSys or nil == self.MapSys.GamepadFocusSpeed or nil == self.MapView.MapImageOriginSize then
    return false
  end
  self.MapView:DoMove(UE.FVector2D(-MoveVec.X, MoveVec.Y) * self.MapSys.GamepadFocusSpeed / self.MapView.MapImageOriginSize)
  return true
end

return c_UMG_WP_WPRR_Map
