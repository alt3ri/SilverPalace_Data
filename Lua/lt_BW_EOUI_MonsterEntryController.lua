local lt_BW_EOUI_MonsterEntryController = {}

function lt_BW_EOUI_MonsterEntryController:OnConstruct(MonsterInfo, ParentController)
  self.ParentController = ParentController
  self.MonsterInfo = MonsterInfo
end

function lt_BW_EOUI_MonsterEntryController:OnDestruct()
  self.MonsterInfo = {}
  self:UnRegisterUniFallViewDelegate()
end

function lt_BW_EOUI_MonsterEntryController:UnRegisterUniFallViewDelegate()
  if self.OnEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle)
    self.OnEntryInitializedHandle = nil
  end
end

function lt_BW_EOUI_MonsterEntryController:SetWidgetBP(WidgetBP)
  self:UnRegisterUniFallViewDelegate()
  self.WidgetBP = WidgetBP
  if not self.WidgetBP then
    return
  end
  self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_ElementWeak.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBP.UniFallView_ElementWeak:BP_SetListItems(#self.MonsterInfo.ElementResistanceList)
  self.WidgetBP.WidgetSwitcher_Tier:SetActiveWidgetIndex(self.MonsterInfo.Tier - 1)
  self.WidgetBP.TextBlock_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1020000009) .. tostring(self.MonsterInfo.Level))
  if self.MonsterInfo.HeadIconPath then
    self.ParentController:LoadIcon(self.MonsterInfo.HeadIconPath, self, self.OnMonsterAvatarLoadedFinish)
  end
end

function lt_BW_EOUI_MonsterEntryController:OnEntryInitialized(DelegateID, ItemIndex, Widget)
  local ElementType = self.MonsterInfo.ElementResistanceList[ItemIndex + 1]
  local ElementConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementType)
  if ElementConfig and ElementConfig.ElementIconColor then
    self.ParentController:LoadIcon(ElementConfig.ElementIconColor, self, self.OnElementIconLoadedFinish, ItemIndex)
  end
end

function lt_BW_EOUI_MonsterEntryController:OnMonsterAvatarLoadedFinish(Texture)
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.ImgAvatar and self.WidgetBP.ImgAvatar:IsValid() then
    self.WidgetBP.ImgAvatar:SetBrushFromTexture(Texture)
  end
end

function lt_BW_EOUI_MonsterEntryController:OnElementIconLoadedFinish(Texture, ItemIndex)
  local Widget = self.WidgetBP.UniFallView_ElementWeak:GetEntryWidgetFromItem(ItemIndex)
  if not Widget or not Widget:IsValid() then
    return
  end
  if Widget.Image_Icon and Widget.Image_Icon:IsValid() then
    Widget.Image_Icon:SetBrushFromTexture(Texture)
  end
end

return lt_BW_EOUI_MonsterEntryController
