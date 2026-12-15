local c_UMG_Balatro_Entry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_Entry:OnConstruct()
  self.LogTag = "[BalatroEntry]"
  _SP.Logger.Log(self.LogTag .. " OnConstruct")
  self.SwStateUnlock = 0
  self.SwStateQuitMidGame = 1
  self.SwStateLock = 2
  self.SwModeSingle = 0
  self.SwModeOnline = 1
  self.SwAccessBattlePass = 0
  self.SwAccessItemShop = 1
  self.SwTipBattlePass = 0
  self.SwTipItemShop = 1
  self.SwLevelNotMax = 0
  self.SwLevelMax = 1
  self.CloseBtnModeX = 0
end

function c_UMG_Balatro_Entry:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Entry_Item_1_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Entry_Item_1_Text_Difficulty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entry_Item_1_Btn_Settlement_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entry_Item_1_Btn_ContinueChallenge_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entry_Item_1_SW_Mode_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Entry_Item_1_InProgress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Entry_Item_1_Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Entry_Item_2_SW_Mode_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Entry_BattlePass_SW_Access_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Entry_BattlePass_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entry_BattlePass_SW_Tip_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Entry_BattlePass_SW_Level_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Entry_BattlePass_Text_NotMax_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entry_Shop_SW_Access_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Entry_Shop_SW_Tip_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Entry_BattlePass_Icon_Currency_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Entry_BattlePass_Icon_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Entry_Item_1_Text_Single_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entry_Item_2_Text_Tip_ComingSoon_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entry_Item_2_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entry_Shop_Text_Tip_ItemShop_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entry_Item_1_Text_InProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.Log(self.LogTag .. " OnInitialize")
  self._UISystem = self.ParentSubModule:GetSubModuleSystem("BalatroEntranceUI")
  if not self._UISystem then
    _SP.Logger.LogError(self.LogTag .. " OnInitialize UISystem is nil")
    return
  end
  self._RefreshHandle = self._UISystem:RegistOnRefreshEntry(self, self._OnRefreshEntry)
  self._BalatroEndHandle = self._UISystem:RegistOnBalatroEnd(self, self._OnBalatroEnd)
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  if self.IntelCenterModule then
    self._IntelCenterStaminaHandle = self.IntelCenterModule:RegisterStaminaChangedDelegate(self, self._OnIntelCenterStaminaChanged)
  else
    _SP.Logger.LogWarn(self.LogTag .. " IntelCenter module not found, currency degraded to hidden")
    self._IntelCenterStaminaHandle = nil
  end
  self._CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.BattlePassModule = self:GetOtherSubModule("BattlePass")
  if self.BattlePassModule then
    self._BPDataUpdateHandle = self.BattlePassModule:RegisterBattlePassDataUpdate(self, self._OnBattlePassDataUpdate)
  else
    _SP.Logger.LogWarn(self.LogTag .. " BattlePass module not found, SW_Tip degraded to NotMax")
    self._BPDataUpdateHandle = nil
  end
  self:_RegisterEntryAccessBtns()
  self:_RegisterBattlePassRedDot()
  self:SetWidgetLuaBindingValue("Entry_BattlePass_SW_Access_ActiveWidgetIndex", self.SwAccessBattlePass)
  self:SetWidgetLuaBindingValue("Entry_Shop_SW_Access_ActiveWidgetIndex", self.SwAccessItemShop)
  self:_RefreshSWTip()
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if self.WidgetBP.Entry_BattlePass and self.WidgetBP.Entry_BattlePass.Text_Access then
    self.WidgetBP.Entry_BattlePass.Text_Access:SetText(_SP.MultiLanguageManager:GetLanguageTransData(locIDs.EntryAccess_BattlePass_Name))
  end
  if self.WidgetBP.Entry_Shop and self.WidgetBP.Entry_Shop.Text_Access then
    self.WidgetBP.Entry_Shop.Text_Access:SetText(_SP.MultiLanguageManager:GetLanguageTransData(locIDs.EntryAccess_Shop_Name))
  end
end

