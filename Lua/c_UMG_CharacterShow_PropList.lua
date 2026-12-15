local c_UMG_CharacterShow_PropList = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")
local TooltipType = {
  Item = 1,
  Motive = 2,
  Equip = 3,
  BaseEquip = 4
}

function c_UMG_CharacterShow_PropList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UniFallView_Prop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SortFilter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tooltip_Equip_Refine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tooltip_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tooltip_Motive_Enhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Prop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Prop_WBP_Common_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Prop_WBP_Common_Reverse_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Empty_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Prop_WBP_Common_Sort_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tooltip_Equip_Refine_Base_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Tooltip_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList:OnInitialize() : PlayerDetailDataModule is nil")
    return
  end
  self.ItemTableReaderModule = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReaderModule then
    _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList:OnInitialize() : ItemTableReaderModule is nil")
    return
  end
  self.ButtonBinds = {}
  self.ItemWidgetDelegateList = {}
  self.ItemDataList = {}
  self.CostItemList = {}
  self.bindLock = {}
  self.btnSortBinds = {}
  self.checkBoxSortBinds = {}
  self._sort_out_tick_bind = nil
  self._sort_out_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._sort_out_timer:Bind(self, self._OnSortOutEnd)
  self._tooltip_out_tick_bind = nil
  self._tooltip_out_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._tooltip_out_timer:Bind(self, self._OnTooltipOutEnd)
  self._tooltip_animation_token = 0
  self._tooltip_out_token = nil
  self._tooltip_out_type = nil
  self._current_tooltip_type = nil
  self.curSelectItem = nil
  self.ItemTooltipWidget = nil
  self.ItemEquipTooltipWidget = nil
  self.ItemMotiveTooltipWidget = nil
  self.curOrder = _SP.DataManager.DataEnumTypeConfig.EquipmentSortOrder.Descending
  self.ShowSortList = false
  self.ShowFilter = false
  self.DataType = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.EquipTooltipInfo = self.ViewModel:GetWidgetLuaObject("UMG_Common_ItemTooltip_Equipment_Core")
  if self.EquipTooltipInfo then
    self.EquipTooltipInfo:ItemTooltip_Equipment_Core_Init(self.ParentSubModule, "EquipCost")
  end
  self.BaseEquipTooltipInfo = self.ViewModel:GetWidgetLuaObject("Global_UMG_Common_ItemTooltip_Equipment")
  if self.BaseEquipTooltipInfo then
    self.BaseEquipTooltipInfo:ItemTooltip_Equipment_Init(self.ParentSubModule, "BaseEquipCost")
  end
  self.MotiveTooltipInfo = self.ViewModel:GetWidgetLuaObject("UMG_Common_ItemTooltip_Motive")
  if self.MotiveTooltipInfo then
    self.MotiveTooltipInfo:ItemTooltip_Motive_Init(self.ParentSubModule, "EquipCost")
  end
  self.ItemTooltipInfo = self.ViewModel:GetWidgetLuaObject("UMG_Common_ItemTooltip_Basic")
  if self.ItemTooltipInfo then
    self.ItemTooltipInfo:ItemTooltip_Basic_Init(self.ParentSubModule, "ItemTooltip")
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Filter_Prop, 3, false)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_CharacterShow_PropList:OnUnInitialize()
  self:_CleanupTooltipAnimationState()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:OnUnInitializeEntryList()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.EquipTooltipInfo then
    self.EquipTooltipInfo:ItemTooltip_Equipment_Core_UnInit()
    self.EquipTooltipInfo = nil
  end
  if self.BaseEquipTooltipInfo then
    self.BaseEquipTooltipInfo:ItemTooltip_Equipment_UnInit()
    self.BaseEquipTooltipInfo = nil
  end
  if self.MotiveTooltipInfo then
    self.MotiveTooltipInfo:ItemTooltip_Motive_UnInit()
    self.MotiveTooltipInfo = nil
  end
  if self.ItemTooltipInfo then
    self.ItemTooltipInfo:ItemTooltip_Basic_UnInit()
    self.ItemTooltipInfo = nil
  end
end

function c_UMG_CharacterShow_PropList:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType and self.bIsShow and self.WidgetBP.Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    if self.WidgetBinding.Filter_Menu_Group_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
      _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Menu_Group)
    else
      _SP.UIManager:SwitchFocus(self.WidgetBP)
    end
  end
end

function c_UMG_CharacterShow_PropList:OnShow()
  self.WidgetBinding.SortFilter_Text = 1
  self.WidgetBinding.CharShow_IntroTitle_Text_Introduction_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900004)
  self.WidgetBinding.Empty_TextBlock_NoItemTips_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010700012)
  self.ItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Prop.BP_OnEntryInitialized, self, self.OnItemListEntryInitialized)
  self.ItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Prop.BP_OnEntryReleased, self, self.OnItemListEntryReleased)
  self.ItemListInitFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Prop.BP_OnListInitFinished, self, self.OnItemListInitFinished)
  local CharacterEquipmentModule = self:GetOtherSubModule("CharacterEquipment")
  if CharacterEquipmentModule then
    self.CEDataSystem = CharacterEquipmentModule:GetSubModuleSystem("CEData")
  end
  if self.CEDataSystem then
    self.BindEquipCostListVisChanged = self.CEDataSystem:RegisterEquipCostListVisChangedDelegate(self, self.OnEquipCostListVisChanged)
  end
  self.MotiveModule = self:GetOtherSubModule("CharacterMotive")
  if self.MotiveModule then
    self.BindMotiveLvVisChanged = self.MotiveModule:RegisterMotiveLvVisChangedDelegate(self, self.OnMotiveLvVisChanged)
    self.BindMotiveRefineVisChanged = self.MotiveModule:RegisterMotiveRefineListVisChangedDelegate(self, self.OnMotiveRefineVisChanged)
  end
end

function c_UMG_CharacterShow_PropList:OnHidden()
  self:_CancelSortOutTick()
  self:_CleanupTooltipAnimationState()
  for Index, v in pairs(self.ButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self.WidgetBP.Filter_Prop.WBP_Common_Filter:WBPSetActive(false)
  local curInstID = self:GetCurrentCharacterInstID()
  if curInstID then
    self.PlayerDetailDataModule:SetCharacterMotiveFilterMap(curInstID, {})
  end
  if self.bindInitSort then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitSort)
    self.bindInitSort = nil
  end
  if self.ItemListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemListInitHandle)
    self.ItemListInitHandle = nil
  end
  if self.bindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
    self.bindMotiveLocked = nil
  end
  for _, v in pairs(self.bindLock) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.bindLock = {}
  for _, v in pairs(self.btnSortBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.btnSortBinds = {}
  for _, v in pairs(self.checkBoxSortBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.checkBoxSortBinds = {}
  if self.ItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemListReleaseHandle)
    self.ItemListReleaseHandle = nil
  end
  for _, v in ipairs(self.ItemWidgetDelegateList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ItemWidgetDelegateList = {}
  if self.ItemListInitFinishHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemListInitFinishHandle)
    self.ItemListInitFinishHandle = nil
  end
  if self.bindEquipRefine then
    self.PlayerDetailDataModule:UnRegisterEquipmentRefineDelegate(self.bindEquipRefine)
    self.bindEquipRefine = nil
  end
  if self.bindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.bindEquipLocked)
    self.bindEquipLocked = nil
  end
  if self.BindMotiveLvVisChanged then
    self.MotiveModule:UnRegisterMotiveLvVisChangedDelegate(self.BindMotiveLvVisChanged)
    self.BindMotiveLvVisChanged = nil
  end
  if self.BindMotiveRefineVisChanged then
    self.MotiveModule:UnRegisterMotiveRefineListVisChangedDelegate(self.BindMotiveRefineVisChanged)
    self.BindMotiveRefineVisChanged = nil
  end
  if self.BindEquipCostListVisChanged then
    self.CEDataSystem:UnRegisterEquipCostListVisChangedDelegate(self.BindEquipCostListVisChanged)
    self.BindEquipCostListVisChanged = nil
  end
  self.curSelectItem = nil
  self.ButtonBinds = {}
  self.ItemDataList = {}
  self.DataType = nil
  self.ParentLuaObj = nil
  self.OnItemClickFuncName = nil
  self.OnItemReduceClickFuncName = nil
  self.OnClickEquipFilter = nil
