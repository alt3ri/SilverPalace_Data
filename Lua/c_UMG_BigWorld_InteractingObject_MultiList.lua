local c_UMG_BigWorld_InteractingObject_MultiList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigWorld_InteractingObject_MultiList:OnInitialize()
  self.UIActionSystem = self.ParentSubModule:GetSubModuleSystem("UIActionSystem")
  self.Refresh_Handle = self.UIActionSystem.OnRefrshUIActionTable:Register(self, self.RefreshUIAction)
  self.RefreshType = self.UIActionSystem.RefreshType
  self.AnimPlayTbl = {}
  self.OutPlayingTbl = {}
  self.BtnBindTbl = {}
  self.bIsLock = false
  self.InitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_Interacting.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_Interacting.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.InitFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CustomView_Interacting.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.MouseWheelHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.CustomView_Interacting.BP_OnMouseWheel, self, self.OnListMouseWheel)
  self.GamepadLTHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.GamepadLeftDispatcher, self, self.GamepadLeftClick)
  self.LoadedAssetList = {}
  self.LoadedAssetIDList = {}
  local Path = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Interaction.T_Navigation_Hud_Interaction"
  local DelegateID, Texture = _SP.LoadManager:SyncLoadAsset(Path, "InteractingObjectSubModule")
  self.LoadedAssetList[Path] = Texture
  self.LoadedAssetIDList[Path] = DelegateID
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnUnInitialize()
  if self.UIActionSystem and self.UIActionSystem.OnRefrshUIActionTable then
    self.UIActionSystem.OnRefrshUIActionTable:UnRegister(self.Refresh_Handle)
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(self.InitHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.InitFinishHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.MouseWheelHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.GamepadLTHandle)
  if self.LoadedAssetIDList ~= nil then
    for k, v in pairs(self.LoadedAssetIDList) do
      _SP.LoadManager:ReleaseLoadHandle(v)
    end
    self.LoadedAssetIDList = {}
  end
  self.LoadedAssetList = {}
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnShow()
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if InputSystemSubModule then
    InputSystemSubModule:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CommonInteract, true, self, self.OnClickedButtonItem, -1)
    InputSystemSubModule:SetPlayControlKeyEnableAtStateToCPP(false, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.Normal, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel)
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.WidgetBP:BeginTick()
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnHidden()
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if InputSystemSubModule then
    InputSystemSubModule:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CommonInteract, true, self)
    InputSystemSubModule:SetPlayControlKeyEnableAtStateToCPP(true, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.Normal, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel)
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.AnimPlayTbl = {}
  self:UnBindAllBtn()
  self.WidgetBP:StopTick()
end

function c_UMG_BigWorld_InteractingObject_MultiList:UnBindBtn(Index)
  if self.BtnBindTbl[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnBindTbl[Index].Click)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnBindTbl[Index].Hover)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnBindTbl[Index].Press)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnBindTbl[Index].Release)
    self.BtnBindTbl[Index] = nil
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:UnBindAllBtn()
  for k, v in pairs(self.BtnBindTbl) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.Click)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.Hover)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.Press)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.Release)
  end
  self.BtnBindTbl = {}
end