function c_UMG_Balatro_Entry:OnUnInitialize()
  _SP.Logger.Log(self.LogTag .. " OnUnInitialize")
  if self._UISystem then
    if self._RefreshHandle then
      self._UISystem:UnRegistOnRefreshEntry(self._RefreshHandle)
      self._RefreshHandle = nil
    end
    if self._BalatroEndHandle then
      self._UISystem:UnRegistOnBalatroEnd(self._BalatroEndHandle)
      self._BalatroEndHandle = nil
    end
  end
  if self._IntelCenterStaminaHandle then
    if self.IntelCenterModule then
      self.IntelCenterModule:UnRegisterStaminaChangedDelegate(self._IntelCenterStaminaHandle)
    end
    self._IntelCenterStaminaHandle = nil
  end
  self.IntelCenterModule = nil
  if self._CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._CoreTickHandle)
    self._CoreTickHandle = nil
  end
  if self._BPDataUpdateHandle then
    if self.BattlePassModule then
      self.BattlePassModule:UnregisterBattlePassDataUpdate(self._BPDataUpdateHandle)
    end
    self._BPDataUpdateHandle = nil
  end
  self.BattlePassModule = nil
  self:_UnregisterEntryAccessBtns()
  self:_UnregisterBattlePassRedDot()
end

function c_UMG_Balatro_Entry:OnShow()
  _SP.Logger.Log(self.LogTag .. " OnShow")
  self:SetWidgetLuaBindingValue("Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", self.CloseBtnModeX)
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  self:SetWidgetLuaBindingLocalizedText("Top_WBP_Common_Title_Txt_Title_Text", locIDs.Title)
  self:SetWidgetLuaBindingLocalizedText("Top_WBP_Common_Title_Txt_System_Text", locIDs.Subtitle)
  self:_CreateCurrencyWidget()
  self:_RefreshUI()
  self:_RefreshSWTip()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Top.UMG_Common_TopInfo_Group, 3, false)
end

function c_UMG_Balatro_Entry:OnHidden()
  self:_ClearCurrencyWidget()
  self.WidgetBP:StopAnimation(self.WidgetBP.Main_Loop)
end

function c_UMG_Balatro_Entry:_GetAnim(animName)
  return self.WidgetBP and self.WidgetBP[animName] or nil
end

function c_UMG_Balatro_Entry:_PlayAnim(animName, onFinished)
  self:BeginTimerAnimationOperation()
  if self._currentAnim and self.WidgetBP and self.WidgetBP:IsAnimationPlaying(self._currentAnim) then
    if self._currentAnimName then
      self:StopUserWidgetAnimation(self.WidgetBP, self._currentAnimName)
    end
    self.WidgetBP:SetAnimationCurrentTime(self._currentAnim, self._currentAnim:GetEndTime())
    self._currentAnim = nil
    self._currentAnimName = nil
    self._currentAnimCallback = nil
  end
  local anim = self:_GetAnim(animName)
  if not anim then
    _SP.Logger.LogVerbose(self.LogTag .. " _PlayAnim animation missing: " .. tostring(animName))
    if onFinished then
      onFinished()
    end
    self:EndTimerAnimationOperation()
    return
  end
  _SP.Logger.Log(self.LogTag .. " _PlayAnim start: " .. tostring(animName))
  self._currentAnim = anim
  self._currentAnimName = animName
  local request = {}
  self._currentAnimRequest = request
  self._currentAnimCallback = onFinished
  local args = {
    WidgetBP = self.WidgetBP,
    AnimationName = animName,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false
    }
  }
  args.LuaObject = self
  
  function args.Callback(controller)
    if controller._currentAnimRequest == request then
      controller._currentAnimRequest = nil
      controller._currentAnim = nil
      controller._currentAnimName = nil
      controller._currentAnimCallback = nil
    end
    if onFinished then
      onFinished()
    end
  end
  
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(args)
  self:EndTimerAnimationOperation()
end

function c_UMG_Balatro_Entry:_BlockInput()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
end

function c_UMG_Balatro_Entry:RestoreInput()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Balatro_Entry:OnEnterFromOutside(onFinished)
  self:_BlockInput()
  self:_PlayAnim("Main_In", function()
    self:RestoreInput()
    _SP.Logger.Log(self.LogTag .. " OnEnterFromOutside Main_In done -> Play Main_Loop")
    self.WidgetBP:PlayAnimation(self.WidgetBP.Main_Loop, 0, 0)
    if onFinished then
      onFinished()
    end
  end)
end

function c_UMG_Balatro_Entry:OnLeaveToOutside(onFinished)
  self:_PlayAnim("Main_Out", onFinished)
end

