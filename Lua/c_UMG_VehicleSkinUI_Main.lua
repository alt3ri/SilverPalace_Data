local c_UMG_VehicleSkinUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SkinRarityIconPath = {
  [3] = "/Game/UI/Common/Atlas/Icon/Vehicle/Quality/T_VehicleSkinUI_Quality_01.T_VehicleSkinUI_Quality_01",
  [4] = "/Game/UI/Common/Atlas/Icon/Vehicle/Quality/T_VehicleSkinUI_Quality_02.T_VehicleSkinUI_Quality_02",
  [5] = "/Game/UI/Common/Atlas/Icon/Vehicle/Quality/T_VehicleSkinUI_Quality_00.T_VehicleSkinUI_Quality_00"
}

function c_UMG_VehicleSkinUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_VehicleSkinUI_Deailt_Panel_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_VehicleSkinUI_Deailt_Panel_Equipped_Text_Equipped_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_Text_Deailt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Hide_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Show_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = nil
  self.SkinSystem = self:GetSubModuleSystem("SkinSystem")
  if nil == self.SkinSystem then
    _SP.Logger.LogError("c_UMG_VehicleSkinUI_Main:OnInitialize: SkinSystem is nil")
    return
  end
  self.VehicleModule = self:GetOtherSubModule("Vehicle")
  if nil == self.VehicleModule then
    _SP.Logger.LogError("c_UMG_VehicleSkinUI_Main:OnInitialize: VehicleModule is nil")
    return
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self:InitDetailPanelText()
  self:RegisterDelegateEvents()
  self._item_click_handles = {}
  self._vehicle_data_handle = nil
  self._old_select_index = nil
  self.RedDotHandleMap = {}
  self.CurContextId = nil
  self._track_skin_id_before = ""
end

function c_UMG_VehicleSkinUI_Main:OnUnInitialize()
  self:ReleaseIconLoader()
  self:StopUserWidgetAnimation(self.WidgetBP, "PreviewAnim")
  self:UnRegisterVehicleDataHandle()
  self:UnRegisterRedDot()
  self:UnRegisterListHandles()
  self._old_select_index = nil
  self.RedDotUIModule = nil
  self.RedDotHandleMap = {}
  self.CurContextId = nil
  self._track_skin_id_before = ""
end

function c_UMG_VehicleSkinUI_Main:OnShow()
  if self.VehicleModule == nil then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:OnShow: VehicleModule is nil")
    return
  end
  self:UnRegisterVehicleDataHandle()
  self:UnRegisterListHandles()
  self:UnRegisterRedDot()
  self.RedDotHandleMap = {}
  self:ReleaseIconLoader()
  self:StopUserWidgetAnimation(self.WidgetBP, "PreviewAnim")
  self:RegisterDelegateEvents()
  self.SkinSystem:SetReviewMode(false)
  self.VehicleModule:SetFocusShow(false)
  self.CurContextId = nil
  self._old_select_index = nil
  self._track_skin_id_before = ""
  self:SetWidgetLuaBindingValue("Btn_Show_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Hide_Visibility", UE.ESlateVisibility.Visible)
  self:ApplyOpenModeVisibility()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:RegisterMainFrameContent(self)
    MainFrameModule:ChangeSkillBG(true)
  end
  if self.SkinSystem:IsSingleItemPreview() then
    self:RefreshDetailPanel(self.SkinSystem:GetPreviewSkinData())
    _SP.UIManager:SwitchFocus(self.WidgetBP)
    return
  end
  self:BindIconLoader()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_VehicleSkinUI_Deailt_Panel.Btn_Equip, 1)
  self:RegisterVehicleDataHandle()
  self:InitSkinDataFromVehicle()
  local Snapshot = self.VehicleModule:GetVehicleDataSnapshot()
  local Equipped = Snapshot and Snapshot.equipped
  self._track_skin_id_before = tostring(Equipped and Equipped.skin_id or "")
  if Equipped then
    self.VehicleModule:TrackDataReport_Mount_ShowEnter({
      mount_id = Equipped.id,
      mount_uid = Equipped.uid,
      is_owned = nil ~= Equipped.uid and self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Owned or self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Unowned
    })
  end
