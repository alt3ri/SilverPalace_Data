local c_UMG_Balatro_Subtitle_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_Subtitle_V2:_GetSettlementSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("SysSettlementUI")
end

function c_UMG_Balatro_Subtitle_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Points_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CanvasPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Nightmare_Text_Nightmare_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogFormat("[BalatroSubtitle] OnInitialize")
  local sysSettlement = self:_GetSettlementSystem()
  if sysSettlement and sysSettlement.RegisterDataChangedDelegate then
    self._DataChangedBindID = sysSettlement:RegisterDataChangedDelegate(self, self._OnDataChanged)
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Balatro_Subtitle_V2:OnUnInitialize()
  _SP.Logger.LogFormat("[BalatroSubtitle] OnUnInitialize")
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self._DataChangedBindID then
    local sysSettlement = self:_GetSettlementSystem()
    if sysSettlement and sysSettlement.UnregisterDataChangedDelegate then
      sysSettlement:UnregisterDataChangedDelegate(self._DataChangedBindID)
    end
    self._DataChangedBindID = nil
  end
end

function c_UMG_Balatro_Subtitle_V2:OnShow()
  self:_OnDataChanged()
  self:SetWidgetLuaBindingValue("CanvasPanel_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Balatro_Subtitle_V2:OnHidden()
end

function c_UMG_Balatro_Subtitle_V2:_OnDataChanged()
  self:_BuildDifficultyText()
  self:_RefreshNightmareTag()
end

function c_UMG_Balatro_Subtitle_V2:_BuildDifficultyText()
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local active = sys:GetActiveParams()
  if not active then
    return
  end
  if not sys:IsBalatro() and not sys:IsBalatroEntranceUI() then
    return
  end
  local levelId = active.LevelID or 0
  local currentRound = active.RoundNum or 0
  local bNormalSegmentOnly = active.bNormalSegmentOnly and true or false
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, levelId)
  if not levelRow then
    return
  end
  local hellStart = levelRow.HellStartRoundIndex or 0
  local inNightmareSegment = hellStart > 0 and not bNormalSegmentOnly and currentRound >= hellStart
  local totalForClamp
  if inNightmareSegment then
    totalForClamp = sys:GetTotalRoundsIncludingHell(levelId)
  elseif hellStart > 0 then
    totalForClamp = hellStart - 1
  else
    totalForClamp = sys:GetMaxRoundByLevelId(levelId)
  end
  if totalForClamp and totalForClamp > 0 and currentRound > totalForClamp then
    currentRound = totalForClamp
  end
  local difficultyName = _SP.MultiLanguageManager:GetLanguageTransData(levelRow.Name or 0)
  local maxRound
  if inNightmareSegment then
    maxRound = sys:GetTotalRoundsIncludingHell(levelId)
  elseif hellStart > 0 then
    maxRound = hellStart - 1
  else
    maxRound = sys:GetMaxRoundByLevelId(levelId)
  end
  maxRound = maxRound or 0
  local fullText = string.format("%s <S_Yellow50_A>%d</><S_White50_A>/%d</>", difficultyName, currentRound, maxRound)
  self:SetWidgetLuaBindingValue("Text_Subtitle_Text", fullText)
  local gainedExp = sys.CalcSettlementBattlePassExp and sys:CalcSettlementBattlePassExp() or 0
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local titleLocID = locIDs.InGameInfo_Bonus_Title
  local titleText = _SP.MultiLanguageManager:GetLanguageTransData(titleLocID)
  local text = string.format("%s <S_Yellow48_O>+%d</>", titleText, gainedExp)
  self:SetWidgetLuaBindingValue("Text_Points_Text", text)
  local char = sys:GetBalatroCharacterContext()
  if nil ~= char then
    local headIconPath = char.DisplayConfig.BalatroHeadIcon
    self.IconLoader:LoadIcon(headIconPath, self, function(s, t)
      if not t then
        return
      end
      s:SetWidgetLuaBindingValue("Image_SetBrushFromTexture", t)
    end)
  end
end

function c_UMG_Balatro_Subtitle_V2:_RefreshNightmareTag()
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local active = sys:GetActiveParams()
  local bNormalSegmentOnly = active and active.bNormalSegmentOnly and true or false
  local isNightmare = not bNormalSegmentOnly and sys:IsInNightmare()
  self:SetWidgetLuaBindingValue("Nightmare_Visibility", isNightmare and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Nightmare_Text_Nightmare_Text", 1690000159)
end

return c_UMG_Balatro_Subtitle_V2
