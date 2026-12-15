local c_UMG_CharacterSkin_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterSkin_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Scope_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Sate_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Use_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Replace_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Hide_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Information_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_SkinSwitch_Text_SkinSwitch_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Hide_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_ViewPortrait_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_NotOwned_Key_SingleCheck_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_NotOwned_Key_MultipleCheck_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_124_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Replace_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_ViewPortrait_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_SkinInformation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_SkinSwitch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Sate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.DataSystem = self:GetSubModuleSystem("Data")
  self.SequenceSystem = self:GetSubModuleSystem("Sequence")
  self.RedDotUI = self:GetOtherSubModule("RedDotUI")
  self.CharacterSkinChangeID = self.PlayerDetailDataModule:RegisterCharacterSkinChangedDelegate(self, self.OnCharacterSkinChanged)
  self.WheelViewRedDotRegisterIDMap = {}
  self.WheelViewBtnBindIDList = {}
  self.WheelViewBindIDList = {}
  self.WheelViewBindIDList[#self.WheelViewBindIDList + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.WheelView_List.BP_OnEntryInitialized, self, self.OnWheelViewEntryInitialized)
  self.WheelViewBindIDList[#self.WheelViewBindIDList + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.WheelView_List.BP_OnEntryReleased, self, self.OnWheelViewEntryReleased)
  self.WheelViewBindIDList[#self.WheelViewBindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.WheelView_List.BP_OnListInitFinished, self, self.OnWheelViewEntryInitFinished)
  self.WheelViewBindIDList[#self.WheelViewBindIDList + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.WheelView_List.BP_OnItemAttached, self, self.OnItemAttached)
  self.WidgetBP.Btn_Use:WBPSetDisableNotHit(true)
  self:SetWidgetLuaBindingLocalizedText("Btn_Use_Text_Info_Text", 1630000003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Replace_Text_Info_Text", 1630000004)
  self.LimitedTextController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Btn_NotOwned)
  self.UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.UMG_Common_Top then
    self.UMG_Common_Top:BindCloseBtnClick(self, self.OnExitKeyExecute)
    self.UMG_Common_Top:SetCommonTitle(nil, nil, 1630000001)
  end
  self:SetWidgetLuaBindingValue("Btn_SkinSwitch_Visibility", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.DragSurface:SetEnableMouseWheelInput(true)
  self.WidgetBP.DragSurface:SetEnableTouchPinchScale(true)
  self.DragEventID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface.OnDrag, self, self.OnDrag)
  self.TwoFingerDragEventID = _SP.DelegateEntry:RegisterCPPDelegate_Vector2D(self.WidgetBP.DragSurface.OnTouchTwoFingerDrag, self, self.OnTouchTwoFingerDrag)
  self.MouseWheelEventID = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(self.WidgetBP.DragSurface.OnMouseWheelEvent, self, self.OnMouseWheel)
end

function c_UMG_CharacterSkin_Main:OnUnInitialize()
  for _, BindID in pairs(self.WheelViewBindIDList) do
    if nil ~= BindID then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    end
  end
  for _, BindID in pairs(self.WheelViewBtnBindIDList) do
    if nil ~= BindID then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    end
  end
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.CharacterSkinChangeID then
    self.PlayerDetailDataModule:UnRegisterCharacterSkinChangedDelegate(self.CharacterSkinChangeID)
    self.CharacterSkinChangeID = nil
  end
  if self.DragEventID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DragEventID)
    self.DragEventID = nil
  end
  if self.TwoFingerDragEventID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TwoFingerDragEventID)
    self.TwoFingerDragEventID = nil
  end
  if self.MouseWheelEventID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MouseWheelEventID)
    self.MouseWheelEventID = nil
  end
  if nil ~= self.RedDotUI then
    for _, redDotRegisterId in pairs(self.WheelViewRedDotRegisterIDMap) do
      self.RedDotUI:UnRegisterRedDotWidgetByRegisterID(redDotRegisterId)
    end
    _SP.SPUtil.ResetTable(self.WheelViewRedDotRegisterIDMap)
  end
end

function c_UMG_CharacterSkin_Main:OnShow()
  self.CurCharacterID = self.DataSystem:GetCharacterID()
  self.CurCharacterInstID = self.DataSystem:GetCharacterInstID()
  self.IsPreViewMode = not self.CurCharacterInstID or 0 == self.CurCharacterInstID
  if not self.IsPreViewMode and self.PlayerDetailDataModule ~= nil and not self.PlayerDetailDataModule:IsCharacterUnlock(self.CurCharacterInstID) then
    self.IsPreViewMode = true
  end
  local CurSkinID = self.DataSystem:GetShowSkinID()
  self.SkinIDList = self:GetSkinIDList()
  self.CurCharacterSkinIndex = self:GetSelectedIndexBySkinID(CurSkinID)
  self.CurSelectedIndex = self.CurCharacterSkinIndex
  self.WidgetBP.WheelView_List:BP_SetListItems(#self.SkinIDList)
  self.FightModelState = false
  self:UpdateFightModel()
  self.IsHiddenState = false
  self:UpdateHiddenState()
  self:UpdateSkinChange()
end

function c_UMG_CharacterSkin_Main:OnHidden()
end

function c_UMG_CharacterSkin_Main:GetSkinIDList()
  if self.CurCharacterInstID and 0 ~= self.CurCharacterInstID then
    return self.PlayerDetailDataModule:GetCharacterSkinIDList(self.CurCharacterInstID)
  end
  return self.PlayerDetailDataModule:GetCharacterSkinIDListFromTable(self.CurCharacterID)
end

function c_UMG_CharacterSkin_Main:GetSelectedIndexBySkinID(SkinID)
  for i = 1, #self.SkinIDList do
    if self.SkinIDList[i] == SkinID then
      return i
    end
  end
  return -1
end

function c_UMG_CharacterSkin_Main:OnWheelViewEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local SkinID = self.SkinIDList[LuaIndex]
  if nil == SkinID then
    return
  end
  self:UpdateSelectAndMask(Widget, LuaIndex)
  local SkinImage = self.PlayerDetailDataModule:GetCharacterSkinDisplayIconFromTable(self.CurCharacterID, SkinID)
  if SkinImage then
    self.IconLoader:LoadIcon(SkinImage, self, self.LoadEntryIcon, LuaIndex, "Img_Item")
  end
  if self.WheelViewBtnBindIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WheelViewBtnBindIDList[LuaIndex])
  end
  self.WheelViewBtnBindIDList[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnWheelViewEntryClicked, LuaIndex)
  if nil ~= self.RedDotUI and not self.IsPreViewMode and nil == self.WheelViewRedDotRegisterIDMap[SkinID] then
    self.WheelViewRedDotRegisterIDMap[SkinID] = self.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Identity_SkinUnlock, Widget.UMG_Common_RedDot, SkinID)
  end
