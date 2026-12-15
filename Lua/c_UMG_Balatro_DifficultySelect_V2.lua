local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local RunStatusMap = ProtoCommMacroEnum.EnmBalatroRunStatus
local c_UMG_Balatro_DifficultySelect_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_DifficultySelect_V2:OnConstruct()
  self.LogTag = "[BalatroDifficultySelect]"
  _SP.Logger.Log(self.LogTag .. " OnConstruct")
  self.CloseBtnModeReturn = 1
  self.SwBtnStart = 0
  self.SwBtnHB = 1
  self.SwBtnLimited = 2
  self.SwBtnSettle1 = 3
  self.RomanNumberPathFormat = "/Game/UI/Common/Atlas/Sprites/Common/Roman_numerals/img_fuben_rukou_tab_shuzi_%02d.img_fuben_rukou_tab_shuzi_%02d"
  self.RomanNumberMin = 1
  self.RomanNumberMax = 10
  self.DifficultyToastHoldTime = 3.0
  self._TabBtnHandles = {}
  self._bShown = false
end

function c_UMG_Balatro_DifficultySelect_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Difficulty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_FirstClear_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_FirstClear_Energy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Repeat_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Repeat_Energy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reward_Repeat_Icon_Energy_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Reward_Repeat_Text_EnergyCost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DifficultyLevel_Toast_Text_DifficultyLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DifficultyLevel_Toast_Text_Unlock_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DifficultyLevel_Toast_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TurnInfo_Text_InfoTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TurnInfo_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TurnInfo_Img_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BonusInfo_Text_InfoTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BonusInfo_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BonusInfo_Img_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DifficultyEffect_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_DifficultyEffect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Start_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Settle_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Resume_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Settle_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Role_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Role_Name_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Role_Name_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Role_Name_Img_Num_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Nightmare_Text_Nightmare_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.Log(self.LogTag .. " OnInitialize")
  self._SelectedLevelId = 0
  self._DifficultyList = {}
  self._UISystem = self.ParentSubModule:GetSubModuleSystem("BalatroEntranceUI")
  if not self._UISystem then
    _SP.Logger.LogError(self.LogTag .. " OnInitialize UISystem is nil")
    return
  end
  self._RefreshHandle = self._UISystem:RegistOnRefreshDifficulty(self, self._OnRefreshDifficulty)
  self._BalatroEndHandle = self._UISystem:RegistOnBalatroEnd(self, self._OnBalatroEnd)
  self._BalatroStartFailedHandle = self._UISystem:RegistOnBalatroStartFailed(self, self._OnBalatroStartFailed)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  if self.IntelCenterModule then
    self._IntelCenterStaminaHandle = self.IntelCenterModule:RegisterStaminaChangedDelegate(self, self._OnIntelCenterStaminaChanged)
  else
    _SP.Logger.LogWarn(self.LogTag .. " IntelCenter module not found, currency degraded to hidden")
    self._IntelCenterStaminaHandle = nil
  end
  self._CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self._TabListController = PlatformUIModule:GetWidgetController("UniFallView", self.WidgetBP.UniFallView)
    self._TabListController:RegisterUniFallViewBind({
      LuaObject = self,
      BP_OnEntryInitialized = self._OnTabEntryInitialized,
      ItemBindFunc = self._OnTabEntryBind,
      ItemUnBindFunc = self._OnTabEntryUnBind
    })
    if self.WidgetBP.UniFallView and self.WidgetBP.UniFallView.BP_OnListInitFinished then
      self._TabListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView.BP_OnListInitFinished, self, self._OnTabListInitFinished)
    end
    if self.WidgetBP.UniFallView and self.WidgetBP.UniFallView.BP_OnFinishedScrolling then
      self._TabFinishedScrollingHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView.BP_OnFinishedScrolling, self, self._OnTabFinishedScrolling)
    else
      _SP.Logger.LogWarn(self.LogTag .. " OnInitialize UniFallView BP_OnFinishedScrolling is nil")
    end
  else
    _SP.Logger.LogWarn(self.LogTag .. " OnInitialize PlatformUIModule is nil")
  end
  if self.WidgetBP.Reward_FirstClear and self.WidgetBP.Reward_FirstClear.UniFallView_Reward then
    self._RewardFirstClearInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Reward_FirstClear.UniFallView_Reward.BP_OnEntryInitialized, self, self._OnFirstClearRewardInitialized)
    self._RewardFirstClearReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Reward_FirstClear.UniFallView_Reward.BP_OnEntryReleased, self, self._OnFirstClearRewardReleased)
  end
  if self.WidgetBP.Reward_Repeat and self.WidgetBP.Reward_Repeat.UniFallView_Reward then
    self._RewardRepeatInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Reward_Repeat.UniFallView_Reward.BP_OnEntryInitialized, self, self._OnRepeatRewardInitialized)
    self._RewardRepeatReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Reward_Repeat.UniFallView_Reward.BP_OnEntryReleased, self, self._OnRepeatRewardReleased)
  end
  self._FirstClearClickHandles = {}
  self._RepeatClickHandles = {}
  self:_BuildDifficultyList()
  self:_CalcDefaultSelectedLevelId()
  self:SetWidgetLuaBindingValue("Function_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  local BalatroModule = self:GetOtherSubModule("Balatro")
  if BalatroModule then
    self.LogicDriver = BalatroModule:GetLogicDriver()
    if self.LogicDriver then
      self.BindGameStart = self.LogicDriver.OnGameStarted:Register(self, self.OnGameStart)
    end
  end
  self:SetWidgetLuaBindingLocalizedText("Nightmare_Text_Nightmare_Text", 1690000159)
end

function c_UMG_Balatro_DifficultySelect_V2:OnUnInitialize()
  _SP.Logger.Log(self.LogTag .. " OnUnInitialize")
  if self._UISystem then
    if self._RefreshHandle then
      self._UISystem:UnRegistOnRefreshDifficulty(self._RefreshHandle)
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
  if self._TabFinishedScrollingHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TabFinishedScrollingHandle)
    self._TabFinishedScrollingHandle = nil
  end
  if self._TabListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TabListInitFinishedHandle)
    self._TabListInitFinishedHandle = nil
  end
  if self._TabListController then
    self._TabListController:Release()
    self._TabListController = nil
  end
  if self._TabBtnHandles then
    for index, handle in pairs(self._TabBtnHandles) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
      self._TabBtnHandles[index] = nil
    end
  end
  if self._RewardFirstClearInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardFirstClearInitHandle)
    self._RewardFirstClearInitHandle = nil
  end
  if self._RewardFirstClearReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardFirstClearReleasedHandle)
    self._RewardFirstClearReleasedHandle = nil
  end
  if self._RewardRepeatInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardRepeatInitHandle)
    self._RewardRepeatInitHandle = nil
  end
  if self._RewardRepeatReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardRepeatReleasedHandle)
    self._RewardRepeatReleasedHandle = nil
  end
  self:_UnbindAllRewardClicks()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.LogicDriver and self.BindGameStart then
    self.LogicDriver.OnGameStarted:UnRegister(self.BindGameStart)
    self.BindGameStart = nil
  end
  self.LogicDriver = nil