end

function c_UMG_VehicleSkinUI_Main:RegisterVehicleDataHandle()
  if self._vehicle_data_handle ~= nil then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:RegisterVehicleDataHandle: vehicle data handle already exists")
    return
  end
  self._vehicle_data_handle = self.VehicleModule:RegisterVehicleDataChangedDelegate(self, self.OnVehicleDataChanged)
end

function c_UMG_VehicleSkinUI_Main:UnRegisterVehicleDataHandle()
  if self._vehicle_data_handle ~= nil and nil ~= self.VehicleModule then
    self.VehicleModule:UnRegisterVehicleDataChangedDelegate(self._vehicle_data_handle)
  end
  if self.OnDragDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragDeleID)
    self.OnDragDeleID = nil
  end
  if self.OnMouseWheelDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMouseWheelDeleID)
    self.OnMouseWheelDeleID = nil
  end
  self._vehicle_data_handle = nil
end

function c_UMG_VehicleSkinUI_Main:UnRegisterRedDot()
  if self.RedDotUIModule then
    for _, RedDotHandle in pairs(self.RedDotHandleMap or {}) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
    end
  end
end

function c_UMG_VehicleSkinUI_Main:OnVehicleDataChanged(reason, vehicle_data)
  if self.SkinSystem:IsSingleItemPreview() then
    return
  end
  local Reason = self.VehicleModule.SubModuleConfig.VehicleDataChangedReason
  if reason == Reason.FullData or reason == Reason.VehicleAdded then
    self:InitSkinDataFromVehicle()
  elseif reason == Reason.EquippedChanged then
    self:UpdateEquipState(false)
    self.SkinSystem:LoadAndSortSkinData()
    self:UpdateEquipState(true)
    local Data = self.SkinSystem:GetSelectSkinData()
    if nil == Data then
      _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_ButtonClickedEvent: Data is nil")
      return
    end
    self:RefreshDetailPanel(Data)
  end
end

function c_UMG_VehicleSkinUI_Main:UpdateEquipState(bState)
  if self.WidgetBP and self.WidgetBP.UniFallView then
    local system = self.SkinSystem
    local EquipID = system:GetEquippedSkinID()
    local index = system:GetIndexByID(EquipID)
    if index <= 0 then
      return
    end
    local widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(index - 1)
    if widget then
      self:SetItemEquip(bState, widget)
    end
  end
end

function c_UMG_VehicleSkinUI_Main:InitSkinDataFromVehicle()
  if self.SkinSystem:IsSingleItemPreview() then
    return
  end
  self.SkinSystem:LoadAndSortSkinData()
  self:RegisterListHandles()
  self:RefreshSkinListCount()
end

function c_UMG_VehicleSkinUI_Main:RegisterDelegateEvents()
  self.WidgetBP.Dragpanel:SetEnableTouchPinchScale(true)
  if self.OnDragDeleID == nil then
    self.OnDragDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.Dragpanel.OnDrag, self, self.OnDrag)
  end
  if nil == self.OnMouseWheelDeleID then
    self.OnMouseWheelDeleID = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(self.WidgetBP.Dragpanel.OnMouseWheelEvent, self, self.OnDragPanelWheel)
  end
end

function c_UMG_VehicleSkinUI_Main:OnDrag(DelegateID, OffsetX, OffsetY, DragReason)
  if not self.SkinSystem:GetReviewMode() then
    return
  end
  local value = 3 == DragReason and 1 or -1
  local InputDevice = 2 == DragReason and UE.EHardwareDevicePrimaryType.Touch or 3 == DragReason and UE.EHardwareDevicePrimaryType.Gamepad or UE.EHardwareDevicePrimaryType.KeyboardAndMouse
  self.VehicleModule:RotateCharacterByDelta(OffsetX * value, InputDevice)
