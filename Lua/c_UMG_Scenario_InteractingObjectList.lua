local c_UMG_Scenario_InteractingObjectList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SP_UILib = UE.USPUIFunctionLibrary

function c_UMG_Scenario_InteractingObjectList:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnInitialize")
  self.lines = {}
  self.btnBinds = {}
  self.IsPickingOption = false
  self.NowScenarioType = nil
  self.OptionAutoChooseIndex = -1
  self.OptionCountdownTotal = 0
  self.AutoBtnClickedBindID = nil
  self.FocusedEntryIndex = nil
  self.PendingFocusIndex = nil
  self.bOptionListReady = false
  self:SetOptionArrowVisibility(false)
  self.bCanDragCamera = false
  self.IsDragging = false
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Scenario_InteractingObjectList:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnUnInitialize")
  self:ResetOptionNavigationMouseState()
  self:SetOptionArrowVisibility(false)
  self.lines = {}
  self.IsPickingOption = false
  self.FocusedEntryIndex = nil
  self.PendingFocusIndex = nil
  self.bOptionListReady = false
  self:RefreshFocusOverlay(nil)
  self:UnRegisterAllCppDelegate()
  if self.OnPickOption then
    self.OnPickOption = nil
  end
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  if self.TouchStartBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchStartBindID)
    self.TouchStartBindID = nil
  end
  if self.TouchMoveBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchMoveBindID)
    self.TouchMoveBindID = nil
  end
  if self.TouchEndBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEndBindID)
    self.TouchEndBindID = nil
  end
  if self.AutoBtnClickedBindID then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnAutoBtnClickedEvent(self.AutoBtnClickedBindID)
    self.AutoBtnClickedBindID = nil
  end
  self:ResetOptionAutoChooseCountdown()
end

function c_UMG_Scenario_InteractingObjectList:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnShow")
  self:SetOptionArrowVisibility(false)
  self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = self
  self.MouseWheelBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(self.WidgetBP.TouchEventWidget.OnWheelEvent, self, self.OnMouseWheel)
  self.MouseWheelHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.UniFallView_Interacting.BP_OnMouseWheel, self, self.OnListMouseWheel)
  self.GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and not self.AutoBtnClickedBindID then
    self.AutoBtnClickedBindID = ScenarioUISys:RegisterOnAutoBtnClickedEvent(self, self.OnAutoBtnClicked)
  end
  self.NowScenarioType = self.ParentSubModule.SubSystems.ScenarioUISys.nowScenarioType
  if self.NowScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.E1 then
    self.TouchStartBindID = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedStart, self, self.OnOptionDragStart)
    self.TouchMoveBindID = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedMove, self, self.OnOptionDragMove)
    self.TouchEndBindID = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedEnd, self, self.OnOptionDragEnd)
  end
end

function c_UMG_Scenario_InteractingObjectList:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnHidden")
  self:ResetOptionNavigationMouseState()
  self:SetOptionArrowVisibility(false)
  self.FocusedEntryIndex = nil
  self.PendingFocusIndex = nil
  self.bOptionListReady = false
  self:ResetAllInteractingEntryWidgets()
  if self.ParentSubModule.SubSystems.ScenarioUISys.QTEController == self then
    self.ParentSubModule.SubSystems.ScenarioUISys.QTEController = nil
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(self.MouseWheelBindID1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.MouseWheelHandle)
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  if self.EntryInitializedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID)
    self.EntryInitializedBindID = nil
  end
  if self.EntryReleasedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryReleasedBindID)
    self.EntryReleasedBindID = nil
  end
  if self.EntryInitFinishBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitFinishBindID)
    self.EntryInitFinishBindID = nil
  end
  if self.TouchStartBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchStartBindID)
    self.TouchStartBindID = nil
  end
  if self.TouchMoveBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchMoveBindID)
    self.TouchMoveBindID = nil
  end
  if self.TouchEndBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEndBindID)
    self.TouchEndBindID = nil
  end
  if self.AutoBtnClickedBindID then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterOnAutoBtnClickedEvent(self.AutoBtnClickedBindID)
    self.AutoBtnClickedBindID = nil
  end
  self.bCanDragCamera = false
  self.IsDragging = false
  self:ResetOptionAutoChooseCountdown()
  self:UnRegisterAllCppDelegate()
end

function c_UMG_Scenario_InteractingObjectList:ResetAllInteractingEntryWidgets()
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:ResetAllInteractingEntryWidgets")
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Interacting then
    return
  end
  local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  for i = 1, Count do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    self:ResetInteractingEntryWidget(Widget)
  end
end

function c_UMG_Scenario_InteractingObjectList:ResetInteractingEntryWidget(Widget)
  if not Widget then
    return
  end
  if Widget.SizeBox_Root then
    Widget.SizeBox_Root:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.SizeBox_Root:SetRenderOpacity(1)
  end
  if Widget.Overlay_All then
    Widget.Overlay_All:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Overlay_All:SetRenderOpacity(1)
  end
  local Background = Widget:GetWidgetFromName("Image_Bg_Normal")
  if Background then
    local BackgroundMaterial = Background:GetDynamicMaterial()
    if BackgroundMaterial then
      BackgroundMaterial:SetScalarParameterValue("DissolveProgress", 0.5)
    end
  end
  if Widget.TextBlock_Action then
    Widget.TextBlock_Action:SetRenderOpacity(1)
  end
  if Widget.TextBlock_Action_Select then
    Widget.TextBlock_Action_Select:SetRenderOpacity(1)
  end
  if Widget.TextBlock_Action_Lock then
    Widget.TextBlock_Action_Lock:SetRenderOpacity(1)
    local LockTextMaterial = Widget.TextBlock_Action_Lock:GetDefaultDynamicMaterial()
    if LockTextMaterial then
      if LockTextMaterial.Parent then
        Widget.TextBlock_Action_Lock:SetDefaultMaterial(LockTextMaterial.Parent)
        LockTextMaterial = Widget.TextBlock_Action_Lock:GetDefaultDynamicMaterial()
      end
      if LockTextMaterial then
        local MaskProcess = LockTextMaterial:K2_GetVectorParameterValue("MaskProcess")
        if MaskProcess then
          MaskProcess.R = 1
          LockTextMaterial:SetVectorParameterValue("MaskProcess", MaskProcess)
        end
      end
    end
  end
  if Widget.Image_Bg_Press then
    Widget.Image_Bg_Press:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Image_Bg_Press:SetRenderOpacity(0)
  end
  if Widget.Image_Icon then
    Widget.Image_Icon:SetRenderOpacity(1)
    Widget.Image_Icon:SetOpacity(1)
    Widget.Image_Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if Widget.Image_Icon_1 then
    Widget.Image_Icon_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Widget.Overlay_Choose then
    Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Widget.Overlay_Hover then
    Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Widget.Overlay_Focus then
    Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Widget.Txt_scroll then
    Widget.Txt_scroll:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:HideMobileOptionOverlays(Widget)
