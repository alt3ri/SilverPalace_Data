local c_UMG_CharacterEquipment_CraftMain = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterEquipment_CraftMain:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CraftTabs_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_Refine_Panel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Enchant_Panel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_PropList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CoreEquipInfo_CharEquip_BasicInfo_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Exhibit_Txt_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreEquipInfo_CharEquip_BasicInfo_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BaseEquipInfo_CharEquip_BasicInfo_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Info_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CraftTabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CraftTab.BP_OnEntryInitialized, self, self.OnCraftTabEntryInitialized)
  self.CraftTabReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CraftTab.BP_OnEntryReleased, self, self.OnCraftTabEntryReleased)
  self.CraftTabInitFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_CraftTab.BP_OnListInitFinished, self, self.OnCraftTabInitFinished)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CEDataSystem = self.ParentSubModule:GetSubModuleSystem("CEData")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.Popup = self:GetOtherSubModule("Popup")
  self.CraftTabButtonBinds = {}
  self:InitCommonTop()
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Info_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("CoreEquipInfo_CharEquip_BasicInfo_UMG_InputPrompt_WBPText", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("BaseEquipInfo_CharEquip_BasicInfo_UMG_InputPrompt_Txt_Key_Text", 1000001010)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CoreEquipInfo, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CoreEquipInfo.CharEquip_BasicInfo, 2, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.BaseEquipInfo.CharEquip_BasicInfo, 2, false)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_CharacterEquipment_CraftMain:OnUnInitialize()
  if self.CraftTabInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CraftTabInitHandle)
    self.CraftTabInitHandle = nil
  end
  if self.CraftTabReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CraftTabReleaseHandle)
    self.CraftTabReleaseHandle = nil
  end
  if self.CraftTabInitFinishHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CraftTabInitFinishHandle)
    self.CraftTabInitFinishHandle = nil
  end
  self:UnInitCommonTop()
  for Index, v in pairs(self.CraftTabButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self.CraftTabButtonBinds = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.EnchantBind then
    self.PlayerDetailDataModule:UnRegisterEquipmentEnchantDelegate(self.EnchantBind)
    self.EnchantBind = nil
  end
  if nil ~= self.EnchantConfirmBind then
    self.PlayerDetailDataModule:UnRegisterEquipmentEnchantConfirmDelegate(self.EnchantConfirmBind)
    self.EnchantConfirmBind = nil
  end
  if self.EquipInfo then
    self.EquipInfo:OnDestroy()
    self.EquipInfo = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
end

function c_UMG_CharacterEquipment_CraftMain:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
  self:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
end

function c_UMG_CharacterEquipment_CraftMain:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  if nil == params then
    return
  end
  if training_func_current ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.EquipmentRefine then
    return
  end
  if type(params) ~= "table" then
    self.SelectTabIndex = nil
    self.ParentSubModule:OnSetSelectEquipmentUid(params)
  else
    self.SelectTabIndex = params.SelectTabIndex
    self.ParentSubModule:OnSetSelectEquipmentUid(params.EquipmentUid)
  end
end

function c_UMG_CharacterEquipment_CraftMain:OnShow()
  if self.EnchantBind == nil then
    self.EnchantBind = self.PlayerDetailDataModule:RegisterEquipmentEnchantDelegate(self, self.UpdateEnchantInfo, true)
  end
  if nil == self.EnchantConfirmBind then
    self.EnchantConfirmBind = self.PlayerDetailDataModule:RegisterEquipmentEnchantConfirmDelegate(self, self.UpdateEnchantInfo, false)
  end
  if nil == self.BindEquipCostListVisChanged then
    self.BindEquipCostListVisChanged = self.CEDataSystem:RegisterEquipCostListVisChangedDelegate(self, self.OnEquipCostListVisChanged)
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.BindEquipRefine = self.PlayerDetailDataModule:RegisterEquipmentRefineDelegate(self, self.OnShowEquipInfo)
  self.CurEquipUID = self.CEDataSystem:GetSelectEquipmentUid() or 0
  self:OnAddChildWidget()
  self:OnShowTab()
  self:OnShowCraftTabInfo()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CharacterEquipment_CraftMain:OnHidden()
  if self.EnchantBind ~= nil then
    self.PlayerDetailDataModule:UnRegisterEquipmentEnchantDelegate(self.EnchantBind)
    self.EnchantBind = nil
  end
  if nil ~= self.EnchantConfirmBind then
    self.PlayerDetailDataModule:UnRegisterEquipmentEnchantConfirmDelegate(self.EnchantConfirmBind)
    self.EnchantConfirmBind = nil
  end
  if self.BindEquipCostListVisChanged then
    self.CEDataSystem:UnRegisterEquipCostListVisChangedDelegate(self.BindEquipCostListVisChanged)
    self.BindEquipCostListVisChanged = nil
  end
  if self.BindEquipRefine then
    self.PlayerDetailDataModule:UnRegisterEquipmentRefineDelegate(self.BindEquipRefine)
    self.BindEquipRefine = nil
  end
  if self.EquipInfo then
    self.EquipInfo:OnDestroy()
    self.EquipInfo = nil
  end
  self.CurRightWidget = nil
  _SP.UIManager:RemoveSelfFocusObserverView(self.WidgetBP.UniFallView_CraftTab, self.EquipCraftBP.WidgetBP.CharShow_AutoInsert, self.EquipCraftBP.WidgetBP.Btn_Enhance, self.EnchantBP.WidgetBP.RoleSelect_Btn, self.EnchantBP.WidgetBP.UMG_DescriptionTitle, self.EnchantBP.WidgetBP.Btn_Reforge, self.EnchantBP.WidgetBP.UMG_Common_Tab_Switch)
end

function c_UMG_CharacterEquipment_CraftMain:InitCommonTop()
  self.UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.UMG_Common_Top then
    self.UMG_Common_Top:BindCloseBtnClick(self, self.OnCloseFunction)
  end
  self.CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if self.CurrencyController then
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local ItemID = ItemTableReader and ItemTableReader:GetItemIDByMoneyType(_SP.DataManager.DataEnumTypeConfig.MoneyType.Coins) or 1
    self.CurrencyController:SetFeatureKey("Equipment")
    local CurrencyInfoList = {
      {ItemID = ItemID, bShowAddButton = false}
    }
    self.CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
  end
end

function c_UMG_CharacterEquipment_CraftMain:UnInitCommonTop()
  self.UMG_Common_Top = nil
  self.CurrencyController = nil
end

function c_UMG_CharacterEquipment_CraftMain:OnExitKeyExecute()
  self.bExitFromKey = true
  self:OnCloseFunction()
  return true
end

function c_UMG_CharacterEquipment_CraftMain:OnCloseFunction()
  local EnchantSelect = self.ViewModel:GetWidgetBlueprintObject("UMG_CharacterEquipment_AcquireEntry")
  if EnchantSelect and EnchantSelect:IsVisible() then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  if training_module:GetCurrentTrainingMode() ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Equipment then
    self.ViewModel:CloseWidget("UMG_CharacterEquipment_Enchant")
    self.ViewModel:CloseWidget("UMG_CharacterEquipment_Refine")
    self.ViewModel:CloseWidget("UMG_CharacterEquipment_AcquireEntry")
    self.ViewModel:CloseWidget("UMG_CharacterShow_PropList")
    self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.EquipmentWear, {
      CurSlot = self.CEDataSystem:OnGetCurEquipSlot() or 5
    })
  else
    training_module:TryExitSystem()
  end
