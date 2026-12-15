local c_UMG_IntelligenceCenter_LevelSelect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelligenceCenter_LevelSelect:OnConstruct()
  self.GeneratedVMBindInfo_ReadOnly = {
    BusinessModel_Text_LevelName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_Level_Info_Title_1_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_TargetDesc_1_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_TargetDesc_2_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_TargetDesc_3_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_Level_Info_Title_2_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_Tip_Level_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_Tip_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BusinessModel_Btn_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BusinessModel_Btn_Level_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_Btn_Challenge_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_Level_Info_Title_1_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Model_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BusinessModel_UMG_UnlockProps_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BusinessModel_UMG_UnlockProps_Txt_Unlock_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_Text_LevelName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_Level_Token_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_Txt_Dec_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_UMG_Record_Text_Record_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_UMG_Record_Text_Record_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_UMG_Record_Text_LevelDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_UMG_Record_Text_LevelDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_Tip_Level_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_Btn_Challenge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EndlessMode_Tip_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BusinessModel_TargetDesc_3_StarNode_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BusinessModel_TargetDesc_2_StarNode_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BusinessModel_TargetDesc_1_StarNode_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BusinessModel_Btn_Level_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EndlessMode_Btn_Challenge_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_Level_Token_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessModel_UMG_Record_Img_PT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EndlessMode_UMG_Record_Img_PT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_IntelligenceCenter_LevelSelect:OnInitialize()
  self.StageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CoffeeStage)
  self.CurrentStageIDList = {}
  self.SelectedGroupIndex = 1
  self.SelectedLevelIndex = 0
  self.PrevSelectedLevelIndex = 0
  self.CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  self.CoffeeMakeSystem = nil
  if self.CoffeeMakeModule then
    self.CoffeeMakeSystem = self.CoffeeMakeModule:GetCoffeeMakeSystem()
  end
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  self.GroupClickBinds = {}
  self.LevelClickBinds = {}
  self.RewardClickBinds = {}
  self.MergedRewardItems = {}
  self.EndlessRewardClickBinds = {}
  self.GroupListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_Tab_Switch.List_Tab.BP_OnEntryInitialized, self, self._OnGroupEntryInit)
  self.GroupListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_Tab_Switch.List_Tab.BP_OnEntryReleased, self, self._OnGroupEntryReleased)
  self.LevelListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.BusinessModel.List_Level.BP_OnEntryInitialized, self, self._OnLevelEntryInit)
  self.LevelListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.BusinessModel.List_Level.BP_OnEntryReleased, self, self._OnLevelEntryReleased)
  self.RewardListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.BusinessModel.List_Item.BP_OnEntryInitialized, self, self._OnRewardEntryInit)
  self.RewardListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.BusinessModel.List_Item.BP_OnEntryReleased, self, self._OnRewardEntryReleased)
  self.EndlessRewardListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.EndlessMode.List_Item.BP_OnEntryInitialized, self, self._OnRewardEntryInit)
  self.EndlessRewardListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.EndlessMode.List_Item.BP_OnEntryReleased, self, self._OnRewardEntryReleased)
  self.BtnLevelHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.BusinessModel.Btn_Level.Btn_ClickArea.OnClicked, self, self._OnBtnLevelClicked)
  self.BtnChallengeHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.EndlessMode.Btn_Challenge.Btn_ClickArea.OnClicked, self, self._OnBtnChallengeClicked)
  self.CloseBtnHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup.Btn_ClickArea.OnClicked, self, self._OnCloseClicked)
  self.FeatureInfoName = "CoffeeGame-Mainmenu"
  if self.IntelCenterModule then
    self._IntelCenterStaminaHandle = self.IntelCenterModule:RegisterStaminaChangedDelegate(self, self._RefreshIntelCenterStaminaCurrency)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:OnShow()
  self.SelectedLevelIndex = 0
  self.PrevSelectedLevelIndex = 0
  self:_SetStaticContent()
  self:_RefreshTopInfo()
  self:_RefreshGroupList()
  self:_OnGroupSelected(self.SelectedGroupIndex)
  self:_UpdateGroupListSelection()
  self.SelectedLevelIndex = self:_FindLatestUnlockedLevelIndex()
  self.WidgetBP.BusinessModel.List_Level:BP_SetSelectedItem(self.SelectedLevelIndex - 1)
  self:_UpdateLevelListSelection()
  self:_UpdateLevelDetail()