end

function c_UMG_Scenario_InteractingObjectList:HideMobileOptionOverlays(Widget, Animation)
end

function c_UMG_Scenario_InteractingObjectList:RefreshFocusOverlay(FocusedIndex)
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Interacting
  if not ListWidget then
    return
  end
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  local Count = ListWidget:GetEntryListNum()
  for Index = 1, Count do
    local Widget = ListWidget:GetEntryWidgetFromItem(Index - 1)
    if Widget and Widget.Overlay_Focus then
      if 2 == DeviceType and Index == FocusedIndex then
        Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_Scenario_InteractingObjectList:UpdateFocusedEntry(Index)
  if not Index or Index < 1 then
    return false
  end
  self.FocusedEntryIndex = Index
  if self.PendingFocusIndex == Index then
    self.PendingFocusIndex = nil
  end
  self:RefreshFocusOverlay(Index)
  return true
end

function c_UMG_Scenario_InteractingObjectList:RestoreNavigationFocus(Index)
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Interacting
  if not self.bOptionListReady or 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return false
  end
  if not (ListWidget and Index and self.lines[Index]) or self.lines[Index].lock then
    return false
  end
  self.PendingFocusIndex = Index
  self.FocusedEntryIndex = nil
  self:RefreshFocusOverlay(nil)
  local TargetWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not TargetWidget or not TargetWidget.Button_Item then
    return false
  end
  self.WidgetBP.UniFallView_Interacting:BP_SetSelectedItem(self.PendingFocusIndex - 1)
  if self:IsCurrentFocusedEntry(Index) then
    self:UpdateFocusedEntry(Index)
  end
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:RestoreNavigationFocus - RequestedIndex = %d", Index))
  return true
end

function c_UMG_Scenario_InteractingObjectList:IsCurrentFocusedEntry(Index)
  if not Index then
    return false
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if not self.bOptionListReady then
      return false
    end
    if self.PendingFocusIndex and self.PendingFocusIndex ~= Index then
      return false
    end
    local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Interacting
    local NavigationManager = _SP.UIManager.UIManager and _SP.UIManager.UIManager.NavigationManager
    if not ListWidget or not NavigationManager then
      return false
    end
    local Widget = ListWidget:GetEntryWidgetFromItem(Index - 1)
    if not Widget or not Widget.Button_Item then
      return false
    end
    return NavigationManager:GetCurrentFocusWidget() == Widget.Button_Item
  end
  return true
end

function c_UMG_Scenario_InteractingObjectList:OnShowOptions(lines, luaobject, callback, ...)
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnShowOptions")
  self:ResetOptionNavigationMouseState()
  self:SetOptionArrowVisibility(false)
  self.AnimCommonInFinished = false
  self.IsPickingOption = false
  local len = #lines
  self.lines = lines
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnShowOptions - OptionsNum = %d", len))
  self.OnPickOption = _SP.DeclarationUtil.LuaDelegate()
  self.OnPickOption:Bind(luaobject, callback, ...)
  if self.EntryInitializedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID)
    self.EntryInitializedBindID = nil
  end
  self.EntryInitializedBindID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Interacting.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  if self.EntryReleasedBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryReleasedBindID)
    self.EntryReleasedBindID = nil
  end
  self.EntryReleasedBindID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Interacting.BP_OnEntryReleased, self, self.OnEntryReleased)
  if self.EntryInitFinishBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitFinishBindID)
    self.EntryInitFinishBindID = nil
  end
  self.EntryInitFinishBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Interacting.BP_OnListInitFinished, self, self.OnEntryInitFinish)
  self.NowEntryIndex = 1
  self.NotReadIndex = 1
  local FoundUnread = false
  local FirstUnlockedIndex
  for Index = 1, #self.lines do
    if self.lines[Index] and not self.lines[Index].lock then
      FirstUnlockedIndex = FirstUnlockedIndex or Index
      if not self.lines[Index].selected then
        self.NowEntryIndex = Index
        self.NotReadIndex = Index
        FoundUnread = true
        break
      end
    end
  end
  if not FoundUnread and FirstUnlockedIndex then
    self.NowEntryIndex = FirstUnlockedIndex
    self.NotReadIndex = FirstUnlockedIndex
  end
  local bAutoChoose, autoSelectIndex, autoSelectTotalTime = luaobject:GetOptionAutoChooseCountdown()
  if bAutoChoose and autoSelectIndex > 0 then
    self.NowEntryIndex = autoSelectIndex
    self.NotReadIndex = autoSelectIndex
    self.OptionAutoChooseIndex = autoSelectIndex
    self.OptionCountdownTotal = autoSelectTotalTime
  else
    self.OptionAutoChooseIndex = -1
    self.OptionCountdownTotal = 0
  end
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnShowOptions - NowEntryIndex = %d, NotReadIndex = %d, AutoSelectIndex = %d", self.NowEntryIndex, self.NotReadIndex, autoSelectIndex or -1))
  self:UnRegisterAllCppDelegate()
  self.FocusedEntryIndex = nil
  self.PendingFocusIndex = self.NotReadIndex
  self.bOptionListReady = false
  self:RefreshFocusOverlay(nil)
  self.WidgetBP.UniFallView_Interacting:BP_SetListItems(len)
  if len < 1 then
    self.AnimCommonInFinished = true
  end