end

function c_UMG_CharacterShow_PropList:_GetTooltipInfo(tooltip_type)
  if tooltip_type == TooltipType.Item then
    return self.WidgetBP.ItemTooltip, "Tooltip_Item_Visibility", self.ItemTooltipInfo, 1
  elseif tooltip_type == TooltipType.Motive then
    return self.WidgetBP.MotiveCost, "Tooltip_Motive_Enhance_Visibility", self.MotiveTooltipInfo, 2
  elseif tooltip_type == TooltipType.Equip then
    return self.WidgetBP.EquipCost, "Tooltip_Equip_Refine_Visibility", self.EquipTooltipInfo, 0
  elseif tooltip_type == TooltipType.BaseEquip then
    return self.WidgetBP.BaseEquipCost, "Tooltip_Equip_Refine_Base_Visibility", self.BaseEquipTooltipInfo, 3
  end
  return nil, nil, nil, nil
end

function c_UMG_CharacterShow_PropList:_GetVisibleTooltipType()
  if self.WidgetBinding.Tooltip_Item_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    return TooltipType.Item
  elseif self.WidgetBinding.Tooltip_Motive_Enhance_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    return TooltipType.Motive
  elseif self.WidgetBinding.Tooltip_Equip_Refine_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    return TooltipType.Equip
  elseif self.WidgetBinding.Tooltip_Equip_Refine_Base_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    return TooltipType.BaseEquip
  end
  return nil
end

function c_UMG_CharacterShow_PropList:_CancelTooltipOutTick()
  if self._tooltip_out_tick_bind ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._tooltip_out_tick_bind)
    self._tooltip_out_tick_bind = nil
  end
  if self._tooltip_out_timer then
    self._tooltip_out_timer:Reset()
  end
  self._tooltip_out_token = nil
  self._tooltip_out_type = nil
end

function c_UMG_CharacterShow_PropList:_CollapseTooltipImmediate(tooltip_type)
  local tooltip_widget, visibility_key = self:_GetTooltipInfo(tooltip_type)
  if tooltip_widget then
    if tooltip_widget.Common_In then
      tooltip_widget:StopAnimation(tooltip_widget.Common_In)
    end
    if tooltip_widget.Common_Out then
      tooltip_widget:StopAnimation(tooltip_widget.Common_Out)
    end
  end
  if visibility_key then
    self.WidgetBinding[visibility_key] = UE.ESlateVisibility.Collapsed
  end
  if self._current_tooltip_type == tooltip_type then
    self._current_tooltip_type = nil
  end
end

function c_UMG_CharacterShow_PropList:_ShowMaterialTooltip(tooltip_type, item_info)
  local tooltip_widget, visibility_key, tooltip_info, active_index = self:_GetTooltipInfo(tooltip_type)
  if not (visibility_key and tooltip_info) or not active_index then
    return
  end
  self._tooltip_animation_token = (self._tooltip_animation_token or 0) + 1
  self:_CancelTooltipOutTick()
  for _, other_type in pairs(TooltipType) do
    if other_type ~= tooltip_type then
      self:_CollapseTooltipImmediate(other_type)
    end
  end
  self._current_tooltip_type = tooltip_type
  self.WidgetBinding[visibility_key] = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.WidgetSwitcher_Tooltip_ActiveWidgetIndex = active_index
  tooltip_info:ShowItemToolTip(item_info)
  if tooltip_widget then
    if tooltip_widget.Common_Out then
      tooltip_widget:StopAnimation(tooltip_widget.Common_Out)
    end
    if tooltip_widget.Common_In then
      tooltip_widget:StopAnimation(tooltip_widget.Common_In)
      tooltip_widget:PlayAnimation(tooltip_widget.Common_In)
    end
  end
end

function c_UMG_CharacterShow_PropList:_HideMaterialTooltip(tooltip_type)
  tooltip_type = tooltip_type or self._current_tooltip_type or self:_GetVisibleTooltipType()
  if not tooltip_type then
    return false
  end
  local tooltip_widget = self:_GetTooltipInfo(tooltip_type)
  self._tooltip_animation_token = (self._tooltip_animation_token or 0) + 1
  local token = self._tooltip_animation_token
  self:_CancelTooltipOutTick()
  self._current_tooltip_type = tooltip_type
  if tooltip_widget then
    if tooltip_widget.Common_In then
      tooltip_widget:StopAnimation(tooltip_widget.Common_In)
    end
    if tooltip_widget.Common_Out then
      self._tooltip_out_token = token
      self._tooltip_out_type = tooltip_type
      tooltip_widget:StopAnimation(tooltip_widget.Common_Out)
      tooltip_widget:PlayAnimation(tooltip_widget.Common_Out)
      self._tooltip_out_timer:Start(false, tooltip_widget.Common_Out:GetEndTime())
      self._tooltip_out_tick_bind = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnTooltipOutTick)
      return true
    end
  end
  self:_CollapseTooltipImmediate(tooltip_type)
  return true
end

function c_UMG_CharacterShow_PropList:_HideTooltipImmediate(tooltip_type)
  tooltip_type = tooltip_type or self._current_tooltip_type or self:_GetVisibleTooltipType()
  if not tooltip_type then
    return false
  end
  self._tooltip_animation_token = (self._tooltip_animation_token or 0) + 1
  self:_CancelTooltipOutTick()
  self:_CollapseTooltipImmediate(tooltip_type)
  return true
end

function c_UMG_CharacterShow_PropList:_OnTooltipOutEnd()
  local tooltip_type = self._tooltip_out_type
  local token = self._tooltip_out_token
  self:_CancelTooltipOutTick()
  if tooltip_type and token == self._tooltip_animation_token then
    self:_CollapseTooltipImmediate(tooltip_type)
  end
end

function c_UMG_CharacterShow_PropList:_OnTooltipOutTick(delta_time)
  self._tooltip_out_timer:TickEvent(delta_time)
end

function c_UMG_CharacterShow_PropList:_CleanupTooltipAnimationState()
  self._tooltip_animation_token = (self._tooltip_animation_token or 0) + 1
  self:_CancelTooltipOutTick()
  for _, tooltip_type in pairs(TooltipType) do
    self:_CollapseTooltipImmediate(tooltip_type)
  end
  self._current_tooltip_type = nil
end

