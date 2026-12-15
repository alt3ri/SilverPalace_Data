local c_UMG_BW_IIUI_CrosshairPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_CrosshairPanel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Crosshair_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Crosshair_SPRichTextBlock_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.UMG_Crosshair_Visibility = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingLocalizedText("UMG_Crosshair_SPRichTextBlock_Tip_Text", 1080100023)
  self.Crosshair_Lua = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/EntryController/lt_BW_IIUI_Controller_Crosshair").New(self.WidgetBP.UMG_Crosshair, self)
  self.CanvasSlot_Crosshair = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_Crosshair)
  self.CanvasSlot_HiddenCrosshair = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Image_HiddenCrosshair)
  local MaxX, MaxY = self:GetMaxSize()
  self.CanvasSlot_Crosshair:SetPosition(UE.FVector2D(MaxX / 2, MaxY / 2))
  self.CanvasSlot_HiddenCrosshair:SetPosition(UE.FVector2D(MaxX / 2, MaxY / 2))
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
  self.CaseInspectInputSystem = self:GetSubModuleSystem("CaseInspectInput")
  self.ToolSystem = self:GetSubModuleSystem("ToolSystem")
  self.OnAlternateLightOpenHandle = self.ToolSystem:RegisterAlternateLightOpenBroadcast(self, self.OnAlternateLightActiveChanged)
  self.OnAlternateLightCloseHandle = self.ToolSystem:RegisterAlternateLightCloseBroadcast(self, self.OnAlternateLightActiveChanged)
  self.ClueHoverInfoMap = {}
  self.OnHideUIHandle = self.InspectItemUISystem:RegisterOnHideUIMultiDelegate(self, self.OnHideUI)
  self.OnClueHoverStateChangeHandle = self.InspectItemUISystem:RegisterOnClueHoverStateChange(self, self.OnClueHoverStateChange)
  self.OnInputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.OneUIStateChangeHandle = self.InspectItemUISystem.OnUIStateChangeMultiDelegate:Register(self, self.OnUIStateChange)
  self.CurInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  self:OnInputDeviceChanged(self.CurInputDevice)
  self.SnapDistance = self.WidgetBP.SnapDistance or 100
  self.TweenTool = self:GetOtherSubModule("TweenTool")
  self.TweenToolRegisterID = self.TweenTool:RegisterTweenTool(self)
  self.Handle_ItemListChild = {}
  self.Handle_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Searchlight_List.UniFallView_Searchlight.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Handle_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Searchlight_List.UniFallView_Searchlight.BP_OnEntryReleased, self, self.ReleasedItemList)
end

function c_UMG_BW_IIUI_CrosshairPanel:OnUnInitialize()
  if self.Crosshair_Lua then
    self.Crosshair_Lua:OnDestruct()
    self.Crosshair_Lua = nil
  end
  if self.TweenTool then
    self.TweenTool:UnregisterTweenTool(self.TweenToolRegisterID)
    self.TweenTool = nil
  end
  if self.OnClueHoverStateChangeHandle then
    self.InspectItemUISystem:UnRegisterOnClueHoverStateChange(self.OnClueHoverStateChangeHandle)
    self.OnClueHoverStateChangeHandle = nil
  end
  if self.OnInputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnInputDeviceChangedHandle)
  end
  if self.OnHideUIHandle then
    self.InspectItemUISystem:UnRegisterOnHideUIMultiDelegate(self.OnHideUIHandle)
    self.OnHideUIHandle = nil
  end
  if self.OnAlternateLightOpenHandle then
    self.ToolSystem:UnregisterAlternateLightOpenBroadcast(self.OnAlternateLightOpenHandle)
    self.OnAlternateLightOpenHandle = nil
  end
  if self.OnAlternateLightCloseHandle then
    self.ToolSystem:UnregisterAlternateLightCloseBroadcast(self.OnAlternateLightCloseHandle)
    self.OnAlternateLightCloseHandle = nil
  end
  if self.Handle_ItemList then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Handle_ItemList)
    self.Handle_ItemList = nil
  end
  if self.Handle_ItemListReleased then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Handle_ItemListReleased)
    self.Handle_ItemListReleased = nil
  end
  self.InspectItemUISystem.OnUIStateChangeMultiDelegate:UnRegister(self.OneUIStateChangeHandle)
  _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(nil)