end

function c_UMG_Scenario_InteractingObjectList:OnListMouseWheel(DelegateID, wheelDelta)
  self:OnMouseWheel_Final(wheelDelta, true)
end

function c_UMG_Scenario_InteractingObjectList:OnMouseWheel(DelegateID, KeyName, wheelDelta, MousePos)
  self:OnMouseWheel_Final(wheelDelta, true)
end

function c_UMG_Scenario_InteractingObjectList:OnMouseWheel_Final(wheelDelta, bFromWidget)
  if 0 == wheelDelta then
    return UE.UWidgetBlueprintLibrary.Handled()
  end
  if self.bOptionListReady and 1 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    local FrameNumber = UE.USPGameLuaFunctionLibrary.FrameNumber()
    if bFromWidget then
      self.LastWidgetWheelFrame = FrameNumber
    elseif self.LastWidgetWheelFrame == FrameNumber then
      return UE.UWidgetBlueprintLibrary.Handled()
    end
  end
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnMouseWheel_Final - WheelDelta = %s, NowEntryIndex = %d", tostring(wheelDelta), self.NowEntryIndex or -1))
  if wheelDelta < 0 then
    return self:OnSelectNextOption(true)
  else
    return self:OnSelectPreOption(true)
  end
end

function c_UMG_Scenario_InteractingObjectList:BeginOptionNavigationMouseSuppression()
  if not self.bOptionListReady or 1 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    self.bSuppressOptionMouseHover = true
    ScenarioUISys:UpdateMouseCursorState("s_Common_ScenarioUI", true, false)
  end
end

function c_UMG_Scenario_InteractingObjectList:OnOptionNavigationMouseMoved()
  self.bSuppressOptionMouseHover = nil
end

function c_UMG_Scenario_InteractingObjectList:ResetOptionNavigationMouseState()
  self.bSuppressOptionMouseHover = nil
  self.LastWidgetWheelFrame = nil
end

function c_UMG_Scenario_InteractingObjectList:OnSelectNextOption(bFromNavigationInput)
  local MaxIndex = self.WidgetBP.UniFallView_Interacting:GetListItems()
  local NewIndex = self.NowEntryIndex + 1
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnSelectNextOption - NowEntryIndex = %d, MaxIndex = %d", self.NowEntryIndex or -1, MaxIndex or -1))
  while MaxIndex >= NewIndex do
    if self.lines[NewIndex] and not self.lines[NewIndex].lock then
      _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnSelectNextOption - TargetIndex = %d", NewIndex))
      if bFromNavigationInput then
        self:BeginOptionNavigationMouseSuppression()
      end
      self:OnItemSelectionChanged(NewIndex)
      self:EnsureEntryVisible(self.NowEntryIndex)
      return UE.UWidgetBlueprintLibrary.Handled()
    end
    NewIndex = NewIndex + 1
  end
  _SP.Logger.Log("[Linc] c_UMG_Scenario_InteractingObjectList:OnSelectNextOption - NoAvailableNextOption")
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_Scenario_InteractingObjectList:OnSelectPreOption(bFromNavigationInput)
  local NewIndex = self.NowEntryIndex - 1
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnSelectPreOption - NowEntryIndex = %d", self.NowEntryIndex or -1))
  while NewIndex >= 1 do
    if self.lines[NewIndex] and not self.lines[NewIndex].lock then
      _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnSelectPreOption - TargetIndex = %d", NewIndex))
      if bFromNavigationInput then
        self:BeginOptionNavigationMouseSuppression()
      end
      self:OnItemSelectionChanged(NewIndex)
      self:EnsureEntryVisible(self.NowEntryIndex)
      return UE.UWidgetBlueprintLibrary.Handled()
    end
    NewIndex = NewIndex - 1
  end
  _SP.Logger.Log("[Linc] c_UMG_Scenario_InteractingObjectList:OnSelectPreOption - NoAvailablePreOption")
  return UE.UWidgetBlueprintLibrary.Handled()
end

function c_UMG_Scenario_InteractingObjectList:OnPressSelectedKey()
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnPressSelectedKey")
  local SelectedIndex = self.NowEntryIndex
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    SelectedIndex = self.FocusedEntryIndex
  end
  if self:IsCurrentFocusedEntry(SelectedIndex) and SelectedIndex >= 1 then
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnPressSelectedKey - SelectedIndex = %d", SelectedIndex))
    local Widget
    if self.WidgetBP and self.WidgetBP.UniFallView_Interacting then
      Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(SelectedIndex - 1)
    end
    self:HideMobileOptionOverlays(Widget)
    self:ExecutePreExecutePickOption(SelectedIndex)
  end
end

