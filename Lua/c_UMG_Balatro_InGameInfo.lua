local c_UMG_Balatro_InGameInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_InGameInfo:_GetSettlementSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("SysSettlementUI")
end

function c_UMG_Balatro_InGameInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    JokerCombos_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    JokerCombos_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonHandTypes_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonHandTypes_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HighestScore_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HighestScore_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Bonus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bonus_Text_Points_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_RoleTitle_Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_RoleTitle_Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_RoleTitle_Text_Points_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_RoleTitle_Image_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Balatro_RoleTitle_Nightmare_Text_Nightmare_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_RoleTitle_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  _SP.Logger.LogFormat("[BalatroInGameInfo] OnInitialize")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._JokerSlotsCache = nil
  local listWidget = self:_GetJokerListWidget()
  if listWidget and listWidget.BP_OnEntryInitialized then
    self._JokerEntryHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(listWidget.BP_OnEntryInitialized, self, self._OnJokerCardEntryInitialized)
  end
  local sysSettlement = self:_GetSettlementSystem()
  if sysSettlement and sysSettlement.RegisterDataChangedDelegate then
    self._DataChangedBindID = sysSettlement:RegisterDataChangedDelegate(self, self._OnDataChanged)
  end
end

function c_UMG_Balatro_InGameInfo:OnUnInitialize()
  _SP.Logger.LogFormat("[BalatroInGameInfo] OnUnInitialize")
  if self._DataChangedBindID then
    local sysSettlement = self:_GetSettlementSystem()
    if sysSettlement and sysSettlement.UnRegisterDataChangedDelegate then
      sysSettlement:UnRegisterDataChangedDelegate(self._DataChangedBindID)
    end
    self._DataChangedBindID = nil
  end
  if self._JokerEntryHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._JokerEntryHandle)
    self._JokerEntryHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self._JokerSlotsCache = nil
end

function c_UMG_Balatro_InGameInfo:OnShow()
  self:_OnDataChanged()
end

function c_UMG_Balatro_InGameInfo:OnHidden()
  local listWidget = self:_GetJokerListWidget()
  if listWidget and listWidget.ClearItems then
    listWidget:ClearItems()
  end
  self._JokerSlotsCache = nil
end

function c_UMG_Balatro_InGameInfo:_GetJokerListWidget()
  if not self.WidgetBP then
    return nil
  end
  local jokerCombos = self.WidgetBP.JokerCombos
  if not jokerCombos then
    return nil
  end
  return jokerCombos.UniFallView
end

function c_UMG_Balatro_InGameInfo:_OnDataChanged()
  self:_RefreshBonus()
  self:_RefreshSmallGrid()
  self:_RefreshJokerCardList()
  self:_RefreshBigGrid()
  self:_BuildDifficultyText()
  self:_RefreshNightmareTag()
end

