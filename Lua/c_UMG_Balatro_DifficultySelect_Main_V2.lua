local c_UMG_Balatro_DifficultySelect_Main_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_DifficultySelect_Main_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Panel_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Role_Name_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Role_Name_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Role_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Battle_Txt_Num_01_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Battle_Img_Item_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select4_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select4_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Select4_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select4_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select3_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select3_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Select3_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select3_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select2_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select2_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Select2_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select2_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Battle_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Battle_Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Battle_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select1_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select1_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Select1_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select1_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Battle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select0_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select0_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Trade_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select0_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select0_Img_Role_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Page_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Page_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_DifficultySelect_Btn_Text_Difficulty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Panel_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_DifficultySelect_Btn_Text_Name_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_DifficultySelect_Btn_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Role_Name_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Select4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select4_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select4_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select4_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select3_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select3_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select3_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select2_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select2_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select2_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Battle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select1_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select1_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select1_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select0_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select0_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Trade_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Select0_Img_Lock_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select0_Img_Lock_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select0_Img_Role_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Page_L_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Page_R_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Img_Select_Care_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Balatro_DifficultySelect_Btn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Overlay_Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Balatro_DifficultySelect_Btn_Img_Lock_Card_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Balatro_DifficultySelect_Btn_Text_Nightmare_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Page_L_Key_Console_Keyboard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Page_L_Key_Console_Keyboard_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Page_R_Key_Console_Keyboard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Page_R_Key_Console_Keyboard_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Balatro_DifficultySelect_Btn_Img_Complete_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.LogTag = "[UMG_Balatro_DifficultySelect_Main_V2]"
  self._DragStartX = false
  self._characterSwitching = false
  self._CharacterRedDotRegisterIDMap = {}
  self._CharacterRedDotPlayerIDMap = {}
  self._BgRequestSeq = 0
  self._PortraitRequestSeq = 0
  self.PopupModule = self:GetOtherSubModule("Popup")
  self:SetWidgetLuaBindingLocalizedText("UMG_Trade_Text_Name_Text", 1911110021)
  self:SetWidgetLuaBindingLocalizedText("UMG_Balatro_DifficultySelect_Btn_Text_Nightmare_Text", 1690000159)
  self:SetWidgetLuaBindingLocalizedText("UMG_Battle_UMG_InputPrompt_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Trade_UMG_InputPrompt_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_Balatro_DifficultySelect_Btn_UMG_InputPrompt_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Page_L_Key_Console_Txt_Key_Text", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("UMG_Page_R_Key_Console_Txt_Key_Text", 1000001006)
  self:SetWidgetLuaBindingLocalizedText("UMG_Page_L_Key_Console_Keyboard_Txt_Key_Text", 1000001216)
  self:SetWidgetLuaBindingLocalizedText("UMG_Page_R_Key_Console_Keyboard_Txt_Key_Text", 1000001204)
  self._UISystem = self.ParentSubModule:GetSubModuleSystem("BalatroEntranceUI")
  if not self._UISystem then
    _SP.Logger.LogError(self.LogTag .. " OnInitialize UISystem is nil")
    return
  end
  self._IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._BalatroEndHandle = self._UISystem:RegistOnBalatroEnd(self, self._OnBalatroEnd)
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  if self.IntelCenterModule then
    self._IntelCenterStaminaHandle = self.IntelCenterModule:RegisterStaminaChangedDelegate(self, self._OnIntelCenterStaminaChanged)
  else
    _SP.Logger.LogWarn(self.LogTag .. " IntelCenter module not found, currency degraded to hidden")
    self._IntelCenterStaminaHandle = nil
  end
  self.BattlePassModule = self:GetOtherSubModule("BattlePass")
  if self.BattlePassModule then
    self._BPDataUpdateHandle = self.BattlePassModule:RegisterBattlePassDataUpdate(self, self._OnBattlePassDataUpdate)
  else
    _SP.Logger.LogWarn(self.LogTag .. " BattlePass module not found, SW_Tip degraded to NotMax")
    self._BPDataUpdateHandle = nil
  end
  self:_RegisterEntryAccessBtns()
  self:_RegisterBattlePassRedDot()
  self:_RefreshSWTip()
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if nil ~= self.WidgetBP.Entry_Shop and self.WidgetBP.Entry_Shop.Text_Access then
    self:SetWidgetLuaBindingLocalizedText("UMG_Trade_Text_Name_Text", locIDs.EntryAccess_Shop_Name)
  end
  self.OnDragDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface.OnDrag, self, self.OnDragging)
  self.OnDragStartDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface.OnStartExecute, self, self.OnDragStart)
  self.OnDragEndDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface.OnEndExecute, self, self.OnDragEnd)
  self.AnimEndEventHandler = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.OnEndPlay, self, self.OnEndPlay)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnUnInitialize()
  _SP.Logger.Log(self.LogTag .. " OnUnInitialize")
  self._BgRequestSeq = (self._BgRequestSeq or 0) + 1
  if self.AnimEndEventHandler then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AnimEndEventHandler)
    self.AnimEndEventHandler = nil
  end
  if self.OnDragDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragDeleID)
    self.OnDragDeleID = nil
  end
  if self.OnDragStartDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragStartDeleID)
    self.OnDragStartDeleID = nil
  end
  if self.OnDragEndDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragEndDeleID)
    self.OnDragEndDeleID = nil
  end
  if nil ~= self._UISystem then
    if nil ~= self._RefreshHandle then
      self._UISystem:UnRegistOnRefreshEntry(self._RefreshHandle)
      self._RefreshHandle = nil
    end
    if nil ~= self._BalatroEndHandle then
      self._UISystem:UnRegistOnBalatroEnd(self._BalatroEndHandle)
      self._BalatroEndHandle = nil
    end
  end
  if nil ~= self._IntelCenterStaminaHandle then
    if self.IntelCenterModule then
      self.IntelCenterModule:UnRegisterStaminaChangedDelegate(self._IntelCenterStaminaHandle)
    end
    self._IntelCenterStaminaHandle = nil
  end
  self.IntelCenterModule = nil
  if nil ~= self._BPDataUpdateHandle then
    if self.BattlePassModule then
      self.BattlePassModule:UnregisterBattlePassDataUpdate(self._BPDataUpdateHandle)
    end
    self._BPDataUpdateHandle = nil
  end
  self.BattlePassModule = nil
  if nil ~= self._IconLoader then
    self._IconLoader:UnInitializeIconLoader()
    self._IconLoader = nil
  end
  self:_UnregisterEntryAccessBtns()
  self:_UnregisterBattlePassRedDot()
  self:_UnregisterCharacterRedDots()
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnShow()
  _SP.Logger.Log(self.LogTag .. " OnShow")
  self._characterSwitching = false
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  self:SetWidgetLuaBindingValue("Top_WBP_Common_Title_Txt_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Top_WBP_Common_Title_Txt_System_Text", locIDs.Subtitle)
  self:_RefreshSWTip()
  self:_RefreshCharacterList()
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Top.UMG_Common_TopInfo_Group)
  if not CurrencyController then
    return
  end
  local CurFeatureKey = self._UISystem:GetCurFeatureKey()
  CurrencyController:SetFeatureKey(CurFeatureKey)
  local StaminaItemID = self:_GetIntelCenterStaminaItemID()
  local CurrencyInfoList = {
    {ItemID = StaminaItemID, bShowAddButton = true}
  }
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
  self:SetWidgetLuaBindingValue("Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 0)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnHidden()
  self._BgRequestSeq = (self._BgRequestSeq or 0) + 1
  self.WidgetBP:StopAllAnimations()
  self:_UnregisterCharacterRedDots()
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_OnBalatroEnd(result, first_pass_rewards, repeated_rewards)
  _SP.Logger.LogFormat("%s _OnBalatroEnd result=%s", self.LogTag, tostring(result))
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_OnIntelCenterStaminaChanged()
  self:_RefreshIntelCenterStaminaCurrency()
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_GetIntelCenterStaminaItemID()
  if not self.IntelCenterModule then
    _SP.Logger.LogWarn(self.LogTag .. " _GetIntelCenterStaminaItemID IntelCenter module is nil")
    return nil
  end
  local StaminaItemID = self.IntelCenterModule:GetStaminaRestoreItemID()
  if not StaminaItemID or StaminaItemID <= 0 then
    _SP.Logger.LogWarn(self.LogTag .. " _GetIntelCenterStaminaItemID StaminaItemID invalid")
    return nil
  end
  return StaminaItemID
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_OnClickIntelCenterStamina()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.IntelCenter
  }, "StaminaExchangeUI")
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_RefreshCurrentCharacter(next)
  self:SetWidgetLuaBindingLocalizedText("UMG_Balatro_DifficultySelect_Btn_Text_Name_Text", 1890210285)
  local index = self._currCharIndex + next
  while index < 1 do
    index = index + #self._charList
  end
  while index > #self._charList do
    index = index - #self._charList
  end
  local char = self._charList[index]
  if nil ~= char then
    local passedCount, totalCount, b = self._UISystem:GetCharacterProgress(char.PlayerID)
    local unlocked = self._unlockedCharList[char.PlayerID]
    self:SetWidgetLuaBindingLocalizedText("UMG_Role_Name_Text_Name_Text", char.CharacterConfig.Name)
    self:SetWidgetLuaBindingLocalizedText("UMG_Role_Name_Txt_Num_Text", char.EffectDesc)
    local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
    local unlockDescLocID = tonumber(char.UnlockDesc)
    if not unlockDescLocID or unlockDescLocID <= 0 or unlockDescLocID ~= math.floor(unlockDescLocID) then
      _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", char.PlayerID, "UnlockDesc", "%s invalid UnlockDesc=%s, use fallback LocID=%s", self.LogTag, tostring(char.UnlockDesc), tostring(locIDs.CharacterUnlockDescFallback))
      unlockDescLocID = locIDs.CharacterUnlockDescFallback
    end
    if type(unlockDescLocID) == "number" and unlockDescLocID > 0 then
      self:SetWidgetLuaBindingLocalizedText("UMG_Balatro_DifficultySelect_Btn_Text_Name_1_Text", unlockDescLocID)
    end
    local levelID, completed = self._UISystem:GetHighestUnlockedLevelIDByPlayerID(char.PlayerID)
    local unfinished = self._UISystem:GetUnFinishedRunPlayerID() == char.PlayerID
    local runInfo = unfinished and self._UISystem:GetUnFinishedRunInfo() or nil
    self:_RefreshNightmareTag(unfinished and levelID or 0, passedCount)
    self:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Panel_Select_Visibility", unlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Btn_Click_bIsEnabled", unlocked)
    self:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Panel_Lock_Visibility", unlocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Img_Complete_Visibility", completed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
    self._PortraitRequestSeq = (self._PortraitRequestSeq or 0) + 1
    local portraitSeq = self._PortraitRequestSeq
    self._IconLoader:LoadIcon(char.DisplayConfig.PortraitIcon, self, function(s, tex)
      if nil == tex then
        return
      end
      if portraitSeq ~= self._PortraitRequestSeq then
        return
      end
      local material = self.WidgetBP.Img_Role:GetDynamicMaterial()
      if material then
        material:SetTextureParameterValue("BaseColorTexture", tex)
      end
    end)
    self._BgRequestSeq = (self._BgRequestSeq or 0) + 1
    self._IconLoader:LoadIcon(char.DisplayConfig.EntrancePortraitIconBg, self, self._OnLoadCharacterBackground, self._BgRequestSeq, 0 ~= next and nil ~= next)
    self._IconLoader:LoadIcon(char.DisplayConfig.DeckBackIcon, self, function(s, tex)
      if nil == tex then
        return
      end
      s:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Img_Select_Care_SetBrushFromTexture", tex)
      s:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Img_Lock_Card_SetBrushFromTexture", tex)
    end)
    self._IconLoader:LoadIcon(char.DisplayConfig.NumberIcon, self, function(s, tex)
      if nil == tex then
        return
      end
      s:SetWidgetLuaBindingValue("UMG_Role_Name_Img_Num_SetBrushFromTexture", tex)
    end)
    self:_MarkCharacterRedDotRead(char.PlayerID)
    local displayIndex = self:_GetDifficultyDisplayIndex(char.PlayerID, levelID)
    if displayIndex then
      local romanNumeral = _SP.LocalizeUtil.GetRomaNumberText(displayIndex)
      if completed then
        self:SetWidgetLuaBindingLocalizedText("UMG_Balatro_DifficultySelect_Btn_Text_Difficulty_Text", locIDs.DifficultySelect_BtnDifficultySelect, nil, totalCount, totalCount)
      elseif unfinished then
        local roundIndex = runInfo and runInfo.round_index or 0
        local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, levelID)
        local maxRound, hellMaxRound = self._UISystem:GetMaxRoundAndHellMaxRoundByFieldID(levelRow and levelRow.FieldID or 0)
        self:SetWidgetLuaBindingLocalizedText("UMG_Balatro_DifficultySelect_Btn_Text_Difficulty_Text", locIDs.EntryItem_Text_ProgressFormat, nil, romanNumeral, string.format("<H_Yellow36_C>%d</>", roundIndex), roundIndex > maxRound and hellMaxRound or maxRound)
      else
        self:SetWidgetLuaBindingLocalizedText("UMG_Balatro_DifficultySelect_Btn_Text_Difficulty_Text", locIDs.DifficultySelect_BtnDifficultySelect, nil, passedCount, totalCount)
      end
    else
      _SP.Logger.LogWarn(self.LogTag .. " _RefreshUI cannot map level_id to difficulty display index: " .. tostring(levelID))
      return
    end
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_OnLoadCharacterBackground(Texture, RequestSeq, bPlaySwitchAnimation)
  if nil == Texture or RequestSeq ~= self._BgRequestSeq or not self.bIsShow then
    return
  end
  local material = self.WidgetBP.UMG_Role_Bg.Img_Role_Bg:GetDynamicMaterial()
  if material then
    material:SetTextureParameterValue("BaseColorTexture", Texture)
    if bPlaySwitchAnimation then
      self.WidgetBP.UMG_Role_Bg:PlayAnimation(self.WidgetBP.UMG_Role_Bg.SwitchAnim_Bg)
    end
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_GetDifficultyDisplayIndex(playerID, levelId)
  if not levelId or levelId <= 0 or not self._UISystem then
    return nil
  end
  for displayIndex, row in ipairs(self._UISystem:GetPlayerLevels(playerID) or {}) do
    if row and tonumber(row.ID) == tonumber(levelId) then
      return displayIndex
    end
  end
  return nil
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_RefreshNightmareTag(level_id, currentRound)
  if not level_id or level_id <= 0 then
    self:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Overlay_Nightmare_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, level_id)
  if not levelRow then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", level_id, nil, "%s _RefreshNightmareTag level_id=%d not found", self.LogTag, level_id)
    self:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Overlay_Nightmare_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local maxRound, hellMaxRound = self._UISystem:GetMaxRoundAndHellMaxRoundByFieldID(levelRow.FieldID)
  if (hellMaxRound or 0) > 0 and (currentRound or 0) > (maxRound or 0) then
    self:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Overlay_Nightmare_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_Balatro_DifficultySelect_Btn_Overlay_Nightmare_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_RefreshSWTip()
  if self.BattlePassModule then
    local battlePassID = self:_GetBattlePassID()
    local curLevel = self.BattlePassModule:GetBattlePassLevel(battlePassID) or 0
    local maxLevel = self.BattlePassModule:GetBattlePassMaxLevel(battlePassID) or 0
    _SP.Logger.LogFormat("%s _RefreshSWTip BPID=%s curLevel=%s maxLevel=%s", self.LogTag, tostring(battlePassID), tostring(curLevel), tostring(maxLevel))
    local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
    local BattlePassName = _SP.LocalizeUtil.GetLocalizeText(locIDs.EntryAccess_BattlePass_Name)
    local BattlePassLevelText = string.format("%s <S_Yellow46_B>%d</>", BattlePassName, curLevel)
    self:SetWidgetLuaBindingValue("UMG_Battle_Text_Name_Text", BattlePassLevelText)
    if maxLevel > 0 and curLevel >= maxLevel then
      self:SetWidgetLuaBindingValue("UMG_Battle_Overlay_Tips_Visibility", UE.ESlateVisibility.Collapsed)
    else
      self:_RefreshNextLandmarkReward()
    end
  else
    self:SetWidgetLuaBindingValue("UMG_Battle_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_RefreshNextLandmarkReward()
  if not self.BattlePassModule or not self.BattlePassModule.GetNextLandmarkLevelRow then
    self:SetWidgetLuaBindingValue("UMG_Battle_Overlay_Tips_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local battlePassID = self:_GetBattlePassID()
  local row = self.BattlePassModule:GetNextLandmarkLevelRow(battlePassID)
  if not (row and row.Award) or 0 == #row.Award then
    self:SetWidgetLuaBindingValue("UMG_Battle_Overlay_Tips_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local ItemID, ItemNum = self:_ParseAwardEntry(row.Award[1])
  if not ItemID or not ItemNum then
    self:SetWidgetLuaBindingValue("UMG_Battle_Overlay_Tips_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local curLevel = self.BattlePassModule:GetBattlePassLevel(battlePassID) or 0
  self:SetWidgetLuaBindingValue("UMG_Battle_Overlay_Tips_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("UMG_Battle_Txt_Num_Text", "Lv" .. tostring(row.Level))
  self:SetWidgetLuaBindingValue("UMG_Battle_Txt_Num_01_Text", "x" .. tostring(ItemNum))
  _SP.UIManager.UIIconManager:LoadItemIcon(ItemID, self, function(s, t)
    if t then
      s:SetWidgetLuaBindingValue("UMG_Battle_Img_Item_SetBrushFromTexture", t)
    end
  end)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_RefreshIntelCenterStaminaCurrency(CurrencyList)
  local List = CurrencyList or self:_GetCurrencyListWidget()
  if not (List and List.WidgetBP) or not List.WidgetBP.ListCurrency then
    return
  end
  local EntryWidget = List.WidgetBP.ListCurrency:GetEntryWidgetFromItem(0)
  if EntryWidget and EntryWidget.TextBlock_StaminaNum and self.IntelCenterModule then
    local StaminaCurrent = self.IntelCenterModule:GetCurrentStamina() or 0
    local StaminaCapacity = self.IntelCenterModule:GetStaminaCapacity() or 0
    EntryWidget.TextBlock_StaminaNum:SetText(string.format("%d/%d", StaminaCurrent, StaminaCapacity))
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_GetCurrencyListWidget()
  if not self.PopupModule then
    return nil
  end
  return self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_GetBattlePassID()
  local DEFAULT_BP_ID = 1002
  local constTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroConst)
  if not constTable then
    return DEFAULT_BP_ID
  end
  for _, row in pairs(constTable) do
    if row.Key == "BattlePassId" then
      local val = tonumber(row.Value)
      if val then
        return math.floor(val)
      end
      return DEFAULT_BP_ID
    end
  end
  return DEFAULT_BP_ID
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_ParseAwardEntry(awardEntry)
  if type(awardEntry) == "string" then
    local parts = _SP.SPUtil.split(awardEntry, "=")
    return tonumber(parts[1]), tonumber(parts[2])
  elseif type(awardEntry) == "table" then
    return tonumber(awardEntry.ItemID or awardEntry.Id or awardEntry.id), tonumber(awardEntry.Num or awardEntry.ItemNum or awardEntry.num)
  end
  return nil, nil
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_RegisterEntryAccessBtns()
  self._BtnBattlePassHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Battle.Btn_Click.OnClicked, self, self._OnBtnBattlePassClicked)
  self._BtnItemShopHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Trade.Btn_Click.OnClicked, self, self._OnBtnItemShopClicked)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_UnregisterEntryAccessBtns()
  if self._BtnBattlePassHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BtnBattlePassHandle)
    self._BtnBattlePassHandle = nil
  end
  if self._BtnItemShopHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BtnItemShopHandle)
    self._BtnItemShopHandle = nil
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_RegisterBattlePassRedDot()
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn(self.LogTag .. " _RegisterBattlePassRedDot RedDotUI module nil, skip")
    return
  end
  local redDotWidget = self.WidgetBP.UMG_Battle and self.WidgetBP.UMG_Battle.UMG_Common_RedDot
  if not redDotWidget then
    _SP.Logger.LogWarn(self.LogTag .. " _RegisterBattlePassRedDot Entry_BattlePass.UMG_Common_RedDot nil, skip")
    return
  end
  local RedDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  self._BPEntryRedDotRegisterId = self.RedDotUIModule:RegisterRedDotWidget(RedDotConfig.IntelCenter_GameplayEntry_Reward, redDotWidget, SystemFunctionType.Balatro)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_UnregisterBattlePassRedDot()
  if self._BPEntryRedDotRegisterId and self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self._BPEntryRedDotRegisterId)
  end
  self._BPEntryRedDotRegisterId = nil
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_OnBtnBattlePassClicked()
  _SP.Logger.Log(self.LogTag .. " _OnBtnBattlePassClicked \226\134\146 _UISystem:OpenBattlePass")
  if self._UISystem ~= nil and self._UISystem.OpenBattlePass then
    self._UISystem:OpenBattlePass()
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_OnBtnItemShopClicked()
  local ShopModule = self:GetOtherSubModule("ShopModule")
  if nil ~= ShopModule then
    local ShopID = 302
    ShopModule:OpenShop(ShopID)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_OnBattlePassDataUpdate(...)
  self:_RefreshSWTip()
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_RefreshCharacterList()
  self._charList = self._UISystem:GetCharacterCatalog()
  if 0 == #self._charList then
    self:_UnregisterCharacterRedDots()
    return
  end
  self._unlockedCharList = {}
  for i, char in ipairs(self._charList) do
    local pid = char.PlayerID
    self._unlockedCharList[pid] = false
  end
  local unlockedIDs = self._UISystem:GetUnlockedPlayerIDs()
  for i, v in ipairs(unlockedIDs) do
    self._unlockedCharList[v] = true
  end
  local currentCharacterIndex = 1
  local currChar = self._UISystem:GetCurrentCharacter()
  if currChar then
    for i, v in ipairs(self._charList) do
      if v.PlayerID == currChar.PlayerID then
        currentCharacterIndex = i
        break
      end
    end
  end
  self:_SetCharacter(currentCharacterIndex)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_UnregisterCharacterRedDots()
  if self._CharacterRedDotRegisterIDMap and self.RedDotUIModule then
    for _, registerID in pairs(self._CharacterRedDotRegisterIDMap) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(registerID)
    end
  end
  self._CharacterRedDotRegisterIDMap = {}
  self._CharacterRedDotPlayerIDMap = {}
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_RegisterCharacterRedDot(slotIndex, playerID)
  if not self.RedDotUIModule or not playerID then
    return
  end
  local slotWidget = self.WidgetBP["UMG_Select" .. slotIndex]
  local redDotWidget = slotWidget and slotWidget.UMG_Common_RedDot
  if not redDotWidget then
    _SP.Logger.LogWarn(self.LogTag .. " _RegisterCharacterRedDot UMG_Common_RedDot nil, slot=" .. tostring(slotIndex) .. ", PlayerID=" .. tostring(playerID))
    return
  end
  local redDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local registerID = self.RedDotUIModule:RegisterRedDotWidget(redDotConfig.IntelCenter_Balatro_CharacterUnlock, redDotWidget, playerID)
  if registerID then
    self._CharacterRedDotRegisterIDMap[slotIndex] = registerID
    self._CharacterRedDotPlayerIDMap[slotIndex] = playerID
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_MarkCharacterRedDotRead(playerID)
  if not self.RedDotUIModule or not playerID then
    return
  end
  local redDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if self.RedDotUIModule:IsRedDotActive(redDotConfig.IntelCenter_Balatro_CharacterUnlock, playerID) then
    self.RedDotUIModule:MarkDynamicRedDotRead(redDotConfig.IntelCenter_Balatro_CharacterUnlock, {playerID})
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_SetCharacter(characterIndex)
  local charCount = #self._charList
  if charCount <= 0 then
    self:_UnregisterCharacterRedDots()
    return
  end
  if characterIndex > charCount then
    characterIndex = characterIndex - charCount
  elseif characterIndex < 1 then
    characterIndex = characterIndex + charCount
  end
  self._currCharIndex = characterIndex
  self:_UnregisterCharacterRedDots()
  if #self._charList <= 1 then
    self:SetWidgetLuaBindingValue("UMG_Select1_Visibility", UE.ESlateVisibility.Hidden)
    self:SetWidgetLuaBindingValue("UMG_Select3_Visibility", UE.ESlateVisibility.Hidden)
    self:SetWidgetLuaBindingValue("UMG_Page_L_Visibility", UE.ESlateVisibility.Hidden)
    self:SetWidgetLuaBindingValue("UMG_Page_R_Visibility", UE.ESlateVisibility.Hidden)
  else
    self:SetWidgetLuaBindingValue("UMG_Select1_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("UMG_Select3_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("UMG_Page_L_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("UMG_Page_R_Visibility", UE.ESlateVisibility.Visible)
  end
  local indexOffset = 0
  for i = indexOffset, indexOffset + 4 do
    local index = self._currCharIndex + i
    if charCount < index then
      index = index - charCount
    elseif index < 1 then
      index = index + charCount
    end
    local widgetName = string.format("UMG_Select%d_", i - indexOffset)
    local char = self._charList[index]
    if char then
      local slotIndex = i - indexOffset
      if charCount > 1 or 1 ~= slotIndex and 3 ~= slotIndex then
        self:_RegisterCharacterRedDot(slotIndex, char.PlayerID)
      end
      local p, t, b = self._UISystem:GetCharacterProgress(char.PlayerID)
      local unlocked = self._unlockedCharList[char.PlayerID]
      local levelID, completed = self._UISystem:GetHighestUnlockedLevelIDByPlayerID(char.PlayerID)
      self:SetWidgetLuaBindingValue(widgetName .. "Txt_Num_Text", string.format("<S_Yellow40_C>%d</>/%d", p, t))
      if unlocked then
        self:SetWidgetLuaBindingValue(widgetName .. "SW_Btn_ActiveWidgetIndex", completed and 1 or 0)
        self:SetWidgetLuaBindingValue(widgetName .. "Img_Lock_Mask_Visibility", UE.ESlateVisibility.Hidden)
      else
        self:SetWidgetLuaBindingValue(widgetName .. "SW_Btn_ActiveWidgetIndex", 2)
        self:SetWidgetLuaBindingValue(widgetName .. "Img_Lock_Mask_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      end
      local portraitPath = char.DisplayConfig.EntrancePortraitIcon
      if "string" ~= type(portraitPath) or "" == portraitPath then
        _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", char.PlayerID, "EntrancePortraitIcon", "%s _SetCharacter card portrait path invalid, widget=%s", self.LogTag, widgetName)
      else
        self._IconLoader:LoadIcon(portraitPath, self, self._OnLoadCardPortrait, widgetName)
      end
      self._IconLoader:LoadIcon(char.DisplayConfig.NumberIcon, self, function(s, tex)
        if nil == tex then
          return
        end
        s:SetWidgetLuaBindingValue(widgetName .. "Img_Num_SetBrushFromTexture", tex)
      end)
    end
  end
  self:_RefreshCurrentCharacter(0)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_OnLoadCardPortrait(Texture, widgetName)
  if nil == Texture or nil == widgetName then
    return
  end
  self:SetWidgetLuaBindingValue(widgetName .. "Img_Role_Mask_SetBrushFromTexture", Texture)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_SelectLeft(delta)
  if not self._characterSwitching and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Common_In) then
    self._characterSwitching = true
    self:_RefreshCurrentCharacter(-1)
    self.WidgetBP:PlaySelectAnimationRight(delta, delta, false)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_SelectRight(delta)
  if not self._characterSwitching and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Common_In) then
    self._characterSwitching = true
    self:_RefreshCurrentCharacter(1)
    self.WidgetBP:PlaySelectAnimationLeft(delta, delta, false)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnEndPlay(DelegateID, param)
  local finished = 1 == param % 2
  local isLeft = param < 2
  self._currCharIndex = self._currCharIndex + (isLeft and 1 or -1)
  self:_SetCharacter(self._currCharIndex)
  if finished then
    self._characterSwitching = false
  else
    self:_RefreshCurrentCharacter(isLeft and 1 or -1)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnDragStart(DelegateID, OffsetX, OffsetY, DragReason)
  self._DragStartX = OffsetX
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnDragging(DelegateID, OffsetX, OffsetY, DragReason)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnDragEnd(DelegateID, OffsetX, OffsetY, DragReason)
  local delta = OffsetX - self._DragStartX
  if delta > 50 then
    self:_SelectLeft(1)
  elseif delta < -50 then
    self:_SelectRight(1)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " BindEvent_Top_CloseGroup_Clicked \226\134\146 RequestExitOutside")
  local mainCtrl = self.ViewModel:GetWidgetLuaObject("UMG_Balatro_OutsideTheGame_V2")
  if mainCtrl then
    local currentPanel = mainCtrl:GetCurrentPanel()
    if nil ~= currentPanel and "Entry" ~= currentPanel then
      return
    end
    mainCtrl:RequestExitOutside()
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:BindEvent_UMG_Select1_Btn_Click_OnClicked()
  self:_SelectRight(1)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:BindEvent_UMG_Select2_Btn_Click_OnClicked()
  self:_SelectRight(2)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:BindEvent_UMG_Select3_Btn_Click_OnClicked()
  self:_SelectRight(3)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:BindEvent_UMG_Page_L_Btn_ClickArea_OnPressed()
  if not self._characterSwitching and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Common_In) then
    self._characterSwitching = true
    self:_RefreshCurrentCharacter(-1)
    self.WidgetBP:PlaySelectAnimationRight(1, 0, true)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:BindEvent_UMG_Page_L_Btn_ClickArea_OnReleased()
  self.WidgetBP:StopSelectAnimation()
