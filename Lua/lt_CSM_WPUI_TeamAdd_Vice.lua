local lt_CSM_WPUI_TeamAdd_Vice = {}

function lt_CSM_WPUI_TeamAdd_Vice:OnConstruct(ParentSubModule, Widget, PlayerDetailDataModule)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.PlayerDetailDataModule = PlayerDetailDataModule or self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.IconLoader = _SP.UIManager:CreateIconLoader("lt_CSM_WPUI_TeamAdd_Vice")
  self.TagListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.Widget.UniFallView_Tag.BP_OnEntryInitialized, self, self.OnEntryTagInitialized)
  self.TagReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.Widget.UniFallView_Tag.BP_OnEntryReleased, self, self.OnEntryTagReleased)
end

function lt_CSM_WPUI_TeamAdd_Vice:OnEntryTagInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not self.TagIndexList then
    return
  end
  local TagIndex = self.TagIndexList[Index]
  if not TagIndex then
    return
  end
  local TagCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPGemTag, TagIndex)
  if not TagCfg then
    return
  end
  Widget.Text_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TagCfg.GemTypeName))
  self.IconLoader:LoadIcon(TagCfg.TagBgPath, self, self.OnLoadedIcon, Widget.Img_Bg)
end

function lt_CSM_WPUI_TeamAdd_Vice:OnEntryTagReleased(DelegateID, Index, Widget)
end

function lt_CSM_WPUI_TeamAdd_Vice:SetCharacterID(CharacterID)
  self.Widget.Text_Empty:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000326))
  if not self.IconLoader then
    return
  end
  if not CharacterID or CharacterID <= 0 then
    self.Widget.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    self.Widget.TeamItem_Empty.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    return
  end
  self.Widget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
  local CharacterBaseInfo = self.PlayerDetailDataModule:GetCharacterData(CharacterID, self.PlayerDetailDataModule.CharacterDataSource.Server)
  if not CharacterBaseInfo then
    return
  end
  local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterBaseInfo.Element_Type)
  if ElementInfo then
    self.IconLoader:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadedIcon, self.Widget.TeamItem.Img_Attribute)
  end
  local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(CharacterBaseInfo.level)
  self.Widget.TeamItem.Text_Level:SetText(LevelText)
  local CharacterIconPath = string.format("/Game/UI/Common/Atlas/Icon/Team/CharacterHead/icon_character_card_large_%s.icon_character_card_large_%s", CharacterBaseInfo.character_id, CharacterBaseInfo.character_id)
  self.IconLoader:LoadIcon(CharacterIconPath, self, self.OnLoadMaterialIcon, self.Widget.TeamItem.Img_Item, "BaseColorTexture")
  local RareType = CharacterBaseInfo.Rare_Type
  local BgPath = string.format("/Game/UI/Common/Atlas/Icon/Rogue/RogueQualityBg/T_RogueQualityBg_0%s.T_RogueQualityBg_0%s", RareType, RareType)
  self.IconLoader:LoadIcon(BgPath, self, self.OnLoadedIcon, self.Widget.TeamItem.Img_ItemBg)
  self:UpdateSkillInfo(CharacterID)
end

function lt_CSM_WPUI_TeamAdd_Vice:UpdateSkillInfo(CharacterID)
  local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(CharacterID, self.PlayerDetailDataModule.CharacterDataSource.Server)
  if not roleBaseInfo then
    return
  end
  local SkillConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPCharacterLiquidCost, roleBaseInfo.character_id)
  if not SkillConfig then
    return
  end
  self.Widget.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SkillConfig.Name))
  self.TagIndexList = SkillConfig.Tag or {}
  self.Widget.UniFallView_Tag:BP_SetListItems(#self.TagIndexList)
  self.IconLoader:LoadIcon(SkillConfig.IconPath, self, self.OnLoadedIcon, self.Widget.Img_Icon)
  local CostStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000340)
  CostStr = string.gsub(CostStr, "{0}", "<Highlight>" .. SkillConfig.Cost .. "</>")
  self.Widget.SkillsTag.Text_Tag:SetText(CostStr)
  if SkillConfig.Intro then
    local formatStr = self:GetFormattedTransText(SkillConfig.Intro, SkillConfig.IntroValues)
    self.Widget.Text_Details:SetText(formatStr)
  else
    self.Widget.Text_Details:SetText("")
  end
end

function lt_CSM_WPUI_TeamAdd_Vice:GetFormattedTransText(TransID, Args)
  local SourceStr = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
  if type(SourceStr) ~= "string" then
    return tostring(TransID)
  end
  if not Args or 0 == #Args then
    return SourceStr
  end
  return (string.gsub(SourceStr, "{(%d+)}", function(Key)
    local Val = Args[tonumber(Key) + 1]
    return nil ~= Val and tostring(Val) or "{" .. Key .. "}"
  end))
end

function lt_CSM_WPUI_TeamAdd_Vice:OnLoadedIcon(Texture, Widget)
  if not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function lt_CSM_WPUI_TeamAdd_Vice:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function lt_CSM_WPUI_TeamAdd_Vice:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.TagListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TagListHandle)
    self.TagListHandle = nil
  end
  if self.TagReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TagReleasedHandle)
    self.TagReleasedHandle = nil
  end
  if self.Widget and self.Widget.Common_Out then
    self.Widget:PlayAnimation(self.Widget.Common_Out)
  end
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
end

return lt_CSM_WPUI_TeamAdd_Vice