function c_UMG_Scenario_InteractingObjectList:OnEntryInitialized(DelegateID, itemIndex, item)
  local index = itemIndex + 1
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnEntryInitialized:" .. tostring(index))
  local Widget = item
  if self.btnBinds[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnReleased)
    self.btnBinds[index] = nil
  end
  if Widget and self.lines[index] then
    Widget:StopAllAnimations()
    Widget:FlushAnimations()
    self:ResetInteractingEntryWidget(Widget)
    if Widget.SPRichTextBlock_114 then
      Widget.SPRichTextBlock_114:SetText(self:GetConfirmKeyRichText())
    end
    local ScenarioLocalizedText = _SP.LocalizeUtil.GetScenarioLocalizeText(self.lines[index].text)
    ScenarioLocalizedText = UE.USPFunctionLibrary.NamedFormatText_CPP(ScenarioLocalizedText, _SP.LocalizeUtil.GetScenarioArgs())
    local ScenarioLocalizedText_unlock = ScenarioLocalizedText
    if self.lines[index].unlockText and 0 ~= tonumber(self.lines[index].unlockText) then
      _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnEntryInitialized - Index = %d, unlockText = %d", index, tonumber(self.lines[index].unlockText)))
      ScenarioLocalizedText_unlock = _SP.LocalizeUtil.GetScenarioLocalizeText(self.lines[index].unlockText)
      ScenarioLocalizedText_unlock = UE.USPFunctionLibrary.NamedFormatText_CPP(ScenarioLocalizedText_unlock, _SP.LocalizeUtil.GetScenarioArgs())
    end
    Widget.TextBlock_Action:SetText(ScenarioLocalizedText_unlock)
    Widget.TextBlock_Action_Select:SetText(ScenarioLocalizedText)
    Widget.TextBlock_Action_Lock:SetText(ScenarioLocalizedText)
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnEntryInitialized - Index = %d, PlayEffect = Common_In", index))
    Widget:PlayAnimation(Widget.Common_In, 0, 1, 0, 1, false)
    self:HideMobileOptionOverlays(Widget, Widget.Common_In)
    if 1 == #self.lines then
      Widget.Txt_scroll:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget.Txt_scroll:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local ScrollRichText = self:GetScrollRichText()
      Widget.Txt_scroll:SetText(ScrollRichText)
    end
    if 1 == index then
      local AnimCommonInTime = Widget.Common_In:GetEndTime()
      if AnimCommonInTime > 0 then
        self.AnimCommonInFinished = false
        self:ClearOptionArrowAnimTimer()
        self.OptionArrowAnimTimerHandle = self.ViewModel:StartTimer_Callback(AnimCommonInTime, self, self.AnimCommonInPlayEnd, {})
      else
        self.AnimCommonInFinished = true
        if self.bOptionListReady then
          self:ClearOptionArrowAnimTimer()
          self.OptionArrowAnimTimerHandle = self.ViewModel:StartTimer_Callback(0, self, self.AnimCommonInPlayEnd, {})
        end
      end
    end
    if Widget and Widget.Panel_Countdown then
      if index == self.OptionAutoChooseIndex then
        Widget.Panel_Countdown:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        if Widget.Pro_Countdown then
          Widget.Pro_Countdown:SetPercent(1)
        end
      else
        Widget.Panel_Countdown:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    local CurrentLine = self.lines[index]
    if CurrentLine then
      if CurrentLine.lock then
        self.btnBinds[index] = {}
        self.btnBinds[index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, self.DoNothing, Widget, index)
        self.btnBinds[index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnHovered, self, self.DoNothing, Widget, index)
        self.btnBinds[index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnUnhovered, self, self.DoNothing, Widget, index)
        self.btnBinds[index].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnPressed, self, self.DoNothing, Widget, index)
        self.btnBinds[index].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnReleased, self, self.DoNothing, Widget, index)
      else
        self.btnBinds[index] = {}
        self.btnBinds[index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, self.OnClickedButtonItem, index)
        self.btnBinds[index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnHovered, self, self.OnHoveredButtonItem, Widget, index)
        self.btnBinds[index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnUnhovered, self, self.OnUnhoveredButtonItem, Widget, index)
        self.btnBinds[index].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnPressed, self, self.OnPressedButtonItem, Widget, index)
        self.btnBinds[index].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnReleased, self, self.OnReleasedButtonItem, Widget, index)
      end
      if CurrentLine.lock then
        if Widget.Switcher_IsSelect then
          Widget.Switcher_IsSelect:SetActiveWidgetIndex(2)
        end
      else
        if Widget.Image_Icon and CurrentLine.dynamicImage then
          SP_UILib.SetImageBrushFromTexture(Widget.Image_Icon, CurrentLine.dynamicImage, false)
        end
        if Widget.Switcher_IsSelect then
          if CurrentLine.selected then
            Widget.Switcher_IsSelect:SetActiveWidgetIndex(1)
          else
            Widget.Switcher_IsSelect:SetActiveWidgetIndex(0)
          end
        end
        if CurrentLine.playUnlock then
          self.lines[index].playUnlock = false
          if Widget.Panel_Lock then
            Widget.Panel_Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          end
          if Widget.Panel_Unlock_Anim then
            Widget.Panel_Unlock_Anim:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          end
          _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnEntryInitialized - Index = %d, PlayEffect = Unlock", index))
          Widget:PlayAnimation(Widget.Unlock_DissolveAndOpacity)
          self:HideMobileOptionOverlays(Widget, Widget.Unlock_DissolveAndOpacity)
        else
          if Widget.Image_Icon then
            Widget.Image_Icon:SetRenderOpacity(1)
            Widget.Image_Icon:SetOpacity(1)
            Widget.Image_Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          end
          if Widget.Panel_Lock then
            Widget.Panel_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
          end
          if Widget.Panel_Unlock_Anim then
            Widget.Panel_Unlock_Anim:SetVisibility(UE.ESlateVisibility.Collapsed)
          end
        end
      end
    end
    if index == self.NowEntryIndex then
      Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:HideMobileOptionOverlays(Widget)
    if self.bOptionListReady and self.PendingFocusIndex == index then
      self:RestoreNavigationFocus(index)
    else
      self:RefreshFocusOverlay(self.FocusedEntryIndex)
    end
  end
end

function c_UMG_Scenario_InteractingObjectList:OnEntryReleased(DelegateID, itemIndex, item)
  local index = itemIndex + 1
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnEntryReleased - Index = %d", index))
  if self.btnBinds[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnPressed)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[index].OnReleased)
    self.btnBinds[index] = nil
  end
  if item and item.Overlay_Focus then
    item.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.FocusedEntryIndex == index then
    self.FocusedEntryIndex = nil
    if self.bOptionListReady and not self.PendingFocusIndex then
      self.PendingFocusIndex = index
    end
  end
  self:RefreshFocusOverlay(self.FocusedEntryIndex)
  self:HideMobileOptionOverlays(item)
