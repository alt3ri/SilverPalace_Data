local c_UMG_ItemCompose_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local IconType = {MaterialOtherQualities_Icon = 1, MaterialOtherQualities_BG = 2}
local EquipListTab = {
  {
    GroupType = _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA,
    Title = "GroupA"
  },
  {
    GroupType = _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupB,
    Title = "GroupB"
  }
}
local MaxOtherQualitiesNumber = 4
local OtherQualitiesWidgetNameBase = "UMG_MaterialOtherQualities_Item_"

function c_UMG_ItemCompose_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_PageTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switch_ContentDisplay_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switch_RecipeList_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switch_MaterialDisplay_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    MaterialDisplay_Pointer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaterialDisplay_ItemCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaterialDisplay_OtherQualities_1_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_2_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_3_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_4_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemDetails_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDetails_ItemCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaterialDisplay_RhTxt_Number_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ItemDetails_Display_SPRich_BackgroundDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ItemDetails_Display_SPRich_BackgroundDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ItemDetails_Display_SPRich_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Material_Display_HandleKey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Empty_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDetails_BuffEffectDescription_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemDetailsDisplay_Switch_Item_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    MaterialDisplay_OtherQualities_4_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_4_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_3_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_3_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_2_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_2_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_1_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_1_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_CompositeOptions_UMG_MaterialChoiceDisplay_HandleKey_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CompositeOptions_Btn_Function_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CompositeOptions_Btn_Compose_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CompositeOptions_Btn_Compose_NoMoney_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Tab_PC_Key_Console_Keyboard_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Tab_PC_Key_Console_Keyboard_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Empty_TextBlock_NoItemTips_Text", 1880000207)
  self.BindHandler = {}
  self.EquipTabClickBind = {}
  self.Angle = self.WidgetBP.UMG_Material_Display.Angle:ToTable()
  self.RareColors = self.WidgetBP.RareColors:ToTable()
  self.ItemComposeSystem = self:GetSubModuleSystem("ItemCompose")
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_ItemCompose")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self:BindSelectionPartButton()
  self:BindBuffEffectIyUniFallView()
  self.ItemComposeSystem:BindOnConsumableMaterialUpdate(self, self.UpdateConsumptionDisplay)
  self.ItemComposeSystem:BindOnComposeResultNotify(self, self.OnComposeResultNotify)
  self.ItemComposeSystem:BindOnUpdateNowDisplay(self, self.UpdateNowDisplayContent)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Tab_Switch, 1, false)
  self.CompositeOptionLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_CompositeOptions_Slider")
  if not self.CompositeOptionLuaObject then
    _SP.Logger.LogWarn("self.CompositeOptionLuaObject is nil")
  end
  self.TabsData = self.ItemComposeSystem:GetItemComposeTabs()
end

function c_UMG_ItemCompose_New:OnUnInitialize()
  self:UnBindSelectionPartButton()
  self:UnBindBuffEffectIyUniFallView()
  self:UnBindEquipTabClick()
  self.ItemComposeSystem:UnBindOnConsumableMaterialUpdate()
  self.ItemComposeSystem:UnBindOnComposeResultNotify()
  self.ItemComposeSystem:UnBindOnUpdateNowDisplay()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.BindValueChangeID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindValueChangeID)
    self.BindValueChangeID = nil
  end
end

