local c_UMG_ItemCompose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local IconType = {MaterialOtherQualities_Icon = 1, MaterialOtherQualities_BG = 2}
local MaxOtherQualitiesNumber = 4
local OtherQualitiesWidgetNameBase = "UMG_MaterialOtherQualities_Item_"

function c_UMG_ItemCompose:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_PageTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tab_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switch_ContentDisplay_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switch_RecipeList_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switch_MaterialDisplay_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    MaterialDisplay_Pointer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaterialDisplay_ItemCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaterialDisplay_OtherQualities_1_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_1_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_1_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_2_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_2_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_2_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_3_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_3_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_3_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_4_BG_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_4_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MaterialDisplay_OtherQualities_4_Icon_SetTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MaterialDisplay_OtherQualities_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemDetails_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDetails_ItemCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_MaterialChoiceDisplay_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_Btn_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CompositeOptions_SynthesizedType_Switcher_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CompositeOptions_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CompositeOptions_UnableSynthesizeTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_TipsBGColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CompositeOptions_CompositeLimitCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_LimitCount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CompositeOptions_AddButton_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CompositeOptions_ExchangeCount_MaxValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_ExchangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    CompositeOptions_ExchangeCount_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    CompositeOptions_ExchangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    CompositeOptions_ExchangeCount_MinValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_ReduceButton_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CompositeOptions_ComposeNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_CompositeNumSelected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CompositeOptions_MaterialChoiceDisplay_Switch_ActiveIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CompositeOptions_Btn_Function_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_BtnCompose_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CompositeOptions_MaxButton_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CompositeOptions_Btn_Compose_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    MaterialDisplay_RhTxt_Number_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ItemDetails_Display_SPRich_BackgroundDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ItemDetails_Display_SPRich_BackgroundDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ItemDetails_Display_SPRich_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CompositeOptions_Switch_HandleKey_Reduce_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_CompositeOptions_Switch_HandleKey_Add_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Material_Display_HandleKey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BindHandler = {}
  self.ImgHandler = {}
  self.Angle = self.WidgetBP.UMG_Material_Display.Angle:ToTable()
  self.TxtBG_Color = self.WidgetBP.UMG_CompositeOptions.TxtBG_Color:ToTable()
  self.RareColors = self.WidgetBP.RareColors:ToTable()
  self.ItemComposeSystem = self:GetSubModuleSystem("ItemCompose")
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_ItemCompose")
  self:RegisterTopTabController()
  self:BindMaterialsUniFallViewEvent()
  self:BindEquipsUniFallView()
  self:BindConsumablesUniFallView()
  self:BindEquipsPartsUniFallView()
  self:BindSelectionPartButton()
  self:BindBuffEffectIyUniFallView()
  self.ItemComposeSystem:BindOnConsumableMaterialUpdate(self, self.UpdateConsumptionDisplay)
  self.ItemComposeSystem:BindOnComposeResultNotify(self, self.OnComposeResultNotify)
  self.ItemComposeSystem:BindOnUpdateNowDisplay(self, self.UpdateNowDisplayContent)
  self:BindHandleOperation()
  self.BindValueChangeID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_CompositeOptions.Slider_ExchangeCountShow.OnValueChanged, self, self.BindEvent_ExchangeCountShow_OnValueChanged)
end

function c_UMG_ItemCompose:OnUnInitialize()
  self:UnRegisterTopTabController()
  self:UnBindMaterialsUniFallViewEvent()
  self:UnBindEquipsUniFallView()
  self:UnBindConsumablesUniFallView()
  self:UnBindEquipsPartsUniFallView()
  self:UnBindSelectionPartButton()
  self:UnBindBuffEffectIyUniFallView()
  self:UnBindHandleOperation()
  self.ItemComposeSystem:UnBindOnConsumableMaterialUpdate()
  self.ItemComposeSystem:UnBindOnComposeResultNotify()
  self.ItemComposeSystem:UnBindOnUpdateNowDisplay()
  for i, v in ipairs(self.ImgHandler) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ImgHandler = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.BindValueChangeID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindValueChangeID)
    self.BindValueChangeID = nil
  end
end

function c_UMG_ItemCompose:OnShow()
  self:AddCurrencyList()
  self:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnUnhovered()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_ItemCompose:OnHidden()
  self:RemoveCurrencyList()
  self:UnBindQuickTick()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_ItemCompose:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self:SetWidgetLuaBindingValue("UMG_CompositeOptions_Switch_HandleKey_Reduce_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("UMG_CompositeOptions_Switch_HandleKey_Add_ActiveWidgetIndex", 1)
    self:SetWidgetLuaBindingValue("UMG_Material_Display_HandleKey_Visibility", self.WidgetBinding.MaterialDisplay_Pointer_Visibility ~= UE.ESlateVisibility.Collapsed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", "")
  else
    self:SetWidgetLuaBindingValue("UMG_CompositeOptions_Switch_HandleKey_Reduce_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_CompositeOptions_Switch_HandleKey_Add_ActiveWidgetIndex", 0)
    self:SetWidgetLuaBindingValue("UMG_Material_Display_HandleKey_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ItemCompose:AddCurrencyList()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    self.CurrencyListCreateHandle = PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnCurrencyListCreated)
    PopupModule:OnCreateCurrencyWidget(self.WidgetName)
  end
end

function c_UMG_ItemCompose:RemoveCurrencyList()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule and self.CurrencyListCreateHandle then
    PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyListCreateHandle)
    PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
    self.CurrencyListCreateHandle = nil
    self.Controller_CurrencyList = nil
  end
end

function c_UMG_ItemCompose:OnCurrencyListCreated()
  if self.Controller_CurrencyList then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  self.Controller_CurrencyList = PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  if not self.Controller_CurrencyList then
    return
  end
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, self.Controller_CurrencyList.WidgetBP, self.Controller_CurrencyList.ControllerID)
  PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  local Currency = {
    {
      currencyType = _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins,
      isShowAdd = false,
      luaObject = self,
      Callback = self.OnClickCurrency
    }
  }
  self.Controller_CurrencyList:OnShowListCurrencyWithCallback(Currency)
end

function c_UMG_ItemCompose:OnClickCurrency()
  local args = {
    ItemListIds = {
      _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
    },
    CurClickIndex = 1
  }
  local Popup = self:GetOtherSubModule("Popup")
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_ItemCompose:RegisterTopTabController()
  local TopTab
  TopTab = self.WidgetBP.UMG_Tab_PC
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.TopTabController = PlatformUIModule:GetWidgetController("GeneralToolbar", TopTab)
    self.TopTabController:BindEventOnTabSelected(self, self.OnTopTabSelected)
  end
  local TabList = {}
  self.TabsData = self.ItemComposeSystem:GetItemComposeTabs()
  for Key, Value in pairs(self.TabsData) do
    TabList[#TabList + 1] = Value.Icon
  end
  self.TopTabController:SetTabIconList(TabList)
end

function c_UMG_ItemCompose:UnRegisterTopTabController()
  if self.TopTabController then
    self.TopTabController:Release()
  end
end

function c_UMG_ItemCompose:SetTopBarVisibility(InVisibility)
  self.WidgetBinding.Tab_PC_Visibility = InVisibility
end

function c_UMG_ItemCompose:BindMaterialsUniFallViewEvent()
  self:UnBindMaterialsUniFallViewEvent()
  self.BindHandler.UniFallView_Materials.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Materials.BP_OnEntryInitialized, self, self.OnMaterialsItemInitialized)
  self.BindHandler.UniFallView_Materials.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Materials.BP_OnEntryReleased, self, self.OnMaterialsItemReleased)
  self.BindHandler.UniFallView_Materials.Finished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Materials.BP_OnListInitFinished, self, self.OnMaterialsListInitFinished)
end