end

function c_UMG_Scenario_InteractingObjectList:OnEntryInitFinish()
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnEntryInitFinish")
  self.WidgetBP.UniFallView_Interacting:ScrollToTop()
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnEntryInitFinish - DeviceType = %s, NotReadIndex = %d", tostring(DeviceType), self.NotReadIndex or -1))
  self.bOptionListReady = true
  self:OnItemSelectionChanged(self.NotReadIndex)
  self:EnsureEntryVisible(self.NotReadIndex)
  if 2 == DeviceType then
    self.WidgetBP.UniFallView_Interacting:BP_SetSelectedItem(self.NotReadIndex - 1)
    self:RestoreNavigationFocus(self.NotReadIndex)
  else
    self.FocusedEntryIndex = nil
    self.PendingFocusIndex = nil
    self:RefreshFocusOverlay(nil)
  end
  self:RefreshBindKeyState()
  if self.OptionAutoChooseIndex and self.OptionAutoChooseIndex > 0 then
    self:StartOptionAutoChooseCountdown()
  end
  if self.AnimCommonInFinished then
    self:ClearOptionArrowAnimTimer()
    self.OptionArrowAnimTimerHandle = self.ViewModel:StartTimer_Callback(0, self, self.AnimCommonInPlayEnd, {})
  end
end

function c_UMG_Scenario_InteractingObjectList:ClearOptionArrowAnimTimer()
  local TimerHandle = self.OptionArrowAnimTimerHandle
  self.OptionArrowAnimTimerHandle = nil
  if TimerHandle and self.ViewModel and self.ViewModel.ClearTimer then
    self.ViewModel:ClearTimer(TimerHandle)
  end
end

function c_UMG_Scenario_InteractingObjectList:SetOptionArrowVisibility(bVisible)
  if not bVisible then
    self:ClearOptionArrowAnimTimer()
  end
  local Indicator = self.WidgetBP and self.WidgetBP.UMG_RedDotIndicator_Vertical
  if Indicator then
    if not bVisible then
      Indicator:SetRenderOpacity(0)
    elseif self.bOptionListReady and #self.lines > 0 then
      Indicator:ForceRefreshVisibility()
      Indicator:SetRenderOpacity(1)
    end
  end
end

function c_UMG_Scenario_InteractingObjectList:OnAutoBtnClicked(bAutoPlay)
  if true ~= bAutoPlay then
    self:StopOptionAutoChooseCountdown()
    self:ResetOptionAutoChooseCountdownProgress()
    return
  end
  local ScenarioSys = self.ParentSubModule and self.ParentSubModule.SubSystems.ScenarioSys
  local Player = ScenarioSys and ScenarioSys.OnlyPlayingPlayer
  local bAutoChoose, AutoSelectIndex, AutoSelectTotalTime = Player and Player:GetOptionAutoChooseCountdown()
  if not (true == bAutoChoose and AutoSelectIndex) or AutoSelectIndex <= 0 then
    self:ResetOptionAutoChooseCountdown()
    return
  end
  self.OptionAutoChooseIndex = AutoSelectIndex
  self.OptionCountdownTotal = AutoSelectTotalTime or 0
  local Entry = self.WidgetBP and self.WidgetBP.UniFallView_Interacting and self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.OptionAutoChooseIndex - 1)
  if Entry and Entry.Panel_Countdown then
    Entry.Panel_Countdown:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if Entry.Pro_Countdown then
      Entry.Pro_Countdown:SetPercent(1)
    end
  end
  self:StartOptionAutoChooseCountdown()
end

function c_UMG_Scenario_InteractingObjectList:AnimCommonInPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:AnimCommonInPlayEnd")
  self.OptionArrowAnimTimerHandle = nil
  self.AnimCommonInFinished = true
  if self.WidgetBP and self.WidgetBP.UniFallView_Interacting then
    local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
    for i = 1, Count do
      local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
      self:HideMobileOptionOverlays(Widget)
    end
  end
  self:SetOptionArrowVisibility(true)
end

function c_UMG_Scenario_InteractingObjectList:StartOptionAutoChooseCountdown()
  self:StopOptionAutoChooseCountdown()
  self.OnOptionCountdownTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnOptionAutoChooseCountdownTick)
end

function c_UMG_Scenario_InteractingObjectList:OnOptionAutoChooseCountdownTick()
  local ScenarioSys = self.ParentSubModule and self.ParentSubModule.SubSystems.ScenarioSys
  local Player = ScenarioSys and ScenarioSys.OnlyPlayingPlayer
  local Remaining = Player and Player:GetOptionAutoChooseCountdownRemaining() or -1
  if Remaining < 0 then
    self:ResetOptionAutoChooseCountdown()
    return
  end
  local Entry = self.WidgetBP and self.WidgetBP.UniFallView_Interacting and self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.OptionAutoChooseIndex - 1)
  if Entry and Entry.Pro_Countdown and (self.OptionCountdownTotal or 0) > 0 then
    Entry.Pro_Countdown:SetPercent(Remaining / self.OptionCountdownTotal)
  end
end

function c_UMG_Scenario_InteractingObjectList:StopOptionAutoChooseCountdown()
  if self.OnOptionCountdownTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnOptionCountdownTickHandle)
    self.OnOptionCountdownTickHandle = nil
  end
end

function c_UMG_Scenario_InteractingObjectList:ResetOptionAutoChooseCountdownProgress()
  local Entry = self.WidgetBP and self.WidgetBP.UniFallView_Interacting and self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.OptionAutoChooseIndex - 1)
  if Entry and Entry.Pro_Countdown then
    Entry.Pro_Countdown:SetPercent(0)
  end
end