end

function c_UMG_VehicleSkinUI_Main:OnDragPanelWheel(DelegateID, KeyName, WheelValue, MousePosition)
  if not self.SkinSystem:GetReviewMode() then
    return
  end
  local InputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if "Gesture_Pinch" == KeyName then
    InputDevice = UE.EHardwareDevicePrimaryType.Touch
    WheelValue = WheelValue - 1
  end
  self.VehicleModule:ScaleCharacterByDelta(WheelValue, InputDevice)
end

function c_UMG_VehicleSkinUI_Main:SelectDefaultSkin()
  if self.SkinSystem:IsSingleItemPreview() then
    return
  end
  local UniFallView = self.WidgetBP.UniFallView
  if not UniFallView then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:SelectDefaultSkin: UniFallView is nil")
    return
  end
  if self.SkinSystem:GetSkinDataCount() <= 0 then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:SelectDefaultSkin: skin data is empty")
    return
  end
  local selectindex = self.SkinSystem:GetSelectSkinIndex()
  if selectindex <= 0 then
    selectindex = 1
  end
  local skinData = self.SkinSystem:SelectSkinByIndex(selectindex)
  if skinData then
    UniFallView:BP_ScrollItemIntoView(selectindex - 1)
    self:RefreshDetailPanel(skinData)
  end
  local widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(selectindex - 1)
  if widget then
    widget:WBPSetSelect(true)
    self._old_select_index = selectindex
  end
end

function c_UMG_VehicleSkinUI_Main:OnHidden()
  local bSingleItemPreview = self.SkinSystem and self.SkinSystem:IsSingleItemPreview()
  local Data = not bSingleItemPreview and self.SkinSystem and self.SkinSystem:GetSelectSkinData()
  local Snapshot = not bSingleItemPreview and self.VehicleModule and self.VehicleModule:GetVehicleDataSnapshot()
  local Equipped = Snapshot and Snapshot.equipped
  if Data and Equipped then
    self.VehicleModule:TrackDataReport_Mount_ShowLeave({
      mount_id = Equipped.id,
      mount_uid = Equipped.uid,
      is_owned = Equipped.uid ~= nil and self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Owned or self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Unowned,
      skin_id = Data.ID,
      skin_id_before = self._track_skin_id_before
    })
  end
  self:StopUserWidgetAnimation(self.WidgetBP, "PreviewAnim")
  self:UnRegisterVehicleDataHandle()
  self:UnRegisterRedDot()
  self.RedDotHandleMap = {}
  self:UnRegisterListHandles()
  self:ReleaseIconLoader()
end

function c_UMG_VehicleSkinUI_Main:ApplyOpenModeVisibility()
  if self.SkinSystem == nil then
    return
  end
  local bSingleItemPreview = self.SkinSystem:IsSingleItemPreview()
  self:SetWidgetLuaBindingValue("Overlay_Visibility", bSingleItemPreview and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UniFallView_Visibility", bSingleItemPreview and UE.ESlateVisibility.Collapsed or self.SkinSystem:GetReviewMode() and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Visible)
  self.WidgetBP.UMG_VehicleSkinUI_Deailt_Panel.Switcher_State:SetVisibility(bSingleItemPreview and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_VehicleSkinUI_Main:Common_In_OnAnimationEnd()
  c_UMG_VehicleSkinUI_Main.Super.Common_In_OnAnimationEnd(self)
  self:ApplyOpenModeVisibility()
end

function c_UMG_VehicleSkinUI_Main:Common_Out_OnAnimationEnd()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:UnRegisterMainFrameContent(self)
  end
  c_UMG_VehicleSkinUI_Main.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_VehicleSkinUI_Main:BindIconLoader()
  if self.IconLoader ~= nil then
    self:ReleaseIconLoader()
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader("Socialization_MainFrame")
end

function c_UMG_VehicleSkinUI_Main:ReleaseIconLoader()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_VehicleSkinUI_Main:RegisterListHandles()
  local UniFallView = self.WidgetBP.UniFallView
  if not UniFallView then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:RegisterListHandles: UniFallView is nil")
    return
  end
  self._handle_entry_initialized = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized_SkinItem)
  self._handle_entry_released = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(UniFallView.BP_OnEntryReleased, self, self.OnEntryReleased_SkinItem)
end

function c_UMG_VehicleSkinUI_Main:UnRegisterListHandles()
  if self._handle_entry_initialized then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._handle_entry_initialized)
    self._handle_entry_initialized = nil
  end
  if self._handle_entry_released then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._handle_entry_released)
    self._handle_entry_released = nil
  end
  if self._item_click_handles then
    for _, handle in pairs(self._item_click_handles) do
      _SP.DelegateEntry:UnRegisterCppDelegate(handle)
    end
    self._item_click_handles = {}
  end
