local c_UMG_RealtySystem_CharacterSelect_InteractList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local NormalLcon = "/Script/Engine.Texture2D'/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Interaction.T_Navigation_Hud_Interaction'"
local ExitLcon = "/Script/Engine.Texture2D'/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Exit.T_Navigation_Hud_Exit'"
local INPUT_DEVICE_PC, INPUT_DEVICE_GAMEPAD, INPUT_DEVICE_TOUCH = 1, 2, 3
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

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CoverButton_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GenericTouchWidget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.OwnUISystem = self.ParentSubModule:GetSubModuleSystem("InteractFurnitureCharacterSelectUI")
  self.BindIndexMap = {}
  self.BindHandlers = {}
  self.bMouseEnterList = false
  self.ChoiceIndex = 0
  self.ExitIndex = 0
  self:BindCustomView_InteractingList()
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnUnInitialize()
  self:UnBindCustomView_InteractingList()
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnShow()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.ChoiceIndex = 1
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.DeviceTypeChange)
  self:ResetAllInteractingEntryWidgets()
  local DisplayCharNum = 0
  if self.OwnUISystem then
    DisplayCharNum = self.OwnUISystem:GetDisPlayCharacterListNum() or 0
    self.ExitIndex = DisplayCharNum + 1
  end
  if self.WidgetBP and self.WidgetBP.UniFallView_Interacting then
    self.WidgetBP.UniFallView_Interacting:ClearItems()
    self.WidgetBP.UniFallView_Interacting:BP_SetListItems(DisplayCharNum + 1)
    self.WidgetBP.UniFallView_Interacting:BP_SetSelectedItem(0)
  end
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnHidden()
  self:ResetAllInteractingEntryWidgets()
  self.ChoiceIndex = 0
  self.ExitIndex = 0
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.WidgetBP and self.WidgetBP.UniFallView_Interacting then
    self.WidgetBP.UniFallView_Interacting:ClearItems()
  end
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:BindCustomView_InteractingList()
  self:UnBindCustomView_InteractingList()
  self.BindHandlers.EntryInitBind = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Interacting.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.BindHandlers.EntryReleasedBind = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Interacting.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.BindHandlers.ListInitFinishedBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Interacting.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.BindHandlers.MouseWheelBind = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.UniFallView_Interacting.BP_OnMouseWheel, self, self.OnListMouseWheel)
  self.BindHandlers.MouseEnterBind = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.UniFallView_Interacting.BP_OnMouseEnterOrLeave, self, self.OnListMouseEnterOrLeave)
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:UnBindCustomView_InteractingList()
  if self.BindHandlers then
    if self.BindHandlers.EntryInitBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.EntryInitBind)
      self.BindHandlers.EntryInitBind = nil
    end
    if self.BindHandlers.EntryReleasedBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.EntryReleasedBind)
      self.BindHandlers.EntryReleasedBind = nil
    end
    if self.BindHandlers.ListInitFinishedBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.ListInitFinishedBind)
      self.BindHandlers.ListInitFinishedBind = nil
    end
    if self.BindHandlers.MouseWheelBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.MouseWheelBind)
      self.BindHandlers.MouseWheelBind = nil
    end
    if self.BindHandlers.MouseEnterBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.MouseEnterBind)
      self.BindHandlers.MouseEnterBind = nil
    end
    for Widget, Index in pairs(self.BindIndexMap) do
      self:OnEntryReleased(nil, Index, Widget)
    end
  end
  self.BindIndexMap = {}
  self.BindHandlers = {}
  self.BindHandlers.Item = {}
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnEntryInitialized(DelegateID, Index, Widget)
  _SP.UIManager:SetNavigationContextId(Widget, 2)
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:OnEntryReleased(nil, Index, Widget)
  self.BindIndexMap[Widget] = Index
  local HandleIndex = Index * 2
  Index = Index + 1
  self.BindHandlers = self.BindHandlers or {}
  self.BindHandlers.Item = self.BindHandlers.Item or {}
  if Widget.Button_Item then
    self.BindHandlers.Item[HandleIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnClicked, self, self.OnButtonClick, Index)
  end
  if Widget.Button_Item then
    self.BindHandlers.Item[HandleIndex + 2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Item.OnHovered, self, self.OnHoveredButtonItem, Index)
  end
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  self:UpdateUIActionDeviceType(DeviceType, Widget)
  self:UpdateUIAction(Index, Widget)
  self:UpdateSingleChoiceWidget(Index, Widget, DeviceType)
  Widget:StopAnimation(Widget.Hover_In)
  Widget:PlayAnimation(Widget.Reset_UnHover)
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:UpdateUIAction(Index, Widget)
  if not Widget then
    Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(Index - 1)
    if not Widget then
      return
    end
  end
  if not self.OwnUISystem then
    return
  end
  local GetCharacterNameTransID = self.OwnUISystem:GetCharacterNameByIndex(Index)
  local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(Widget.TextBlock_Action, GetCharacterNameTransID, true)
  local IconPath = ""
  local ShowText = 1925100271
  if self.ExitIndex == Index then
    IconPath = ExitLcon
    ShowText = 1925100273
    Widget:WBPSetDisable(false)
  else
    IconPath = NormalLcon
    local CanInvite = self.OwnUISystem:CheckCanInviteByIndex(Index)
    ShowText = CanInvite and 1925100271 or 1925100272
    Widget:WBPSetDisable(not CanInvite)
  end
  self:LoadIcon(IconPath, self, self.OnLoadItemIcon, Widget.Image_Icon)
  if bHasTranslated then
    ShowText = _SP.MultiLanguageManager:GetFormattedTransText(ShowText, TransContent)
  else
    local GetCharacterName = _SP.MultiLanguageManager:GetLanguageTransData(GetCharacterNameTransID)
    ShowText = _SP.MultiLanguageManager:GetFormattedTransText(ShowText, GetCharacterName)
  end
  local TextBlock_Action = self:GetEntryChildWidget(Widget, "TextBlock_Action")
  if TextBlock_Action then
    TextBlock_Action:SetText(ShowText)
  end
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnLoadItemIcon(IconPath, Widget)
  if Widget then
    Widget:SetBrushFromTexture(IconPath)
  end
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnEntryReleased(_DelegateID, _Index, Widget)
  if not Widget then
    return
  end
  local BindIndex = self.BindIndexMap and self.BindIndexMap[Widget]
  self:ResetInteractingEntryWidget(Widget)
  if not BindIndex then
    return
  end
  local HandleIndex = BindIndex * 2
  for i = 1, 2 do
    if self.BindHandlers and self.BindHandlers.Item and self.BindHandlers.Item[HandleIndex + i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandlers.Item[HandleIndex + i])
      self.BindHandlers.Item[HandleIndex + i] = nil
    end
  end
  self.BindIndexMap[Widget] = nil
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnListInitFinished()
  self:DeviceTypeChange(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SwitchUIActionByIndex(self.ChoiceIndex)
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnButtonClick(_DelegateID, Index)
  if not self.OwnUISystem then
    return
  end
  Index = Index or 0
  if Index > 0 and Index <= self.OwnUISystem:GetDisPlayCharacterListNum() then
    local CanInvite = self.OwnUISystem:CheckCanInviteByIndex(Index)
    if CanInvite then
      self.OwnUISystem:ConfirmInviteCharacter(Index)
    else
      local PopupModule = self:GetOtherSubModule("Popup")
      if nil ~= PopupModule then
        PopupModule:ShowToastWidgetByID(1925100274)
      end
    end
  else
    self.OwnUISystem:TryExitSystem()
  end
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnHoveredButtonItem(_DelegateID, Index)
  self:SwitchUIActionByIndex(Index)
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnListMouseWheel(_DelegateID, WheelDelta)
  if self.ChoiceIndex == nil or self.ChoiceIndex <= 0 then
    return
  end
  self:SwitchUIActionByIndex(self.ChoiceIndex + (WheelDelta < 0 and 1 or -1))
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnListMouseEnterOrLeave(_DelegateId, bIsEnter)
  bIsEnter = 1 == bIsEnter
  if self.bMouseEnterList == bIsEnter then
    return
  end
  self.bMouseEnterList = bIsEnter
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:SwitchUIActionByIndex(InIndex)
  if not (self.WidgetBP and self.WidgetBP.UniFallView_Interacting) or nil == InIndex then
    return
  end
  InIndex = InIndex <= 0 and self.ExitIndex or InIndex
  InIndex = InIndex > self.ExitIndex and 1 or InIndex
  if self.ChoiceIndex then
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
    if Widget then
      Widget:StopAnimation(Widget.Hover_In)
      Widget:PlayAnimation(Widget.Hover_Out)
    end
  end
  self.ChoiceIndex = InIndex
  if self.ChoiceIndex then
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
    if not Widget then
      self.WidgetBP.UniFallView_Interacting:BP_ScrollItemIntoView(self.ChoiceIndex - 1)
      Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
    end
    if Widget then
      local ItemCount = self.OwnUISystem and self.OwnUISystem:GetDisPlayCharacterListNum() or 0
      local TxtScroll = self:GetEntryChildWidget(Widget, "Txt_scroll")
      if TxtScroll then
        TxtScroll:SetVisibility(ItemCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
      Widget:StopAnimation(Widget.Hover_Out)
      Widget:PlayAnimation(Widget.Hover_In)
    end
  end
  self:UpdateChoiceWidget()
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:GetEntryChildWidget(Widget, ChildName)
  if not Widget or not ChildName then
    return nil
  end
  local ChildWidget = Widget[ChildName]
  if not ChildWidget and Widget.GetWidgetFromName then
    ChildWidget = Widget:GetWidgetFromName(ChildName)
  end
  return ChildWidget
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:ResetAllInteractingEntryWidgets()
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Interacting then
    return
  end
  local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  for i = 1, Count do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    self:ResetInteractingEntryWidget(Widget)
  end
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:ResetInteractingEntryWidget(Widget)
  if not Widget then
    return
  end
  for _, AnimationName in ipairs(ENTRY_ANIMATION_NAMES) do
    self:StopUserWidgetAnimation(Widget, AnimationName)
  end
  Widget:StopAllAnimations()
  Widget:WBPSetDisable(false)
  self:ResetEntryWidgetRenderState(Widget)
  Widget:PlayAnimation(Widget.Reset)
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:ResetEntryWidgetRenderState(Widget)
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

function c_UMG_RealtySystem_CharacterSelect_InteractList:DeviceTypeChange(DeviceType)
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Interacting then
    return
  end
  local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  for i = 1, Count do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:UpdateUIActionDeviceType(DeviceType, Widget)
    end
  end
  self:UpdateChoiceWidget()
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:UpdateUIActionDeviceType(DeviceType, Widget)
  if not Widget then
    return
  end
  local TxtScroll = self:GetEntryChildWidget(Widget, "Txt_scroll")
  local SPRichTextBlock = self:GetEntryChildWidget(Widget, "SPRichTextBlock_114")
  if DeviceType == INPUT_DEVICE_PC then
    if TxtScroll then
      TxtScroll:SetText("<img id=\"MouseWheelAxis\"/>")
    end
    if SPRichTextBlock then
      SPRichTextBlock:SetText("<img id=\"F\"/>")
    end
  elseif DeviceType == INPUT_DEVICE_GAMEPAD then
    if TxtScroll then
      TxtScroll:SetText("<img id=\"Gamepad_LeftY\"/>")
    end
    if SPRichTextBlock then
      local TransText = _SP.MultiLanguageManager:GetLanguageTransData(1000001001)
      local OperateText = _SP.RichTextUtil.TryRichTextConversation(TransText)
      SPRichTextBlock:SetText(OperateText)
    end
  else
    if TxtScroll then
      TxtScroll:SetText("")
    end
    if SPRichTextBlock then
      SPRichTextBlock:SetText("")
    end
  end
  local OverlayHover = self:GetEntryChildWidget(Widget, "Overlay_Hover")
  if OverlayHover then
    OverlayHover:SetRenderOpacity(1)
    OverlayHover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:UpdateSingleChoiceWidget(Index, Widget, DeviceType)
  if not Widget then
    return
  end
  DeviceType = DeviceType or _SP.GameSettingSystem:GetCurrentInputDevice()
  local bIsChoice = self.ChoiceIndex == Index
  local OverlayChoose = self:GetEntryChildWidget(Widget, "Overlay_Choose")
  if OverlayChoose then
    OverlayChoose:SetRenderOpacity(1)
    OverlayChoose:SetVisibility(bIsChoice and DeviceType ~= INPUT_DEVICE_TOUCH and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  local OverlayHover = self:GetEntryChildWidget(Widget, "Overlay_Hover")
  if OverlayHover then
    OverlayHover:SetRenderOpacity(1)
    OverlayHover:SetVisibility(bIsChoice and DeviceType == INPUT_DEVICE_PC and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  local TxtScroll = self:GetEntryChildWidget(Widget, "Txt_scroll")
  if TxtScroll then
    TxtScroll:SetRenderOpacity(1)
    local ItemCount = self.OwnUISystem and self.OwnUISystem:GetDisPlayCharacterListNum() or 0
    TxtScroll:SetVisibility(bIsChoice and ItemCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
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

function c_UMG_RealtySystem_CharacterSelect_InteractList:UpdateChoiceWidget()
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Interacting then
    return
  end
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  local Count = self.WidgetBP.UniFallView_Interacting:GetEntryListNum()
  for i = 1, Count do
    local Widget = self.WidgetBP.UniFallView_Interacting:GetEntryWidgetFromItem(i - 1)
    self:UpdateSingleChoiceWidget(i, Widget, DeviceType)
  end
end

function c_UMG_RealtySystem_CharacterSelect_InteractList:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_MouseWheel and 0 ~= UIInputEvent.AxisValue.X and not self.bMouseEnterList then
    self:OnListMouseWheel(nil, UIInputEvent.AxisValue.X)
    return true
  end
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F then
    self:OnButtonClick(nil, self.ChoiceIndex)
    return true
  end
  return false
end

return c_UMG_RealtySystem_CharacterSelect_InteractList