end

function c_UMG_BW_IIUI_CrosshairPanel:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self:InitToolListShow()
  self:UpdateJoystickShow()
  self:UpdateToolTitle()
end

function c_UMG_BW_IIUI_CrosshairPanel:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_BW_IIUI_CrosshairPanel:OnCoreTick(DeltaTime)
  if 2 == self.CurInputDevice and self.WidgetBinding.UMG_Crosshair_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    self:CheckCrosshairInClueArea()
    self:TrySnapToTrackPoint()
  end
end

function c_UMG_BW_IIUI_CrosshairPanel:InitToolListShow()
  self.WidgetBP.UMG_Searchlight_List:SetVisibility(UE.ESlateVisibility.Collapsed)
  local bLightEnable = self.ToolSystem:IsAlternateLightEnabled()
  if not bLightEnable then
    return
  end
  self.WidgetBP.UMG_Searchlight_List:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_Searchlight_List.UniFallView_Searchlight:BP_SetListItems(1)
end

function c_UMG_BW_IIUI_CrosshairPanel:OnAlternateLightActiveChanged()
  local Widget = self.WidgetBP.UMG_Searchlight_List.UniFallView_Searchlight:GetEntryWidgetFromItem(0)
  if Widget then
    Widget:StopAnimation(Widget.Select_In)
    Widget:StopAnimation(Widget.Select_Out)
    local bActive = self.ToolSystem:IsAlternateLightActive()
    if bActive then
      Widget:PlayAnimation(Widget.Select_In)
      Widget.SW_SearchLight:SetActiveWidgetIndex(0)
    else
      Widget:PlayAnimation(Widget.Select_Out)
      Widget.SW_SearchLight:SetActiveWidgetIndex(1)
    end
  end
  self:UpdateJoystickShow()
  self:UpdateToolTitle()
end

function c_UMG_BW_IIUI_CrosshairPanel:RefreshItemList(delegateID, itemIndex, Widget)
  itemIndex = itemIndex + 1
  if self.Handle_ItemListChild[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListChild[itemIndex])
  end
  self.Handle_ItemListChild[itemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClicked_ItemListChild, itemIndex)
  local bIsSelected = self.ToolSystem:IsAlternateLightActive()
  Widget.SW_SearchLight:SetActiveWidgetIndex(bIsSelected and 0 or 1)
  if bIsSelected then
    Widget:PlayAnimation(Widget.Select_In, Widget.Select_In:GetEndTime() - 0.02)
  else
    Widget:PlayAnimation(Widget.Select_Out, Widget.Select_Out:GetEndTime() - 0.02)
  end
  if 1 == self.CurInputDevice then
    Widget.UMG_InputPrompt.Txt_Key:SetText("<img id=\"E\"/>")
  elseif 2 == self.CurInputDevice then
    Widget.UMG_InputPrompt.Txt_Key:SetText("<img id=\"Gamepad_FaceButton_Top\"/>")
  end
  Widget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BW_IIUI_CrosshairPanel:UpdateInputPrompt()
  local Widget = self.WidgetBP.UMG_Searchlight_List.UniFallView_Searchlight:GetEntryWidgetFromItem(0)
  if not Widget then
    return
  end
  if 1 == self.CurInputDevice then
    Widget.UMG_InputPrompt.Txt_Key:SetText("<img id=\"E\"/>")
  elseif 2 == self.CurInputDevice then
    Widget.UMG_InputPrompt.Txt_Key:SetText("<img id=\"Gamepad_FaceButton_Top\"/>")
  end
end

