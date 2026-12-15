local c_UMG_RealtySystem_Customize = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local Visibility = UE.ESlateVisibility.SelfHitTestInvisible
local Collapsed = UE.ESlateVisibility.Collapsed

local function HasListContentChanged(PreviousItems, Items, Fields)
  if not PreviousItems or #PreviousItems ~= #Items then
    return true
  end
  for Index, Item in ipairs(Items) do
    local PreviousItem = PreviousItems[Index]
    for _, Field in ipairs(Fields) do
      if PreviousItem[Field] ~= Item[Field] then
        return true
      end
    end
  end
  return false
end

function c_UMG_RealtySystem_Customize:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Room_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Room_Tab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    In_Use_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Furniture_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Furniture_Tab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Furniture_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_LeftPage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_LeftPage_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_RightPage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_RightPage_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Room_Tab_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_RightPage_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Room_Tab_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LeftPage_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_LeftPage_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Room_Tab_Key_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_RightPage_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Room_Tab_Key_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    In_Use_Text_InUse_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_View_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_View_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DecorationSystem = self:GetSubModuleSystem("HomesteadDecorationUI")
  self.Popup = self:GetOtherSubModule("Popup")
  self.RedDotUI = self:GetOtherSubModule("RedDotUI")
  self.FurnitureNewRedDotEnum = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Homestead_Furniture_New
  if not self.FurnitureNewRedDotEnum then
    _SP.Logger.LogWarn("HomesteadDecorationUI: missing RedDotClientConfigType.Homestead_Furniture_New")
  end
  self.EntryBindings = {}
  self.InputDeviceBindID = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_RealtySystem_Customize:OnUnInitialize()
  if self.bPageVisible then
    self:OnHidden()
  end
  self:_ClearDeferredEntryAnimation()
  self:CancelKeyboardPromptRefresh()
  for Widget in pairs(self.EntryBindings) do
    self:ReleaseEntry(Widget)
  end
  if self.InputDeviceBindID then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceBindID)
    self.InputDeviceBindID = nil
  end
  self.DecorationSystem = nil
  self.Popup = nil
  self.RedDotUI = nil
  self.FurnitureNewRedDotEnum = nil
end

function c_UMG_RealtySystem_Customize:OnShow_ControllerBase()
  if not self.DecorationSystem:IsInitialEntry() then
    c_UMG_RealtySystem_Customize.Super.OnShow_ControllerBase(self)
    return
  end
  self.bExitFromKey = false
  if self.bIsShow then
    return
  end
  self.bIsShow = true
  self.WidgetBP:SetVisibility(Visibility)
  _SP.UIManager:OnWidgetOpened(self.ControllerID, self.WidgetPath)
  self.bOnControllerFadeInAnimationEndCalled = false
  self._EntryAnimationState = "WaitingForData"
  self:OnShow()
  self:CallSubControllerFunction("OnShow_ControllerBase")
end

function c_UMG_RealtySystem_Customize:_ClearDeferredEntryAnimation()
  self._EntryAnimationState = nil
end

function c_UMG_RealtySystem_Customize:_TryPlayDeferredEntryAnimation(BlackOutPositionID)
  if not (self._EntryAnimationState ~= nil and self.bPageVisible and self.bIsShow) or self._EntryAnimationState == "StartingEditing" and nil == BlackOutPositionID then
    return
  end
  local State = nil ~= BlackOutPositionID and self.DecorationSystem:GetPageState() or self.PageState
  if not State or State.LoadState == "Loading" or State.LoadState == "Idle" then
    return
  end
  if nil ~= BlackOutPositionID then
    if State.LoadState ~= "Ready" or State.PositionID ~= BlackOutPositionID then
      return
    end
  elseif State.LoadState ~= "Failed" and (self._EntryAnimationState ~= "WaitingForCamera" or State.CameraState == "Moving") then
    return
  end
  self._EntryAnimationState = nil
  c_UMG_RealtySystem_Customize.Super.PlayCommonStateAnimation(self, "Common_In")
end

function c_UMG_RealtySystem_Customize:OnCameraBlackOutStarting(PositionID)
  self:_TryPlayDeferredEntryAnimation(PositionID)
end