function c_UMG_BigWorld_InteractingObject_MultiList:RefreshUIAction(RefreshType, Param)
  if self.bIsLock then
    return
  end
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if WorldState == UE.EWorldState.EWS_Interactive then
    self.OutPlayingTbl = {}
    if RefreshType == self.RefreshType.Add then
      local LastInstID = self.UIActionSystem:GetLastInstID()
      if not LastInstID or LastInstID ~= Param then
        return
      end
    end
  end
  if WorldState == UE.EWorldState.EWS_Normal or WorldState == UE.EWorldState.EWS_Interactive then
    if RefreshType == self.RefreshType.Add then
      _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_MultiList  RefreshUIAction() add")
      local Len = self.WidgetBP.CustomView_Interacting:GetEntryListNum()
      if 0 == Len then
        self.NowIndex = 1
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP.CustomView_Interacting, self.NowIndex - 1, false)
      end
      self.WidgetBP.CustomView_Interacting:AddItem(0)
      self:UpdateAllWidgetText(false)
      self:UpdateHeight()
    elseif RefreshType == self.RefreshType.Reduce then
      if not Param or Param < 1 then
        local ItemsNum = self.UIActionSystem:GetNowActionNum()
        if ItemsNum > 0 then
          self.NowIndex = 1
          _SP.UIManager:SetNextNavigationTo(self.WidgetBP.CustomView_Interacting, self.NowIndex - 1, false)
          local Temp = {}
          for i = 1, ItemsNum do
            table.insert(Temp, 0)
          end
          self.WidgetBP.CustomView_Interacting:SetEntryList(Temp)
          self:UpdateHeight()
        else
          self.NowIndex = nil
          self.WidgetBP.CustomView_Interacting:ClearItems()
          self:UpdateHeight()
        end
        return
      end
      local ListIndex = Param
      local LoopCount = Param
      local ListIndex2EntryIndex = 0
      while LoopCount > 0 do
        local EntryIndex = self.WidgetBP.CustomView_Interacting:GetEntryIndex(ListIndex2EntryIndex)
        if self.OutPlayingTbl[EntryIndex] then
          LoopCount = LoopCount + 1
        end
        ListIndex2EntryIndex = ListIndex2EntryIndex + 1
        LoopCount = LoopCount - 1
      end
      local FinalEntryIndex = self.WidgetBP.CustomView_Interacting:GetEntryIndex(ListIndex2EntryIndex - 1)
      local bPlayHover = false
      if self.NowIndex and self.NowIndex == ListIndex then
        self.NowIndex = 1
        bPlayHover = true
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP.CustomView_Interacting, self.NowIndex - 1, false)
      elseif self.NowIndex and ListIndex < self.NowIndex then
        self.NowIndex = self.NowIndex - 1
      end
      local Widget = self.WidgetBP.CustomView_Interacting:GetEntryWidgetFromItem(FinalEntryIndex)
      if Widget then
        self.OutPlayingTbl[FinalEntryIndex] = true
        local Len = self.UIActionSystem:GetNowActionNum()
        if Len > 0 then
          Widget:BeginTick()
        end
        local Args = {
          WidgetBP = Widget,
          AnimationName = "Common_Out",
          LuaObject = self,
          Callback = self.RemoveAnimEnd,
          CallbackParams = {FinalEntryIndex, bPlayHover},
          AnimationParams = {
            PlayMode = UE.EUMGSequencePlayMode.Forward,
            RestoreState = true
          }
        }
        self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
      else
        self.WidgetBP.CustomView_Interacting:RemoveItemByIndex(FinalEntryIndex)
        self:UpdateAllWidgetText(bPlayHover)
      end
      self:UpdateHeight()
    else
      local ItemsNum = self.UIActionSystem:GetNowActionNum()
      if ItemsNum > 0 then
        self.NowIndex = 1
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP.CustomView_Interacting, self.NowIndex - 1, false)
        local Temp = {}
        for i = 1, ItemsNum do
          table.insert(Temp, 0)
        end
        self.WidgetBP.CustomView_Interacting:SetEntryList(Temp)
        self:UpdateHeight()
      else
        self.NowIndex = nil
        self.WidgetBP.CustomView_Interacting:ClearItems()
      end
    end
  else
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:UpdateHeight()
  local Len = self.UIActionSystem:GetNowActionNum()
  local Height = 125 * (Len + 1)
  if Height < 125 then
    Height = 125
  elseif Height > 810 then
    Height = 810
  end
  self.WidgetBP:UpdateHeight(Height)
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnListInitFinished(DelegateID)
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnEntryInitialized(DelegateID, Index, Widget)
  if self.bIsLock then
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  else
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if Widget then
    local EntryIndex = Index
    local TableIndex = self.WidgetBP.CustomView_Interacting:GetIndexInList(Index) + 1
    local Len = _SP.SPUtil.CountTableNum(self.OutPlayingTbl)
    for In_EntryIndex, v in pairs(self.OutPlayingTbl) do
      if In_EntryIndex < EntryIndex then
        TableIndex = TableIndex - 1
      end
    end
    _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_MultiList OnEntryInitialized() EntryIndex:%d, TableIndex: %d", EntryIndex, TableIndex)
    if TableIndex > self.UIActionSystem:GetNowActionNum() then
      return
    end
    local ActionInfo = self.UIActionSystem:GetActionInfo(TableIndex)
    if ActionInfo and ActionInfo.ActionName then
      Widget.TextBlock_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ActionInfo.ActionName))
    end
    self:UpdateOneWidgetText(TableIndex, false)
    local Path = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Interaction.T_Navigation_Hud_Interaction"
    if ActionInfo and ActionInfo.ActionIcon and #ActionInfo.ActionIcon > 0 then
      Path = ActionInfo.ActionIcon
    end
    if self.LoadedAssetList[Path] ~= nil then
      Widget.Image_Icon:SetBrushFromTexture(self.LoadedAssetList[Path])
    else
      local DelegateID, Texture = _SP.LoadManager:SyncLoadAsset(Path, "InteractingObjectSubModule")
      Widget.Image_Icon:SetBrushFromTexture(Texture)
      self.LoadedAssetList[Path] = Texture
      self.LoadedAssetIDList[Path] = DelegateID
    end
    self.BtnBindTbl[EntryIndex] = {}
    self.BtnBindTbl[EntryIndex].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, self.OnClickedButtonItem, EntryIndex)
    self.BtnBindTbl[EntryIndex].Hover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnHovered, self, self.OnHoveredButtonItem, EntryIndex)
    self.BtnBindTbl[EntryIndex].Press = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnPressed, self, self.OnPressedButtonItem, EntryIndex)
    self.BtnBindTbl[EntryIndex].Release = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnReleased, self, self.OnReleasedButtonItem, EntryIndex)
    Widget:InitLayout()
    if self.AnimPlayTbl[EntryIndex] then
      return
    end
    self.AnimPlayTbl[EntryIndex] = true
    local Args = {
      WidgetBP = Widget,
      AnimationName = "Common_In",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward,
        RestoreState = false
      }
    }
    self:PlayUserWidgetAnimation(Args)
    if TableIndex == self.NowIndex then
      local Args = {
        WidgetBP = Widget,
        AnimationName = "Hover_In",
        AnimationParams = {
          PlayMode = UE.EUMGSequencePlayMode.Forward,
          RestoreState = false
        }
      }
      self:PlayUserWidgetAnimation(Args)
    end
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnEntryReleased(DelegateID, Index, Widget)
  self:UnBindBtn(Index)
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnListMouseWheel(DelegateID, wheelDelta)
  if self.bIsLock then
    return
  end
  self:OnMouseWheel(wheelDelta)
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnMainMouseWheel(DelegateID, wheelDelta)
  if self.bIsLock then
    return
  end
  self:OnMouseWheel(wheelDelta.X)