function c_UMG_CharacterShow_PropList:OnEquipCostListVisChanged(isShow)
  if isShow then
    if not self.ItemTooltipInfo then
      self.ItemTooltipInfo = _SP.MakeClass("Module/CommonSubModule/SubModule_Popup/ItemTool/ItItemToolTip").New(self.ParentSubModule, self.WidgetBP.ItemTooltip, "ItemToolTip")
    end
    self.DataType = 1
    self.WidgetBP.Filter_Prop:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBinding.Filter_Prop_WBP_Common_Filter_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Filter_Prop_WBP_Common_Sort_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Filter_Prop_WBP_Common_Reverse_Cell_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
    local CharacterEquipmentModule = self:GetOtherSubModule("CharacterEquipment")
    if CharacterEquipmentModule and not self.CEDataSystem then
      self.CEDataSystem = CharacterEquipmentModule:GetSubModuleSystem("CEData")
    end
    local EquipSortList = self.CEDataSystem:OnGetEquipSortRule(true)
    if not EquipSortList or 0 == _SP.SPUtil.CountTableNum(EquipSortList) then
      _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine:OnShowEquipRefineInfo EquipSortList is nil")
      return
    end
    self.WidgetBinding.SortFilter_Text = _SP.MultiLanguageManager:GetLanguageTransData(EquipSortList[1].SortName)
    if self.bindEquipRefine then
      self.PlayerDetailDataModule:UnRegisterEquipmentRefineDelegate(self.bindEquipRefine)
      self.bindEquipRefine = nil
    end
    if self.bindEquipLocked then
      self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.bindEquipLocked)
      self.bindEquipLocked = nil
    end
    self.bindEquipRefine = self.PlayerDetailDataModule:RegisterEquipmentRefineDelegate(self, self.OnEquipRefineOver)
    self.bindEquipLocked = self.PlayerDetailDataModule:RegisterEquipmentLockDelegate(self, self.OnShowLocked)
    self:OnResetEquipCostList()
  end
end

function c_UMG_CharacterShow_PropList:OnEquipRefineOver()
  self:OnResetEquipCostList()
end

function c_UMG_CharacterShow_PropList:OnResetEquipCostList()
  local EquipCostList = self.CEDataSystem:OnGetEquipEnhanceMatItemList()
  self.CostItemList = {}
  self.CostItemList = self.CEDataSystem:GetMaterialCostList()
  self.ItemDataList = {}
  for i, v in ipairs(EquipCostList) do
    self.ItemDataList[#self.ItemDataList + 1] = v
  end
  local ItemLength = #self.ItemDataList
  if 0 == ItemLength then
    self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UniFallView_Prop_Visibility = UE.ESlateVisibility.Collapsed
    return
  else
    self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UniFallView_Prop_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self.WidgetBP.UniFallView_Prop:BP_SetListItems(ItemLength)
end

function c_UMG_CharacterShow_PropList:OnShowEquipState(Widget, ItemListInfo, TableIndex)
  Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Slot_CornerGroup:SetActiveByTag("CharacterCoreEquipment")
  local EquipItemWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  local EquipSubAttr = ItemListInfo.SubAttributes
  local RefineLv = 0
  if EquipSubAttr and _SP.SPUtil.CountTableNum(EquipSubAttr) > 0 then
    for i, v in ipairs(EquipSubAttr) do
      RefineLv = RefineLv + ItemListInfo:GetRefineLevel(i)
    end
    for i = 1, 5 do
      if i <= RefineLv then
        EquipItemWidget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        EquipItemWidget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  local OwnerUID = ItemListInfo.OwnerUID
  if OwnerUID and 0 ~= OwnerUID then
    EquipItemWidget.OwenerHead:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local OwnerIconName = self.PlayerDetailDataModule:GetCharacterHeadIcon(OwnerUID)
    local headIconPath = OwnerIconName
    self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadHeadIcon, TableIndex)
  else
    EquipItemWidget.OwenerHead:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local Locked = ItemListInfo.LockState
  EquipItemWidget.ItemState:SetVisibility(Locked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  EquipItemWidget.ItemState:WBPSetActive(Locked)
  if self.bindLock[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindLock[TableIndex])
    self.bindLock[TableIndex] = nil
  end
  self.bindLock[TableIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EquipItemWidget.ItemState.ButtonClickedEvent, self, self.OnClickLock, TableIndex)
end

function c_UMG_CharacterShow_PropList:OnAddReduceEquipCost(ItemListInfo, AddRemove, TableIndex, Widget)
  if AddRemove then
    local canAdd = self.CEDataSystem:OnCanAddEquipEnhanceMat(ItemListInfo)
    if canAdd then
      if ItemListInfo.UID then
        local hasItem = false
        for _, v in ipairs(self.CostItemList) do
          if v and v.UID and v.UID == ItemListInfo.UID then
            hasItem = true
          end
        end
        if not hasItem then
          table.insert(self.CostItemList, ItemListInfo)
          if Widget then
            Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            Widget.Frame_Marked:WBPSetActive(true)
          end
        end
      else
        local hasItem = false
        local index
        for i, v in ipairs(self.CostItemList) do
          if v.ItemID == ItemListInfo.ItemID then
            hasItem = true
            index = i
            v.count = v.count + 1
            break
          end
        end
        if not hasItem then
          ItemListInfo.count = 1
          table.insert(self.CostItemList, ItemListInfo)
          if Widget then
            Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            Widget.Frame_Marked:WBPSetActive(true)
          end
        end
        if Widget then
          local ItemNum = ItemListInfo.ItemCount
          local ItemInputNum = 1
          if index then
            ItemInputNum = self.CostItemList[index].count
          else
            ItemInputNum = self.CostItemList[#self.CostItemList].count
          end
          Widget.ItemContent.Txt_Num:SetText(ItemInputNum .. "/" .. ItemNum)
        end
      end
      self.CEDataSystem:SetChooseItemList(self.CostItemList)
    else
      self.ParentSubModule:ShowToastWidgetByID(1011910040)
    end
  else
    if ItemListInfo.UID then
      local index
      for i, v in ipairs(self.CostItemList) do
        if v.UID == ItemListInfo.UID then
          index = i
          break
        end
      end
      if index then
        table.remove(self.CostItemList, index)
        if Widget then
          Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
          Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
          Widget.Frame_Marked:WBPSetActive(false)
          Widget:WBPSetSelect(false)
          self:_HideTooltipImmediate(ItemListInfo.IsMainEquipment and TooltipType.Equip or TooltipType.BaseEquip)
        end
      end
    else
      local hasItem = false
      local index
      for i, v in ipairs(self.CostItemList) do
        if v.ItemID == ItemListInfo.ItemID then
          v.count = v.count - 1
          if v.count <= 0 then
            hasItem = true
            index = i
            break
          end
        end
      end
      if hasItem then
        if index then
          table.remove(self.CostItemList, index)
          if Widget then
            Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
            Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
            Widget.ItemContent.Txt_Num:SetText(0 .. "/" .. ItemListInfo.ItemCount)
            Widget:WBPSetSelect(false)
            Widget.Frame_Marked:WBPSetActive(false)
            self:_HideTooltipImmediate(TooltipType.Item)
          end
        end
      elseif Widget and index then
        Widget.ItemContent.Txt_Num:SetText(self.CostItemList[index].count .. "/" .. self.CostItemList[index].ItemCount)
      end
    end
    self.CEDataSystem:SetChooseItemList(self.CostItemList)
  end
end

function c_UMG_CharacterShow_PropList:OnMotiveLvVisChanged(isShow)
  if isShow then
    self:PlayAnimation("Common_In")
    self.DataType = 2
    self.SortOrder = 1
    self.isShowSort = false
    self.SortIndex = 1
    self.SortData = {}
    self.SortIDList = {}
    self.WidgetBP.Filter_Prop:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBinding.Filter_Prop_WBP_Common_Filter_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Filter_Prop_WBP_Common_Sort_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Filter_Prop_WBP_Common_Reverse_Cell_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:_SetSortPanelState(false, true)
    self:OnShowSortList()
    self:OnResetMotiveCostList()
    self:OnMotiveInfo()
    _SP.UIManager:SwitchFocus(self.WidgetBP)
  else
    local instID = self:GetCurrentCharacterInstID()
    if instID then
      self.PlayerDetailDataModule:SetCharacterMotiveFilterMap(instID, {})
    end
    self.WidgetBP.Filter_Prop.WBP_Common_Filter:WBPSetActive(false)
  end
end

function c_UMG_CharacterShow_PropList:OnShowSortList()
  local SortData, SortIDList = self.MotiveModule:OnGetSortData()
  if not SortData or not SortIDList then
    _SP.Logger.LogError("c_UMG_CharacterShow_PropList:OnShowSortList() SortData or SortIDList is nil")
    return
  end
  self.SortData = SortData
  self.SortIDList = SortIDList
  self.SortIndex = self.SortIDList[1]
  if self.SortData[self.SortIndex].SortName then
    self:SetWidgetLuaBindingLocalizedText("SortFilter_Text", self.SortData[self.SortIndex].SortName)
  end
  local SortList = self.WidgetBP.Filter_Menu_Group.List_Option
  if not SortList then
    return
  end
  SortList:ClearItems()
  if self.bindInitSort then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitSort)
    self.bindInitSort = nil
  end
  self.bindInitSort = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(SortList.BP_OnEntryInitialized, self, self.OnEntrySortInitialized)
  SortList:BP_SetListItems(#self.SortIDList)
end

function c_UMG_CharacterShow_PropList:OnEntrySortInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Team_SelectPanel : OnEntrySortInitialized init " .. Index)
  local ID = self.SortIDList[Index]
  if not ID then
    return
  end
  if Widget then
    Widget.Txt_Option:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.SortData[ID].SortName))
    Widget:WBPSetState(0)
    Widget.CheckBox_Single:WBPSetActive(ID == self.SortIndex)
    if self.btnSortBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.btnSortBinds[Index])
    end
    self.btnSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedSortTypeButton, ID, Widget)
    if self.checkBoxSortBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.checkBoxSortBinds[Index])
    end
    self.checkBoxSortBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.CheckBox_Single.ButtonClickedEvent, self, self.OnClickedSortTypeButton, ID, Widget)
  end