function c_UMG_Balatro_Entry:OnSwitchIn(onFinished)
  self:_BlockInput()
  self:_PlayAnim("SwichAnim_In", function()
    _SP.Logger.Log(self.LogTag .. " OnSwitchIn SwichAnim_In done -> Play Main_Loop")
    self.WidgetBP:PlayAnimation(self.WidgetBP.Main_Loop, 0, 0)
    if onFinished then
      onFinished()
    end
  end)
end

function c_UMG_Balatro_Entry:OnSwitchOut(onFinished)
  self:_BlockInput()
  self:_PlayAnim("SwichAnim_Out", onFinished)
end

function c_UMG_Balatro_Entry:_RefreshUI()
  if not self._UISystem then
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local mlm = _SP.MultiLanguageManager
  self:SetWidgetLuaBindingValue("Entry_Item_1_SW_Mode_ActiveWidgetIndex", self.SwModeSingle)
  self:SetWidgetLuaBindingValue("Entry_Item_1_Text_Single_Text", mlm:GetLanguageTransData(locIDs.EntryItem1Name))
  self:SetWidgetLuaBindingValue("Entry_Item_2_SW_Mode_ActiveWidgetIndex", self.SwModeOnline)
  self:SetWidgetLuaBindingValue("Entry_Item_2_Text_Online_Text", mlm:GetLanguageTransData(locIDs.EntryItem2Name))
  self:SetWidgetLuaBindingValue("Entry_Item_2_Text_Tip_ComingSoon_Text", mlm:GetLanguageTransData(locIDs.EntryItem_Text_ComingSoonHint))
  self:SetWidgetLuaBindingValue("Entry_Shop_Text_Tip_ItemShop_Text", mlm:GetLanguageTransData(locIDs.EntryItem_Text_TipComingSoon))
  local hasRun = self._UISystem:HasUnFinishedRun()
  local runNightmareLevelId = 0
  local runRoundIndex = 0
  if hasRun then
    self:SetWidgetLuaBindingValue("Entry_Item_1_SW_State_ActiveWidgetIndex", self.SwStateQuitMidGame)
    self:_RefreshProgressText()
    local runInfo = self._UISystem:GetUnFinishedRunInfo()
    runNightmareLevelId = runInfo and runInfo.level_id or 0
    runRoundIndex = runInfo and runInfo.round_index or 0
  else
    self:SetWidgetLuaBindingValue("Entry_Item_1_SW_State_ActiveWidgetIndex", self.SwStateUnlock)
    self:_RefreshTopUnlockedDifficulty()
  end
  self:SetWidgetLuaBindingValue("Entry_Item_1_InProgress_Visibility", hasRun and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Entry_Item_1_Text_InProgress_Text", mlm:GetLanguageTransData(locIDs.EntryItem_Text_InProgress))
  self:_RefreshNightmareTag(hasRun and runNightmareLevelId or 0, runRoundIndex)
end

function c_UMG_Balatro_Entry:_RefreshNightmareTag(level_id, currentRound)
  if not level_id or level_id <= 0 then
    self:SetWidgetLuaBindingValue("Entry_Item_1_Nightmare_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, level_id)
  if not levelRow then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", level_id, nil, "%s _RefreshNightmareTag level_id=%d not found", self.LogTag, level_id)
    self:SetWidgetLuaBindingValue("Entry_Item_1_Nightmare_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local maxRound, hellMaxRound = self._UISystem:GetMaxRoundAndHellMaxRoundByFieldID(levelRow.FieldID)
  if (hellMaxRound or 0) > 0 and (currentRound or 0) > (maxRound or 0) then
    self:SetWidgetLuaBindingValue("Entry_Item_1_Nightmare_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Entry_Item_1_Nightmare_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Balatro_Entry:_RefreshTopUnlockedDifficulty()
  local levels = self._UISystem:GetCurrentPlayerLevels()
  if not levels or 0 == #levels then
    self:SetWidgetLuaBindingValue("Entry_Item_1_Text_Difficulty_Text", "")
    return
  end
  local topLevelId = self._UISystem:GetCurrentHighestUnlockedLevelID()
  local displayIndex = self:_GetCurrentDifficultyDisplayIndex(topLevelId)
  if not displayIndex then
    _SP.Logger.LogWarn(self.LogTag .. " _RefreshTopUnlockedDifficulty cannot map highest unlocked level to display index")
    self:SetWidgetLuaBindingValue("Entry_Item_1_Text_Difficulty_Text", "")
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local romanNumeral = _SP.LocalizeUtil.GetRomaNumberText(displayIndex)
  local difficultyFmt = _SP.MultiLanguageManager:GetLanguageTransData(locIDs.DifficultySelect_DifficultyNameFormat)
  local difficultyText = UE.USPFunctionLibrary.FormatText_CPP(difficultyFmt, romanNumeral)
  self:SetWidgetLuaBindingValue("Entry_Item_1_Text_Difficulty_Text", difficultyText)
end

function c_UMG_Balatro_Entry:_GetCurrentDifficultyDisplayIndex(levelId)
  if not levelId or levelId <= 0 or not self._UISystem then
    return nil
  end
  for displayIndex, row in ipairs(self._UISystem:GetCurrentPlayerLevels() or {}) do
    if row and tonumber(row.ID) == tonumber(levelId) then
      return displayIndex
    end
  end
  return nil
end

function c_UMG_Balatro_Entry:_RefreshProgressText()
  local runInfo = self._UISystem:GetUnFinishedRunInfo()
  if not runInfo or not runInfo.level_id then
    _SP.Logger.LogWarn(self.LogTag .. " _RefreshProgressText runInfo or level_id is nil")
    return
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, runInfo.level_id)
  if not levelRow then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", runInfo.level_id, nil, "%s _RefreshProgressText level_id=%d not found", self.LogTag, runInfo.level_id)
    return
  end
  local roundIndex = runInfo.round_index or 0
  local maxRound, hellMaxRound = self._UISystem:GetMaxRoundAndHellMaxRoundByFieldID(levelRow.FieldID)
  if roundIndex > (maxRound or 0) then
  end
  local displayMaxRound = hellMaxRound or 0 or maxRound or 0
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local displayIndex = self:_GetCurrentDifficultyDisplayIndex(runInfo.level_id)
  if not displayIndex then
    _SP.Logger.LogWarn(self.LogTag .. " _RefreshProgressText cannot map level_id to difficulty display index: " .. tostring(runInfo.level_id))
    return
  end
  local romanNumeral = _SP.LocalizeUtil.GetRomaNumberText(displayIndex)
  local difficultyFmt = _SP.MultiLanguageManager:GetLanguageTransData(locIDs.DifficultySelect_DifficultyNameFormat)
  local difficultyText = UE.USPFunctionLibrary.FormatText_CPP(difficultyFmt, romanNumeral)
  local combined = string.format("%s %d/%d", difficultyText, roundIndex, displayMaxRound)
  self:SetWidgetLuaBindingValue("Entry_Item_1_Text_Difficulty_Text", combined)
  self:SetWidgetLuaBindingLocalizedText("Entry_Item_1_Btn_Settlement_WBPText", locIDs.EntryItem_BtnSettlement)
  self:SetWidgetLuaBindingLocalizedText("Entry_Item_1_Btn_ContinueChallenge_WBPText", locIDs.EntryItem_BtnContinueChallenge)
end

function c_UMG_Balatro_Entry:_OnRefreshEntry()
  _SP.Logger.Log(self.LogTag .. " _OnRefreshEntry")
  self:_RefreshUI()
end

function c_UMG_Balatro_Entry:_OnBalatroEnd(result, first_pass_rewards, repeated_rewards)
  _SP.Logger.LogFormat("%s _OnBalatroEnd result=%s", self.LogTag, tostring(result))
end

function c_UMG_Balatro_Entry:_CreateCurrencyWidget()
  if not self.PopupModule then
    _SP.Logger.LogWarn(self.LogTag .. " _CreateCurrencyWidget PopupModule is nil")
    return
  end
  self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
  self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self._OnShowCurrencyWidget)
end

function c_UMG_Balatro_Entry:_OnShowCurrencyWidget()
  if not self.PopupModule then
    return
  end
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return
  end
  local StaminaItemID = self:_GetIntelCenterStaminaItemID()
  if not StaminaItemID then
    return
  end
  local CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  if not CurrencyList then
    _SP.Logger.LogWarn(self.LogTag .. " _OnShowCurrencyWidget CurrencyList is nil")
    return
  end
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Top.Slot_Currency_1, self.WidgetBP, self.ControllerID, CurrencyList.WidgetBP, CurrencyList.ControllerID)
  CurrencyList.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  CurrencyList:OnShowListCurrencyByItemIDs({
    {
      currencyID = StaminaItemID,
      luaObject = self,
      Callback = self._OnClickIntelCenterStamina,
      isShowAdd = true
    }
  })
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  self:_RefreshIntelCenterStaminaCurrency(CurrencyList)
  if not self._StaminaTimer then
    self._StaminaTimer = _SP.DeclarationUtil.LuaTimerEvent()
    self._StaminaTimer:Bind(self, self._OnStaminaTimerTick)
  end
  self._StaminaTimer:Start(true, 0.1)
  local featureKey = self.ParentSubModule.SubModuleConfig.FeatureKey
  if featureKey and "" ~= featureKey then
    CurrencyList:OnShowRuleBtn(featureKey)
  end
end

function c_UMG_Balatro_Entry:_GetIntelCenterStaminaItemID()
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

function c_UMG_Balatro_Entry:_GetCurrencyListWidget()
  if not self.PopupModule then
    return nil
  end
  return self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
end

function c_UMG_Balatro_Entry:_RefreshIntelCenterStaminaCurrency(CurrencyList)
  local List = CurrencyList or self:_GetCurrencyListWidget()
  if not (List and List.WidgetBP) or not List.WidgetBP.ListCurrency then
    return
  end
  local EntryWidget = List.WidgetBP.ListCurrency:GetEntryWidgetFromItem(0)
  if EntryWidget and EntryWidget.TextBlock_StaminaNum and self.IntelCenterModule then
    local StaminaCurrent = self.IntelCenterModule:GetCurrentStamina() or 0
    local StaminaCapacity = self.IntelCenterModule:GetStaminaCapacity() or 0
    EntryWidget.TextBlock_StaminaNum:SetText(string.format("%d/%d", StaminaCurrent, StaminaCapacity))
    if not self._bStaminaCurrencyReady and self._StaminaTimer then
      self._bStaminaCurrencyReady = true
      self._StaminaTimer:Start(true, 1)
    end
  end
end

function c_UMG_Balatro_Entry:_OnIntelCenterStaminaChanged()
  self:_RefreshIntelCenterStaminaCurrency()
end

function c_UMG_Balatro_Entry:_OnStaminaTimerTick()
  self:_RefreshIntelCenterStaminaCurrency()
end

function c_UMG_Balatro_Entry:OnCoreTick(DeltaTime)
  if self._StaminaTimer then
    self._StaminaTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Balatro_Entry:_OnClickIntelCenterStamina()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.IntelCenter
  }, "StaminaExchangeUI")
