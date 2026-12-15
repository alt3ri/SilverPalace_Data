local c_UMG_ItemUse_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local Visible = UE.ESlateVisibility.SelfHitTestInvisible
local Collapsed = UE.ESlateVisibility.Collapsed
local RoleIconType = {Element = "Element", Ultimate = "Ultimate"}

function c_UMG_ItemUse_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChangeQuantity_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DataSystem = self:GetSubModuleSystem("Data")
  if not self.DataSystem then
    _SP.Logger.LogWarn("c_UMG_ItemUse_Base:OnInitialize DataSystem is nil, WidgetName=%s", tostring(self.WidgetName))
  end
  self.QuantityController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ChangeQuantity)
  self.EntryClickHandles = {}
  self.RoleItemLoadHandles = {}
  self:ResetRuntimeState()
end

function c_UMG_ItemUse_Base:OnUnInitialize()
  self:StopExhaustedCloseCheck()
  self:StopAllRoleEffects()
  self:UnregisterVisibleDelegates()
  self:ReleaseAllEntryDelegates()
  if self.QuantityController then
    self.QuantityController:UnBindChangeValueEvent()
    self.QuantityController = nil
  end
end

function c_UMG_ItemUse_Base:OnShow()
  self:UnregisterVisibleDelegates()
  self:ResetRuntimeState()
  if self.QuantityController then
    self.QuantityController:BindChangeValueEvent(self, self.OnQuantityChanged)
  end
  self:RegisterVisibleDelegates()
  self:RefreshStaticText()
  self:RefreshContentVisibility()
end

function c_UMG_ItemUse_Base:OnHidden()
  self:UnregisterVisibleDelegates()
  if self.DataSystem and self.DataSystem.BuffDetailsPreview then
    self.ViewModel:CloseWidget("UMG_Bag_BuffDetails")
    self.DataSystem.BuffDetailsPreview = nil
  end
  if self.QuantityController then
    self.QuantityController:UnBindChangeValueEvent()
  end
  self:ReleaseAllEntryDelegates()
  self:StopAllRoleEffects()
  self:ResetRuntimeState()
end

function c_UMG_ItemUse_Base:ResetRuntimeState()
  self:StopExhaustedCloseCheck()
  self.RoleEntryMap = {}
end

function c_UMG_ItemUse_Base:TryCloseWhenExhausted()
  if self.DataSystem:IsDuringUseItemFlow() or self:IsPlayingSuccessEffect() then
    if not self.ExhaustedCloseTickHandle then
      self.ExhaustedCloseTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnExhaustedCloseTick)
    end
    return
  end
  self:StopExhaustedCloseCheck()
  self:OnClose()
end

function c_UMG_ItemUse_Base:OnExhaustedCloseTick(DeltaTime)
  local DataSystem = self.DataSystem
  if not (self.bIsShow and DataSystem) or DataSystem:GetItemData() and DataSystem:GetMaxUseCount() > 0 then
    self:StopExhaustedCloseCheck()
    return
  end
  self:TryCloseWhenExhausted()
end

function c_UMG_ItemUse_Base:StopExhaustedCloseCheck()
  if self.ExhaustedCloseTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ExhaustedCloseTickHandle)
    self.ExhaustedCloseTickHandle = nil
  end
end

function c_UMG_ItemUse_Base:RegisterVisibleDelegates()
  if not self.DataSystem then
    return
  end
  self.ContextUpdateHandle = self.DataSystem:RegisterUseContextUpdateDelegate(self, self.OnUseContextUpdated)
  self.TeamBuffPreviewUpdateHandle = self.DataSystem:RegisterTeamBuffPreviewUpdateDelegate(self, self.OnTeamBuffPreviewUpdated)
end

function c_UMG_ItemUse_Base:UnregisterVisibleDelegates()
  if self.DataSystem then
    if self.ContextUpdateHandle then
      self.DataSystem:UnRegisterUseContextUpdateDelegate(self.ContextUpdateHandle)
    end
    if self.TeamBuffPreviewUpdateHandle then
      self.DataSystem:UnRegisterTeamBuffPreviewUpdateDelegate(self.TeamBuffPreviewUpdateHandle)
    end
  end
  self.ContextUpdateHandle = nil
  self.TeamBuffPreviewUpdateHandle = nil
end

