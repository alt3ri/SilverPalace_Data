local c_UMG_CharacterEquipment_Enchant = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterEquipment_Enchant:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RoleSelect_Btn_Switcher_BtnState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RoleSelect_Btn_Text_RoleName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RoleSelect_Btn_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RoleSelect_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Reforge_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RoleSelect_Btn_Text_SelectedTitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_DescriptionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_DescriptionTitle_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Switch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Tab_Switch_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RoleSelect_Btn_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reforge_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RoleSelect_Btn_Text_SelectedTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ConsumePropInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item.BP_OnEntryInitialized, self, self.OnConsumePropInitialized)
  self.ConsumePropReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item.BP_OnEntryReleased, self, self.OnConsumePropReleased)
  self.PlayerDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CEDataSystem = self:GetSubModuleSystem("CEData")
  self.CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  self.EquipData = nil
  self.SwitchClickBind = {}
  self.ConsumeClickBind = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Reforge, 1, false)
  self:SetWidgetLuaBindingLocalizedText("RoleSelect_Btn_Text_SelectedTitle_Text", 1019900109)
  self:SetWidgetLuaBindingLocalizedText("RoleSelect_Btn_InputPrompt_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Reforge_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_DescriptionTitle_UMG_InputPrompt_Txt_Key_Text", 1000001025)
end