function c_UMG_RealtySystem_Customize:OnInputDeviceChanged(InputDevice)
  local bGamepad = 2 == InputDevice
  local bShowKeyboardPrompts = 1 == InputDevice and not _SP.CPPUtil.IsMobilePlatform()
  local PromptVisibility = (bGamepad or bShowKeyboardPrompts) and Visibility or Collapsed
  self:SetWidgetLuaBindingLocalizedText("Btn_Dark_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Room_Tab_Key_L_WBPText", bGamepad and 1000001005 or 1000001216)
  self:SetWidgetLuaBindingLocalizedText("Room_Tab_Key_R_WBPText", bGamepad and 1000001006 or 1000001204)
  self:SetWidgetLuaBindingLocalizedText("Btn_LeftPage_Key_Console_WBPText", bGamepad and 1000001007 or 1000001200)
  self:SetWidgetLuaBindingLocalizedText("Btn_RightPage_Key_Console_WBPText", bGamepad and 1000001008 or 1000001203)
  self:SetWidgetLuaBindingValue("Room_Tab_Key_L_Visibility", PromptVisibility)
  self:SetWidgetLuaBindingValue("Room_Tab_Key_R_Visibility", PromptVisibility)
  self:SetWidgetLuaBindingValue("Btn_LeftPage_Key_Console_Visibility", PromptVisibility)
  self:SetWidgetLuaBindingValue("Btn_RightPage_Key_Console_Visibility", PromptVisibility)
  if not bShowKeyboardPrompts then
    self:CancelKeyboardPromptRefresh()
  elseif self.bPageVisible and not self.KeyboardPromptRefreshHandle then
    self.KeyboardPromptRefreshHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.RefreshKeyboardPrompts)
  end
end

function c_UMG_RealtySystem_Customize:CancelKeyboardPromptRefresh()
  if self.KeyboardPromptRefreshHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.KeyboardPromptRefreshHandle)
    self.KeyboardPromptRefreshHandle = nil
  end
end

function c_UMG_RealtySystem_Customize:RefreshKeyboardPrompts()
  self:CancelKeyboardPromptRefresh()
  if not self.bPageVisible or 1 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local Widget = self.WidgetBP
  Widget.Room_Tab.Key_L:SetVisibility(Visibility)
  Widget.Room_Tab.Key_R:SetVisibility(Visibility)
  Widget.Btn_LeftPage.Key_Console:SetVisibility(Visibility)
  Widget.Btn_RightPage.Key_Console:SetVisibility(Visibility)
end

function c_UMG_RealtySystem_Customize:InitializeVM()
  local bFullDecoration = self.OpenContext ~= nil and self.OpenContext.EntryMode == "Decoration"
  local NavigationVisibility = bFullDecoration and Visibility or Collapsed
  self:SetWidgetLuaBindingValue("Room_Tab_Visibility", NavigationVisibility)
  self:SetWidgetLuaBindingValue("Furniture_Tab_Visibility", NavigationVisibility)
  self:SetWidgetLuaBindingValue("Btn_LeftPage_Visibility", NavigationVisibility)
  self:SetWidgetLuaBindingValue("Btn_RightPage_Visibility", NavigationVisibility)
  self:SetWidgetLuaBindingLocalizedText("In_Use_Text_InUse_Text", 1010300223)
  self:SetWidgetLuaBindingLocalizedText("Btn_Dark_Text_Info_Text", 1951000030)
  self:SetWidgetLuaBindingLocalizedText("Btn_View_Text_Info_Text", 1671000015)
  self:SetWidgetLuaBindingLocalizedText("Btn_View_UMG_InputPrompt_WBPText", 1000001025)
end

function c_UMG_RealtySystem_Customize:OnShow()
  if self.bPageVisible then
    self:OnHidden()
  end
  self.OpenContext = self.DecorationSystem:GetOpenContext()
  self:InitializeVM()
  if self.OpenContext == nil then
    _SP.Logger.LogWarn("HomesteadDecorationUI: %s", self.DecorationSystem.OpenError or "Missing open context")
    self.DecorationSystem:TryExitSystem()
    return
  end
  self.bPageVisible = true
  if nil == self._FurnitureUnreadBindID then
    self._FurnitureUnreadBindID = self:GetOtherSubModule("Homestead"):RegisterFurnitureUnreadChangedDelegate(self, self._RefreshFurnitureUnreadWidgets)
  end
  if nil ~= self._EntryAnimationState then
    self.BlackOutStartingBindID = self:GetOtherSubModule("Homestead"):RegisterCameraBlackOutStartingDelegate(self, self.OnCameraBlackOutStarting)
  end
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.bNeedStartEditing = true
  self.AxisDirection = 0
  self.StateBindID = self.DecorationSystem:RegisterStateChangedDelegate(self, self.OnPageStateChanged)
  self:OnPageStateChanged()