end

function c_UMG_Balatro_DifficultySelect_V2:OnShow()
  _SP.Logger.Log(self.LogTag .. " OnShow")
  self:RestoreInput()
  self:SetWidgetLuaBindingValue("Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", self.CloseBtnModeReturn)
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  self:SetWidgetLuaBindingLocalizedText("Top_WBP_Common_Title_Txt_Title_Text", locIDs.Subtitle)
  self:SetWidgetLuaBindingLocalizedText("Top_WBP_Common_Title_Txt_System_Text", locIDs.DifficultySelect_Title)
  self:SetWidgetLuaBindingLocalizedText("DifficultyEffect_Text_Title_Text", locIDs.DifficultySelect_RoomEffect_Title)
  self:SetWidgetLuaBindingLocalizedText("Reward_FirstClear_UMG_Common_Label_Text_Title_Text", locIDs.DifficultySelect_RewardFirstClear)
  self:SetWidgetLuaBindingLocalizedText("Reward_Repeat_UMG_Common_Label_Text_Title_Text", locIDs.DifficultySelect_RewardRepeat)
  if self.WidgetBP.UniFallView then
    self.WidgetBP.UniFallView:BP_CancelScrollIntoView()
    self.WidgetBP.UniFallView:SetScrollOffset(0)
  end
  self:_BuildDifficultyList()
  self:_CalcDefaultSelectedLevelId()
  if self.WidgetBP.UniFallView then
    self.WidgetBP.UniFallView:BP_SetListItems(#self._DifficultyList)
  end
  self:_RefreshDetail()
  self._bShown = true
  self:_CheckNewUnlockToast()
  _SP.UIManager:SwitchFocus(self.WidgetBP.UniFallView)
  self.WidgetBP.Btn_Settle.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001003))
  self.WidgetBP.Btn_Settle_1.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001003))
  self.WidgetBP.Btn_Start.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001004))
  self.WidgetBP.Btn_Resume.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001004))
  local sys = self.ParentSubModule:GetSubModuleSystem("BalatroEntranceUI")
  local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
  local currChar = sys:GetCurrentCharacter()
  if nil ~= currChar then
    self:SetWidgetLuaBindingLocalizedText("UMG_Role_Name_Text_Name_Text", currChar.CharacterConfig.Name)
    self:SetWidgetLuaBindingLocalizedText("UMG_Role_Name_Txt_Num_Text", currChar.EffectDesc)
    self.IconLoader:LoadIcon(currChar.DisplayConfig.PortraitIcon, self, function(s, tex)
      if nil == tex then
        return
      end
      local material = self.WidgetBP.Img_Role:GetDynamicMaterial()
      if material then
        material:SetTextureParameterValue("BaseColorTexture", tex)
      end
    end)
    self.IconLoader:LoadIcon(currChar.DisplayConfig.EntrancePortraitIconBg, self, function(s, tex)
      if nil == tex then
        return
      end
      local material = self.WidgetBP.UMG_Role.Img_Role_Bg:GetDynamicMaterial()
      if material then
        material:SetTextureParameterValue("BaseColorTexture", tex)
      end
    end)
    self.IconLoader:LoadIcon(currChar.DisplayConfig.NumberIcon, self, function(s, tex)
      if nil == tex then
        return
      end
      s:SetWidgetLuaBindingValue("UMG_Role_Name_Img_Num_SetBrushFromTexture", tex)
    end)
  end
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
end

function c_UMG_Balatro_DifficultySelect_V2:OnHidden()
  self._bShown = false
  self:_ClearCurrencyWidget()
  self:_UnbindAllTabBtns()
  if self._DifficultyToastHoldTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self._DifficultyToastHoldTimerHandle)
    self._DifficultyToastHoldTimerHandle = nil
  end
  self._SelectedLevelId = 0
  self._SelectedTabWidget = nil
  self._TabWidgetLastSelected = nil
end

function c_UMG_Balatro_DifficultySelect_V2:_BuildDifficultyList()
  self._DifficultyList = {}
  local rows = self._UISystem and self._UISystem:GetCurrentPlayerLevels() or {}
  if 0 == #rows then
    _SP.Logger.LogWarn(string.format("%s _BuildDifficultyList no level configured for current PlayerID=%s", tostring(self.LogTag), tostring(self._UISystem and self._UISystem:GetCurrentPlayerID())))
    return
  end
  local unlockedSet = {}
  local unlocked = self._UISystem:GetUnlockFields() or {}
  for _, row in pairs(unlocked) do
    unlockedSet[row.ID] = true
  end
  for _, row in ipairs(rows) do
    self._DifficultyList[#self._DifficultyList + 1] = {
      Config = row,
      IsUnlocked = unlockedSet[row.ID] == true
    }
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_CalcDefaultSelectedLevelId()
  if not self._UISystem then
    return
  end
  if self._UISystem:HasUnFinishedRun() then
    local runInfo = self._UISystem:GetUnFinishedRunInfo()
    if runInfo and runInfo.level_id and runInfo.level_id > 0 then
      self._SelectedLevelId = runInfo.level_id
      return
    end
  end
  local maxUnlockedId = 0
  for _, item in ipairs(self._DifficultyList) do
    if item.IsUnlocked and maxUnlockedId < item.Config.ID then
      maxUnlockedId = item.Config.ID
    end
  end
  self._SelectedLevelId = maxUnlockedId
end