function c_UMG_ItemCompose:UnBindMaterialsUniFallViewEvent()
  if self.BindHandler.UniFallView_Materials then
    if self.BindHandler.UniFallView_Materials.Bind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Materials.Bind)
    end
    if self.BindHandler.UniFallView_Materials.UnBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Materials.UnBind)
    end
    if self.BindHandler.UniFallView_Materials.Finished then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Materials.Finished)
    end
    for key, value in pairs(self.BindHandler.UniFallView_Materials.Item) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.BindHandler.UniFallView_Materials = {}
  self.BindHandler.UniFallView_Materials.Item = {}
end

function c_UMG_ItemCompose:OnMaterialsItemInitialized(DeleID, Index, Widget)
  self:OnMaterialsItemReleased(DeleID, Index, Widget)
  local HandlerIndex = Index * 5
  Index = Index + 1
  self.BindHandler.UniFallView_Materials.Item[HandlerIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon_Mid_2K.Button_OnSele.OnClicked, self, self.OnClickedMaterialItem, Index)
  self.BindHandler.UniFallView_Materials.Item[HandlerIndex + 2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon_Mid_2K.Button_OnSele.OnReleased, self, self.OnReleasedMaterialItem, Widget)
  self.BindHandler.UniFallView_Materials.Item[HandlerIndex + 3] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon_Mid_2K.Button_OnSele.OnHovered, self, self.OnHoveredMaterialItem, Index, Widget)
  self.BindHandler.UniFallView_Materials.Item[HandlerIndex + 4] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon_Mid_2K.Button_OnSele.OnUnhovered, self, self.OnUnHoveredMaterialItem, Index, Widget)
  self.BindHandler.UniFallView_Materials.Item[HandlerIndex + 5] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon_Mid_2K.Button_OnSele.OnPressed, self, self.OnPressedMaterialItem, Widget)
  Widget.UMG_ItemIcon_Mid_2K.Box_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpadataMaterialsItem(Index, Widget)
  if Index == self.NowRecipeIndex then
    Widget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetRenderOpacity(1)
  else
    Widget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetRenderOpacity(0)
  end
  _SP.UIManager:SetNavigationContextId(Widget.UMG_ItemIcon_Mid_2K, 1)
end

function c_UMG_ItemCompose:OnMaterialsItemReleased(DeleID, Index, Widget)
  local HandlerIndex = Index * 5
  for i = 1, 5 do
    if self.BindHandler.UniFallView_Materials.Item[HandlerIndex + i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Materials.Item[HandlerIndex + i])
      self.BindHandler.UniFallView_Materials.Item[HandlerIndex + i] = nil
    end
  end
end

function c_UMG_ItemCompose:OnMaterialsListInitFinished()
  _SP.Logger.LogFormat("c_UMG_ItemCompose:OnMaterialsListInitFinished called. NowRecipeIndex=%s", tostring(self.NowRecipeIndex))
end

function c_UMG_ItemCompose:BindEquipsUniFallView()
  self:UnBindEquipsUniFallView()
  self.BindHandler.UniFallView_Equip.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Equip.BP_OnEntryInitialized, self, self.OnEquipsItemInitialized)
  self.BindHandler.UniFallView_Equip.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Equip.BP_OnEntryReleased, self, self.OnEquipsItemReleased)
  self.BindHandler.UniFallView_Equip.Finished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Equip.BP_OnListInitFinished, self, self.OnEquipsItemListInitFinished)
end

function c_UMG_ItemCompose:UnBindEquipsUniFallView()
  if self.BindHandler.UniFallView_Equip then
    if self.BindHandler.UniFallView_Equip.Bind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Equip.Bind)
    end
    if self.BindHandler.UniFallView_Equip.UnBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Equip.UnBind)
    end
    if self.BindHandler.UniFallView_Equip.Finished then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Equip.Finished)
    end
    for key, value in pairs(self.BindHandler.UniFallView_Equip.Item) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.BindHandler.UniFallView_Equip = {}
  self.BindHandler.UniFallView_Equip.Item = {}
end

function c_UMG_ItemCompose:OnEquipsItemInitialized(deleID, index, Widget)
  self:OnEquipsItemReleased(deleID, index, Widget)
  self.BindHandler.UniFallView_Equip.Item[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnPressed, self, self.OnPressedPressedEquipsItem, index, Widget)
  index = index + 1
  self:UpdataEquipsItem(index, Widget)
end

function c_UMG_ItemCompose:OnEquipsItemReleased(deleID, index, Widget)
  if self.BindHandler.UniFallView_Equip.Item[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Equip.Item[index])
    self.BindHandler.UniFallView_Equip.Item[index] = nil
  end
end

function c_UMG_ItemCompose:OnEquipsItemListInitFinished()
end

function c_UMG_ItemCompose:BindBuffEffectIyUniFallView()
  self:UnBindBuffEffectIyUniFallView()
  self.BindHandler.UniFallView_BuffEffectIy.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_ItemDetails_Display.UniFallView_BuffEffectIy.BP_OnEntryInitialized, self, self.OnBuffEffectItemInitialized)
end

function c_UMG_ItemCompose:UnBindBuffEffectIyUniFallView()
  if self.BindHandler.UniFallView_BuffEffectIy and self.BindHandler.UniFallView_BuffEffectIy.Bind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_BuffEffectIy.Bind)
  end
  self.BindHandler.UniFallView_BuffEffectIy = {}
end

function c_UMG_ItemCompose:OnBuffEffectItemInitialized(deleID, index, Widget)
  index = index + 1
  local BuffEffectID = self.NowBuffEffectID[index]
  local ItemEffect = self.ItemComposeSystem:GetItemEffectByID(BuffEffectID)
  if ItemEffect then
    local EffectType = self.ItemComposeSystem:GetItemEffectTypeDataByID(ItemEffect.TypeID)
    if EffectType then
      self.IconLoader:LoadIcon(EffectType.BuffIcon, self, self.OnLoadIconItemBuffIcon, index)
    end
    local Text = ""
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local DescParams = type(ItemEffect.DescParams) == "table" and ItemEffect.DescParams or {}
    for Key, textID in ipairs(ItemEffect.Desc) do
      local DescText = ItemTableReader and ItemTableReader:FormatItemEffectDescription(textID, DescParams[Key]) or self:GetTextUseID(textID)
      Text = Text .. (DescText or "")
    end
    Widget.RhTxt_Desc_Title:SetText(Text)
  end
end

function c_UMG_ItemCompose:BindConsumablesUniFallView()
  self:UnBindConsumablesUniFallView()
  self.BindHandler.UniFallView_Consumables.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_Consumables.BP_OnEntryInitialized, self, self.OnConsumablesItemInitialized)
  self.BindHandler.UniFallView_Consumables.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_Consumables.BP_OnEntryReleased, self, self.OnConsumablesItemReleased)
end

function c_UMG_ItemCompose:UnBindConsumablesUniFallView()
  if self.BindHandler.UniFallView_Consumables then
    if self.BindHandler.UniFallView_Consumables.Bind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Consumables.Bind)
    end
    if self.BindHandler.UniFallView_Consumables.UnBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Consumables.UnBind)
    end
    for key, value in pairs(self.BindHandler.UniFallView_Consumables.Item) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.BindHandler.UniFallView_Consumables = {}
  self.BindHandler.UniFallView_Consumables.Item = {}
end