end

function c_UMG_Balatro_Entry:_ClearCurrencyWidget()
  if self._StaminaTimer then
    self._StaminaTimer:Pause()
    self._StaminaTimer:UnBind()
    self._StaminaTimer = nil
  end
  self._bStaminaCurrencyReady = false
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_Balatro_Entry:_OnConfirmSettlement()
  _SP.Logger.Log(self.LogTag .. " _OnConfirmSettlement \226\134\146 RequestStartSettlement")
  if self._UISystem then
    self._UISystem:RequestStartSettlement()
  end
end

function c_UMG_Balatro_Entry:_OnCancelSettlement()
  _SP.Logger.Log(self.LogTag .. " _OnCancelSettlement")
end

function c_UMG_Balatro_Entry:_RegisterEntryAccessBtns()
  if self.WidgetBP.Entry_BattlePass and self.WidgetBP.Entry_BattlePass.Btn_Click and self.WidgetBP.Entry_BattlePass.Btn_Click.OnClicked then
    self._BtnBattlePassHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Entry_BattlePass.Btn_Click.OnClicked, self, self._OnBtnBattlePassClicked)
  end
  if self.WidgetBP.Entry_Shop and self.WidgetBP.Entry_Shop.Btn_Click and self.WidgetBP.Entry_Shop.Btn_Click.OnClicked then
    self._BtnItemShopHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Entry_Shop.Btn_Click.OnClicked, self, self._OnBtnItemShopClicked)
  end