function c_UMG_Balatro_DifficultySelect_V2:_RefreshDetail()
  if not self._UISystem then
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if self._SelectedLevelId <= 0 then
    return
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, self._SelectedLevelId)
  if not levelRow then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", self._SelectedLevelId, nil, "%s _RefreshDetail level_id=%d not found", self.LogTag, self._SelectedLevelId)
    return
  end
  local difficultyName = _SP.MultiLanguageManager:GetLanguageTransData(levelRow.Name or "")
  self:SetWidgetLuaBindingValue("Text_Title_Text", difficultyName)
  local hasEffectDesc = levelRow.Desc and 0 ~= levelRow.Desc
  if hasEffectDesc then
    self:SetWidgetLuaBindingLocalizedText("Text_DifficultyEffect_Text", levelRow.Desc)
  end
  if self.WidgetBP.DifficultyEffect then
    self.WidgetBP.DifficultyEffect:SetVisibility(hasEffectDesc and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.SPScrollBox then
    self.WidgetBP.SPScrollBox:SetVisibility(hasEffectDesc and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  end
  local displayIndex = self._UISystem:GetDifficultyDisplayIndex(self._SelectedLevelId)
  if displayIndex then
    local romanNumeral = _SP.LocalizeUtil.GetRomaNumberText(displayIndex)
    local difficultyFmt = _SP.MultiLanguageManager:GetLanguageTransData(locIDs.DifficultySelect_DifficultyNameFormat)
    local difficultyText = UE.USPFunctionLibrary.FormatText_CPP(difficultyFmt, romanNumeral)
    self:SetWidgetLuaBindingValue("Text_Difficulty_Text", difficultyText)
  else
    _SP.Logger.LogWarn(string.format("%s _RefreshDetail cannot resolve difficulty display index: level_id=%s", self.LogTag, tostring(self._SelectedLevelId)))
    self:SetWidgetLuaBindingValue("Text_Difficulty_Text", "")
  end
  if self.WidgetBP.Nightmare then
    local hellRound = self._UISystem:GetHellStartRoundIndex(self._SelectedLevelId)
    if hellRound and hellRound > 0 then
      self.WidgetBP.Nightmare:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self.WidgetBP.Nightmare:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self:_RefreshEnergyCost()
  self:_RefreshRewardList(levelRow)
  self:_RefreshFunctionTip(levelRow)
  self:_RefreshHBBtn()
  self:_RefreshInfoItems(self._SelectedLevelId, levelRow)
end

function c_UMG_Balatro_DifficultySelect_V2:_RefreshFunctionTip(levelRow)
  if not self._UISystem then
    return
  end
  local hasRun = self._UISystem:HasUnFinishedRun()
  local runInfo = hasRun and self._UISystem:GetUnFinishedRunInfo() or nil
  local isCurrentRun = nil ~= runInfo and runInfo.level_id == self._SelectedLevelId
  if not isCurrentRun then
    self:SetWidgetLuaBindingValue("Function_Tip_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("Function_Tip_Visibility", UE.ESlateVisibility.Visible)
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if self:_IsRunInEndedState(runInfo) then
    self:SetWidgetLuaBindingLocalizedText("Function_Tip_Text_Limit_Text", locIDs.DifficultySelect_FunctionTip_EndOfRun)
    return
  end
  local roundIndex = runInfo.round_index or 0
  local maxRound, hellMaxRound = self._UISystem:GetMaxRoundAndHellMaxRoundByFieldID(levelRow.FieldID)
  local progressFmt = _SP.MultiLanguageManager:GetLanguageTransData(locIDs.DifficultySelect_FunctionTipFormat)
  local _maxRound = roundIndex > maxRound and hellMaxRound or maxRound
  local progressText = UE.USPFunctionLibrary.FormatText_CPP(progressFmt, roundIndex, _maxRound)
  self:SetWidgetLuaBindingValue("Function_Tip_Text_Limit_Text", progressText)
end

function c_UMG_Balatro_DifficultySelect_V2:_RefreshEnergyCost()
  self:SetWidgetLuaBindingValue("Reward_FirstClear_Energy_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Reward_Repeat_Energy_Visibility", UE.ESlateVisibility.Visible)
  local cost = self:_GetRepeatedStaminaCost()
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local energyFmt = _SP.MultiLanguageManager:GetLanguageTransData(locIDs.DifficultySelect_EnergyCostFormat)
  local energyText = UE.USPFunctionLibrary.FormatText_CPP(energyFmt, cost)
  self:SetWidgetLuaBindingValue("Reward_Repeat_Text_EnergyCost_Text", energyText)
  self:_LoadStaminaIcon()
end

function c_UMG_Balatro_DifficultySelect_V2:_LoadStaminaIcon()
  if not self.IconLoader then
    return
  end
  local IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  if not IntelCenterModule then
    _SP.Logger.LogWarn(self.LogTag .. " _LoadStaminaIcon IntelCenter module nil")
    return
  end
  local staminaItemID = IntelCenterModule:GetStaminaRestoreItemID()
  if not staminaItemID or staminaItemID <= 0 then
    _SP.Logger.LogWarn(self.LogTag .. " _LoadStaminaIcon staminaItemID invalid")
    return
  end
  local itemConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, staminaItemID)
  if not itemConfig or type(itemConfig.Icon) ~= "string" or itemConfig.Icon == "" then
    _SP.Logger.LogCfgError("C_ItemUITable", staminaItemID, "Icon", "%s _LoadStaminaIcon C_ItemUITable[%s].Icon invalid", self.LogTag, tostring(staminaItemID))
    return
  end
  self.IconLoader:LoadIcon(itemConfig.Icon, self, self._OnLoadStaminaIcon)
end

function c_UMG_Balatro_DifficultySelect_V2:_OnLoadStaminaIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Reward_Repeat_Icon_Energy_SetBrushFromTexture", Texture)
end

function c_UMG_Balatro_DifficultySelect_V2:_RefreshInfoItems(level_id, levelRow)
  if not levelRow then
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local hellRound = self._UISystem and self._UISystem:GetHellStartRoundIndex(level_id) or nil
  local arrowVis
  if nil == hellRound then
    _SP.Logger.LogWarn(string.format("%s _RefreshInfoItems GetHellStartRoundIndex returned nil level_id=%s", self.LogTag, tostring(level_id)))
    arrowVis = UE.ESlateVisibility.Collapsed
  elseif hellRound > 0 then
    arrowVis = UE.ESlateVisibility.SelfHitTestInvisible
  else
    arrowVis = UE.ESlateVisibility.Collapsed
  end
  local maxRound, hellMaxRound = self._UISystem:GetMaxRoundAndHellMaxRoundByFieldID(levelRow.FieldID)
  self:SetWidgetLuaBindingLocalizedText("TurnInfo_Text_InfoTitle_Text", locIDs.DifficultySelect_TurnInfo_Title)
  self:SetWidgetLuaBindingValue("TurnInfo_Text_Num_Text", tostring(maxRound))
  self:SetWidgetLuaBindingValue("TurnInfo_Img_Arrow_Visibility", arrowVis)
  self:SetWidgetLuaBindingLocalizedText("BonusInfo_Text_InfoTitle_Text", locIDs.DifficultySelect_BonusInfo_Title)
  self:SetWidgetLuaBindingValue("BonusInfo_Text_Num_Text", tostring(levelRow.BestPoint or 0))
  self:SetWidgetLuaBindingValue("BonusInfo_Img_Arrow_Visibility", arrowVis)
end

function c_UMG_Balatro_DifficultySelect_V2:_CheckNewUnlockToast()
  if not self._bShown then
    _SP.Logger.Log(self.LogTag .. " _CheckNewUnlockToast skip: not shown yet (deferred to OnShow)")
    return
  end
  if not self._UISystem then
    _SP.Logger.Log(self.LogTag .. " _CheckNewUnlockToast skip: UISystem nil")
    return
  end
  local maxUnlockedId = 0
  for _, item in ipairs(self._DifficultyList) do
    if item.IsUnlocked and maxUnlockedId < item.Config.ID then
      maxUnlockedId = item.Config.ID
    end
  end
  if maxUnlockedId <= 0 then
    _SP.Logger.Log(self.LogTag .. " _CheckNewUnlockToast skip: maxUnlockedId=0")
    return
  end
  local isNew = self._UISystem:IsNewUnlock(maxUnlockedId)
  if not isNew then
    _SP.Logger.LogFormat("%s _CheckNewUnlockToast skip: IsNewUnlock=false maxUnlockedId=%d", self.LogTag, maxUnlockedId)
    self:SetWidgetLuaBindingValue("DifficultyLevel_Toast_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  _SP.Logger.LogFormat("%s _CheckNewUnlockToast play toast: maxUnlockedId=%d", self.LogTag, maxUnlockedId)
  if self._DifficultyToastHoldTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self._DifficultyToastHoldTimerHandle)
    self._DifficultyToastHoldTimerHandle = nil
  end
  local displayIndex = self._UISystem:GetDifficultyDisplayIndex(maxUnlockedId)
  if not displayIndex then
    _SP.Logger.LogWarn(string.format("%s _CheckNewUnlockToast cannot resolve difficulty display index: level_id=%s", self.LogTag, tostring(maxUnlockedId)))
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local roman = _SP.LocalizeUtil.GetRomaNumberText(displayIndex)
  local difficultyFmt = _SP.MultiLanguageManager:GetLanguageTransData(locIDs.DifficultySelect_DifficultyNameFormat)
  local difficultyText = UE.USPFunctionLibrary.FormatText_CPP(difficultyFmt, roman)
  self:SetWidgetLuaBindingValue("DifficultyLevel_Toast_Text_DifficultyLevel_Text", difficultyText)
  self:SetWidgetLuaBindingLocalizedText("DifficultyLevel_Toast_Text_Unlock_Text", locIDs.Banner_NewDifficultyUnlocked)
  self:SetWidgetLuaBindingValue("DifficultyLevel_Toast_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayUserWidgetAnimation_ReceiveEndByTimer({
    WidgetBP = self.WidgetBP.DifficultyLevel_Toast,
    AnimationName = "Common_In",
    LuaObject = self,
    Callback = self._OnDifficultyLevelToastInEnd,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false
    },
    bForcePlay = true
  })
  for level_id = 1, maxUnlockedId do
    self._UISystem:SetUnlockRead(level_id)
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_OnDifficultyLevelToastInEnd()
  self._DifficultyToastHoldTimerHandle = self.ViewModel:StartTimer_Callback(self.DifficultyToastHoldTime, self, self._PlayDifficultyLevelToastOut, {})
