local It_CSM_CE_EquipInfo = {}

function It_CSM_CE_EquipInfo:OnConstruct()
end

function It_CSM_CE_EquipInfo:OnShow(ParentSubModule, Widget, Tag)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self.ParentSubModule:GetOtherSubModule("OutsideAttribute")
  self.CEDataSystem = self.ParentSubModule:GetSubModuleSystem("CEData")
  self.EquipConfig = {}
  self.SlotConfig = {}
  self.EquipSubAttr = {}
  self.EquipMainAttr = {}
  self.EquipLocked = false
  self.IsMainEquip = false
  self.IsEquipEnchant = self.PlayerDetailDataModule:IsMainEquipmentEnchantFunctionUnlocked()
  self.IconLoader = _SP.UIManager:CreateIconLoader("It_CSM_CE_EquipInfo" .. Tag)
  self.IsShowCompare = false
  if self.BindLockClicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindLockClicked)
  end
  self.BindLockClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Widget.CharEquip_BasicInfo.ItemState.ButtonClickedEvent, self, self.OnClickedLockButton)
  if self.BindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.BindEquipLocked)
  end
  self.BindEquipLocked = self.PlayerDetailDataModule:RegisterEquipmentLockDelegate(self, self.OnShowLocked)
end

function It_CSM_CE_EquipInfo:SetEquipUID(EquipUID, IsShowCompare)
  if not EquipUID or 0 == EquipUID then
    _SP.Logger.LogError("It_CSM_CE_EquipInfo:SetEquipUID EquipUID is nil or 0")
    return
  end
  self.IsShowCompare = IsShowCompare or false
  self:ShowEquipInfo(EquipUID)
  self.Widget.SPScrollBox:ScrollToStart()
end

function It_CSM_CE_EquipInfo:ShowEquipInfo(EquipUID)
  self.EquipUID = EquipUID
  self.EquipData = self.PlayerDetailDataModule:GetEquipmentData(self.EquipUID)
  if not self.EquipData then
    _SP.Logger.LogError("It_CSM_CE_EquipInfo:ShowEquipInfo EquipData is nil, EquipUID: %d", self.EquipUID)
    return
  end
  self.IsMainEquip = self.EquipData.IsMainEquipment
  if self.IsMainEquip then
    self.EquipMaxRefineLv = self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax()
    self.IsEquipRefine = self.PlayerDetailDataModule:IsMainEquipmentRefineFunctionUnlocked()
  else
    self.EquipMaxRefineLv = self.PlayerDetailDataModule:GetSubEquipmentRefineLevelMax()
    self.IsEquipRefine = self.PlayerDetailDataModule:IsSubEquipmentRefineFunctionUnlocked()
  end
  self.EquipLocked = self.EquipData.LockState
  self.Widget.CharEquip_BasicInfo.ItemState:WBPSetActive(self.EquipLocked)
  self.Widget.CharEquip_BasicInfo.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(self.EquipData.Level))
  self:ShowEquipItemInfo()
  self:ShowEquipSlotInfo()
  self:ShowEquipOwnerInfo()
  self:ShowEquipMainAttrInfo()
  self:ShowEquipSubAttrInfo()
  if not self.IsMainEquip then
    self:ShowEquipSuitInfo()
    self.Widget.UMG_DescriptionTitle.Text_Effect:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011900020))
    self.Widget.CharEquip_BasicInfo.Text_Level:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.Widget.CharEquip_BasicInfo.Text_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
    if not self.BindUniFallViewID then
      self.BindUniFallViewID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.Widget.UniFallView_Entry.BP_OnEntryInitialized, self, self.OnUniFallView_EntryInitialized)
    end
    self:OnShowEquipEnchant()
    self.Widget.UMG_DescriptionTitle.Text_Description:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011900017))
  end
end

