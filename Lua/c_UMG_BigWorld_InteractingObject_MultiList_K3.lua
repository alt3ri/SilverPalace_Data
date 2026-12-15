local c_UMG_BigWorld_InteractingObject_MultiList_K3 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local LOG_TAG = "[MultiListK3]"
local INTERACTION_COOLDOWN_SECONDS = 0.3
local ENTRY_ANIMATION_NAMES = {
  "Item_In",
  "Item_Out",
  "Next_In",
  "Next_Out",
  "Hover_In",
  "Hover_Out",
  "Press",
  "Focus",
  "Disperse",
  "Reset_UnHover",
  "Reset_Hover",
  "Reset_Size",
  "Common_Reset",
  "Release",
  "Reset"
}
local ENTRY_WIDGET_DEFAULT_RENDER_STATES = {
  {
    Name = "SizeBox_Root",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "Overlay_All",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "Overlay_Main",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "Image_Line",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "Image_Bg_Normal",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1,
    MaterialScalars = {DissolveProgress = 0.5}
  },
  {
    Name = "SizeBox_0",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "Image_Icon_Line",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "TextBlock_Action",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "Overlay_Txt",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "Panel_Choose_Bg",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "Image_Choose",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 1
  },
  {
    Name = "Image_Choose_Glow",
    Visibility = "Collapsed",
    RenderOpacity = 1
  },
  {
    Name = "Image_Bg_Press",
    Visibility = "SelfHitTestInvisible",
    RenderOpacity = 0
  },
  {
    Name = "Overlay_Choose",
    Visibility = "Collapsed",
    RenderOpacity = 1
  },
  {
    Name = "Overlay_Hover",
    Visibility = "Collapsed",
    RenderOpacity = 1
  },
  {
    Name = "Overlay_Focus",
    Visibility = "Collapsed",
    RenderOpacity = 1
  },
  {
    Name = "Txt_scroll",
    Visibility = "Collapsed",
    RenderOpacity = 1
  }
}