end

function c_UMG_Balatro_DifficultySelect_V2:_PlayDifficultyLevelToastOut()
  self._DifficultyToastHoldTimerHandle = nil
  self:PlayUserWidgetAnimation_ReceiveEndByTimer({
    WidgetBP = self.WidgetBP.DifficultyLevel_Toast,
    AnimationName = "Common_Out",
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false
    },
    bForcePlay = true
  })
end

function c_UMG_Balatro_DifficultySelect_V2:_FindDifficultyTabIndex(levelId)
  if not levelId or levelId <= 0 then
    _SP.Logger.LogVerbose(string.format("%s _FindDifficultyTabIndex invalid level_id=%s", self.LogTag, tostring(levelId)))
    return nil
  end
  for index, item in ipairs(self._DifficultyList or {}) do
    if item.Config and item.Config.ID == levelId then
      return index - 1
    end
  end
  _SP.Logger.LogWarn(string.format("%s _FindDifficultyTabIndex level not found level_id=%s", self.LogTag, tostring(levelId)))
  return nil
end

function c_UMG_Balatro_DifficultySelect_V2:_RefreshTabSelectionVisuals(bForceReconcile)
  if not self.WidgetBP or not self.WidgetBP.UniFallView then
    return
  end
  if bForceReconcile then
    self._SelectedTabWidget = nil
    self._TabWidgetLastSelected = {}
  end
  for i = 1, #self._DifficultyList do
    local widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if widget then
      local data = self._DifficultyList[i]
      local isSelected = data.Config.ID == self._SelectedLevelId
      self:_ApplyTabSelectedVisual(widget, isSelected, bForceReconcile)
    end
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_ApplyTabSelectedVisual(widget, isSelected, bForceReconcile)
  if not widget then
    return
  end
  self._TabWidgetLastSelected = self._TabWidgetLastSelected or {}
  if bForceReconcile then
    self:_ResetTabWidgetToUnselectedVisual(widget)
    self._TabWidgetLastSelected[widget] = false
    if self._SelectedTabWidget == widget then
      self._SelectedTabWidget = nil
    end
    if not isSelected then
      return
    end
  end
  local lastSelected = self._TabWidgetLastSelected[widget]
  if isSelected then
    if true == lastSelected then
      self._SelectedTabWidget = widget
      return
    end
    if self._SelectedTabWidget and self._SelectedTabWidget ~= widget and self._TabWidgetLastSelected[self._SelectedTabWidget] == true then
      self._TabWidgetLastSelected[self._SelectedTabWidget] = false
      self:_PrepareTabAnim(self._SelectedTabWidget, "UnSelect")
      self:PlayUserWidgetAnimation({
        WidgetBP = self._SelectedTabWidget,
        AnimationName = "UnSelect",
        AnimationParams = {
          StartAtTime = 0,
          NumLoopsToPlay = 1,
          PlayMode = 0,
          RestoreState = false
        },
        bForcePlay = true
      })
    end
    self._SelectedTabWidget = widget
    self._TabWidgetLastSelected[widget] = true
    self:_PrepareTabAnim(widget, "Select")
    self:PlayUserWidgetAnimation({
      WidgetBP = widget,
      AnimationName = "Select",
      AnimationParams = {
        StartAtTime = 0,
        NumLoopsToPlay = 1,
        PlayMode = 0,
        RestoreState = false
      },
      bForcePlay = true
    })
  else
    if true ~= lastSelected then
      if nil == lastSelected then
        self:_ResetTabWidgetToUnselectedVisual(widget)
      end
      if self._SelectedTabWidget == widget then
        self._SelectedTabWidget = nil
      end
      self._TabWidgetLastSelected[widget] = false
      return
    end
    self._TabWidgetLastSelected[widget] = false
    if self._SelectedTabWidget == widget then
      self._SelectedTabWidget = nil
    end
    self:_PrepareTabAnim(widget, "UnSelect")
    self:PlayUserWidgetAnimation({
      WidgetBP = widget,
      AnimationName = "UnSelect",
      AnimationParams = {
        StartAtTime = 0,
        NumLoopsToPlay = 1,
        PlayMode = 0,
        RestoreState = false
      },
      bForcePlay = true
    })
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_ClearTabWidgetSelectionTracking(Widget)
  if not Widget then
    return
  end
  if self._TabWidgetLastSelected then
    self._TabWidgetLastSelected[Widget] = nil
  end
  if self._SelectedTabWidget == Widget then
    self._SelectedTabWidget = nil
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_PrepareTabAnim(Widget, AnimationName)
  if not Widget then
    return
  end
  local reverse = "Select" == AnimationName and "UnSelect" or "Select"
  if Widget[reverse] then
    self:StopUserWidgetAnimation(Widget, reverse)
  end
  self:_ForceTabWidgetAnimEndFrame(Widget, reverse)