function c_UMG_BW_IIUI_CrosshairPanel:ReleasedItemList(delegateID, itemIndex)
  local IndexNum = itemIndex
  if self.Handle_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListChild[IndexNum])
    self.Handle_ItemListChild[IndexNum] = nil
  end
end

function c_UMG_BW_IIUI_CrosshairPanel:OnClicked_ItemListChild(delegateID, ItemIndex)
  local bIsEnable = self.ToolSystem:IsAlternateLightEnabled()
  if not bIsEnable then
    return
  end
  local bIsActive = self.ToolSystem:IsAlternateLightActive()
  self.ToolSystem:SetAlternateLightActive(not bIsActive)
end

function c_UMG_BW_IIUI_CrosshairPanel:UpdateJoystickShow()
  local ObserverNPCController = self.ViewModel:GetWidgetLuaObject("UMG_ObserverNPC_MobileButton")
  if not ObserverNPCController then
    return
  end
  ObserverNPCController:SetToolBtnShow(false)
  local bIsActive = self.ToolSystem:IsAlternateLightActive()
  if not bIsActive then
    return
  end
  ObserverNPCController:SetToolBtnShow(true)
end

function c_UMG_BW_IIUI_CrosshairPanel:OnUIStateChange(UIState)
  if not self:TryShowCrosshair() then
    self.WidgetBinding.UMG_Crosshair_Visibility = UE.ESlateVisibility.Collapsed
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_BW_IIUI_CrosshairPanel:OnClueHoverStateChange(ClueID, bIsHover)
  if bIsHover then
    self.ClueHoverInfoMap[ClueID] = true
  elseif self.ClueHoverInfoMap[ClueID] then
    self.ClueHoverInfoMap[ClueID] = nil
  end
  local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if _SP.SPUtil.CountTableNum(self.ClueHoverInfoMap) > 0 then
    if 1 == CurrentInputDevice then
      _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(self.WidgetBP.UMG_EmptyCurosr)
      self.WidgetBP:SyncCrosshairToCursor(true)
      self.WidgetBinding.UMG_Crosshair_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
    self.Crosshair_Lua:OnHovered_CluePoint()
  else
    _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(nil)
    if 1 == CurrentInputDevice then
      self.WidgetBinding.UMG_Crosshair_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBP:SyncCrosshairToCursor(false)
    end
    self.Crosshair_Lua:OnUnhovered_CluePoint()
  end
end

function c_UMG_BW_IIUI_CrosshairPanel:OnInputDeviceChanged(InputDeviceType)
  self.CurInputDevice = InputDeviceType
  if 1 == InputDeviceType then
    self.WidgetBinding.UMG_Crosshair_Visibility = UE.ESlateVisibility.Collapsed
  elseif 2 == InputDeviceType then
    _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(nil)
    if self.bIsShow and self:TryShowCrosshair() then
      local MaxX, MaxY = self:GetMaxSize()
      self.CanvasSlot_Crosshair:SetPosition(UE.FVector2D(MaxX / 2, MaxY / 2))
    end
  end
  self:UpdateInputPrompt()
end

function c_UMG_BW_IIUI_CrosshairPanel:MoveHiddenToolCrosshair(AxisValue)
  local CurPosition = self.CanvasSlot_HiddenCrosshair:GetPosition()
  local MaxX, MaxY = self:GetMaxSize()
  local DesiredX = math.max(math.min(CurPosition.X + AxisValue.X, MaxX), 0)
  local DesiredY = math.max(math.min(CurPosition.Y + -AxisValue.Y, MaxY), 0)
  local DesiredPosition = UE.FVector2D(DesiredX, DesiredY)
  self.CanvasSlot_HiddenCrosshair:SetPosition(DesiredPosition)
end

local ZeroFVector2D = UE.FVector2D(0, 0)
local ViewportPosition = UE.FVector2D(0, 0)
local PixelPosition = UE.FVector2D(0, 0)