end

function c_UMG_RealtySystem_Customize:OnHidden()
  self.bPageVisible = false
  if self._FurnitureUnreadBindID then
    self:GetOtherSubModule("Homestead"):UnRegisterFurnitureUnreadChangedDelegate(self._FurnitureUnreadBindID)
    self._FurnitureUnreadBindID = nil
  end
  self:_ClearDeferredEntryAnimation()
  if self.BlackOutStartingBindID then
    self:GetOtherSubModule("Homestead"):UnRegisterCameraBlackOutStartingDelegate(self.BlackOutStartingBindID)
    self.BlackOutStartingBindID = nil
  end
  self:CancelKeyboardPromptRefresh()
  self.AxisDirection = 0
  if self.StateBindID then
    self.DecorationSystem:UnRegisterStateChangedDelegate(self.StateBindID)
    self.StateBindID = nil
  end
  for Widget in pairs(self.EntryBindings) do
    self:ReleaseEntry(Widget)
  end
  self.DecorationSystem:EndEditing()
  self.OpenContext = nil
  self.PageState = nil
  self.LastError = nil
end

function c_UMG_RealtySystem_Customize:OnPageStateChanged()
  if not self.bPageVisible then
    return
  end
  local PreviousState = self.PageState
  self.PageState = self.DecorationSystem:GetPageState()
  if self.PageState.LoadState == "Loading" then
    self.bNeedStartEditing = true
  end
  if self.PageState.LoadState == "Ready" and self.bNeedStartEditing then
    self.bNeedStartEditing = false
    if self._EntryAnimationState ~= nil then
      self._EntryAnimationState = "StartingEditing"
    end
    self.DecorationSystem:StartEditing()
    if not self.bPageVisible or not self.bIsShow then
      return
    end
    if self._EntryAnimationState ~= nil then
      self._EntryAnimationState = "WaitingForCamera"
    end
    self.PageState = self.DecorationSystem:GetPageState()
  end
  local State = self.PageState
  if State.Error and State.Error ~= self.LastError then
    _SP.Logger.LogWarn("HomesteadDecorationUI: %s", State.Error)
  end
  self.LastError = State.Error
  local bReady = State.LoadState == "Ready"
  local bCanSelectFurniture = bReady and (State.bTestSkipFurniturePreview or "Ready" == State.CameraState)
  local bFullDecoration = self.OpenContext.EntryMode == "Decoration"
  local bShowSlots = bFullDecoration or #State.Slots > 1
  local bNavigate = bReady and bShowSlots and State.CameraState ~= "Moving"
  local SlotVisibility = bShowSlots and Visibility or Collapsed
  self:SetWidgetLuaBindingValue("Furniture_Tab_Visibility", SlotVisibility)
  self:SetWidgetLuaBindingValue("Btn_LeftPage_Visibility", SlotVisibility)
  self:SetWidgetLuaBindingValue("Btn_RightPage_Visibility", SlotVisibility)
  self:SetWidgetLuaBindingValue("Room_Tab_bIsEnabled", bNavigate and bFullDecoration)
  self:SetWidgetLuaBindingValue("Furniture_Tab_bIsEnabled", bNavigate)
  self:SetWidgetLuaBindingValue("UniFallView_Furniture_bIsEnabled", bCanSelectFurniture)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  local PositionIndex = 0
  for Index, Slot in ipairs(State.Slots) do
    if Slot.SlotId == State.SelectedSlotID then
      PositionIndex = Index
      break
    end
  end
  local bDisablePageButtons = not bNavigate or 0 == PositionIndex or #State.Slots <= 1
  self:SetWidgetLuaBindingValue("Btn_LeftPage_bDisable", bDisablePageButtons)
  self:SetWidgetLuaBindingValue("Btn_RightPage_bDisable", bDisablePageButtons)
  local bCanView = false
  for _, Candidate in ipairs(State.Candidates) do
    if Candidate.FurnitureId == State.SelectedFurnitureID then
      bCanView = nil ~= Candidate.ItemID
      break
    end
  end
  self.WidgetBP.Btn_Dark:NativeSetDisableNotHit(not self.DecorationSystem:CanSaveSelected())
  local bEquipped = false
  for _, Candidate in ipairs(State.Candidates) do
    if Candidate.FurnitureId == State.SelectedFurnitureID then
      bEquipped = Candidate.IsEquipped
      break
    end
  end
  self:SetWidgetLuaBindingValue("In_Use_Visibility", bEquipped and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Dark_Visibility", bEquipped and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  local bRoomListChanged = HasListContentChanged(PreviousState and PreviousState.Rooms, State.Rooms, {"AreaId", "AreaName"})
  if bRoomListChanged then
    self.WidgetBP.Room_Tab.List_Tab:BP_ResetItems(#State.Rooms)
  else
    self:RefreshEntrySelection("Room", PreviousState.AreaID, State.AreaID)
  end
  if bFullDecoration and (bRoomListChanged or PreviousState.AreaID ~= State.AreaID) then
    for Index, Room in ipairs(State.Rooms) do
      if Room.AreaId == State.AreaID then
        self.WidgetBP.Room_Tab.List_Tab:BP_ScrollItemIntoView(Index - 1)
        break
      end
    end
  end
  if not PreviousState or PreviousState.AreaID ~= State.AreaID or HasListContentChanged(PreviousState.Slots, State.Slots, {"SlotId"}) then
    self.WidgetBP.Furniture_Tab.List_Tab:BP_ResetItems(#State.Slots)
    if PositionIndex > 0 then
      self.WidgetBP.Furniture_Tab.List_Tab:BP_ScrollItemIntoView(PositionIndex - 1)
    end
  else
    self:RefreshEntrySelection("Position", PreviousState.SelectedSlotID, State.SelectedSlotID)
  end
  if not PreviousState or PreviousState.AreaID ~= State.AreaID or PreviousState.PositionID ~= State.PositionID or PreviousState.SelectedSlotID ~= State.SelectedSlotID or HasListContentChanged(PreviousState.Candidates, State.Candidates, {
    "FurnitureId",
    "ItemID",
    "Name",
    "Rare",
    "SizeType",
    "IconPath",
    "BgPath"
  }) then
    self.WidgetBP.UniFallView_Furniture:BP_ResetItems(#State.Candidates)
    if #State.Candidates > 0 then
      self.WidgetBP.UniFallView_Furniture:BP_SetSelectedItem(0)
    end
  else
    self:RefreshEntrySelection("Furniture", PreviousState.SelectedFurnitureID, State.SelectedFurnitureID)
    for Widget, Binding in pairs(self.EntryBindings) do
      if "Furniture" == Binding.Kind then
        local PreviousData = PreviousState.Candidates[Binding.Index + 1]
        local Data = State.Candidates[Binding.Index + 1]
        if Data and Data.FurnitureId == Binding.BusinessID and PreviousData and (PreviousData.IsEquipped ~= Data.IsEquipped or PreviousData.AvailableCount ~= Data.AvailableCount or PreviousData.UsedCount ~= Data.UsedCount or PreviousData.TotalCount ~= Data.TotalCount) then
          self:RefreshFurnitureEntryState(Widget, Data)
        end
      end
    end
  end
  self:_TryPlayDeferredEntryAnimation()
end

function c_UMG_RealtySystem_Customize:RefreshFurnitureEntryState(Widget, Data)
  local Item = Widget.Furniture_Item
  local CountText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1925100270), Data.UsedCount, Data.TotalCount)
  Item.ItemContent.Txt_Num:SetText(CountText)
  Item.ItemContent.Txt_Num:SetVisibility(Visibility)
  local bShowMask = Data.TotalCount <= 0 or Data.AvailableCount <= 0 and not Data.IsEquipped
  Item.Slot_State:SetActiveByTag("Mask")
  Item.Slot_State:SetVisibility(bShowMask and UE.ESlateVisibility.HitTestInvisible or Collapsed)
  if Data.IsEquipped then
    Item.Slot_CornerTag:SetActiveByTag("Check")
  end
  Item.Slot_CornerTag:SetVisibility(Data.IsEquipped and Visibility or Collapsed)
end

function c_UMG_RealtySystem_Customize:RefreshEntrySelection(Kind, PreviousID, SelectedID)
  if PreviousID == SelectedID then
    return
  end
  for Widget, Binding in pairs(self.EntryBindings) do
    if Binding.Kind == Kind then
      local bWasSelected = Binding.BusinessID == PreviousID
      local bSelected = Binding.BusinessID == SelectedID
      if bWasSelected ~= bSelected then
        local Item = "Furniture" == Kind and Widget.Furniture_Item or Widget
        if "Position" == Kind and bSelected then
          Item.Img_Select:SetVisibility(Visibility)
        end
        Item:WBPSetSelect(bSelected)
      end
    end
  end
end

function c_UMG_RealtySystem_Customize:RefreshTabRedDots(Widget, Binding)
  if not self.RedDotUI or not self.FurnitureNewRedDotEnum then
    return
  end
  local FurnitureIDs = Binding.Kind == "Furniture" and {
    Binding.BusinessID
  } or self.DecorationSystem:GetTabFurnitureIDs(Binding.Kind, Binding.BusinessID)
  local bUnread = false
  for _, FurnitureID in ipairs(FurnitureIDs) do
    if self:GetOtherSubModule("Homestead"):IsFurnitureUnread(FurnitureID) then
      bUnread = true
      break
    end
  end
  if bUnread and Binding.RedDotRegisterID == nil then
    local Parent = Binding.Kind == "Furniture" and Widget.Furniture_Item.RedDot or Widget.UMG_Common_RedDot
    Binding.RedDotRegisterID = self.RedDotUI:RequestIndependentRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.New, Parent)
  elseif not bUnread and Binding.RedDotRegisterID ~= nil then
    self.RedDotUI:RequestDestroyIndependentRedDotWidget(Binding.RedDotRegisterID)
    Binding.RedDotRegisterID = nil
  end
end

function c_UMG_RealtySystem_Customize:_RefreshFurnitureUnreadWidgets()
  if not self.bPageVisible then
    return
  end
  for Widget, Binding in pairs(self.EntryBindings) do
    self:RefreshTabRedDots(Widget, Binding)
  end
end

function c_UMG_RealtySystem_Customize:ReleaseEntry(Widget)
  local Binding = self.EntryBindings[Widget]
  if Binding then
    if Binding.RedDotRegisterID ~= nil then
      self.RedDotUI:RequestDestroyIndependentRedDotWidget(Binding.RedDotRegisterID)
      Binding.RedDotRegisterID = nil
    end
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Binding.Handle)
    self.EntryBindings[Widget] = nil
  end