function c_UMG_ItemCompose_New:OnShow()
  self:AddCurrencyListNew()
  self:RegisterTopTabController()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_ItemCompose_New:OnHidden()
  self:UnBindQuickTick()
  self:UnRegisterTopTabController()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_ItemCompose_New:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self:SetWidgetLuaBindingValue("UMG_Material_Display_HandleKey_Visibility", self.WidgetBinding.MaterialDisplay_Pointer_Visibility ~= UE.ESlateVisibility.Collapsed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_Material_Display_HandleKey_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ItemCompose_New:AddCurrencyListNew()
  local CurrencyController = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  if not CurrencyController then
    return
  end
  local CurrencyInfoList = {
    {ItemID = 1, bShowAddButton = false}
  }
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_ItemCompose_New:RegisterTopTabController()
  local TopTab
  TopTab = self.WidgetBP.UMG_Tab_PC
  self.TopTabController = self.ViewModel:GetWidgetLuaObjectByUserWidget(TopTab)
  if not self.TopTabController then
    return
  end
  self.IsFirstShow = true
  local IconList = {}
  local TabIndex
  for key, Value in pairs(self.TabsData) do
    IconList[#IconList + 1] = Value.Icon
    if Value.ID == self.ShowTabType and not TabIndex then
      TabIndex = key
    end
  end
  self.TopTabController:FormatView({
    IconPathList = IconList,
    SelectIndex = TabIndex or 1,
    OnTabSelected = function(Index)
      self:OnTopTabSelected(Index)
    end
  })
end

function c_UMG_ItemCompose_New:OnTopTabSelected(TabIndex)
  self.WidgetBP.UMG_Tab_PC.List_Tab:BP_SetSelectedItem(TabIndex - 1)
  if self.NowRecipeIndex and self.ShowTabType then
    local OldWidget
    if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
      OldWidget = self.WidgetBP.List_Equip:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
    else
      OldWidget = self.WidgetBP.List_Materials:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
    end
    if OldWidget then
      OldWidget:WBPSetSelect(false)
    end
  end
  self:SetWidgetLuaBindingLocalizedText("Text_PageTitle", self.TabsData[TabIndex].Name)
  self.NowPartIndex = nil
  if not self.NotGetData then
    self.ShowTabType = self.TabsData[TabIndex].ID
    self.NowRecipeIndex = 1
    _SP.Logger.LogFormat("c_UMG_ItemCompose_New:OnTopTabSelected set NowRecipeIndex=%s", tostring(self.NowRecipeIndex))
    self.BaseGroupIndex = _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA
    self.RecipeList = self.ItemComposeSystem:GetRecipeListByIndex(self.ShowTabType, self.BaseGroupIndex)
  end
  if #self.RecipeList > 0 then
    self.WidgetBinding.Switch_ContentDisplay_ActiveIndex = 0
    if self.ShowTabType ~= _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
      if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Consumables then
        self.WidgetBinding.Switch_MaterialDisplay_ActiveIndex = 1
      else
        self.WidgetBinding.Switch_MaterialDisplay_ActiveIndex = 0
      end
      self.WidgetBinding.Switch_RecipeList_ActiveIndex = 0
      self.NowRecipeIndex = self.NowRecipeIndex or 1
      self.WidgetBP.List_Materials:BP_ResetItems(#self.RecipeList or 0)
      self.WidgetBP.List_Materials:BP_SetSelectedItem(self.NowRecipeIndex - 1)
      self.WidgetBP.List_Materials:BP_ScrollItemIntoTop(self.NowRecipeIndex - 1)
      self:SwitchTargetMaterialByIndex(self.NowRecipeIndex, nil, self.IsFirstShow)
      self.IsFirstShow = false
      _SP.Logger.LogFormat("c_UMG_ItemCompose_New:OnTopTabSelected BP_SetSelectedItem called. NowRecipeIndex=%s, Index=%s", tostring(self.NowRecipeIndex), tostring(self.NowRecipeIndex - 1))
    else
    end
  else
    self.WidgetBinding.Switch_ContentDisplay_ActiveIndex = 1
  end
  self.NotGetData = false
end

function c_UMG_ItemCompose_New:UnRegisterTopTabController()
  self.TopTabController = nil
end

function c_UMG_ItemCompose_New:BindEvent_List_Materials_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Materials_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Materials_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  local RecipeData = self.RecipeList[LuaIndex]
  if not RecipeData then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Materials_BP_OnEntryInitialized RecipeData is nil")
    return
  end
  local ItemID = RecipeData.ResultItemID
  local ItemNum = self.ItemComposeSystem:GetItemCountByID(ItemID)
  local CompositeState = self.ItemComposeSystem:CompositeStateConvert(RecipeData.CompositeState)
  local Max_Count, Now_Count = self.ItemComposeSystem:GetLimitCount(RecipeData.LimitGroupID)
  local LimitGroupID = RecipeData.LimitGroupID
  EntryController:InitView()
  EntryController:SetItemID(ItemID, ItemNum)
  if CompositeState == self.ItemComposeSystem.SubModuleConfig.ECompositeSimpleState.CanSynthesized then
    EntryController:SetTag_Slot_State("None")
  else
    EntryController:SetTag_Slot_State("Locked")
    local StateSlotWidget = EntryController:GetNameSlotActiveWidget("Slot_State")
    local Islock = CompositeState == self.ItemComposeSystem.SubModuleConfig.ECompositeSimpleState.UnLocked
    if StateSlotWidget then
      StateSlotWidget.Img_Locked:SetVisibility(Islock and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
  if LimitGroupID and 0 ~= Max_Count then
    local NumberText = string.format("%d", Now_Count) .. "/" .. string.format("%d", Max_Count)
    EntryController:SetTag_Slot_CornerTag("ComposeLimit", NumberText)
  else
    EntryController:SetTag_Slot_CornerTag("None")
  end
  if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Consumables then
    EntryController:SetTag_Slot_CornerGroup("Consumables")
    local ConsumablesTagWidget = EntryController:GetNameSlotActiveWidget("Slot_CornerGroup")
    if ConsumablesTagWidget then
      ConsumablesTagWidget.ItemState:SetVisibility(UE.ESlateVisibility.Collapsed)
      local ItemData = self.ItemTableReader and self.ItemTableReader:GetReadonlyItemInfoById(ItemID)
      if ItemData and ItemData.AttrData then
        local BuffIconPath = ItemData.AttrData.BuffIcon or ""
        self.IconLoader:LoadIcon(BuffIconPath, self, self.OnLoadBuffIcon, ConsumablesTagWidget)
      end
    end
  else
    EntryController:SetTag_Slot_CornerGroup("None")
  end
  EntryController:SetSelect(self.NowRecipeIndex == LuaIndex)
  EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedMaterialItem, 0, LuaIndex)
end

function c_UMG_ItemCompose_New:OnLoadBuffIcon(IamgeTexture, ConsumablesTagWidget)
  if not ConsumablesTagWidget or not IamgeTexture then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:OnLoadBuffIcon IamgeTexture or ConsumablesTagWidget is nil")
    return
  end
  ConsumablesTagWidget.Img_Markers:SetBrushFromTexture(IamgeTexture)
end

function c_UMG_ItemCompose_New:BindEvent_List_Materials_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Materials_BP_OnEntryReleased EntryController is nil")
    return
  end
  EntryController:UnBindClickedEvent_Btn_ClickArea()
end

function c_UMG_ItemCompose_New:OnClickedMaterialItem(DeleID, Index)
  _SP.Logger.LogFormat("c_UMG_ItemCompose_New:OnClickedMaterialItem called. NowRecipeIndex(before)=%s, Index=%s, DeleID=%s", tostring(self.NowRecipeIndex), tostring(Index), tostring(DeleID))
  if Index == self.NowRecipeIndex then
    return
  end
  self:SwitchMaterialSelectedByIndex(Index)
  self:SwitchTargetMaterialByIndex(Index)
  self.WidgetBP.List_Materials:BP_SetSelectedItem(Index - 1)
end

function c_UMG_ItemCompose_New:SwitchMaterialSelectedByIndex(index, immediately)
  if self.NowRecipeIndex then
    local Widget = self.WidgetBP.List_Materials:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
    if Widget then
      if not immediately then
        Widget:WBPSetSelect(false)
      else
        Widget.Frame_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget.Frame_Select:SetRenderOpacity(0)
      end
    end
  end
  self.NowRecipeIndex = index
  local Widget = self.WidgetBP.List_Materials:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
  if Widget then
    if not immediately then
      Widget:WBPSetSelect(true)
    else
      Widget.Frame_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Frame_Select:SetRenderOpacity(1)
    end
  end
end

function c_UMG_ItemCompose_New:SetTabSelectList()
  local Num = _SP.SPUtil.CountTableNum(EquipListTab)
  self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:SetItemsNum(Num)
  for i = 1, Num do
    local Widget = self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if Widget then
      self:RefreshTabList(i, Widget)
    else
      _SP.Logger.LogWarn("c_UMG_ItemCompose_New:InitFillList Widget is nil.")
    end
  end
end

function c_UMG_ItemCompose_New:UnBindEquipTabClick()
  for _, v in pairs(self.EquipTabClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.EquipTabClickBind = {}
end

function c_UMG_ItemCompose_New:RefreshTabList(LuaIndex, Widget)
  local TabData = EquipListTab[LuaIndex]
  if not TabData then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:RefreshTabList TabData is nil.")
    return
  end
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  local Title = TabData.Title
  Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Title))
  local GroupType = TabData.GroupType
  Widget:WBPSetSelect(self.NowGroup == GroupType)
  if self.EquipTabClickBind[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EquipTabClickBind[LuaIndex])
  end
  self.EquipTabClickBind[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickEquipTabEvent, GroupType)
end

function c_UMG_ItemCompose_New:OnClickEquipTabEvent(DelegateID, GroupType)
  if self.NowGroup == GroupType then
    return
  end
  self:SwitchEquipListByType(GroupType)
end

function c_UMG_ItemCompose_New:SwitchEquipListByType(InGroup)
  self.NowGroup = InGroup
  for LuaIndex, v in pairs(EquipListTab) do
    local Widget = self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:GetItemByIndex(LuaIndex - 1)
    if Widget then
      Widget:WBPSetSelect(v.GroupType == self.NowGroup)
    end
  end
  if not self.NotGetData then
    self.NowRecipeIndex = 1
    self.RecipeList = self.ItemComposeSystem:GetRecipeListByIndex(self.ShowTabType, self.NowGroup)
  end
  self:SwitchTargetMaterialByIndex(self.NowRecipeIndex)
  self.WidgetBP.List_Equip:BP_ResetItems(#self.RecipeList)
end

function c_UMG_ItemCompose_New:BindEvent_List_Equip_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Equip_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Equip_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  local RecipeData = self.RecipeList[LuaIndex]
  if not RecipeData then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Equip_BP_OnEntryInitialized RecipeData is nil")
    return
  end
  EntryController:InitView()
  local Max_Count, Now_Count = self.ItemComposeSystem:GetLimitCount(RecipeData.LimitGroupID)
  local LimitGroupID = RecipeData.LimitGroupID
  if LimitGroupID and 0 ~= Max_Count then
    local NumberText = string.format("%d", Now_Count) .. "/" .. string.format("%d", Max_Count)
    EntryController:SetTag_Slot_CornerGroup("ComposeLimit", NumberText)
  else
    EntryController:SetTag_Slot_CornerGroup("None")
  end
  local SuitData = self.ItemComposeSystem:GetEquipmentSuitDataByID(RecipeData.ID)
  if SuitData then
    self.IconLoader:LoadIcon(SuitData.Icon, self, self.OnLoadSuitItemIcon, LuaIndex)
  end
  EntryController:SetSelect(self.NowRecipeIndex == LuaIndex)
  EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedEquipsItem, LuaIndex)
end

function c_UMG_ItemCompose_New:OnLoadSuitItemIcon(Image, LuaIndex)
  local Widget = self.WidgetBP.List_Equip:GetEntryWidgetFromItem(LuaIndex - 1)
  if Image and Widget then
    Widget.Image_ItemIcon:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_ItemCompose_New:OnClickedEquipsItem(Index, NoPlayAnima)
  if self.NowRecipeIndex == Index then
    return
  end
  if self.NowRecipeIndex then
    local OldWidget = self.WidgetBP.List_Equip:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
    if OldWidget then
      OldWidget:WBPSetSelect(false)
    end
  end
  local NewWidget = self.WidgetBP.List_Equip:GetEntryWidgetFromItem(Index - 1)
  if NewWidget then
    NewWidget:WBPSetSelect(true)
  end
  self:SwitchTargetMaterialByIndex(Index, self.NowPartIndex, NoPlayAnima)
end

function c_UMG_ItemCompose_New:BindEvent_List_Equip_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:BindEvent_List_Equip_BP_OnEntryReleased EntryController is nil")
    return
  end
  EntryController:UnBindClickedEvent_Btn_ClickArea()
end

function c_UMG_ItemCompose_New:BindSelectionPartButton()
  self:UnBindSelectionPartButton()
  local SuitPartDisplay = self.WidgetBP.UMG_SuitPartDisplay
  local BindItem = self.BindHandler.UMG_SuitPartDisplay.Item
  for i = 1, 4 do
    local PartWidget = SuitPartDisplay and SuitPartDisplay["UMG_SuitPart_" .. i]
    if PartWidget then
      BindItem[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(PartWidget.Btn_ClickArea.OnReleased, self, self.SwitchSelectionEquipPart, i)
    end
  end
end

function c_UMG_ItemCompose_New:UnBindSelectionPartButton()
  local BindInfo = self.BindHandler.UMG_SuitPartDisplay
  if not BindInfo then
    self.BindHandler.UMG_SuitPartDisplay = {
      Item = {}
    }
    return
  end
  for _, DelegateID in pairs(BindInfo.Item) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateID)
  end
  BindInfo.Item = {}
end

function c_UMG_ItemCompose_New:ShowEquipPartList(PartIndex)
  local SuitPartDisplay = self.WidgetBP.UMG_SuitPartDisplay
  local RecipeList = self.NowRecipeData and self.NowRecipeData.List or {}
  for i = 1, 4 do
    local PartWidget = SuitPartDisplay and SuitPartDisplay["UMG_SuitPart_" .. i]
    if PartWidget then
      if i <= #RecipeList then
        PartWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self:UpdataEquipPartItem(PartWidget, RecipeList[i], i)
      else
        PartWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  self:SwitchSelectionEquipPart(0, PartIndex)
end

function c_UMG_ItemCompose_New:UpdataEquipPartItem(PartWidget, ItemID, PartIndex)
  local Data = self.ItemComposeSystem:GetEquipmentDataByID(ItemID)
  local ActiveIndex = self.NowGroup and self.NowGroup - 1 or 0
  PartWidget.Switch_Item:SetActiveWidgetIndex(ActiveIndex)
  if Data then
    local ItemData = self.ItemComposeSystem:GetItemDataByID(ItemID)
    if ItemData then
      self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadEquipsPartsItem, PartIndex)
    end
    local SoltData = self.ItemComposeSystem:GetEquipmentSlotDataByID(Data.Slot)
    if SoltData then
      PartWidget:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SoltData.Name))
    end
  end