end

function c_UMG_IntelligenceCenter_LevelSelect:OnHidden()
  self:_ClearGroupListBinds()
  self:_ClearLevelListBinds()
  self:_ClearRewardListBinds()
  self:_ClearEndlessRewardListBinds()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:OnUnInitialize()
  self:_ClearLevelListBinds()
  if self.BtnLevelHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnLevelHandle)
    self.BtnLevelHandle = nil
  end
  if self.BtnChallengeHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnChallengeHandle)
    self.BtnChallengeHandle = nil
  end
  if self.GroupListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GroupListInitHandle)
    self.GroupListInitHandle = nil
  end
  if self.GroupListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GroupListReleasedHandle)
    self.GroupListReleasedHandle = nil
  end
  if self.LevelListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LevelListInitHandle)
    self.LevelListInitHandle = nil
  end
  if self.LevelListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LevelListReleasedHandle)
    self.LevelListReleasedHandle = nil
  end
  self:_ClearRewardListBinds()
  if self.RewardListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListInitHandle)
    self.RewardListInitHandle = nil
  end
  if self.RewardListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListReleasedHandle)
    self.RewardListReleasedHandle = nil
  end
  if self.EndlessRewardListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EndlessRewardListInitHandle)
    self.EndlessRewardListInitHandle = nil
  end
  if self.EndlessRewardListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EndlessRewardListReleasedHandle)
    self.EndlessRewardListReleasedHandle = nil
  end
  if self.CloseBtnHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CloseBtnHandle)
    self.CloseBtnHandle = nil
  end
  self.StageTable = nil
  self.CurrentStageIDList = {}
  self.PrevSelectedLevelIndex = 0
  self.GroupClickBinds = {}
  self.LevelClickBinds = {}
  self.RewardClickBinds = {}
  self.EndlessRewardClickBinds = {}
  self.MergedRewardItems = {}
  if self._IntelCenterStaminaHandle then
    if self.IntelCenterModule then
      self.IntelCenterModule:UnRegisterStaminaChangedDelegate(self._IntelCenterStaminaHandle)
    end
    self._IntelCenterStaminaHandle = nil
  end
  self.CoffeeMakeSystem = nil
  self.IntelCenterModule = nil
end

function c_UMG_IntelligenceCenter_LevelSelect:_RefreshGroupList()
  self.WidgetBP.UMG_Tab_Switch.List_Tab:BP_SetListItems(2)
end