end

function c_UMG_CharacterEquipment_CraftMain:OnAddChildWidget()
  self.EquipCraftBP = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_Refine")
  if self.EquipCraftBP then
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Refine_Panel, self.WidgetBP, self.ControllerID, self.EquipCraftBP.WidgetBP, self.EquipCraftBP.ControllerID)
    self.ViewModel:OpenWidget("UMG_CharacterEquipment_Refine")
  end
  self.EnchantBP = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_Enchant")
  if self.EnchantBP then
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Enchant_Panel, self.WidgetBP, self.ControllerID, self.EnchantBP.WidgetBP, self.EnchantBP.ControllerID)
    self.ViewModel:OpenWidget("UMG_CharacterEquipment_Enchant")
  end
  self:OnShowEquipInfo()
  local EquipData = self.PlayerDetailDataModule:GetEquipmentData(self.CurEquipUID)
  if EquipData then
    local IconPath = EquipData:GetIconPath()
    if IconPath then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadEquipIcon)
    end
    local EquipLevel = EquipData.Level or 0
    self.WidgetBinding.UMG_Exhibit_Txt_Level_Text = 0 == EquipLevel and "" or "Lv." .. tostring(EquipLevel)
  end
  _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.UniFallView_CraftTab, self.EquipCraftBP.WidgetBP.CharShow_AutoInsert, self.EquipCraftBP.WidgetBP.Btn_Enhance, self.EnchantBP.WidgetBP.RoleSelect_Btn, self.EnchantBP.WidgetBP.UMG_DescriptionTitle, self.EnchantBP.WidgetBP.Btn_Reforge, self.EnchantBP.WidgetBP.UMG_Common_Tab_Switch)