end

function c_UMG_ItemCompose_New:OnLoadEquipsPartsItem(Image, Index)
  local InWidget = self.WidgetBP.UniFallView_EquipsParts:GetEntryWidgetFromItem(Index)
  if InWidget and Image then
    InWidget.Img_circle_Icon:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_ItemCompose_New:SwitchSelectionEquipPart(DeleID, InPartIndex)
  local SuitPartDisplay = self.WidgetBP.UMG_SuitPartDisplay
  if not SuitPartDisplay then
    return
  end
  if self.NowPartIndex then
    local OldWidget = SuitPartDisplay["UMG_SuitPart_" .. self.NowPartIndex]
    if OldWidget then
      OldWidget:PlayAnimation(OldWidget.Select, 0, 1, 1, 1, false)
    end
  end
  if InPartIndex then
    local NewWidget = SuitPartDisplay["UMG_SuitPart_" .. InPartIndex]
    if NewWidget then
      NewWidget:PlayAnimation(NewWidget.Select, 0, 1, 0, 1, false)
    end
  end
  self:SwitchTargetMaterialByIndex(self.NowRecipeIndex, InPartIndex)
end

function c_UMG_ItemCompose_New:SwitchingEquipmentProduction(PartIndex)
  self.IsEquipCompose = true
  self.WidgetBinding.Switch_RecipeList_ActiveIndex = 2
  self:ShowEquipPartList(PartIndex)