function c_UMG_CharacterEquipment_Enchant:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ConsumePropInitHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ConsumePropReleasedHandle)
  for k, v in pairs(self.SwitchClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.SwitchClickBind = {}
  for k, v in pairs(self.ConsumeClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.ConsumeClickBind = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.BindUniFallViewID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindUniFallViewID)
    self.BindUniFallViewID = nil
  end
end

function c_UMG_CharacterEquipment_Enchant:OnShow()
  self:GetConstData()
  self.EnchantBind = self.PlayerDataModule:RegisterEquipmentEnchantDelegate(self, self.UpdateEnchant, false)
  self.EnchantConfirmBind = self.PlayerDataModule:RegisterEquipmentEnchantConfirmDelegate(self, self.UpdateEnchant, true)
  self.EnchantUIConfirmBind = self.CEDataSystem:RegisterEnchantResultChangedDelegate(self, self.UpdateEnchant)
  self.CEDataSystem.DelegateSelectCharacter:Bind(self, self.UpdateSelectCharacter)
  self.EquipData = self.CEDataSystem:GetSelectEquipmentData()
  self.bEnchant = self.EquipData:HasAnyEnchant()
  self.SelectCharacter = 0
  self.SelectTableIndex = 0
  self.WidgetBinding.RoleSelect_Btn_InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingLocalizedText("UMG_DescriptionTitle_Text_Effect_Text", 1011900019)
  self:SetWidgetLuaBindingLocalizedText("RoleSelect_Btn_Text_SelectedTitle_1_Text", 1011900036)
  self:SetWidgetLuaBindingValue("Text_PropDescription_Text", self.EquipData:GetDescription())
  local Text_Info = _SP.MultiLanguageManager:GetLanguageTransData(1011900025)
  self:SetWidgetLuaBindingValue("Btn_Reforge_Text_Info_Text", Text_Info)
  self:UpdateEnchantPanel()
end

function c_UMG_CharacterEquipment_Enchant:OnHidden()
  self.PlayerDataModule:UnRegisterEquipmentEnchantDelegate(self.EnchantBind)
  self.PlayerDataModule:UnRegisterEquipmentEnchantConfirmDelegate(self.EnchantConfirmBind)
  self.CEDataSystem:UnRegisterEnchantResultChangedDelegate(self.EnchantUIConfirmBind)
  self.CEDataSystem.DelegateSelectCharacter:UnBind()
end

function c_UMG_CharacterEquipment_Enchant:InitFillList()
  self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:SetItemsNum(2)
  for i = 1, 2 do
    local widget = self.WidgetBP.UMG_Common_Tab_Switch.List_Tab:GetItemByIndex(i - 1)
    if widget then
      self:OnTabSwitchInitialized(i - 1, widget)
    else
      _SP.Logger.LogError("c_UMG_CharacterEquipment_Enchant:InitFillList widget is nil.")
    end
  end
end

function c_UMG_CharacterEquipment_Enchant:OnTabSwitchInitialized(Index, Widget)
  local NewIndex = Index + 1
  local SwitchTextID = 0 == Index and 1011900008 or 1011900009
  local SwitchText = _SP.MultiLanguageManager:GetLanguageTransData(SwitchTextID)
  Widget.Txt_Title:SetText(SwitchText)
  Widget:NativeSetSelect(self.SelectTableIndex == Index)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  if self.SwitchClickBind[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SwitchClickBind[NewIndex])
    self.SwitchClickBind[NewIndex] = nil
  end
  self.SwitchClickBind[NewIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnTabSwitchClicked, Index)
end

function c_UMG_CharacterEquipment_Enchant:OnTabSwitchReleased(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  if self.SwitchClickBind[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SwitchClickBind[NewIndex])
    self.SwitchClickBind[NewIndex] = nil
  end
end

function c_UMG_CharacterEquipment_Enchant:OnTabSwitchClicked(DelegateID, Index)
  if self.SelectTableIndex == Index then
    return
  end
  local TableSwitchList = self.WidgetBP.UMG_Common_Tab_Switch.List_Tab
  local SelectWidget = TableSwitchList:GetItemByIndex(self.SelectTableIndex)
  local ClickWidget = TableSwitchList:GetItemByIndex(Index)
  if nil ~= SelectWidget then
    SelectWidget:NativeSetSelect(false)
  end
  if nil ~= ClickWidget then
    ClickWidget:NativeSetSelect(true)
  end
  self.SelectTableIndex = Index
  self:UpdateEnchantPanel()
  self:PlayAnimation("Switch_In")
end

function c_UMG_CharacterEquipment_Enchant:OnConsumePropInitialized(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  local ItemID = 0 == Index and self.CostItemID or self.DirectCostItemID
  local ItemStockCount = self.PlayerDataModule:GetItemCount(ItemID)
  local ConsumeCount = 0 == Index and self.CostItemCount or self.DirectCostItemCount
  local IsEnough = ItemStockCount >= ConsumeCount
  local ItemStockCountText = IsEnough and tostring(ItemStockCount) or table.concat({
    "<CommonItemMidWarn>",
    tostring(ItemStockCount),
    "</>"
  })
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, ItemStockCountText .. "/" .. math.tointeger(ConsumeCount), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  if self.ConsumeClickBind[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ConsumeClickBind[NewIndex])
    self.ConsumeClickBind[NewIndex] = nil
  end
  self.ConsumeClickBind[NewIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnConsumePropClicked, NewIndex)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function c_UMG_CharacterEquipment_Enchant:OnConsumePropReleased(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  if self.ConsumeClickBind[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ConsumeClickBind[NewIndex])
    self.ConsumeClickBind[NewIndex] = nil
  end
end

function c_UMG_CharacterEquipment_Enchant:OnConsumePropClicked(DelegateID, Index)
  local ItemListIds = 0 == self.SelectTableIndex and {
    self.CostItemID
  } or {
    self.CostItemID,
    self.DirectCostItemID
  }
  local args = {ItemListIds = ItemListIds, CurClickIndex = Index}
  self:GetTrainingModule():OnShowPropsTips(args, "CharacterEquipment")
end

function c_UMG_CharacterEquipment_Enchant:GetConstData()
  if self.PlayerDataModule == nil then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant:GetConstData PlayerDataModule is nil")
    return
  end
  self.CostItemID = math.tointeger(self.PlayerDataModule:GetMainEquipmentEnchantCostItemID())
  self.CostItemCount = math.tointeger(self.PlayerDataModule:GetMainEquipmentEnchantCostItemCount())
  self.DirectCostItemID = nil
  self.DirectCostItemCount = 0
  self.CostMoneyType = self.PlayerDataModule:GetMainEquipmentEnchantCostMoneyType()
  self.CostMoneyCount = math.tointeger(self.PlayerDataModule:GetMainEquipmentEnchantCostMoneyCount())
end

function c_UMG_CharacterEquipment_Enchant:UpdateEnchantPanel()
  local IsDirect = 0 ~= self.SelectTableIndex
  self.CEDataSystem:SetDirectEnchant(IsDirect)
  self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item:BP_ResetItems(self.SelectTableIndex + 1)
  self.WidgetBinding.RoleSelect_Btn_Visibility = IsDirect and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.RoleSelect_Btn_Switcher_BtnState_ActiveWidgetIndex = 0 == self.SelectCharacter and 1 or 0
  self:SetReforgeBtnState(not IsDirect or 0 ~= self.SelectCharacter)
  if not IsDirect then
    self.SelectCharacter = 0
    self.CEDataSystem:SetSelectCharacterID(nil)
  end
  if not self.BindUniFallViewID then
    self.BindUniFallViewID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Entry.BP_OnEntryInitialized, self, self.OnUniFallView_EntryInitialized)
  end
  self.WidgetBP.EnchantEntry:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Text_EnchantEffect:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011910050))
  self.EnchantDataList = self.CEDataSystem:GetEnchantDataList(self.EquipData)
  self.WidgetBP.UniFallView_Entry:BP_ResetItems(#self.EnchantDataList)
end

function c_UMG_CharacterEquipment_Enchant:OnUniFallView_EntryInitialized(DelegateID, Index, EntryWidget)
  local LuaIndex = Index + 1
  local EnchantData = self.EnchantDataList and self.EnchantDataList[LuaIndex]
  if not EnchantData then
    return
  end
  if 0 ~= EnchantData.EnchantID then
    EntryWidget.Text_Content:SetText(EnchantData.desc)
    EntryWidget.Img_Deco:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local Material = EntryWidget.Img_Smear:GetDynamicMaterial()
    if Material then
      Material:SetScalarParameterValue("DissolveProgress", 0.5)
    end
  else
    EntryWidget.Text_Content:SetText("")
    EntryWidget.Img_Deco:SetVisibility(UE.ESlateVisibility.Collapsed)
    local Material = EntryWidget.Img_Smear:GetDynamicMaterial()
    if Material then
      Material:SetScalarParameterValue("DissolveProgress", 1.0)
    end
  end
  self:ShowEnchantLevel(EntryWidget, EnchantData.CurLevel, EnchantData.MaxLevel)
end

function c_UMG_CharacterEquipment_Enchant:ShowEnchantLevel(EntryWidget, CurLevel, MaxLevel)
  local MaxDotCount = 5
  CurLevel = math.max(0, math.min(CurLevel or 0, MaxLevel or 0))
  MaxLevel = math.max(0, math.min(MaxLevel or 0, MaxDotCount))
  for Index = 1, MaxDotCount do
    local DotWidget = EntryWidget["CharEquipment_Dot_" .. Index]
    if DotWidget then
      if Index <= MaxLevel then
        DotWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        DotWidget.SW_State:SetActiveWidgetIndex(CurLevel >= Index and 1 or 0)
      else
        DotWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_CharacterEquipment_Enchant:UpdateEnchant(msg, IsConfirm)
  if msg and 0 ~= msg.result then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant:UpdateEnchant enchant failed result : " .. tostring(msg.result))
    return
  end
  if IsConfirm then
    self:SetWidgetLuaBindingValue("Btn_Reforge_Text_Info_Text", _SP.MultiLanguageManager:GetLanguageTransData(1011900025))
    self:UpdateEnchantPanel()
    local ResultState = self.CEDataSystem:GetEnchantResultState()
    if ResultState and 0 == ResultState then
      local LuaIndex = #self.EnchantDataList
      for Index, EnchantData in ipairs(self.EnchantDataList) do
        if 0 == EnchantData.EnchantID then
          LuaIndex = Index - 1
          break
        end
      end
      local Widget = self.WidgetBP.UniFallView_Entry:GetEntryWidgetFromItem(LuaIndex - 1)
      if Widget then
        Widget:PlayAnimation(Widget.UnLock)
      end
    end
  else
    local UMGEnchantSelect = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_AcquireEntry")
    if UMGEnchantSelect and UMGEnchantSelect.bIsShow then
      return
    end
    _SP.UIManager:DisableInput("c_UMG_CharacterEquipment_Enchant")
    self.CEDataSystem:PlayEnchantIconAnimation(self, self.OpenEnchantSelect, msg)
  end
end

function c_UMG_CharacterEquipment_Enchant:OpenEnchantSelect(msg)
  _SP.UIManager:EnableInput("c_UMG_CharacterEquipment_Enchant")
  self.CEDataSystem:OpenEnchantResult(msg)
end

function c_UMG_CharacterEquipment_Enchant:UpdateSelectCharacter()
  self.WidgetBinding.RoleSelect_Btn_Switcher_BtnState_ActiveWidgetIndex = 0
  local CharacterInstID = self.CEDataSystem:GetSelectCharacterID()
  local CharacterID = self.PlayerDataModule:GetCharacterIDByInstID(CharacterInstID)
  local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(self.PlayerDataModule:GetCharacterLevel(CharacterInstID))
  self.WidgetBinding.RoleSelect_Btn_Text_RoleName_Text = self.PlayerDataModule:GetCharacterName(CharacterInstID)
  local IconPath = self.PlayerDataModule:GetCharacterHeadIcon(CharacterInstID) or ""
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadAvatarIcon)
  _SP.Logger.Log("c_UMG_CharacterEquipment_Enchant:UpdateSelectCharacter CharacterID : " .. CharacterID .. ", CharacterInstID :" .. CharacterInstID .. ", IconPath : " .. IconPath)
  self.SelectCharacter = CharacterID
  self:SetReforgeBtnState(true)
end

function c_UMG_CharacterEquipment_Enchant:OnLoadAvatarIcon(ImageTexture)
  if not ImageTexture then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant:OnLoadAvatarIcon ImageTexture is nil")
    return
  end
  local ImgWidgetM = self.WidgetBP.RoleSelect_Btn.UMG_Common_Item_Clicle.Img_Hero:GetDynamicMaterial()
  if ImgWidgetM then
    ImgWidgetM:SetTextureParameterValue("BaseTexture", ImageTexture)
  end
end

function c_UMG_CharacterEquipment_Enchant:CheckEnchantCost()
  local ItemCount = self.PlayerDataModule:GetItemCount(self.CostItemID)
  if ItemCount < self.CostItemCount then
    return false, 1
  end
  if 0 ~= self.SelectTableIndex then
    local PlayerDirectItemCount = self.PlayerDataModule:GetItemCount(self.DirectCostItemID)
    if PlayerDirectItemCount < self.DirectCostItemCount then
      return false, 1
    end
    if not (self.SelectCharacter > 0) then
      return false, 4
    end
  end
  if self.CostMoneyType and self.CostMoneyType ~= _SP.DataManager.DataEnumTypeConfig.MoneyType.None then
    local PlayerMoneyCount = self.PlayerDataModule:GetMoneyCountByType(self.CostMoneyType)
    if PlayerMoneyCount < self.CostMoneyCount then
      return false, 2
    end
  end
  return true, 3
end

function c_UMG_CharacterEquipment_Enchant:SetReforgeBtnState(bCanClick)
  local bCanAfford = self:CheckEnchantCost() and bCanClick
  self.WidgetBinding.Btn_Reforge_bDisable = not bCanAfford
  local PlayerMoneyCount = self.PlayerDataModule:GetMoneyCountByType(self.CostMoneyType)
  local MoneyText = PlayerMoneyCount >= self.CostMoneyCount and tostring(self.CostMoneyCount) or table.concat({
    "<CommonItemMidWarn>",
    tostring(self.CostMoneyCount),
    "</>"
  })
  self:SetWidgetLuaBindingLocalizedText("CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text", 1011900031, nil, MoneyText)
end

function c_UMG_CharacterEquipment_Enchant:ChangeRoleSelect(bShowRole)
  self.WidgetBinding.RoleSelect_Btn_Switcher_BtnState_ActiveWidgetIndex = bShowRole and 0 or 1
end

function c_UMG_CharacterEquipment_Enchant:BindEvent_Btn_Reforge_ButtonClickedEvent()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local cost_enough, click_result = self:CheckEnchantCost()
  local event_data
  if type(self.EquipData.TID) == "number" and "number" == type(self.EquipData.UID) then
    event_data = training_module:BorrowReportTable()
    event_data.equipment_id = self.EquipData.TID
    event_data.equipment_uid = self.EquipData.UID
    event_data.click_result = click_result
    training_module:ReportCharacterTraining("Click", "Equipment_System", "Equipment_Enchant_Click", event_data)
  end
  if cost_enough then
    if self.bEnchant then
      self.CEDataSystem:SetOpenEnchantSelect(true)
    end
    local Success = self.PlayerDataModule:Request_EquipmentEnchant(self.EquipData.UID)
    if not Success then
      _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Enchant:Request_EquipmentEnchant fail")
    end
  elseif 1 == click_result then
    training_module:ShowToastWidgetByID(1011900011)
  elseif 2 == click_result then
    training_module:ShowToastWidgetByID(1011900049)
  elseif 4 == click_result then
    training_module:ShowToastWidgetByID(1011910041)
  end
end

function c_UMG_CharacterEquipment_Enchant:BindEvent_RoleSelect_Btn_Btn_Click_OnClicked()
  self.CEDataSystem:OnShowEquipRefineCostList(true, false)
  self.ViewModel:OpenWidget("UMG_CharacterEquipment_Enchant_CharSelect")
end

function c_UMG_CharacterEquipment_Enchant:BindEvent_RoleSelect_Btn_Btn_Chanage_ButtonClickedEvent()
  self.CEDataSystem:OnShowEquipRefineCostList(true, false)
  self.ViewModel:OpenWidget("UMG_CharacterEquipment_Enchant_CharSelect")
end

function c_UMG_CharacterEquipment_Enchant:RightTabClickEvent()
  local Index = self.SelectTableIndex + 1
  if Index > 1 then
    Index = 0
  end
  self:OnTabSwitchClicked(-1, Index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.AudioUtil.PlayAudioAt2DSync(14014)
  end
end

function c_UMG_CharacterEquipment_Enchant:LeftTabClickEvent()
  local Index = self.SelectTableIndex - 1
  if Index < 0 then
    Index = 1
  end
  self:OnTabSwitchClicked(-1, Index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.AudioUtil.PlayAudioAt2DSync(14014)
  end
end

return c_UMG_CharacterEquipment_Enchant
