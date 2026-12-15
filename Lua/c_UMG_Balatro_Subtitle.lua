local c_UMG_Balatro_Subtitle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_Subtitle:_GetSettlementSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("SysSettlementUI")
end

function c_UMG_Balatro_Subtitle:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_Subtitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Subtitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Subtitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Nightmare_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Nightmare_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Nightmare_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogFormat("[BalatroSubtitle] OnInitialize")
  local sysSettlement = self:_GetSettlementSystem()
  if sysSettlement and sysSettlement.RegisterDataChangedDelegate then
    self._DataChangedBindID = sysSettlement:RegisterDataChangedDelegate(self, self._OnDataChanged)
  end
end

function c_UMG_Balatro_Subtitle:OnUnInitialize()
  _SP.Logger.LogFormat("[BalatroSubtitle] OnUnInitialize")
  if self._DataChangedBindID then
    local sysSettlement = self:_GetSettlementSystem()
    if sysSettlement and sysSettlement.UnRegisterDataChangedDelegate then
      sysSettlement:UnRegisterDataChangedDelegate(self._DataChangedBindID)
    end
    self._DataChangedBindID = nil
  end
end

function c_UMG_Balatro_Subtitle:OnShow()
  self:_OnDataChanged()
end

function c_UMG_Balatro_Subtitle:OnHidden()
end

function c_UMG_Balatro_Subtitle:_OnDataChanged()
  self:_BuildDifficultyText()
  self:_RefreshNightmareTag()
end

function c_UMG_Balatro_Subtitle:_BuildDifficultyText()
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
end

function c_UMG_Balatro_Subtitle:_RefreshNightmareTag()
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

return c_UMG_Balatro_Subtitle