end

function c_UMG_ItemCompose_New:ReturnToEquipmentSelection()
  self.IsEquipCompose = false
  self.WidgetBinding.Switch_RecipeList_ActiveIndex = 1
  self:SwitchEquipListByType(self.BaseGroupIndex)
end

function c_UMG_ItemCompose_New:UpdateConsumptionDisplay(ConsumptionList, IsReset)
  if self.CompositeOptionLuaObject then
    self.CompositeOptionLuaObject:UpdateConsumptionContent(ConsumptionList, IsReset, self.NowRecipeData, self.ShowTabType, self.IsEquipCompose, self.NowGroup, self.NowPartIndex)
    self.BtnIsReset = self.CompositeOptionLuaObject.BtnIsReset
  end
end

function c_UMG_ItemCompose_New:BindBuffEffectIyUniFallView()
  self:UnBindBuffEffectIyUniFallView()
  self.BindHandler.UniFallView_BuffEffectIy.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_ItemDetails_Display.UniFallView_BuffEffectIy.BP_OnEntryInitialized, self, self.OnBuffEffectItemInitialized)
end

function c_UMG_ItemCompose_New:UnBindBuffEffectIyUniFallView()
  if self.BindHandler.UniFallView_BuffEffectIy and self.BindHandler.UniFallView_BuffEffectIy.Bind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_BuffEffectIy.Bind)
  end
  self.BindHandler.UniFallView_BuffEffectIy = {}
end

function c_UMG_ItemCompose_New:OnBuffEffectItemInitialized(deleID, index, Widget)
  index = index + 1
  local BuffEffectID = self.NowBuffEffectID[index]
  local ItemEffect = self.ItemComposeSystem:GetItemEffectByID(BuffEffectID)
  if ItemEffect then
    local OutsideBuffModule = self:GetOtherSubModule("OutsideBuff")
    local EffectType = self.ItemComposeSystem:GetItemEffectTypeDataByID(ItemEffect.TypeID)
    if EffectType then
      self.IconLoader:LoadIcon(EffectType.BuffIcon, self, self.OnLoadIconItemBuffIcon, index)
    end
    local Text = ""
    for Key, buff_id in ipairs(ItemEffect.BuffList) do
      Text = Text .. OutsideBuffModule:GetBuffDescText(buff_id) or ""
    end
    Widget.RhTxt_Desc_Title:SetText(Text)
  end
end

