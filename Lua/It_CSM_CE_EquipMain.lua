local It_CSM_CE_EquipMain = {}

function It_CSM_CE_EquipMain:OnConstruct(ParentSubModule, Widget, Slot)
  if not Widget then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnConstruct Widget is nil")
    return
  end
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.Slot = Slot
  self.PlayerDetailDataModule = ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnConstruct PlayerDetailDataModule is nil")
    return
  end
  self.CEDataSystem = ParentSubModule:GetSubModuleSystem("CEData")
  if not self.CEDataSystem then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnConstruct CEDataSystem is nil")
    return
  end
  self.Popup = ParentSubModule:GetOtherSubModule("Popup")
  if not self.Popup then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnConstruct Popup is nil")
    return
  end
  if self.BindClickEvent then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickEvent)
  end
  self.BindClickEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Exhibit_Core_Item.Btn_Add.OnClicked, self, self.OnEquipClicked)
  if self.BindChangeStroyClickEvent then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindChangeStroyClickEvent)
  end
  self.BindChangeStroyClickEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.SizeBox_Story.Btn_Switch.OnClicked, self, self.OnChangeStroyClick)
  self.BindUniFallViewID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.Widget.UniFallView_Entry.BP_OnEntryInitialized, self, self.OnUniFallView_EntryInitialized)
  self.EquipConfig = {}
  self.IsShowStroy = false
  self.EquipData = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader("It_CSM_CE_EquipMain" .. Slot)
  self.ChangeStoryID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Widget.ChangeStoryEvent, self, self.ChangeEffectTextEvent)
end

function It_CSM_CE_EquipMain:SetEquipData(EquipData)
  local CurCharacterData = self.ParentSubModule:GetCurrentCharacterData()
  self.IsServerCharacter = nil == CurCharacterData or CurCharacterData:IsServerData()
  if not EquipData or 0 == _SP.SPUtil.CountTableNum(EquipData) then
    _SP.Logger.Log("It_CSM_CE_EquipMain:SetEquipUID EquipData is nil ")
    self.Widget.Text_None:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011910043) or "\230\156\170\233\133\141\231\189\174")
    self.Widget.Exhibit_Core_Item.Switcher_Empty:SetActiveWidgetIndex(1)
    self.Widget.Switcher_Empty:SetActiveWidgetIndex(1)
    return
  end
  self.Widget.Exhibit_Core_Item.Switcher_Empty:SetActiveWidgetIndex(0)
  self.Widget.Switcher_Empty:SetActiveWidgetIndex(0)
  self.EquipData = EquipData
  self:ShowEquipInfo()
end

function It_CSM_CE_EquipMain:ShowEquipInfo()
  local TitleText = _SP.MultiLanguageManager:GetLanguageTransData(1320000020) or "\230\156\170\233\133\141\231\189\174"
  self.Widget.Text_Title:SetText(TitleText)
  local EquipName = self.EquipData:GetName() or ""
  self.Widget.Text_EquipName:SetText(EquipName)
  local iconPath = self.EquipData:GetIconPath()
  if iconPath then
    self.IconLoader:LoadIcon(iconPath, self, self.OnLoadEquipIcon, "Img_Icon")
  end
  local Img_LightColor = self.Widget.QualityColor
  if self.Widget.ImageItemBg_Quality and Img_LightColor then
    local ItemID = self.EquipData.ItemTID or 0
    local EquipItemConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemID)
    if not EquipItemConfig or not EquipItemConfig.Rare then
      _SP.Logger.LogCfgError("C_ItemUITable", ItemID, nil, "It_CSM_CE_EquipSlot:ShowEquipInfo EquipItemConfig is nil, ItemTID: %d", self.EquipData.ItemTID)
      return
    end
    self.Widget.ImageItemBg_Quality:SetColorAndOpacity(Img_LightColor[EquipItemConfig.Rare])
  end
  local isEquipRefine = self.PlayerDetailDataModule:IsMainEquipmentRefineFunctionUnlocked()
  if isEquipRefine then
    self.Widget.UMG_Attributey_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:ShowEquipRefine()
  else
    self.Widget.UMG_Attributey_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local isEquipEnchant = self.PlayerDetailDataModule:IsMainEquipmentEnchantFunctionUnlocked()
  if isEquipEnchant then
    self:OnShowEquipEnchant()
  else
    self.Widget.EnchantEffect:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.CharrEquipment_StoryText:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.Widget.SizeBox_ResultSelectText:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:OnShowEquipSkill()
end