function c_UMG_ItemUse_Base:RefreshTitle()
  local ItemData = self.DataSystem and self.DataSystem:GetItemData()
  if ItemData and ItemData.Name then
    self.WidgetBP.UMG_Popup_Top.TextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ItemData.Name))
  end
end

function c_UMG_ItemUse_Base:IsShowRoleList()
  return self:IsShowHPPreview() or self:IsShowUltimatePreview() or self.DataSystem:IsTeamBuffEffect()
end

function c_UMG_ItemUse_Base:IsShowTeamBuffContent()
  return self.DataSystem:IsTeamBuffEffect() and self.DataSystem:GetTeamBuffPreview() ~= nil
end

function c_UMG_ItemUse_Base:RebuildRoleList()
  self:ReleaseAllEntryDelegates()
  local RoleListWidget = self.WidgetBP.UniFallView_Item
  if not RoleListWidget then
    return
  end
  RoleListWidget:BP_SetListItems(#self.DataSystem:GetRoleList())
end

function c_UMG_ItemUse_Base:RefreshAllRoleEntries()
  local RoleListWidget = self.WidgetBP.UniFallView_Item
  if not RoleListWidget or not self.DataSystem then
    return
  end
  for RoleIndex = 1, #self.DataSystem:GetRoleList() do
    local Widget = RoleListWidget:GetEntryWidgetFromItem(RoleIndex - 1)
    if Widget then
      self:RefreshRoleEntry(Widget, RoleIndex)
    end
  end
end

function c_UMG_ItemUse_Base:ReleaseEntryClickDelegate(Widget)
  local BindID = self.EntryClickHandles and self.EntryClickHandles[Widget]
  if BindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    self.EntryClickHandles[Widget] = nil
  end
end

function c_UMG_ItemUse_Base:ReleaseRoleItemLoad(Widget)
  local ListDelegateID = self.RoleItemLoadHandles and self.RoleItemLoadHandles[Widget]
  if ListDelegateID then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(ListDelegateID)
    self.RoleItemLoadHandles[Widget] = nil
  end
end

function c_UMG_ItemUse_Base:ReleaseAllEntryDelegates()
  for Widget, BindID in pairs(self.EntryClickHandles or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    self.EntryClickHandles[Widget] = nil
  end
  for Widget, ListDelegateID in pairs(self.RoleItemLoadHandles or {}) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(ListDelegateID)
    self.RoleItemLoadHandles[Widget] = nil
  end
  self.RoleEntryMap = {}
end

function c_UMG_ItemUse_Base:RefreshBuffDetailsWidget()
  local DataSystem = self.DataSystem
  if not DataSystem or not DataSystem.BuffDetailsPreview then
    return
  end
  local Preview = DataSystem:GetTeamBuffPreview()
  if not Preview then
    self.ViewModel:CloseWidget("UMG_Bag_BuffDetails")
    DataSystem.BuffDetailsPreview = nil
    return
  end
  DataSystem.BuffDetailsPreview = Preview
  local Details = self.ViewModel:GetWidgetLuaObject("UMG_Bag_BuffDetails")
  if Details then
    Details:RefreshPreview(Preview)
  end
end

function c_UMG_ItemUse_Base:IsShowHPPreview()
  return false
end

function c_UMG_ItemUse_Base:IsShowUltimatePreview()
  return false
end

function c_UMG_ItemUse_Base:OnRefreshContent()
end

function c_UMG_ItemUse_Base:OnConfirm()
  self:UseItem()
end

function c_UMG_ItemUse_Base:OnPlaySuccessEffect()
end

function c_UMG_ItemUse_Base:IsPlayingSuccessEffect()
  local RoleListWidget = self.WidgetBP.UniFallView_Item
  if not RoleListWidget then
    return false
  end
  for RoleIndex = 1, #self.DataSystem:GetRoleList() do
    local Widget = RoleListWidget:GetEntryWidgetFromItem(RoleIndex - 1)
    if Widget then
      local UltimateWidget = Widget.UMG_Bag_Ultimate_Item
      if Widget:IsAnimationPlaying(Widget.HPAnim) or UltimateWidget:IsAnimationPlaying(UltimateWidget.EnergyAnim) then
        return true
      end
    end
  end
  return false
end

function c_UMG_ItemUse_Base:OnShowItemData(item_data)
  _SP.Logger.LogWithGFrameNumber("c_UMG_ItemUse_Base:OnShowItemData WidgetName=%s ItemID=%s", tostring(self.WidgetName), tostring(self.DataSystem and self.DataSystem:GetItemID()))
  self:RefreshPanel()
end

function c_UMG_ItemUse_Base:RefreshStaticText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1000002001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1000002012)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_2_Visibility", Visible)
  self:SetWidgetLuaBindingValue("UMG_Popup_Bottom_Button_Btn_3_Visibility", Collapsed)
end

function c_UMG_ItemUse_Base:RefreshPanel()
  self:RefreshQuantityControl()
  self:RefreshContentVisibility()
  self:RebuildRoleList()
  self:RefreshConfirmState()
  self:ResetNavigation()
end

function c_UMG_ItemUse_Base:RefreshContentVisibility()
  local ReactorWidget = self.WidgetBP.UMG_ReactorWidget_New
  if ReactorWidget then
    ReactorWidget:SetVisibility(Collapsed)
  end
  local RoleListWidget = self.WidgetBP.UniFallView_Item
  if RoleListWidget then
    RoleListWidget:SetVisibility(self:IsShowRoleList() and Visible or Collapsed)
  end
  local BuffWidget = self.WidgetBP.UMG_BagConsume_BuffItem
  if BuffWidget then
    BuffWidget:SetVisibility(self:IsShowTeamBuffContent() and Visible or Collapsed)
  end
  self.WidgetBP.Text_Content:SetText(self.DataSystem:GetMainDescText())
  self:RefreshTitle()
  self:OnRefreshContent()
end

function c_UMG_ItemUse_Base:RefreshQuantityControl()
  local DataSystem = self.DataSystem
  local MaxUseCount = DataSystem:GetMaxUseCount()
  if MaxUseCount <= 0 then
    self:TryCloseWhenExhausted()
    return
  end
  DataSystem:SetSelectedCount(DataSystem:GetSelectedCount())
  local ItemData = DataSystem:GetItemData()
  local EffectType = DataSystem:GetEffectType()
  local ItemEffectType = _SP.DataManager.DataEnumTypeConfig.ItemEffectType
  local IsRecoveryItem = EffectType == ItemEffectType.Blood or EffectType == ItemEffectType.PermanentLiquid or EffectType == ItemEffectType.LiquidSilver
  local IsShowQuantity = MaxUseCount > 1 and IsRecoveryItem and (not ItemData or 1 ~= ItemData.Revive)
  self.WidgetBP.HorizontalBox_Num:SetVisibility(IsShowQuantity and Visible or Collapsed)
  self.WidgetBP.ChangeQuantity_Num.Text_Num:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1010700017, nil, tostring(DataSystem:GetSelectedCount())))
  if not self.QuantityController then
    _SP.Logger.LogError("c_UMG_ItemUse_Base:RefreshQuantityControl QuantityController is nil, WidgetName=%s", tostring(self.WidgetName))
    return
  end
  self.QuantityController:SetParams({
    CurCount = DataSystem:GetSelectedCount(),
    MaxCount = MaxUseCount,
    MinCount = 1
  })