end

function c_UMG_CharacterSkin_Main:UpdateSelectAndMask(Widget, LuaIndex)
  local SkinID = self.SkinIDList[LuaIndex]
  if not SkinID then
    return
  end
  local IsOwner = self.IsPreViewMode and true or self.PlayerDetailDataModule:IsCharacterSkinUnlocked(SkinID)
  local IsWear = not self.IsPreViewMode and self.CurCharacterSkinIndex == LuaIndex
  local IsSelect = self.CurSelectedIndex == LuaIndex
  if IsSelect then
    self:UpdateMask(LuaIndex)
    Widget.CanvasPanel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.CanvasPanel_Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
    if IsOwner then
      Widget.Img_SelectMask:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Overlay_Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
      if IsWear then
        Widget.Overlay_Current:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Img_CurrentMask:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        Widget.Overlay_Current:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    else
      Widget.Overlay_Current:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Overlay_Locked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Img_LockedMask:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_SelectMask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    Widget.Img_NormalMask:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.CanvasPanel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.CanvasPanel_Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Img_SelectMask:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_NormalMask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if IsOwner then
      Widget.Overlay_Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
      if IsWear then
        Widget.Overlay_Current:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Img_CurrentMask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Overlay_Current:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    else
      Widget.Overlay_Current:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Overlay_Locked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Img_LockedMask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_CharacterSkin_Main:UpdateMask(LuaIndex)
  if not LuaIndex then
    return
  end
  local LeftIndex = LuaIndex - 1
  local RightIndex = LuaIndex + 1
  local EntryCount = #self.SkinIDList
  for Index = 1, EntryCount do
    local EntryWidget = self.WidgetBP.WheelView_List:GetEntryWidgetFromItem(Index - 1)
    if EntryWidget then
      EntryWidget.Img_MaskL:SetVisibility(UE.ESlateVisibility.Collapsed)
      EntryWidget.Img_MaskR:SetVisibility(UE.ESlateVisibility.Collapsed)
      if LeftIndex > 0 and LeftIndex == Index then
        EntryWidget.Img_MaskL:SetVisibility(UE.ESlateVisibility.Collapsed)
        EntryWidget.Img_MaskR:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      if RightIndex <= EntryCount and RightIndex == Index then
        EntryWidget.Img_MaskL:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        EntryWidget.Img_MaskR:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_CharacterSkin_Main:OnWheelViewEntryReleased(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.WheelViewBtnBindIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WheelViewBtnBindIDList[LuaIndex])
    self.WheelViewBtnBindIDList[LuaIndex] = nil
  end
  local SkinID = self.SkinIDList[LuaIndex]
  if nil ~= SkinID and nil ~= self.RedDotUI and not self.IsPreViewMode and nil ~= self.WheelViewRedDotRegisterIDMap[SkinID] then
    self.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.WheelViewRedDotRegisterIDMap[SkinID])
    self.WheelViewRedDotRegisterIDMap[SkinID] = nil
  end