function c_UMG_BW_IIUI_CrosshairPanel:MoveCrosshair(AxisValue)
  if self.bInTweenMove then
    return
  end
  local CurDesired = self.DesiredCrosshairPosition or self.CanvasSlot_Crosshair:GetPosition()
  local MaxX, MaxY = self:GetMaxSize()
  local DesiredX = math.max(math.min(CurDesired.X + AxisValue.X, MaxX), 0)
  local DesiredY = math.max(math.min(CurDesired.Y + -AxisValue.Y, MaxY), 0)
  self.DesiredCrosshairPosition = UE.FVector2D(DesiredX, DesiredY)
  if not self.CurFocusClueWidget then
    self.CanvasSlot_Crosshair:SetPosition(self.DesiredCrosshairPosition)
    local CrosshairGeometry = self.WidgetBP.UMG_Crosshair.Overlay_Center:GetCachedGeometry()
    UE.USlateBlueprintLibrary.LocalToViewport(_SP.GetWorld(), CrosshairGeometry, ZeroFVector2D, PixelPosition, ViewportPosition)
    self.CaseInspectInputSystem:TrySetCameraWave(ViewportPosition)
  end
end

local TrackPointCenterLocalPosition = UE.FVector2D(0, 0)

function c_UMG_BW_IIUI_CrosshairPanel:TrySnapToTrackPoint()
  if not self.CurFocusClueWidget or not self.CurFocusClueWidget:IsValid() then
    return
  end
  if self.bInTweenMove then
    return
  end
  local TrackCanvasPos = self:GetCanvasCrosshairPositionByClueWidget(self.CurFocusClueWidget)
  self.CanvasSlot_Crosshair:SetPosition(TrackCanvasPos)
end

function c_UMG_BW_IIUI_CrosshairPanel:GetCanvasCrosshairPositionByClueWidget(ClueWidget)
  if not ClueWidget then
    return UE.FVector2D(0, 0)
  end
  local TrackGeometry = ClueWidget:GetCachedGeometry()
  local TrackLocalSize = UE.USlateBlueprintLibrary.GetLocalSize(TrackGeometry)
  TrackPointCenterLocalPosition.X = TrackLocalSize.X / 2
  TrackPointCenterLocalPosition.Y = TrackLocalSize.Y / 2
  local TrackAbsCenter = UE.USlateBlueprintLibrary.LocalToAbsolute(TrackGeometry, TrackPointCenterLocalPosition)
  local CanvasGeometry = self.WidgetBP.CanvasPanel_Crosshair:GetCachedGeometry()
  local TrackCanvasPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(CanvasGeometry, TrackAbsCenter)
  return TrackCanvasPos
end