function c_UMG_ItemCompose_New:JumpToSpecifyTabOrItem(TabType, InRecipeList, InBaseIndex, InGroupIndex)
  local TabIndex = 1
  if TabType then
    for key, value in pairs(self.TabsData) do
      if value.ID == TabType then
        TabIndex = key
        break
      end
    end
  end
  self.ShowTabType = self.TabsData[TabIndex].ID
  self.RecipeList = InRecipeList
  self.NowRecipeIndex = InBaseIndex or 1
  _SP.Logger.LogFormat("c_UMG_ItemCompose_New:JumpToSpecifyTabOrItem set NowRecipeIndex=%s", tostring(self.NowRecipeIndex))
  self.BaseGroupIndex = InGroupIndex or _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA
  self.NotGetData = true
  if self.bIsShow then
    self.TopTabController:SelectTabByIndex(TabIndex)
  end
end

function c_UMG_ItemCompose_New:SwitchTargetMaterialByIndex(Index, PartIndex, NoPlayAnima)
  self.NowRecipeIndex = Index
  if PartIndex then
    self.NowPartIndex = PartIndex
  end
  self.NowRecipeData = self.RecipeList[self.NowRecipeIndex]
  local RecipeID
  if self.NowRecipeData then
    RecipeID = self.NowRecipeData.ID
    RecipeID = RecipeID or self.NowRecipeData[self.NowPartIndex].ID
  end
  self.ItemComposeSystem:SetNowShowingTypeAndID(self.ShowTabType, RecipeID)
  if self.ShowTabType ~= _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Consumables or self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment and self.IsEquipCompose then
    self:UpdateMaterialDisplay(NoPlayAnima)
  else
    self:UpdateComposeItemDisplay()
  end
  local ConsumptionList = {}
  ConsumptionList, self.CanSelect = self.ItemComposeSystem:GetConsumptionListByRecipeID(RecipeID)
  self.BtnIsReset = nil
  self:UpdateConsumptionDisplay(ConsumptionList, self.ItemComposeSystem:DetermineWhetherToChoose(RecipeID))
end

function c_UMG_ItemCompose_New:OnComposeResultNotify()
  if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
    self:ComposeAnimPlayEnd()
    return
  else
    local args = {
      WidgetBP = self.WidgetBP,
      AnimationName = "Compose_In",
      EventName = "ComposeAnimPlayEnd",
      AnimationParams = {
        StartAtTime = 0,
        NumLoopsToPlay = 1,
        PlayMode = 0,
        RestoreState = false,
        PlaybackSpeed = 1
      },
      bForcePlay = false
    }
    if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Consumables then
      args.WidgetBP = self.WidgetBP.UMG_ItemDetails_Display
    else
      args.WidgetBP = self.WidgetBP.UMG_Material_Display
    end
    self:PlayUserWidgetAnimation_ReceiveEndByTimer(args)
  end
end

function c_UMG_ItemCompose_New:ComposeAnimPlayEnd()
  self:UpdateNowDisplayContent()
  self.ItemComposeSystem:OnComposeComplete()
end

function c_UMG_ItemCompose_New:UpdateNowDisplayContent()
  if self.NowRecipeData then
    local _, RecipeList, BaseIndex, _ = self.ItemComposeSystem:QueryFormulaLabelDataByRecipeID(self.NowRecipeData.ID)
    self:UpdataDisplayContent(RecipeList, BaseIndex)
  end
end

