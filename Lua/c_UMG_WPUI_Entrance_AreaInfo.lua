local c_UMG_WPUI_Entrance_AreaInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_AreaInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RightInformation_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_ExperienceNumbers_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_Bless_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_Bless_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_SizeBox_Bless_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_CustomsTitle_Relic_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_Relic_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_SizeBox_Relic_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_CustomsTitle_First_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_First_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_SizeBox_First_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_CustomsTitle_Optional_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_CustomsTitle_Optional_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_SizeBox_Optional_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_3_Txt_LevelNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_3_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_2_Txt_LevelNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_2_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_1_Txt_LevelNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_1_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NSlot_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Grade_Item_4_Txt_LevelNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Grade_Item_4_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Key_Check_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_TipsNum_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Entrance_TipsNum_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightInformation_Overlay_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightInformation_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self.ParentSubModule.SubSystems.WantedPosterEntranceUISystem
  self.TeamSystem = self.ParentSubModule.SubSystems.WantedPosterEntranceTeamSystem
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RegisterRedPointTable = {}
  self:RegisterListDelegate()
  self.bIsFinish = false
  self.ImgTable = {}
  self.btnLevelBinds = {}
  self.BlessTable = {}
  self.BlessClickBind = {}
  self.RelicTable = {}
  self.RelicClickBind = {}
  self.ChooseRewardClickBind = {}
  self.FirstRewardTable = {}
  self.OptionalRewardTable = {}
  self.RewardClickBind = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_WPUI_Entrance_AreaInfo:RegisterListDelegate()
  self.LevelListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Levels.BP_OnEntryInitialized, self, self.OnLevelListInitialized)
  self.LevelListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Levels.BP_OnEntryReleased, self, self.OnLevelListReleased)
  self.LevelListFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Levels.BP_OnListInitFinished, self, self.OnLevelListFinished)
  self.BlessViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.RightInformation.List_Bless.BP_OnEntryInitialized, self, self.OnBlessInitialized)
  self.BlessReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.RightInformation.List_Bless.BP_OnEntryReleased, self, self.OnBlessReleased)
  self.RelicViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.RightInformation.List_Relic.BP_OnEntryInitialized, self, self.OnRelicInitialized)
  self.RelicReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.RightInformation.List_Relic.BP_OnEntryReleased, self, self.OnRelicReleased)
  self.FirstRewardViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.RightInformation.List_FirstReward.BP_OnEntryInitialized, self, self.OnRewardInitialized, true)
  self.FirstRewardReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.RightInformation.List_FirstReward.BP_OnEntryReleased, self, self.OnRewardReleased, true)
  self.OptionalRewardViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.RightInformation.List_OptionalReward.BP_OnEntryInitialized, self, self.OnChooseRwewardInitialized, false)
  self.OptionalRewardReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.RightInformation.List_OptionalReward.BP_OnEntryReleased, self, self.OnChooseRwewardReleased, false)
  self.OnSnapChangeHandle = self.UISystem.OnSnapShotChanged:Register(self, self.AutoUpdateNavigationContextID)
  self.OnChooseRewardFinishedHandle = self.UISystem.OnChooseRewardFinished:Register(self, self.OnChooseRewardFinished)
  self.CurrentContextID = 0
end

function c_UMG_WPUI_Entrance_AreaInfo:OnUnInitialize()
  for k, v in pairs(self.ImgTable) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self:DeleteAllRedInfo()
  self:UnRegisterAllRedInfo()
  self:UnRegisterListDelegate()
  self:UnRegisterBtnDelegate()
  self.ImgTable = {}
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:DeleteAllRedInfo()
  if not self.LevelInfoList or not self.RedDotUIModule then
    return
  end
  local DynamicId = {}
  for Index, curLevelInfo in pairs(self.LevelInfoList) do
    if curLevelInfo.EntryID then
      DynamicId[#DynamicId + 1] = curLevelInfo.EntryID
    end
  end
  self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_DifficultySelect, DynamicId)
end

