local c_UMG_CharacterEquipment = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")
local DefaultAttrList = {
  [1] = {Type = "MAXHP", Value = "0"},
  [2] = {Type = "ATK", Value = "+0"},
  [3] = {Type = "DEF", Value = "0"}
}
local SpecialAtrrMap = {
  [_SP.DataManager.DataEnumTypeConfig.Attr_Enum.ATK] = true,
  [_SP.DataManager.DataEnumTypeConfig.Attr_Enum.DEF] = true,
  [_SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP] = true
}

function c_UMG_CharacterEquipment:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BtnChange_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnChange_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_OneClickAssembly_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_OneClickAssembly_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_DescriptionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_DescriptionTitle_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Info_Btn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Equip_Core_SizeBox_Story_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_OneClickAssembly_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnChange_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_OneClickAssembly_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnChange_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NoEffect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.EquipDataList = {}
  self.EquipSlot = {
    [1] = self.WidgetBP.Equip_1,
    [2] = self.WidgetBP.Equip_2,
    [3] = self.WidgetBP.Equip_3,
    [4] = self.WidgetBP.Equip_4
  }
  self.EquipAttrList = {}
  self.EquipSuitList = {}
  self.IsServerCharacter = true
  self.EquipSlotTable = {}
  self.AutoWearCache = {}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CEDataSystem = self.ParentSubModule:GetSubModuleSystem("CEData")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BindEquipAttrID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_PrimaryAttr.BP_OnEntryInitialized, self, self.RefreshAttrList)
  self.BindReEquipAttrID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_PrimaryAttr.BP_OnEntryReleased, self, self.ReleasedAttrList)
  self.BindEquipSuitID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Suit.BP_OnEntryInitialized, self, self.RefreshSuitList)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_OneClickAssembly, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.BtnChange, 1, false)
  self:SetWidgetLuaBindingLocalizedText("Text_EffectName_Text", 1010900095)
  self:SetWidgetLuaBindingLocalizedText("UMG_DescriptionTitle_Text_Effect_Text", 1011900020)
  self:SetWidgetLuaBindingLocalizedText("Info_Btn_UMG_InputPrompt_Txt_Key_Text", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("BtnChange_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Equip_Core_SizeBox_Story_UMG_InputPrompt_Txt_Key_Text", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("Btn_OneClickAssembly_Key_Console_WBPText", 1000001003)
  self:SetEquipmentObserver()
end

function c_UMG_CharacterEquipment:SetEquipmentObserver()
  local CharacterTrainingModule = self:GetOtherSubModule("CharacterTraining")
  if CharacterTrainingModule then
    local CharacterTrainingModel = CharacterTrainingModule:GetViewModel()
    if CharacterTrainingModel then
      local CharacterShowController = CharacterTrainingModel:GetWidgetLuaObject("UMG_CharacterShow_Main")
      if CharacterShowController then
        self.CharacterShowWidget = CharacterShowController.WidgetBP
        if self.CharacterShowWidget and self.CharacterShowWidget.UMG_CharacterShow_Tab then
          _SP.UIManager:AddSelfFocusObserverView(self.CharacterShowWidget.UMG_CharacterShow_Tab, self.WidgetBP.Btn_OneClickAssembly, self.WidgetBP.BtnChange, self.WidgetBP.Info_Btn, self.WidgetBP.Equip_Core.SizeBox_Story)
        end
      end
    end
  end
end

function c_UMG_CharacterEquipment:DestoryEquipmentObserver()
  if self.CharacterShowWidget and self.CharacterShowWidget.UMG_CharacterShow_Tab then
    _SP.UIManager:RemoveSelfFocusObserverView(self.CharacterShowWidget.UMG_CharacterShow_Tab, self.WidgetBP.Btn_OneClickAssembly, self.WidgetBP.BtnChange, self.WidgetBP.Info_Btn, self.WidgetBP.Equip_Core.SizeBox_Story)
  end
end

function c_UMG_CharacterEquipment:OnUnInitialize()
  self:DestoryEquipmentObserver()
  if self.MainEquipObj then
    self.MainEquipObj:OnDestroy()
    self.MainEquipObj = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:UnRegisterContent(self, true)
  end
  if nil ~= training_module and nil ~= training_module.RedDotUI and nil ~= self.canWearRedDotRegisterId then
    training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.canWearRedDotRegisterId)
  end
  if self.BindEquipAttrID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindEquipAttrID)
    self.BindEquipAttrID = nil
  end
  if self.BindReEquipAttrID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindReEquipAttrID)
    self.BindReEquipAttrID = nil
  end
  if self.BindEquipSuitID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindEquipSuitID)
    self.BindEquipSuitID = nil
  end
  self:OnUnInitializeEntryList()