end

function c_UMG_CharacterSkin_Main:OnWheelViewEntryInitFinished()
  self.WidgetBP.WheelView_List:SetAttacheditemByIndex(self.CurSelectedIndex - 1)
end

function c_UMG_CharacterSkin_Main:OnItemAttached(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.CurSelectedIndex == LuaIndex then
    return
  end
  local SkinID = self.SkinIDList[LuaIndex]
  if nil == SkinID then
    return
  end
  self:PlayAnimation("Switch_In")
  local OldWidget = self.WidgetBP.WheelView_List:GetEntryWidgetFromItem(self.CurSelectedIndex - 1)
  if OldWidget then
    OldWidget:PlayAnimation("Select_Out")
  end
  local NewWidget = self.WidgetBP.WheelView_List:GetEntryWidgetFromItem(LuaIndex - 1)
  if NewWidget then
    NewWidget:PlayAnimation("Select_In")
  end
  if nil ~= self.RedDotUI and not self.IsPreViewMode and self.RedDotUI:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Identity_SkinUnlock, SkinID) then
    self.RedDotUI:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Identity_SkinUnlock, {SkinID})
  end
  self.CurSelectedIndex = LuaIndex
  self.DataSystem:SetShowSkinID(SkinID)
  self:UpdateSkinChangeContext()
end

function c_UMG_CharacterSkin_Main:OnWheelViewEntryClicked(DelegateID, LuaIndex)
  if self.CurSelectedIndex == LuaIndex then
    return
  end
  self.WidgetBP.WheelView_List:SetAttacheditemByIndex(LuaIndex - 1)
end

function c_UMG_CharacterSkin_Main:LoadEntryIcon(IconTexture, LuaIndex, IconName)
  local Widget = self.WidgetBP.WheelView_List:GetEntryWidgetFromItem(LuaIndex - 1)
  if not Widget or not IconTexture then
    return
  end
  if Widget[IconName] then
    Widget[IconName]:SetBrushFromTexture(IconTexture)
  end
end

function c_UMG_CharacterSkin_Main:UpdateSkinChange()
  local SkinID = self.SkinIDList[self.CurSelectedIndex]
  if nil == SkinID then
    return
  end
  if #self.SkinIDList <= 1 then
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Collapsed)
  elseif 1 == self.CurSelectedIndex then
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  elseif self.CurSelectedIndex == #self.SkinIDList then
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:SetWidgetLuaBindingValue("Text_Name_Text", _SP.MultiLanguageManager:GetLanguageTransData(self.PlayerDetailDataModule:GetCharacterSkinName(self.CurCharacterID, SkinID)))
  self:SetWidgetLuaBindingValue("Text_Scope_Text", self.DataSystem:GetCharacterSkinType(SkinID) == _SP.DataManager.DataEnumTypeConfig.CharacterSkinType.Normal and _SP.MultiLanguageManager:GetLanguageTransData(1630000002) or "")
  self:SetWidgetLuaBindingValue("Text_Information_Text", _SP.MultiLanguageManager:GetLanguageTransData(self.PlayerDetailDataModule:GetCharacterSkinDesc(self.CurCharacterID, SkinID)))
  if self.IsPreViewMode or self.IsHiddenState then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Sate_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Sate_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.CurCharacterSkinIndex == self.CurSelectedIndex then
      self:SetWidgetLuaBindingValue("WidgetSwitcher_Sate_ActiveWidgetIndex", 0)
    else
      local IsOwner = self.PlayerDetailDataModule:IsCharacterSkinUnlocked(SkinID)
      if IsOwner then
        self:SetWidgetLuaBindingValue("WidgetSwitcher_Sate_ActiveWidgetIndex", 1)
      else
        self:SetWidgetLuaBindingValue("WidgetSwitcher_Sate_ActiveWidgetIndex", 2)
        if self.LimitedTextController then
          local UnLockParams = {
            UnLockItemID = self.PlayerDetailDataModule:GetCharacterSkinUnlockItemID(SkinID)
          }
          self.LimitedTextController:SetLimitedParams(0, nil, UnLockParams)
        end
      end
    end
  end
end