end

function c_UMG_CharacterEquipment_CraftMain:OnShowEquipInfo()
  local EquipData = self.PlayerDetailDataModule:GetEquipmentData(self.CurEquipUID)
  if not EquipData then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_CraftMain:OnShowEquipInfo EquipData is nil")
    return
  end
  if not self.EquipInfo then
    self.EquipInfo = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.EquipInfoClass).New()
  end
  self.EquipInfoWidget = EquipData.IsMainEquipment and self.WidgetBP.CoreEquipInfo or self.WidgetBP.BaseEquipInfo
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Info_ActiveWidgetIndex", EquipData.IsMainEquipment and 0 or 1)
  self.EquipInfo:OnShow(self.ParentSubModule, self.EquipInfoWidget, "Equip_Info")
  self.EquipInfo:SetEquipUID(self.CurEquipUID)
end

function c_UMG_CharacterEquipment_CraftMain:OnLoadEquipIcon(Image)
  if Image then
    self.WidgetBP.UMG_Exhibit.Image_Icon:SetBrushFromTexture(Image)
    local Mat = self.WidgetBP.UMG_Exhibit.Image_Icon_1:GetDynamicMaterial()
    if Mat then
      Mat:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function c_UMG_CharacterEquipment_CraftMain:OnShowTab()
  local EquipData = self.PlayerDetailDataModule:GetEquipmentData(self.CurEquipUID)
  if not EquipData then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_CraftMain:OnShowTab EquipData is nil")
    return
  end
  if EquipData.IsMainEquipment then
    self.IsEquipRefine = self.PlayerDetailDataModule:IsMainEquipmentRefineFunctionUnlocked()
  else
    self.IsEquipRefine = self.PlayerDetailDataModule:IsSubEquipmentRefineFunctionUnlocked()
  end
  local IsEquipEnchant = self.PlayerDetailDataModule:IsMainEquipmentEnchantFunctionUnlocked()
  local IsRefineMax = self.CEDataSystem:GetEquipRefineState(EquipData) == self.ParentSubModule.SubModuleConfig.RefineState.RefineMax
  local EquipCraftTabEnum = self.ParentSubModule.SubModuleConfig.EquipCraftTabEnum
  self.EquipCraftTabInfo = {}
  local DefaultTabIndex = 1
  for _, tabInfo in ipairs(EquipCraftTabEnum) do
    local Value = tabInfo.Value
    if 1 == Value then
      self.EquipCraftTabInfo[#self.EquipCraftTabInfo + 1] = tabInfo
    elseif 2 == Value and self.IsEquipRefine then
      self.EquipCraftTabInfo[#self.EquipCraftTabInfo + 1] = tabInfo
      if not IsRefineMax then
        DefaultTabIndex = #self.EquipCraftTabInfo
      end
    elseif 3 == Value and IsEquipEnchant and EquipData.IsMainEquipment then
      self.EquipCraftTabInfo[#self.EquipCraftTabInfo + 1] = tabInfo
      if 1 == DefaultTabIndex then
        DefaultTabIndex = #self.EquipCraftTabInfo
      end
    end
  end
  if not self.SelectTabIndex then
    self.SelectTabIndex = DefaultTabIndex
  end
  local TypeValue = self.EquipCraftTabInfo[self.SelectTabIndex].Value
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, TypeValue, true)
  self.WidgetBP.UniFallView_CraftTab:BP_SetSelectedItem(self.SelectTabIndex - 1)
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:SetCurrentTrainingParams({
      SelectTabIndex = self.SelectTabIndex,
      EquipmentUid = self.CurEquipUID
    })
  end
  self.UMG_Common_Top:SetCommonTitle(nil, 1011900010, self.EquipCraftTabInfo[self.SelectTabIndex].LocalizationKey)
  local TabNum = _SP.SPUtil.CountTableNum(self.EquipCraftTabInfo)
  self.WidgetBP.UniFallView_CraftTab:BP_SetListItems(TabNum)
end

function c_UMG_CharacterEquipment_CraftMain:OnCraftTabEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local CraftTabInfo = self.EquipCraftTabInfo[TableIndex]
  if not CraftTabInfo then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_CraftMain:OnCraftTabEntryInitialized CraftTabInfo is nil")
    return
  end
  local LocalizationKey = CraftTabInfo.LocalizationKey
  Widget.Text_Tab:SetText(_SP.MultiLanguageManager:GetLanguageTransData(LocalizationKey))
  local IconPath = CraftTabInfo.IconPath
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.Icon_Tab)
  if self.CraftTabButtonBinds[TableIndex] == nil then
    self.CraftTabButtonBinds[TableIndex] = {}
    self.CraftTabButtonBinds[TableIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickedCraftTab, TableIndex)
  end
  Widget:WBPSetSelect(self.SelectTabIndex == TableIndex)
end

function c_UMG_CharacterEquipment_CraftMain:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_CharacterEquipment_CraftMain:OnClickedCraftTab(DelegateID, TableIndex)
  if self.SelectTabIndex == TableIndex then
    return
  end
  self:OnShowCraftTab(TableIndex)
  self:OnShowCraftTabInfo()
  local TypeValue = self.EquipCraftTabInfo[self.SelectTabIndex].Value
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, TypeValue, true)
end