end

function c_UMG_Balatro_DifficultySelect_V2:_ForceTabWidgetAnimEndFrame(Widget, AnimationName)
  if not Widget then
    return
  end
  local anim = Widget[AnimationName]
  if not anim then
    _SP.Logger.LogVerbose(self.LogTag .. " _ForceTabWidgetAnimEndFrame anim missing: " .. tostring(AnimationName))
    return
  end
  Widget:PlayAnimation(anim, anim:GetEndTime(), 1, 0, 1, false)
end

function c_UMG_Balatro_DifficultySelect_V2:_ResetTabWidgetToUnselectedVisual(Widget)
  self:_ForceTabWidgetAnimEndFrame(Widget, "UnSelect")
end

function c_UMG_Balatro_DifficultySelect_V2:_OnTabEntryInitialized(Index, Widget)
  local data = self._DifficultyList[Index]
  if not data or not Widget then
    return
  end
  if Widget.Text_Tab then
    Widget.Text_Tab:SetText(_SP.MultiLanguageManager:GetLanguageTransData(data.Config.Name or ""))
  end
  if Widget.Locked then
    Widget.Locked:SetVisibility(data.IsUnlocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  end
  local displayIndex = self._UISystem and self._UISystem:GetDifficultyDisplayIndex(data.Config.ID) or nil
  if displayIndex then
    self:_LoadRomanNumberIcon(displayIndex, Widget.Img_Num_Level, data.Config.ID)
  else
    _SP.Logger.LogWarn(string.format("%s _OnTabEntryInitialized cannot resolve display index: level_id=%s", self.LogTag, tostring(data.Config.ID)))
  end
  local State = self:_IsLevelPassed(data.Config.ID)
  Widget.Img_Complete:SetVisibility(State and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Balatro_DifficultySelect_V2:_OnTabEntryBind(Index, Widget)
  if not Widget then
    return
  end
  local data = self._DifficultyList[Index]
  self:_ClearTabWidgetSelectionTracking(Widget)
  self:_ResetTabWidgetToUnselectedVisual(Widget)
  if not data then
    return
  end
  self:_ApplyTabSelectedVisual(Widget, data.Config.ID == self._SelectedLevelId)
end

function c_UMG_Balatro_DifficultySelect_V2:_OnTabListInitFinished()
  self:_RebindAllTabBtns()
  local selectedIndex = self:_FindDifficultyTabIndex(self._SelectedLevelId)
  if nil ~= selectedIndex then
    if nil ~= self.WidgetBP.UniFallView then
      self.WidgetBP.UniFallView:BP_ScrollItemIntoView(selectedIndex)
    end
    self.selectedIndex = selectedIndex
  else
    self.selectedIndex = 0
  end
  if nil ~= self.WidgetBP.UniFallView then
    self.WidgetBP.UniFallView:BP_SetSelectedItem(self.selectedIndex)
  end
  self:_RefreshTabSelectionVisuals(true)
  local hasRun = self._UISystem:HasUnFinishedRun()
  local runInfo = hasRun and self._UISystem:GetUnFinishedRunInfo() or nil
  local isCurrentRunDifficulty = nil ~= runInfo and runInfo.level_id == self._SelectedLevelId
  local isRunEnded = self:_IsRunInEndedState(runInfo)
  if hasRun and isCurrentRunDifficulty and not isRunEnded then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_OnTabFinishedScrolling()
  if not self._bShown then
    return
  end
  if not self.WidgetBP or not self.WidgetBP.UniFallView then
    return
  end
  self:_RebindAllTabBtns()
  self:_RefreshTabSelectionVisuals()
end

function c_UMG_Balatro_DifficultySelect_V2:_RebindAllTabBtns()
  if not self.WidgetBP.UniFallView then
    return
  end
  self:_UnbindAllTabBtns()
  for i = 1, #self._DifficultyList do
    local widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if widget and widget.Btn_Click then
      self._TabBtnHandles[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Click.OnClicked, self, self._OnTabBtnClicked, i)
    end
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_OnTabEntryUnBind(Index, Widget)
  if self._TabBtnHandles[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._TabBtnHandles[Index])
    self._TabBtnHandles[Index] = nil
  end
  if Widget then
    self:_ResetTabWidgetToUnselectedVisual(Widget)
    self:_ClearTabWidgetSelectionTracking(Widget)
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_OnTabBtnClicked(DelegateID, Index)
  local data = self._DifficultyList[Index]
  if not data then
    _SP.Logger.LogWarn(string.format("%s _OnTabBtnClicked data nil Index=%s", self.LogTag, tostring(Index)))
    return
  end
  self:_OnTabClicked(data.Config.ID)
  self.selectedIndex = Index - 1
  self.WidgetBP.UniFallView:BP_SetSelectedItem(self.selectedIndex)
end

function c_UMG_Balatro_DifficultySelect_V2:_OnTabClicked(level_id)
  _SP.Logger.LogFormat("%s _OnTabClicked level_id=%s", self.LogTag, tostring(level_id))
  if not self._UISystem then
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local clickedItem
  for _, item in ipairs(self._DifficultyList) do
    if item.Config.ID == level_id then
      clickedItem = item
      break
    end
  end
  if not clickedItem then
    _SP.Logger.LogWarn(self.LogTag .. " _OnTabClicked unknown level_id=" .. tostring(level_id))
    return false
  end
  if self._UISystem:HasUnFinishedRun() then
    local runInfo = self._UISystem:GetUnFinishedRunInfo()
    if runInfo and runInfo.level_id ~= level_id then
      self:_TryShowToast(locIDs.Toast_HasUnFinishedRun_OnSwitch)
      return false
    end
  end
  if self._SelectedLevelId == level_id then
    return true
  end
  self._SelectedLevelId = level_id
  self:_RefreshDetail()
  self:_RefreshTabSelectionVisuals()
  self:PlayAnimation("Common_Right_In")
  return true
end

function c_UMG_Balatro_DifficultySelect_V2:_UnbindAllTabBtns()
  if not self._TabBtnHandles then
    return
  end
  for index, handle in pairs(self._TabBtnHandles) do
    if handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
    end
    self._TabBtnHandles[index] = nil
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_RefreshRewardList(levelRow)
  self._FirstClearRewards = {}
  if levelRow.Reward then
    for _, str in ipairs(levelRow.Reward) do
      local parsed = self:_ParseItemRewardString(str, nil)
      for _, item in ipairs(parsed) do
        self._FirstClearRewards[#self._FirstClearRewards + 1] = item
      end
    end
  end
  local repeatedStr = self:_GetBalatroConstByKey("RepeatedDropID") or ""
  if type(repeatedStr) == "number" then
    repeatedStr = tostring(repeatedStr)
  end
  self._RepeatRewards = self:_ParseItemRewardString(repeatedStr, "#")
  if self.WidgetBP.Reward_FirstClear and self.WidgetBP.Reward_FirstClear.UniFallView_Reward then
    self.WidgetBP.Reward_FirstClear.UniFallView_Reward:BP_ResetItems(#self._FirstClearRewards)
    self.WidgetBP.Reward_FirstClear.UniFallView_Reward:BP_SetListItems(#self._FirstClearRewards)
  else
    _SP.Logger.LogWarn(self.LogTag .. " _RefreshRewardList Reward_FirstClear or UniFallView_Reward nil")
  end
  if self.WidgetBP.Reward_Repeat and self.WidgetBP.Reward_Repeat.UniFallView_Reward then
    self.WidgetBP.Reward_Repeat.UniFallView_Reward:BP_ResetItems(#self._RepeatRewards)
    self.WidgetBP.Reward_Repeat.UniFallView_Reward:BP_SetListItems(#self._RepeatRewards)
  else
    _SP.Logger.LogWarn(self.LogTag .. " _RefreshRewardList Reward_Repeat or UniFallView_Reward nil")
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_OnFirstClearRewardInitialized(DelegateID, Index, Widget)
  self:_FillRewardWidget(self._FirstClearRewards, Index, Widget)
  local State = self:_IsLevelPassed(self._SelectedLevelId) and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, State)
  self:_BindRewardItemClick(self._FirstClearClickHandles, Widget, Index, self._OnFirstClearItemClicked)
end

function c_UMG_Balatro_DifficultySelect_V2:_OnFirstClearRewardReleased(DelegateID, Index, Widget)
  if Widget and self._FirstClearClickHandles and self._FirstClearClickHandles[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._FirstClearClickHandles[Widget])
    self._FirstClearClickHandles[Widget] = nil
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_OnRepeatRewardInitialized(DelegateID, Index, Widget)
  self:_FillRewardWidget(self._RepeatRewards, Index, Widget)
  self:_BindRewardItemClick(self._RepeatClickHandles, Widget, Index, self._OnRepeatItemClicked)
end

function c_UMG_Balatro_DifficultySelect_V2:_OnRepeatRewardReleased(DelegateID, Index, Widget)
  if Widget and self._RepeatClickHandles and self._RepeatClickHandles[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RepeatClickHandles[Widget])
    self._RepeatClickHandles[Widget] = nil
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_FillRewardWidget(dataList, Index, Widget)
  if not dataList or not Widget then
    return
  end
  local idx = Index + 1
  local info = dataList[idx]
  if not info then
    _SP.Logger.LogWarn(string.format("%s _FillRewardWidget no data Index=%d", self.LogTag, idx))
    return
  end
  local itemID = info.ItemID
  local itemNum = info.ItemNum or 1
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, itemID, itemNum > 1 and tostring(itemNum) or nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
end

function c_UMG_Balatro_DifficultySelect_V2:_BindRewardItemClick(handleTbl, Widget, Index, callback)
  if not (Widget and Widget.Btn_ClickArea) or not Widget.Btn_ClickArea.OnClicked then
    _SP.Logger.LogWarn(self.LogTag .. " _BindRewardItemClick: Widget.Btn_ClickArea.OnClicked nil")
    return
  end
  if handleTbl[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handleTbl[Widget])
  end
  handleTbl[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, callback, Index + 1)
end

function c_UMG_Balatro_DifficultySelect_V2:_OnFirstClearItemClicked(DelegateID, IndexNum)
  self:_ShowItemTipsByList(self._FirstClearRewards, IndexNum)
end

function c_UMG_Balatro_DifficultySelect_V2:_OnRepeatItemClicked(DelegateID, IndexNum)
  self:_ShowItemTipsByList(self._RepeatRewards, IndexNum)
end

function c_UMG_Balatro_DifficultySelect_V2:_ShowItemTipsByList(dataList, IndexNum)
  if not dataList or not self.PopupModule then
    return
  end
  local PopupSystem = self.PopupModule:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn(self.LogTag .. " _ShowItemTipsByList PopupSystem nil")
    return
  end
  local ItemListIds = {}
  for _, v in ipairs(dataList) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
  end
  PopupSystem:OnShowPropsTips({ItemListIds = ItemListIds, CurClickIndex = IndexNum}, "BalatroEntranceUI")
end

function c_UMG_Balatro_DifficultySelect_V2:_UnbindAllRewardClicks()
  if self._FirstClearClickHandles then
    for _, handle in pairs(self._FirstClearClickHandles) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
    end
    self._FirstClearClickHandles = {}
  end
  if self._RepeatClickHandles then
    for _, handle in pairs(self._RepeatClickHandles) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handle)
    end
    self._RepeatClickHandles = {}
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_ParseItemRewardString(str, outerSeparator)
  local result = {}
  if not str or "" == str then
    return result
  end
  local parts
  if outerSeparator then
    parts = {}
    for p in string.gmatch(str, "([^" .. outerSeparator .. "]+)") do
      parts[#parts + 1] = p
    end
  else
    parts = {str}
  end
  for _, part in ipairs(parts) do
    local sep = string.find(part, "=", 1, true)
    if sep then
      local itemID = tonumber(string.sub(part, 1, sep - 1))
      local itemNum = tonumber(string.sub(part, sep + 1))
      if itemID and itemNum then
        result[#result + 1] = {ItemID = itemID, ItemNum = itemNum}
      else
        _SP.Logger.LogWarn(string.format("%s _ParseItemRewardString format invalid part=%s", self.LogTag, part))
      end
    else
      _SP.Logger.LogWarn(string.format("%s _ParseItemRewardString missing '=' in part=%s", self.LogTag, part))
    end
  end
  return result
end

function c_UMG_Balatro_DifficultySelect_V2:_IsRunInEndedState(runInfo)
  if not runInfo then
    return false
  end
  local rs = runInfo.run_status
  return rs == RunStatusMap.BALATRO_RUN_STATUS_WIN or rs == RunStatusMap.BALATRO_RUN_STATUS_LOSE
end

function c_UMG_Balatro_DifficultySelect_V2:_RefreshHBBtn()
  if not self._UISystem then
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local hasRun = self._UISystem:HasUnFinishedRun()
  local runInfo = hasRun and self._UISystem:GetUnFinishedRunInfo() or nil
  local isCurrentRunDifficulty = nil ~= runInfo and runInfo.level_id == self._SelectedLevelId
  local isRunEnded = self:_IsRunInEndedState(runInfo)
  local isUnlocked = false
  local selectedConfig
  for _, item in ipairs(self._DifficultyList) do
    if item.Config.ID == self._SelectedLevelId then
      isUnlocked = item.IsUnlocked
      selectedConfig = item.Config
      break
    end
  end
  local swIndex
  if hasRun and isCurrentRunDifficulty then
    if isRunEnded then
      swIndex = self.SwBtnSettle1
    else
      swIndex = self.SwBtnHB
    end
  elseif not isUnlocked then
    swIndex = self.SwBtnLimited
    local limitedLocID = locIDs.Toast_LockedDifficulty
    local limitedArg
    if selectedConfig then
      local intelLevelRequired = selectedConfig.IntelCenterLevel or 0
      if intelLevelRequired > 0 then
        local intelCenter = self:GetOtherSubModule("IntelCenter")
        if intelCenter and intelLevelRequired > intelCenter:GetIntelLevel() then
          limitedLocID = locIDs.Toast_LockedDifficulty_IntelCenterLevel
          limitedArg = intelLevelRequired
        end
      end
    end
    if limitedArg then
      self:SetWidgetLuaBindingLocalizedText("Btn_LimitedText_Text_Limited_Text", limitedLocID, nil, limitedArg)
    else
      self:SetWidgetLuaBindingLocalizedText("Btn_LimitedText_Text_Limited_Text", limitedLocID)
    end
  else
    swIndex = self.SwBtnStart
  end
  self:SetWidgetLuaBindingValue("SW_Btn_ActiveWidgetIndex", swIndex)
  local btnStartLocID = isCurrentRunDifficulty and locIDs.DifficultySelect_BtnContinueGame or locIDs.DifficultySelect_BtnStartChallenge
  self:SetWidgetLuaBindingLocalizedText("Btn_Start_WBPText", btnStartLocID)
  self:SetWidgetLuaBindingLocalizedText("Btn_Settle_WBPText", locIDs.DifficultySelect_BtnSettlement)
  self:SetWidgetLuaBindingLocalizedText("Btn_Resume_WBPText", locIDs.DifficultySelect_BtnContinueGame)
  self:SetWidgetLuaBindingLocalizedText("Btn_Settle_1_WBPText", locIDs.DifficultySelect_BtnSettlement)
end

function c_UMG_Balatro_DifficultySelect_V2:_UnregisterRefreshDifficulty()
  if self._UISystem and self._RefreshHandle then
    self._UISystem:UnRegistOnRefreshDifficulty(self._RefreshHandle)
    self._RefreshHandle = nil
  end
end

function c_UMG_Balatro_DifficultySelect_V2:BindEvent_Btn_Start_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " BindEvent_Btn_Start")
  if self._SelectedLevelId <= 0 then
    _SP.Logger.LogWarn(self.LogTag .. " Btn_Start invalid _SelectedLevelId")
    return
  end
  if self._UISystem ~= nil then
    self:_UnregisterRefreshDifficulty()
    if self._UISystem:ContinueOrStartRun(self._SelectedLevelId) then
      self:_BlockInput()
    end
  end
end

function c_UMG_Balatro_DifficultySelect_V2:BindEvent_Btn_Settle_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " BindEvent_Btn_Settle \226\134\146 open confirm dialog")
  if not self.PopupModule then
    _SP.Logger.LogWarn(self.LogTag .. " _OnBtnSettleClicked Popup module not found")
    return
  end
  if self.WidgetBinding.SW_Btn_ActiveWidgetIndex == self.SwBtnSettle1 then
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  if not (locIDs.Dialog_SettlementTitle and not (locIDs.Dialog_SettlementTitle <= 0) and locIDs.Dialog_SettlementContent) or locIDs.Dialog_SettlementContent <= 0 then
    _SP.Logger.LogWarn(self.LogTag .. " _OnBtnSettleClicked Dialog_Settlement LocID not configured, skip confirm dialog")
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

function c_UMG_Balatro_DifficultySelect_V2:BindEvent_Btn_Resume_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " BindEvent_Btn_Resume \226\134\146 ContinueOrStartRun")
  if not self._UISystem or self._SelectedLevelId <= 0 then
    _SP.Logger.LogWarn(self.LogTag .. " Btn_Resume invalid _SelectedLevelId")
    return
  end
  self:_UnregisterRefreshDifficulty()
  if self._UISystem:ContinueOrStartRun(self._SelectedLevelId) then
    self:_BlockInput()
  end
end

function c_UMG_Balatro_DifficultySelect_V2:BindEvent_Btn_Settle_1_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " Btn_Settle_1 \226\134\146 RequestStartSettlement (no confirm)")
  if self.WidgetBinding.SW_Btn_ActiveWidgetIndex ~= self.SwBtnSettle1 then
    return
  end
  if not self._UISystem then
    return
  end
  self._UISystem:RequestStartSettlement()
end

function c_UMG_Balatro_DifficultySelect_V2:_GetIntelCenterStaminaItemID()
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

function c_UMG_Balatro_DifficultySelect_V2:_GetCurrencyListWidget()
  if not self.PopupModule then
    return nil
  end
  return self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
end

function c_UMG_Balatro_DifficultySelect_V2:_RefreshIntelCenterStaminaCurrency(CurrencyList)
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

function c_UMG_Balatro_DifficultySelect_V2:_OnIntelCenterStaminaChanged()
  self:_RefreshIntelCenterStaminaCurrency()
end

function c_UMG_Balatro_DifficultySelect_V2:_OnStaminaTimerTick()
  self:_RefreshIntelCenterStaminaCurrency()
end

function c_UMG_Balatro_DifficultySelect_V2:OnCoreTick(DeltaTime)
  if self._StaminaTimer then
    self._StaminaTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_OnClickIntelCenterStamina()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.IntelCenter
  }, "StaminaExchangeUI")
end

function c_UMG_Balatro_DifficultySelect_V2:_ClearCurrencyWidget()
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

function c_UMG_Balatro_DifficultySelect_V2:_BlockInput()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
end

function c_UMG_Balatro_DifficultySelect_V2:RestoreInput()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_PlayAnim(animName, onFinished)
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
  local anim = self.WidgetBP and self.WidgetBP[animName] or nil
  if not anim then
    _SP.Logger.LogVerbose(self.LogTag .. " _PlayAnim animation missing: " .. tostring(animName))
    if onFinished then
      onFinished()
    end
    self:EndTimerAnimationOperation()
    return
  end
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

function c_UMG_Balatro_DifficultySelect_V2:OnEnterFromOutside(onFinished)
end

function c_UMG_Balatro_DifficultySelect_V2:OnSwitchIn()
  self:_BlockInput()
  self:_PlayAnim("SwichAnim_In")
end

function c_UMG_Balatro_DifficultySelect_V2:OnSwitchOut(onFinished)
  self:_BlockInput()
  self:_PlayAnim("SwichAnim_Out", onFinished)
end

function c_UMG_Balatro_DifficultySelect_V2:OnGameStart()
  _SP.Logger.Log(self.LogTag .. " OnGameStart")
  if self.WidgetBP and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.SwichAnim_Out) then
    self:PlayAnimation("SwichAnim_Out")
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_TryShowToast(locID, ...)
  if not (self.PopupModule and locID) or locID <= 0 then
    return
  end
  self.PopupModule:ShowToastWidgetByID(locID, nil, ...)