function It_CSM_CE_EquipMain:ShowSwitchBtn(bShow)
  self.Widget.SizeBox_Story:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.Widget.Exhibit_Core_Item.Btn_Add:SetVisibility(bShow and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function It_CSM_CE_EquipMain:ShowEquipRefine()
  local EquipRefineLvs = self.EquipData and self.EquipData.RefineLevels or {}
  local EquipRefineLv = 0
  for i = 1, #EquipRefineLvs do
    EquipRefineLv = EquipRefineLv + EquipRefineLvs[i]
  end
  local EquipRefineMax = self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax()
  EquipRefineMax = math.floor(EquipRefineMax * #EquipRefineLvs)
  local EquipRefineMin = self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMin()
  local Widget = self.Widget.UMG_Attributey_Item
  local Index = 0
  if EquipRefineLv <= EquipRefineMin then
    Index = 0
  elseif EquipRefineLv >= EquipRefineMax then
    Index = 5
  else
    Index = 3
  end
  for i = 1, 5 do
    if i <= Index then
      Widget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function It_CSM_CE_EquipMain:OnShowEquipEnchant()
  if not self.EquipData then
    return
  end
  local EquipTID = self.EquipData.ItemTID
  if not EquipTID then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnShowEquipEnchant EquipTID is nil")
    return
  end
  local MainEquipAffixData = self.PlayerDetailDataModule:GetMainEquipmentClientConfig(EquipTID)
  if not MainEquipAffixData then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnShowEquipEnchant MainEquipAffixData is nil")
    return
  end
  if self.IsShowStroy then
    local EnchantID = self.EquipData:GetEnchantID(1)
    if EnchantID > 0 then
      local EnchantBackstoryID = self.CEDataSystem:GetStoryText(self.EquipData)
      if EnchantBackstoryID then
        self.Widget.CharrEquipment_StoryText.Text_Story:SetText(_SP.MultiLanguageManager:GetLanguageTransData(EnchantBackstoryID))
      end
      self.Widget.CharrEquipment_StoryText.Smear:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.Widget.CharrEquipment_StoryText:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.Widget.Text_EnchantEffect:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.Widget.EnchantEffect:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.Widget.CharrEquipment_StoryText:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.Widget.Text_EnchantEffect:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.Widget.EnchantEffect:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.Widget.UniFallView_Entry:BP_ResetItems(#self.EnchantDataList)
    end
  else
    self.Widget.CharrEquipment_StoryText:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.EnchantEffect:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.Text_EnchantEffect:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.Text_EnchantEffect:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011910046))
    self.EnchantDataList = self.CEDataSystem:GetEnchantDataList(self.EquipData)
    self.Widget.UniFallView_Entry:BP_ResetItems(#self.EnchantDataList)
  end
end

function It_CSM_CE_EquipMain:OnUniFallView_EntryInitialized(DelegateID, Index, EntryWidget)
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

function It_CSM_CE_EquipMain:ShowEnchantLevel(EntryWidget, CurLevel, MaxLevel)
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

function It_CSM_CE_EquipMain:OnShowEquipSkill()
  if not self.EquipData then
    return
  end
  local EquipTID = self.EquipData.ItemTID
  if not EquipTID then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnShowEquipSkill EquipTID is nil")
    return
  end
  local MainEquipAffixData = self.PlayerDetailDataModule:GetMainEquipmentClientConfig(EquipTID)
  if not MainEquipAffixData then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnShowEquipSkill MainEquipAffixData is nil")
    return
  end
  local SkillWidget = self.Widget.UMG_Skill
  if self.IsShowStroy then
    local BtnText = _SP.MultiLanguageManager:GetLanguageTransData(1011900050) or "\230\156\170\233\133\141\231\189\174"
    self.Widget.SizeBox_Story.Text_Switch:SetText(BtnText)
    SkillWidget.Switcher_Text:SetActiveWidgetIndex(1)
    SkillWidget.Text_Story:SetText(_SP.MultiLanguageManager:GetLanguageTransData(MainEquipAffixData.Backstory))
  else
    local BtnText = _SP.MultiLanguageManager:GetLanguageTransData(1011910042) or "\230\156\170\233\133\141\231\189\174"
    self.Widget.SizeBox_Story.Text_Switch:SetText(BtnText)
    SkillWidget.Switcher_Text:SetActiveWidgetIndex(0)
    SkillWidget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011900017))
    SkillWidget.Text_Desc:SetText(self.PlayerDetailDataModule:GetMainEquipmentAffixDesc(EquipTID, true))
  end
end

function It_CSM_CE_EquipMain:OnChangeStroyClick()
  if not self.EquipData then
    return
  end
  self.IsShowStroy = not self.IsShowStroy
  self.Widget:PlayAnimation(self.Widget.ChengeStoryState)
end

function It_CSM_CE_EquipMain:ChangeEffectTextEvent(ImageTexture, ImageName)
  self:OnShowEquipEnchant()
  self:OnShowEquipSkill()
end

function It_CSM_CE_EquipMain:OnLoadEquipIcon(ImageTexture, ImageName)
  if ImageTexture and self.Widget.Exhibit_Core_Item and self.Widget.Exhibit_Core_Item[ImageName] then
    self.Widget.Exhibit_Core_Item[ImageName]:SetBrushFromTexture(ImageTexture)
  end
end

function It_CSM_CE_EquipMain:OnEquipClicked()
  if not self.IsServerCharacter then
    self.Popup:ShowToastWidgetByID(1000100045)
  else
    local EquipUID = self.EquipData and self.EquipData.UID or nil
    self.CEDataSystem:OnSetCurEquipUID(EquipUID)
    self.CEDataSystem:OnSetCurEquipSlot(5)
    self.CEDataSystem:SwitchToEquipmentWear()
  end
end

function It_CSM_CE_EquipMain:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.BindClickEvent then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickEvent)
    self.BindClickEvent = nil
  end
  if self.BindChangeStroyClickEvent then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindChangeStroyClickEvent)
    self.BindChangeStroyClickEvent = nil
  end
  if self.ChangeStoryID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ChangeStoryID)
    self.ChangeStoryID = nil
  end
  if self.BindUniFallViewID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindUniFallViewID)
    self.BindUniFallViewID = nil
  end
  self.Widget:PlayAnimation(self.Widget.SelectedReset)
  self.EquipData = nil
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
  self.CEDataSystem = nil
end

return It_CSM_CE_EquipMain