function c_UMG_BW_IIUI_CrosshairPanel:CheckCrosshairInClueArea()
  local CluePointMap = self.InspectItemUISystem:GetCurActiveCluePointMap()
  if not CluePointMap then
    return
  end
  local HitFocusClueWidget
  local CanvasGeometry = self.WidgetBP.CanvasPanel_Crosshair:GetCachedGeometry()
  local DesiredPos = self.DesiredCrosshairPosition or self.CanvasSlot_Crosshair:GetPosition()
  local MinDistance = self.SnapDistance
  local HoverClueID
  for _, Instance in pairs(CluePointMap) do
    if Instance.WidgetBP and Instance.WidgetBP:IsValid() and Instance:IsInViewPort() then
      local TrackGeometry = Instance.WidgetBP:GetCachedGeometry()
      local TrackLocalSize = UE.USlateBlueprintLibrary.GetLocalSize(TrackGeometry)
      TrackPointCenterLocalPosition.X = TrackLocalSize.X / 2
      TrackPointCenterLocalPosition.Y = TrackLocalSize.Y / 2
      local TrackAbsCenter = UE.USlateBlueprintLibrary.LocalToAbsolute(TrackGeometry, TrackPointCenterLocalPosition)
      local TrackCanvasPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(CanvasGeometry, TrackAbsCenter)
      local DX = DesiredPos.X - TrackCanvasPos.X
      local DY = DesiredPos.Y - TrackCanvasPos.Y
      local Distance = math.sqrt(DX * DX + DY * DY)
      if MinDistance > Distance and Instance.bIsShow and not Instance.Clue.bCollected then
        MinDistance = Distance
        HitFocusClueWidget = Instance.WidgetBP
        HoverClueID = Instance.ClueID
      end
    end
  end
  if HitFocusClueWidget ~= self.CurFocusClueWidget then
    self.CurFocusClueWidget = HitFocusClueWidget
    if self.CrosshairTweenMoveHandleID then
      self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.CrosshairTweenMoveHandleID)
      self.CrosshairTweenMoveHandleID = nil
    end
    if self.TweenTool and self.TweenToolRegisterID then
      self.bInTweenMove = true
      if self.CurFocusClueWidget then
        self.TweenMoveStartLoc = self.CanvasSlot_Crosshair:GetPosition()
        self.TweenMoveEndLoc = self:GetCanvasCrosshairPositionByClueWidget(self.CurFocusClueWidget)
        self.CrosshairTweenMoveHandleID = self.TweenTool:TweenNumberValueChange(self.TweenToolRegisterID, 0, 1, 0.15, 0, self.OnCrosshairValueChange, self.OnCrosshairValueChangeFinished)
      else
        self.TweenMoveStartLoc = self.CanvasSlot_Crosshair:GetPosition()
        self.TweenMoveEndLoc = self.DesiredCrosshairPosition
        self.CrosshairTweenMoveHandleID = self.TweenTool:TweenNumberValueChange(self.TweenToolRegisterID, 0, 1, 0.15, 0, self.OnCrosshairValueChange, self.OnCrosshairValueChangeFinished)
      end
    end
  end
  local ClueID = HoverClueID
  if ClueID then
    self.InspectItemUISystem:SetCurFocusClueID(ClueID)
  else
    self.InspectItemUISystem:SetCurFocusClueID(nil)
  end
end

function c_UMG_BW_IIUI_CrosshairPanel:OnCrosshairValueChange(CurValue)
  if not self.TweenMoveStartLoc then
    return
  end
  if not self.TweenMoveEndLoc then
    return
  end
  local PosX = UE.UKismetMathLibrary.Lerp(self.TweenMoveStartLoc.X, self.TweenMoveEndLoc.X, CurValue)
  local PosY = UE.UKismetMathLibrary.Lerp(self.TweenMoveStartLoc.Y, self.TweenMoveEndLoc.Y, CurValue)
  self.CanvasSlot_Crosshair:SetPosition(UE.FVector2D(PosX, PosY))
end

function c_UMG_BW_IIUI_CrosshairPanel:OnCrosshairValueChangeFinished()
  self.bInTweenMove = false
  self.DesiredCrosshairPosition = self.TweenMoveEndLoc
end

function c_UMG_BW_IIUI_CrosshairPanel:GetMaxSize()
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld()) / UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  return ViewportSize.X, ViewportSize.Y
end

function c_UMG_BW_IIUI_CrosshairPanel:OnHideUI(bIsHideUI)
  if bIsHideUI then
    _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(nil)
    self.ViewModel:CloseWidget(self.WidgetName)
  else
    self:TryShowCrosshair()
  end
end

function c_UMG_BW_IIUI_CrosshairPanel:TryShowCrosshair()
  local UIState = self.InspectItemUISystem:GetCurUIState()
  if UIState == self.InspectItemUISystem.SubModuleConfig.CaseInspectState.InspectItem or UIState == self.InspectItemUISystem.SubModuleConfig.CaseInspectState.ObserveNPC or UIState == self.InspectItemUISystem.SubModuleConfig.CaseInspectState.InvestigateScene then
    _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(nil)
    local CurrentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
    if 1 == CurrentInputDevice then
      self.WidgetBinding.UMG_Crosshair_Visibility = UE.ESlateVisibility.Collapsed
    elseif 2 == CurrentInputDevice then
      self.WidgetBinding.UMG_Crosshair_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      if UIState == self.InspectItemUISystem.SubModuleConfig.CaseInspectState.InspectItem then
        self.WidgetBinding.UMG_Crosshair_Visibility = UE.ESlateVisibility.Collapsed
      end
    end
    self.ViewModel:OpenWidget(self.WidgetName)
    return true
  end
  return false