function c_UMG_ItemCompose_New:UpdataDisplayContent(InRecipeList, InBaseIndex)
  self.RecipeList = InRecipeList or {}
  self.WidgetBP.List_Materials:BP_ResetItems(#self.RecipeList)
  if #self.RecipeList <= 0 then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New:UpdataDisplayContent RecipeList is empty")
    self.NowRecipeData = nil
    self.WidgetBinding.Switch_ContentDisplay_ActiveIndex = 1
    return
  end
  local OldIndex = self.NowRecipeIndex
  local ShowIndex = InBaseIndex or 1
  if not (self.RecipeList and self.RecipeList[ShowIndex]) or self.RecipeList[ShowIndex].CompositeState ~= self.ItemComposeSystem.SubModuleConfig.ECompositeState.CanSynthesized then
    ShowIndex = 1
  end
  self:SwitchMaterialSelectedByIndex(ShowIndex, true)
  self:SwitchTargetMaterialByIndex(ShowIndex, nil, true)
  self.WidgetBP.List_Materials:BP_SetSelectedItem(ShowIndex - 1)
  if OldIndex ~= ShowIndex then
    self.WidgetBP.List_Materials:BP_ScrollItemIntoTop(ShowIndex - 1)
  end
end

function c_UMG_ItemCompose_New:UpdateMaterialDisplay(NoPlayAnima)
  if not NoPlayAnima then
    if 0 == self.WidgetBinding.Switch_MaterialDisplay_ActiveIndex then
      self.WidgetBP.UMG_Material_Display:StopAnimation(self.WidgetBP.UMG_Material_Display.Compose_In)
      self.WidgetBP.UMG_Material_Display:PlayAnimation(self.WidgetBP.UMG_Material_Display.Change_In, 0, 1, 0, 1, false)
    else
      self.WidgetBinding.Switch_MaterialDisplay_ActiveIndex = 0
      self.WidgetBP.UMG_Material_Display:PlayAnimation(self.WidgetBP.UMG_Material_Display.Common_In, 0, 1, 0, 1, false)
    end
  end
  self:UpdateMaterialsItem()
  self:CalculateAndSetPositionsSimilarMaterials()
end

function c_UMG_ItemCompose_New:UpdateMaterialsItem()
  local WidgetName = ""
  local ItemIDName = 0
  local ItemID = 0
  if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
    self.WidgetBinding.ItemDetailsDisplay_Switch_Item_ActiveIndex = 1
    ItemID = self.NowRecipeData.ID
    WidgetName = "UMG_Equip_Icon"
    self.WidgetBinding.MaterialDisplay_RhTxt_Number_Visibility = UE.ESlateVisibility.Collapsed
    local SuitData = self.ItemComposeSystem:GetEquipmentSuitDataByID(ItemID)
    if nil ~= SuitData then
      ItemIDName = SuitData.Name
    end
  else
    self.WidgetBinding.ItemDetailsDisplay_Switch_Item_ActiveIndex = 0
    ItemID = self.NowRecipeData.ResultItemID
    WidgetName = "UMG_Material_Icon"
    self.WidgetBinding.MaterialDisplay_RhTxt_Number_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local ItemCount = self.ItemComposeSystem:GetItemCountByID(ItemID)
    self:SetWidgetLuaBindingLocalizedText("MaterialDisplay_ItemCount_Text", 1880000136, nil, ItemCount)
    local ItemData = self.ItemComposeSystem:GetItemDataByID(ItemID)
    if nil ~= ItemData then
      ItemIDName = ItemData.Name
    end
  end
  self:SetWidgetLuaBindingLocalizedText("MaterialDisplay_ItemName_Text", ItemIDName)
  self:UpdataItemDetailsDisplay(self.WidgetBP.UMG_Material_Display[WidgetName], ItemID, self.ShowTabType)
end

function c_UMG_ItemCompose_New:CalculateAndSetPositionsSimilarMaterials()
  self.OtherRecipeList = self.ItemComposeSystem:GetMaterialGroupByComposeTypeAndGroupKey(self.NowRecipeData.ShortcutGroup)
  self.OtherRecipeNum = math.min(#self.OtherRecipeList, MaxOtherQualitiesNumber)
  for index = 1, MaxOtherQualitiesNumber do
    if self.OtherRecipeNum > 1 and index <= self.OtherRecipeNum then
      self.WidgetBinding["MaterialDisplay_OtherQualities_" .. tostring(index) .. "_Visibility"] = UE.ESlateVisibility.SelfHitTestInvisible
    else
      self.WidgetBinding["MaterialDisplay_OtherQualities_" .. tostring(index) .. "_Visibility"] = UE.ESlateVisibility.Collapsed
    end
  end
  if self.OtherRecipeNum <= 1 then
    self.WidgetBinding.MaterialDisplay_Pointer_Visibility = UE.ESlateVisibility.Collapsed
    self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
    return
  end
  self.WidgetBinding.MaterialDisplay_Pointer_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  local StartAngle = self.Angle[self.OtherRecipeNum - 1] * -0.5
  local AngleInterval = self.Angle[self.OtherRecipeNum - 1] / (self.OtherRecipeNum - 1)
  if self.NowShowOtherQualitiesIndex then
    local Widget = self.WidgetBP.UMG_Material_Display[OtherQualitiesWidgetNameBase .. tostring(self.NowShowOtherQualitiesIndex)]
    Widget:PlayAnimation(Widget.Select, 0, 1, 1, 1, false)
  end
  for index = 1, self.OtherRecipeNum do
    local Widget = self.WidgetBP.UMG_Material_Display[OtherQualitiesWidgetNameBase .. tostring(index)]
    local CanvasSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget)
    if self.NowRecipeData.ID == self.OtherRecipeList[index] then
      Widget:PlayAnimation(Widget.Select, 0, 1, 0, 1, false)
      self.WidgetBP.UMG_Material_Display.Canvas_Pointer:SetRenderTransformAngle(StartAngle)
      self.NowShowOtherQualitiesIndex = index
    end
    self:SetOtherQualitiesByID(index, self.OtherRecipeList[index])
    if CanvasSlot then
      local rad = math.rad(StartAngle)
      local Size = CanvasSlot:GetSize()
      local offsetX = self.WidgetBP.UMG_Material_Display.Radius * math.cos(rad) - Size.X * 0.5
      local offsetY = self.WidgetBP.UMG_Material_Display.Radius * math.sin(rad) - Size.Y * 0.5
      CanvasSlot:SetPosition(UE.FVector2D(offsetX, offsetY))
    end
    StartAngle = StartAngle + AngleInterval
  end
end

function c_UMG_ItemCompose_New:SetOtherQualitiesByID(index, RecipeID)
  local Data = self.ItemComposeSystem:GetItemComposeRecipeDataByID(RecipeID)
  local ItemID = Data and Data.ResultItemID
  if not ItemID then
    return
  end
  local ItemData = self.ItemComposeSystem:GetItemDataByID(ItemID)
  if not ItemData then
    return
  end
  local Rare = self.ItemComposeSystem:GetItemRareByID(ItemID)
  local RarePath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Compose_Small, Rare)
  self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadIcon, IconType.MaterialOtherQualities_Icon, index)
  self.IconLoader:LoadIcon(RarePath, self, self.OnLoadIcon, IconType.MaterialOtherQualities_BG, index)
end