function c_UMG_Scenario_InteractingObjectList:ResetOptionAutoChooseCountdown()
  self:StopOptionAutoChooseCountdown()
  local Entry = self.WidgetBP and self.WidgetBP.UniFallView_Interacting and self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.OptionAutoChooseIndex - 1)
  if Entry and Entry.Panel_Countdown then
    Entry.Panel_Countdown:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.OptionAutoChooseIndex = -1
  self.OptionCountdownTotal = 0
end

function c_UMG_Scenario_InteractingObjectList:EnsureEntryVisible(Index)
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Interacting
  if not (ListWidget and self.bOptionListReady and Index) or Index < 1 then
    return false
  end
  local ItemCount = ListWidget:GetListItems()
  if not ItemCount or Index > ItemCount then
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:EnsureEntryVisible - SkipInvalidIndex = %d, ItemCount = %d", Index or -1, ItemCount or -1))
    return false
  end
  ListWidget:BP_ScrollItemIntoView(Index - 1)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:EnsureEntryVisible - Index = %d, ItemCount = %d", Index, ItemCount))
  return true
end

function c_UMG_Scenario_InteractingObjectList:OnItemSelectionChanged(NewIndex)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnItemSelectionChanged - CurrentIndex = %d, NewIndex = %d", self.NowEntryIndex or -1, NewIndex or -1))
  if self.lines[NewIndex] and self.lines[NewIndex].lock then
    local AlternativeIndex, FirstUnlockedIndex
    for Index = 1, #self.lines do
      if self.lines[Index] and not self.lines[Index].lock then
        FirstUnlockedIndex = FirstUnlockedIndex or Index
        if not self.lines[Index].selected then
          AlternativeIndex = Index
          break
        end
      end
    end
    NewIndex = AlternativeIndex or FirstUnlockedIndex
    if not NewIndex or NewIndex == self.NowEntryIndex then
      _SP.Logger.Log("[Linc] c_UMG_Scenario_InteractingObjectList:OnItemSelectionChanged - NoAvailableOptionAfterRedirect")
      return
    end
  end
  if NewIndex == self.NowEntryIndex then
    local CurrentWidget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.NowEntryIndex - 1)
    if CurrentWidget then
      _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnItemSelectionChanged - Index = %d, PlayEffect = Hover_In", self.NowEntryIndex))
      CurrentWidget:PlayAnimation(CurrentWidget.Hover_In)
      self:HideMobileOptionOverlays(CurrentWidget)
    end
    return
  end
  local OldWidget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.NowEntryIndex - 1)
  if OldWidget then
    OldWidget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
    OldWidget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnItemSelectionChanged - Index = %d, PlayEffect = Hover_Out", self.NowEntryIndex))
    OldWidget:PlayAnimation(OldWidget.Hover_Out)
    self:HideMobileOptionOverlays(OldWidget)
  end
  self.NowEntryIndex = NewIndex
  self.WidgetBP.UniFallView_Interacting:BP_SetSelectedItem(self.NowEntryIndex - 1)
  local NewWidget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.NowEntryIndex - 1)
  if NewWidget then
    NewWidget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    NewWidget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnItemSelectionChanged - Index = %d, PlayEffect = Hover_In", self.NowEntryIndex))
    NewWidget:PlayAnimation(NewWidget.Hover_In)
    self:HideMobileOptionOverlays(NewWidget)
  end
end

function c_UMG_Scenario_InteractingObjectList:OnHoveredButtonItem(DelegateID, Widget, Index)
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 1 == DeviceType and self.bSuppressOptionMouseHover then
    return
  end
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnHoveredButtonItem - Index = %d, DeviceType = %s", Index, tostring(DeviceType)))
  self:HideMobileOptionOverlays(Widget)
  if 1 == DeviceType then
    Widget:PlayAnimation(Widget.Hover_In)
    self:HideMobileOptionOverlays(Widget)
    self:OnItemSelectionChanged(Index)
    self:HideMobileOptionOverlays(Widget)
  else
    if 2 == DeviceType then
      if not self.bOptionListReady then
        return
      end
      if self.PendingFocusIndex and self.PendingFocusIndex ~= Index then
        return
      end
      self:UpdateFocusedEntry(Index)
      self:OnItemSelectionChanged(Index)
      self:HideMobileOptionOverlays(Widget)
    else
    end
  end
end

function c_UMG_Scenario_InteractingObjectList:OnUnhoveredButtonItem(DelegateID, Widget, Index)
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnUnhoveredButtonItem - Index = %d, DeviceType = %s", Index, tostring(DeviceType)))
  self:HideMobileOptionOverlays(Widget)
  if 1 == DeviceType then
  elseif 2 == DeviceType and self.FocusedEntryIndex == Index then
    self.FocusedEntryIndex = nil
    self:RefreshFocusOverlay(nil)
  end
end

function c_UMG_Scenario_InteractingObjectList:OnPressedButtonItem(DelegateID, Widget, Index)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnPressedButtonItem - Index = %d, PlayEffect = Press", Index))
  if not self:IsCurrentFocusedEntry(Index) then
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnPressedButtonItem - IgnoreUnfocusedIndex = %d, FocusedIndex = %d, PendingIndex = %d", Index, self.FocusedEntryIndex or -1, self.PendingFocusIndex or -1))
    return
  end
  Widget:PlayAnimation(Widget.Press)
  self:HideMobileOptionOverlays(Widget)
end

function c_UMG_Scenario_InteractingObjectList:OnReleasedButtonItem(DelegateID, Widget, Index)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnReleasedButtonItem - Index = %d", Index))
  if not self:IsCurrentFocusedEntry(Index) then
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnReleasedButtonItem - IgnoreUnfocusedIndex = %d, FocusedIndex = %d, PendingIndex = %d", Index, self.FocusedEntryIndex or -1, self.PendingFocusIndex or -1))
    return
  end
  if self.IsDragging then
    _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnReleasedButtonItem return, IsDragging is true.")
    self:HideMobileOptionOverlays(Widget)
    return
  end
  self:HideMobileOptionOverlays(Widget)
end