end

function c_UMG_VehicleSkinUI_Main:RefreshSkinListCount()
  local UniFallView = self.WidgetBP.UniFallView
  if not UniFallView then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:RefreshSkinListCount: UniFallView is nil")
    return
  end
  local count = self.SkinSystem:GetSkinDataCount()
  UniFallView:BP_SetListItems(count)
end

function c_UMG_VehicleSkinUI_Main:OnEntryInitialized_SkinItem(delegateID, itemIndex, ItemWidget)
  if self.SkinSystem:IsSingleItemPreview() then
    return
  end
  local skinData = self.SkinSystem:GetSkinDataByIndex(itemIndex + 1)
  if nil == skinData then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:OnEntryInitialized_SkinItem: skin data is nil, itemIndex=%s", tostring(itemIndex))
    return
  end
  local listIndex = itemIndex + 1
  local IconPath = skinData.IconPath
  if type(IconPath) == "string" and "" ~= IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.OnSkinIconLoaded, ItemWidget.Img_VehicleIcon)
  end
  local SkinRarity = skinData.SkinRarity
  if type(SkinRarity) == "number" and SkinRarityIconPath[SkinRarity] then
    self.IconLoader:LoadIcon(SkinRarityIconPath[SkinRarity], self, self.OnSkinIconLoaded, ItemWidget.Img_Quality_Bg)
  end
  local bUnlocked = self.SkinSystem:IsSkinUnlocked(skinData.ID)
  if ItemWidget.Lock then
    ItemWidget.Lock:SetVisibility(bUnlocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  end
  if ItemWidget.Text_Name then
    ItemWidget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(skinData.SkinName))
  end
  local SlateColor = UE.FSlateColor()
  local colorIndex = bUnlocked and 2 or 1
  SlateColor.SpecifiedColor = ItemWidget.Text_Color[colorIndex]
  if SlateColor and SlateColor.SpecifiedColor then
    ItemWidget.Text_Name:SetColorAndOpacity(SlateColor)
  end
  local EquipID = self.SkinSystem:GetEquippedSkinID()
  self:SetItemEquip(EquipID == skinData.ID, ItemWidget)
  if self._item_click_handles[listIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._item_click_handles[listIndex])
  end
  if ItemWidget.Button_Click and ItemWidget.Button_Click.OnClicked then
    self._item_click_handles[listIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemWidget.Button_Click.OnClicked, self, self.OnClicked_SkinItem, listIndex, ItemWidget)
  end
  if self.RedDotUIModule and ItemWidget.UMG_Common_RedDot then
    if self.RedDotHandleMap[listIndex] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandleMap[listIndex])
      self.RedDotHandleMap[listIndex] = nil
    end
    self.RedDotHandleMap[listIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Vehicle_Skin_New, ItemWidget.UMG_Common_RedDot, skinData.ID)
  end
end