end

function c_UMG_RealtySystem_Customize:BindEvent_Btn_View_ButtonClickedEvent()
  if not self.bPageVisible or self.PageState.LoadState ~= "Ready" or not self.PageState.bTestSkipFurniturePreview and "Ready" ~= self.PageState.CameraState then
    return
  end
  for _, Candidate in ipairs(self.PageState.Candidates) do
    if Candidate.FurnitureId == self.PageState.SelectedFurnitureID and Candidate.ItemID then
      self.Popup:OnShowPropsTips({
        ItemListIds = {
          Candidate.ItemID
        },
        CurClickIndex = 1
      }, "HomesteadDecorationUI")
      return
    end
  end
end

function c_UMG_RealtySystem_Customize:OnEntryClicked(DelegateID, Widget, Kind, BusinessID)
  local Binding = self.EntryBindings[Widget]
  if not (self.bPageVisible and Binding) or Binding.Handle ~= DelegateID then
    return
  end
  _SP.Logger.Log(string.format("[HomesteadDecorationUI] tab click Kind=%s BusinessID=%s AreaID=%s CameraState=%s LoadState=%s", tostring(Kind), tostring(BusinessID), tostring(self.PageState and self.PageState.AreaID), tostring(self.PageState and self.PageState.CameraState), tostring(self.PageState and self.PageState.LoadState)))
  if "Room" == Kind then
    if self.PageState.AreaID == BusinessID then
      return
    end
    self.DecorationSystem:SelectArea(BusinessID)
  elseif "Position" == Kind then
    if self.OpenContext.EntryMode == "FixedFurniture" then
      self.DecorationSystem:SelectCandidateSlot(BusinessID)
    else
      self.DecorationSystem:SelectPosition(BusinessID)
    end
  else
    if not self.PageState or self.PageState.LoadState ~= "Ready" or not self.PageState.bTestSkipFurniturePreview and self.PageState.CameraState ~= "Ready" or Binding.Kind ~= "Furniture" or Binding.BusinessID ~= BusinessID then
      return
    end
    local bCurrentCandidate = false
    for _, Candidate in ipairs(self.PageState.Candidates) do
      if Candidate.FurnitureId == BusinessID then
        bCurrentCandidate = true
        break
      end
    end
    if not bCurrentCandidate then
      return
    end
    self:GetOtherSubModule("Homestead"):MarkFurnitureRead(BusinessID)
    self.DecorationSystem:SelectFurniture(BusinessID)
  end