function c_UMG_Scenario_InteractingObjectList:OnOptionDragStart(DelegateID, TouchInfo, TouchPos)
  if TouchInfo.InputKey == "LeftMouseButton" then
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnOptionDragStart - InputKey=%s TouchPos=(%.2f,%.2f)", tostring(TouchInfo.InputKey), TouchPos.X, TouchPos.Y))
    self.bCanDragCamera = true
    self.IsDragging = false
    local Widget
    if self.WidgetBP and self.WidgetBP.UniFallView_Interacting and self.NowEntryIndex then
      Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.NowEntryIndex - 1)
    end
    self:HideMobileOptionOverlays(Widget)
  end
end

function c_UMG_Scenario_InteractingObjectList:OnOptionDragMove(DelegateID, TouchInfo, MovedPos)
  if not self.bCanDragCamera then
    return
  end
  self.IsDragging = true
  local ScenarioSys = self.ParentSubModule.SubSystems.ScenarioSys
  if not ScenarioSys then
    _SP.Logger.Log("[Linc] c_UMG_Scenario_InteractingObjectList:OnOptionDragMove - ScenarioSys is nil")
    return
  end
  local PlayerManager = ScenarioSys:GetScenarioPlayerManager()
  if not PlayerManager then
    _SP.Logger.Log("[Linc] c_UMG_Scenario_InteractingObjectList:OnOptionDragMove - PlayerManager is nil")
    return
  end
  if not ScenarioSys.OnlyPlayingPlayer then
    _SP.Logger.Log("[Linc] c_UMG_Scenario_InteractingObjectList:OnOptionDragMove - OnlyPlayingPlayer is nil")
    return
  end
  local LookVec = UE.FVector2D(MovedPos.X * 0.1, MovedPos.Y * -0.1)
  PlayerManager:ManualAddLookInput(ScenarioSys.OnlyPlayingPlayer.ScenarioInstanceID, LookVec)
end

function c_UMG_Scenario_InteractingObjectList:OnOptionDragEnd(DelegateID, TouchInfo, TouchPos)
  if TouchInfo.InputKey ~= "LeftMouseButton" then
    return
  end
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnOptionDragEnd - IsDragging=%s TouchPos=(%.2f,%.2f)", tostring(self.IsDragging), TouchPos.X, TouchPos.Y))
  self.bCanDragCamera = false
  self.IsDragging = false
  local Widget
  if self.WidgetBP and self.WidgetBP.UniFallView_Interacting and self.NowEntryIndex then
    Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.NowEntryIndex - 1)
  end
  self:HideMobileOptionOverlays(Widget)
end

function c_UMG_Scenario_InteractingObjectList:DoNothing(DelegateID, Widget, index)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:DoNothing - Index = %d", index or -1))
  self:HideMobileOptionOverlays(Widget)
end

function c_UMG_Scenario_InteractingObjectList:AutoSelectOptions(SelectedIndex)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:AutoSelectOptions - SelectedIndex = %d", SelectedIndex))
  self:ExecutePreExecutePickOption(SelectedIndex)
end

function c_UMG_Scenario_InteractingObjectList:PressAnimPlayEnd(SelectedIndex)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:PressAnimPlayEnd - SelectedIndex = %d", SelectedIndex))
  self:PlayAllCommonOutBeforePick(SelectedIndex)
end

function c_UMG_Scenario_InteractingObjectList:OnClickedButtonItem(DelegateID, Index)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnClickedButtonItem, Index = %d", Index))
  if not Index or not self.lines[Index] then
    return
  end
  local Widget
  if self.WidgetBP and self.WidgetBP.UniFallView_Interacting and Index then
    Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index - 1)
  end
  if not self:IsCurrentFocusedEntry(Index) then
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnClickedButtonItem - IgnoreUnfocusedIndex = %d, FocusedIndex = %d, PendingIndex = %d", Index, self.FocusedEntryIndex or -1, self.PendingFocusIndex or -1))
    return
  end
  if self.IsDragging then
    _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:OnClickedButtonItem return, IsDragging is true.")
    self:HideMobileOptionOverlays(Widget)
    return
  end
  self:HideMobileOptionOverlays(Widget)
  self:ExecutePreExecutePickOption(Index)
end

function c_UMG_Scenario_InteractingObjectList:ExecutePreExecutePickOption(Index)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:ExecutePreExecutePickOption, Index = %d", Index))
  if not self:TryBeginPickOption(Index, "ExecutePreExecutePickOption") then
    return
  end
  self:PlayAllCommonOutBeforePick(Index)
end

function c_UMG_Scenario_InteractingObjectList:TryBeginPickOption(Index, LogPrefix)
  if self.IsPickingOption then
    _SP.Logger.Log("c_UMG_Scenario_InteractingObjectList:" .. LogPrefix .. " return, IsPickingOption is true.")
    return false
  end
  if self.lines[Index] ~= nil and self.lines[Index].lock then
    _SP.Logger.Log(string.format("c_UMG_Scenario_InteractingObjectList:%s return, Item is lock.", LogPrefix))
    return false
  end
  if not self.AnimCommonInFinished then
    _SP.Logger.Log(string.format("c_UMG_Scenario_InteractingObjectList:%s return, AnimCommonIn not Finished.", LogPrefix))
    return false
  end
  self.IsPickingOption = true
  self.lines = {}
  self:ResetOptionAutoChooseCountdown()
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:%s - BeginPickOptionSuccess, Index = %d", LogPrefix, Index))
  return true
end

function c_UMG_Scenario_InteractingObjectList:PlayAllCommonOutBeforePick(SelectedIndex)
  local CommonOutAnimEndTime = 0.1
  local ItemsNum = self.WidgetBP.UniFallView_Interacting:GetListItems()
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:PlayAllCommonOutBeforePick - SelectedIndex = %d, ItemsNum = %d, CommonOutAnimEndTime = %.2f", SelectedIndex, ItemsNum, CommonOutAnimEndTime))
  for i = 1, ItemsNum do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    if Widget then
      _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:PlayAllCommonOutBeforePick - StopCommonIn, Index = %d", i))
      Widget:StopAnimation(Widget.Common_In)
      self:HideMobileOptionOverlays(Widget)
      if Widget.Common_Out then
      end
    end
  end
  self.ViewModel:StartTimer_Callback(CommonOutAnimEndTime, self, self.ExecutePickOption, {SelectedIndex})
  _SP.AudioUtil.PlayAudioAt2DSync(14359)