function c_UMG_VehicleSkinUI_Main:SetItemEquip(bEquip, widget)
  if widget then
    widget.Check:SetVisibility(bEquip and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_VehicleSkinUI_Main:OnEntryReleased_SkinItem(delegateID, itemIndex, ItemWidget)
  local listIndex = itemIndex + 1
  if self._item_click_handles and self._item_click_handles[listIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._item_click_handles[listIndex])
    self._item_click_handles[listIndex] = nil
  end
end

function c_UMG_VehicleSkinUI_Main:BindEvent_UniFallView_BP_OnListInitFinished()
  if self.SkinSystem:IsSingleItemPreview() then
    return
  end
  self:SelectDefaultSkin()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_VehicleSkinUI_Main:OnSkinIconLoaded(Texture, IconWidget)
  if IconWidget and Texture then
    IconWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_VehicleSkinUI_Main:InitDetailPanelText()
  self:SetWidgetLuaBindingLocalizedText("UMG_VehicleSkinUI_Deailt_Panel_Equipped_Text_Equipped_Text", 1671000019)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_InputPrompt_Txt_Key_Text", 1000001004)
end

function c_UMG_VehicleSkinUI_Main:OnClicked_SkinItem(delegateID, listIndex, ItemWidget)
  if self.SkinSystem:IsSingleItemPreview() then
    return
  end
  local selectindex = self.SkinSystem:GetSelectSkinIndex()
  if selectindex == listIndex then
    return
  end
  local skinData = self.SkinSystem:SelectSkinByIndex(listIndex)
  if nil == skinData then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:OnClicked_SkinItem: skin data is nil, listIndex=%s", tostring(listIndex))
    return
  end
  self:RefreshDetailPanel(skinData, true)
  if self._old_select_index then
    local UniFallView = self.WidgetBP and self.WidgetBP.UniFallView
    local OldWidget = UniFallView and UniFallView:GetEntryWidgetFromItem(self._old_select_index - 1)
    if OldWidget then
      OldWidget:WBPSetSelect(false)
    end
  end
  if ItemWidget then
    ItemWidget:WBPSetSelect(true)
  end
  self._old_select_index = listIndex
end

function c_UMG_VehicleSkinUI_Main:HandleUnlockedSkinState()
  self:SetWidgetLuaBindingLocalizedText("UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_Text_Info_Text", 1671000018)
  local Data = self.SkinSystem:GetSelectSkinData()
  if nil == Data then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:HandleUnlockedSkinState: Data is nil")
    return
  end
  self.WidgetBP.UMG_VehicleSkinUI_Deailt_Panel.Btn_Equip:WBPSetDisable(self.SkinSystem:GetRideState())
end

function c_UMG_VehicleSkinUI_Main:RefreshDetailPanel(skinData, bPlayAnim)
  if nil == skinData then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:RefreshDetailPanel: skinData is nil")
    return
  end
  self.SkinSystem:SetSelectSkinData(skinData)
  self:SetWidgetLuaBindingLocalizedText("UMG_VehicleSkinUI_Deailt_Panel_Text_Title_Text", skinData.SkinName)
  self:SetWidgetLuaBindingLocalizedText("UMG_VehicleSkinUI_Deailt_Panel_Text_Desc_Text", skinData.SkinDescription)
  if self.SkinSystem:IsSingleItemPreview() then
    self.CurContextId = 4
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.CurContextId, false, false)
    self.VehicleModule:SetHorseShow(skinData.ID)
    self:ApplyOpenModeVisibility()
    return
  end
  local stateIndex = 0
  local ContextId = 2
  local equippedID = self.SkinSystem:GetEquippedSkinID()
  local bUnlocked = self.SkinSystem:IsSkinUnlocked(skinData.ID)
  if skinData.ID == equippedID then
    stateIndex = 0
  elseif bUnlocked then
    stateIndex = 1
    ContextId = 1
    self:HandleUnlockedSkinState()
  elseif 2 == skinData.SourceType then
    stateIndex = 1
    ContextId = 1
    self:SetWidgetLuaBindingLocalizedText("UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_Text_Info_Text", 1671000016)
  elseif 1 == skinData.SourceType then
    stateIndex = 2
    ContextId = 2
    if type(skinData.JumpDesc) == "table" and type(skinData.JumpDesc[1]) == "number" then
      self:SetWidgetLuaBindingLocalizedText("UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_Text_Deailt_Text", skinData.JumpDesc[1])
    end
  end
  self:SetWidgetLuaBindingValue("UMG_VehicleSkinUI_Deailt_Panel_Switcher_State_ActiveWidgetIndex", stateIndex)
  self.CurContextId = ContextId
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, false, false)
  local selectindex = self.SkinSystem:GetSelectSkinIndex()
  self.WidgetBP.UniFallView:BP_SetSelectedItem(selectindex - 1)
  local Deailt = self.WidgetBP.UMG_VehicleSkinUI_Deailt_Panel
  if bPlayAnim and Deailt and Deailt.SwitchAnim then
    Deailt:PlayAnimation(Deailt.SwitchAnim)
  end
  self:MarkItemRedDotRead(skinData.ID)
  self.VehicleModule:SetHorseShow(skinData.ID)