end

function c_UMG_Balatro_Entry:_UnregisterEntryAccessBtns()
  if self._BtnBattlePassHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BtnBattlePassHandle)
    self._BtnBattlePassHandle = nil
  end
  if self._BtnItemShopHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BtnItemShopHandle)
    self._BtnItemShopHandle = nil
  end
end

function c_UMG_Balatro_Entry:_RegisterBattlePassRedDot()
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn(self.LogTag .. " _RegisterBattlePassRedDot RedDotUI module nil, skip")
    return
  end
  local redDotWidget = self.WidgetBP.Entry_BattlePass and self.WidgetBP.Entry_BattlePass.UMG_Common_RedDot
  if not redDotWidget then
    _SP.Logger.LogWarn(self.LogTag .. " _RegisterBattlePassRedDot Entry_BattlePass.UMG_Common_RedDot nil, skip")
    return
  end
  local RedDotConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  self._BPEntryRedDotRegisterId = self.RedDotUIModule:RegisterRedDotWidget(RedDotConfig.IntelCenter_GameplayEntry_Reward, redDotWidget, SystemFunctionType.Balatro)
end

function c_UMG_Balatro_Entry:_UnregisterBattlePassRedDot()
  if self._BPEntryRedDotRegisterId and self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self._BPEntryRedDotRegisterId)
  end
  self._BPEntryRedDotRegisterId = nil