function c_UMG_IntelligenceCenter_LevelSelect:_RefreshLevelList()
  self.WidgetBP.BusinessModel.List_Level:BP_SetListItems(#self.CurrentStageIDList)
end

function c_UMG_IntelligenceCenter_LevelSelect:_RefreshEndlessLevel()
  if 0 == #self.CurrentStageIDList then
    return
  end
  local StageID = self.CurrentStageIDList[1]
  local StageData = self.StageTable and self.StageTable[StageID]
  if not StageData then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("EndlessMode_Text_LevelName_Text", StageData.Name)
  self:SetWidgetLuaBindingLocalizedText("EndlessMode_Txt_Dec_Text", StageData.Desc)
  self:_UpdateEndlessCurrency(StageData)
  self.MergedRewardItems = StageData.ReplayReward
  self:_RefreshEndlessRewardList()
end

function c_UMG_IntelligenceCenter_LevelSelect:_UpdateEndlessCurrency(StageData)
  local CurrentStamina = self.IntelCenterModule and self.IntelCenterModule:GetCurrentStamina() or 0
  local RequiredStamina = StageData and (StageData.ReplayRiskCost or 0) or 0
  local Text = "<img id=\"Icon_Stamina_IntelCenter\"/>" .. tostring(RequiredStamina)
  if RequiredStamina > 0 and CurrentStamina < RequiredStamina then
    Text = "<img id=\"Icon_Stamina_IntelCenter\"/>" .. "<_H_Red36_A>" .. tostring(RequiredStamina) .. "</>"
  end
  self:SetWidgetLuaBindingValue("EndlessMode_Level_Token_Txt_Num_Text", Text)
end

function c_UMG_IntelligenceCenter_LevelSelect:_RefreshEndlessRewardList()
  self:_ClearEndlessRewardListBinds()
  self.WidgetBP.EndlessMode.List_Item:BP_SetListItems(#self.MergedRewardItems)
end

function c_UMG_IntelligenceCenter_LevelSelect:_ClearEndlessRewardListBinds()
  for _, Handle in pairs(self.EndlessRewardClickBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.EndlessRewardClickBinds = {}
end

function c_UMG_IntelligenceCenter_LevelSelect:_ClearGroupListBinds()
  for _, Handle in pairs(self.GroupClickBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.GroupClickBinds = {}
end

function c_UMG_IntelligenceCenter_LevelSelect:_ClearLevelListBinds()
  for ItemIndex in pairs(self.LevelClickBinds or {}) do
    self:_ClearLevelItemBind(ItemIndex)
  end
  self.LevelClickBinds = {}
end

function c_UMG_IntelligenceCenter_LevelSelect:_ClearLevelItemBind(ItemIndex)
  local Binds = self.LevelClickBinds and self.LevelClickBinds[ItemIndex]
  if not Binds then
    return
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Binds.OnClicked)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Binds.OnHovered)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Binds.OnUnhovered)
  self.LevelClickBinds[ItemIndex] = nil
end

function c_UMG_IntelligenceCenter_LevelSelect:_ClearRewardListBinds()
  for _, Handle in pairs(self.RewardClickBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.RewardClickBinds = {}
end

function c_UMG_IntelligenceCenter_LevelSelect:_ParseItemList(rawList)
  local result = {}
  if not rawList then
    return result
  end
  for _, entry in ipairs(rawList) do
    local idStr, countStr = string.match(entry, "^(%d+)=(%d+)$")
    if idStr then
      local id = tonumber(idStr)
      local count = tonumber(countStr)
      if id and count then
        if result[id] then
          result[id].ItemCount = result[id].ItemCount + count
        else
          result[id] = {ItemID = id, ItemCount = count}
        end
      end
    end
  end
  return result
end

function c_UMG_IntelligenceCenter_LevelSelect:_MergeRewardItems(StageData)
  local rankMerged = {}
  for _, field in ipairs({
    "RankRewardS",
    "RankRewardA",
    "RankRewardB"
  }) do
    local part = self:_ParseItemList(StageData[field])
    for id, item in pairs(part) do
      if rankMerged[id] then
        rankMerged[id].ItemCount = rankMerged[id].ItemCount + item.ItemCount
      else
        rankMerged[id] = {
          ItemID = id,
          ItemCount = item.ItemCount,
          IsFirstClear = true
        }
      end
    end
  end
  local replayMerged = self:_ParseItemList(StageData.ReplayReward)
  return {Rank = rankMerged, Replay = replayMerged}
end

function c_UMG_IntelligenceCenter_LevelSelect:_FlattenMergedItems(Merged)
  local Ordered = {}
  for _, item in pairs(Merged.Rank) do
    Ordered[#Ordered + 1] = {
      ItemID = item.ItemID,
      ItemCount = item.ItemCount,
      IsFirstClear = true
    }
  end
  for _, Item in pairs(Merged.Replay) do
    Ordered[#Ordered + 1] = {
      ItemID = Item.ItemID,
      ItemCount = Item.ItemCount,
      IsFirstClear = false
    }
  end
  return Ordered
end

function c_UMG_IntelligenceCenter_LevelSelect:_RefreshRewardList()
  self:_ClearRewardListBinds()
  self.WidgetBP.BusinessModel.List_Item:BP_SetListItems(#self.MergedRewardItems)
end

function c_UMG_IntelligenceCenter_LevelSelect:_SetStaticContent()
  self:SetWidgetLuaBindingLocalizedText("BusinessModel_Tip_Level_Text_Limited_Text", 1890210177)
  self:SetWidgetLuaBindingLocalizedText("EndlessMode_Tip_Level_Text_Limited_Text", 1890210207)
  self:SetWidgetLuaBindingLocalizedText("BusinessModel_Btn_Level_Text_Info_Text", 1890210159)
  self:SetWidgetLuaBindingLocalizedText("BusinessModel_Level_Info_Title_1_Text_Text", 1890210152)
  self:SetWidgetLuaBindingLocalizedText("BusinessModel_Level_Info_Title_2_Text_Text", 1890210153)
  self:SetWidgetLuaBindingLocalizedText("EndlessMode_Level_Info_Title_1_Text_Text", 1890210153)
  self:SetWidgetLuaBindingLocalizedText("BusinessModel_UMG_Record_Text_LevelDesc_Text", 1890210205)
  self:SetWidgetLuaBindingLocalizedText("EndlessMode_UMG_Record_Text_LevelDesc_Text", 1890210205)
  self:SetWidgetLuaBindingLocalizedText("EndlessMode_Btn_Challenge_Text_Info_Text", 1890210159)
  self:SetWidgetLuaBindingValue("BusinessModel_Btn_Level_Key_Console_Txt_Key_Text", "<img id=\"Gamepad_FaceButton_Bottom\"/>")
  self:SetWidgetLuaBindingValue("EndlessMode_Btn_Challenge_Key_Console_Txt_Key_Text", "<img id=\"Gamepad_FaceButton_Bottom\"/>")
  local Top = self.WidgetBP.UMG_Common_Top
  if not Top then
    return
  end
  Top.WBP_Common_Title:WBPSetText_Title(_SP.MultiLanguageManager:GetLanguageTransData(1890210001))
  Top.WBP_Common_Title:WBPSetText_System(_SP.MultiLanguageManager:GetLanguageTransData(1890210001))
  Top.WBP_Common_Title:WBPSetTitleVisable(false)
  Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(2)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.BusinessModel.Btn_Level, 1)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.EndlessMode.Btn_Challenge, 1)
end

function c_UMG_IntelligenceCenter_LevelSelect:_RefreshTopInfo()
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if not CurrencyController then
    return
  end
  CurrencyController:SetFeatureKey(self.FeatureInfoName)
  if self.IntelCenterModule then
    local StaminaItemID = self.IntelCenterModule:GetStaminaRestoreItemID()
    local CurrencyInfoList = {
      {ItemID = StaminaItemID, bShowAddButton = true}
    }
    CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    PopupModule:OnCreateCurrencyWidget(self.WidgetName)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_RefreshIntelCenterStaminaCurrency()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    local List = PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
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
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnCloseClicked()
  _SP.Logger.Log("c_UMG_IntelligenceCenter_LevelSelect:_OnCloseClicked")
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.CoffeeMake then
    local CoffeeMakeHUD = self:GetOtherSubModule("CoffeeMakeHUD")
    local StepUISystem = CoffeeMakeHUD and CoffeeMakeHUD:GetStepSystem()
    if StepUISystem then
      StepUISystem:OpenExitPopup()
    end
  else
    local System = self:GetSubModuleSystem("CoffeeEntranceUI")
    if System then
      System:TryExitSystem()
    end
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnGroupEntryInit(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if self.GroupClickBinds[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GroupClickBinds[ItemIndex])
  end
  self.GroupClickBinds[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self._OnGroupClicked, ItemIndex)
  self:_SetGroupItemData(Widget, ItemIndex)
  self:_SetGroupItemSelected(Widget, ItemIndex == self.SelectedGroupIndex)
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnGroupClicked(DelegateID, ItemIndex)
  _SP.AudioUtil.PlayAudioAt2DSync(14014)
  if self.SelectedGroupIndex == ItemIndex then
    return
  end
  self.SelectedGroupIndex = ItemIndex
  self:_OnGroupSelected(ItemIndex)
  self.SelectedLevelIndex = self:_FindLatestUnlockedLevelIndex()
  self.WidgetBP.BusinessModel.List_Level:BP_SetSelectedItem(self.SelectedLevelIndex - 1)
  self:_UpdateGroupListSelection()
  self:_UpdateLevelListSelection()
  self:_UpdateLevelDetail()
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnGroupSelected(ItemIndex)
  if 1 == ItemIndex then
    local Normal = _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Normal
    self.CurrentStageIDList = {}
    if self.StageTable then
      for StageID, StageData in pairs(self.StageTable) do
        if StageData.CoffeeGameMode == Normal then
          self.CurrentStageIDList[#self.CurrentStageIDList + 1] = StageID
        end
      end
    end
    table.sort(self.CurrentStageIDList)
    self.PrevSelectedLevelIndex = 0
    self.SelectedLevelIndex = #self.CurrentStageIDList > 0 and 1 or 0
    self.WidgetBP.BusinessModel:PlayAnimation(self.WidgetBP.BusinessModel.Common_In)
    self:_RefreshLevelList()
  elseif 2 == ItemIndex then
    local Endless = _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Endless
    self.CurrentStageIDList = {}
    if self.StageTable then
      for StageID, StageData in pairs(self.StageTable) do
        if StageData.CoffeeGameMode == Endless then
          self.CurrentStageIDList[#self.CurrentStageIDList + 1] = StageID
          break
        end
      end
    end
    self.PrevSelectedLevelIndex = 0
    self.SelectedLevelIndex = 1
    self.WidgetBP.EndlessMode:PlayAnimation(self.WidgetBP.EndlessMode.Common_In)
    self:_RefreshEndlessLevel()
  end
  self:SetWidgetLuaBindingValue("Switcher_Model_ActiveWidgetIndex", ItemIndex - 1)
end

function c_UMG_IntelligenceCenter_LevelSelect:_SetGroupItemData(Widget, ItemIndex)
  local GroupTextID = 1890210202
  if 2 == ItemIndex then
    GroupTextID = 1890210203
  end
  Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(GroupTextID))
end

function c_UMG_IntelligenceCenter_LevelSelect:_SetGroupItemSelected(Widget, Selected)
  Widget:WBPSetSelect(Selected)
end

function c_UMG_IntelligenceCenter_LevelSelect:_UpdateGroupListSelection()
  local ListWidget = self.WidgetBP.UMG_Tab_Switch.List_Tab
  local Count = ListWidget:GetListItems()
  for i = 1, Count do
    local Widget = ListWidget:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:_SetGroupItemSelected(Widget, i == self.SelectedGroupIndex)
    end
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnGroupEntryReleased(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if self.GroupClickBinds[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GroupClickBinds[ItemIndex])
    self.GroupClickBinds[ItemIndex] = nil
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnLevelEntryInit(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  self:_ClearLevelItemBind(ItemIndex)
  self.LevelClickBinds[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Tab.OnClicked, self, self._OnLevelClicked, ItemIndex),
    OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Tab.OnHovered, self, self._OnLevelHovered, ItemIndex),
    OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Tab.OnUnhovered, self, self._OnLevelUnHovered, ItemIndex)
  }
  self:_SetLevelItemData(Widget, ItemIndex)
  Widget:PlayAnimation(Widget.Reset)
  if ItemIndex == self.SelectedLevelIndex then
    Widget:PlayAnimation(Widget.Select)
  else
    Widget:PlayAnimationReverse(Widget.Select)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnLevelClicked(DelegateI2, ItemIndex)
  if self.SelectedLevelIndex == ItemIndex then
    return
  end
  self.PrevSelectedLevelIndex = self.SelectedLevelIndex
  self.SelectedLevelIndex = ItemIndex
  self:_UpdateLevelListSelection()
  self:_UpdateLevelDetail()
end

function c_UMG_IntelligenceCenter_LevelSelect:_SetLevelItemData(Widget, ItemIndex)
  local StageID = self.CurrentStageIDList[ItemIndex]
  if not StageID then
    return
  end
  local StageData = self.StageTable and self.StageTable[StageID]
  if not StageData then
    return
  end
  Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(StageData.Name))
  local StageStatus = self:_GetStageStatus(StageID)
  if StageStatus < 1 then
    Widget:WBPSetLock(true)
  else
    Widget:WBPSetLock(false)
  end
  local StarNodeList = {
    Widget.StarNode1,
    Widget.StarNode2,
    Widget.StarNode3
  }
  for i, StarNode in ipairs(StarNodeList) do
    local bCompleted = self:_IsStarIndexCompleted(StageID, i)
    StarNode.Switcher_Collection:SetActiveWidgetIndex(bCompleted and 1 or 0)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_UpdateLevelListSelection()
  local ListWidget = self.WidgetBP.BusinessModel.List_Level
  local Count = ListWidget:GetListItems()
  for i = 1, Count do
    local Widget = ListWidget:GetEntryWidgetFromItem(i - 1)
    if Widget then
      local IsSelected = i == self.SelectedLevelIndex
      local IsPrevSelected = i == self.PrevSelectedLevelIndex
      if IsSelected then
        Widget:PlayAnimation(Widget.Select)
      elseif IsPrevSelected then
        Widget:PlayAnimationReverse(Widget.Select)
      end
    end
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnLevelHovered(DelegateID, ItemIndex)
  if 1 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local Widget = self.WidgetBP.BusinessModel.List_Level:GetEntryWidgetFromItem(ItemIndex - 1)
  if not Widget or not Widget.Hover then
    return
  end
  Widget:PlayAnimation(Widget.Hover)
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnLevelUnHovered(DelegateID, ItemIndex)
  if 1 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local Widget = self.WidgetBP.BusinessModel.List_Level:GetEntryWidgetFromItem(ItemIndex - 1)
  if not Widget or not Widget.Hover then
    return
  end
  Widget:PlayAnimationReverse(Widget.Hover)
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnLevelEntryReleased(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  self:_ClearLevelItemBind(ItemIndex)
  if Widget.Img_Hover then
    Widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnRewardEntryInit(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if self.RewardClickBinds[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBinds[ItemIndex])
  end
  self.RewardClickBinds[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self._OnRewardClicked, ItemIndex)
  local RewardInfo = self.MergedRewardItems[ItemIndex]
  if RewardInfo then
    local TagTable
    if RewardInfo.IsFirstClear then
      TagTable = {corner_tag_index = 1, corner_tag_type = 2}
    end
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardInfo.ItemID, nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true, TagTable)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnRewardClicked(DelegateID, ItemIndex)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_IntelligenceCenter_LevelSelect:_OnRewardClicked Popup is nil")
    return
  end
  local ItemIdIntTab = {}
  for k, v in pairs(self.MergedRewardItems) do
    ItemIdIntTab[k] = v.ItemID
  end
  local Reward = ItemIdIntTab[ItemIndex]
  if Reward then
    local Args = {
      ItemListIds = ItemIdIntTab,
      CurClickIndex = ItemIndex,
      isShowJumpLocked = true
    }
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    if PopupSystem then
      PopupSystem:OnShowPropsTips(Args, "IntelligenceCenter_LevelSelect")
    end
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnRewardEntryReleased(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if self.RewardClickBinds[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBinds[ItemIndex])
    self.RewardClickBinds[ItemIndex] = nil
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_GetStageStatus(StageID)
  if not self.CoffeeMakeSystem then
    return 0
  end
  local StageData = self.CoffeeMakeSystem:GetStageDataByID(StageID)
  if not StageData then
    return 0
  end
  return StageData.Status or 0
end

function c_UMG_IntelligenceCenter_LevelSelect:_IsStarIndexCompleted(StageID, StarIndex)
  if not self.CoffeeMakeSystem then
    return false
  end
  local StageData = self.CoffeeMakeSystem:GetStageDataByID(StageID)
  if not StageData or not StageData.IndexStar then
    return false
  end
  return 1 == StageData.IndexStar[StarIndex]
end

function c_UMG_IntelligenceCenter_LevelSelect:_UpdateLevelDetail()
  if not self.CoffeeMakeSystem then
    return
  end
  if 0 == self.SelectedLevelIndex or 0 == #self.CurrentStageIDList then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("BusinessModel_UMG_Record_Text_Record_Text", 1890210208)
  self:SetWidgetLuaBindingLocalizedText("EndlessMode_UMG_Record_Text_Record_Text", 1890210208)
  local StageID = self.CurrentStageIDList[self.SelectedLevelIndex]
  local StageData = self.StageTable and self.StageTable[StageID]
  if not StageData then
    return
  end
  local StageSystemInfo = self.CoffeeMakeSystem:GetStageDataByID(StageID)
  if StageSystemInfo and StageSystemInfo.BestScore > 0 then
    self:SetWidgetLuaBindingValue("BusinessModel_UMG_Record_Text_Record_Text", tostring(StageSystemInfo.BestScore))
    self:SetWidgetLuaBindingValue("EndlessMode_UMG_Record_Text_Record_Text", tostring(StageSystemInfo.BestScore))
    self:SetWidgetLuaBindingValue("BusinessModel_UMG_Record_Img_PT_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("EndlessMode_UMG_Record_Img_PT_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BusinessModel_UMG_Record_Img_PT_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("EndlessMode_UMG_Record_Img_PT_Visibility", UE.ESlateVisibility.Collapsed)
  end
  local StageStatus = self:_GetStageStatus(StageID)
  self:SetWidgetLuaBindingLocalizedText("BusinessModel_Text_LevelName_Text", StageData.Name)
  self:SetWidgetLuaBindingLocalizedText("BusinessModel_Text_LevelDesc_Text", StageData.Desc)
  if StageData.NewFeatureDesc then
    self:SetWidgetLuaBindingLocalizedText("BusinessModel_UMG_UnlockProps_Txt_Unlock_Text", StageData.NewFeatureDesc)
    self:SetWidgetLuaBindingValue("BusinessModel_UMG_UnlockProps_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BusinessModel_UMG_UnlockProps_Visibility", UE.ESlateVisibility.Hidden)
  end
  self:_UpdateButtonState(StageID, StageStatus)
  self:_UpdateRewardList(StageData)
  local CurrentStamina = self.IntelCenterModule and self.IntelCenterModule:GetCurrentStamina() or 0
  local RequiredStamina = StageData and (StageData.ReplayRiskCost or 0) or 0
  local Text = "<img id=\"Icon_Stamina_IntelCenter\"/>" .. tostring(RequiredStamina)
  if RequiredStamina > 0 and CurrentStamina < RequiredStamina then
    Text = "<img id=\"Icon_Stamina_IntelCenter\"/>" .. "<_H_Red36_A>" .. tostring(RequiredStamina) .. "</>"
  end
  self:SetWidgetLuaBindingValue("BusinessModel_Level_Token_Txt_Num_Text", Text)
  if StageData.Condition1Value then
    self:SetWidgetLuaBindingValue("BusinessModel_TargetDesc_1_Text_Text", _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1890210215), StageData.Condition1Value))
    self:SetWidgetLuaBindingValue("BusinessModel_TargetDesc_1_StarNode_Switcher_Collection_ActiveWidgetIndex", self:_IsStarIndexCompleted(StageID, 1) and 0 or 1)
  end
  if StageData.Condition1Value and StageData.Condition2Value then
    self:SetWidgetLuaBindingValue("BusinessModel_TargetDesc_2_Text_Text", _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1890210216), StageData.Condition2Value / 1000, StageData.Condition1Value))
    self:SetWidgetLuaBindingValue("BusinessModel_TargetDesc_2_StarNode_Switcher_Collection_ActiveWidgetIndex", self:_IsStarIndexCompleted(StageID, 2) and 0 or 1)
  end
  if StageData.Condition3Value then
    self:SetWidgetLuaBindingValue("BusinessModel_TargetDesc_3_Text_Text", _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1890210217), StageData.Condition3Value))
    self:SetWidgetLuaBindingValue("BusinessModel_TargetDesc_3_StarNode_Switcher_Collection_ActiveWidgetIndex", self:_IsStarIndexCompleted(StageID, 3) and 0 or 1)
  end
  self.WidgetBP.BusinessModel:PlayAnimation(self.WidgetBP.BusinessModel.Level_Switch)