end

function c_UMG_BW_IIUI_CrosshairPanel:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
    self:OnClicked_ItemListChild()
    return true
  end
  return false
end

function c_UMG_BW_IIUI_CrosshairPanel:UpdateToolTitle()
  self.WidgetBP.UMG_Searchlight_List.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1080100031))
  local bIsActive = self.ToolSystem:IsAlternateLightActive()
  if not bIsActive then
    return
  end
  local UseTipStr = _SP.MultiLanguageManager:GetLanguageTransData(1080100032)
  local ToolName = _SP.MultiLanguageManager:GetLanguageTransData(1080100033)
  self.WidgetBP.UMG_Searchlight_List.Text_Title:SetText(UseTipStr .. ToolName)
end

local ZeroPos = UE.FVector2D(0, 0)

function c_UMG_BW_IIUI_CrosshairPanel:GetCrosshairAbsolutePos()
  if self.WidgetBP.CanvasPanel_Crosshair and self.DesiredCrosshairPosition then
    local CanvasGeometry = self.WidgetBP.CanvasPanel_Crosshair:GetCachedGeometry()
    if CanvasGeometry then
      return UE.USlateBlueprintLibrary.LocalToAbsolute(CanvasGeometry, self.DesiredCrosshairPosition)
    end
  end
  return ZeroPos
end

local ZeroPos2 = UE.FVector2D(0, 0)

function c_UMG_BW_IIUI_CrosshairPanel:GetToolCrosshairAbsolutePos()
  if self.WidgetBP == nil or nil == self.WidgetBP.Image_HiddenCrosshair then
    return nil
  end
  local CrosshairGeometry = self.WidgetBP.Image_HiddenCrosshair:GetCachedGeometry()
  local CrosshairSize = UE.USlateBlueprintLibrary.GetLocalSize(CrosshairGeometry)
  if nil == CrosshairSize or CrosshairSize.X <= 0 or CrosshairSize.Y <= 0 then
    return nil
  end
  local PixelPosition = UE.FVector2D(0, 0)
  local ViewportPosition = UE.FVector2D(0, 0)
  UE.USlateBlueprintLibrary.LocalToViewport(_SP.GetWorld(), CrosshairGeometry, ZeroPos2, PixelPosition, ViewportPosition)
  return UE.FVector2D(PixelPosition.X, PixelPosition.Y)
end

function c_UMG_BW_IIUI_CrosshairPanel:GetCrosshairViewportPixelPosition()
  if self.WidgetBP == nil or nil == self.WidgetBP.UMG_Crosshair or nil == self.WidgetBP.UMG_Crosshair.Overlay_Center then
    return nil
  end
  local CrosshairGeometry = self.WidgetBP.UMG_Crosshair.Overlay_Center:GetCachedGeometry()
  local CrosshairSize = UE.USlateBlueprintLibrary.GetLocalSize(CrosshairGeometry)
  if nil == CrosshairSize or CrosshairSize.X <= 0 or CrosshairSize.Y <= 0 then
    return nil
  end
  local PixelPosition = UE.FVector2D(0, 0)
  local ViewportPosition = UE.FVector2D(0, 0)
  UE.USlateBlueprintLibrary.LocalToViewport(_SP.GetWorld(), CrosshairGeometry, ZeroPos, PixelPosition, ViewportPosition)
  return UE.FVector2D(PixelPosition.X, PixelPosition.Y)
end

return c_UMG_BW_IIUI_CrosshairPanel