end

function c_UMG_RealtySystem_Customize:BindEvent_Room_Tab_List_Tab_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  self:ReleaseEntry(Widget)
  if not self.bPageVisible or not self.PageState then
    return
  end
  local State = self.PageState
  local Data = State.Rooms[Index + 1]
  if not Data then
    return
  end
  Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Data.AreaName))
  Widget:WBPSetSelect(Data.AreaId == State.AreaID)
  local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnEntryClicked, Widget, "Room", Data.AreaId)
  self.EntryBindings[Widget] = {
    Handle = Handle,
    Kind = "Room",
    Index = Index,
    BusinessID = Data.AreaId
  }
  self:RefreshTabRedDots(Widget, self.EntryBindings[Widget])
end

function c_UMG_RealtySystem_Customize:BindEvent_Furniture_Tab_List_Tab_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  self:ReleaseEntry(Widget)
  if not self.bPageVisible or not self.PageState then
    return
  end
  local State = self.PageState
  local Data = State.Slots[Index + 1]
  if not Data then
    return
  end
  local AreaNameID = self.DecorationSystem:GetSlotAreaNameID(Data.SlotId)
  local bSelected = Data.SlotId == State.SelectedSlotID
  Widget.Txt_Title:SetText(AreaNameID and _SP.MultiLanguageManager:GetLanguageTransData(AreaNameID) or Data.SlotId)
  Widget.Img_Select:SetVisibility(bSelected and Visibility or Collapsed)
  Widget:WBPSetSelect(bSelected)
  local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnEntryClicked, Widget, "Position", Data.SlotId)
  self.EntryBindings[Widget] = {
    Handle = Handle,
    Kind = "Position",
    Index = Index,
    BusinessID = Data.SlotId
  }
  self:RefreshTabRedDots(Widget, self.EntryBindings[Widget])