end

function c_UMG_IntelligenceCenter_LevelSelect:_UpdateRewardList(StageData)
  local Merged = self:_MergeRewardItems(StageData)
  self.MergedRewardItems = self:_FlattenMergedItems(Merged)
  self:_RefreshRewardList()
end

function c_UMG_IntelligenceCenter_LevelSelect:_UpdateButtonState(StageID, StageStatus)
  local Locked = StageStatus < 1
  if Locked then
    self:SetWidgetLuaBindingValue("BusinessModel_Tip_Level_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("BusinessModel_Btn_Level_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("EndlessMode_Tip_Level_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("EndlessMode_Btn_Challenge_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("BusinessModel_Tip_Level_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("BusinessModel_Btn_Level_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("EndlessMode_Tip_Level_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("EndlessMode_Btn_Challenge_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnBtnLevelClicked()
  if 0 == self.SelectedLevelIndex or 0 == #self.CurrentStageIDList then
    return
  end
  local StageID = self.CurrentStageIDList[self.SelectedLevelIndex]
  if not StageID then
    return
  end
  if self:_GetStageStatus(StageID) < 1 then
    return
  end
  _SP.Logger.LogFormat("c_UMG_IntelligenceCenter_LevelSelect:_OnBtnLevelClicked StageID=%q", StageID)
  if self.CoffeeMakeModule then
    self.CoffeeMakeModule:RequestStartStage(StageID)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:_FindLatestUnlockedLevelIndex()
  for i = #self.CurrentStageIDList, 1, -1 do
    local StageID = self.CurrentStageIDList[i]
    if self:_GetStageStatus(StageID) >= 1 then
      return i
    end
  end
  _SP.Logger.LogWarn("c_UMG_IntelligenceCenter_LevelSelect:_FindLatestUnlockedLevelIndex No unlocked level found")
  return 1
end

function c_UMG_IntelligenceCenter_LevelSelect:_OnBtnChallengeClicked()
  local StageID = self.CurrentStageIDList[1]
  if not StageID then
    return
  end
  _SP.Logger.LogFormat("c_UMG_IntelligenceCenter_LevelSelect:_OnBtnChallengeClicked StageID=%q", StageID)
  if self.CoffeeMakeModule then
    self.CoffeeMakeModule:RequestStartStage(StageID)
  end
end

function c_UMG_IntelligenceCenter_LevelSelect:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if false == IsPressed then
    return false
  end
  local TargetGroupIndex = 1 == self.SelectedGroupIndex and 2 or 1
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
    self:_OnGroupClicked(0, TargetGroupIndex)
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
    self:_OnGroupClicked(0, TargetGroupIndex)
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
    self:_OnRewardClicked(0, 1)
    return true
  end
  return false
end

function c_UMG_IntelligenceCenter_LevelSelect:OnExitKeyExecute()
  self:_OnCloseClicked()
  _SP.AudioUtil.PlayAudioAt2DSync(14012)
end

return c_UMG_IntelligenceCenter_LevelSelect