function c_UMG_CharacterEquipment_CraftMain:OnShowCraftTab(TableIndex)
  if type(self.SelectTabIndex) == "number" then
    local Widget = self.WidgetBP.UniFallView_CraftTab:GetEntryWidgetFromItem(self.SelectTabIndex - 1)
    if Widget then
      Widget:WBPSetSelect(false)
    end
  end
  local CurWidget = self.WidgetBP.UniFallView_CraftTab:GetEntryWidgetFromItem(TableIndex - 1)
  if CurWidget then
    CurWidget:WBPSetSelect(true)
  end
  self.SelectTabIndex = TableIndex
  self.WidgetBP.UniFallView_CraftTab:BP_SetSelectedItem(TableIndex - 1)
  self.UMG_Common_Top:SetCommonTitle(nil, 1011900010, self.EquipCraftTabInfo[self.SelectTabIndex].LocalizationKey)
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:SetCurrentTrainingParams({
      SelectTabIndex = self.SelectTabIndex,
      EquipmentUid = self.CurEquipUID
    })
  end
end

function c_UMG_CharacterEquipment_CraftMain:OnCraftTabEntryReleased(DelegateID, Index, Widget)
  self:ClearButtonEvent(Index + 1)
end

function c_UMG_CharacterEquipment_CraftMain:OnCraftTabInitFinished()
  self.WidgetBP.UniFallView_CraftTab:BP_SetSelectedItem(self.SelectTabIndex - 1)
end

function c_UMG_CharacterEquipment_CraftMain:ClearButtonEvent(Index)
  local BindInfo = self.CraftTabButtonBinds[Index]
  if not BindInfo then
    return
  end
  if BindInfo.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
  end
  self.CraftTabButtonBinds[Index] = nil
end

function c_UMG_CharacterEquipment_CraftMain:OnShowCraftTabInfo()
  self.WidgetBP.Slot_PropList:ClearChildren()
  local TypeValue = self.EquipCraftTabInfo[self.SelectTabIndex].Value
  if 1 == TypeValue then
    self:ShowDetailTab()
  elseif 2 == TypeValue then
    self:ShowRefineTab()
  elseif 3 == TypeValue then
    self:ShowEnchantTab()
  end
end

function c_UMG_CharacterEquipment_CraftMain:ShowDetailTab()
  self:SetPanelVisible(true, false, false)
  self.ViewModel:CloseWidget("UMG_CharacterEquipment_Refine")
  self.ViewModel:CloseWidget("UMG_CharacterEquipment_Enchant")
  self.EquipInfoWidget:PlayAnimation(self.EquipInfoWidget.Animation_In)
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Info_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterEquipment_CraftMain:ShowRefineTab()
  self.ViewModel:CloseWidget("UMG_CharacterEquipment_Enchant")
  self:SetPanelVisible(false, true, false)
  local LuaObject = self:GetRightLuaObject()
  local Widget = LuaObject and LuaObject.WidgetBP
  if not LuaObject or not Widget then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_CraftMain:ShowRefineTab Widget is nil")
    return
  end
  self.WidgetBP.Slot_PropList:AddChild(Widget)
  self.ViewModel:OpenWidget("UMG_CharacterEquipment_Refine")
  local UMG_CharacterEquipment_Refine = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_Refine")
  if UMG_CharacterEquipment_Refine then
    UMG_CharacterEquipment_Refine:OnShowEquipRefineInfo()
    UMG_CharacterEquipment_Refine:OnShowOldEquipRefineInfo()
  end
end