end

function c_UMG_VehicleSkinUI_Main:MarkItemRedDotRead(SkinID)
  if self.SkinSystem:IsSingleItemPreview() then
    return
  end
  if self.RedDotUIModule and self.RedDotUIModule.MarkDynamicRedDotRead and SkinID then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Vehicle_Skin_New, {SkinID})
  end
end

function c_UMG_VehicleSkinUI_Main:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_ButtonClickedEvent()
  if self.SkinSystem:IsSingleItemPreview() then
    return
  end
  if self.VehicleModule == nil then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_ButtonClickedEvent: VehicleModule is nil")
    return
  end
  local system = self.SkinSystem
  local Data = system:GetSelectSkinData()
  if nil == Data then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_ButtonClickedEvent: Data is nil")
    return
  end
  local Snapshot = self.VehicleModule:GetVehicleDataSnapshot()
  local Equipped = Snapshot and Snapshot.equipped
  self.VehicleModule:TrackDataReport_Mount_Show({
    mount_id = Equipped and Equipped.id or "",
    mount_uid = Data.Uid or Equipped and Equipped.uid or "",
    is_owned = nil ~= Data.Uid and self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Owned or self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Unowned,
    skin_id = Data.ID,
    button_name = self.VehicleModule.SubModuleConfig.MountTrackConfig.ShowButton.Equip
  })
  local equippedID = system:GetEquippedSkinID()
  if Data.ID == equippedID then
    return
  end
  if system:IsSkinUnlocked(Data.ID) then
    if system:GetRideState() then
      system:ShowToastWidgetByID(1671000023)
    else
      system:EquipSelectedSkin()
    end
  else
  end
end