end

function c_UMG_ItemUse_Base:OnQuantityChanged(Value)
  local DataSystem = self.DataSystem
  local MaxUseCount = DataSystem:GetMaxUseCount()
  if MaxUseCount <= 0 then
    return
  end
  local NewCount = math.floor((tonumber(Value) or 1) + 0.5)
  NewCount = math.max(1, math.min(NewCount, MaxUseCount))
  self.WidgetBP.ChangeQuantity_Num.Text_Num:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1010700017, nil, tostring(NewCount)))
  if NewCount == DataSystem:GetSelectedCount() then
    return
  end
  DataSystem:SetSelectedCount(NewCount)
  self:RefreshAllRoleEntries()
  self:OnRefreshContent()
  self:RefreshConfirmState()
end

function c_UMG_ItemUse_Base:RefreshConfirmState()
  local DataSystem = self.DataSystem
  local MaxUseCount = DataSystem:GetMaxUseCount()
  local IsRoleTargetValid = DataSystem:IsShowTeam() or not self:IsShowHPPreview() and not self:IsShowUltimatePreview() or DataSystem:IsRoleTargetValid(DataSystem:GetSelectedRoleIndex())
  self:SetWidgetLuaBindingValue("ChangeQuantity_bIsEnabled", IsRoleTargetValid and MaxUseCount > 1)
  local ConfirmButton = self.WidgetBP.UMG_Popup_Bottom_Button and self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1
  if not ConfirmButton then
    return
  end
  local SelectedCount = DataSystem:GetSelectedCount()
  local IsDisabled = DataSystem:GetItemData() == nil or MaxUseCount <= 0 or SelectedCount < 1 or MaxUseCount < SelectedCount or not IsRoleTargetValid
  ConfirmButton:WBPSetDisable(IsDisabled)