function c_UMG_ItemCompose:OnConsumablesItemInitialized(deleID, Index, Widget)
  self:OnConsumablesItemReleased(deleID, Index, Widget)
  local HandlerIndex = Index * 11
  Index = Index + 1
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon.Button_OnSele.OnPressed, self, self.OnPressedConsumeMaterialItem, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon.Button_OnSele.OnReleased, self, self.OnReleasedConsumeMaterialItem, Index, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 3] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon.Button_OnSele.OnHovered, self, self.OnHoveredConsumeMaterialItem, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 4] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon.Button_OnSele.OnUnhovered, self, self.OnUnHoveredConsumeMaterialItem, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 5] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedSwitchConsumeMaterialItem, Index, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 6] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Add.OnPressed, self, self.OnPressedAddConsumeMaterialItem, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 7] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Add.OnReleased, self, self.OnReleasedAddConsumeMaterialItem, Index, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 8] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Add.OnHovered, self, self.OnHoveredAddConsumeMaterialItem, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 9] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Add.OnUnhovered, self, self.OnUnHoveredAddConsumeMaterialItem, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 10] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon.Button_OnSele.OnClicked, self, self.OnClickedConsumeMaterialItem, Index, Widget)
  self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + 11] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Add.OnClicked, self, self.OnClickedAddConsumeMaterialItem, Index, Widget)
  self:UpdataConsumablesItemShow(Index, Widget)
end

function c_UMG_ItemCompose:OnConsumablesItemReleased(deleID, Index, Widget)
  local HandlerIndex = Index * 11
  for i = 1, 11 do
    if self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + i])
      self.BindHandler.UniFallView_Consumables.Item[HandlerIndex + i] = nil
    end
  end
end

function c_UMG_ItemCompose:BindEquipsPartsUniFallView()
  self:UnBindEquipsPartsUniFallView()
  self.BindHandler.UniFallView_EquipsParts.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_EquipsParts.BP_OnEntryInitialized, self, self.OnEquipsPartsInitialized)
  self.BindHandler.UniFallView_EquipsParts.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_EquipsParts.BP_OnEntryReleased, self, self.OnEquipsPartsReleased)
end

function c_UMG_ItemCompose:UnBindEquipsPartsUniFallView()
  if self.BindHandler.UniFallView_EquipsParts then
    if self.BindHandler.UniFallView_EquipsParts.Bind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_EquipsParts.Bind)
    end
    if self.BindHandler.UniFallView_EquipsParts.UnBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_EquipsParts.UnBind)
    end
    for key, value in pairs(self.BindHandler.UniFallView_EquipsParts.Item) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.BindHandler.UniFallView_EquipsParts = {}
  self.BindHandler.UniFallView_EquipsParts.Item = {}
end

function c_UMG_ItemCompose:OnEquipsPartsInitialized(deleID, index, Widget)
  self:OnEquipsPartsReleased(deleID, index, Widget)
  self.BindHandler.UniFallView_EquipsParts.Item[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnEquipsPartsItemClicked, index)
  self:UpdataEquipsPartsItemShow(index, Widget)
end

function c_UMG_ItemCompose:OnEquipsPartsReleased(deleID, index, Widget)
  if self.BindHandler.UniFallView_EquipsParts.Item[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.UniFallView_EquipsParts.Item[index])
  end
end

function c_UMG_ItemCompose:BindSelectionPartButton()
  self:UnBindSelectionPartButton()
  self.BindHandler.UMG_SuitPartDisplay.Item[1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_SuitPartDisplay.UMG_SuitPart_1.Btn_ClickArea.OnReleased, self, self.OnReleasedSelectionPartButton, 1)
  self.BindHandler.UMG_SuitPartDisplay.Item[2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_SuitPartDisplay.UMG_SuitPart_2.Btn_ClickArea.OnReleased, self, self.OnReleasedSelectionPartButton, 2)
  self.BindHandler.UMG_SuitPartDisplay.Item[3] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_SuitPartDisplay.UMG_SuitPart_3.Btn_ClickArea.OnReleased, self, self.OnReleasedSelectionPartButton, 3)
  self.BindHandler.UMG_SuitPartDisplay.Item[4] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_SuitPartDisplay.UMG_SuitPart_4.Btn_ClickArea.OnReleased, self, self.OnReleasedSelectionPartButton, 4)
end

function c_UMG_ItemCompose:UnBindSelectionPartButton()
  if self.BindHandler.UMG_SuitPartDisplay then
    for key, value in pairs(self.BindHandler.UMG_SuitPartDisplay.Item) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.BindHandler.UMG_SuitPartDisplay = {}
  self.BindHandler.UMG_SuitPartDisplay.Item = {}
end

function c_UMG_ItemCompose:OnReleasedSelectionPartButton(deleID, index)
  self:SwitchSelectionPart(index)
end

function c_UMG_ItemCompose:OnClickedMaterialItem(DeleID, Index)
  _SP.Logger.LogFormat("c_UMG_ItemCompose:OnClickedMaterialItem called. NowRecipeIndex(before)=%s, Index=%s, DeleID=%s", tostring(self.NowRecipeIndex), tostring(Index), tostring(DeleID))
  if Index == self.NowRecipeIndex then
    return
  end
  self:SwitchMaterialSelectedByIndex(Index)
  self:SwitchTargetMaterialByIndex(Index)
  self.WidgetBP.UniFallView_Materials:BP_SetSelectedItem(Index - 1)
  _SP.Logger.LogFormat("c_UMG_ItemCompose:OnClickedMaterialItem BP_SetSelectedItem called. NowRecipeIndex=%s, Index=%s", tostring(self.NowRecipeIndex), tostring(Index - 1))
end

function c_UMG_ItemCompose:OnHoveredMaterialItem(DeleID, Index, Widget)
  if Index == self.NowRecipeIndex then
    return
  end
  Widget.UMG_ItemIcon_Mid_2K:PlayAnimation(Widget.UMG_ItemIcon_Mid_2K.Mid2k_Hover, 0, 1, 0, 1, false)
end

function c_UMG_ItemCompose:OnUnHoveredMaterialItem(DeleID, Index, Widget)
  if Index == self.NowRecipeIndex then
    return
  end
  Widget.UMG_ItemIcon_Mid_2K:PlayAnimation(Widget.UMG_ItemIcon_Mid_2K.Mid2k_Hover, 0, 1, 1, 1, false)
end

function c_UMG_ItemCompose:OnHoveredConsumeMaterialItem(DeleID, Widget)
  Widget:PlayAnimation(Widget.UMG_ItemIcon.Small2K_Hover, 0, 1, 0, 1, false)
end

function c_UMG_ItemCompose:OnUnHoveredConsumeMaterialItem(DeleID, Widget)
  Widget:PlayAnimation(Widget.UMG_ItemIcon.Small2K_Hover, 0, 1, 1, 1, false)
end

function c_UMG_ItemCompose:OnHoveredAddConsumeMaterialItem(deleID, Widget)
  Widget:PlayAnimation(Widget.ClickHover, 0, 1, 0, 1, false)
end

function c_UMG_ItemCompose:OnUnHoveredAddConsumeMaterialItem(deleID, Widget)
  Widget:PlayAnimation(Widget.ClickHover, 0, 1, 1, 1, false)
end

function c_UMG_ItemCompose:OnPressedConsumeMaterialItem(deleID, Widget)
  Widget:PlayAnimation(Widget.UMG_ItemIcon.Small2K_Click, 0, 1, 0, 1, false)
end

function c_UMG_ItemCompose:OnPressedAddConsumeMaterialItem(deleID, Widget)
  Widget:PlayAnimation(Widget.ClickPressed, 0, 1, 0, 1, false)
end

