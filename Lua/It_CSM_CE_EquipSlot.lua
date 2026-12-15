local It_CSM_CE_EquipSlot = {}

function It_CSM_CE_EquipSlot:OnConstruct(ParentSubModule, Widget, Slot)
  if not Widget then
    _SP.Logger.LogError("It_CSM_CE_EquipSlot:OnConstruct Widget is nil")
    return
  end
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.PlayerDetailDataModule = ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("It_CSM_CE_EquipSlot:OnConstruct PlayerDetailDataModule is nil")
    return
  end
  self.CEDataSystem = ParentSubModule:GetSubModuleSystem("CEData")
  if not self.CEDataSystem then
    _SP.Logger.LogError("It_CSM_CE_EquipSlot:OnConstruct CEDataSystem is nil")
    return
  end
  self.Popup = ParentSubModule:GetOtherSubModule("Popup")
  if not self.Popup then
    _SP.Logger.LogError("It_CSM_CE_EquipSlot:OnConstruct Popup is nil")
    return
  end
  self.Slot = Slot
  self.EquipData = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader("It_CSM_CE_EquipSlot_" .. tostring(Slot))
  self.BindClickEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnEquipClicked)
end

function It_CSM_CE_EquipSlot:SetEquipData(EquipData)
  local CurCharacterData = self.ParentSubModule:GetCurrentCharacterData()
  self.IsServerCharacter = nil == CurCharacterData or CurCharacterData:IsServerData()
  local IsEmpty = not EquipData or 0 == _SP.SPUtil.CountTableNum(EquipData)
  self.Widget.Switcher_Icon:SetActiveWidgetIndex(IsEmpty and 1 or 0)
  if IsEmpty then
    return
  end
  self.EquipData = EquipData
  self:ShowEquipInfo()
end

function It_CSM_CE_EquipSlot:ShowEquipInfo()
  if not self.EquipData then
    _SP.Logger.LogWarn("It_CSM_CE_EquipSlot:ShowEquipInfo EquipData is nil ")
    return
  end
  local EquipIconPath = self.EquipData:GetIconPath()
  if not EquipIconPath then
    _SP.Logger.LogWarn("It_CSM_CE_EquipSlot:ShowEquipInfo EquipIconPath is nil, ItemTID: %d", self.EquipData.ItemTID)
    return
  end
  self.IconLoader:LoadIcon(EquipIconPath, self, self.OnLoadEquipIcon)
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
  local IsEquipRefine = self.PlayerDetailDataModule:IsSubEquipmentRefineFunctionUnlocked()
  if IsEquipRefine then
    self.Widget.Overlay_CharEquipment_Refine:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:ShowEquipRefine()
  else
    self.Widget.Overlay_CharEquipment_Refine:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_CE_EquipSlot:ShowEquipRefine()
  local EquipRefineLvs = self.EquipData and self.EquipData.RefineLevels or {}
  local EquipRefineLv = 0
  for i = 1, #EquipRefineLvs do
    EquipRefineLv = EquipRefineLv + EquipRefineLvs[i]
  end
  local EquipRefineMax = self.PlayerDetailDataModule:GetSubEquipmentRefineLevelMax()
  EquipRefineMax = math.floor(EquipRefineMax * #EquipRefineLvs)
  local EquipRefineMin = self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMin()
  local Widget = self.Widget.Refine_Item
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

function It_CSM_CE_EquipSlot:OnLoadEquipIcon(ImageTexture)
  if ImageTexture and self.Widget and self.Widget.ImageIcon then
    self.Widget.ImageIcon:SetBrushFromTexture(ImageTexture)
  end
end

function It_CSM_CE_EquipSlot:OnEquipClicked()
  if not self.IsServerCharacter then
    self.Popup:ShowToastWidgetByID(1000100046)
  else
    if not self.EquipData then
      _SP.Logger.Log("It_CSM_CE_EquipSlot:OnEquipClicked EquipData is nil ")
    end
    local EquipUID = self.EquipData and self.EquipData.UID or nil
    self.CEDataSystem:OnSetCurEquipUID(EquipUID)
    self.CEDataSystem:OnSetCurEquipSlot(self.Slot)
    self.CEDataSystem:SwitchToEquipmentWear()
  end
end

function It_CSM_CE_EquipSlot:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.BindClickEvent then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickEvent)
    self.BindClickEvent = nil
  end
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
  self.CEDataSystem = nil
  self.EquipData = nil
  self.Slot = nil
  self.IsServerCharacter = nil
  self.Popup = nil
end

return It_CSM_CE_EquipSlot