end

function c_UMG_Balatro_Entry:_OnBtnBattlePassClicked()
  _SP.Logger.Log(self.LogTag .. " _OnBtnBattlePassClicked \226\134\146 _UISystem:OpenBattlePass")
  if self._UISystem and self._UISystem.OpenBattlePass then
    self._UISystem:OpenBattlePass()
  end
end

function c_UMG_Balatro_Entry:_OnBtnItemShopClicked()
end

function c_UMG_Balatro_Entry:_OnBattlePassDataUpdate(...)
  self:_RefreshSWTip()
end

function c_UMG_Balatro_Entry:_RefreshSWTip()
  self:SetWidgetLuaBindingValue("Entry_Shop_SW_Access_ActiveWidgetIndex", self.SwAccessItemShop)
  self:SetWidgetLuaBindingValue("Entry_Shop_SW_Tip_ActiveWidgetIndex", self.SwTipItemShop)
  self:SetWidgetLuaBindingValue("Entry_BattlePass_SW_Access_ActiveWidgetIndex", self.SwAccessBattlePass)
  self:SetWidgetLuaBindingValue("Entry_BattlePass_SW_Tip_ActiveWidgetIndex", self.SwTipBattlePass)
  if not self.BattlePassModule then
    self:SetWidgetLuaBindingValue("Entry_BattlePass_Text_Level_Text", "0")
    self:SetWidgetLuaBindingValue("Entry_BattlePass_SW_Level_ActiveWidgetIndex", self.SwLevelNotMax)
    self:SetWidgetLuaBindingValue("Entry_BattlePass_Text_NotMax_Text", "")
    return
  end
  local battlePassID = self:_GetBattlePassID()
  local curLevel = self.BattlePassModule:GetBattlePassLevel(battlePassID) or 0
  local maxLevel = self.BattlePassModule:GetBattlePassMaxLevel(battlePassID) or 0
  _SP.Logger.LogFormat("%s _RefreshSWTip BPID=%s curLevel=%s maxLevel=%s", self.LogTag, tostring(battlePassID), tostring(curLevel), tostring(maxLevel))
  self:SetWidgetLuaBindingValue("Entry_BattlePass_Text_Level_Text", tostring(curLevel))
  if maxLevel > 0 and curLevel >= maxLevel then
    self:SetWidgetLuaBindingValue("Entry_BattlePass_SW_Level_ActiveWidgetIndex", self.SwLevelMax)
  else
    self:SetWidgetLuaBindingValue("Entry_BattlePass_SW_Level_ActiveWidgetIndex", self.SwLevelNotMax)
    self:_RefreshNextLandmarkReward()
  end
end

function c_UMG_Balatro_Entry:_ParseAwardEntry(awardEntry)
  if type(awardEntry) == "string" then
    local parts = _SP.SPUtil.split(awardEntry, "=")
    return tonumber(parts[1]), tonumber(parts[2])
  elseif type(awardEntry) == "table" then
    return tonumber(awardEntry.ItemID or awardEntry.Id or awardEntry.id), tonumber(awardEntry.Num or awardEntry.ItemNum or awardEntry.num)
  end
  return nil, nil
end