function c_UMG_ItemCompose:UpadataMaterialsItem(Index, Widget)
  if not Widget then
    Widget = self.WidgetBP.UniFallView_Materials:GetEntryWidgetFromItem(Index - 1)
    if not Widget then
      return
    end
  end
  local args = {
    bShowMarkers = self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Consumables,
    bShowItemNum = true,
    bShowSatiety = false
  }
  self.ImgHandler[Index] = _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget.UMG_ItemIcon_Mid_2K, self.RecipeList[Index].ResultItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, args)
  if 0 == self.ItemComposeSystem:GetItemCountByID(self.RecipeList[Index].ResultItemID) then
    Widget.UMG_ItemIcon_Mid_2K.TextBlock_ItemNum:SetText("0")
  end
  local CompositeState = self.ItemComposeSystem:CompositeStateConvert(self.RecipeList[Index].CompositeState)
  Widget.SizeBox_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  if CompositeState == self.ItemComposeSystem.SubModuleConfig.ECompositeSimpleState.CanSynthesized then
    Widget.Img_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Img_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if CompositeState == self.ItemComposeSystem.SubModuleConfig.ECompositeSimpleState.UnLocked then
      Widget.Img_Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Img_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local Max_Count, Now_Count = self.ItemComposeSystem:GetLimitCount(self.RecipeList[Index].LimitGroupID)
  if self.RecipeList[Index].LimitGroupID and 0 ~= Max_Count then
    Widget.SizeBox_Currency:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local NumberText = string.format("%d", Now_Count) .. "/" .. string.format("%d", Max_Count)
    Widget.RichTxtSynthesizedCost:SetText(NumberText)
  else
    Widget.SizeBox_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ItemCompose:OnReleasedMaterialItem(DeleID, Widget)
  if Widget and Widget.UMG_ItemIcon_Mid_2K then
    Widget.UMG_ItemIcon_Mid_2K:PlayAnimation(Widget.UMG_ItemIcon_Mid_2K.Mid2K_Click, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_ItemCompose:OnPressedMaterialItem(DeleID, Widget)
  if Widget and Widget.UMG_ItemIcon_Mid_2K then
    Widget.UMG_ItemIcon_Mid_2K:PlayAnimation(Widget.UMG_ItemIcon_Mid_2K.Mid2K_Click)
  end
end

function c_UMG_ItemCompose:SwitchMaterialSelectedByIndex(index, immediately)
  if self.NowRecipeIndex then
    local Widget = self.WidgetBP.UniFallView_Materials:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
    if Widget then
      Widget.UMG_ItemIcon_Mid_2K:StopAnimation(Widget.UMG_ItemIcon_Mid_2K.Mid2K_Select)
      if not immediately then
        Widget.UMG_ItemIcon_Mid_2K:PlayAnimation(Widget.UMG_ItemIcon_Mid_2K.Mid2K_UnSelect, 0, 1, 0, 1, false)
      else
        Widget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetRenderOpacity(0)
      end
    end
  end
  self.NowRecipeIndex = index
  _SP.Logger.LogFormat("c_UMG_ItemCompose:SwitchMaterialSelectedByIndex set NowRecipeIndex=%s", tostring(self.NowRecipeIndex))
  local Widget = self.WidgetBP.UniFallView_Materials:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
  if Widget then
    Widget.UMG_ItemIcon_Mid_2K:StopAnimation(Widget.UMG_ItemIcon_Mid_2K.Mid2K_UnSelect)
    if not immediately then
      Widget.UMG_ItemIcon_Mid_2K:PlayAnimation(Widget.UMG_ItemIcon_Mid_2K.Mid2K_Select, 0, 1, 0, 1, false)
    else
      Widget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetRenderOpacity(1)
    end
  end
end

function c_UMG_ItemCompose:UpdataEquipsItem(index, Widget)
  if not Widget then
    Widget = self.WidgetBP.UniFallView_Equip:GetEntryWidgetFromItem(index - 1)
    if not Widget then
      return
    end
  end
  local SuitData = self.ItemComposeSystem:GetEquipmentSuitDataByID(self.RecipeList[index].ID)
  self.IconLoader:LoadIcon(SuitData.Icon, self, self.OnLoadEquipsItemIcon, index)
  local Max_Count, Now_Count = self.ItemComposeSystem:GetLimitCount(self.RecipeList[index].LimitGroupID)
  if self.RecipeList[index].LimitGroupID and 0 ~= Max_Count then
    Widget.SizeBox_Currency:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local NumberText = string.format("%d", Now_Count) .. "/" .. string.format("%d", Max_Count)
    Widget.RichTxtSynthesizedCost:SetText(NumberText)
  else
    Widget.SizeBox_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ItemCompose:OnPressedPressedEquipsItem(index, Widget)
  if self.NowRecipeIndex then
    local OldWidget = self.WidgetBP.UniFallView_Equip:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
    if OldWidget then
      OldWidget.UMG_ItemIcon_Mid_2K:PlayAnimation(OldWidget.Select, 0, 1, 1, 1, false)
    end
  end
  Widget.UMG_ItemIcon_Mid_2K:PlayAnimation(Widget.Select, 0, 1, 0, 1, false)
  self:SwitchTargetMaterialByIndex(index, self.NowPartIndex)
end

function c_UMG_ItemCompose:OnClickedSwitchConsumeMaterialItem(deleID, Index)
  local ConsumptionData = self.ConsumptionList[Index]
  if -1 ~= ConsumptionData.ItemID then
    self.ItemComposeSystem:OpenMaterialSelection(ConsumptionData.ChoiceListID)
  end
end

function c_UMG_ItemCompose:OnReleasedConsumeMaterialItem(deleID, Index, Widget)
  if Widget then
    Widget:PlayAnimation(Widget.UMG_ItemIcon.Small2K_Click, 0, 1, UE.EUMGSequencePlayMode.Reverse, 1, false)
  end
end

function c_UMG_ItemCompose:OnClickedConsumeMaterialItem(deleID, Index, Widget)
  if self.ConsumptionList then
    if self.ConsumptionList[Index].ChoiceListID then
      if self.IsCanSynthesized then
        local ConsumptionData = self.ConsumptionList[Index]
        self.ItemComposeSystem:OpenMaterialSelection(ConsumptionData.ChoiceListID)
      end
    else
      self:OpenFloatingWindow(Index)
    end
  end
end

function c_UMG_ItemCompose:OnReleasedAddConsumeMaterialItem(deleID, Index, Widget)
  Widget:PlayAnimation(Widget.ClickPressed, 0, 1, UE.EUMGSequencePlayMode.Reverse, 1, false)
end

function c_UMG_ItemCompose:OnClickedAddConsumeMaterialItem(deleID, Index, Widget)
  if 0 ~= self.WidgetBinding.CompositeOptions_MaterialChoiceDisplay_Switch_ActiveIndex then
    _SP.Logger.LogWarn("c_UMG_ItemCompose OnClickedAddConsumeMaterialItem \229\189\147\229\137\141\230\157\144\230\150\153\233\128\137\230\139\169\231\149\140\233\157\162\233\157\158\230\182\136\232\128\151\229\147\129\229\144\136\230\136\144\239\188\129\239\188\129\239\188\129")
    return
  end
  local ConsumptionData = self.ConsumptionList[Index]
  self.ItemComposeSystem:OpenMaterialSelection(ConsumptionData.ChoiceListID)
end

function c_UMG_ItemCompose:OpenFloatingWindow(Index)
  local RewardIdList = {}
  local CurClickIndex = Index
  for i, v in ipairs(self.ConsumptionList) do
    if -1 ~= v.ItemID then
      RewardIdList[#RewardIdList + 1] = tonumber(v.ItemID)
    elseif i <= Index then
      CurClickIndex = CurClickIndex - 1
    end
  end
  local args = {ItemListIds = RewardIdList, CurClickIndex = CurClickIndex}
  local Popup = self:GetOtherSubModule("Popup")
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_ItemCompose:UpdataConsumablesAllItem()
  local ItemsNum = self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_Consumables:GetListItems()
  ItemsNum = math.min(ItemsNum, #self.ConsumptionList)
  for i = 1, ItemsNum do
    self:UpdataConsumablesItemShow(i)
  end
end

function c_UMG_ItemCompose:UpdataConsumablesItemShow(Index, Widget)
  if not Widget then
    Widget = self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_Consumables:GetEntryWidgetFromItem(Index - 1)
    if not Widget then
      return
    end
  end
  local ConsumptionData = self.ConsumptionList[Index]
  Widget.SizeBox_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  if -1 == ConsumptionData.ItemID then
    Widget.UMG_ItemIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.SizeBox_SwitchType:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Overly_Add:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Overly_Add:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_Add_Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.UMG_ItemIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if ConsumptionData.ChoiceListID then
      Widget.SizeBox_SwitchType:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.SizeBox_SwitchType:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local args = {
      bShowMarkers = false,
      bShowItemNum = true,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget.UMG_ItemIcon, ConsumptionData.ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini, args)
    local SynthesisCount = ConsumptionData.Count * (0 == self.SynthesisCount and 1 or self.SynthesisCount)
    local ItemCount = self.ItemComposeSystem:GetItemCountByID(ConsumptionData.ItemID)
    local ShowText
    if SynthesisCount > ItemCount then
      ShowText = "<S_Red20>" .. string.format("%d", ItemCount) .. "</>/" .. string.format("%d", SynthesisCount)
    else
      ShowText = string.format("%d", ItemCount) .. "/" .. string.format("%d", SynthesisCount)
    end
    Widget.UMG_ItemIcon.TextBlock_ItemNum:SetText(ShowText)
  end
end

function c_UMG_ItemCompose:UpdataEquipsPartsItemShow(index, Widget)
  if not Widget then
    Widget = self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_EquipsParts:GetEntryWidgetFromItem(index - 1)
    if not Widget then
      return
    end
  end
  self:UpdataSuitPartItem(Widget, self.NowRecipeData.List[index], self.NowGroup, index)
end

function c_UMG_ItemCompose:OnEquipsPartsItemClicked(DeleID, Index)
  self:SwitchingEquipmentProduction(Index)
end

function c_UMG_ItemCompose:SwitchingEquipmentProduction(InIndex)
  self.IsEquipCompose = true
  self:EquipmentProduction(UE.ESlateVisibility.Collapsed)
  self.WidgetBinding.Switch_RecipeList_ActiveIndex = 2
  self:SetEquipmentProductionList(InIndex)
end

function c_UMG_ItemCompose:ReturnToEquipmentSelection()
  self.IsEquipCompose = false
  self:EquipmentProduction(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBinding.Switch_RecipeList_ActiveIndex = 1
  self:SwitchEquipListByType(self.BaseGroupIndex)
end

function c_UMG_ItemCompose:SetEquipmentProductionList(InIndex)
  for index = 1, 4 do
    local Widget = self.UMG_SuitPartDisplay["UMG_SuitPart_" .. string.format("%d", index)]
    if index <= #self.NowRecipeData.List then
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self:UpdataSuitPartItem(Widget, self.NowRecipeData.List[index], self.NowGroup)
    else
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self:SwitchSelectionPart(InIndex)
end

function c_UMG_ItemCompose:SwitchSelectionPart(InPartIndex)
  local Widget
  if self.NowPartIndex then
    Widget = self.UMG_SuitPartDisplay["UMG_SuitPart_" .. string.format("%d", self.NowPartIndex)]
    Widget:PlayAnimation(Widget.Select, 0, 1, 1, 1, false)
  end
  if InPartIndex then
    Widget = self.UMG_SuitPartDisplay["UMG_SuitPart_" .. string.format("%d", InPartIndex)]
    Widget:PlayAnimation(Widget.Select, 0, 1, 0, 1, false)
  end
  self:SwitchTargetMaterialByIndex(self.NowRecipeIndex, InPartIndex)
end

function c_UMG_ItemCompose:JumpToSpecifyTabOrItem(TabType, InRecipeList, InBaseIndex, InGroupIndex)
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
  _SP.Logger.LogFormat("c_UMG_ItemCompose:JumpToSpecifyTabOrItem set NowRecipeIndex=%s", tostring(self.NowRecipeIndex))
  self.BaseGroupIndex = InGroupIndex or _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA
  self.NotGetData = true
  self.TopTabController:SelectTabByIndex(TabIndex)
end

function c_UMG_ItemCompose:OnTopTabSelected(TabIndex)
  if self.NowRecipeIndex and self.ShowTabType then
    local OldWidget
    if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
      OldWidget = self.WidgetBP.UniFallView_Equip:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
    else
      OldWidget = self.WidgetBP.UniFallView_Materials:GetEntryWidgetFromItem(self.NowRecipeIndex - 1)
    end
    if OldWidget then
      OldWidget.UMG_ItemIcon_Mid_2K:PlayAnimation(OldWidget.UMG_ItemIcon_Mid_2K.Mid2K_UnSelect, 0, 1, 0, 1, false)
    end
  end
  self:SetWidgetLuaBindingLocalizedText("Text_PageTitle", self.TabsData[TabIndex].Name)
  self.NowPartIndex = nil
  if not self.NotGetData then
    self.ShowTabType = self.TabsData[TabIndex].ID
    self.NowRecipeIndex = 1
    _SP.Logger.LogFormat("c_UMG_ItemCompose:OnTopTabSelected set NowRecipeIndex=%s", tostring(self.NowRecipeIndex))
    self.BaseGroupIndex = _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA
    self.RecipeList = self.ItemComposeSystem:GetRecipeListByIndex(self.ShowTabType, self.BaseGroupIndex)
  end
  if #self.RecipeList > 0 then
    self.WidgetBinding.Switch_ContentDisplay_ActiveIndex = 0
    if self.ShowTabType ~= _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
      if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Consumables then
        self.WidgetBinding.SwitcherWidget_Display_ActiveWidgetIndex = 1
      else
        self.WidgetBinding.SwitcherWidget_Display_ActiveWidgetIndex = 0
      end
      self.WidgetBinding.Switch_RecipeList_ActiveIndex = 0
      self.WidgetBP.UniFallView_Materials:BP_ResetItems(#self.RecipeList or 0)
      self:SwitchTargetMaterialByIndex(self.NowRecipeIndex)
      self.WidgetBP.UniFallView_Materials:BP_SetSelectedItem(0)
      _SP.Logger.LogFormat("c_UMG_ItemCompose:OnTopTabSelected BP_SetSelectedItem called. NowRecipeIndex=%s, Index=%s", tostring(self.NowRecipeIndex), tostring(0))
    else
    end
  else
    self.WidgetBinding.Switch_ContentDisplay_ActiveIndex = 1
  end
  self.NotGetData = false
end

function c_UMG_ItemCompose:SwitchEquipListByType(InGroup)
  self.NowGroup = InGroup
  if self.NowGroup == _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA then
    self.WidgetBP.Btn_Suit_1:SetSelect(true)
    self.WidgetBP.Btn_Suit_2:SetSelect(false)
  else
    self.WidgetBP.Btn_Suit_1:SetSelect(false)
    self.WidgetBP.Btn_Suit_2:SetSelect(true)
  end
  if not self.NotGetData then
    self.NowRecipeIndex = 1
    self.RecipeList = self.ItemComposeSystem:GetRecipeListByIndex(self.ShowTabType, self.NowGroup)
  end
  self:SwitchTargetMaterialByIndex(self.NowRecipeIndex)
  self.WidgetBP.UniFallView_Equip:BP_ResetItems(#self.RecipeList)
end

function c_UMG_ItemCompose:SwitchTargetMaterialByIndex(Index, PartIndex)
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
    self:UpdateMaterialDisplay()
  else
    self:UpdateComposeItemDisplay()
  end
  local ConsumptionList = {}
  ConsumptionList, self.CanSelect = self.ItemComposeSystem:GetConsumptionListByRecipeID(RecipeID)
  self.BtnIsReset = nil
  self:UpdateConsumptionDisplay(ConsumptionList, false)
end

function c_UMG_ItemCompose:OnComposeResultNotify()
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

function c_UMG_ItemCompose:ComposeAnimPlayEnd()
  self:UpdateNowDisplayContent()
  self.ItemComposeSystem:OnComposeComplete()
end

function c_UMG_ItemCompose:UpdateNowDisplayContent()
  local _, RecipeList, BaseIndex, _ = self.ItemComposeSystem:QueryFormulaLabelDataByRecipeID(self.NowRecipeData.ID)
  self:UpdataDisplayContent(RecipeList, BaseIndex)
end

function c_UMG_ItemCompose:UpdataDisplayContent(InRecipeList, InBaseIndex)
  self.RecipeList = InRecipeList
  local NewRecipeCount = #self.RecipeList
  local Count = 0
  if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
    Count = self.WidgetBP.UniFallView_Equip:GetListItems()
  else
    Count = self.WidgetBP.UniFallView_Materials:GetListItems()
  end
  if Count ~= NewRecipeCount then
    self.NowRecipeIndex = InBaseIndex or 1
    self.NotGetData = true
    self.WidgetBP.UniFallView_Materials:BP_ResetItems(#self.RecipeList or 0)
  else
    for i = 1, Count do
      self:UpadataMaterialsItem(i)
    end
    if self.NowRecipeIndex ~= InBaseIndex then
      self:SwitchMaterialSelectedByIndex(InBaseIndex, true)
    end
  end
  local ConsumptionList = {}
  ConsumptionList, self.CanSelect = self.ItemComposeSystem:GetConsumptionListByRecipeID(self.NowRecipeData.ID)
  self:UpdateConsumptionDisplay(ConsumptionList, self.BtnIsReset)
  local ItemID = self.NowRecipeData.ResultItemID
  local ItemCount = self.ItemComposeSystem:GetItemCountByID(ItemID)
  self:SetWidgetLuaBindingLocalizedText("ItemDetails_ItemCount_Text", 1880000136, nil, ItemCount)
  self:SetWidgetLuaBindingLocalizedText("MaterialDisplay_ItemCount_Text", 1880000136, nil, ItemCount)
end

function c_UMG_ItemCompose:UpdateMaterialDisplay()
  if 0 == self.WidgetBinding.Switch_MaterialDisplay_ActiveIndex then
    self.WidgetBP.UMG_Material_Display:StopAnimation(self.WidgetBP.UMG_Material_Display.Compose_In)
    self.WidgetBP.UMG_Material_Display:PlayAnimation(self.WidgetBP.UMG_Material_Display.Change_In, 0, 1, 0, 1, false)
  else
    self.WidgetBinding.Switch_MaterialDisplay_ActiveIndex = 0
    self.WidgetBP.UMG_Material_Display:PlayAnimation(self.WidgetBP.UMG_Material_Display.Common_In, 0, 1, 0, 1, false)
  end
  self:UpdateMaterialsItem()
  self:CalculateAndSetPositionsSimilarMaterials()
end

function c_UMG_ItemCompose:UpdateMaterialsItem()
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

function c_UMG_ItemCompose:CalculateAndSetPositionsSimilarMaterials()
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

function c_UMG_ItemCompose:SetOtherQualitiesByID(index, RecipeID)
  local ItemID = self.ItemComposeSystem:GetItemComposeRecipeDataByID(RecipeID).ResultItemID
  if not ItemID then
    return
  end
  local ItemData = self.ItemComposeSystem:GetItemDataByID(ItemID)
  local Rare = self.ItemComposeSystem:GetItemRareByID(ItemID)
  local RarePath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Compose_Small, Rare)
  self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadIcon, IconType.MaterialOtherQualities_Icon, index)
  self.IconLoader:LoadIcon(RarePath, self, self.OnLoadIcon, IconType.MaterialOtherQualities_BG, index)
end

function c_UMG_ItemCompose:SwitchCurrentDisplayOtherQualitiesByIndex(Index)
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
  self.WidgetBP.UniFallView_Materials:BP_ScrollItemIntoTop(JumpToIndex - 1)
  self.WidgetBP.UniFallView_Materials:BP_SetSelectedItem(JumpToIndex - 1)
  local RecipeID = self.OtherRecipeList[self.NowShowOtherQualitiesIndex] or 1
  self.ItemComposeSystem:SetNowShowingTypeAndID(self.ShowTabType, RecipeID)
  local ConsumptionList = {}
  ConsumptionList, self.CanSelect = self.ItemComposeSystem:GetConsumptionListByRecipeID(RecipeID)
  self.WidgetBP.UMG_CompositeOptions:PlayAnimation(self.WidgetBP.UMG_CompositeOptions.Common_In, 0, 1, 0, 1, false)
  self:UpdateConsumptionDisplay(ConsumptionList, false)
end

function c_UMG_ItemCompose:UpdataPointerAngleReachTargetAngle(DeltaSeconds)
  self.NowPlayTime = self.NowPlayTime + DeltaSeconds
  local AngleRate = self.WidgetBP.UMG_Material_Display.Curve_AngleRate:GetFloatValue(self.NowPlayTime)
  local Angle = self.StartAngle + (self.TargetAngle - self.StartAngle) * AngleRate
  self.WidgetBP.UMG_Material_Display.Canvas_Pointer:SetRenderTransformAngle(Angle)
  if Angle == self.TargetAngle then
    self:UnBindQuickTick()
  end
end

function c_UMG_ItemCompose:GetOtherQualitiesTargetAngleByIndex(index)
  local StartAngle = self.Angle[self.OtherRecipeNum - 1] * -0.5
  local AngleInterval = self.Angle[self.OtherRecipeNum - 1] / (self.OtherRecipeNum - 1)
  return StartAngle + AngleInterval * (index - 1)
end

function c_UMG_ItemCompose:BtnOnReleased_OtherQualities_1()
  self:SwitchCurrentDisplayOtherQualitiesByIndex(1)
end

function c_UMG_ItemCompose:BtnOnReleased_OtherQualities_2()
  self:SwitchCurrentDisplayOtherQualitiesByIndex(2)
end

function c_UMG_ItemCompose:BtnOnReleased_OtherQualities_3()
  self:SwitchCurrentDisplayOtherQualitiesByIndex(3)
end

function c_UMG_ItemCompose:BtnOnReleased_OtherQualities_4()
  self:SwitchCurrentDisplayOtherQualitiesByIndex(4)
end

function c_UMG_ItemCompose:BindQuickTick()
  if not self.QuickTickHandle then
    self.QuickTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick_FastTick)
  end
end

function c_UMG_ItemCompose:UnBindQuickTick()
  if self.QuickTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.QuickTickHandle)
    self.QuickTickHandle = nil
  end
end

function c_UMG_ItemCompose:OnCoreTick_FastTick(DeltaSeconds)
  self:UpdataPointerAngleReachTargetAngle(DeltaSeconds)
end

function c_UMG_ItemCompose:UpdateComposeItemDisplay()
  self.WidgetBinding.Switch_MaterialDisplay_ActiveIndex = 1
  self.WidgetBP.UMG_ItemDetails_Display:PlayAnimation(self.WidgetBP.UMG_ItemDetails_Display.Common_In, 0, 1, 0, 1, false)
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

function c_UMG_ItemCompose:UpdateConsumptionDisplay(InConsumptionList, IsReset)
  self.SynthesisCount = 1
  self.ConsumptionList = InConsumptionList
  if self.BtnIsReset ~= nil and self.BtnIsReset ~= IsReset then
    self.WidgetBP.UMG_CompositeOptions:PlayAnimation(self.WidgetBP.UMG_CompositeOptions.Anim_Exchange, 0, 1, 0, 1, false)
  end
  self.BtnIsReset = IsReset
  if not self.NowRecipeData then
    self.WidgetBinding.CompositeOptions_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  local Length = 0
  local MaterialTopTextID = 1880000137
  if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment and not self.IsEquipCompose then
    MaterialTopTextID = 1880000139
    Length = #self.NowRecipeData.List
    self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_EquipsParts:BP_ResetItems(Length)
    self.WidgetBinding.CompositeOptions_MaterialChoiceDisplay_Switch_ActiveIndex = 1
  else
    Length = #InConsumptionList
    if not self.BtnIsReset and self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Materials_Select then
      MaterialTopTextID = 1880000138
    end
    self:UpdateConsumablesQuantity()
    if self.NowRecipeData.CompositeState ~= self.ItemComposeSystem.SubModuleConfig.ECompositeState.UnLocked then
      self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_Consumables:BP_ResetItems(Length)
      self.WidgetBinding.CompositeOptions_MaterialChoiceDisplay_Switch_ActiveIndex = 0
    else
      self.WidgetBinding.CompositeOptions_MaterialChoiceDisplay_Switch_ActiveIndex = 2
    end
  end
  if 0 == Length then
    self.WidgetBinding.CompositeOptions_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  self:SetWidgetLuaBindingLocalizedText("CompositeOptions_MaterialChoiceDisplay_Text", MaterialTopTextID)
  self.WidgetBinding.CompositeOptions_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  if self.CanSelect and not self.BtnIsReset then
    self.WidgetBP.UMG_CompositeOptions.Btn_Compose:WBPSetDisable(true)
  else
    self.WidgetBP.UMG_CompositeOptions.Btn_Compose:WBPSetDisable(false)
  end
  self.WidgetBinding.CompositeOptions_Btn_Function_Visibility = self.CanSelect and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  _SP.Logger.LogFormat("c_UMG_ItemCompose 1880000140:%s", _SP.MultiLanguageManager:GetLanguageTransData(1880000140))
  self:SetWidgetLuaBindingLocalizedText("CompositeOptions_Btn_Function_Text", self.BtnIsReset and 1880000141 or 1880000140)
end

function c_UMG_ItemCompose:UpdateConsumablesQuantity()
  local RecipeID = self.ShowTabType ~= _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment and self.NowRecipeData.ID or self.NowRecipeData.List[self.NowPartIndex].ID
  local ComposeType, MaxComposeCount = self.ItemComposeSystem:JudgeComposeStatus(RecipeID, true)
  local Max_Count = 0
  local Now_Count = 0
  if self.NowRecipeData.LimitGroupID then
    Max_Count, Now_Count = self.ItemComposeSystem:GetLimitCount(self.NowRecipeData.LimitGroupID)
  end
  if 0 ~= Max_Count then
    local NumberText = ""
    if 0 == Now_Count then
      NumberText = string.format("%d", Now_Count) .. "/" .. string.format("%d", Max_Count)
    else
      NumberText = "<S_Yellow22_B>" .. string.format("%d", Now_Count) .. "/" .. string.format("%d", Max_Count) .. "</>"
    end
    local TextID = 1012200006
    if self.ItemComposeSystem:GetItemComposeIsWeekByID(self.NowRecipeData.LimitGroupID) then
      TextID = 1012200005
    end
    self:SetWidgetLuaBindingLocalizedText("CompositeOptions_CompositeLimitCount_Text", TextID, nil, NumberText)
    self.WidgetBinding.CompositeOptions_LimitCount_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.CompositeOptions_LimitCount_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.IsCanSynthesized = false
  if ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.None then
    return
  elseif ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.NotChosen then
    self.WidgetBinding.CompositeOptions_CompositeNumSelected_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CompositeOptions_SynthesizedType_Switcher_ActiveIndex = 1
    self.WidgetBinding.CompositeOptions_Btn_Compose_bDisable = true
    self.WidgetBP.UMG_CompositeOptions.Btn_Compose:WBPSetDisable(true)
    self:SetWidgetLuaBindingLocalizedText("CompositeOptions_BtnCompose_Text", 1880000155)
  elseif ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.CanSynthesized then
    self.MaxComposeCount = MaxComposeCount
    self.WidgetBinding.CompositeOptions_CompositeNumSelected_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CompositeOptions_CompositeNumSelected_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CompositeOptions_SynthesizedType_Switcher_ActiveIndex = 1
    self.WidgetBinding.CompositeOptions_Btn_Compose_bDisable = false
    self.WidgetBP.UMG_CompositeOptions.Btn_Compose:WBPSetDisable(false)
    self:ResetDisplayRestrictions(1, MaxComposeCount)
    self.IsCanSynthesized = true
  else
    self.WidgetBinding.CompositeOptions_CompositeNumSelected_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CompositeOptions_CompositeNumSelected_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CompositeOptions_SynthesizedType_Switcher_ActiveIndex = 0
    if ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.LimitReached then
      self.WidgetBinding.CompositeOptions_TipsBGColor = self.TxtBG_Color[2]
      self:SetWidgetLuaBindingLocalizedText("CompositeOptions_UnableSynthesizeTips_Text", 1880000143)
    else
      self.WidgetBinding.CompositeOptions_TipsBGColor = self.TxtBG_Color[1]
      if ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.UnLocked then
        local LockTipID = self.ItemComposeSystem:GetRecipeLockTip(self.NowRecipeData.ResultItemID, self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment)
        self:SetWidgetLuaBindingLocalizedText("CompositeOptions_UnableSynthesizeTips_Text", LockTipID)
        self:SetWidgetLuaBindingLocalizedText("CompositeOptions_MaterialChoiceDisplay_Text", 1880000137)
      elseif ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.InsufficientMaterials then
        self:SetWidgetLuaBindingLocalizedText("CompositeOptions_UnableSynthesizeTips_Text", 1880000144)
      elseif ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.InsufficientCurrency then
        self:SetWidgetLuaBindingLocalizedText("CompositeOptions_UnableSynthesizeTips_Text", 1880000145, nil, self.NowRecipeData.MoneyCostCount or 0)
      end
    end
  end
end

function c_UMG_ItemCompose:ResetDisplayRestrictions(MinNumber, MaxNumber)
  self.WidgetBinding.CompositeOptions_ExchangeCount_MinValue = MinNumber
  self.WidgetBinding.CompositeOptions_ExchangeCount_MinValue_Text = MinNumber
  self.WidgetBinding.CompositeOptions_ExchangeCount_MaxValue = MaxNumber
  self.WidgetBinding.CompositeOptions_ExchangeCount_MaxValue_Text = MaxNumber
  self.WidgetBP.UMG_CompositeOptions.Slider_ExchangeCountShow:SetValue(self.SynthesisCount)
  self.WidgetBinding.CompositeOptions_ExchangeCount_Percent = self:CountToPercent(1)
  self:UpdataComposeShow()
  self:UpdataConsumablesAllItem()
end

function c_UMG_ItemCompose:BindEvent_ExchangeCountShow_OnValueChanged()
  local Value = self.WidgetBP.UMG_CompositeOptions.Slider_ExchangeCountShow:GetValue()
  self.WidgetBinding.CompositeOptions_ExchangeCount_Percent = self:CountToPercent(Value)
  Value = math.floor(Value + 0.5)
  if Value == self.SynthesisCount then
    return
  end
  if Value > self.SynthesisCount then
  else
  end
  self.SynthesisCount = Value
  self:UpdataComposeShow()
  self:UpdataConsumablesAllItem()
end

function c_UMG_ItemCompose:UpdataComposeShow()
  self.WidgetBinding.CompositeOptions_ReduceButton_bIsEnabled = 1 ~= self.SynthesisCount
  self.WidgetBinding.CompositeOptions_AddButton_bIsEnabled = self.SynthesisCount ~= self.MaxComposeCount
  self.WidgetBinding.CompositeOptions_MaxButton_bIsEnabled = self.SynthesisCount ~= self.MaxComposeCount
  self:SetWidgetLuaBindingLocalizedText("CompositeOptions_ComposeNum_Text", 1880000146, nil, string.format("%d", self.SynthesisCount))
  local MoneyCost = self.SynthesisCount * (self.NowRecipeData.MoneyCostCount or 0)
  if 0 == MoneyCost then
    self:SetWidgetLuaBindingLocalizedText("CompositeOptions_BtnCompose_Text", 1880000155)
  else
    self:SetWidgetLuaBindingLocalizedText("CompositeOptions_BtnCompose_Text", 1880000142, nil, string.format("%d", MoneyCost))
  end
end

function c_UMG_ItemCompose:BindEvent_ExchangeCountShow_OnMouseCaptureEnd()
  self.WidgetBP.UMG_CompositeOptions.Slider_ExchangeCountShow:SetValue(self.SynthesisCount)
end

function c_UMG_ItemCompose:CountToPercent(Count)
  Count = math.min(math.max(1, Count), self.MaxComposeCount)
  if 1 == self.MaxComposeCount then
    return 1
  end
  return (Count - 1) / math.max(1, self.MaxComposeCount - 1)
end

function c_UMG_ItemCompose:ButtonClickedEvent_ReduceSynthesisQuantity()
  self.WidgetBP.UMG_CompositeOptions.Slider_ExchangeCountShow:SetValue(math.max(self.SynthesisCount - 1, 1))
end

function c_UMG_ItemCompose:ButtonClickedEvent_AddSynthesisQuantity()
  self.WidgetBP.UMG_CompositeOptions.Slider_ExchangeCountShow:SetValue(math.min(self.SynthesisCount + 1, self.MaxComposeCount))
end

function c_UMG_ItemCompose:ButtonClickedEvent_MaxSynthesisQuantity()
  self.WidgetBP.UMG_CompositeOptions.Slider_ExchangeCountShow:SetValue(self.MaxComposeCount)
end

function c_UMG_ItemCompose:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnPressed()
  self.WidgetBP.UMG_CompositeOptions.Button_Max:PlayAnimation(self.WidgetBP.UMG_CompositeOptions.Button_Max.Click, 0, 1, 0, 1, false)
end

function c_UMG_ItemCompose:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnReleased()
  self.WidgetBP.UMG_CompositeOptions.Button_Max:PlayAnimation(self.WidgetBP.UMG_CompositeOptions.Button_Max.Click, 0, 1, 1, 1, false)
end

function c_UMG_ItemCompose:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnHovered()
  self.WidgetBP.UMG_CompositeOptions.Button_Max:PlayAnimation(self.WidgetBP.UMG_CompositeOptions.Button_Max.Hover, 0, 1, 0, 1, false)
end

function c_UMG_ItemCompose:BindEvent_UMG_CompositeOptions_Button_Max_Button_Page_OnUnhovered()
  self.WidgetBP.UMG_CompositeOptions.Button_Max:PlayAnimation(self.WidgetBP.UMG_CompositeOptions.Button_Max.Hover, 0, 1, 1, 1, false)
end

function c_UMG_ItemCompose:ButtonClickedEvent_Suit_1_Switch()
  self:SwitchEquipListByType(_SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA)
end

function c_UMG_ItemCompose:ButtonClickedEvent_Suit_2_Switch()
  self:SwitchEquipListByType(_SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupB)
end

function c_UMG_ItemCompose:ButtonClickedEvent_Function()
  if 0 == self.WidgetBinding.CompositeOptions_SynthesizedType_Switcher_ActiveIndex then
    _SP.Logger.LogWarn("c_UMG_ItemCompose ButtonClickedEvent_Function \230\157\144\230\150\153\228\184\141\232\182\179\239\188\129\239\188\129\239\188\129")
    return
  end
  if self.CanSelect then
    if not self.BtnIsReset then
      self.ItemComposeSystem:AutomaticallySelectConsumables()
    else
      self.ItemComposeSystem:ResetSelectConsumables()
    end
  end
end

function c_UMG_ItemCompose:ButtonClickedEvent_Compose()
  if self.IsCanSynthesized then
    self.ItemComposeSystem:RequestCompose(self.SynthesisCount)
  end
end

function c_UMG_ItemCompose:UpdataItemDetailsDisplay(Widget, InID, InType)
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

function c_UMG_ItemCompose:UpdataSuitPartItem(InWidget, InID, InGrouptype, index)
  local Data = self.ItemComposeSystem:GetEquipmentDataByID(InID)
  InWidget.Switch_Item:SetActiveWidgetIndex(InGrouptype)
  if Data then
    local ItemData = self.ItemComposeSystem:GetItemDataByID(InID)
    if ItemData then
      if index then
        self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadEquipsPartsItemByIndex, index)
      else
        self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadEquipsPartsItemByWidget, InWidget)
      end
    end
    local SoltData = self.ItemComposeSystem:GetEquipmentSlotDataByID(Data.Slot)
    if SoltData then
      InWidget:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SoltData.Name))
    end
  end