end

function c_UMG_CharacterShow_PropList:OnClickedSortTypeButton(DelegateID, ID, Widget)
  self.WidgetBinding.Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
  self.isShowSort = false
  local lastSortIndex = 0
  for k, v in ipairs(self.SortIDList) do
    if v == self.SortIndex then
      lastSortIndex = k
      break
    end
  end
  local LastWidget = self.WidgetBP.Filter_Menu_Group.List_Option:GetEntryWidgetFromItem(lastSortIndex - 1)
  if LastWidget then
    LastWidget.CheckBox_Single:WBPSetActive(false)
  end
  self.SortIndex = ID
  self.WidgetBinding.SortFilter_Text = _SP.MultiLanguageManager:GetLanguageTransData(self.SortData[ID].SortName)
  if Widget then
    Widget.CheckBox_Single:WBPSetActive(true)
  end
  self:CommonSortFunc()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_CharacterShow_PropList:OnMotiveInfo()
  if self.bindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
    self.bindMotiveLocked = nil
  end
  self.bindMotiveLocked = self.PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnShowLocked)
end

function c_UMG_CharacterShow_PropList:OnResetMotiveCostList()
  local itemList = self.PlayerDetailDataModule:GetMotiveExpItemList() or {}
  local costItemList = {}
  for _, v in pairs(itemList) do
    local item_id = math.floor(v.item_id)
    local materiaItemData = self.ItemTableReaderModule:GetItemInfoById(item_id)
    if materiaItemData then
      local ItemNum = self.PlayerDetailDataModule:GetItemCount(item_id)
      materiaItemData.ItemCount = ItemNum or 0
      materiaItemData.count = 0
      costItemList[#costItemList + 1] = materiaItemData
    end
  end
  local MotiveList = self.MotiveModule:GetAllMotiveLvCostList()
  self.CostItemList = {}
  self.CostItemList = self.MotiveModule:GetMotiveLvCostList()
  self.ItemDataList = {}
  for _, ItemData in ipairs(costItemList) do
    self.ItemDataList[#self.ItemDataList + 1] = ItemData
  end
  for _, v in ipairs(MotiveList) do
    self.ItemDataList[#self.ItemDataList + 1] = v
  end
  self.PlayerDetailDataModule:SetCharacterMotiveSortInfo(self.SortIndex - 1, self.SortOrder)
  local curInstID = self:GetCurrentCharacterInstID()
  if not curInstID then
    _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList:SortMotiveList curInstID is nil")
    return
  end
  local motiveSort = self.PlayerDetailDataModule:MakeCharacterMotiveDataSorter(curInstID)
  local motiveList = {}
  for _, itemData in ipairs(self.ItemDataList) do
    if itemData.UniqueID then
      motiveList[#motiveList + 1] = itemData
    end
  end
  table.sort(motiveList, motiveSort)
  local itemList = self.PlayerDetailDataModule:GetMotiveExpItemList() or {}
  local costItemList = {}
  for _, v in pairs(itemList) do
    local item_id = math.floor(v.item_id)
    local materiaItemData = self.ItemTableReaderModule:GetItemInfoById(item_id)
    if materiaItemData then
      local ItemNum = self.PlayerDetailDataModule:GetItemCount(item_id)
      materiaItemData.ItemCount = ItemNum or 0
      materiaItemData.count = 0
      costItemList[#costItemList + 1] = materiaItemData
    end
  end
  self.ItemDataList = {}
  for _, ItemData in ipairs(costItemList) do
    self.ItemDataList[#self.ItemDataList + 1] = ItemData
  end
  for _, motiveData in ipairs(motiveList) do
    self.ItemDataList[#self.ItemDataList + 1] = motiveData
  end
  local ItemLength = #self.ItemDataList
  if 0 == ItemLength then
    self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UniFallView_Prop_Visibility = UE.ESlateVisibility.Collapsed
    return
  else
    self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UniFallView_Prop_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self.WidgetBP.UniFallView_Prop:BP_SetListItems(ItemLength)
end

function c_UMG_CharacterShow_PropList:OnMotiveRefineVisChanged(isShow)
  if isShow then
    self:PlayAnimation("Common_In")
    self.DataType = 3
    self.WidgetBP.Filter_Prop:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBinding.Filter_Prop_WBP_Common_Filter_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Filter_Prop_WBP_Common_Sort_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Filter_Prop_WBP_Common_Reverse_Cell_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
    self:OnMotiveInfo()
    self:OnShowMotiveRefinList()
    _SP.UIManager:SwitchFocus(self.WidgetBP)
  end
end

function c_UMG_CharacterShow_PropList:OnShowMotiveRefinList()
  self.CostItemList = self.MotiveModule:GetMotiveRefineCostList() or {}
  self.ItemDataList = self.MotiveModule:OnGetAllMotiveRefineCostList() or {}
  local ItemLength = #self.ItemDataList
  if 0 == ItemLength then
    self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UniFallView_Prop_Visibility = UE.ESlateVisibility.Collapsed
    return
  else
    self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UniFallView_Prop_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self.WidgetBP.UniFallView_Prop:BP_SetListItems(ItemLength)
end

function c_UMG_CharacterShow_PropList:OnShowLocked(UID, LockState)
  local Index
  local isMotiveItem = false
  for k, v in ipairs(self.ItemDataList) do
    if v.UID then
      if v.UID == UID then
        v.LockState = LockState
        Index = k
        break
      end
    elseif v.UniqueID and v.UniqueID == UID then
      Index = k
      isMotiveItem = true
      break
    end
  end
  if not Index then
    return
  end
  local Widget = self.WidgetBP.UniFallView_Prop:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  local IsLocked = false
  if type(LockState) == "number" then
    IsLocked = 1 == LockState
  else
    IsLocked = LockState
  end
  local WidgetGroup = Widget.Slot_CornerGroup:GetActiveChildWidget()
  WidgetGroup.ItemState:WBPSetActive(IsLocked)
  if IsLocked then
    for k, v in ipairs(self.CostItemList) do
      if v.UniqueID == UID and IsLocked then
        table.remove(self.CostItemList, k)
        break
      elseif v.UID == UID and IsLocked then
        table.remove(self.CostItemList, k)
        break
      end
    end
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Frame_Marked:WBPSetActive(false)
    WidgetGroup.ItemState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    WidgetGroup.ItemState:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if isMotiveItem then
    local Tips = IsLocked and 1010900124 or 1010900123
    self.ParentSubModule:ShowToastWidgetByID(Tips)
  end
end

function c_UMG_CharacterShow_PropList:SetItemSpecialUIInfo(TableIndex)
  if not (TableIndex and self.ItemDataList) or TableIndex > #self.ItemDataList then
    _SP.Logger.LogWarn(string.format("[c_UMG_CharacterShow_PropList:SetItemSpecialUIInfo] \233\129\147\229\133\183\231\180\162\229\188\149\230\151\160\230\149\136\239\188\140TableIndex\239\188\154%s", TableIndex or "nil"))
    return
  end
  local Widget = self.WidgetBP.UniFallView_Prop:GetEntryWidgetFromItem(TableIndex - 1)
  if not Widget then
    _SP.Logger.LogWarn(string.format("[SetItemSpecialUIInfo] \229\136\151\232\161\168\233\161\185Widget\230\151\160\230\149\136\239\188\154%s", TableIndex))
    return
  end
  local ItemListInfo = self.ItemDataList[TableIndex]
  local CostItem = {}
  if self.CostItemList and 0 ~= #self.CostItemList then
    for _, v in ipairs(self.CostItemList) do
      if not v.UID and not v.UniqueID then
        if v.ItemID == ItemListInfo.ItemID then
          CostItem = v
          break
        end
      elseif v.UniqueID and v.UniqueID == ItemListInfo.UniqueID then
        CostItem = v
        break
      elseif v.UID and v.UID == ItemListInfo.UID then
        CostItem = v
        break
      end
    end
  end
  local ItemCount = ItemListInfo.ItemCount or 0
  local ItemID = 0
  local ItemText = ""
  if ItemListInfo.UID then
    ItemID = ItemListInfo.ItemTID
    ItemText = "1"
  elseif ItemListInfo.UniqueID then
    ItemID = ItemListInfo.ItemID
    local Level = ItemListInfo.Level or 0
    ItemText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. Level
  else
    local count = CostItem.count or 0
    ItemID = ItemListInfo.ItemID
    ItemText = count .. "/" .. ItemCount
  end
  if self.ItemWidgetDelegateList[TableIndex] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ItemWidgetDelegateList[TableIndex])
  end
  self.ItemWidgetDelegateList[TableIndex] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, ItemText, nil, true)
  if ItemListInfo.UID and 0 ~= ItemListInfo.UID then
    self:OnShowEquipState(Widget, ItemListInfo, TableIndex)
  elseif ItemListInfo.UniqueID and 0 ~= ItemListInfo.UniqueID then
    self:OnShowMotiveState(Widget, ItemListInfo, TableIndex)
  end
  Widget.Slot_Reduce:SetActiveByTag("Reduce")
  if CostItem.UniqueID or CostItem.UID or CostItem.count and CostItem.count > 0 then
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Frame_Marked:WBPSetActive(true)
  else
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Frame_Marked:WBPSetActive(false)
  end
  if self.ButtonBinds[TableIndex] == nil then
    self.ButtonBinds[TableIndex] = {}
  else
    if self.ButtonBinds[TableIndex].OnClicked then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtonBinds[TableIndex].OnClicked)
    end
    if self.ButtonBinds[TableIndex].OnClickedReduce then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtonBinds[TableIndex].OnClickedReduce)
    end
    if self.ButtonBinds[TableIndex].ShowTipsBtn then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtonBinds[TableIndex].ShowTipsBtn)
    end
    if self.ButtonBinds[TableIndex].ReduceBtnClickArea then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ButtonBinds[TableIndex].ReduceBtnClickArea)
    end
  end
  self.ButtonBinds[TableIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnItemClick, TableIndex, Widget)
  self.ButtonBinds[TableIndex].ShowTipsBtn = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ShowTipsBtn.OnClicked, self, self.ShowItemToolTip, TableIndex)
  local ReduceItemWidget = Widget.Slot_Reduce:GetActiveChildWidget()
  if ReduceItemWidget then
    _SP.UIManager:SetNavigationContextId(Widget, 4, false)
    self.ButtonBinds[TableIndex].OnClickedReduce = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ReduceItemWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnItemReduce, TableIndex, Widget)
    self.ButtonBinds[TableIndex].ReduceBtnClickArea = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slot_Reduce_Btn_ClickArea.OnClicked, self, self.OnItemReduce, TableIndex, Widget)
  else
    _SP.UIManager:SetNavigationContextId(Widget, 5, false)
  end