local function GetSlateVisibility(VisibilityName)
  if "Collapsed" == VisibilityName then
    return UE.ESlateVisibility.Collapsed
  elseif "SelfHitTestInvisible" == VisibilityName then
    return UE.ESlateVisibility.SelfHitTestInvisible
  elseif "HitTestInvisible" == VisibilityName then
    return UE.ESlateVisibility.HitTestInvisible
  elseif "Visible" == VisibilityName then
    return UE.ESlateVisibility.Visible
  end
  return nil
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:LogUIState(Context, ExtraInfo)
  local Parts = {}
  local DataList = self.UIActionSystem:GetShowDataList()
  for Index, Value in ipairs(DataList) do
    table.insert(Parts, string.format("%d:H%d,S%d", Index, Value.HandleID, Value.State or -1))
  end
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " %s | ItemCount=%d ChoiceIndex=%s WidgetEntries=%d CanIn=%s%s | List[%s]", tostring(Context), self.ItemCount or 0, tostring(self.ChoiceIndex), self.WidgetBP and self.WidgetBP.UniFallView_Interacting:GetEntryListNum() or -1, tostring(self.IsUIActionCanIn), ExtraInfo and " | " .. ExtraInfo or "", #Parts > 0 and table.concat(Parts, "; ") or "empty")
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:StopInteractingEntryAnimations(Widget)
  if not Widget then
    return
  end
  for _, AnimationName in ipairs(ENTRY_ANIMATION_NAMES) do
    self:StopUserWidgetAnimation(Widget, AnimationName)
  end
  Widget:StopAllAnimations()
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:UnlockClick(Context)
  if self.CantReleased or self.NeedUpdate then
    self:LogUIState(Context or "UnlockClick", "CantReleased=" .. tostring(self.CantReleased) .. " NeedUpdate=" .. tostring(self.NeedUpdate))
  end
  self.CantReleased = false
  self.NeedUpdate = false
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:GetEntryChildWidget(Widget, ChildName)
  if not Widget or not ChildName then
    return nil
  end
  local ChildWidget = Widget[ChildName]
  if not ChildWidget and Widget.GetWidgetFromName then
    ChildWidget = Widget:GetWidgetFromName(ChildName)
  end
  return ChildWidget
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:ResetEntryWidgetRenderState(Widget)
  if not Widget then
    return
  end
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if Widget.SetRenderOpacity then
    Widget:SetRenderOpacity(1)
  end
  for _, State in ipairs(ENTRY_WIDGET_DEFAULT_RENDER_STATES) do
    local ChildWidget = self:GetEntryChildWidget(Widget, State.Name)
    if ChildWidget then
      local Visibility = GetSlateVisibility(State.Visibility)
      if Visibility then
        ChildWidget:SetVisibility(Visibility)
      end
      if State.RenderOpacity ~= nil then
        ChildWidget:SetRenderOpacity(State.RenderOpacity)
      end
      if State.MaterialScalars and ChildWidget.GetDynamicMaterial then
        local DynamicMaterial = ChildWidget:GetDynamicMaterial()
        if DynamicMaterial then
          for ParamName, ParamValue in pairs(State.MaterialScalars) do
            DynamicMaterial:SetScalarParameterValue(ParamName, ParamValue)
          end
        end
      end
    end
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:ResetInteractingEntryWidget(Widget)
  if not Widget then
    return
  end
  self.EntryPlaybacks[Widget] = nil
  if self.ClickWidget == Widget then
    self.ClickToken = (self.ClickToken or 0) + 1
    self.ClickWidget = nil
    self:UnlockClick("ResetEntry.UnlockClick")
  end
  self:StopInteractingEntryAnimations(Widget)
  self:ResetEntryWidgetRenderState(Widget)
  Widget:PlayAnimation(Widget.Reset)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:ResetAllInteractingEntryWidgets()
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Interacting then
    return
  end
  local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  for i = 1, Count do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    self:ResetInteractingEntryWidget(Widget)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnInitialize()
  self.DisplaySnapshot = nil
  self.DisplayedHandleMap = {}
  self.EntryPlaybacks = {}
  self.EntryPlaybackToken = 0
  self.ListPlaybackToken = 0
  self.bPendingRefresh = false
  self.bListUnInitializing = false
  self.GeneratedVMBindInfo_ReadOnly = {
    CoverButton_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MobileDragSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.UIActionSystem = self.ParentSubModule:GetSubModuleSystem("UIActionSystem")
  self.SubModuleConfig = self.UIActionSystem.SubModuleConfig
  self.OnAddHandle = self.UIActionSystem:BindOnAddUIAction(self, self.AddUIActiveItem)
  self.OnRemoveHandle = self.UIActionSystem:BindOnRemoveUIAction(self, self.RemoveUIActiveItem)
  self.OnRefreshHandle = self.UIActionSystem:BindOnRefreshUIAction(self, self.RefreshAllUIActiveItems)
  self.BindIndexMap = {}
  self.BindHandlers = {}
  self.RemoveList = {}
  self:BindCustomView_InteractingList()
  self.IsUIActionCanIn = true
  self.ItemCount = 0
  self.bMouseEnterList = false
  self.IsCanShow = false
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if self.UIControllerSubModule and self.UIControllerSubModule.Delegate_OnMainUIActive then
    self.Bind_OnMainUIActive = self.UIControllerSubModule.Delegate_OnMainUIActive:Register(self, self.HUDActive)
  else
    self.IsCanShow = true
  end
  self.CurNavigationContextID = 0
  self.OnWorldStateEnterHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:HUDActive()
  if not self.IsCanShow then
    _SP.Logger.Log("c_UMG_BigWorld_InteractingObject_MultiList_K3:HUDActive")
    self.IsCanShow = true
    if self.ItemCount > 0 then
      self.ParentSubModule:OpenWidget(self.WidgetName)
      if self.WidgetBP then
        self.WidgetBP:StopAnimation(self.WidgetBP.Widget_Out)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Widget_In)
      end
    end
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnUnInitialize()
  self.bListUnInitializing = true
  self:InvalidateDisplayPlayback()
  self.DisplaySnapshot = nil
  self.DisplayedHandleMap = {}
  self.PendingSelectedHandleID = nil
  self.SelectedHandleID = nil
  self.bPendingRefresh = false
  self:UnBindCustomView_InteractingList()
  self:UnBindGamePadRightAxisInput()
  self.UIActionSystem:UnBindOnAddUIAction(self.OnAddHandle)
  self.UIActionSystem:UnBindOnRemoveUIAction(self.OnRemoveHandle)
  self.UIActionSystem:UnBindOnRefreshUIAction(self.OnRefreshHandle)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.Bind_OnMainUIActive then
    self.UIControllerSubModule.Delegate_OnMainUIActive:UnRegister(self.Bind_OnMainUIActive)
    self.Bind_OnMainUIActive = nil
  end
  if nil ~= self.OnWorldStateEnterHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterHandle)
    self.OnWorldStateEnterHandle = nil
  end
  self.IsCanShow = nil
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnShow()
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if InputSystemSubModule then
    InputSystemSubModule:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CommonInteract, true, self, self.OnQuickKeyPressed)
    InputSystemSubModule:SetPlayControlKeyEnableAtStateToCPP(false, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.Normal, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel)
  end
  self:ResetAllInteractingEntryWidgets()
  for Index, Data in ipairs(self.UIActionSystem:GetShowDataList()) do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index - 1)
    if Widget and (Data.State == self.SubModuleConfig.ShowState.Logging or Data.State == self.SubModuleConfig.ShowState.OnDisplay) then
      self:RestoreEntryDisplay(Widget, Index)
    end
  end
  self:DeviceTypeChange(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.DeviceTypeChange)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnHidden()
  self:InvalidateDisplayPlayback()
  self.DisplaySnapshot = nil
  self.DisplayedHandleMap = {}
  self.bPendingRefresh = false
  self.SelectedHandleID = nil
  self.PendingSelectedHandleID = nil
  self.IsUIActionCanIn = true
  self.CantReleased = false
  self.NeedUpdate = false
  self.UIActionSystem:SelectUIActionByHandleID(nil)
  self:ResetAllInteractingEntryWidgets()
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if InputSystemSubModule then
    InputSystemSubModule:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CommonInteract, true, self)
    InputSystemSubModule:SetPlayControlKeyEnableAtStateToCPP(true, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.Normal, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel)
    InputSystemSubModule:SetPlayControlKeyEnableAtStateToCPP(true, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NPCInteractive, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel)
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:InvalidateDisplayPlayback()
  self.ListPlaybackToken = self.ListPlaybackToken + 1
  self.EntryPlaybacks = {}
  self.ClickToken = (self.ClickToken or 0) + 1
  self.ClickWidget = nil
  self.ReleasedHandleID = nil
  self:UnlockClick("InvalidateDisplayPlayback")
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:IsCurrentAnimationEnd()
  local Context = self.AnimationEndContext
  return not self.bListUnInitializing and (not Context or Context.bCurrentPlayback ~= false and Context.Reason ~= "Cancelled")
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:BeginEntryPlayback(Widget, HandleID, Phase)
  self.EntryPlaybackToken = self.EntryPlaybackToken + 1
  self.EntryPlaybacks[Widget] = {
    HandleID = HandleID,
    Token = self.EntryPlaybackToken,
    Phase = Phase
  }
  return self.EntryPlaybackToken
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:IsCurrentEntryPlayback(Widget, HandleID, Token, Phase)
  local Playback = self.EntryPlaybacks[Widget]
  local Index = self.BindIndexMap[Widget]
  return self:IsCurrentAnimationEnd() and nil ~= Playback and Playback.HandleID == HandleID and Playback.Token == Token and Playback.Phase == Phase and nil ~= Index and self.UIActionSystem:GetShowDataHandleIdByIndex(Index + 1) == HandleID
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:CaptureDisplaySnapshot()
  local DataList = self.UIActionSystem:GetShowDataList()
  if self.ItemCount ~= #DataList then
    self.DisplaySnapshot = nil
    return
  end
  local Snapshot = {}
  for Index, Data in ipairs(DataList) do
    if not self.DisplayedHandleMap[Data.HandleID] or Data.NeedRemove or Data.State >= self.SubModuleConfig.ShowState.OutStart then
      self.DisplaySnapshot = nil
      return
    end
    Snapshot[Index] = {
      HandleID = Data.HandleID,
      InstanceID = Data.InstanceID,
      ActionName = Data.ActionName,
      ActionIcon = Data.ActionIcon,
      ShowPriority = Data.ShowPriority
    }
  end
  self.DisplaySnapshot = Snapshot
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:IsSameDisplaySnapshot()
  local Snapshot = self.DisplaySnapshot
  local DataList = self.UIActionSystem:GetShowDataList()
  if not Snapshot or self.ItemCount ~= #DataList or #Snapshot ~= #DataList or self.WidgetBP.UniFallView_Interacting:GetEntryListNum() ~= #DataList then
    return false
  end
  for Index, Data in ipairs(DataList) do
    local Previous = Snapshot[Index]
    if Data.NeedRemove or Data.State >= self.SubModuleConfig.ShowState.OutStart or Previous.HandleID ~= Data.HandleID or Previous.InstanceID ~= Data.InstanceID or Previous.ActionName ~= Data.ActionName or Previous.ActionIcon ~= Data.ActionIcon or Previous.ShowPriority ~= Data.ShowPriority then
      return false
    end
  end
  return true
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:AddUIActiveItem(index, InData)
  if not self.IsUIActionCanIn then
    self.bPendingRefresh = true
    self:LogUIState("AddUIActiveItem.Skip", "CanIn=false Index=" .. tostring(index))
    return
  end
  if not InData or InData.NeedRemove or InData.State >= self.SubModuleConfig.ShowState.OutStart or self.UIActionSystem:GetShowDataHandleIdByIndex(index) ~= InData.HandleID then
    return
  end
  if self.DisplayedHandleMap[InData.HandleID] then
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(index - 1)
    if Widget then
      self:UpdateUIAction(index, Widget)
      self:PlayUIActiveItemInAnimation(Widget, index)
    end
    self:CaptureDisplaySnapshot()
    return
  end
  self.DisplayedHandleMap[InData.HandleID] = true
  if 0 == self.ItemCount and self.IsCanShow then
    self.ParentSubModule:OpenWidget(self.WidgetName)
    self.WidgetBP:StopAnimation(self.WidgetBP.Widget_Out)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Widget_In)
  end
  self.ItemCount = self.ItemCount + 1
  local ShowLength = self.UIActionSystem:GetShowLength()
  local len = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  if ShowLength > len then
    self.WidgetBP.UniFallView_Interacting:AddItem(0)
  end
  if 1 == self.ItemCount then
    self:SwitchUIActionByIndex(self:FindNextAction(1), true)
  end
  local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(index - 1)
  if Widget then
    self:UpdateUIAction(index, Widget)
    self:PlayUIActiveItemInAnimation(Widget, index)
  end
  self:UpdateChoiceWidget()
  self:LogUIState("AddUIActiveItem", "Index=" .. tostring(index) .. " HandleID=" .. tostring(InData and InData.HandleID))
  self:TrySetNavigationContextId()
  self:CaptureDisplaySnapshot()
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:RemoveUIActiveItem(index)
  if not self.IsUIActionCanIn then
    self.bPendingRefresh = true
    self:LogUIState("RemoveUIActiveItem.Skip", "CanIn=false Index=" .. tostring(index))
    return
  end
  local HandleID = self.UIActionSystem:GetShowDataHandleIdByIndex(index)
  if not HandleID or not self.DisplayedHandleMap[HandleID] then
    return
  end
  self.DisplayedHandleMap[HandleID] = nil
  self.DisplaySnapshot = nil
  self:LogUIState("RemoveUIActiveItem.Before", "Index=" .. tostring(index))
  self.ItemCount = self.ItemCount - 1
  if 0 == self.ItemCount then
    self:PlayWidgetOutAnimation()
    return
  end
  local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(index - 1)
  if Widget then
    self:PlayUIActiveItemEndAnimation(Widget, index)
    if self.ChoiceIndex == index then
      self:SwitchUIActionByIndex(self:FindNextAction(index))
    end
    self:UpdateChoiceWidget()
  end
  if index == self.ChoiceIndex then
    self:SwitchUIActionByIndex(self:FindNextAction(index), true)
  end
  self:ValidateAndFixChoiceIndex()
  self:LogUIState("RemoveUIActiveItem.End", "Index=" .. tostring(index))
  self:TrySetNavigationContextId()
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:UpdateUIActiveItem(InDatas)
  for Index, InData in pairs(InDatas) do
    self:AddUIActiveItem(Index, InData)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:RefreshAllUIActiveItems()
  if not self.IsUIActionCanIn then
    self.bPendingRefresh = true
    self:LogUIState("RefreshAll.Skip", "CanIn=false")
    return
  end
  if 0 == self.UIActionSystem:GetShowLength() and 0 == self.ItemCount and 0 == self.WidgetBP.UniFallView_Interacting:GetEntryListNum() then
    self:SwitchUIActionByIndex(nil, true)
    self:TrySetNavigationContextId()
    return
  end
  if self:IsSameDisplaySnapshot() then
    for Index, Data in ipairs(self.UIActionSystem:GetShowDataList()) do
      local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index - 1)
      if Widget then
        self:UpdateUIAction(Index, Widget)
      end
    end
    self:ValidateAndFixChoiceIndex()
    self:UpdateChoiceWidget()
    self:TrySetNavigationContextId()
    self:LogUIState("RefreshAll.KeepDisplay")
    return
  end
  local SelectedHandleID = self.SelectedHandleID
  self:InvalidateDisplayPlayback()
  self.DisplaySnapshot = nil
  self.DisplayedHandleMap = {}
  self:LogUIState("RefreshAll.Before")
  self.ItemCount = 0
  self.ChoiceIndex = nil
  self:ResetAllInteractingEntryWidgets()
  self.WidgetBP.UniFallView_Interacting:ClearItems()
  if self.UIActionSystem:GetShowLength() <= 0 then
    self:LogUIState("RefreshAll.CloseWidget")
    self:PlayWidgetOutAnimation()
    return
  end
  self:UpdateUIActiveItem(self.UIActionSystem:GetShowDataList())
  local SelectedIndex = SelectedHandleID and self.UIActionSystem:GetShowIndextByHandleID(SelectedHandleID)
  if self:IsValidShowIndex(SelectedIndex) then
    self:SwitchUIActionByIndex(SelectedIndex, true)
  end
  self:ValidateAndFixChoiceIndex()
  self:LogUIState("RefreshAll.End")
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:IsValidShowIndex(Index)
  if nil == Index then
    return false
  end
  local State = self.UIActionSystem:GetShowDataStateByIndex(Index)
  return nil ~= State and State < self.SubModuleConfig.ShowState.OutStart
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:ValidateAndFixChoiceIndex()
  local OldChoiceIndex = self.ChoiceIndex
  if self.ItemCount <= 0 then
    self:SwitchUIActionByIndex(nil, true)
    if nil ~= OldChoiceIndex then
      self:LogUIState("ValidateChoice", string.format("ItemCount=0, reset ChoiceIndex %s->nil", tostring(OldChoiceIndex)))
    end
    return
  end
  if self:IsValidShowIndex(self.ChoiceIndex) then
    return
  end
  local ValidIndex = self:FindNextAction(1)
  if ValidIndex then
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " ValidateChoice.Fix | ChoiceIndex %s -> %s", tostring(OldChoiceIndex), tostring(ValidIndex))
    self:SwitchUIActionByIndex(ValidIndex, true)
  else
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " ValidateChoice.Clear | ChoiceIndex %s -> nil (no valid action)", tostring(OldChoiceIndex))
    self.ChoiceIndex = nil
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:ResolveActionIndex(Index, Widget)
  local RawIndex = Index
  if Widget then
    local BoundIndex = self.BindIndexMap[Widget]
    if nil ~= BoundIndex and self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(BoundIndex) == Widget and self:IsValidShowIndex(BoundIndex + 1) then
      return BoundIndex + 1
    end
  end
  if self:IsValidShowIndex(Index) then
    return Index
  end
  local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  if Widget then
    for i = 0, Count - 1 do
      if self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i) == Widget then
        local ListIndex = i + 1
        if self:IsValidShowIndex(ListIndex) then
          _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " ResolveIndex.ByWidget | Raw=%s -> %s (ListPos=%d)", tostring(RawIndex), tostring(ListIndex), i)
          return ListIndex
        end
        break
      end
    end
  end
  if 1 == Count then
    local SingleIndex = self:FindNextAction(1)
    if SingleIndex then
      _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " ResolveIndex.SingleItem | Raw=%s Choice=%s -> %s", tostring(RawIndex), tostring(self.ChoiceIndex), tostring(SingleIndex))
      return SingleIndex
    end
  end
  local ResolvedIndex = self:FindNextAction(self.ChoiceIndex or 1)
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " ResolveIndex.Fallback | Raw=%s Choice=%s -> %s WidgetEntries=%d", tostring(RawIndex), tostring(self.ChoiceIndex), tostring(ResolvedIndex), Count)
  return ResolvedIndex
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:PlayWidgetOutAnimation()
  if not self.IsUIActionCanIn then
    return
  end
  self:InvalidateDisplayPlayback()
  local Token = self.ListPlaybackToken
  self.PendingSelectedHandleID = self.SelectedHandleID
  self.DisplaySnapshot = nil
  self.DisplayedHandleMap = {}
  self:LogUIState("PlayWidgetOut.Before")
  if self.ItemCount > 0 then
    self.ItemCount = 0
  end
  self.ChoiceIndex = nil
  self.IsUIActionCanIn = false
  self.WidgetBP:StopAnimation(self.WidgetBP.Widget_In)
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Widget_Out",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false
    },
    LuaObject = self,
    Callback = self.WidgetOutEnd,
    CallbackParams = {Token}
  }
  self.UIActionSystem:ClearAllUIAction()
  if not self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args) then
    self:WidgetOutEnd(Token)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:WidgetOutEnd(Token)
  if Token ~= self.ListPlaybackToken or self.IsUIActionCanIn or not self:IsCurrentAnimationEnd() then
    return
  end
  self:LogUIState("WidgetOutEnd.Before")
  self:ResetWidgetData()
  if self.UIActionSystem:GetShowLength() > 0 then
    self:UpdateUIActiveItem(self.UIActionSystem:GetShowDataList())
    local SelectedIndex = self.PendingSelectedHandleID and self.UIActionSystem:GetShowIndextByHandleID(self.PendingSelectedHandleID)
    if self:IsValidShowIndex(SelectedIndex) then
      self:SwitchUIActionByIndex(SelectedIndex, true)
    end
    self.PendingSelectedHandleID = nil
    self:LogUIState("WidgetOutEnd.Reopen")
  else
    self:LogUIState("WidgetOutEnd.CloseWidget")
    self.ParentSubModule:CloseWidget(self.WidgetName)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:ResetWidgetData()
  self:InvalidateDisplayPlayback()
  self.DisplaySnapshot = nil
  self.DisplayedHandleMap = {}
  self.bPendingRefresh = false
  self.IsUIActionCanIn = true
  self.CantReleased = false
  self.NeedUpdate = false
  self.ItemCount = 0
  self.ChoiceIndex = nil
  self.RemoveList = {}
  self.UIActionSystem:UpdateAllUIAction()
  self:ResetAllInteractingEntryWidgets()
  self.WidgetBP.UniFallView_Interacting:ClearItems()
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:SyncSelectedFocus()
  local View = self.WidgetBP and self.WidgetBP.UniFallView_Interacting
  if not View then
    return
  end
  if self.ChoiceIndex then
    local Widget = View:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
    if Widget then
      _SP.UIManager:SwitchFocus(Widget)
      return
    end
  end
  _SP.UIManager:SwitchFocus(View)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:SwitchUIActionByIndex(InIndex, IsNeedUpData)
  local HandleID = InIndex and self.UIActionSystem:GetShowDataHandleIdByIndex(InIndex)
  if not IsNeedUpData and self.ChoiceIndex == InIndex and self.SelectedHandleID == HandleID then
    self:UpdateChoiceWidget()
    self:SyncSelectedFocus()
    return
  end
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " SwitchChoice | %s -> %s Force=%s", tostring(self.ChoiceIndex), tostring(InIndex), tostring(true == IsNeedUpData))
  if self.ChoiceIndex then
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
    if Widget then
      Widget:StopAnimation(Widget.Hover_In)
      Widget:PlayAnimation(Widget.Hover_Out)
    end
  end
  if self.ChoiceIndex ~= InIndex or self.SelectedHandleID ~= HandleID then
    self.UIActionSystem:SelectUIActionByHandleID(InIndex)
  end
  self.ChoiceIndex = InIndex
  self.SelectedHandleID = HandleID
  if self.ChoiceIndex then
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
    if not Widget then
      self.WidgetBP.UniFallView_Interacting:BP_ScrollItemIntoView(self.ChoiceIndex - 1)
      Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
    end
    if Widget then
      Widget.Txt_scroll:SetVisibility(self.ItemCount > 1 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      Widget:StopAnimation(Widget.Hover_Out)
      Widget:PlayAnimation(Widget.Hover_In)
    end
  end
  self:UpdateChoiceWidget()
  self:SyncSelectedFocus()
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:PlayUIActiveItemInAnimation(Widget, Index)
  local InData = self.UIActionSystem:GetShowDataByIndex(Index)
  if not InData or InData.State >= self.SubModuleConfig.ShowState.OutStart then
    return
  end
  Widget = Widget or self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  local Playback = self.EntryPlaybacks[Widget]
  if Playback and Playback.HandleID == InData.HandleID and (Playback.Phase == "In" or Playback.Phase == "Display") then
    return
  end
  if InData.State ~= self.SubModuleConfig.ShowState.LogStart then
    self:RestoreEntryDisplay(Widget, Index)
    return
  end
  local Token = self:BeginEntryPlayback(Widget, InData.HandleID, "In")
  self:StopUserWidgetAnimation(Widget, "Item_Out")
  self:StopUserWidgetAnimation(Widget, "Next_Out")
  self:StopUserWidgetAnimation(Widget, "Release")
  Widget:StopAllAnimations()
  self:ResetEntryWidgetRenderState(Widget)
  if self.ChoiceIndex == Index then
    self:SwitchUIActionByIndex(Index, true)
  else
    Widget:StopAnimation(Widget.Hover_In)
    Widget:PlayAnimation(Widget.Reset_UnHover)
  end
  self:UpdateChoiceWidget()
  local Args = {
    WidgetBP = Widget,
    AnimationName = "",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false
    },
    LuaObject = self,
    Callback = self.AnimInPlayEnd,
    CallbackParams = {
      InData.HandleID,
      Widget,
      Token
    }
  }
  local ShowIndex = self.UIActionSystem:GetShowIndextByHandleID(InData.HandleID)
  if 1 == ShowIndex then
    Args.AnimationName = "Item_In"
    Widget:PlayAnimation(Widget.Reset_Size)
  else
    Widget.Overlay_All:SetRenderOpacity(0)
    Args.AnimationName = "Next_In"
  end
  self.UIActionSystem:SwitchUIActionState(InData.HandleID, self.SubModuleConfig.ShowState.Logging)
  if not self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args) then
    _SP.Logger.LogWarn(LOG_TAG .. " EntryIn failed HandleID=%s", tostring(InData.HandleID))
    self:RestoreEntryDisplay(Widget, Index)
  end
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " EntryIn | HandleID=%s Token=%s", tostring(InData.HandleID), tostring(Token))
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:RestoreEntryDisplay(Widget, Index)
  local InData = self.UIActionSystem:GetShowDataByIndex(Index)
  if not (Widget and InData) or InData.State >= self.SubModuleConfig.ShowState.OutStart then
    return
  end
  self.EntryPlaybacks[Widget] = nil
  self:StopInteractingEntryAnimations(Widget)
  self:ResetEntryWidgetRenderState(Widget)
  local Animation = 1 == Index and Widget.Item_In or Widget.Next_In
  Widget:PlayAnimation(Widget.Reset_Size)
  if Animation then
    local EndTime = Animation:GetEndTime()
    Widget:PlayAnimationTimeRange(Animation, math.max(0, EndTime - 0.01), EndTime, 1, UE.EUMGSequencePlayMode.Forward)
  end
  self.UIActionSystem:SwitchUIActionState(InData.HandleID, self.SubModuleConfig.ShowState.OnDisplay)
  self:BeginEntryPlayback(Widget, InData.HandleID, "Display")
  self:UpdateSingleChoiceWidget(Index, Widget, _SP.GameSettingSystem:GetCurrentInputDevice())
  if self.ChoiceIndex == Index then
    self:SwitchUIActionByIndex(Index, true)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:AnimInPlayEnd(HandleID, Widget, Token)
  if not Widget or not self:IsCurrentEntryPlayback(Widget, HandleID, Token, "In") then
    return
  end
  local Index = self.UIActionSystem:GetShowIndextByHandleID(HandleID)
  if not Index then
    return
  end
  local InData = self.UIActionSystem:GetShowDataByIndex(Index)
  if InData and InData.HandleID == HandleID and InData.State == self.SubModuleConfig.ShowState.Logging then
    self.UIActionSystem:SwitchUIActionState(InData.HandleID, self.SubModuleConfig.ShowState.OnDisplay)
    self.EntryPlaybacks[Widget].Phase = "Display"
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:PlayUIActiveItemEndAnimation(Widget, index)
  if not Widget then
    return
  end
  local InData = self.UIActionSystem:GetShowDataByIndex(index)
  if not InData or not InData.HandleID then
    self:LogUIState("PlayItemOut.Skip", "Index=" .. tostring(index) .. " HandleID=nil")
    return
  end
  local Playback = self.EntryPlaybacks[Widget]
  if Playback and Playback.HandleID == InData.HandleID and Playback.Phase == "Out" then
    return
  end
  local Token = self:BeginEntryPlayback(Widget, InData.HandleID, "Out")
  local Args = {
    WidgetBP = Widget,
    AnimationName = "",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false
    },
    LuaObject = self,
    Callback = self.AnimOutPlayEnd,
    CallbackParams = {
      index,
      InData.HandleID,
      Widget,
      Token
    }
  }
  self:StopUserWidgetAnimation(Widget, "Item_In")
  self:StopUserWidgetAnimation(Widget, "Next_In")
  self:StopUserWidgetAnimation(Widget, "Release")
  local Index = self.UIActionSystem:GetShowLength()
  if 1 == Index then
    Args.AnimationName = "Item_Out"
    Widget:PlayAnimation(Widget.Reset_Size)
  else
    Args.AnimationName = "Next_Out"
  end
  if not self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args) then
    self:AnimOutPlayEnd(index, InData.HandleID, Widget, Token)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:AnimOutPlayEnd(index, HandleID, Widget, Token)
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Interacting then
    return
  end
  if not HandleID then
    self:LogUIState("AnimOutEnd.Skip", "Index=" .. tostring(index) .. " HandleID=nil")
    return
  end
  if not Widget or not self:IsCurrentEntryPlayback(Widget, HandleID, Token, "Out") then
    return
  end
  index = self.UIActionSystem:GetShowIndextByHandleID(HandleID)
  if not index or self.UIActionSystem:GetShowDataStateByIndex(index) ~= self.SubModuleConfig.ShowState.OutStart then
    return
  end
  local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  if not index or index < 1 or index > Count then
    return
  end
  self.EntryPlaybacks[Widget] = nil
  self.WidgetBP.UniFallView_Interacting:RemoveItemByIndex(index - 1)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:FindNextAction(InIndex)
  local Index = math.max(1, InIndex)
  local MaxLength = self.UIActionSystem:GetShowLength()
  local DataList = self.UIActionSystem:GetShowDataList()
  for i = Index, MaxLength do
    if DataList[i] and DataList[i].State < self.SubModuleConfig.ShowState.OutStart then
      return i
    end
  end
  for i = Index - 1, 1, -1 do
    if DataList[i] and DataList[i].State < self.SubModuleConfig.ShowState.OutStart then
      return i
    end
  end
  return nil
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:BindCustomView_InteractingList()
  self:UnBindCustomView_InteractingList()
  self.BindHandlers.Bind = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Interacting.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.BindHandlers.UnBind = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Interacting.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.BindHandlers.Finished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Interacting.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.BindHandlers.MouseWheel = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.UniFallView_Interacting.BP_OnMouseWheel, self, self.OnListMouseWheel)
  self.BindHandlers.MouseEnter = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.UniFallView_Interacting.BP_OnMouseEnterOrLeave, self, self.OnListMouseEnterOrLeave)
  self.BindHandlers.OnDragSurfaceDrag = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.MobileDragSurface.OnDrag, self, self.OnMobileDragSurfaceDrag)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:UnBindCustomView_InteractingList()
  if self.BindHandlers then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.Bind)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.UnBind)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.Finished)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.MouseWheel)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.MouseEnter)
    if self.BindHandlers.OnDragEnd then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.OnDragEnd)
    end
    if self.BindHandlers.OnDragSurfaceDrag then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.OnDragSurfaceDrag)
    end
    if self.BindHandlers.OnDragSurfaceTwoFingerTouchDrag then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.OnDragSurfaceTwoFingerTouchDrag)
    end
    for Widget, Index in pairs(self.BindIndexMap) do
      self:OnEntryReleased(nil, Index, Widget)
    end
  end
  self.BindIndexMap = {}
  self.BindHandlers = {}
  self.BindHandlers.Item = {}
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnEntryInitialized(DelegateID, Index, Widget)
  if not Widget or not Widget.Button_Item then
    _SP.Logger.Log("OnEntryInitialized: Button_Item missing . Widget=" .. tostring(Widget))
    return
  end
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:OnEntryReleased(DelegateID, Index, Widget)
  self.BindIndexMap[Widget] = Index
  local HandleIndex = Index * 2
  Index = Index + 1
  self.BindHandlers = self.BindHandlers or {}
  self.BindHandlers.Item = self.BindHandlers.Item or {}
  self.BindHandlers.Item[HandleIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, self.OnReleasedButtonItem, Index, Widget)
  self.BindHandlers.Item[HandleIndex + 2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnHovered, self, self.OnHoveredButtonItem, Index, Widget)
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " EntryInit | ListPos=%d ShowIndex=%d HandleID=%s", Index - 1, Index, tostring(self.UIActionSystem:GetShowDataHandleIdByIndex(Index)))
  local InData = self.UIActionSystem:GetShowDataByIndex(Index)
  if not InData then
    self.RemoveList = self.RemoveList or {}
    table.insert(self.RemoveList, Index - 1)
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.SPRichTextBlock_114:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(1000012126)))
  self:UpdateUIActionDeviceType(DeviceType, Widget)
  self:UpdateUIAction(Index, Widget)
  self:UpdateSingleChoiceWidget(Index, Widget, DeviceType)
  if self.ChoiceIndex == Index then
    self:SwitchUIActionByIndex(Index, true)
  else
    Widget:StopAnimation(Widget.Hover_In)
    Widget:PlayAnimation(Widget.Reset_UnHover)
  end
  self:PlayUIActiveItemInAnimation(Widget, Index)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnEntryReleased(DelegateID, Index, Widget)
  if not Widget then
    return
  end
  local BindIndex = self.BindIndexMap[Widget]
  self:ResetInteractingEntryWidget(Widget)
  if not BindIndex then
    return
  end
  local HandleIndex = BindIndex * 2
  for i = 1, 2 do
    if self.BindHandlers.Item[HandleIndex + i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.Item[HandleIndex + i])
      self.BindHandlers.Item[HandleIndex + i] = nil
    end
  end
  self.BindIndexMap[Widget] = nil
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnListInitFinished(DelegateID)
  local WidgetBP = self.WidgetBP
  if not WidgetBP or not WidgetBP:IsValid() then
    _SP.Logger.Log(LOG_TAG .. " OnListInitFinished: WidgetBP invalid")
    return
  end
  local InteractingView = WidgetBP.UniFallView_Interacting
  if not InteractingView or not InteractingView:IsValid() then
    _SP.Logger.Log(LOG_TAG .. " OnListInitFinished: UniFallView_Interacting invalid")
    return
  end
  if #self.RemoveList > 0 then
    self.WidgetBP.UniFallView_Interacting:RemoveItemByIndexArray(self.RemoveList)
    self.RemoveList = {}
  end
  local UIActiveData = self.UIActionSystem:GetShowDataList()
  for key, value in pairs(UIActiveData) do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(key - 1)
    if not Widget then
      self.UIActionSystem:SwitchUIActionState(value.HandleID, self.SubModuleConfig.ShowState.OnDisplay)
    end
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnListMouseWheel(DelegateID, wheelDelta)
  if self.ChoiceIndex == nil then
    return
  end
  self:SwitchUIActionByIndex(self:FindNextAction(self.ChoiceIndex + (wheelDelta < 0 and 1 or -1)))
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnQuickKeyPressed(...)
  local _, Index, Widget = ...
  self:TryReleaseButtonItem(Index, Widget, true)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnReleasedButtonItem(DelegateID, Index, Widget)
  self:TryReleaseButtonItem(Index, Widget, false)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:TryReleaseButtonItem(Index, Widget, bPlayHotkeyAudio)
  if not _SP.UIManager:IsInputEnabled() then
    local GuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
    if not GuideModule then
      return
    end
    if not GuideModule:IsGuiding() then
      return
    end
  end
  local Now = UE.USPFunctionLibrary.GetPlatformTime()
  if self.InteractionCooldownEndTime and Now < self.InteractionCooldownEndTime then
    return
  end
  if self.CantReleased then
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " Click.Skip | CantReleased=true")
    return
  end
  local View = self.WidgetBP and self.WidgetBP.UniFallView_Interacting
  if not View then
    return
  end
  local RawIndex = Index
  if not Index and self.ChoiceIndex then
    Index = self.ChoiceIndex
    Widget = View:GetEntryWidgetFromItem(Index - 1)
  end
  Index = self:ResolveActionIndex(Index, Widget)
  if not Index then
    self:LogUIState("Click.Fail.NoValidIndex", "RawIndex=" .. tostring(RawIndex) .. " ChoiceIndex=" .. tostring(self.ChoiceIndex))
    return
  end
  Widget = Widget or View:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    self:LogUIState("Click.Fail.NoWidget", "ResolvedIndex=" .. tostring(Index))
    return
  end
  self.InteractionCooldownEndTime = Now + INTERACTION_COOLDOWN_SECONDS
  if bPlayHotkeyAudio then
    local ClickedAudioID = self.WidgetBP.Hotkey_OnClicked
    if ClickedAudioID and 0 ~= ClickedAudioID then
      _SP.AudioUtil.PlayAudioAt2DSync(ClickedAudioID)
    end
  end
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " Click | RawIndex=%s ResolvedIndex=%s ChoiceIndex=%s", tostring(RawIndex), tostring(Index), tostring(self.ChoiceIndex))
  self:SwitchUIActionByIndex(Index, true)
  self.CantReleased = true
  self.NeedUpdate = false
  self.ClickToken = (self.ClickToken or 0) + 1
  local ClickToken = self.ClickToken
  local ClickHandleID = self.UIActionSystem:GetShowDataHandleIdByIndex(Index)
  self.ClickWidget = Widget
  self.ReleasedHandleID = nil
  local Args = {
    WidgetBP = Widget,
    AnimationName = "Release",
    LuaObject = self,
    Callback = self.ClickAnimEnd,
    CallbackParams = {
      Index,
      ClickToken,
      ClickHandleID,
      Widget
    }
  }
  local bReleaseAnimPlayed = self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  if not bReleaseAnimPlayed then
    self.ClickWidget = nil
    self:UnlockClick("Click.ReleaseAnimFailed")
  end
  if not self.UIActionSystem:ClickUIActionByHandleID(Index) then
    if self.ClickToken ~= ClickToken then
      return
    end
    self.NeedUpdate = true
    self:LogUIState("Click.Fail.Callback", "ResolvedIndex=" .. tostring(Index) .. " Token=" .. tostring(ClickToken))
    self:ClickAnimEnd(Index, ClickToken, ClickHandleID, Widget)
  elseif self.ClickToken == ClickToken then
    self.ReleasedHandleID = ClickHandleID
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnHoveredButtonItem(DelegateID, Index, Widget)
  local ResolvedIndex = self:ResolveActionIndex(Index, Widget)
  if ResolvedIndex then
    self:SwitchUIActionByIndex(ResolvedIndex)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:ClickAnimEnd(Index, ClickToken, HandleID, ClickWidget)
  if not self:IsCurrentAnimationEnd() then
    return
  end
  if nil ~= ClickToken and nil ~= self.ClickToken and ClickToken ~= self.ClickToken then
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " ClickAnimEnd.Skip | StaleToken=%s CurrentToken=%s Index=%s", tostring(ClickToken), tostring(self.ClickToken), tostring(Index))
    return
  end
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " ClickAnimEnd | Index=%s NeedUpdate=%s", tostring(Index), tostring(self.NeedUpdate))
  self.CantReleased = false
  self.ClickWidget = nil
  if self.NeedUpdate and Index then
    self.NeedUpdate = false
    local View = self.WidgetBP and self.WidgetBP.UniFallView_Interacting
    Index = HandleID and self.UIActionSystem:GetShowIndextByHandleID(HandleID) or Index
    if not Index or HandleID and self.UIActionSystem:GetShowDataHandleIdByIndex(Index) ~= HandleID then
      return
    end
    local Widget = View and View:GetEntryWidgetFromItem(Index - 1)
    if Widget and (not ClickWidget or ClickWidget == Widget) then
      self:StopUserWidgetAnimation(Widget, "Release")
      self:ResetEntryWidgetRenderState(Widget)
      Widget.Txt_scroll:SetVisibility(self.ItemCount > 1 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      Widget:StopAnimation(Widget.Hover_Out)
      Widget:PlayAnimation(Widget.Item_In)
      Widget:PlayAnimation(Widget.Hover_In)
    else
      self:LogUIState("ClickAnimEnd.NoWidget", "Index=" .. tostring(Index))
    end
  end
  self:UpdateChoiceWidget()
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:FindInteractingObjectInMultiList(InteractingObjectTemplateID, Index)
  if type(InteractingObjectTemplateID) == "string" and nil == Index then
    local TemplateIDParam, IndexParam = string.match(InteractingObjectTemplateID, "^%s*(%d+)%s*,%s*(%d+)%s*$")
    if TemplateIDParam then
      InteractingObjectTemplateID = TemplateIDParam
      Index = IndexParam
    end
  end
  InteractingObjectTemplateID = tonumber(InteractingObjectTemplateID)
  Index = nil == Index and 1 or tonumber(Index)
  if not (InteractingObjectTemplateID and Index and not (Index < 1) and 0 == Index % 1 and self.UIActionSystem and self.WidgetBP) or not self.WidgetBP.UniFallView_Interacting then
    return nil
  end
  local MatchIndex = 0
  for ItemIndex, ActionInfo in ipairs(self.UIActionSystem:GetShowDataList()) do
    if not ActionInfo.NeedRemove and ActionInfo.State < self.SubModuleConfig.ShowState.OutStart and self.ParentSubModule:GetInteractingObjectTemplateID(ActionInfo.InstanceID) == InteractingObjectTemplateID then
      MatchIndex = MatchIndex + 1
      if MatchIndex == Index then
        local List = self.WidgetBP.UniFallView_Interacting
        List:BP_ScrollItemIntoView(ItemIndex - 1)
        return List:GetEntryWidgetFromItem(ItemIndex - 1)
      end
    end
  end
  return nil
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:UpdateUIAction(Index, Widget)
  if not Widget then
    Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index - 1)
    if not Widget then
      return
    end
  end
  local ActionInfo = self.UIActionSystem:GetShowDataByIndex(Index)
  local Path
  if ActionInfo then
    local TemplateID = self.ParentSubModule:GetInteractingObjectTemplateID(ActionInfo.InstanceID)
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " UpdateUIAction | InstanceID=%s TemplateID=%s HandleID=%s", tostring(ActionInfo.InstanceID), tostring(TemplateID), tostring(ActionInfo.HandleID))
    if ActionInfo.ActionName then
      Widget.TextBlock_Action:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(ActionInfo.ActionName)))
    end
    Path = ActionInfo.ActionIcon
  end
  if not Path or "" == Path then
    Path = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Interaction.T_Navigation_Hud_Interaction"
  end
  self.IconLoader:LoadIcon(Path, self, self.OnLoadItemIcon, ActionInfo and ActionInfo.HandleID)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnLoadItemIcon(Img, UIActionHandle)
  local Index = self.UIActionSystem:GetShowIndextByHandleID(UIActionHandle)
  if nil == Index then
    return
  end
  local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  Widget.Image_Icon:SetBrushFromTexture(Img)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:UpdateSingleChoiceWidget(Index, Widget, DeviceType)
  if not Widget then
    return
  end
  DeviceType = DeviceType or _SP.GameSettingSystem:GetCurrentInputDevice()
  local bIsChoice = self.ChoiceIndex == Index
  local OverlayChoose = self:GetEntryChildWidget(Widget, "Overlay_Choose")
  if OverlayChoose then
    OverlayChoose:SetRenderOpacity(1)
    OverlayChoose:SetVisibility(bIsChoice and 3 ~= DeviceType and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  local OverlayHover = self:GetEntryChildWidget(Widget, "Overlay_Hover")
  if OverlayHover then
    OverlayHover:SetRenderOpacity(1)
    OverlayHover:SetVisibility(bIsChoice and 1 == DeviceType and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  local TxtScroll = self:GetEntryChildWidget(Widget, "Txt_scroll")
  if TxtScroll then
    TxtScroll:SetRenderOpacity(1)
    TxtScroll:SetVisibility(bIsChoice and self.ItemCount > 1 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  local OverlayTxt = self:GetEntryChildWidget(Widget, "Overlay_Txt")
  if OverlayTxt then
    OverlayTxt:SetRenderOpacity(1)
  end
  local PanelChooseBg = self:GetEntryChildWidget(Widget, "Panel_Choose_Bg")
  if PanelChooseBg then
    PanelChooseBg:SetRenderOpacity(1)
  end
  local ImageChoose = self:GetEntryChildWidget(Widget, "Image_Choose")
  if ImageChoose then
    ImageChoose:SetRenderOpacity(1)
  end
  local ImageChooseGlow = self:GetEntryChildWidget(Widget, "Image_Choose_Glow")
  if ImageChooseGlow then
    ImageChooseGlow:SetRenderOpacity(1)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:UpdateChoiceWidget()
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Interacting then
    return
  end
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if self.ChoiceIndex ~= nil then
    self.WidgetBP.UniFallView_Interacting:BP_ScrollItemIntoView(self.ChoiceIndex - 1)
  end
  local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  for i = 1, Count do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    self:UpdateSingleChoiceWidget(i, Widget, DeviceType)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local MaxLength = math.max(1, self.UIActionSystem:GetShowLength())
  if MaxLength > 1 and _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
      if bIsTrigger then
        self:SwitchUIActionByIndex(self:FindNextAction((self.ChoiceIndex or 0) % MaxLength + 1))
      end
      return true
    end
    if UIInputEvent.InputAction == "POIReset" then
      return true
    end
  end
  local bIsBigWorldState = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal
  local bIsInteractiveState = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Interactive
  if (bIsBigWorldState or bIsInteractiveState) and bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel and 0 ~= UIInputEvent.AxisValue.X and not bIsInteractiveState and not self.bMouseEnterList then
    self:OnListMouseWheel(nil, UIInputEvent.AxisValue.X)
    return true
  end
  if not bIsInteractiveState then
    return false
  end
  if self:TryHandleGamepadZoom(bIsTrigger, UIInputEvent) then
    return true
  end
  if bIsTrigger and self.ItemCount then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_W then
      self:OnListMouseWheel(nil, 1)
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_S then
      self:OnListMouseWheel(nil, -1)
    end
  end
  return false
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:GetInputSystemModule()
  if self.InputSystemModule == nil then
    self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  end
  return self.InputSystemModule
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:CanGamepadZoom()
  if _SP.WorldStateSystem:GetCurrentWorldState() ~= UE.EWorldState.EWS_Interactive then
    return false
  end
  return (self.ItemCount or 0) > 0
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:TryHandleGamepadZoom(bIsTrigger, UIInputEvent)
  if nil == UIInputEvent then
    return false
  end
  local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local LogicKey = UIInputEvent.InputLogicKey
  local Direction
  if LogicKey == InputLogicKey.LK_Gamepad_LT then
    Direction = 1
  elseif LogicKey == InputLogicKey.LK_Gamepad_RT then
    Direction = -1
  else
    return false
  end
  if not self:CanGamepadZoom() then
    return false
  end
  if not bIsTrigger then
    return true
  end
  local InputSystemModule = self:GetInputSystemModule()
  if not InputSystemModule then
    _SP.Logger.LogWarn("c_UMG_BigWorld_InteractingObject_MultiList_K3:TryHandleGamepadZoom InputSystem module is nil")
    return false
  end
  local Step = tonumber(self.SubModuleConfig and self.SubModuleConfig.InteractiveGamepadZoomStep) or 0.05
  if Step <= 0 then
    return false
  end
  InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_MouseWheel, Direction * Step, 0, true)
  if self:GetEnableDebug() and UIInputEvent.Phase == UE.ESPUIInputPhase.Began then
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " GamepadZoom | Key=%s Direction=%d Step=%s ItemCount=%d", tostring(LogicKey), Direction, tostring(Step), self.ItemCount or 0)
  end
  return true
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:DeviceTypeChange(DeviceType)
  local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  for i = 1, Count do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:UpdateUIActionDeviceType(DeviceType, Widget)
    end
  end
  self:UpdateChoiceWidget()
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:UpdateUIActionDeviceType(DeviceType, Widget)
  if not Widget then
    return
  end
  local TxtScroll = self:GetEntryChildWidget(Widget, "Txt_scroll")
  if TxtScroll then
    local bStickContext = 1 == self.CurNavigationContextID
    if 1 == DeviceType then
      TxtScroll:SetText(bStickContext and "" or "<img id=\"MouseWheelAxis\"/>")
    elseif 2 == DeviceType then
      TxtScroll:SetText(bStickContext and "<img id=\"Gamepad_LeftY\"/>" or "<img id=\"Gamepad_RightThumbstick\"/>")
    end
  end
  local TransText = _SP.MultiLanguageManager:GetLanguageTransData(1000012126)
  local OperateText = _SP.RichTextUtil.TryRichTextConversation(TransText)
  Widget.SPRichTextBlock_114:SetText(OperateText)
  local OverlayHover = self:GetEntryChildWidget(Widget, "Overlay_Hover")
  if OverlayHover then
    OverlayHover:SetRenderOpacity(1)
    OverlayHover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnEnterWorldState(FromWorldState, ToWorldState)
  if nil == ToWorldState then
    return
  end
  if ToWorldState.EWS == UE.EWorldState.EWS_Interactive then
    self.CurNavigationContextID = 1
    self:BindGamePadRightAxis()
    self:SetWidgetLuaBindingValue("MobileDragSurface_Visibility", UE.ESlateVisibility.Visible)
    _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_MultiList_K3:OnEnterWorldState EWS_Interactive")
  elseif ToWorldState.EWS == UE.EWorldState.EWS_Normal or ToWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    local Widget = self.ClickWidget
    self:UnBindGamePadRightAxisInput()
    local Index = Widget and self.BindIndexMap[Widget]
    if not Widget and self.ReleasedHandleID then
      local ShowIndex = self.UIActionSystem:GetShowIndextByHandleID(self.ReleasedHandleID)
      Index = ShowIndex and ShowIndex - 1
      Widget = Index and self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index)
    end
    if Widget then
      self.ClickToken = (self.ClickToken or 0) + 1
      self.ClickWidget = nil
      self:UnlockClick("WorldState.Normal.RestoreClick")
      if nil ~= Index then
        self:RestoreEntryDisplay(Widget, Index + 1)
      end
    end
    self.ReleasedHandleID = nil
    self.CurNavigationContextID = 0
    self:SetWidgetLuaBindingValue("MobileDragSurface_Visibility", UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_MultiList_K3:OnEnterWorldState EWS_Normal")
  end
  self:DeviceTypeChange(_SP.GameSettingSystem:GetCurrentInputDevice())
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.CurNavigationContextID, true)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:TrySetNavigationContextId()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if WorldState == UE.EWorldState.EWS_Interactive then
    self.CurNavigationContextID = 1
  elseif WorldState == UE.EWorldState.EWS_Normal then
    self.CurNavigationContextID = 0
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.CurNavigationContextID, true)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnListMouseEnterOrLeave(DelegateId, bIsEnter)
  bIsEnter = 1 == bIsEnter
  if self.bMouseEnterList == bIsEnter then
    return
  end
  self.bMouseEnterList = bIsEnter
  self:SetMouseWheelEnableState(_SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NPCInteractive, not bIsEnter)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnMobileDragSurfaceTouchTwoFingerDrag(DelegateID, DeltaX, DeltaY, Type)
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if InputSystemSubModule then
    InputSystemSubModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_MouseWheel, DeltaY * self.SubModuleConfig.InteractiveMobileTwoFingerDragStep, 0, true)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnMobileDragSurfaceDrag(DelegateID, deltaX, deltaY, Type)
  self:CallScenarioManualAddLookInput(deltaX * self.SubModuleConfig.InteractiveDragSurfaceOnDragStep, -deltaY * self.SubModuleConfig.InteractiveDragSurfaceOnDragStep)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:CallScenarioManualAddLookInput(deltaX, deltaY)
  local ScenarioSubModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if not ScenarioSubModule then
    _SP.Logger.Log("c_UMG_BigWorld_InteractingObject_MultiList_K3:OnMobileDragSurfaceDrag - ScenarioSubModule is nil")
    return
  end
  local ScenarioSys = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  if not ScenarioSys then
    _SP.Logger.Log("c_UMG_BigWorld_InteractingObject_MultiList_K3:OnMobileDragSurfaceDrag - ScenarioSys is nil")
    return
  end
  local PlayerManager = ScenarioSys:GetScenarioPlayerManager()
  if not PlayerManager then
    _SP.Logger.Log("c_UMG_BigWorld_InteractingObject_MultiList_K3:OnMobileDragSurfaceDrag - PlayerManager is nil")
    return
  end
  PlayerManager:ManualAddLookInput(0, UE.FVector2D(deltaX, deltaY))
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnDragSurfaceEnd()
  _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_MultiList_K3:OnDragSurfaceEnd")
  self:SetInsteractiveSystemMouseShowState(true)
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:GetInteractiveSystem()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if FunctionalNPCModule then
    return FunctionalNPCModule:GetSubModuleSystem("InteractiveSystem")
  end
  return nil
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:SetInsteractiveSystemMouseShowState(bShow)
  if self.bSetInteractiveSystemMouseShow == bShow then
    return
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Interactive then
    local InteractiveSystem = self:GetInteractiveSystem()
    if InteractiveSystem then
      self.bSetInteractiveSystemMouseShow = bShow
      InteractiveSystem:SetMouseShowState(bShow)
    end
  else
    _SP.Logger.LogWarn("c_UMG_BigWorld_InteractingObject_MultiList_K3:SetInsteractiveSystemMouseShowState not in EWS_Interactive WorldState")
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:SetMouseWheelEnableState(InputState, bEnable)
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if InputSystemSubModule then
    InputSystemSubModule:SetPlayControlKeyEnableAtStateToCPP(bEnable, InputState, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:BindGamePadRightAxis()
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if InputSystemSubModule and (self.LK_Gamepad_RightAxis_Handle == nil or 0 == self.LK_Gamepad_RightAxis_Handle) then
    self.LK_Gamepad_RightAxis_Handle = InputSystemSubModule:BindLogicKeyAxisValueEvent(_SP.DataManager.DataEnumTypeConfig.InputState.NPCInteractive, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis, self, self.OnGamePadRightAxis)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:UnBindGamePadRightAxisInput()
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if InputSystemSubModule and self.LK_Gamepad_RightAxis_Handle and self.LK_Gamepad_RightAxis_Handle > 0 then
    self.LK_Gamepad_RightAxis_Handle = InputSystemSubModule:UnBindLogicKeyEvent(self.LK_Gamepad_RightAxis_Handle)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList_K3:OnGamePadRightAxis(LogicKey, MoveVec)
  if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad then
    self:CallScenarioManualAddLookInput(MoveVec.X * self.SubModuleConfig.GamepadInteractiveDragSurfaceOnDragStep, MoveVec.Y * self.SubModuleConfig.GamepadInteractiveDragSurfaceOnDragStep)
  end
end

return c_UMG_BigWorld_InteractingObject_MultiList_K3
