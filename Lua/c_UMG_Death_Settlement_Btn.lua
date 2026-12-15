local c_UMG_Death_Settlement_Btn = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Death_Settlement_Btn:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Ring_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.EntryWidgetIndex = nil
end

function c_UMG_Death_Settlement_Btn:OnUnInitialize()
end

function c_UMG_Death_Settlement_Btn:OnShow()
end

function c_UMG_Death_Settlement_Btn:OnHidden()
end

function c_UMG_Death_Settlement_Btn:OnEntryWidgetReleased(index, widget)
  self.EntryWidgetIndex = nil
end

function c_UMG_Death_Settlement_Btn:OnEntryWidgetInitialized(index, widget)
  self.ParentController = self:GetParentController()
  if not self.ParentController then
    _SP.Logger.LogWarn("c_UMG_Death_Settlement_Btn:OnEntryWidgetInitialized: ParentController is nil ")
    return
  end
  self.EntryWidgetIndex = index
  self:SetBattleSuggestData()
  self:UpdateBtnUIInfo()
end

function c_UMG_Death_Settlement_Btn:SetBattleSuggestData()
  self.BattleSuggest = self.ParentController:GetBattleSuggestByEntryIndex(self.EntryWidgetIndex)
end

function c_UMG_Death_Settlement_Btn:UpdateBtnUIInfo()
  if not self.BattleSuggest then
    _SP.Logger.LogWarn("c_UMG_Death_Settlement_Btn:UpdateBtnUIInfo: BattleSuggest is nil ")
    return
  end
  local ModuleType = self.BattleSuggest.ModuleType
  local DisplayCompletion = self.BattleSuggest.DisplayCompletion
  local BattleSuggestTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleSuggestType, ModuleType)
  if BattleSuggestTypeConfig then
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", BattleSuggestTypeConfig.Name)
    local IdentityIconPath = BattleSuggestTypeConfig.Icon
    self:LoadIcon(IdentityIconPath, self, self.OnLoadModuleTypeIcon)
  end
  local ImgWidgetM = self.WidgetBP.Img_Ring_Color:GetDynamicMaterial()
  ImgWidgetM:SetScalarParameterValue("Percent", DisplayCompletion / 10000)
  local ThresholdList = {
    10000,
    10000,
    10000
  }
  local BattleSuggestThresholdConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleSuggestThreshold, 1)
  if BattleSuggestThresholdConfig then
    if 1 == ModuleType then
      ThresholdList = BattleSuggestThresholdConfig.HeroLevelThreshold
    elseif 2 == ModuleType then
      ThresholdList = BattleSuggestThresholdConfig.WeaponThreshold
    elseif 3 == ModuleType then
      ThresholdList = BattleSuggestThresholdConfig.EquipThreshold
    elseif 4 == ModuleType then
      ThresholdList = BattleSuggestThresholdConfig.SkillThreshold
    elseif 5 == ModuleType then
      ThresholdList = BattleSuggestThresholdConfig.WPTalentThreshold
    end
  end
  local CompletionIndex = self:GetCompletionIndex(DisplayCompletion, ThresholdList)
  self.WidgetBinding.Img_Ring_Color_ColorAndOpacity = self.WidgetBP.IconColor[CompletionIndex]
end

function c_UMG_Death_Settlement_Btn:GetCompletionIndex(Completion, ThresholdList)
  for Index = 1, #ThresholdList do
    local ThresholdValue = ThresholdList[Index]
    if Completion >= ThresholdValue then
      return Index
    end
  end
  return 3
end

function c_UMG_Death_Settlement_Btn:OnLoadModuleTypeIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_Icon_SetBrushFromTexture", Texture)
end

return c_UMG_Death_Settlement_Btn