end

function c_UMG_ItemUse_Base:OnUseContextUpdated()
  local DataSystem = self.DataSystem
  if not DataSystem then
    return
  end
  if not DataSystem:GetItemData() or DataSystem:GetMaxUseCount() <= 0 then
    self:TryCloseWhenExhausted()
    return
  end
  self:RefreshQuantityControl()
  self:RefreshAllRoleEntries()
  self:OnRefreshContent()
  self:RefreshConfirmState()
end

function c_UMG_ItemUse_Base:OnTeamBuffPreviewUpdated()
  self:RefreshContentVisibility()
  self:RefreshBuffDetailsWidget()
end

function c_UMG_ItemUse_Base:UseItem()
  if not self.DataSystem:StartUseItemFlow() then
    _SP.Logger.LogWarn("c_UMG_ItemUse_Base:UseItem flow not started, WidgetName=%s ItemID=%s", tostring(self.WidgetName), tostring(self.DataSystem:GetItemID()))
  end
end

function c_UMG_ItemUse_Base:OnClickCancel()
  self.DataSystem:TrackConfirmClick("1")
end

function c_UMG_ItemUse_Base:OnClose()
  self.DataSystem:TryExitSystem()
end

function c_UMG_ItemUse_Base:ResetNavigation()
  local DataSystem = self.DataSystem
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, DataSystem:IsShowTeam() and 1 or 0, true)
  _SP.UIManager:ResetAllNavigation()
  local bSelectRole = not DataSystem:IsShowTeam() and (self:IsShowHPPreview() or self:IsShowUltimatePreview()) and #DataSystem:GetRoleList() > 0
  if bSelectRole then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UniFallView_Item, DataSystem:GetSelectedRoleIndex() - 1)
  else
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1.Btn_ClickArea)
  end
end