end

function c_UMG_BigWorld_InteractingObject_MultiList:GamepadLeftClick()
  if self.bIsLock then
    return
  end
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if WorldState == UE.EWorldState.EWS_Normal then
    self:OnMouseWheel(-1)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:RemoveAnimEnd(EntryIndex, bPlayHover)
  _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_MultiList:OnEntryInitialized() AnimEnd EntryIndex: %d", EntryIndex)
  if self.OutPlayingTbl[EntryIndex] then
    self.OutPlayingTbl[EntryIndex] = nil
    if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
      self.WidgetBP.CustomView_Interacting:RemoveItemByIndex(EntryIndex)
      self:UpdateAllWidgetText(bPlayHover)
    end
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:ClickAnimEnd()
  local ItemsNum = self.UIActionSystem:GetNowActionNum()
  _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_MultiList  ClickAnimEnd() ItemsNum:%d", ItemsNum)
  self.bIsLock = false
  self.AnimPlayTbl = {}
  self.OutPlayingTbl = {}
  self:UnBindAllBtn()
  self.WidgetBP.CustomView_Interacting:ClearItems()
  self.WidgetBP.SB_Root:SetHeightOverride(250)
  if ItemsNum > 0 then
    self.NowIndex = 1
    local Temp = {}
    for i = 1, ItemsNum do
      table.insert(Temp, 0)
    end
    self.WidgetBP.CustomView_Interacting:SetEntryList(Temp)
    self:UpdateHeight()
  else
    self.NowIndex = nil
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnClickedButtonItem(DelegateID, EntryIndex)
  local Len = _SP.SPUtil.CountTableNum(self.OutPlayingTbl)
  if Len > 0 then
    _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_MultiList: OnClickedButtonItem() Common_Out is Playing, Len: %d", Len)
    return
  end
  if self.bIsLock then
    return
  end
  if EntryIndex then
    self.NowIndex = self.WidgetBP.CustomView_Interacting:GetIndexInList(EntryIndex) + 1
  end
  _SP.Logger.LogWithGFrameNumber("c_UMG_BigWorld_InteractingObject_MultiList OnClickedButtonItem() Index: %d", self.NowIndex)
  if not self.UIActionSystem:CallActionEvent(self.NowIndex) then
    return
  end
  self.bIsLock = true
  local WidgetNum = 0
  local DisplayEntrys = self.WidgetBP.CustomView_Interacting:GetDisplayedEntryWidgets()
  for Index, Widget in pairs(DisplayEntrys) do
    WidgetNum = WidgetNum + 1
    if self.NowIndex ~= Index and Widget then
      local Args = {
        WidgetBP = Widget,
        AnimationName = "Common_Out",
        AnimationParams = {
          PlayMode = UE.EUMGSequencePlayMode.Forward,
          RestoreState = true
        }
      }
      self:PlayUserWidgetAnimation(Args)
    elseif self.NowIndex == Index and Widget then
      local Args = {
        WidgetBP = Widget,
        AnimationName = "Release",
        LuaObject = self,
        Callback = self.ClickAnimEnd,
        AnimationParams = {
          PlayMode = UE.EUMGSequencePlayMode.Forward,
          RestoreState = true
        }
      }
      self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
    end
  end
  if 0 == WidgetNum then
    self:ClickAnimEnd()
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnHoveredButtonItem(DelegateID, EntryIndex)
  if self.bIsLock then
    return
  end
  local ListIndex = self.WidgetBP.CustomView_Interacting:GetIndexInList(EntryIndex) + 1
  if self.NowIndex == ListIndex then
    return
  end
  local TempIndex = self.NowIndex
  self.NowIndex = ListIndex
  self:UpdateOneWidgetText(TempIndex, false)
  self:UpdateOneWidgetText(self.NowIndex, true)
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnPressedButtonItem(DelegateID, EntryIndex)
  if self.bIsLock then
    return
  end
  local Widget = self.WidgetBP.CustomView_Interacting:GetEntryWidgetFromItem(EntryIndex)
  if Widget then
    local Args = {
      WidgetBP = Widget,
      AnimationName = "Press",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward,
        RestoreState = false
      }
    }
    self:PlayUserWidgetAnimation(Args)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnReleasedButtonItem(DelegateID, EntryIndex)
  if self.bIsLock then
    return
  end
  local Widget = self.WidgetBP.CustomView_Interacting:GetEntryWidgetFromItem(EntryIndex)
  if Widget then
    local Args = {
      WidgetBP = Widget,
      AnimationName = "Press",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Reverse,
        RestoreState = false
      }
    }
    self:PlayUserWidgetAnimation(Args)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal and bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel and 0 ~= UIInputEvent.AxisValue.X then
    self:OnMouseWheel(UIInputEvent.AxisValue.X)
    return true
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() ~= UE.EWorldState.EWS_Interactive then
    return false
  end
  if bIsTrigger then
    if self.NowIndex == nil then
      return
    end
    local Index = 0
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_W then
      Index = self:ClampInt(self.NowIndex - 1)
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_S then
      Index = self:ClampInt(self.NowIndex + 1)
    end
    if Index > 0 then
      local EntryIndex = self.WidgetBP.CustomView_Interacting:GetEntryIndex(Index - 1)
      self:OnHoveredButtonItem(-1, EntryIndex)
      self.WidgetBP.CustomView_Interacting:BP_ScrollItemIntoView(EntryIndex)
      return true
    end
  end
  return false