function c_UMG_VehicleSkinUI_Main:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_Button_Click_OnClicked()
  if self.SkinSystem:IsSingleItemPreview() then
    return
  end
  if self.VehicleModule == nil then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_Button_Click_OnClicked: VehicleModule is nil")
    return
  end
  local skinData = self.SkinSystem:GetSelectSkinData()
  if nil == skinData then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_Button_Click_OnClicked: Data is nil")
    return
  end
  local Snapshot = self.VehicleModule:GetVehicleDataSnapshot()
  local Equipped = Snapshot and Snapshot.equipped
  self.VehicleModule:TrackDataReport_Mount_Show({
    mount_id = Equipped and Equipped.id or "",
    mount_uid = skinData.Uid or Equipped and Equipped.uid or "",
    is_owned = nil ~= skinData.Uid and self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Owned or self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Unowned,
    skin_id = skinData.ID,
    button_name = 2 == skinData.SourceType and self.VehicleModule.SubModuleConfig.MountTrackConfig.ShowButton.ShopPurchase or self.VehicleModule.SubModuleConfig.MountTrackConfig.ShowButton.InGameObtain
  })
  local equippedID = self.SkinSystem:GetEquippedSkinID()
  if skinData.ID == equippedID then
    return
  end
  local jumpID = skinData.SourceId[1]
  if nil == jumpID then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main: source jump ID is invalid, skinID=%s", tostring(skinData and skinData.ID))
    return
  end
  if not _SP.SystemFunctionController:IsSystemJumpValid(jumpID) or not _SP.SystemFunctionController:IsSystemJumpUnlock(jumpID) then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main: source jump is unavailable, jumpID=%s", tostring(jumpID))
    return
  end
  _SP.SystemFunctionController:ExecuteSystemJump(jumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function c_UMG_VehicleSkinUI_Main:BindEvent_Btn_Show_ButtonClickedEvent()
  self:ChangeReviewMode()
end

function c_UMG_VehicleSkinUI_Main:BindEvent_Btn_Hide_ButtonClickedEvent()
  self:ChangeReviewMode()
end

function c_UMG_VehicleSkinUI_Main:ChangeReviewMode()
  self.SkinSystem:SetReviewMode(not self.SkinSystem:GetReviewMode())
  local bReviewMode = self.SkinSystem:GetReviewMode()
  local SPSequenceModule = self:GetOtherSubModule("SPSequenceManager")
  local HorseTeamState = nil ~= SPSequenceModule and nil ~= SPSequenceModule.SubModuleConfig and SPSequenceModule.SubModuleConfig.HorseTeamState or nil
  if nil == HorseTeamState then
    _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:ChangeReviewMode HorseTeamState is nil")
  else
    local StateID = bReviewMode and HorseTeamState.Observe or HorseTeamState.Skin
    if not self.VehicleModule:SwitchHorseTeamState(StateID) then
      _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main:ChangeReviewMode failed to switch HorseTeamState, StateID=%s", tostring(StateID))
    end
  end
  self.VehicleModule:SetFocusShow(bReviewMode)
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:UpdatePreviewAnim(bReviewMode)
    MainFrameModule:SetTabShortcutKeyEnable(not bReviewMode)
  end
  self:SetWidgetLuaBindingValue("Btn_Show_Visibility", bReviewMode and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Hide_Visibility", bReviewMode and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  if bReviewMode and not self.SkinSystem:IsSingleItemPreview() then
    self:SetWidgetLuaBindingValue("UniFallView_Visibility", UE.ESlateVisibility.HitTestInvisible)
  end
  local PlayMode = bReviewMode and 0 or 1
  self:PlayUserWidgetAnimation({
    WidgetBP = self.WidgetBP,
    AnimationName = "PreviewAnim",
    LuaObject = self,
    Callback = self.OnPreviewAnimationFinished,
    CallbackParams = {},
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = PlayMode,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  })
  if self.SkinSystem:IsSingleItemPreview() then
    self:ApplyOpenModeVisibility()
  end
  if bReviewMode then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 3)
  elseif type(self.CurContextId) == "number" then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.CurContextId)
  end
end

function c_UMG_VehicleSkinUI_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local bReviewMode = self.SkinSystem:GetReviewMode()
  if not bReviewMode then
    return false
  end
  local Enum = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  if UIInputEvent.InputLogicKey == Enum.LK_Gamepad_B or UIInputEvent.InputLogicKey == Enum.LK_Key_Escape then
    self:ChangeReviewMode()
    return true
  end
  return false
end

function c_UMG_VehicleSkinUI_Main:OnPreviewAnimationFinished()
  if self.SkinSystem:IsSingleItemPreview() or not self.SkinSystem:GetReviewMode() then
    self:ApplyOpenModeVisibility()
  end
end

return c_UMG_VehicleSkinUI_Main