function c_UMG_ItemUse_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized(EngineIndex, Widget)
  local RoleIndex = EngineIndex + 1
  if not Widget or not self.DataSystem:GetRoleList()[RoleIndex] then
    return
  end
  self:ResetRoleEntry(Widget)
  self.RoleEntryMap[Widget] = RoleIndex
  local CommonItem = Widget.UMG_Common_Item_Large
  if CommonItem then
    self:ReleaseEntryClickDelegate(Widget)
    self.EntryClickHandles[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(CommonItem.ButtonClickedEvent, self, function()
      self:OnRoleItemClicked(RoleIndex)
    end)
    _SP.UIManager:SetNavigationContextId(CommonItem, 2, false)
  end
  self:RefreshRoleEntry(Widget, RoleIndex)
end

function c_UMG_ItemUse_Base:BindEvent_UniFallView_Item_BP_OnEntryReleased(EngineIndex, Widget)
  if not Widget then
    return
  end
  self:ReleaseEntryClickDelegate(Widget)
  self:ReleaseRoleItemLoad(Widget)
  self.RoleEntryMap[Widget] = nil
  self:ResetRoleEntry(Widget)
end

function c_UMG_ItemUse_Base:ResetRoleEntry(Widget)
  if not Widget then
    return
  end
  Widget.UMG_Common_Item_Large:WBPSetSelect(false)
  Widget.UMG_Common_Item_Large.Btn_ClickArea:SetIsEnabled(false)
  Widget.UMG_Common_Item_Large.Slot_State:SetVisibility(Collapsed)
  Widget.SizeBox_ProgressBar:SetVisibility(Collapsed)
  Widget.Spacer_Ultimate:SetVisibility(Collapsed)
  Widget.UMG_Bag_Ultimate_Item:SetVisibility(Collapsed)
  Widget.UMG_Bag_Ultimate_Item.Image_UltimateCD_Delay:SetVisibility(Collapsed)
  Widget.UMG_Bag_Ultimate_Item.Image_UltimateCD:SetVisibility(Collapsed)
  Widget.ProgressBar_White:SetPercent(0)
  Widget.ProgressBar_Green:SetPercent(0)
  Widget:StopAnimation(Widget.HPAnim)
  Widget.UMG_Bag_Ultimate_Item:StopAnimation(Widget.UMG_Bag_Ultimate_Item.EnergyAnim)
  Widget.NiagaraSystemWidget_HP:DeactivateSystem()
  Widget.NiagaraSystemWidget_HP:SetVisibility(Collapsed)
  Widget.UMG_Bag_Ultimate_Item.Image_UltimateCD_Fx:SetVisibility(Collapsed)
end

function c_UMG_ItemUse_Base:RefreshRoleEntry(Widget, RoleIndex)
  Widget.VX:SetVisibility(Collapsed)
  local DataSystem = self.DataSystem
  local RoleID = DataSystem:GetRoleList()[RoleIndex]
  local CommonItem = Widget.UMG_Common_Item_Large
  if not RoleID then
    return
  end
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    return
  end
  local CharacterData = PlayerDetailDataModule:GetCharacterData(RoleID)
  if not CharacterData then
    return
  end
  self:ReleaseRoleItemLoad(Widget)
  local CharacterConfig = PlayerDetailDataModule:GetCharacterClientConfig(CharacterData.character_id, true)
  local CharacterItemID = CharacterConfig and CharacterConfig.ItemID
  local CharacterLevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(CharacterData.level or "")
  if CharacterItemID then
    self.RoleItemLoadHandles[Widget] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, CommonItem, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, CharacterItemID, CharacterLevelText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
    local CharacterTypeWidget = CommonItem.Slot_CornerGroup and CommonItem.Slot_CornerGroup:GetActiveChildWidget()
    if CharacterTypeWidget and CharacterTypeWidget.Img_InFormation then
      CharacterTypeWidget.Img_InFormation:SetVisibility(Collapsed)
    end
    if CharacterTypeWidget and CharacterTypeWidget.Img_Attribute then
      CharacterTypeWidget.Img_Attribute:SetVisibility(Collapsed)
    end
    local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterData.Element_Type)
    if ElementInfo and ElementInfo.ElementIconColor and CharacterTypeWidget and CharacterTypeWidget.Img_Attribute then
      self:LoadIcon(ElementInfo.ElementIconColor, self, self.OnRoleIconLoaded, Widget, RoleIndex, RoleIconType.Element)
    end
  end
  local IsDead = DataSystem:IsRoleDead(RoleIndex)
  local CanSelectRole = not DataSystem:IsShowTeam()
  local IsSelected = CanSelectRole and DataSystem:GetSelectedRoleIndex() == RoleIndex
  CommonItem:WBPSetSelect(IsSelected)
  CommonItem.Hover:SetVisibility(CanSelectRole and Visible or Collapsed)
  CommonItem.Btn_ClickArea:SetVisibility(CanSelectRole and UE.ESlateVisibility.Visible or UE.ESlateVisibility.HitTestInvisible)
  if CommonItem.Slot_State then
    CommonItem.Slot_State:SetVisibility(IsDead and Visible or Collapsed)
    if IsDead then
      CommonItem.Slot_State:SetActiveByTag("Death")
    end
  end
  CommonItem.Btn_ClickArea:SetIsEnabled(true)
  CommonItem.ItemContent.Img_Item:SetRenderOpacity(1)
  self:RefreshRoleHP(Widget, RoleIndex)
  self:RefreshRoleUltimate(Widget, RoleIndex, CharacterData.Element_Type)
end

function c_UMG_ItemUse_Base:RefreshRoleHP(Widget, RoleIndex)
  local ShowHP = self:IsShowHPPreview()
  Widget.SizeBox_ProgressBar:SetVisibility(ShowHP and Visible or Collapsed)
  if not ShowHP then
    return
  end
  Widget.ProgressBar_Green:SetVisibility(Visible)
  local CurrentPercent, PreviewPercent = self.DataSystem:GetRoleHPPreviewPercents(RoleIndex)
  Widget.ProgressBar_White:SetPercent(CurrentPercent)
  Widget.ProgressBar_Green:SetPercent(PreviewPercent)
end