function c_UMG_ItemCompose_New:SwitchCurrentDisplayOtherQualitiesByIndex(Index)
  if self.NowShowOtherQualitiesIndex == Index then
    return
  end
  local Widget = self.WidgetBP.UMG_Material_Display[OtherQualitiesWidgetNameBase .. tostring(self.NowShowOtherQualitiesIndex)]
  Widget:PlayAnimation(Widget.Select, 0, 1, 1, 1, false)
  Widget = self.WidgetBP.UMG_Material_Display[OtherQualitiesWidgetNameBase .. tostring(Index)]
  Widget:PlayAnimation(Widget.Select, 0, 1, 0, 1, false)
  self.StartAngle = self:GetOtherQualitiesTargetAngleByIndex(self.NowShowOtherQualitiesIndex)
  self.TargetAngle = self:GetOtherQualitiesTargetAngleByIndex(Index)
  self.NowShowOtherQualitiesIndex = Index
  self.NowPlayTime = 0
  self:BindQuickTick()
  local JumpToIndex = 1
  for index, RecipeData in pairs(self.RecipeList) do
    if RecipeData.ID == self.OtherRecipeList[Index] then
      JumpToIndex = index
      self.NowRecipeData = RecipeData
    end
  end
  self:UpdateMaterialsItem()
  self:SwitchMaterialSelectedByIndex(JumpToIndex, true)
  self.WidgetBP.List_Materials:BP_ScrollItemIntoTop(JumpToIndex - 1)
  self.WidgetBP.List_Materials:BP_SetSelectedItem(JumpToIndex - 1)
  local RecipeID = self.OtherRecipeList[self.NowShowOtherQualitiesIndex] or 1
  self.ItemComposeSystem:SetNowShowingTypeAndID(self.ShowTabType, RecipeID)
  local ConsumptionList = {}
  ConsumptionList, self.CanSelect = self.ItemComposeSystem:GetConsumptionListByRecipeID(RecipeID)
  if self.CompositeOptionLuaObject then
    self.CompositeOptionLuaObject:PlayCompositeOptionAnimation("Common_In")
  end
  self:UpdateConsumptionDisplay(ConsumptionList, false)
end

function c_UMG_ItemCompose_New:UpdataPointerAngleReachTargetAngle(DeltaSeconds)
  self.NowPlayTime = self.NowPlayTime + DeltaSeconds
  local AngleRate = self.WidgetBP.UMG_Material_Display.Curve_AngleRate:GetFloatValue(self.NowPlayTime)
  local Angle = self.StartAngle + (self.TargetAngle - self.StartAngle) * AngleRate
  self.WidgetBP.UMG_Material_Display.Canvas_Pointer:SetRenderTransformAngle(Angle)
  if Angle == self.TargetAngle then
    self:UnBindQuickTick()
  end
end

function c_UMG_ItemCompose_New:GetOtherQualitiesTargetAngleByIndex(index)
  local StartAngle = self.Angle[self.OtherRecipeNum - 1] * -0.5
  local AngleInterval = self.Angle[self.OtherRecipeNum - 1] / (self.OtherRecipeNum - 1)
  return StartAngle + AngleInterval * (index - 1)
end

function c_UMG_ItemCompose_New:BtnOnReleased_OtherQualities_1()
  self:SwitchCurrentDisplayOtherQualitiesByIndex(1)
end

function c_UMG_ItemCompose_New:BtnOnReleased_OtherQualities_2()
  self:SwitchCurrentDisplayOtherQualitiesByIndex(2)
end

function c_UMG_ItemCompose_New:BtnOnReleased_OtherQualities_3()
  self:SwitchCurrentDisplayOtherQualitiesByIndex(3)
end

function c_UMG_ItemCompose_New:BtnOnReleased_OtherQualities_4()
  self:SwitchCurrentDisplayOtherQualitiesByIndex(4)
end

function c_UMG_ItemCompose_New:BindQuickTick()
  if not self.QuickTickHandle then
    self.QuickTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick_FastTick)
  end
end

function c_UMG_ItemCompose_New:UnBindQuickTick()
  if self.QuickTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.QuickTickHandle)
    self.QuickTickHandle = nil
  end
end

function c_UMG_ItemCompose_New:OnCoreTick_FastTick(DeltaSeconds)
  self:UpdataPointerAngleReachTargetAngle(DeltaSeconds)
end

