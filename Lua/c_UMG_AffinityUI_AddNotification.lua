local c_UMG_AffinityUI_AddNotification = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_AddNotification:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_GradeNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_GradeNumber_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    S_Txt_Check_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    S_Txt_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_IconColor_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_IconColor_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  self.CharacterTableConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
end

function c_UMG_AffinityUI_AddNotification:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_AffinityUI_AddNotification:OnShow()
  self:InitText()
  self.WidgetBinding.UMG_Common_Rule_Cell_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.S_Txt_Check_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.ParentSubModule:DisableHudSFT(self.WidgetName)
end

function c_UMG_AffinityUI_AddNotification:OnHidden()
  self.ParentSubModule:ResetHudSFT(self.WidgetName)
end

function c_UMG_AffinityUI_AddNotification:InitText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Rule_Cell_Text_Info_Text", 1011300017)
  self:SetWidgetLuaBindingLocalizedText("S_Txt_Check_Text", 1951000106)
end

function c_UMG_AffinityUI_AddNotification:OnLoadData(TipInfo)
  self.TipInfo = TipInfo
  if not TipInfo then
    _SP.Logger.LogError("c_UMG_AffinityUI_AddNotification:OnLoadData TipInfo is nil.")
    return
  end
  if not self.CharacterTableConfig then
    _SP.Logger.LogError("c_UMG_AffinityUI_AddNotification:OnLoadData C_CharacterClientTable is nil.")
    return
  end
  local characterInfo = self.CharacterTableConfig[TipInfo.CharacterID]
  if not characterInfo then
    _SP.Logger.LogError("c_UMG_AffinityUI_AddNotification:OnLoadData characterInfo is nil. characterID : %d", TipInfo.CharacterID)
    return
  end
  local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
  local card_icon_path = nil ~= player_detail_data and player_detail_data:GetCharacterCardIconFromTable(TipInfo.CharacterID) or nil
  self.IconLoader:LoadIcon(card_icon_path, self, self.OnCharacterIconLoaded)
  local characterName = characterInfo.Name
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Title_Text", 1951000052, _SP.LocalizeUtil.LocalizeMark(0), characterName)
  local oldLevelText = self:GetLevelText(TipInfo.OldLevel)
  local newLevelText = self:GetLevelText(TipInfo.NewLevel)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_GradeNumber_Text", 1951000014, nil, oldLevelText)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_GradeNumber_1_Text", 1951000014, nil, newLevelText)
  TipInfo.NewStage = 1
  TipInfo.OldStage = 1
  local AffinityModule = self:GetOtherSubModule("Affinity")
  if AffinityModule then
    local StageInfo = AffinityModule:GetCharacterAffinityStageInfo(TipInfo.CharacterID, TipInfo.NewLevel)
    if StageInfo then
      TipInfo.NewStage = StageInfo.Stage
    else
      _SP.Logger.LogWarn("c_UMG_AffinityUI_AddNotification:OnLoadData cant find StageInfo TipInfo.CharacterID:%s TipInfo.NewLevel:%s", TipInfo.CharacterID, TipInfo.NewLevel)
    end
    StageInfo = AffinityModule:GetCharacterAffinityStageInfo(TipInfo.CharacterID, TipInfo.OldLevel)
    if StageInfo then
      TipInfo.OldStage = StageInfo.Stage
    else
      _SP.Logger.LogWarn("c_UMG_AffinityUI_AddNotification:OnLoadData cant find StageInfo TipInfo.CharacterID:%s TipInfo.OldLevel:%s", TipInfo.CharacterID, TipInfo.OldLevel)
    end
  else
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AddNotification:OnLoadData AffinityModule is nil!")
  end
  if self.ParentSubModule.SubModuleConfig.AffinityStageColor[TipInfo.OldStage] then
    self.WidgetBinding.Image_IconColor_ColorAndOpacity = self.ParentSubModule.SubModuleConfig.AffinityStageColor[TipInfo.OldStage]
  else
    self.WidgetBinding.Image_IconColor_ColorAndOpacity = self.ParentSubModule.SubModuleConfig.AffinityStageColor[#self.ParentSubModule.SubModuleConfig.AffinityStageColor]
    _SP.Logger.LogError("c_UMG_AffinityUI_AddNotification:OnLoadData TipInfo.OldStage error %s!", TipInfo.OldStage)
  end
  if self.ParentSubModule.SubModuleConfig.AffinityStageColor[TipInfo.NewStage] then
    self.WidgetBinding.Image_IconColor_1_ColorAndOpacity = self.ParentSubModule.SubModuleConfig.AffinityStageColor[TipInfo.NewStage]
  else
    self.WidgetBinding.Image_IconColor_1_ColorAndOpacity = self.ParentSubModule.SubModuleConfig.AffinityStageColor[#self.ParentSubModule.SubModuleConfig.AffinityStageColor]
    _SP.Logger.LogError("c_UMG_AffinityUI_AddNotification:OnLoadData TipInfo.NewStage error %s!", TipInfo.NewStage)
  end
end

function c_UMG_AffinityUI_AddNotification:GetLevelText(level)
  if level < 10 then
    return string.format("0%d", level)
  end
  return tostring(level)
end

function c_UMG_AffinityUI_AddNotification:OnCharacterIconLoaded(texture)
  if texture then
    local dynamicMaterial = self.WidgetBP.Image_CharacterIllustration:GetDynamicMaterial()
    if dynamicMaterial then
      dynamicMaterial:SetTextureParameterValue("BaseColorTexture", texture)
    else
      self.WidgetBP.Image_CharacterIllustration:SetBrushFromTexture(texture, true)
    end
    self.GetPreciousItemTipSystem:OnLoadDataFinished()
  end
end

function c_UMG_AffinityUI_AddNotification:BindEvent_Button_ClickArea_OnClicked()
  self:OpenAffinityMainUI()
end

function c_UMG_AffinityUI_AddNotification:OpenAffinityMainUI()
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local SwtichParams = {}
  if playerDetailDataModule then
    SwtichParams.CharacterUID = playerDetailDataModule:GetInstIDByCharacterID(self.TipInfo.CharacterID)
  end
  SwtichParams.TabIndex = 2
  _SP.SystemFunctionController:SwitchMutexGroup("AffinityMainUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CharacterParams", SwtichParams, false)
end

function c_UMG_AffinityUI_AddNotification:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      self:OpenAffinityMainUI()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H then
      self:OpenAffinityMainUI()
      return true
    end
  end
  return false
end

return c_UMG_AffinityUI_AddNotification