end

function c_UMG_ItemCompose:ButtonClickedEvent_CloseWidget()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_ItemCompose:OnLoadIconItemBuffIcon(Image, index)
  local Widget = self.WidgetBP.UMG_ItemDetails_Display.UniFallView_BuffEffectIy:GetEntryWidgetFromItem(index - 1)
  if Widget then
    Widget.Img_Icon:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_ItemCompose:OnLoadItemDetailsDisplayIcon(Image, Widget)
  Widget.Img_Icon:SetBrushFromTexture(Image)
end

function c_UMG_ItemCompose:OnLoadItemDetailsDisplayBG(Image, Widget)
  Widget.Img_BG:SetBrushFromTexture(Image)
end

function c_UMG_ItemCompose:OnLoadItemDetailsDisplaybuff(Image, Widget)
  Widget.Image_Markers:SetBrushFromTexture(Image)
end

function c_UMG_ItemCompose:OnLoadIcon(Image, InIconType, Index)
  if InIconType == IconType.MaterialOtherQualities_Icon then
    self.WidgetBinding["MaterialDisplay_OtherQualities_" .. tostring(Index) .. "_Icon_SetTexture"] = Image
  elseif InIconType == IconType.MaterialOtherQualities_BG then
    self.WidgetBinding["MaterialDisplay_OtherQualities_" .. tostring(Index) .. "_BG_SetTexture"] = Image
  end