end

function c_UMG_Balatro_DifficultySelect_V2:_DispatchLockedToast(clickedItem, level_id)
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local config = clickedItem.Config
  if config.UnlockID and config.UnlockID > 0 and not self:_IsLevelPassed(config.UnlockID) then
    self:_TryShowToast(locIDs.Toast_LockedDifficulty)
    return
  end
  if config.IntelCenterLevel and config.IntelCenterLevel > 0 then
    local intelCenter = self:GetOtherSubModule("IntelCenter")
    if intelCenter and intelCenter:GetIntelLevel() < config.IntelCenterLevel then
      self:_TryShowToast(locIDs.Toast_LockedDifficulty_IntelCenterLevel, config.IntelCenterLevel)
      return
    end
  end
  local unlockedCount = self._UISystem and #(self._UISystem:GetUnlockFields() or {}) or -1
  _SP.Logger.LogWarn(string.format("%s _DispatchLockedToast no condition matched level_id=%s UnlockID=%s IntelCenterLevel=%s unlockedCount=%d", self.LogTag, tostring(level_id), tostring(config.UnlockID), tostring(config.IntelCenterLevel), unlockedCount))
  self:_TryShowToast(locIDs.Toast_LockedDifficulty)
end

function c_UMG_Balatro_DifficultySelect_V2:_IsLevelPassed(level_id)
  if not (self._UISystem and level_id) or level_id <= 0 then
    return false
  end
  local passed = self._UISystem:GetPassedLevels()
  if not passed then
    return false
  end
  for _, id in ipairs(passed) do
    if id == level_id then
      return true
    end
  end
  return false