end

function c_UMG_RealtySystem_Customize:BindEvent_UniFallView_Furniture_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  self:ReleaseEntry(Widget)
  if not self.bPageVisible or not self.PageState then
    return
  end
  local State = self.PageState
  local Data = State.Candidates[Index + 1]
  if not Data then
    return
  end
  local Item = Widget.Furniture_Item
  _SP.UIManager:SetNavigationContextId(Item, 2)
  local ItemManager = _SP.UIManager.UIItemBPManager
  Item.ItemContent.Img_Item:SetBrushFromTexture(nil)
  Item.ItemContent.Img_Bg_Quality:SetBrushFromTexture(nil)
  if Item.ItemContent.VX_Gold then
    Item.ItemContent.VX_Gold:SetVisibility(Collapsed)
  end
  if Data.ItemID then
    ItemManager:ShowCommonItemBP(self.ControllerID, Item, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, Data.ItemID, nil, nil, true)
  end
  ItemManager:SetItemFurnitureSize(Item, Data.SizeType)
  Item:WBPSetSelect(Data.FurnitureId == State.SelectedFurnitureID)
  self:RefreshFurnitureEntryState(Widget, Data)
  Widget.Text_Num:SetText(Data.Name or tostring(Data.FurnitureId))
  local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Item.Btn_ClickArea.OnClicked, self, self.OnEntryClicked, Widget, "Furniture", Data.FurnitureId)
  self.EntryBindings[Widget] = {
    Handle = Handle,
    Kind = "Furniture",
    Index = Index,
    BusinessID = Data.FurnitureId
  }
  self:RefreshTabRedDots(Widget, self.EntryBindings[Widget])
end

function c_UMG_RealtySystem_Customize:BindEvent_Room_Tab_List_Tab_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  self:ReleaseEntry(Widget)
end

