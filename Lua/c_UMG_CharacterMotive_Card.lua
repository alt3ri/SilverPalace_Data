local c_UMG_CharacterMotive_Card = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local STAR_WIDGET_MAX = 5

function c_UMG_CharacterMotive_Card:GetPlayerDetailDataModule()
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  end
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Card:GetPlayerDetailDataModule PlayerDetailDataModule is nil")
  end
  return self.PlayerDetailDataModule
end

function c_UMG_CharacterMotive_Card:OnInitialize()
  self.MotiveTableID = nil
  self.MotiveLevel = nil
  self.MotiveRefine = nil
  self.bPreviewMaxLevel = false
  self.MotiveData = {}
end

function c_UMG_CharacterMotive_Card:OnUnInitialize()
  self.MotiveTableID = nil
  self.MotiveLevel = nil
  self.MotiveRefine = nil
  self.bPreviewMaxLevel = nil
  self.MotiveData = nil
  self.PlayerDetailDataModule = nil
end

function c_UMG_CharacterMotive_Card:OnShow()
end

function c_UMG_CharacterMotive_Card:OnHidden()
end

function c_UMG_CharacterMotive_Card:SetMotiveTableID(MotiveTableID, MotiveLevel, MotiveRefine, bPreviewMaxLevel)
  if not self.WidgetBP then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Card:SetMotiveTableID WidgetBP is nil, MotiveTableID: %s", tostring(MotiveTableID))
    return
  end
  if not MotiveTableID or 0 == MotiveTableID then
    _SP.Logger.Log("c_UMG_CharacterMotive_Card:SetMotiveTableID MotiveTableID is nil")
    self.MotiveTableID = nil
    self.bPreviewMaxLevel = false
    self.MotiveData = nil
    self.WidgetBP.WidgetSwitcher_WeaponState:SetActiveWidgetIndex(0)
    return
  end
  self.MotiveTableID = MotiveTableID
  self.MotiveLevel = MotiveLevel
  self.MotiveRefine = MotiveRefine
  self.bPreviewMaxLevel = bPreviewMaxLevel or false
  self.WidgetBP.WidgetSwitcher_WeaponState:SetActiveWidgetIndex(1)
  self:ShowMotiveInfo()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
end

function c_UMG_CharacterMotive_Card:ShowMotiveInfo()
  local PlayerDetailDataModule = self:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    return
  end
  local motiveItemID = PlayerDetailDataModule:GetItemIDByMotiveID(self.MotiveTableID, true)
  if not motiveItemID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Card:ShowMotiveInfo motiveItemID is nil, MotiveTableID: %d", self.MotiveTableID)
    return
  end
  local motiveData
  if self.bPreviewMaxLevel then
    local previewRefine = self.MotiveRefine
    if type(previewRefine) ~= "number" then
      previewRefine = PlayerDetailDataModule:GetMotiveMaxRefineByTableID(self.MotiveTableID)
    end
    motiveData = PlayerDetailDataModule:BuildMotiveMaxPreviewData(motiveItemID, previewRefine)
  else
    motiveData = PlayerDetailDataModule:BuildMotivePreviewData(motiveItemID, self.MotiveLevel, self.MotiveRefine)
  end
  if not motiveData then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Card:ShowMotiveInfo motiveData is nil ")
    return
  end
  self.MotiveData = motiveData
  local motiveName = motiveData:GetMotiveName()
  if -1 == motiveName then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Card:ShowMotiveInfo motiveName is invalid, MotiveTableID: %d", motiveData.ID)
    return
  end
  self.WidgetBP.Text_MotiveName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveName))
  local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, motiveData.Identity)
  if not motiveIdentityData then
    _SP.Logger.LogCfgError("C_IdentityTable", motiveData.Identity, nil, "c_UMG_CharacterMotive_Card:ShowMotiveInfo motiveIdentityData is nil ")
    return
  end
  self.WidgetBP.Text_CharacterName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.RichName))
  local motiveSurfacePath = motiveData:GetMotiveSurfacePath()
  if motiveSurfacePath and "" ~= motiveSurfacePath then
    self:LoadIcon(motiveSurfacePath, self, self.OnLoadMotiveIcon)
  end
  self:UpdateStarState(motiveData.Rare)
  self:UpdateExtraBreakState(motiveData:IsBreakSkinClaimed())
end

function c_UMG_CharacterMotive_Card:UpdateStarState(motiveRare)
  motiveRare = math.floor(tonumber(motiveRare) or 0)
  for i = 1, STAR_WIDGET_MAX do
    local Star = self.WidgetBP["WidgetSwitcher_Star_" .. i]
    if Star then
      Star:SetVisibility(i <= motiveRare and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_CharacterMotive_Card:UpdateExtraBreakState(bHasExtraBreak)
  if bHasExtraBreak then
    self.WidgetBP.Panel_Before:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Panel_After:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Img_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Panel_Before:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Panel_After:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Img_CornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterMotive_Card:OnLoadMotiveIcon(Image)
  if not Image or not self.WidgetBP then
    return
  end
  local material = self.WidgetBP.Icon_Motive_1:GetDynamicMaterial()
  if material then
    material:SetTextureParameterValue("BaseColorTexture", Image)
  end
  material = self.WidgetBP.Icon_Motive_2:GetDynamicMaterial()
  if material then
    material:SetTextureParameterValue("BaseColorTexture", Image)
  end
end

return c_UMG_CharacterMotive_Card