function It_CSM_CE_EquipInfo:ShowEquipItemInfo()
  if not self.EquipConfig[self.EquipUID] then
    self.EquipConfig[self.EquipUID] = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, self.EquipData.ItemTID)
  end
  local EquipItemConfig = self.EquipConfig[self.EquipUID]
  if not EquipItemConfig or not EquipItemConfig.Name then
    _SP.Logger.LogCfgError("C_ItemUITable", self.EquipData.ItemTID, nil, "It_CSM_CE_EquipInfo:ShowEquipInfo EquipItemConfig is nil, ItemTID: %d", self.EquipData.ItemTID)
    return
  end
  self.Widget.CharEquip_BasicInfo.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(EquipItemConfig.Name))
  self.Widget.CharShow_PropDescription.Text_PropDescription:SetText(_SP.MultiLanguageManager:GetLanguageTransData(EquipItemConfig.BackgroundDesc))
  self.Widget.CharEquip_BasicInfo.ItemState:SetVisibility(self.IsShowCompare and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  local EquipStateText = _SP.MultiLanguageManager:GetLanguageTransData(self.IsShowCompare and 1011900024 or 1011900014)
  self.Widget.CharEquip_EquipState.Text_Equipped:SetText(EquipStateText)
end

function It_CSM_CE_EquipInfo:ShowEquipSlotInfo()
  local SlotConfig = {}
  if not self.SlotConfig[self.EquipUID] then
    self.SlotConfig[self.EquipUID] = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSlotTable, self.EquipData.Slot)
  end
  SlotConfig = self.SlotConfig[self.EquipUID]
  if not SlotConfig or not SlotConfig.Name then
    _SP.Logger.LogCfgError("C_EquipmentSlotTable", self.EquipData.Slot, nil, "It_CSM_CE_EquipInfo:ShowEquipInfo SlotConfig is nil, Slot: %d", self.EquipData.Slot)
    return
  end
  self.Widget.CharEquip_BasicInfo.Text_Parts:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SlotConfig.Name))
end

function It_CSM_CE_EquipInfo:ShowEquipOwnerInfo()
  if self.EquipData.OwnerUID and 0 ~= self.EquipData.OwnerUID then
    self.Widget.CharEquip_EquipState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.IsShowCompare then
      self.Widget.CharEquip_EquipState.Text_Equipped:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900118))
      self.Widget.CharEquip_EquipState.Icon_Head:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.Widget.CharEquip_EquipState.Text_Equipped:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900117))
      self.Widget.CharEquip_EquipState.Icon_Head:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local OwnerIconName = self.PlayerDetailDataModule:GetCharacterHeadIcon(self.EquipData.OwnerUID)
      local headIconPath = OwnerIconName
      self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadHeadIcon)
    end
  else
    self.Widget.CharEquip_EquipState:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_CE_EquipInfo:OnLoadHeadIcon(Image)
  if Image and self.Widget then
    local headMaterial = self.Widget.CharEquip_EquipState.Icon_Head:GetDynamicMaterial()
    headMaterial:SetTextureParameterValue("BaseTexture", Image)
  end
end

function It_CSM_CE_EquipInfo:ShowEquipMainAttrInfo()
  self.EquipMainAttr = self.EquipData.MainAttributes
  if not self.BindMainAttr then
    self.BindMainAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_PrimaryAttr.BP_OnEntryInitialized, self, self.OnMainAttrEntryInitialized)
  end
  local EquipDataLen = self.EquipMainAttr and _SP.SPUtil.CountTableNum(self.EquipMainAttr) or 0
  if 0 == EquipDataLen then
    _SP.Logger.LogWarn("It_CSM_CE_EquipInfo:ShowEquipSubAttrInfo EquipMainAttr is nil, EquipUID: %d", self.EquipUID)
    return
  end
  self.Widget.UniFallView_PrimaryAttr:BP_ResetItems(EquipDataLen)
end

function It_CSM_CE_EquipInfo:OnMainAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local EquipMainAttr = self.EquipMainAttr[Index]
  if not EquipMainAttr then
    _SP.Logger.LogWarn("It_CSM_CE_EquipInfo:OnSubAttrEntryInitialized EquipSubAttr is nil, Index: %d", Index)
    return
  end
  local EquipMainAttrConfig = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, EquipMainAttr)
  if not EquipMainAttrConfig or not EquipMainAttrConfig.ShowName then
    _SP.Logger.LogWarn("It_CSM_CE_EquipInfo:OnSubAttrEntryInitialized EquipSubAttrConfig is nil, AttributeType: %s", tostring(EquipMainAttr.Type))
    return
  end
  Widget.Text_Attribute:SetText(EquipMainAttrConfig.ShowName)
  Widget.WidgetSwitcher:SetActiveWidgetIndex(0)
  Widget.Text_AttributeValue:SetText(EquipMainAttrConfig.Value)
  local AttributeIconPath = self.ParentSubModule.SubModuleConfig.IconPath.AttributeIconPath .. EquipMainAttrConfig.Icon .. "." .. EquipMainAttrConfig.Icon
  Widget.Image_AttributeIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.IconLoader:LoadIcon(AttributeIconPath, self, self.OnLoadMainAttrIcon, Index)
end