function c_UMG_Balatro_Entry:_RefreshNextLandmarkReward()
  if not self.BattlePassModule or not self.BattlePassModule.GetNextLandmarkLevelRow then
    self:_ClearNextLandmarkReward()
    return
  end
  local battlePassID = self:_GetBattlePassID()
  local row = self.BattlePassModule:GetNextLandmarkLevelRow(battlePassID)
  if not (row and row.Award) or 0 == #row.Award then
    self:_ClearNextLandmarkReward()
    return
  end
  local ItemID, ItemNum = self:_ParseAwardEntry(row.Award[1])
  if not ItemID or not ItemNum then
    self:_ClearNextLandmarkReward()
    return
  end
  self:SetWidgetLuaBindingValue("Entry_BattlePass_Text_NotMax_Text", string.format("\195\151%d", ItemNum))
  self:SetWidgetLuaBindingValue("Entry_BattlePass_Icon_Currency_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  _SP.UIManager.UIIconManager:LoadItemIcon(ItemID, self, self._OnLoadNextLandmarkIcon)
end

function c_UMG_Balatro_Entry:_OnLoadNextLandmarkIcon(TextureAsset)
  if not TextureAsset then
    return
  end
  self:SetWidgetLuaBindingValue("Entry_BattlePass_Icon_Currency_SetBrushFromTexture", TextureAsset)
end

function c_UMG_Balatro_Entry:_ClearNextLandmarkReward()
  self:SetWidgetLuaBindingValue("Entry_BattlePass_Icon_Currency_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Entry_BattlePass_Text_NotMax_Text", "")
end

function c_UMG_Balatro_Entry:_GetBattlePassID()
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

function c_UMG_Balatro_Entry:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " BindEvent_Top_CloseGroup_Clicked \226\134\146 RequestExitOutside")
  local mainCtrl = self.ViewModel:GetWidgetLuaObject("UMG_Balatro_OutsideTheGame_V2")
  if mainCtrl then
    if mainCtrl.GetCurrentPanel then
      local currentPanel = mainCtrl:GetCurrentPanel()
      if currentPanel and "Entry" ~= currentPanel then
        return
      end
    end
    if mainCtrl.RequestExitOutside then
      mainCtrl:RequestExitOutside()
      return
    end
  end
  if self._UISystem then
    self._UISystem:TryExitSystem()
  end
end

function c_UMG_Balatro_Entry:BindEvent_Entry_Item_1_Btn_Click_OnClicked()
  self:_OpenDifficultySelect()
end

function c_UMG_Balatro_Entry:BindEvent_Entry_Item_1_Btn_OpenDifficulty_OnClicked()
  self:_OpenDifficultySelect()
end

function c_UMG_Balatro_Entry:_OpenDifficultySelect()
  _SP.Logger.Log(self.LogTag .. " \226\134\146 OpenDifficultySelect")
  if self._UISystem then
    self._UISystem:OpenDifficultySelect()
  end
end

function c_UMG_Balatro_Entry:BindEvent_Entry_Item_1_Btn_Settlement_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " BindEvent_Entry_Item_1_Btn_Settlement -> open confirm dialog")
  if not self.PopupModule then
    _SP.Logger.LogWarn(self.LogTag .. " Popup module not found")
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if not (locIDs.Dialog_SettlementTitle and not (locIDs.Dialog_SettlementTitle <= 0) and locIDs.Dialog_SettlementContent) or locIDs.Dialog_SettlementContent <= 0 then
    _SP.Logger.LogWarn(self.LogTag .. " Dialog_Settlement LocID not configured, skip confirm dialog")
    self:_OnConfirmSettlement()
    return
  end
  self.PopupModule:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(locIDs.Dialog_SettlementTitle),
    content = _SP.MultiLanguageManager:GetLanguageTransData(locIDs.Dialog_SettlementContent),
    luaObject = self,
    confirmCallBack = self._OnConfirmSettlement,
    cancelCallBack = self._OnCancelSettlement,
    isNotShowClose = true
  })
end

function c_UMG_Balatro_Entry:BindEvent_Entry_Item_1_Btn_ContinueChallenge_ButtonClickedEvent()
  if not self._UISystem then
    return
  end
  local runInfo = self._UISystem:GetUnFinishedRunInfo()
  if not (runInfo and runInfo.level_id) or runInfo.level_id <= 0 then
    _SP.Logger.LogWarn(self.LogTag .. " ContinueChallenge: invalid runInfo or level_id")
    return
  end
  self._UISystem:ContinueOrStartRun(runInfo.level_id)
end

function c_UMG_Balatro_Entry:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B) then
    self:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
    return true
  end
  return false
end

return c_UMG_Balatro_Entry
