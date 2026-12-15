local It_CSM_CM_MotivePreviewCard = {}

function It_CSM_CM_MotivePreviewCard:OnConstruct(ParentSubModule, Widget)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.PreviewSystem = self.ParentSubModule:GetSubModuleSystem("CharacterMotivePreviewSystem")
  self.IconLoader = _SP.UIManager:CreateIconLoader("It_CSM_CM_MotivePreviewCard")
end

function It_CSM_CM_MotivePreviewCard:SetMotiveTableID(MotiveTableID, MotiveLevel, MotiveRefine)
  if not MotiveTableID or 0 == MotiveTableID then
    _SP.Logger.Log("It_CSM_CM_MotivePreviewCard:SetMotiveUID MotiveTableID is nil ")
    self.Widget.WidgetSwitcher_WeaponState:SetActiveWidgetIndex(0)
    return
  end
  self.MotiveTableID = MotiveTableID
  self.MotiveLevel = MotiveLevel
  self.MotiveRefine = MotiveRefine
  self.Widget.WidgetSwitcher_WeaponState:SetActiveWidgetIndex(1)
  self:ShowMotiveInfo()
  self.Widget:PlayAnimation(self.Widget.Common_In)
end

function It_CSM_CM_MotivePreviewCard:ShowMotiveInfo()
  local motiveItemID = self.PlayerDetailDataModule:GetItemIDByMotiveID(self.MotiveTableID, true)
  if not motiveItemID then
    _SP.Logger.LogWarn("It_CSM_CM_MotivePreviewCard:ShowMotiveInfo motiveItemID is nil, MotiveTableID: %d", self.MotiveTableID)
    return
  end
  local motiveData = self.PreviewSystem ~= nil and self.PreviewSystem:GetMotiveData(motiveItemID, self.MotiveLevel, self.MotiveRefine) or nil
  if not motiveData then
    _SP.Logger.LogWarn("It_CSM_CM_MotivePreviewCard:ShowMotiveInfo motiveData is nil ")
    return
  end
  local motiveName = motiveData:GetMotiveName()
  if -1 == motiveName then
    _SP.Logger.LogWarn("It_CSM_CM_MotivePreviewCard:ShowMotiveInfo motiveName is invalid, MotiveTableID: %d", motiveData.ID)
    return
  end
  self.Widget.Text_MotiveName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveName))
  local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, motiveData.Identity)
  if not motiveIdentityData then
    _SP.Logger.LogCfgError("C_IdentityTable", motiveData.Identity, nil, "It_CSM_CM_MotivePreviewCard:ShowMotiveInfo motiveIdentityData is nil ")
    return
  end
  self.Widget.Text_CharacterName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.RichName))
  local motiveSurfacePath = motiveData:GetMotiveSurfacePath()
  if motiveSurfacePath then
    self.IconLoader:LoadIcon(motiveSurfacePath, self, self.OnLoadMotiveIcon)
  end
  local motiveRare = motiveData.Rare
  for i = 1, 5 do
    local star = self.Widget["WidgetSwitcher_Star_" .. i]
    if star then
      star:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  for i = 1, motiveRare do
    local star = self.Widget["WidgetSwitcher_Star_" .. i]
    if star then
      star:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  local hasExtraBreak = motiveData:IsBreakSkinClaimed()
  if hasExtraBreak then
    self.Widget.Panel_Before:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.Panel_After:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.Img_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.Widget.Panel_Before:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.Panel_After:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.Img_CornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_CM_MotivePreviewCard:OnLoadMotiveIcon(Image)
  if Image and self.Widget then
    local material = self.Widget.Icon_Motive_1:GetDynamicMaterial()
    if material then
      material:SetTextureParameterValue("BaseColorTexture", Image)
    end
    material = self.Widget.Icon_Motive_2:GetDynamicMaterial()
    if material then
      material:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function It_CSM_CM_MotivePreviewCard:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.Widget:PlayAnimation(self.Widget.Common_Out)
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
  self.PreviewSystem = nil
end

return It_CSM_CM_MotivePreviewCard