end

function c_UMG_CharacterEquipment:OnShow()
  self.WidgetBinding.BtnChange_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900001)
  self:SetWidgetLuaBindingLocalizedText("Btn_OneClickAssembly_Text_Info_Text", 1011910039)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:RegisterContent(self)
  for i = 1, 4 do
    local EquipSlotWidget = self.EquipSlot[i]
    local EquipSlotObj = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.EquipSlotClass).New(self.ParentSubModule, EquipSlotWidget, i)
    self.EquipSlotTable[i] = EquipSlotObj
  end
  if not self.MainEquipObj then
    self.MainEquipObj = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.EquipMainClass).New(self.ParentSubModule, self.WidgetBP.Equip_Core, 1)
  end
  self.CEDataSystem:OnSetEquipSuit()
  self.OnEquipWear = self.PlayerDetailDataModule:RegisterEquipmentWearDelegate(self, self.OnEquipmentWear)
  self.OnEquipUnWear = self.PlayerDetailDataModule:RegisterEquipmentUnWearDelegate(self, self.UpdataCharacterEquipment)
  self:UpdataCharacterEquipment()
end

function c_UMG_CharacterEquipment:OnHidden()
  if self.OnEquipWear then
    self.PlayerDetailDataModule:UnRegisterEquipmentWearDelegate(self.OnEquipWear)
    self.OnEquipWear = nil
  end
  if self.OnEquipUnWear then
    self.PlayerDetailDataModule:UnRegisterEquipmentUnWearDelegate(self.OnEquipUnWear)
    self.OnEquipUnWear = nil
  end
  for _, EquipSlotObj in pairs(self.EquipSlotTable) do
    if EquipSlotObj then
      EquipSlotObj:OnDestroy()
    end
  end
  self.EquipSlotTable = {}
end

function c_UMG_CharacterEquipment:Common_Out_OnAnimationEnd()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:UnRegisterContent(self)
  end
  c_UMG_CharacterEquipment.Super.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_CharacterEquipment:OnCurrentCharacterChanged(curCharacterData, beforeCharacterData)
  self:PlayAnimation("Switch_In")
  self:UpdataCharacterEquipment()
end

function c_UMG_CharacterEquipment:OnEquipmentWear(msg)
  if 0 == msg.result and #self.AutoWearCache > 0 then
    local found = false
    for i = #self.AutoWearCache, 1, -1 do
      if self.AutoWearCache[i] == msg.uid then
        self.AutoWearCache[i] = nil
        found = true
      end
    end
    if found then
      local equipment_data = self.PlayerDetailDataModule:GetEquipmentData(msg.uid)
      if nil ~= equipment_data then
        if equipment_data.Slot == self.PlayerDetailDataModule:GetMainEquipmentSlot() then
          self.MainEquipObj.Widget:PlayAnimation(self.MainEquipObj.Widget.Anim_Assembly)
        else
          local equip_slot = self.EquipSlotTable[equipment_data.Slot]
          if nil ~= equip_slot then
            equip_slot.Widget:PlayAnimation(equip_slot.Widget.Anim_Assembly)
          end
        end
      end
      if #self.AutoWearCache < 1 then
        self:PlayAnimation("Anim_Assembly")
      end
    end
  end
  self:UpdataCharacterEquipment()
end