function c_UMG_Balatro_InGameInfo:_RefreshBonus()
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local gainedExp = sys.CalcSettlementBattlePassExp and sys:CalcSettlementBattlePassExp() or 0
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local mlm = _SP.MultiLanguageManager
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local titleLocID = locIDs.InGameInfo_Bonus_Title
  local titleText = _SP.MultiLanguageManager:GetLanguageTransData(titleLocID)
  local text = string.format("%s <S_Yellow48_O>+%d</>", titleText, gainedExp)
  self:SetWidgetLuaBindingValue("Bonus_Text_Points_Text", text)
  self:SetWidgetLuaBindingValue("Bonus_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Balatro_InGameInfo:_RefreshSmallGrid()
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local active = sys:GetActiveParams()
  if not active then
    return
  end
  local hasHighest = active.HighestScore ~= nil
  local highestScoreText = hasHighest and tostring(active.HighestScore) or "--"
  local playedHands = active.PlayedHands
  local hasHands = playedHands and nil ~= next(playedHands)
  local mostUsedHandText = hasHands and self:_GetMostUsedHandText(playedHands) or "--"
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if locIDs.InGameInfo_HighestScoreTitle and locIDs.InGameInfo_HighestScoreTitle > 0 then
    self:SetWidgetLuaBindingLocalizedText("HighestScore_Text_Title_Text", locIDs.InGameInfo_HighestScoreTitle)
  end
  self:SetWidgetLuaBindingValue("HighestScore_Text_Content_Text", highestScoreText)
  if locIDs.InGameInfo_CommonHandTitle and locIDs.InGameInfo_CommonHandTitle > 0 then
    self:SetWidgetLuaBindingLocalizedText("CommonHandTypes_Text_Title_Text", locIDs.InGameInfo_CommonHandTitle)
  end
  self:SetWidgetLuaBindingValue("CommonHandTypes_Text_Content_Text", mostUsedHandText)
end

function c_UMG_Balatro_InGameInfo:_RefreshBigGrid()
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if locIDs.InGameInfo_JokerCombosTitle and locIDs.InGameInfo_JokerCombosTitle > 0 then
    self:SetWidgetLuaBindingLocalizedText("JokerCombos_Text_Title_Text", locIDs.InGameInfo_JokerCombosTitle)
  end
  local jokerSlots = self._JokerSlotsCache or {}
  local hasJokers = #jokerSlots > 0
  self:SetWidgetLuaBindingValue("JokerCombos_SW_State_ActiveWidgetIndex", hasJokers and 0 or 1)
end

function c_UMG_Balatro_InGameInfo:_BuildDifficultyText()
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
  self:SetWidgetLuaBindingValue("UMG_Balatro_RoleTitle_Text_Subtitle_Text", fullText)
  local gainedExp = sys.CalcSettlementBattlePassExp and sys:CalcSettlementBattlePassExp() or 0
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local titleLocID = locIDs.InGameInfo_Bonus_Title
  local titleText = _SP.MultiLanguageManager:GetLanguageTransData(titleLocID)
  local text = string.format("%s <S_Yellow48_O>+%d</>", titleText, gainedExp)
  self:SetWidgetLuaBindingValue("UMG_Balatro_RoleTitle_Text_Points_Text", text)
  local char = sys:GetBalatroCharacterContext()
  if nil ~= char then
    local headIconPath = char.DisplayConfig.BalatroHeadIcon
    self.IconLoader:LoadIcon(headIconPath, self, function(s, t)
      if not t then
        return
      end
      s:SetWidgetLuaBindingValue("UMG_Balatro_RoleTitle_Image_SetBrushFromTexture", t)
    end)
  end
  local win = self:_FindParentIsCompleteState()
  if win then
    self:SetWidgetLuaBindingValue("UMG_Balatro_RoleTitle_Img_Bg_ColorAndOpacity", UE.FLinearColor(0.034, 0.009, 0.012, 0.8))
  else
    self:SetWidgetLuaBindingValue("UMG_Balatro_RoleTitle_Img_Bg_ColorAndOpacity", UE.FLinearColor(0.029, 0.016, 0.017, 0.8))
  end
end

function c_UMG_Balatro_InGameInfo:_RefreshNightmareTag()
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local active = sys:GetActiveParams()
  local bNormalSegmentOnly = active and active.bNormalSegmentOnly and true or false
  local isNightmare = not bNormalSegmentOnly and sys:IsInNightmare()
  self:SetWidgetLuaBindingValue("UMG_Balatro_RoleTitle_Nightmare_Visibility", isNightmare and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("UMG_Balatro_RoleTitle_Nightmare_Text_Nightmare_Text", 1690000159)
end

function c_UMG_Balatro_InGameInfo:_FindParentIsCompleteState()
  local sys = self:_GetSettlementSystem()
  return sys and sys:IsComplete() or false
end

function c_UMG_Balatro_InGameInfo:_RefreshJokerCardList()
  local listWidget = self:_GetJokerListWidget()
  if not listWidget then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local active = sys:GetActiveParams()
  local jokerSlots = active and active.JokerSlots or {}
  self._JokerSlotsCache = jokerSlots
  if #jokerSlots > 0 then
    listWidget:BP_SetListItems(#jokerSlots)
  elseif listWidget.ClearItems then
    listWidget:ClearItems()
  end
end

function c_UMG_Balatro_InGameInfo:_OnJokerCardEntryInitialized(_DelegateID, Index, _Widget)
  Index = Index + 1
  local listWidget = self:_GetJokerListWidget()
  if not listWidget then
    return
  end
  local entry = listWidget:GetEntryWidgetFromItem(Index - 1)
  local joker = self._JokerSlotsCache and self._JokerSlotsCache[Index]
  if not (entry and joker) or not entry.Icon_Joker then
    return
  end
  local jokerType = joker.JokerType
  if not jokerType then
    return
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable, jokerType)
  if row and row.DescImgPath and row.DescImgPath ~= "" and self.IconLoader then
    self.IconLoader:LoadIcon(row.DescImgPath, self, self._OnLoadJokerIcon, Index)
  end
  local edition = joker.Edition or 1
  local isEternal = joker.IsEternal or false
  local Visible = UE.ESlateVisibility.SelfHitTestInvisible
  local Collapsed = UE.ESlateVisibility.Collapsed
  local SubModuleBalatro = self:GetOtherSubModule("Balatro")
  if SubModuleBalatro then
    if edition > 1 then
      local BGMaterial = SubModuleBalatro:GetCardBGMaterial(edition)
      if BGMaterial[1] then
        self.IconLoader:LoadIcon(BGMaterial[1], self, self._OnLoadJokerBGMaterial, Index)
      end
    elseif entry.BGMaterial then
      entry.Img_Card_Bg:SetBrushFromMaterial(entry.BGMaterial)
    end
  end
  if isEternal then
    if entry.Icon_Sticker then
      entry.Icon_Sticker:SetVisibility(Visible)
    end
  elseif entry.Icon_Sticker then
    entry.Icon_Sticker:SetVisibility(Collapsed)
  end
end

function c_UMG_Balatro_InGameInfo:_OnLoadJokerIcon(TextureAsset, Index)
  if not TextureAsset then
    return
  end
  local listWidget = self:_GetJokerListWidget()
  if not listWidget then
    return
  end
  local entry = listWidget:GetEntryWidgetFromItem(Index - 1)
  if not entry or not entry.Icon_Joker then
    return
  end
  entry.Icon_Joker:SetBrushFromTexture(TextureAsset)
end

function c_UMG_Balatro_InGameInfo:_OnLoadJokerBGMaterial(MaterialAsset, Index)
  if not MaterialAsset then
    return
  end
  local listWidget = self:_GetJokerListWidget()
  if not listWidget then
    return
  end
  local entry = listWidget:GetEntryWidgetFromItem(Index - 1)
  if not entry or not entry.Img_Card_Bg then
    return
  end
  entry.Img_Card_Bg:SetBrushFromMaterial(MaterialAsset)
end

function c_UMG_Balatro_InGameInfo:_OnLoadFoilIcon(TextureAsset, Index)
  if not TextureAsset then
    return
  end
  local listWidget = self:_GetJokerListWidget()
  if not listWidget then
    return
  end
  local entry = listWidget:GetEntryWidgetFromItem(Index - 1)
  if not entry or not entry.Icon_Foil then
    return
  end
  entry.Icon_Foil:SetBrushFromTexture(TextureAsset)
end

function c_UMG_Balatro_InGameInfo:_GetMostUsedHandText(playedHands)
  if not playedHands or next(playedHands) == nil then
    return "-"
  end
  local maxCount = 0
  for _, count in pairs(playedHands) do
    if count > maxCount then
      maxCount = count
    end
  end
  local handsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroHandsTable)
  if not handsTable then
    return "-"
  end
  local bestRow
  for _, row in pairs(handsTable) do
    local count = playedHands[row.Type]
    if count and count == maxCount and (not bestRow or (row.Priority or math.huge) < (bestRow.Priority or math.huge)) then
      bestRow = row
    end
  end
  if bestRow and bestRow.CaseName then
    return _SP.MultiLanguageManager:GetLanguageTransData(bestRow.CaseName)
  end
  return "-"
end

return c_UMG_Balatro_InGameInfo