end

function c_UMG_Balatro_DifficultySelect_Main_V2:BindEvent_UMG_Page_R_Btn_ClickArea_OnPressed()
  if not self._characterSwitching and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Common_In) then
    self._characterSwitching = true
    self:_RefreshCurrentCharacter(1)
    self.WidgetBP:PlaySelectAnimationLeft(1, 0, true)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:BindEvent_UMG_Page_R_Btn_ClickArea_OnReleased()
  self.WidgetBP:StopSelectAnimation()
end

function c_UMG_Balatro_DifficultySelect_Main_V2:BindEvent_UMG_Balatro_DifficultySelect_Btn_Btn_Click_OnClicked()
  if not self._characterSwitching and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Common_In) then
    self:_OpenDifficultySelect()
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:_OpenDifficultySelect()
  _SP.Logger.Log(self.LogTag .. " \226\134\146 OpenDifficultySelect")
  if self._UISystem ~= nil then
    local pid = self._charList[self._currCharIndex].PlayerID
    self:_MarkCharacterRedDotRead(pid)
    self._UISystem:OpenDifficultySelect(pid)
  end
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnInputDeviceChanged(InputDeviceType)
  self:SetWidgetLuaBindingValue("UMG_Page_L_Key_Console_Keyboard_Visibility", InputDeviceType == UE.EHardwareDevicePrimaryType.KeyboardAndMouse and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Page_R_Key_Console_Keyboard_Visibility", InputDeviceType == UE.EHardwareDevicePrimaryType.KeyboardAndMouse and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Q then
      self:_SelectLeft(1)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E then
      self:_SelectRight(1)
      return true
    end
  end
  return false
end

function c_UMG_Balatro_DifficultySelect_Main_V2:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

return c_UMG_Balatro_DifficultySelect_Main_V2