function c_UMG_RealtySystem_Customize:BindEvent_Furniture_Tab_List_Tab_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  self:ReleaseEntry(Widget)
end

function c_UMG_RealtySystem_Customize:BindEvent_UniFallView_Furniture_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  self:ReleaseEntry(Widget)
end

function c_UMG_RealtySystem_Customize:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not self.bPageVisible then
    return false
  end
  local LogicKey = UIInputEvent.InputLogicKey
  local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local bChangeArea = LogicKey == InputLogicKey.LK_Key_Q or LogicKey == InputLogicKey.LK_Key_E
  local bChangePosition = LogicKey == InputLogicKey.LK_Key_A or LogicKey == InputLogicKey.LK_Key_D
  if not bChangeArea and not bChangePosition then
    return false
  end
  if not bIsTrigger then
    return true
  end
  local State = self.PageState
  if not (self.OpenContext and State) or State.LoadState ~= "Ready" or State.CameraState == "Moving" then
    return true
  end
  if self.OpenContext.EntryMode == "FixedFurniture" and (bChangeArea or #State.Slots <= 1) then
    return true
  end
  if bChangeArea then
    self:ChangeArea(LogicKey == InputLogicKey.LK_Key_Q and -1 or 1)
  else
    self:ChangePosition(LogicKey == InputLogicKey.LK_Key_A and -1 or 1)
  end
  return true
end

function c_UMG_RealtySystem_Customize:ChangePosition(Offset)
  if not self.bPageVisible then
    return
  end
  local State = self.DecorationSystem:GetPageState()
  local SlotCount = #State.Slots
  if SlotCount <= 1 then
    return
  end
  for Index, Slot in ipairs(State.Slots) do
    if Slot.SlotId == State.SelectedSlotID then
      local TargetIndex = (Index + Offset - 1) % SlotCount + 1
      local Target = State.Slots[TargetIndex]
      local bSelected
      if self.OpenContext.EntryMode == "FixedFurniture" then
        bSelected = self.DecorationSystem:SelectCandidateSlot(Target.SlotId)
      else
        bSelected = self.DecorationSystem:SelectPosition(Target.SlotId)
      end
      if bSelected then
        self.WidgetBP.Furniture_Tab.List_Tab:BP_ScrollItemIntoView(TargetIndex - 1)
      end
      return
    end
  end
end

function c_UMG_RealtySystem_Customize:ChangeArea(Offset)
  if not self.bPageVisible or self.OpenContext.EntryMode ~= "Decoration" then
    return
  end
  local State = self.DecorationSystem:GetPageState()
  local RoomCount = #State.Rooms
  for Index, Room in ipairs(State.Rooms) do
    if Room.AreaId == State.AreaID then
      local TargetIndex = (Index + Offset - 1) % RoomCount + 1
      if TargetIndex ~= Index then
        self.DecorationSystem:SelectArea(State.Rooms[TargetIndex].AreaId)
      end
      return
    end
  end
  local Target = Offset > 0 and State.Rooms[1] or State.Rooms[RoomCount]
  if Target then
    self.DecorationSystem:SelectArea(Target.AreaId)
  end
end

function c_UMG_RealtySystem_Customize:ChangeFurniture(Offset)
  if not self.bPageVisible then
    return
  end
  local State = self.DecorationSystem:GetPageState()
  for Index, Candidate in ipairs(State.Candidates) do
    if Candidate.FurnitureId == State.SelectedFurnitureID then
      local Target = State.Candidates[Index + Offset]
      if Target and self.DecorationSystem:SelectFurniture(Target.FurnitureId) then
        self.WidgetBP.UniFallView_Furniture:BP_ScrollItemIntoView(Index + Offset - 1)
      end
      return
    end
  end
end

function c_UMG_RealtySystem_Customize:BindEvent_Btn_LeftPage_ButtonClickedEvent()
  self:ChangePosition(-1)
end

function c_UMG_RealtySystem_Customize:BindEvent_Btn_RightPage_ButtonClickedEvent()
  self:ChangePosition(1)
end

function c_UMG_RealtySystem_Customize:BindEvent_Btn_Dark_ButtonClickedEvent()
  if self.bPageVisible then
    self.DecorationSystem:SaveSelected()
  end
end

function c_UMG_RealtySystem_Customize:BindEvent_Btn_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.DecorationSystem:TryExitSystem()
end

return c_UMG_RealtySystem_Customize