function c_UMG_CharacterEquipment:UpdataCharacterEquipment()
  local curCharacterData = self:GetCurrentCharacterData()
  if curCharacterData then
    self.IsServerCharacter = curCharacterData:IsServerData()
    self:OnShowTempCharacter()
  end
  local curInstID = self:GetCurrentCharacterInstID()
  if not curInstID then
    _SP.Logger.LogError("c_UMG_CharacterEquipment:UpdataCharacterEquipment curInstID is nil ")
    return
  end
  local CharacterEquipData = self.PlayerDetailDataModule:GetCharacterEquipmentData(curInstID)
  if not CharacterEquipData then
    _SP.Logger.LogError("c_UMG_CharacterEquipment:UpdataCharacterEquipment CharacterEquipData is nil ")
    return
  end
  self.EquipDataList = CharacterEquipData.EquipmentDataMap
  self:OnShowEquip()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module and nil ~= training_module.RedDotUI then
    if nil ~= self.canWearRedDotRegisterId then
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.canWearRedDotRegisterId)
    end
    self.canWearRedDotRegisterId = training_module.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Equipment_CanWear, self.WidgetBP.Btn_OneClickAssembly.UMG_Common_RedDot, curInstID)
  end
end

function c_UMG_CharacterEquipment:OnShowTempCharacter()
  if self.IsServerCharacter then
    self.WidgetBinding.BtnChange_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:SetWidgetLuaBindingValue("Btn_OneClickAssembly_Visibility", UE.ESlateVisibility.Visible)
  else
    self.WidgetBinding.BtnChange_Visibility = UE.ESlateVisibility.Collapsed
    self:SetWidgetLuaBindingValue("Btn_OneClickAssembly_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterEquipment:OnShowEquip()
  self:OnInitEquipSlot()
  self:OnShowEquipDetails()
end

function c_UMG_CharacterEquipment:OnInitEquipSlot()
  self.IsNoExistEquip = true
  for i = 1, 4 do
    local EquipData = self.EquipDataList[i]
    local EquipSlotObj = self.EquipSlotTable[i]
    EquipSlotObj:SetEquipData(EquipData)
    self.IsNoExistEquip = self.IsNoExistEquip and not EquipData
  end
  if self.MainEquipObj then
    self.MainEquipObj:SetEquipData(self.EquipDataList[5])
  end
end

function c_UMG_CharacterEquipment:OnShowEquipDetails()
  self.CEDataSystem:OnSetEquipSuit()
  local SuitList = {}
  for _, v in ipairs(self.CEDataSystem:OnGetSuitList()) do
    if v.is_active and v.EquipNum == v.pieceCount then
      SuitList[#SuitList + 1] = v
    end
  end
  self.EquipSuitList = SuitList
  self.EquipAttrList = self.PlayerDetailDataModule:GetCharacterEquipmentAttributeDisplayList(self:GetCurrentCharacterInstID(), SpecialAtrrMap) or {}
  self:OnShowEquipSuit()
  self:OnShowEquipAttr()
end

function c_UMG_CharacterEquipment:OnShowEquipAttr()
  local IsShowAttr = not self.IsNoExistEquip
  local Visibility = IsShowAttr and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP.Info_Btn:SetVisibility(Visibility)
  self.WidgetBP.List_PrimaryAttr:SetVisibility(Visibility)
  self.WidgetBP.Overlay_AttrTitle:SetVisibility(Visibility)
  if not IsShowAttr then
    self.WidgetBP.SW_State:SetActiveWidgetIndex(1)
    self.WidgetBP.UMG_DescriptionTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("Text_NoEffect_Text", 1011910048)
    return
  end
  local EquipAttrNum = _SP.SPUtil.CountTableNum(self.EquipAttrList)
  self.WidgetBP.List_PrimaryAttr:BP_ResetItems(EquipAttrNum)
end

function c_UMG_CharacterEquipment:RefreshAttrList(DeleID, Index, Widget)
  local LuaIndex = Index + 1
  local EquipAttrConfig = self.EquipAttrList[LuaIndex]
  if not EquipAttrConfig then
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment:RefreshAttrList EquipAttrConfig is nil ")
    return
  end
  Widget.WidgetSwitcher:SetActiveWidgetIndex(0)
  Widget.Text_Attribute:SetText(EquipAttrConfig.ShowName)
  Widget.Text_AttributeValue:SetText(EquipAttrConfig.Value)
  Widget.Image_AttributeIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local iconPath = self.ParentSubModule.SubModuleConfig.IconPath.AttributeIconPath .. EquipAttrConfig.Icon .. "." .. EquipAttrConfig.Icon
  self.IconLoader:LoadIcon(iconPath, self, self.OnLoadAttrIcon, Index)
end

function c_UMG_CharacterEquipment:ReleasedAttrList(DeleID, Index, Widget)
  if Widget then
    Widget.Image_AttributeIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_CharacterEquipment:OnUnInitializeEntryList()
  local WidgetList = self.WidgetBP.List_PrimaryAttr
  if not WidgetList then
    return
  end
  local num = WidgetList:GetListItems()
  for i = 1, num do
    local Widget = WidgetList:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:ReleasedAttrList(-1, i - 1, Widget)
    end
  end
end

function c_UMG_CharacterEquipment:OnLoadAttrIcon(ImageTexture, Index)
  local Widget = self.WidgetBP.List_PrimaryAttr:GetEntryWidgetFromItem(Index)
  if ImageTexture and Widget then
    Widget.Image_AttributeIcon:SetBrushFromTexture(ImageTexture)
  end
end

function c_UMG_CharacterEquipment:OnShowEquipSuit()
  local SuitNum = _SP.SPUtil.CountTableNum(self.EquipSuitList)
  if 0 == SuitNum then
    self.WidgetBP.SW_State:SetActiveWidgetIndex(1)
    self:SetWidgetLuaBindingLocalizedText("Text_NoEffect_Text", 1011910049)
    return
  end
  self.WidgetBP.SW_State:SetActiveWidgetIndex(0)
  self.WidgetBP.UMG_DescriptionTitle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.List_Suit:BP_ResetItems(SuitNum)
end

function c_UMG_CharacterEquipment:RefreshSuitList(DeleID, Index, Widget)
  local LuaIndex = Index + 1
  local SuitData = self.EquipSuitList[LuaIndex]
  if not SuitData then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment:RefreshSuitList SuitData is nil, Index: %d", Index)
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Widget.Text_EffectName:SetText(SuitData.name)
  Widget.Text_Effect_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Text_Effect_Num:SetText(SuitData.EquipNum .. "/" .. SuitData.pieceCount)
  Widget.Img_Activated:SetVisibility(SuitData.is_active and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Panel_Description:SetVisibility(SuitData.is_active and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if SuitData.is_active then
    local DescText = SuitData.desc
    Widget.Text_EffectDesc:SetText(DescText)
  end
end

function c_UMG_CharacterEquipment:BindEvent_BtnChange_ButtonClickedEvent()
  self.CEDataSystem:OnSetCurEquipSlot(1)
  local EquipData = self.EquipDataList[1]
  if EquipData then
    self.CEDataSystem:OnSetCurEquipUID(EquipData.UID)
  end
  self.CEDataSystem:SwitchToEquipmentWear()
end

function c_UMG_CharacterEquipment:BindEvent_Info_Btn_Btn_AttrDetails_OnClicked()
  local ActiveParams = {
    DisplayEntry = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment,
    BriefDataMap = self.PlayerDetailDataModule:GetCharacterEquipmentAttributeMap(self:GetCurrentCharacterInstID()),
    IsFull = 1
  }
  local Reason = "Character"
  _SP.SystemFunctionController:SwitchGroupByUserOperation("OutsideAttributeDisplayList", ActiveParams, Reason)
end

function c_UMG_CharacterEquipment:BindEvent_Btn_OneClickAssembly_ButtonClickedEvent()
  _SP.SPUtil.ResetTable(self.AutoWearCache)
  if not self.PlayerDetailDataModule:Request_EquipmentAutoWear(self:GetCurrentCharacterInstID(), self.AutoWearCache) then
    self:GetTrainingModule():ShowToastWidgetByID(1011910038)
  end
end

return c_UMG_CharacterEquipment