end

function c_UMG_CharacterShow_PropList:OnShowMotiveState(Widget, ItemListInfo, TableIndex)
  Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Slot_CornerGroup:SetActiveByTag("CharacterMotive")
  local MotiveItemWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  local OwnerUID = ItemListInfo.OwnerInstID
  if OwnerUID and 0 ~= OwnerUID then
    MotiveItemWidget.OwenerHead:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local OwnerIconName = self.PlayerDetailDataModule:GetCharacterHeadIcon(OwnerUID)
    local headIconPath = OwnerIconName
    self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadHeadIcon, TableIndex)
  else
    MotiveItemWidget.OwenerHead:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local motiveIdentityData = self.MotiveModule:OnGetIdentityData(ItemListInfo.Identity)
  if motiveIdentityData then
    local IdentityIconPath = motiveIdentityData.IconPath
    self.IconLoader:LoadIcon(IdentityIconPath, self, self.OnLoadIcon, MotiveItemWidget.Img_CharacterTypeIcon)
  end
  local refine = ItemListInfo.Refine or 0
  MotiveItemWidget.Txt_Num:SetText(refine)
  local Locked = ItemListInfo.LockState
  MotiveItemWidget.ItemState:SetVisibility(1 == Locked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  MotiveItemWidget.ItemState:WBPSetActive(1 == Locked)
  if self.bindLock[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindLock[TableIndex])
    self.bindLock[TableIndex] = nil
  end
  self.bindLock[TableIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(MotiveItemWidget.ItemState.ButtonClickedEvent, self, self.OnClickLock, TableIndex)
  local isShowExtraBreak = ItemListInfo:IsBreakSkinClaimed() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  MotiveItemWidget.Img_CornerTag:SetVisibility(isShowExtraBreak)
  if ItemListInfo:IsBreakSkinClaimed() then
    local iconPath = ItemListInfo:GetMotiveIconPath()
    if iconPath then
      self.IconLoader:LoadIcon(iconPath, self, self.OnLoadIcon, Widget.ItemContent.Img_Item)
    end
  end
end

function c_UMG_CharacterShow_PropList:OnClickLock(DeleID, TableIndex)
  local ItemListInfo = self.ItemDataList[TableIndex]
  if ItemListInfo.UID then
    local Locked = ItemListInfo.LockState
    self.PlayerDetailDataModule:Request_EquipmentLock(ItemListInfo.UID, not Locked)
  elseif ItemListInfo.UniqueID then
    local nextLockState = 1 == ItemListInfo.LockState and 0 or 1
    self.PlayerDetailDataModule:Request_MotiveLock(ItemListInfo.UniqueID, nextLockState)
  end
end

function c_UMG_CharacterShow_PropList:OnLoadHeadIcon(Image, TableIndex)
  local Widget = self.WidgetBP.UniFallView_Prop:GetEntryWidgetFromItem(TableIndex - 1)
  if Widget and Image then
    Widget.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local ItemWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
    ItemWidget.Img_OwnerHead:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterShow_PropList:OnItemReduce(DeleID, TableIndex, Widget)
  self:OnItemSelect(TableIndex, false, Widget)
end

function c_UMG_CharacterShow_PropList:OnItemClick(DeleID, TableIndex, Widget)
  self:ShowItemToolTip(DeleID, TableIndex)
  self:HandleItemClick(TableIndex, Widget)
end

function c_UMG_CharacterShow_PropList:ShowItemToolTip(DeleID, TableIndex)
  if self.curSelectItem == TableIndex then
    return
  end
  local ItemListInfo = self.ItemDataList[TableIndex]
  if not ItemListInfo then
    _SP.Logger.LogWarn(string.format("[c_UMG_CharacterShow_PropList:ShowItemToolTip] \233\129\147\229\133\183\231\180\162\229\188\149\230\151\160\230\149\136\239\188\140TableIndex\239\188\154%s", tostring(TableIndex)))
    return
  end
  if ItemListInfo.UID then
    if ItemListInfo.IsMainEquipment then
      self:_ShowMaterialTooltip(TooltipType.Equip, ItemListInfo)
    else
      self:_ShowMaterialTooltip(TooltipType.BaseEquip, ItemListInfo)
    end
  elseif ItemListInfo.UniqueID then
    self:_ShowMaterialTooltip(TooltipType.Motive, ItemListInfo)
  else
    self:_ShowMaterialTooltip(TooltipType.Item, ItemListInfo)
  end
end

function c_UMG_CharacterShow_PropList:HandleItemClick(TableIndex, Widget)
  local ItemListInfo = self.ItemDataList[TableIndex]
  if not ItemListInfo then
    return
  end
  if ItemListInfo.UID then
    if ItemListInfo.LockState then
      self.ParentSubModule:ShowToastWidgetByID(1011900012)
      return
    end
  elseif ItemListInfo.UniqueID then
    if 1 == ItemListInfo.LockState then
      self.ParentSubModule:ShowToastWidgetByID(1010900059)
      return
    end
  else
    local ItemNum = ItemListInfo.ItemCount
    local ItemInputNum = 0
    for _, v in pairs(self.CostItemList) do
      if v and v.ItemID == ItemListInfo.ItemID then
        ItemInputNum = v.count or 0
        break
      end
    end
    if ItemNum < ItemInputNum + 1 then
      self.ParentSubModule:ShowToastWidgetByID(1011900011)
      return
    end
  end
  self:OnCancelItemSelect(TableIndex)
  self.curSelectItem = TableIndex
  self:OnItemSelect(TableIndex, true, Widget)
end

function c_UMG_CharacterShow_PropList:OnCancelItemSelect(TableIndex)
  if TableIndex == self.curSelectItem then
    local ItemData = self.ItemDataList[TableIndex]
    if ItemData then
      local hasItem = false
      for _, v in pairs(self.CostItemList) do
        if v then
          if v.UniqueID and v.UniqueID == ItemData.UniqueID then
            hasItem = true
            break
          elseif v.UID and v.UID == ItemData.UID then
            hasItem = true
            break
          elseif v.ItemID and v.ItemID == ItemData.ItemID then
            hasItem = true
            break
          end
        end
      end
      if hasItem then
        return
      end
    end
  end
  if self.curSelectItem then
    local Widget = self.WidgetBP.UniFallView_Prop:GetEntryWidgetFromItem(self.curSelectItem - 1)
    if Widget then
      Widget:WBPSetSelect(false)
    end
  end
  if TableIndex then
    local Widget = self.WidgetBP.UniFallView_Prop:GetEntryWidgetFromItem(TableIndex - 1)
    if Widget then
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        Widget:WBPSetSelect(false)
      else
        Widget:WBPSetSelect(true)
      end
    end
  end
  self.curSelectItem = nil
end

function c_UMG_CharacterShow_PropList:OnItemSelect(TableIndex, AddRemove, Widget)
  local ItemListInfo = self.ItemDataList[TableIndex]
  if not ItemListInfo then
    _SP.Logger.LogWarn(string.format("[c_UMG_CharacterShow_PropList:ItemListInfo] \233\129\147\229\133\183\231\180\162\229\188\149\230\151\160\230\149\136\239\188\140TableIndex\239\188\154%s", TableIndex or "nil"))
    return
  end
  if 1 == self.DataType then
    self:OnAddReduceEquipCost(ItemListInfo, AddRemove, TableIndex, Widget)
  elseif 2 == self.DataType then
    self:OnAddReduceMotiveCost(ItemListInfo, AddRemove, TableIndex, Widget)
  elseif 3 == self.DataType then
    self:OnAddReduceMotiveRefineCost(ItemListInfo, AddRemove, TableIndex, Widget)
  end
end

function c_UMG_CharacterShow_PropList:OnAddReduceMotiveCost(ItemListInfo, AddRemove, TableIndex, Widget)
  if AddRemove then
    local canAdd = self.MotiveModule:OnCanAddMotiveLvCostItem()
    if canAdd then
      if ItemListInfo.UniqueID then
        local constCostCountMax = self.PlayerDetailDataModule:GetConstCostCountMax()
        if constCostCountMax <= #self.CostItemList then
          self.ParentSubModule:ShowToastWidgetByID(1011900038)
          return
        end
        local hasItem = false
        for _, v in ipairs(self.CostItemList) do
          if v and v.UniqueID and v.UniqueID == ItemListInfo.UniqueID then
            hasItem = true
          end
        end
        if not hasItem then
          table.insert(self.CostItemList, ItemListInfo)
          if Widget then
            Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            Widget.Frame_Marked:WBPSetActive(true)
          end
        end
      else
        local hasItem = false
        local index
        for i, v in ipairs(self.CostItemList) do
          if v.ItemID == ItemListInfo.ItemID then
            hasItem = true
            index = i
            v.count = v.count + 1
            break
          end
        end
        if not hasItem then
          local constCostCountMax = self.PlayerDetailDataModule:GetConstCostCountMax()
          if constCostCountMax <= #self.CostItemList then
            self.ParentSubModule:ShowToastWidgetByID(1011900038)
            return
          end
          ItemListInfo.count = 1
          table.insert(self.CostItemList, ItemListInfo)
          if Widget then
            Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
            Widget.Frame_Marked:WBPSetActive(true)
          end
        end
        if Widget then
          local ItemNum = ItemListInfo.ItemCount
          local ItemInputNum = 1
          if index then
            ItemInputNum = self.CostItemList[index].count
          else
            ItemInputNum = self.CostItemList[#self.CostItemList].count
          end
          Widget.ItemContent.Txt_Num:SetText(ItemInputNum .. "/" .. ItemNum)
        end
      end
      self.MotiveModule:SetChooseMotiveLVItemList(self.CostItemList)
    else
      self.ParentSubModule:ShowToastWidgetByID(1010900077)
    end
  else
    if ItemListInfo.UniqueID then
      local index
      for i, v in ipairs(self.CostItemList) do
        if v.UniqueID == ItemListInfo.UniqueID then
          index = i
          break
        end
      end
      if index then
        table.remove(self.CostItemList, index)
        if Widget then
          Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
          Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
          Widget:WBPSetSelect(false)
          Widget.Frame_Marked:WBPSetActive(false)
        end
        self:_HideTooltipImmediate(TooltipType.Motive)
      end
    else
      local hasItem = false
      local index
      for i, v in ipairs(self.CostItemList) do
        if v.ItemID == ItemListInfo.ItemID then
          v.count = v.count - 1
          index = i
          if v.count <= 0 then
            hasItem = true
            break
          end
        end
      end
      if hasItem then
        if index then
          table.remove(self.CostItemList, index)
        end
        if Widget then
          Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
          Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
          Widget.ItemContent.Txt_Num:SetText(0 .. "/" .. ItemListInfo.ItemCount)
          Widget:WBPSetSelect(false)
          Widget.Frame_Marked:WBPSetActive(false)
          self:_HideTooltipImmediate(TooltipType.Item)
        end
      elseif Widget and index then
        Widget.ItemContent.Txt_Num:SetText(self.CostItemList[index].count .. "/" .. ItemListInfo.ItemCount)
      end
    end
    self.MotiveModule:SetChooseMotiveLVItemList(self.CostItemList)
  end
end

function c_UMG_CharacterShow_PropList:OnAddReduceMotiveRefineCost(ItemListInfo, AddRemove, TableIndex, Widget)
  if AddRemove then
    local canAdd = self.MotiveModule:OnCanAddMotiveRefineCostItem()
    if canAdd then
      local hasItem = false
      for _, v in ipairs(self.CostItemList) do
        if v and v.UniqueID and v.UniqueID == ItemListInfo.UniqueID then
          hasItem = true
        end
      end
      if not hasItem then
        table.insert(self.CostItemList, ItemListInfo)
        if Widget then
          Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          Widget.Frame_Marked:WBPSetActive(true)
        end
      end
    else
      self.ParentSubModule:ShowToastWidgetByID(1010900077)
    end
  else
    local index
    for i, v in ipairs(self.CostItemList) do
      if v.UniqueID == ItemListInfo.UniqueID then
        index = i
        break
      end
    end
    if index then
      table.remove(self.CostItemList, index)
      if Widget then
        Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget:WBPSetSelect(false)
        Widget.Frame_Marked:WBPSetActive(false)
        self:_HideTooltipImmediate(TooltipType.Motive)
      end
    end
  end
  self.MotiveModule:SetChooseMotiveRefineItemList(self.CostItemList)
end

function c_UMG_CharacterShow_PropList:OnItemListEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local ItemListInfo = self.ItemDataList[TableIndex]
  if ItemListInfo then
    self:SetItemSpecialUIInfo(TableIndex)
    Widget.Frame_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Frame_Focus:WBPSetFocusState(false)
    Widget:WBPSetSelect(self.curSelectItem == TableIndex)
  end
end

function c_UMG_CharacterShow_PropList:OnItemListEntryReleased(DelegateID, Index, Widget)
  self:ClearButtonEvent(Index + 1)
  if Widget then
    Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Frame_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Frame_Focus:WBPSetFocusState(false)
    Widget:WBPSetSelect(false)
    Widget.Frame_Marked:WBPSetActive(false)
    local EquipItemWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
    if EquipItemWidget and EquipItemWidget.OwenerHead then
      EquipItemWidget.OwenerHead:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_CharacterShow_PropList:OnUnInitializeEntryList()
  local PropList = self.WidgetBP.UniFallView_Prop
  if not PropList then
    return
  end
  local num = PropList:GetListItems()
  for i = 1, num do
    local Widget = PropList:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:OnItemListEntryReleased(-1, i - 1, Widget)
    end
  end
end

function c_UMG_CharacterShow_PropList:OnItemListInitFinished()
end

function c_UMG_CharacterShow_PropList:ClearButtonEvent(Index)
  local BindInfo = self.ButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
  if BindInfo.OnClickedReduce then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClickedReduce)
  end
  if BindInfo.ShowTipsBtn then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.ShowTipsBtn)
  end
  if BindInfo.ReduceBtnClickArea then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.ReduceBtnClickArea)
  end
  self.ButtonBinds[Index] = nil