end

function c_UMG_Balatro_DifficultySelect_V2:OnLoadRomanNumberIcon(Texture, ImgWidget)
  if not ImgWidget or not Texture then
    return
  end
  if UE.UKismetSystemLibrary.IsValid(ImgWidget) == false then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Balatro_DifficultySelect_V2:_LoadRomanNumberIcon(displayIndex, ImgWidget, level_id)
  if not self.IconLoader or not ImgWidget then
    return
  end
  if not displayIndex or displayIndex < self.RomanNumberMin or displayIndex > self.RomanNumberMax then
    _SP.Logger.LogWarn(string.format("%s roman number out of range: displayIndex=%s level_id=%s (range %d-%d)", self.LogTag, tostring(displayIndex), tostring(level_id), self.RomanNumberMin, self.RomanNumberMax))
    return
  end
  local iconPath = string.format(self.RomanNumberPathFormat, displayIndex, displayIndex)
  self.IconLoader:LoadIcon(iconPath, self, self.OnLoadRomanNumberIcon, ImgWidget)
end

function c_UMG_Balatro_DifficultySelect_V2:_OnRefreshDifficulty()
  _SP.Logger.Log(self.LogTag .. " _OnRefreshDifficulty")
  self:_BuildDifficultyList()
  local stillValid = false
  for _, item in ipairs(self._DifficultyList) do
    if item.Config.ID == self._SelectedLevelId and item.IsUnlocked then
      stillValid = true
      break
    end
  end
  if not stillValid then
    self:_CalcDefaultSelectedLevelId()
  end
  self:_RefreshDetail()
  self:_RefreshTabSelectionVisuals()
  self:_CheckNewUnlockToast()