function It_CSM_CE_EquipInfo:OnLoadMainAttrIcon(Image, Index)
  local Widget = self.Widget.UniFallView_PrimaryAttr:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function It_CSM_CE_EquipInfo:ShowEquipSubAttrInfo()
  self.EquipSubAttr = self.EquipData.SubAttributes
  if not self.BindSubAttr then
    self.BindSubAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnSubAttrEntryInitialized)
  end
  local EquipDataLen = self.EquipSubAttr and _SP.SPUtil.CountTableNum(self.EquipSubAttr) or 0
  if 0 == EquipDataLen then
    _SP.Logger.LogWarn("It_CSM_CE_EquipInfo:ShowEquipSubAttrInfo EquipSubAttr is nil, EquipUID: %d", self.EquipUID)
    return
  end
  self.Widget.UniFallView_SecondaryAttr:BP_ResetItems(EquipDataLen)
end

function It_CSM_CE_EquipInfo:OnSubAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local EquipSubAttr = self.EquipSubAttr[Index]
  if not EquipSubAttr then
    _SP.Logger.LogWarn("It_CSM_CE_EquipInfo:OnSubAttrEntryInitialized EquipSubAttr is nil, Index: %d", Index)
    return
  end
  local EquipSubAttrConfig = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, EquipSubAttr)
  if not EquipSubAttrConfig or not EquipSubAttrConfig.ShowName then
    _SP.Logger.LogWarn("It_CSM_CE_EquipInfo:OnSubAttrEntryInitialized EquipSubAttrConfig is nil, AttributeType: %s", tostring(EquipSubAttr.Type))
    return
  end
  Widget.Text_Attribute:SetText(EquipSubAttrConfig.ShowName)
  Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
  Widget.Text_AttributeValue:SetText(EquipSubAttrConfig.Value)
  if self.IsEquipRefine then
    Widget.Switcher_Item:SetActiveWidgetIndex(0)
    local EquipRefineLv = self.EquipData:GetRefineLevel(Index)
    for i = 1, self.EquipMaxRefineLv do
      if i <= EquipRefineLv then
        Widget.Refine_Item["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Refine_Item["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  else
    Widget.Switcher_Item:SetActiveWidgetIndex(1)
    local AttributeIconPath = self.ParentSubModule.SubModuleConfig.IconPath.AttributeIconPath .. EquipSubAttrConfig.Icon .. "." .. EquipSubAttrConfig.Icon
    self.IconLoader:LoadIcon(AttributeIconPath, self, self.OnLoadSubAttrIcon, Index)
  end
end

function It_CSM_CE_EquipInfo:OnLoadSubAttrIcon(Image, Index)
  local Widget = self.Widget.UniFallView_SecondaryAttr:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function It_CSM_CE_EquipInfo:ShowEquipSuitInfo()
  if not self.BindSuitID then
    self.BindSuitID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_SetEffect.BP_OnEntryInitialized, self, self.OnSuitEffectEntryInitialized)
  end
  local SuitID = self.EquipData.SuitTID
  if not SuitID or 0 == SuitID then
    _SP.Logger.LogWarn("It_CSM_CE_EquipInfo:ShowEquipSuitInfo SuitID is nil or 0, EquipUID: %d", self.EquipUID)
    return
  end
  self.SuitData = {}
  local SuitList = self.CEDataSystem:OnGetSuitList()
  if SuitList and _SP.SPUtil.CountTableNum(SuitList) > 0 then
    for _, v in ipairs(SuitList) do
      if v.TID == SuitID then
        self.SuitData[#self.SuitData + 1] = v
      end
    end
  end
  local SuitListLen = _SP.SPUtil.CountTableNum(self.SuitData)
  if 0 == SuitListLen then
    local SuitData = self.PlayerDetailDataModule:GetEquipmentSuitDisplayData(SuitID)
    if not SuitData then
      _SP.Logger.LogWarn("It_CSM_CE_EquipInfo:ShowEquipSuitInfo SuitData is nil, SuitID: %d", SuitID)
      return
    end
    self.SuitData[1] = {
      desc = SuitData.effect_list[1].desc,
      pieceCount = SuitData.effect_list[1].piece_count,
      TID = SuitData.id,
      EquipNum = 0,
      name = SuitData.name,
      is_active = false
    }
  end
  SuitListLen = _SP.SPUtil.CountTableNum(self.SuitData)
  if 0 == SuitListLen then
    _SP.Logger.Log("It_CSM_CE_EquipInfo:ShowEquipSuitInfo SuitListLen is 0, SuitID: %d", SuitID)
    self.Widget.Panel_Effect:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.UMG_DescriptionTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self.Widget.Panel_Effect:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.Widget.UMG_DescriptionTitle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local EntryLen = self.Widget.UniFallView_SetEffect:GetEntryListNum()
  self.Widget.UniFallView_SetEffect:BP_ResetItems(SuitListLen)
end

function It_CSM_CE_EquipInfo:OnSuitEffectEntryInitialized(DeleID, i, Widget)
  if not Widget then
    return
  end
  i = i + 1
  local SuitEffect = self.SuitData[i]
  if not SuitEffect then
    _SP.Logger.LogWarn("It_CSM_CE_EquipInfo:OnSuitEffectEntryInitialized SuitEffect is nil, Index: %d", i)
    return
  end
  local count = SuitEffect.EquipNum >= SuitEffect.pieceCount and SuitEffect.pieceCount or SuitEffect.EquipNum
  local EffectName = SuitEffect.name
  Widget.Text_EffectName:SetText(EffectName)
  local NumText = count .. "/" .. SuitEffect.pieceCount
  Widget.Text_Effect_Num:SetText(NumText)
  Widget.Text_EffectDesc:SetText(SuitEffect.desc)
  local LinearColorList = Widget.TextColor:ToTable()
  if SuitEffect.is_active then
    Widget.Text_EffectName:SetColorAndOpacity(LinearColorList[2])
    Widget.Text_Effect_Num:SetColorAndOpacity(LinearColorList[2])
    Widget.Text_EffectDesc:SetColorAndOpacity(LinearColorList[3])
    Widget.Img_Activated:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Img_Activated_Des:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Text_EffectName:SetColorAndOpacity(LinearColorList[1])
    Widget.Text_Effect_Num:SetColorAndOpacity(LinearColorList[1])
    Widget.Text_EffectDesc:SetColorAndOpacity(LinearColorList[1])
    Widget.Img_Activated:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_Activated_Des:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_CE_EquipInfo:OnShowEquipEnchant()
  local EquipTID = self.EquipData.ItemTID
  self.Widget.SkillTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not EquipTID then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnShowEquipEnchant EquipTID   is nil")
    return
  end
  local MainEquipAffixData = self.PlayerDetailDataModule:GetMainEquipmentClientConfig(EquipTID)
  if not MainEquipAffixData then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnShowEquipEnchant MainEquipAffixData   is nil")
    return
  end
  self.Widget.SkillTitle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.Widget.SkillTitle.Text_SkillTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.Widget.SkillTitle.Text_SkillDesc:SetText(self.PlayerDetailDataModule:GetMainEquipmentAffixDesc(EquipTID, true))
  self.Widget.Text_EnchantEffect:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011910047))
  self.Widget.EnchantEntry:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not self.IsEquipEnchant or not self.EquipData:HasAnyEnchant() then
    return
  end
  self.Widget.EnchantEntry:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.EnchantDataList = self.CEDataSystem:GetEnchantDataList(self.EquipData)
  self.Widget.UniFallView_Entry:BP_ResetItems(#self.EnchantDataList)
end

function It_CSM_CE_EquipInfo:OnUniFallView_EntryInitialized(DelegateID, Index, EntryWidget)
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

function It_CSM_CE_EquipInfo:ShowEnchantLevel(EntryWidget, CurLevel, MaxLevel)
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

function It_CSM_CE_EquipInfo:OnShowLocked(UID, Locked)
  self.EquipLocked = Locked
  local text = Locked and 1011900041 or 1011900040
  self.ParentSubModule:GetTrainingModule():ShowToastWidgetByID(text)
  self.Widget.CharEquip_BasicInfo.ItemState:WBPSetActive(self.EquipLocked)
end

function It_CSM_CE_EquipInfo:OnClickedLockButton()
  self.PlayerDetailDataModule:Request_EquipmentLock(self.EquipUID, not self.EquipLocked)
end

function It_CSM_CE_EquipInfo:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.BindSubAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindSubAttr)
    self.BindSubAttr = nil
  end
  if self.BindMainAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindMainAttr)
    self.BindMainAttr = nil
  end
  if self.BindSuitID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindSuitID)
  end
  self.BindSuitID = nil
  if self.BindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.BindEquipLocked)
    self.BindEquipLocked = nil
  end
  if self.BindLockClicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindLockClicked)
    self.BindLockClicked = nil
  end
  if self.BindUniFallViewID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindUniFallViewID)
    self.BindUniFallViewID = nil
  end
  self.EquipConfig = {}
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
  self.CEDataSystem = nil
  self.OutsideAttributeModule = nil
end

return It_CSM_CE_EquipInfo