end

function c_UMG_BigWorld_InteractingObject_MultiList:ClampInt(Input)
  local Max = self.UIActionSystem:GetNowActionNum()
  if Input < 1 then
    return Max
  elseif Input > Max then
    return 1
  else
    return Input
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnInputDeviceChanged(DeviceType)
  self:UpdateAllWidgetText(true)
end

function c_UMG_BigWorld_InteractingObject_MultiList:UpdateAllWidgetText(bPlayHover)
  local ItemsNum = self.UIActionSystem:GetNowActionNum()
  for Index = 1, ItemsNum do
    self:UpdateOneWidgetText(Index, bPlayHover)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:UpdateOneWidgetText(ListIndex, bPlayHover)
  local EntryIndex = self.WidgetBP.CustomView_Interacting:GetEntryIndex(ListIndex - 1)
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  local Widget = self.WidgetBP.CustomView_Interacting:GetEntryWidgetFromItem(EntryIndex)
  local Num = self.UIActionSystem:GetNowActionNum()
  local bIsNowSelect = ListIndex == self.NowIndex
  if not Widget then
    return
  end
  if bIsNowSelect and 3 ~= DeviceType then
    Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Overlay_Choose:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if bIsNowSelect and 1 == DeviceType then
    Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Overlay_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Num > 1 then
    Widget.Txt_scroll:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Txt_scroll:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if 1 == DeviceType then
    if WorldState == UE.EWorldState.EWS_Normal then
      Widget.Txt_scroll:SetText("<img id=\"MouseWheelAxis\"/>")
    elseif WorldState == UE.EWorldState.EWS_Interactive then
      Widget.Txt_scroll:SetText("")
    end
  elseif 2 == DeviceType then
    if WorldState == UE.EWorldState.EWS_Normal then
      Widget.Txt_scroll:SetText("<img id=\"Gamepad_RightThumbstick\"/>")
    elseif WorldState == UE.EWorldState.EWS_Interactive then
      Widget.Txt_scroll:SetText("<img id=\"Gamepad_LeftY\"/>")
    end
  end
  local TransText = _SP.MultiLanguageManager:GetLanguageTransData(1000012126)
  local OperateText = _SP.RichTextUtil.TryRichTextConversation(TransText)
  Widget.SPRichTextBlock_114:SetText(OperateText)
  if bIsNowSelect and bPlayHover then
    local Args = {
      WidgetBP = Widget,
      AnimationName = "Hover_In",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward,
        RestoreState = false
      }
    }
    self:PlayUserWidgetAnimation(Args)
  end
end

function c_UMG_BigWorld_InteractingObject_MultiList:OnMouseWheel(wheelDelta)
  if self.NowIndex == nil then
    return
  end
  local Index = 0
  if wheelDelta < 0 then
    Index = self:ClampInt(self.NowIndex + 1)
  else
    Index = self:ClampInt(self.NowIndex - 1)
  end
  local EntryIndex = self.WidgetBP.CustomView_Interacting:GetEntryIndex(Index - 1)
  self:OnHoveredButtonItem(-1, EntryIndex)
  self.WidgetBP.CustomView_Interacting:BP_ScrollItemIntoView(EntryIndex)
end

return c_UMG_BigWorld_InteractingObject_MultiList