function c_UMG_CharacterSkin_Main:OnCharacterSkinChanged(inst_id, old_skin_id, skin_id)
  self.CurCharacterSkinIndex = self:GetSelectedIndexBySkinID(skin_id)
  self:UpdateSkinChangeContext()
end

function c_UMG_CharacterSkin_Main:UpdateSkinChangeContext()
  for i = 1, #self.SkinIDList do
    local Widget = self.WidgetBP.WheelView_List:GetEntryWidgetFromItem(i - 1)
    if nil ~= Widget then
      self:UpdateSelectAndMask(Widget, i)
    end
  end
  self:UpdateSkinChange()
  self.WidgetBP.WheelView_List:InvalidateLayoutAndVolatility()
end

function c_UMG_CharacterSkin_Main:BindEvent_Btn_SkinSwitch_Btn_ClickArea_OnClicked()
  self.FightModelState = not self.FightModelState
  self:UpdateFightModel()
end

function c_UMG_CharacterSkin_Main:UpdateFightModel()
  self:SetWidgetLuaBindingValue("Btn_SkinSwitch_Text_SkinSwitch_Text", self.FightModelState and "\230\136\152\230\150\151\230\168\161\229\188\143" or "\233\157\158\230\136\152\230\150\151\230\168\161\229\188\143")
end

function c_UMG_CharacterSkin_Main:BindEvent_Btn_Hide_Btn_ClickArea_OnClicked()
  self.IsHiddenState = true
  self:UpdateHiddenState()
end

function c_UMG_CharacterSkin_Main:BindEvent_Btn_Show_Btn_ClickArea_OnClicked()
  self.IsHiddenState = false
  self:UpdateHiddenState()
end

function c_UMG_CharacterSkin_Main:UpdateHiddenState()
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Hide_ActiveWidgetIndex", self.IsHiddenState and 1 or 0)
  local VisValue = self.IsHiddenState and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("Overlay_List_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("Overlay_124_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("HorizontalBox_ViewPortrait_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("Overlay_SkinInformation_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Sate_Visibility", VisValue)
end

function c_UMG_CharacterSkin_Main:BindEvent_Btn_ViewPortrait_Btn_ClickArea_OnClicked()
  local SkinID = self.SkinIDList[self.CurSelectedIndex]
  self.ParentSubModule:OpenCharacterViewPortrait(self.CurCharacterID, self.SkinIDList, SkinID)
end

function c_UMG_CharacterSkin_Main:BindEvent_Btn_Left_ButtonClickedEvent()
  if 1 == self.CurSelectedIndex then
    return
  end
  self:OnWheelViewEntryClicked(-1, self.CurSelectedIndex - 1)
end

function c_UMG_CharacterSkin_Main:BindEvent_Btn_Right_ButtonClickedEvent()
  if self.CurSelectedIndex == #self.SkinIDList then
    return
  end
  self:OnWheelViewEntryClicked(-1, self.CurSelectedIndex + 1)
end

function c_UMG_CharacterSkin_Main:BindEvent_Btn_Replace_ButtonClickedEvent()
  local skin_id = self.SkinIDList[self.CurSelectedIndex]
  self.PlayerDetailDataModule:Request_CharacterChangeSkin(self.CurCharacterInstID, skin_id, self.ParentSubModule.HandleProxy ~= nil and self.ParentSubModule.HandleProxy:GetTrackActionID() or 0)
end

function c_UMG_CharacterSkin_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_CharacterSkin_Main:OnDrag(DelegateID, OffsetX, OffsetY, DragReason)
  local EHardwareDevicePrimaryType = UE.EHardwareDevicePrimaryType
  if 8 == DragReason then
    self.SequenceSystem:AddCameraHeight(OffsetY)
  else
    local InputDevice
    if 0 == DragReason then
      InputDevice = EHardwareDevicePrimaryType.KeyboardAndMouse
    elseif 2 == DragReason then
      InputDevice = EHardwareDevicePrimaryType.Touch
    elseif 3 == DragReason then
      InputDevice = EHardwareDevicePrimaryType.Gamepad
    end
    if InputDevice then
      self.SequenceSystem:RotateCharacter(OffsetX, InputDevice)
    end
  end
end

function c_UMG_CharacterSkin_Main:OnTouchTwoFingerDrag(DelegateID, Delta)
end

function c_UMG_CharacterSkin_Main:OnMouseWheel(DelegateID, KeyName, WheelValue, MousePosition)
  local InputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if "Gesture_Pinch" == KeyName then
    InputDevice = UE.EHardwareDevicePrimaryType.Touch
    WheelValue = WheelValue - 1
  end
  self.SequenceSystem:ScaleCharacter(WheelValue, InputDevice)
end

return c_UMG_CharacterSkin_Main