function c_UMG_WPUI_Entrance_AreaInfo:UnRegisterListDelegate()
  if self.LevelListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.LevelListHandle)
    self.LevelListHandle = nil
  end
  if self.LevelListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.LevelListReleasedHandle)
    self.LevelListReleasedHandle = nil
  end
  if self.LevelListFinishHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.LevelListFinishHandle)
    self.LevelListFinishHandle = nil
  end
  if self.BlessViewHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BlessViewHandle)
    self.BlessViewHandle = nil
  end
  if self.BlessReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BlessReleasedHandle)
    self.BlessReleasedHandle = nil
  end
  if self.RelicViewHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RelicViewHandle)
    self.RelicViewHandle = nil
  end
  if self.RelicReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RelicReleasedHandle)
    self.RelicReleasedHandle = nil
  end
  if self.FirstRewardViewHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.FirstRewardViewHandle)
    self.FirstRewardViewHandle = nil
  end
  if self.FirstRewardReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.FirstRewardReleasedHandle)
    self.FirstRewardReleasedHandle = nil
  end
  if self.OptionalRewardViewHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OptionalRewardViewHandle)
    self.OptionalRewardViewHandle = nil
  end
  if self.OptionalRewardReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OptionalRewardReleasedHandle)
    self.OptionalRewardReleasedHandle = nil
  end
  if self.OnSnapChangeHandle then
    self.UISystem.OnSnapShotChanged:UnRegister(self.OnSnapChangeHandle)
    self.OnSnapChangeHandle = nil
  end
  if self.OnChooseRewardFinishedHandle then
    self.UISystem.OnSnapShotChanged:UnRegister(self.OnChooseRewardFinishedHandle)
    self.OnChooseRewardFinishedHandle = nil
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:UnRegisterBtnDelegate()
  for k, v in pairs(self.btnLevelBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.btnLevelBinds = {}
  for k, v in pairs(self.BlessClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BlessClickBind = {}
  for k, v in pairs(self.RelicClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RelicClickBind = {}
  for k, v in pairs(self.ChooseRewardClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.ChooseRewardClickBind = {}
  for k, v in pairs(self.RewardClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardClickBind = {}
end

function c_UMG_WPUI_Entrance_AreaInfo:OnShow()
  if not self.RegisterRedPointTable then
    self.RegisterRedPointTable = {}
  end
  self.OnMultiRewardActivityDataUpdatedHandle = self.UISystem.OnMultiRewardActivityDataUpdated:Register(self, self.OnMultiRewardActivityDataUpdate)
  self.SelectLevelChangedHandle = self.TeamSystem.OnSelectLevelChanged:Register(self, self.RefreshChooseRewardList)
  self:InitStaticTrans()
  self:InitLevelList()
  self:CreateCurrencyWidget()
  self:RefreshLevelRightInfo()
  self:CheckNewLevelTips()
  self:InitFreeCount()
  self:OnMultiRewardActivityDataUpdate()
end

function c_UMG_WPUI_Entrance_AreaInfo:InitFreeCount()
  self:SetWidgetLuaBindingValue("Entrance_TipsNum_Visibility", UE.ESlateVisibility.Collapsed)
  if not self.UISystem then
    return
  end
  local FreeCount = self.UISystem:GetFreeStaminaRemaining()
  if not FreeCount or FreeCount <= 0 then
    return
  end
  self:SetWidgetLuaBindingValue("Entrance_TipsNum_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local TipsStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000333) .. ": " .. FreeCount
  self:SetWidgetLuaBindingValue("Entrance_TipsNum_Text_Tips_Text", TipsStr)
end

function c_UMG_WPUI_Entrance_AreaInfo:OnHidden()
  self:ClearCurrencyWidget()
  self:DeleteAllRedInfo()
  self:UnRegisterAllRedInfo()
  if self.OnMultiRewardActivityDataUpdatedHandle then
    self.UISystem.OnMultiRewardActivityDataUpdated:UnRegister(self.OnMultiRewardActivityDataUpdatedHandle)
    self.OnMultiRewardActivityDataUpdatedHandle = nil
  end
  self.TeamSystem.OnSelectLevelChanged:UnRegister(self.SelectLevelChangedHandle)
end

function c_UMG_WPUI_Entrance_AreaInfo:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_WPUI_Entrance_AreaInfo:OnShowCurrencyWidget(widgetName)
  if widgetName ~= self.WidgetName then
    return
  end
  local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Slot_Currency_1, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  UMG_Common_CurrencyList:OnShowRuleBtn("WantedPoster")
  UMG_Common_CurrencyList.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_WPUI_Entrance_AreaInfo:CreateCurrencyWidget()
  if self.PopupModule then
    self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_WPUI_Entrance_AreaInfo:OnShow popup is nil")
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:CheckNewLevelTips()
  if self.UISystem:IsWPHasNewSub() then
    local TipsName = "UMG_WPUI_Entrance_Tips"
    local TipsLuaObject = self.ViewModel:GetWidgetLuaObject(TipsName)
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.NSlot_PC_Tips, self.WidgetBP, self.ControllerID, TipsLuaObject.WidgetBP, TipsLuaObject.ControllerID)
    self:SetWidgetLuaBindingValue("NSlot_Tips_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.ViewModel:OpenWidget(TipsName)
  else
    self:SetWidgetLuaBindingValue("NSlot_Tips_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:InitStaticTrans()
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(1)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title(_SP.MultiLanguageManager:GetLanguageTransData(1910000179 + self.UISystem.WantedMode))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_System(_SP.MultiLanguageManager:GetLanguageTransData(self.UISystem:GetCurAreaName()))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetTitleVisable(true)
  self:SetWidgetLuaBindingLocalizedText("RightInformation_Title_Text", self.UISystem:GetCurAreaName())
  self:SetWidgetLuaBindingLocalizedText("RightInformation_Grade_Item_1_SPTextBlock_Title_Text", 1910000129)
  self:SetWidgetLuaBindingLocalizedText("RightInformation_Grade_Item_2_SPTextBlock_Title_Text", 1910000130)
  local treeItemTrans = _SP.MultiLanguageManager:GetLanguageTransData(self.UISystem:GetCurAreaTreeItemTransID())
  self:SetWidgetLuaBindingLocalizedText("RightInformation_Grade_Item_3_SPTextBlock_Title_Text", 1910000222, nil, treeItemTrans)
  local treeItemTrans = _SP.MultiLanguageManager:GetLanguageTransData(self.UISystem:GetCurAreaWeeklyPointItemTransID())
  self:SetWidgetLuaBindingLocalizedText("RightInformation_Grade_Item_4_SPTextBlock_Title_Text", 1910000222, nil, treeItemTrans)
  self:SetWidgetLuaBindingLocalizedText("RightInformation_CustomsTitle_Bless_Text", 1910000131)
  self:SetWidgetLuaBindingLocalizedText("RightInformation_CustomsTitle_Relic_Text", 1910000132)
  self:SetWidgetLuaBindingLocalizedText("RightInformation_CustomsTitle_First_Text", 1910000134)
  self:SetWidgetLuaBindingLocalizedText("RightInformation_CustomsTitle_Optional_Text", 1910000135)
  self:SetWidgetLuaBindingLocalizedText("RightInformation_Key_Check_Txt_Key_Text", 1000001009)
end

function c_UMG_WPUI_Entrance_AreaInfo:InitLevelList()
  self.LevelInfoList = self.UISystem:GetAreaLevelInfoList()
  self.LevelCount = #self.LevelInfoList
  self.WidgetBP.UniFallView_Levels:BP_SetListItems(self.LevelCount)
end

function c_UMG_WPUI_Entrance_AreaInfo:AutoUpdateNavigationContextID()
  local AimContextID = self.UISystem:GetSnapShot() and 1 or 0
  if self.CurrentContextID ~= AimContextID then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, AimContextID, true)
    self.CurrentContextID = AimContextID
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.NavInputKey and self.UISystem:GetSnapShot() then
    local CurrentSnapShotLevel = self.UISystem.SnapShotLevelIndex
    local e = UE.EUINavigationInputKey
    if UIInputEvent.NavInputKey == e.LThumbstick_Left or UIInputEvent.NavInputKey == e.DPad_Left then
      self.UISystem:HandleSnapShot(CurrentSnapShotLevel - 1)
    elseif UIInputEvent.NavInputKey == e.LThumbstick_Right or UIInputEvent.NavInputKey == e.DPad_Right then
      self.UISystem:HandleSnapShot(CurrentSnapShotLevel + 1)
    end
  end
  return false
end

function c_UMG_WPUI_Entrance_AreaInfo:RefreshLevelRightInfo()
  local CurWorldLevel = _SP.NetWork:GetWorldLevelCur()
  local curLevelInfo = self.LevelInfoList[self.UISystem.SelectedLevelIndex]
  if curLevelInfo then
    self.bIsFinish = curLevelInfo.FinishCount > 0
    local difficultyText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1910000213), self.UISystem:Trans2Roman(curLevelInfo.Difficulty))
    self:SetWidgetLuaBindingValue("RightInformation_ExperienceNumbers_Text", difficultyText)
    self:SetWidgetLuaBindingLocalizedText("RightInformation_Grade_Item_1_Txt_LevelNumber_Text", 1910000151, nil, curLevelInfo.RecommendLevel)
    self:SetWidgetLuaBindingValue("RightInformation_Grade_Item_2_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("RightInformation_Grade_Item_3_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("RightInformation_Grade_Item_4_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("RightInformation_Overlay_Tips_Visibility", UE.ESlateVisibility.Collapsed)
    if CurWorldLevel <= curLevelInfo.MaxWorldLevel then
      if not self.UISystem:CheckBattlePassMax() then
        self:SetWidgetLuaBindingValue("RightInformation_Grade_Item_2_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingLocalizedText("RightInformation_Grade_Item_2_Txt_LevelNumber_Text", 1910000147, nil, curLevelInfo.ExpAwardDisplay)
      end
      if self.UISystem:IsTalentUnlock() and not self.UISystem:CheckTalentMax() then
        self:SetWidgetLuaBindingValue("RightInformation_Grade_Item_3_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingLocalizedText("RightInformation_Grade_Item_3_Txt_LevelNumber_Text", 1910000147, nil, curLevelInfo.TalentPointDisplay)
      end
      if self.UISystem:IsWeeklyPointsUnlock() and not self.UISystem:CheckWeeklyPointsMax() then
        self:SetWidgetLuaBindingValue("RightInformation_Grade_Item_4_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingLocalizedText("RightInformation_Grade_Item_4_Txt_LevelNumber_Text", 1910000147, nil, curLevelInfo.ScoreDisplay)
      end
    else
      self:SetWidgetLuaBindingValue("RightInformation_Overlay_Tips_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText("RightInformation_Text_Tips_Text", 1910000358)
    end
    if curLevelInfo.UnlockBlessDisplay then
      self:SetWidgetLuaBindingValue("RightInformation_CustomsTitle_Bless_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("RightInformation_SizeBox_Bless_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.BlessTable = curLevelInfo.UnlockBlessDisplay
      self.WidgetBP.RightInformation.List_Bless:BP_ResetItems(#self.BlessTable)
    else
      self:SetWidgetLuaBindingValue("RightInformation_CustomsTitle_Bless_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("RightInformation_SizeBox_Bless_Visibility", UE.ESlateVisibility.Collapsed)
    end
    if curLevelInfo.UnlockRelicDisplay then
      self:SetWidgetLuaBindingValue("RightInformation_CustomsTitle_Relic_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("RightInformation_SizeBox_Relic_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.RelicTable = curLevelInfo.UnlockRelicDisplay
      self.WidgetBP.RightInformation.List_Relic:BP_ResetItems(#self.RelicTable)
    else
      self:SetWidgetLuaBindingValue("RightInformation_CustomsTitle_Relic_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("RightInformation_SizeBox_Relic_Visibility", UE.ESlateVisibility.Collapsed)
    end
    if curLevelInfo.FirstAwardDisplay or curLevelInfo.OptionalAwardDisplay then
      self.FirstRewardTable = self.UISystem:AnalysisReward(curLevelInfo.FirstAwardDisplay)
      self.OptionalRewardTable = {}
      self.PassedRewardList = {}
      if self.bIsFinish then
        for k, v in ipairs(self.OptionalRewardTable) do
          self.PassedRewardList[#self.PassedRewardList + 1] = v
        end
        for k, v in ipairs(self.FirstRewardTable) do
          self.PassedRewardList[#self.PassedRewardList + 1] = v
        end
      else
        for k, v in ipairs(self.FirstRewardTable) do
          self.PassedRewardList[#self.PassedRewardList + 1] = v
        end
        for k, v in ipairs(self.OptionalRewardTable) do
          self.PassedRewardList[#self.PassedRewardList + 1] = v
        end
      end
      self.WidgetBP.RightInformation.List_FirstReward:BP_ResetItems(#self.PassedRewardList)
    end
    self:RefreshChooseRewardList()
    local bHasInfo = self.UISystem:HasCurLevelDetailInfo()
    self:SetWidgetLuaBindingValue("RightInformation_Overlay_Check_Visibility", bHasInfo and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self.WidgetBP.RightInformation:PlayAnimation(self.WidgetBP.RightInformation.Switch_In)
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:RefreshChooseRewardList()
  self.NormalRewardList = self.UISystem:GetNormalRewardList()
  self.ChooseRewardList = self.UISystem:GetHasChooseRewardList()
  local TotalRewardSlotCount = #self.NormalRewardList + #self.ChooseRewardList
  if not self.UISystem:GetSnapShot() and self.UISystem:NeedChooseReward() then
    TotalRewardSlotCount = TotalRewardSlotCount + 1
  end
  self.WidgetBP.RightInformation.List_OptionalReward:BP_ResetItems(TotalRewardSlotCount)
  if TotalRewardSlotCount <= 0 then
    self.WidgetBP.RightInformation.CustomsTitle_Optional:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.RightInformation.SizeBox_Optional:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.RightInformation.CustomsTitle_Optional:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.RightInformation.SizeBox_Optional:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:RegisterRedPoint(index, EntryID, widget)
  if not (EntryID and self.RegisterRedPointTable) or not self.RedDotUIModule then
    return
  end
  if self.RegisterRedPointTable[index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RegisterRedPointTable[index])
    self.RegisterRedPointTable[index] = nil
  end
  self.RegisterRedPointTable[index] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_DifficultySelect, widget.UMG_Common_RedDot, EntryID)
end

function c_UMG_WPUI_Entrance_AreaInfo:RefreshRedPointInfo(EntryId)
  if not self.RedDotUIModule or not EntryId then
    return
  end
  local ActiveEntryIdList = self.RedDotUIModule:GetRedDotActiveDynamicIdList(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_DifficultySelect)
  local shouldShow = false
  ActiveEntryIdList = ActiveEntryIdList or {}
  for k, v in pairs(ActiveEntryIdList) do
    if EntryId == v then
      shouldShow = true
      break
    end
  end
  self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_DifficultySelect, EntryId, shouldShow, "WantedPoster_DifficultySelect_" .. EntryId)
end

function c_UMG_WPUI_Entrance_AreaInfo:OnLevelListInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local curLevelInfo = self.LevelInfoList[Index]
    local difficultyText = self.UISystem:Trans2Roman(curLevelInfo.Difficulty)
    Widget.SPTextBlock_Roman:SetText(difficultyText)
    Widget.SPTextBlock_Grade:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1910000213), difficultyText))
    if curLevelInfo.Difficulty > 3 then
      Widget.Image_Special_Low:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Image_Special_High:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Image_Special_Low:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Image_Special_High:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:RegisterRedPoint(Index, curLevelInfo.EntryID, Widget)
    self:RefreshRedPointInfo(curLevelInfo.EntryID)
    if curLevelInfo.bIsUnlock then
      Widget.CanvasPanel_Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget.CanvasPanel_Locked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if Index == self.UISystem.SelectedLevelIndex then
      Widget.CanvasPanel_Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget:PlayAnimation(Widget.Select)
    else
      Widget.CanvasPanel_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.CanvasPanel_Selected:SetRenderOpacity(0)
      Widget.Img_Focus_2:SetRenderOpacity(0)
      Widget.VX_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if curLevelInfo then
      local ImgNumPathTab = {
        "/Game/UI/Common/Atlas/Sprites/Common/Roman_numerals/img_fuben_rukou_tab_shuzi_",
        "",
        "",
        ".img_fuben_rukou_tab_shuzi_",
        "",
        ""
      }
      if Index < 10 then
        ImgNumPathTab[2] = "0"
        ImgNumPathTab[5] = ImgNumPathTab[2]
      end
      ImgNumPathTab[3] = tostring(Index)
      ImgNumPathTab[6] = ImgNumPathTab[3]
    end
    if self.btnLevelBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnLevelBinds[Index])
    end
    self.btnLevelBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnClickedLevelButton, Index)
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:OnLevelListReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnLevelBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnLevelBinds[Index])
    self.btnLevelBinds[Index] = nil
  end
  if self.RedDotUIModule and self.RegisterRedPointTable and self.RegisterRedPointTable[Index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RegisterRedPointTable[Index])
    self.RegisterRedPointTable[Index] = nil
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:UnRegisterAllRedInfo()
  if not self.RegisterRedPointTable or not self.RedDotUIModule then
    return
  end
  for k, v in pairs(self.RegisterRedPointTable) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(v)
  end
  self.RegisterRedPointTable = nil
end

function c_UMG_WPUI_Entrance_AreaInfo:OnLevelListFinished()
  local NowSelectIndex = self.UISystem.SelectedLevelIndex - 1
  self.WidgetBP.UniFallView_Levels:BP_ScrollItemIntoView(NowSelectIndex)
  self.WidgetBP.UniFallView_Levels:BP_SetSelectedItem(NowSelectIndex)
  self:AutoUpdateNavigationContextID()
end

function c_UMG_WPUI_Entrance_AreaInfo:OnClickedLevelButton(DelegateID, Index)
  if self.UISystem.SelectedLevelIndex and self.UISystem.SelectedLevelIndex == Index then
    return
  end
  if self.UISystem:HandleSnapShot(Index) then
    return
  end
  local LastLevelInfo = self.LevelInfoList[self.UISystem.SelectedLevelIndex]
  if self.RedDotUIModule and LastLevelInfo and LastLevelInfo.EntryID then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_DifficultySelect, {
      LastLevelInfo.EntryID
    })
  end
  local curLevelInfo = self.LevelInfoList[Index]
  if self.RedDotUIModule and curLevelInfo and curLevelInfo.EntryID then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedPoster_DifficultySelect, {
      curLevelInfo.EntryID
    })
  end
  local preWidget = self.WidgetBP.UniFallView_Levels:GetEntryWidgetFromItem(self.UISystem.SelectedLevelIndex - 1)
  if preWidget then
    preWidget.CanvasPanel_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
    preWidget:PlayAnimationReverse(preWidget.Select)
  end
  local curWidget = self.WidgetBP.UniFallView_Levels:GetEntryWidgetFromItem(Index - 1)
  if curWidget then
    curWidget.CanvasPanel_Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    curWidget:PlayAnimation(curWidget.Select)
    self.WidgetBP.UniFallView_Levels:BP_ScrollItemIntoView(Index - 1)
    self.UISystem:SetSelectedLevelIndex(Index)
    self:RefreshLevelRightInfo()
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:OnBlessInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local BlessID = self.BlessTable[Index]
    local BlessInfo = self.UISystem:GetBlessInfo(BlessID)
    if BlessInfo and BlessInfo.MainIconPath then
      self.IconLoader:LoadIcon(BlessInfo.MainIconPath, self, self.OnListLoadIcon, self.WidgetBP.RightInformation.List_Bless, Index, "img_icon")
    end
    if BlessInfo and BlessInfo.SubIconPath then
      self.IconLoader:LoadIcon(BlessInfo.SubIconPath, self, self.OnListLoadIcon, self.WidgetBP.RightInformation.List_Bless, Index, "img_Effect")
    end
    if not self.bIsFinish then
      Widget.CanvasPanel_Received:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget.CanvasPanel_Received:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    local Color = self.UISystem:GetQualityColorByRewardName(BlessInfo.BlessType)
    Widget.img_icon_bg_quality:SetColorAndOpacity(Color)
    if self.BlessClickBind[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BlessClickBind[Index])
    end
    self.BlessClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnBlessClick, Index)
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:OnBlessReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BlessClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BlessClickBind[Index])
    self.BlessClickBind[Index] = nil
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:OnBlessClick(DelegateID, TableIndex)
  local BlessingID = self.BlessTable[TableIndex]
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Bless", {BlessingID}, false)
end

function c_UMG_WPUI_Entrance_AreaInfo:OnRelicInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local RelicID = self.RelicTable[Index]
    local RelicInfo = self.UISystem:GetRelicInfo(RelicID)
    if not self.bIsFinish then
      Widget.CanvasPanel_Received:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget.CanvasPanel_Received:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if RelicInfo and RelicInfo.IconPath then
      self.IconLoader:LoadIcon(RelicInfo.IconPath, self, self.OnListLoadIcon, self.WidgetBP.RightInformation.List_Relics, Index, "img_icon")
    end
    local Rare = RelicInfo.Quality
    Widget.img_icon_bg_quality:SetColorAndOpacity(_SP.TypeConversion.toUELinearColor(Widget.Color_Relic[Rare - 1]))
    if self.RelicClickBind[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RelicClickBind[Index])
    end
    self.RelicClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnRelicClick, Index)
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:OnRelicReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.RelicClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RelicClickBind[Index])
    self.RelicClickBind[Index] = nil
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:OnRelicClick(DelegateID, TableIndex)
  local RelicID = self.RelicTable[TableIndex]
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Relic", {RelicID}, false)
end

function c_UMG_WPUI_Entrance_AreaInfo:OnRewardInitialized(DelegateID, Index, Widget, bFirst)
  Index = Index + 1
  local RewardInfo = self.PassedRewardList[Index]
  if not Widget then
    return
  end
  if not RewardInfo then
    return
  end
  local ItemID = tonumber(RewardInfo.ItemID)
  local ItemNum = tonumber(RewardInfo.Num)
  local state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  local TagTable
  if self.bIsFinish then
    if Index > #self.OptionalRewardTable then
      state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
    end
  elseif Index <= #self.FirstRewardTable then
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, 0 ~= ItemNum and ItemNum or nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true, TagTable)
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, state)
  local BindIndex = Index
  if self.RewardClickBind[BindIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardClickBind[BindIndex])
  end
  self.RewardClickBind[BindIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, Index)
end

function c_UMG_WPUI_Entrance_AreaInfo:OnRewardReleased(DelegateID, Index, Widget)
  Index = Index + 1
  local BindIndex = Index
  if self.RewardClickBind[BindIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardClickBind[BindIndex])
    self.RewardClickBind[BindIndex] = nil
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:OnClicked_RewardListChild(delegateID, SelectIndex, IsFirstReward)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local RewardIdIntTab = self.PassedRewardList
  local ItemListIds = {}
  local ItemListNums = {}
  for i, v in ipairs(RewardIdIntTab) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
    ItemListNums[#ItemListNums + 1] = tonumber(v.Num)
  end
  local args = {
    ItemListIds = ItemListIds,
    CurClickIndex = SelectIndex,
    ItemNumList = ItemListNums
  }
  self.PopupSystem:OnShowPropsTips(args, "WantedPosterEnterUI")
end

function c_UMG_WPUI_Entrance_AreaInfo:OnChooseRwewardInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    return
  end
  local RewardInfo
  if Index <= #self.NormalRewardList then
    RewardInfo = self.NormalRewardList[Index]
  elseif not self.UISystem:GetSnapShot() and self.UISystem:NeedChooseReward() then
    RewardInfo = self.ChooseRewardList[Index - #self.NormalRewardList - 1]
  else
    RewardInfo = self.ChooseRewardList[Index - #self.NormalRewardList]
  end
  local bIsReward = true
  if RewardInfo then
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardInfo.ItemID, 0 ~= RewardInfo.ItemCount and RewardInfo.ItemCount or nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
    Widget.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.ItemContent:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Slot_Empty:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.UISystem:IsChooseReward() then
      Widget.Slot_Empty:SetActiveByTag("Refresh")
    else
      Widget.Slot_Empty:SetActiveByTag("Empty")
    end
    bIsReward = false
  end
  if self.ChooseRewardClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ChooseRewardClickBind[Index])
  end
  self.ChooseRewardClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnChooseRewardClicked, Index, bIsReward)
end

function c_UMG_WPUI_Entrance_AreaInfo:OnChooseRwewardReleased(DelegateID, Index)
  Index = Index + 1
  if self.ChooseRewardClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ChooseRewardClickBind[Index])
    self.ChooseRewardClickBind[Index] = nil
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:OnChooseRewardClicked(delegateID, SelectIndex, bIsReward)
  if not bIsReward then
    self.UISystem:OpenChooseRewardFrame()
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {}
  local ItemListNums = {}
  for i, v in ipairs(self.NormalRewardList or {}) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
    ItemListNums[#ItemListNums + 1] = tonumber(v.ItemCount)
  end
  for i, v in ipairs(self.ChooseRewardList or {}) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
    ItemListNums[#ItemListNums + 1] = tonumber(v.ItemCount)
  end
  if SelectIndex > #self.NormalRewardList and not self.UISystem:GetSnapShot() and self.UISystem:NeedChooseReward() then
    SelectIndex = SelectIndex - 1
  end
  local args = {
    ItemListIds = ItemListIds,
    CurClickIndex = SelectIndex,
    ItemNumList = ItemListNums
  }
  self.PopupSystem:OnShowPropsTips(args, "WantedPosterEnterUI")
end

function c_UMG_WPUI_Entrance_AreaInfo:OnChooseRewardFinished()
  self:RefreshChooseRewardList()
  local MutipleTeamLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_Entrance_MultipleTeam")
  if MutipleTeamLuaObject then
    MutipleTeamLuaObject:SetButtonState()
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if 3 == self.UISystem.LogicLayer then
  elseif 2 == self.UISystem.LogicLayer then
    local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_Entrance_Panel")
    if PanelLuaObject then
      PanelLuaObject:HiddenAreaInfoPanel()
    end
  elseif 1 == self.UISystem.LogicLayer then
  end
end

function c_UMG_WPUI_Entrance_AreaInfo:BindEvent_RightInformation_Btn_Check_ButtonClickedEvent()
  local MonsterGroupID = self.UISystem:GetCurSelectLevelInfoMonsterGroup()
  local MonsterInfoCfgList = self.UISystem:GetMonsterInfoCfgListByGroupID(MonsterGroupID)
  local MonsterIDList = {}
  local MonsterLevelList = {}
  local AllMonsterLevel = self.UISystem:GetCurSelectLevelMonsterLevel()
  local InfoID = self.UISystem:GetCurSelectLevelInfoBattleGroup()
  for k, v in ipairs(MonsterInfoCfgList or {}) do
    MonsterIDList[#MonsterIDList + 1] = v.Monster
    MonsterLevelList[#MonsterLevelList + 1] = AllMonsterLevel
  end
  local LevelDetailStrList = {}
  local BattleInfoCfgList = self.UISystem:GetBattleInfoCfgListByGroupID(InfoID)
  for k, v in ipairs(BattleInfoCfgList or {}) do
    local DescStr = self:GetFormattedTransText(v.EffectDesc, v.DescValue)
    LevelDetailStrList[#LevelDetailStrList + 1] = DescStr
  end
  local entryID = 0
  if self.LevelInfoList[self.UISystem.SelectedLevelIndex] ~= nil then
    entryID = self.LevelInfoList[self.UISystem.SelectedLevelIndex].EntryID
  end
  local ActiveParams = {
    LevelDetailTitleTranID = 1910000330,
    LevelDetailDescList = LevelDetailStrList,
    MonsterIDList = MonsterIDList,
    MonsterLevelList = MonsterLevelList,
    WPEntryID = entryID
  }
  _SP.SystemFunctionController:SwitchMutexGroup("LevelDetailInfo", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "LevelDetailInfo", ActiveParams, false)
end

function c_UMG_WPUI_Entrance_AreaInfo:GetFormattedTransText(TransID, Args)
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

function c_UMG_WPUI_Entrance_AreaInfo:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_WPUI_Entrance_AreaInfo:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_WPUI_Entrance_AreaInfo:OnMultiRewardActivityDataUpdate()
  if not self.UISystem then
    return
  end
  self.MultiRewardActivityData = self.UISystem:GetMultiRewardActivityData()
  self:UpdateActivityTips()
end

function c_UMG_WPUI_Entrance_AreaInfo:UpdateActivityTips()
  self.WidgetBP.Overlay_MultipleReward:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not self.MultiRewardActivityData then
    return
  end
  self.WidgetBP.Overlay_MultipleReward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local ShowStr = _SP.FormatMultiRewardActivityTips(self.MultiRewardActivityData.CountType, self.MultiRewardActivityData.RemainCount, self.MultiRewardActivityData.Count)
  self.WidgetBP.Umg_MultipleReward.Text_Limited:SetText(ShowStr)
end

function c_UMG_WPUI_Entrance_AreaInfo:GetNavigationCustomDefaultFocus()
end

return c_UMG_WPUI_Entrance_AreaInfo