function c_UMG_ItemCompose_New:UpdateComposeItemDisplay()
  self.WidgetBinding.Switch_MaterialDisplay_ActiveIndex = 1
  self.WidgetBP.UMG_ItemDetails_Display:PlayAnimation(self.WidgetBP.UMG_ItemDetails_Display.Fade_In, 0, 1, 0, 1, false)
  local ShowID
  local ShowNameID = 0
  local ShowDesc = 0
  local ShowDescParams, BackgroundDase
  if self.ShowTabType ~= _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
    self.WidgetBinding.ItemDetailsDisplay_Switch_Item_ActiveIndex = 0
    ShowID = self.NowRecipeData.ResultItemID
    local ItemData = self.ItemComposeSystem:GetItemDataByID(self.NowRecipeData.ResultItemID)
    if nil ~= ItemData then
      ShowNameID = ItemData.Name
      ShowDesc = ItemData.Desc
      ShowDescParams = ItemData.DescParams
      BackgroundDase = ItemData.BackgroundDase
    end
    local ItemCount = self.ItemComposeSystem:GetItemCountByID(ShowID)
    self:UpdataItemDetailsDisplay(self.WidgetBP.UMG_ItemDetails_Display.UMG_MaterialOrConsumables_Icon, ShowID, self.ShowTabType)
    self:SetWidgetLuaBindingLocalizedText("ItemDetails_ItemCount_Text", 1880000136, nil, ItemCount)
    self.WidgetBinding.ItemDetails_BuffEffectDescription_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if ItemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddBuffEffect then
      self.NowBuffEffectID = ItemData.Param
    else
      self.NowBuffEffectID = {}
    end
    self.WidgetBP.UMG_ItemDetails_Display.UniFallView_BuffEffectIy:BP_ResetItems(#self.NowBuffEffectID)
  else
    self.WidgetBinding.ItemDetailsDisplay_Switch_Item_ActiveIndex = 1
    ShowID = self.NowRecipeData.ID
    local SuitData = self.ItemComposeSystem:GetEquipmentSuitDataByID(ShowID)
    if nil ~= SuitData then
      ShowNameID = SuitData.Name
      ShowDesc = SuitData.Dase
    end
    self:UpdataItemDetailsDisplay(self.WidgetBP.UMG_ItemDetails_Display.UMG_EquipDetails_Icon, ShowID, self.ShowTabType)
    self.WidgetBinding.ItemDetails_BuffEffectDescription_Visibility = UE.ESlateVisibility.Collapsed
  end
  self:SetWidgetLuaBindingLocalizedText("ItemDetails_ItemName_Text", ShowNameID)
  if type(ShowDescParams) == "string" and "" ~= ShowDescParams then
    ShowDescParams = _SP.SPUtil.split(ShowDescParams, "#", true)
  end
  if type(ShowDescParams) == "table" and #ShowDescParams > 0 then
    self:SetWidgetLuaBindingLocalizedText("UMG_ItemDetails_Display_SPRich_Desc_Text", ShowDesc, nil, table.unpack(ShowDescParams))
  else
    self:SetWidgetLuaBindingLocalizedText("UMG_ItemDetails_Display_SPRich_Desc_Text", ShowDesc)
  end
  if nil ~= BackgroundDase then
    self.WidgetBinding.UMG_ItemDetails_Display_SPRich_BackgroundDesc_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:SetWidgetLuaBindingLocalizedText("UMG_ItemDetails_Display_SPRich_BackgroundDesc_Text", BackgroundDase)
  else
    self.WidgetBinding.UMG_ItemDetails_Display_SPRich_BackgroundDesc_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_ItemCompose_New:UpdataItemDetailsDisplay(Widget, InID, InType)
  local Rare = 0
  local ItemIconPath = ""
  if InType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
    Rare = _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold
    local SuitData = self.ItemComposeSystem:GetEquipmentSuitDataByID(InID)
    if nil ~= SuitData then
      ItemIconPath = SuitData.Icon
    end
  else
    local ItemData = self.ItemComposeSystem:GetItemDataByID(InID)
    if nil == ItemData then
      return
    end
    ItemIconPath = ItemData.Icon
    Rare = ItemData.Rare
    if InType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Consumables then
      local buffIconPath
      if ItemData.AttrData and ItemData.AttrData.BuffIcon then
        buffIconPath = ItemData.AttrData.BuffIcon
      end
      if Widget.Image_Markers then
        if buffIconPath then
          Widget.Overlay_Markers:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          self.IconLoader:LoadIcon(buffIconPath, self, self.OnLoadItemDetailsDisplaybuff, Widget)
        else
          Widget.Overlay_Markers:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
    end
  end
  local RarePath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Compose_Big, Rare)
  Widget.Fx_Img_circle_BG_01:SetColorAndOpacity(self.RareColors[Rare])
  Widget.Fx_Img_circle_BG_02:SetColorAndOpacity(self.RareColors[Rare])
  Widget.Fx_Img_circle_BG_03:SetColorAndOpacity(self.RareColors[Rare])
  self.IconLoader:LoadIcon(ItemIconPath, self, self.OnLoadItemDetailsDisplayIcon, Widget)
  self.IconLoader:LoadIcon(RarePath, self, self.OnLoadItemDetailsDisplayBG, Widget)
end

function c_UMG_ItemCompose_New:ButtonClickedEvent_CloseWidget()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_ItemCompose_New:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_ItemCompose_New:OnLoadIconItemBuffIcon(Image, index)
  local Widget = self.WidgetBP.UMG_ItemDetails_Display.UniFallView_BuffEffectIy:GetEntryWidgetFromItem(index - 1)
  if Widget then
    Widget.Img_Icon:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_ItemCompose_New:OnLoadItemDetailsDisplayIcon(Image, Widget)
  Widget.Img_Icon:SetBrushFromTexture(Image)
end

function c_UMG_ItemCompose_New:OnLoadItemDetailsDisplayBG(Image, Widget)
  Widget.Img_BG:SetBrushFromTexture(Image)
end

function c_UMG_ItemCompose_New:OnLoadItemDetailsDisplaybuff(Image, Widget)
  Widget.Image_Markers:SetBrushFromTexture(Image)
end

function c_UMG_ItemCompose_New:OnLoadIcon(Image, InIconType, Index)
  if InIconType == IconType.MaterialOtherQualities_Icon then
    self.WidgetBinding["MaterialDisplay_OtherQualities_" .. tostring(Index) .. "_Icon_SetTexture"] = Image
  elseif InIconType == IconType.MaterialOtherQualities_BG then
    self.WidgetBinding["MaterialDisplay_OtherQualities_" .. tostring(Index) .. "_BG_SetTexture"] = Image
  end
end

function c_UMG_ItemCompose_New:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if true == bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
    if 6 == UIInputEvent.NavInputKey then
      self:TrySwitchingMaterialOtherRecipeByOffset(-1)
    elseif 7 == UIInputEvent.NavInputKey then
      self:TrySwitchingMaterialOtherRecipeByOffset(1)
    end
    return true
  end
end

function c_UMG_ItemCompose_New:TrySwitchingMaterialOtherRecipeByOffset(InOffset)
  if not self.OtherRecipeNum or self.OtherRecipeNum <= 1 then
    return
  end
  local Index = math.max(1, math.min(self.OtherRecipeNum, math.floor(self.NowShowOtherQualitiesIndex + InOffset)))
  self:SwitchCurrentDisplayOtherQualitiesByIndex(Index)
end

return c_UMG_ItemCompose_New