function c_UMG_ItemUse_Base:RefreshRoleUltimate(Widget, RoleIndex, ElementType)
  local ShowUltimate = self:IsShowUltimatePreview()
  local UltimateWidget = Widget.UMG_Bag_Ultimate_Item
  UltimateWidget.Image_UltimateCD_Delay:SetVisibility(Collapsed)
  UltimateWidget.Image_UltimateCD:SetVisibility(Collapsed)
  Widget.Spacer_Ultimate:SetVisibility(ShowUltimate and Visible or Collapsed)
  UltimateWidget:SetVisibility(ShowUltimate and Visible or Collapsed)
  if not ShowUltimate then
    return
  end
  local CurrentPercent, PreviewPercent, EnergyData = self.DataSystem:GetRoleEnergyPreviewPercents(RoleIndex)
  if not CurrentPercent then
    return
  end
  UltimateWidget.Image_UltimateCD_Delay:SetVisibility(Visible)
  UltimateWidget.Image_UltimateCD:SetVisibility(Visible)
  local RecoverAnimation = self.UltimateRecoverAnimations and self.UltimateRecoverAnimations[RoleIndex]
  if RecoverAnimation then
    PreviewPercent = RecoverAnimation.TargetPercent
  end
  local ElementColor = ElementType and UltimateWidget.Image_Color[ElementType]
  if ElementColor then
    UltimateWidget.Image_UltimateCD:SetColorAndOpacity(ElementColor)
  end
  local CurrentMaterial = UltimateWidget.Image_UltimateCD:GetDynamicMaterial()
  local PreviewMaterial = UltimateWidget.Image_UltimateCD_Delay:GetDynamicMaterial()
  if CurrentMaterial and not RecoverAnimation then
    CurrentMaterial:SetScalarParameterValue("Percent", CurrentPercent)
  end
  if PreviewMaterial then
    PreviewMaterial:SetScalarParameterValue("Percent", PreviewPercent)
  end
  if EnergyData.Icon then
    self:LoadIcon(EnergyData.Icon, self, self.OnRoleIconLoaded, Widget, RoleIndex, RoleIconType.Ultimate)
  end
end

function c_UMG_ItemUse_Base:OnRoleItemClicked(RoleIndex)
  if self.DataSystem:IsShowTeam() then
    return
  end
  self.DataSystem:SetSelectedRoleIndex(RoleIndex)
  self:RefreshQuantityControl()
  self:RefreshAllRoleEntries()
  self:RefreshConfirmState()
end

function c_UMG_ItemUse_Base:OnRoleIconLoaded(Texture, Widget, RoleIndex, IconType)
  if not Texture or self.RoleEntryMap[Widget] ~= RoleIndex then
    return
  end
  if IconType == RoleIconType.Element then
    local CommonItem = Widget.UMG_Common_Item_Large
    local CharacterTypeWidget = CommonItem.Slot_CornerGroup and CommonItem.Slot_CornerGroup:GetActiveChildWidget()
    if CharacterTypeWidget and CharacterTypeWidget.Img_Attribute then
      CharacterTypeWidget.Img_Attribute:SetBrushFromTexture(Texture)
      CharacterTypeWidget.Img_Attribute:SetVisibility(Visible)
    end
  elseif IconType == RoleIconType.Ultimate then
    Widget.UMG_Bag_Ultimate_Item.Image_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_ItemUse_Base:StopAllRoleEffects()
  local RoleListWidget = self.WidgetBP.UniFallView_Item
  if not RoleListWidget then
    return
  end
  for RoleIndex = 1, #self.DataSystem:GetRoleList() do
    local Widget = RoleListWidget:GetEntryWidgetFromItem(RoleIndex - 1)
    if Widget then
      Widget:StopAnimation(Widget.HPAnim)
      Widget.UMG_Bag_Ultimate_Item:StopAnimation(Widget.UMG_Bag_Ultimate_Item.EnergyAnim)
      Widget.NiagaraSystemWidget_HP:DeactivateSystem()
    end
  end
end

function c_UMG_ItemUse_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local DataSystem = self.DataSystem
  if not DataSystem:ValidateCommonUseConditions() then
    return
  end
  DataSystem:TrackConfirmClick("2")
  if not DataSystem:ValidateSatietyCondition() then
    return
  end
  self:OnConfirm()
end

function c_UMG_ItemUse_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:OnClickCancel()
  self:OnClose()
end

function c_UMG_ItemUse_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnClickCancel()
  self:OnClose()
end

function c_UMG_ItemUse_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:OnClickCancel()
  self:OnClose()
end

function c_UMG_ItemUse_Base:BindEvent_ChangeQuantity_Slider_ChangeCount_OnValueChanged(Value)
  self:OnQuantityChanged(Value)
end

return c_UMG_ItemUse_Base