end

function c_UMG_CharacterShow_PropList:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_CharacterShow_PropList:OnFilterMotiveList()
  local curInstID = self:GetCurrentCharacterInstID()
  local filterList = self.PlayerDetailDataModule:GetCharacterMotiveFilterMap(curInstID)
  local itemList = self.PlayerDetailDataModule:GetMotiveExpItemList() or {}
  local costItemList = {}
  for _, v in pairs(itemList) do
    local item_id = math.floor(v.item_id)
    local materiaItemData = self.ItemTableReaderModule:GetItemInfoById(item_id)
    if materiaItemData then
      local ItemNum = self.PlayerDetailDataModule:GetItemCount(item_id)
      materiaItemData.ItemCount = ItemNum or 0
      materiaItemData.count = 0
      costItemList[#costItemList + 1] = materiaItemData
    end
  end
  local selected_unique_id, selected_item_id
  if self.curSelectItem then
    local selected_data = self.ItemDataList[self.curSelectItem]
    if selected_data then
      if selected_data.UniqueID then
        selected_unique_id = selected_data.UniqueID
      elseif selected_data.ItemID then
        selected_item_id = selected_data.ItemID
      end
    end
  end
  if filterList then
    self.WidgetBP.Filter_Prop.WBP_Common_Filter:WBPSetActive(true)
    local filterFunc = self.PlayerDetailDataModule:MakeCharacterMotiveDataFilter()
    local newMotiveList = {}
    local AllMotiveList = self.MotiveModule:GetAllMotiveLvCostList()
    for _, motiveData in pairs(AllMotiveList) do
      if filterFunc(curInstID, motiveData) then
        newMotiveList[#newMotiveList + 1] = motiveData
      end
    end
    for _, costItem in ipairs(self.CostItemList) do
      if costItem and costItem.UniqueID then
        local already_in = false
        for _, motiveData in ipairs(newMotiveList) do
          if motiveData.UniqueID == costItem.UniqueID then
            already_in = true
            break
          end
        end
        if not already_in then
          for _, motiveData in pairs(AllMotiveList) do
            if motiveData and motiveData.UniqueID == costItem.UniqueID then
              newMotiveList[#newMotiveList + 1] = motiveData
              break
            end
          end
        end
      end
    end
    self.ItemDataList = {}
    for _, ItemData in ipairs(costItemList) do
      self.ItemDataList[#self.ItemDataList + 1] = ItemData
    end
    for _, motiveData in ipairs(newMotiveList) do
      self.ItemDataList[#self.ItemDataList + 1] = motiveData
    end
  else
    self.ItemDataList = {}
    for _, ItemData in ipairs(costItemList) do
      self.ItemDataList[#self.ItemDataList + 1] = ItemData
    end
    local AllMotiveList = self.MotiveModule:GetAllMotiveLvCostList()
    for _, motiveData in pairs(AllMotiveList) do
      self.ItemDataList[#self.ItemDataList + 1] = motiveData
    end
    self.WidgetBP.Filter_Prop.WBP_Common_Filter:WBPSetActive(false)
  end
  if 0 == #self.ItemDataList then
    self.WidgetBP.UniFallView_Prop:ClearItems()
    self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UniFallView_Prop_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.UniFallView_Prop_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Empty_Visibility = UE.ESlateVisibility.Collapsed
    self.curSelectItem = nil
    self:CommonSortFunc()
  end
  local new_select_index
  if selected_unique_id or selected_item_id then
    for i, itemData in ipairs(self.ItemDataList) do
      if selected_unique_id and itemData.UniqueID == selected_unique_id then
        new_select_index = i
        break
      elseif selected_item_id and itemData.ItemID == selected_item_id then
        new_select_index = i
        break
      end
    end
  end
  if new_select_index then
    self.curSelectItem = new_select_index
    local sel_widget = self.WidgetBP.UniFallView_Prop:GetEntryWidgetFromItem(new_select_index - 1)
    if sel_widget then
      sel_widget:WBPSetSelect(true)
    end
    self.WidgetBP.UniFallView_Prop:BP_SetSelectedItem(new_select_index - 1)
  else
    self.WidgetBP.UniFallView_Prop:BP_SetSelectedItem(0)
  end
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_CharacterShow_PropList:OnExitKeyExecute()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return false
  end
  if self:_HideMaterialTooltip() then
    self:OnCancelItemSelect()
  end
  return false
end

function c_UMG_CharacterShow_PropList:BindEvent_Btn_Close_OnClicked()
  if self:_HideMaterialTooltip() then
    self:OnCancelItemSelect()
  elseif 1 == self.DataType then
    self.CEDataSystem:OnShowEquipRefineCostList(false)
  elseif 2 == self.DataType then
    self.MotiveModule:OnShowMotiveLvUptList(false)
  elseif 3 == self.DataType then
    self.MotiveModule:OnShowMotiveRefineList(false)
  end
end

function c_UMG_CharacterShow_PropList:BindEvent_Btn_Popup_Bg_OnClicked()
  if self:_HideMaterialTooltip() then
    self:OnCancelItemSelect()
  end
end

function c_UMG_CharacterShow_PropList:_CancelSortOutTick()
  if self._sort_out_tick_bind ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._sort_out_tick_bind)
    self._sort_out_tick_bind = nil
  end
  self._sort_out_timer:Reset()
  self.WidgetBinding.Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_CharacterShow_PropList:_OnSortOutEnd()
  self:_CancelSortOutTick()
end

function c_UMG_CharacterShow_PropList:_OnSortOutTick(delta_time)
  self._sort_out_timer:TickEvent(delta_time)
end

function c_UMG_CharacterShow_PropList:_SetSortPanelState(isShow, skipAnim)
  local sort_widget = self.WidgetBP.Filter_Prop.WBP_Common_Sort
  local menu_group = self.WidgetBP.Filter_Menu_Group
  if isShow then
    self:_CancelSortOutTick()
    if sort_widget then
      sort_widget:WBPSetActive(true)
    end
    self.WidgetBinding.Filter_Menu_Group_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if menu_group and menu_group.Common_In then
      menu_group:PlayAnimation(menu_group.Common_In)
    end
  else
    if sort_widget then
      sort_widget:WBPSetActive(false)
    end
    if skipAnim then
      local anim_out = menu_group and menu_group.Common_Out
      if anim_out then
        menu_group:SetAnimationCurrentTime(anim_out, anim_out:GetEndTime())
      end
      self.WidgetBinding.Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
    elseif menu_group and menu_group.Common_Out then
      local duration = menu_group.Common_Out:GetEndTime()
      menu_group:PlayAnimation(menu_group.Common_Out)
      self._sort_out_timer:Start(false, duration)
      self._sort_out_tick_bind = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnSortOutTick)
    else
      self.WidgetBinding.Filter_Menu_Group_Visibility = UE.ESlateVisibility.Collapsed
    end
  end
end

function c_UMG_CharacterShow_PropList:BindEvent_Filter_Prop_WBP_Common_Sort_ButtonClickedEvent()
  self.isShowSort = not self.isShowSort
  self:_SetSortPanelState(self.isShowSort)
  self:SwitchSortNavigation()
end

function c_UMG_CharacterShow_PropList:SwitchSortNavigation()
  if self.isShowSort then
    _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Menu_Group)
  else
    _SP.UIManager:SwitchFocus(self.WidgetBP.Filter_Prop)
  end
end

function c_UMG_CharacterShow_PropList:BindEvent_Filter_Prop_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  self.SortOrder = self.SortOrder % 2 + 1
  self.WidgetBP.Filter_Prop.WBP_Common_Reverse_Cell:WBPSetState(self.SortOrder - 1)
  self:CommonSortFunc()
end

function c_UMG_CharacterShow_PropList:CommonSortFunc()
  if 2 == self.DataType or 3 == self.DataType then
    self:SortMotiveList()
  end
end

function c_UMG_CharacterShow_PropList:SortMotiveList()
  self.PlayerDetailDataModule:SetCharacterMotiveSortInfo(self.SortIndex - 1, self.SortOrder)
  local curInstID = self:GetCurrentCharacterInstID()
  if not curInstID then
    _SP.Logger.LogWarn("c_UMG_CharacterShow_PropList:SortMotiveList curInstID is nil")
    return
  end
  local motiveSort = self.PlayerDetailDataModule:MakeCharacterMotiveDataSorter(curInstID)
  local motiveList = {}
  for _, itemData in ipairs(self.ItemDataList) do
    if itemData.UniqueID then
      motiveList[#motiveList + 1] = itemData
    end
  end
  table.sort(motiveList, motiveSort)
  local itemList = self.PlayerDetailDataModule:GetMotiveExpItemList() or {}
  local costItemList = {}
  for _, v in pairs(itemList) do
    local item_id = math.floor(v.item_id)
    local materiaItemData = self.ItemTableReaderModule:GetItemInfoById(item_id)
    if materiaItemData then
      local ItemNum = self.PlayerDetailDataModule:GetItemCount(item_id)
      materiaItemData.ItemCount = ItemNum or 0
      materiaItemData.count = 0
      costItemList[#costItemList + 1] = materiaItemData
    end
  end
  self.ItemDataList = {}
  for _, ItemData in ipairs(costItemList) do
    self.ItemDataList[#self.ItemDataList + 1] = ItemData
  end
  for _, motiveData in ipairs(motiveList) do
    self.ItemDataList[#self.ItemDataList + 1] = motiveData
  end
  local len = self.WidgetBP.UniFallView_Prop:GetEntryListNum()
  local dataLen = #self.ItemDataList
  if len == dataLen then
    self.WidgetBP.UniFallView_Prop:ResetAllItems()
  else
    self.WidgetBP.UniFallView_Prop:BP_ResetItems(dataLen)
  end
end

function c_UMG_CharacterShow_PropList:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self:BindEvent_Btn_Close_OnClicked()
    return true
  end
end

function c_UMG_CharacterShow_PropList:BindEvent_Filter_Prop_WBP_Common_Filter_ButtonClickedEvent()
  local curInstID = self:GetCurrentCharacterInstID()
  local ParamData = {
    CurInstID = curInstID,
    IsBag = false,
    LuaObject = self,
    Function = self.OnFilterMotiveList
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("MotiveFilterUI", ParamData)
end

return c_UMG_CharacterShow_PropList