end

function c_UMG_Balatro_DifficultySelect_V2:_OnBalatroEnd(result, first_pass_rewards, repeated_rewards)
  _SP.Logger.LogFormat("%s _OnBalatroEnd result=%s", self.LogTag, tostring(result))
end

function c_UMG_Balatro_DifficultySelect_V2:_OnBalatroStartFailed(result)
  self:RestoreInput()
end

function c_UMG_Balatro_DifficultySelect_V2:_OnConfirmSettlement()
  _SP.Logger.Log(self.LogTag .. " _OnConfirmSettlement \226\134\146 RequestStartSettlement")
  if self._UISystem then
    self._UISystem:RequestStartSettlement()
  end
end

function c_UMG_Balatro_DifficultySelect_V2:_OnCancelSettlement()
  _SP.Logger.Log(self.LogTag .. " _OnCancelSettlement")
end

function c_UMG_Balatro_DifficultySelect_V2:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " BindEvent_Top_CloseGroup_Clicked \226\134\146 OpenEntry")
  if self._UISystem then
    self._UISystem:OpenEntry()
  end
end

function c_UMG_Balatro_DifficultySelect_V2:BindEvent_Btn_1_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " BindEvent_Btn_1_Clicked -> open confirm dialog")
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

function c_UMG_Balatro_DifficultySelect_V2:BindEvent_Btn_2_ButtonClickedEvent()
  _SP.Logger.Log(self.LogTag .. " BindEvent_Btn_2_Clicked")
  if not self._UISystem then
    return
  end
  if self._SelectedLevelId <= 0 then
    _SP.Logger.LogWarn(self.LogTag .. " Btn_2 invalid _SelectedLevelId")
    return
  end
  if self._UISystem:ContinueOrStartRun(self._SelectedLevelId) then
    self:_BlockInput()
  end
end

function c_UMG_Balatro_DifficultySelect_V2:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_Balatro_DifficultySelect_V2:BindEvent_Button_Disable_OnClicked()
  self:_TryShowToast(self.ParentSubModule.SubModuleConfig.LocIDs.Toast_HasUnFinishedRun_OnSwitch)
end

function c_UMG_Balatro_DifficultySelect_V2:_GetBalatroConstByKey(key)
  local constTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroConst)
  if not constTable then
    return nil
  end
  for _, row in pairs(constTable) do
    if row.Key == key then
      return row.Value
    end
  end
  return nil
end

function c_UMG_Balatro_DifficultySelect_V2:_GetRepeatedStaminaCost()
  return tonumber(self:_GetBalatroConstByKey("RepeatedStaminaCost")) or 0
end

return c_UMG_Balatro_DifficultySelect_V2