end

function c_UMG_Scenario_InteractingObjectList:ExecutePickOption(SelectedIndex)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnPickOption, Index = %d", SelectedIndex))
  self.ParentSubModule.SubSystems.ScenarioUISys:HideOptions()
  if self.OnPickOption then
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:ExecutePickOption - ExecuteCallback, SelectedIndex = %d", SelectedIndex))
    self.OnPickOption:ExecuteIfBind(SelectedIndex)
    self.OnPickOption = nil
  else
    _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:ExecutePickOption - OnPickOption is nil, SelectedIndex = %d", SelectedIndex))
  end
  self.IsPickingOption = false
end

function c_UMG_Scenario_InteractingObjectList:GetConfirmKeyRichText()
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 1 == DeviceType then
    return self:MatchKeyImg(_SP.GameSettingSystem:GetSettingValue(110011))
  elseif 2 == DeviceType then
    if not self.GameSettingSubModule then
      _SP.Logger.LogWarn("c_UMG_Scenario_InteractingObjectList:GetConfirmKeyRichText GameSettingSubModule is nil")
      return ""
    end
    return self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("Gamepad_A"))
  end
  return ""
end

function c_UMG_Scenario_InteractingObjectList:RefreshBindKeyState()
  if not self.GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_MainHeadList:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  local keyRichText = self:GetConfirmKeyRichText()
  local Len = self.WidgetBP.UniFallView_Interacting:GetListItems()
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:RefreshBindKeyState - DeviceType = %s, ItemsNum = %d, KeyRichText = %s", tostring(DeviceType), Len, tostring(keyRichText)))
  for i = 1, Len do
    local headItem = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    if headItem then
      headItem.SPRichTextBlock_114:SetText(keyRichText)
      self:HideMobileOptionOverlays(headItem)
    end
  end
  local Item = self.NowEntryIndex - 1
  local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Item)
  if Widget then
    if "" ~= keyRichText then
      Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:HideMobileOptionOverlays(Widget)
  end
end

function c_UMG_Scenario_InteractingObjectList:MatchKeyImg(keyName)
  local parts = {}
  if "None" == keyName then
    parts[1] = ""
  else
    parts[1] = "<img id=\""
    parts[2] = keyName
    parts[3] = "\"/>"
  end
  return table.concat(parts)
end

function c_UMG_Scenario_InteractingObjectList:UnRegisterAllCppDelegate()
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:UnRegisterAllCppDelegate - BindNum = %d", #self.btnBinds))
  for i in pairs(self.btnBinds) do
    if self.btnBinds[i] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[i].OnClicked)
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[i].OnHovered)
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[i].OnUnhovered)
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[i].OnPressed)
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnBinds[i].OnReleased)
      self.btnBinds[i] = nil
    end
  end
  self.btnBinds = {}
end

function c_UMG_Scenario_InteractingObjectList:GetScrollRichText()
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  local scrollRichText = ""
  if 1 == DeviceType then
    scrollRichText = self:MatchKeyImg("MouseWheelAxis")
  elseif 2 == DeviceType then
    scrollRichText = self:MatchKeyImg("Gamepad_LeftY")
  end
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:GetScrollRichText - DeviceType = %s, ScrollRichText = %s", tostring(DeviceType), tostring(scrollRichText)))
  return scrollRichText
end

function c_UMG_Scenario_InteractingObjectList:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  _SP.Logger.Log(string.format("[Linc] c_UMG_Scenario_InteractingObjectList:OnKeyHappened_UIManager - bIsTrigger = %s, InputLogicKey = %s, NowEntryIndex = %d", tostring(bIsTrigger), tostring(UIInputEvent.InputLogicKey), self.NowEntryIndex or -1))
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    return false
  end
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_W then
      self:OnSelectPreOption(true)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_S then
      self:OnSelectNextOption(true)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel then
      if 0 ~= UIInputEvent.AxisValue.X then
        local ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
        if ScenarioUISys and not ScenarioUISys:GetLastMouseCursorState() then
          self:OnMouseWheel_Final(UIInputEvent.AxisValue.X)
        end
      end
      return true
    end
  end
  return false
end

function c_UMG_Scenario_InteractingObjectList:OnInputDeviceChanged(DeviceType)
  if 1 ~= DeviceType then
    self:ResetOptionNavigationMouseState()
  end
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Interacting then
    return
  end
  if 1 == DeviceType then
    local ScrollRichText = self:MatchKeyImg("MouseWheelAxis")
    local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
    for i = 1, Count do
      local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
      if Widget then
        Widget.Txt_scroll:SetText(ScrollRichText)
        self:HideMobileOptionOverlays(Widget)
      end
    end
  elseif 2 == DeviceType then
    local ScrollRichText = self:MatchKeyImg("Gamepad_LeftY")
    local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
    for i = 1, Count do
      local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
      if Widget then
        Widget.Txt_scroll:SetText(ScrollRichText)
        self:HideMobileOptionOverlays(Widget)
      end
    end
  else
    local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
    for i = 1, Count do
      local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
      self:HideMobileOptionOverlays(Widget)
    end
  end
  if 2 == DeviceType then
    if self.bOptionListReady then
      local TargetIndex = self.PendingFocusIndex or self.NowEntryIndex
      self:RestoreNavigationFocus(TargetIndex)
    end
  else
    self.FocusedEntryIndex = nil
    self.PendingFocusIndex = nil
    self:RefreshFocusOverlay(nil)
  end
end

return c_UMG_Scenario_InteractingObjectList