end

function c_UMG_ItemCompose:OnLoadEquipsItemIcon(Image, Index)
  local Widget = self.WidgetBP.UniFallView_Equip:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    Widget.Image_ItemIcon:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_ItemCompose:OnLoadEquipsPartsItemByIndex(Image, Index)
  local Widget = self.WidgetBP.UMG_CompositeOptions.UMG_MaterialChoiceDisplay.UniFallView_EquipsParts:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    Widget.Img_circle_Icon:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_ItemCompose:OnLoadEquipsPartsItemByWidget(Image, InWidget)
  if InWidget then
    InWidget.Img_circle_Icon:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_ItemCompose:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_ItemCompose:BindHandleOperation()
  self.SustainChangeNum = 0
end

function c_UMG_ItemCompose:UnBindHandleOperation()
end

function c_UMG_ItemCompose:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.RThumbstick_Top and true == bIsTrigger then
    self:TrySwitchingMaterialOtherRecipeByOffset(-1)
    return true
  elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.RThumbstick_Bottom and true == bIsTrigger then
    self:TrySwitchingMaterialOtherRecipeByOffset(1)
    return true
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT then
    if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.RTrigger_Button and true == bIsTrigger then
      if self.WidgetBinding.CompositeOptions_CompositeNumSelected_Visibility ~= UE.ESlateVisibility.Collapsed then
        self:ButtonClickedEvent_AddSynthesisQuantity()
      end
      return true
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT and UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LTrigger_Button and true == bIsTrigger then
    if self.WidgetBinding.CompositeOptions_CompositeNumSelected_Visibility ~= UE.ESlateVisibility.Collapsed then
      self:ButtonClickedEvent_ReduceSynthesisQuantity()
    end
    return true
  end
end

function c_UMG_ItemCompose:TrySwitchingMaterialOtherRecipeByOffset(InOffset)
  if not self.OtherRecipeNum or self.OtherRecipeNum <= 1 then
    return
  end
  local Index = math.max(1, math.min(self.OtherRecipeNum, math.floor(self.NowShowOtherQualitiesIndex + InOffset)))
  self:SwitchCurrentDisplayOtherQualitiesByIndex(Index)
end

return c_UMG_ItemCompose