function c_UMG_CharacterEquipment_CraftMain:ShowEnchantTab()
  self.ViewModel:CloseWidget("UMG_CharacterEquipment_Refine")
  self.ViewModel:OpenWidget("UMG_CharacterEquipment_Enchant")
  self:SetPanelVisible(false, false, true)
  local LuaObject = self:GetRightLuaObject()
  local Widget = LuaObject and LuaObject.WidgetBP
  if not LuaObject or not Widget then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_CraftMain:ShowEnchantTab Widget is nil")
    return
  end
  self.WidgetBP.Slot_PropList:AddChild(Widget)
  self.CEDataSystem:SetSelectCharacterID(nil)
  local UMG_CharacterEquipment_Enchant = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_Enchant")
  if UMG_CharacterEquipment_Enchant then
    UMG_CharacterEquipment_Enchant.WidgetBP:PlayAnimation(UMG_CharacterEquipment_Enchant.WidgetBP.Common_In)
  end
  local EquipData = self.PlayerDetailDataModule:GetEquipmentData(self.CurEquipUID)
  if EquipData and EquipData:HasCandidateEnchantID() then
    local msg = {
      candidate = EquipData.EnchantIDCandidate
    }
    self.CEDataSystem:OpenEnchantResult(msg)
  end
end

function c_UMG_CharacterEquipment_CraftMain:SetPanelVisible(Detail, Refine, Enchant)
  self.WidgetBinding.WidgetSwitcher_Info_Visibility = Detail and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Slot_Refine_Panel_Visibility = Refine and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Slot_Enchant_Panel_Visibility = Enchant and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_CharacterEquipment_CraftMain:OnEquipCostListVisChanged(IsShow, bHideExhibit)
  self.WidgetBinding.Slot_PropList_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local LuaObject = self:GetRightLuaObject()
  local TypeValue = self.EquipCraftTabInfo[self.SelectTabIndex].Value
  if LuaObject and 2 == TypeValue then
    if IsShow then
      LuaObject:OnEquipCostListVisChanged(true)
      LuaObject.ViewModel:OpenWidget(LuaObject.WidgetName)
      self.WidgetBP.UMG_Exhibit:PlayAnimation(self.WidgetBP.UMG_Exhibit.Switch_Out)
      self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Visibility", UE.ESlateVisibility.Collapsed)
    else
      LuaObject.ViewModel:CloseWidget(LuaObject.WidgetName)
      self.WidgetBP.UMG_Exhibit:PlayAnimation(self.WidgetBP.UMG_Exhibit.Common_In)
      self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_CharacterEquipment_CraftMain:UpdateEnchantInfo(msg, bUnlock)
  if self.CEDataSystem == nil or 0 ~= msg.result then
    return
  end
  if nil == self.CurEquipUID or msg.uid ~= self.CurEquipUID then
    return
  end
  local bSelectOpen = self.CEDataSystem:GetOpenEnchantSelect()
  if bSelectOpen then
    return
  end
  local EquipData = self.CEDataSystem:GetSelectEquipmentData()
  if nil == EquipData or not EquipData.IsMainEquipment then
    return
  end
  if self.EquipInfo then
    self.EquipInfo:SetEquipUID(self.CurEquipUID)
  end
end

function c_UMG_CharacterEquipment_CraftMain:GetRightLuaObject()
  local TypeValue = self.EquipCraftTabInfo[self.SelectTabIndex].Value
  if 2 == TypeValue then
    local TrainingModule = self:GetTrainingModule()
    local PropListLuaObject = TrainingModule:GetViewModel():GetWidgetLuaObject("UMG_CharacterShow_PropList")
    return PropListLuaObject
  elseif 3 == TypeValue then
    local CharSelectLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_Enchant_CharSelect")
    return CharSelectLuaObject
  end
  return nil
end

function c_UMG_CharacterEquipment_CraftMain:PlayEnchantIconAnimation(LuaObject, CallbackFunc, msg)
  local Args = {
    WidgetBP = self.WidgetBP.UMG_Exhibit,
    AnimationName = "Enchant_In",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false
    },
    LuaObject = LuaObject,
    Callback = CallbackFunc,
    CallbackParams = {msg}
  }
  self:StopUserWidgetAnimation(self.WidgetBP.UMG_Exhibit, "Enchant_In")
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function c_UMG_CharacterEquipment_CraftMain:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
end

function c_UMG_CharacterEquipment_CraftMain:OnInputDeviceChanged(InputDeviceType)
end

return c_UMG_CharacterEquipment_CraftMain
