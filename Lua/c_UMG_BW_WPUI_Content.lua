local c_UMG_BW_WPUI_Content = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Content:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NeedLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Exp = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Blessing = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Relics = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Reward = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_FirstReward = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RefreshReward = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BtnStart = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BtnFinish = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BtnContinue = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_UnlockTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Difficulty = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_StartBtn = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_ContinueBtn = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_UnlockMsg = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Blessing = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Relics = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Reward = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_FirstReward = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_RefreshReward = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NeedLevelNumber = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ExpNumber = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BT_Level = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BT_CurExp = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BT_MaxExp = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_Grade = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_MaxLevel = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_PassGamepadTip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_CurrentExperience_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WPUISystem = self:GetSubModuleSystem("WantedPosterEnterUI")
  self.CurEntryID = 0
  self.SnapShotID = 0
  self.bSnapShot = false
  self.bIsFinish = false
  self.ImgTable = {}
  self.EntriesBtnClickBind = {}
  self.EntriesBtnHoveredBind = {}
  self.EntriesBtnUnhoveredBind = {}
  self.BlessTable = {}
  self.BlessClickBind = {}
  self.BlessHoveredBind = {}
  self.BlessUnhoveredBind = {}
  self.RelicTable = {}
  self.RelicsClickBind = {}
  self.RelicsHoveredBind = {}
  self.RelicsUnhoveredBind = {}
  self.FirstRewardTable = {}
  self.OptionalRewardTable = {}
  self.RewardClickBind = {}
  self.RewardHoverBind = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.EntriesBtnViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_TabBtn.BP_OnEntryInitialized, self, self.OnEntriesBtnInitialized)
  self.EntriesBtnReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_TabBtn.BP_OnEntryReleased, self, self.OnEntriesBtnReleased)
  self.EntriesBtnViewFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_TabBtn.BP_OnListInitFinished, self, self.OnEntriesBtnInitFinished)
  self.BlessingViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Bless.BP_OnEntryInitialized, self, self.OnBlessingInitialized)
  self.BlessingReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Bless.BP_OnEntryReleased, self, self.OnBlessingReleased)
  self.RelicsViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Relics.BP_OnEntryInitialized, self, self.OnRelicsInitialized)
  self.RelicsReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Relics.BP_OnEntryReleased, self, self.OnRelicsReleased)
  self.FirstRewardViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Award.BP_OnEntryInitialized, self, self.OnRewardInitialized, true)
  self.FirstRewardReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Award.BP_OnEntryReleased, self, self.OnRewardReleased, true)
  self.OptionalRewardViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Award_1.BP_OnEntryInitialized, self, self.OnRewardInitialized, false)
  self.OptionalRewardReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Award_1.BP_OnEntryReleased, self, self.OnRewardReleased, false)
  self.BattlePassBtnHoveredBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_StandingOrder.OnHovered, self, self.OnHovered_BattlePass, true)
  self.BattlePassBtnUnhoveredBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_StandingOrder.OnUnhovered, self, self.OnHovered_BattlePass, false)
  local WantedPosterSettlement = self:GetOtherSubModule("WantedPosterSettlement")
  if WantedPosterSettlement then
    WantedPosterSettlement:RegisterWPSettlementConfirmResult(self, self.OnEndSettlementConfirm)
  end
  local WantedPosterEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  if WantedPosterEnterModule then
    self.SnapShopUpdateHandle = WantedPosterEnterModule:RegisterSnapShotUpdate(self, self.OnSnapShotUpdate)
  end
  local BattlePassModule = self:GetOtherSubModule("BattlePass")
  if BattlePassModule then
    self.BattlePassUpdateHandle = BattlePassModule:RegisterBattlePassDataUpdate(self, self.OnBattlePassUpdate)
  end
end

function c_UMG_BW_WPUI_Content:OnUnInitialize()
  self:ReleaseClickBind()
  for k, v in pairs(self.EntriesBtnClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.EntriesBtnClickBind = {}
  for k, v in pairs(self.EntriesBtnHoveredBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.EntriesBtnHoveredBind = {}
  for k, v in pairs(self.EntriesBtnUnhoveredBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.EntriesBtnUnhoveredBind = {}
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntriesBtnViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntriesBtnReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntriesBtnViewFinishHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BlessingViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BlessingReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RelicsViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RelicsReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FirstRewardViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FirstRewardReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OptionalRewardViewHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OptionalRewardReleasedHandle)
  local WantedPosterSettlement = self:GetOtherSubModule("WantedPosterSettlement")
  if WantedPosterSettlement then
    WantedPosterSettlement:UnregisterWPSettlementConfirmResult()
  end
  local WantedPosterEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  if self.SnapShopUpdateHandle and WantedPosterEnterModule then
    WantedPosterEnterModule:UnregisterSnapShotUpdate(self.SnapShopUpdateHandle)
    self.SnapShopUpdateHandle = nil
  end
  local BattlePassModule = self:GetOtherSubModule("BattlePass")
  if self.BattlePassUpdateHandle and BattlePassModule then
    BattlePassModule:UnregisterBattlePassDataUpdate(self.BattlePassUpdateHandle)
    self.BattlePassUpdateHandle = nil
  end
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BW_WPUI_Content:OnShow()
  self.EntryInfo = self.WPUISystem.WPInfo
  self.WidgetBP.List_TabBtn:BP_SetListItems(#self.EntryInfo)
  self:CheckSnapShot()
  local NewItemIdx = self.bSnapShot and self.SnapShotID or self.WPUISystem:GetHighestLevel()
  self:UpdateEntryInfoByDifficulty(NewItemIdx, false)
  self:SetWidgetLuaBindingLocalizedText("Text_Title", self.WPUISystem:GetEntryName())
  self:SetWidgetLuaBindingLocalizedText("Text_NeedLevel", 1910000129)
  self:SetWidgetLuaBindingLocalizedText("Text_Exp", 1910000130)
  self:SetWidgetLuaBindingLocalizedText("Text_Blessing", 1910000131)
  self:SetWidgetLuaBindingLocalizedText("Text_Relics", 1910000132)
  self:SetWidgetLuaBindingLocalizedText("Text_Reward", 1930200007)
  self:SetWidgetLuaBindingLocalizedText("Text_FirstReward", 1910000134)
  self:SetWidgetLuaBindingLocalizedText("Text_RefreshReward", 1910000135)
  self:SetWidgetLuaBindingLocalizedText("Text_BtnStart", 1910000136)
  self:SetWidgetLuaBindingLocalizedText("Text_BtnFinish", 1910000140)
  self:SetWidgetLuaBindingLocalizedText("Text_BtnContinue", 1910000139)
  self:SetWidgetLuaBindingLocalizedText("Text_UnlockTips", 1910000137)
  self:SetWidgetLuaBindingLocalizedText("Text_PassGamepadTip", 1010400038)
  local DataInfo = self.WPUISystem:GetBattlePassDate()
  self.WidgetBP.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("Text_BT_Level", 1910000149, nil, DataInfo.Level)
  local BattlePassBar = self.WidgetBP.Image_Bar:GetDynamicMaterial()
  BattlePassBar:SetScalarParameterValue("Percent", DataInfo.CurExp / DataInfo.MaxExp)
  self:SetWidgetLuaBindingValue("Txt_CurrentExperience_Visibility", DataInfo.Vis_MaxLevel)
  if DataInfo.MaxLevel == DataInfo.Level then
    self:SetWidgetLuaBindingLocalizedText("Text_BT_MaxExp", 1910000163)
  else
    self:SetWidgetLuaBindingValue("Text_BT_CurExp", DataInfo.CurExp)
    self:SetWidgetLuaBindingValue("Text_BT_MaxExp", "/" .. DataInfo.MaxExp)
  end
  self:SetWidgetLuaBindingValue("Panel_Prompt_Visibility", DataInfo.PromptVis)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_BW_WPUI_Content:OnHidden()
  for k, v in pairs(self.ImgTable) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ImgTable = {}
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  self.InputDeviceChangedHandle = nil
  self.bNavigationToRight = false
  self.HoverItemIndex = nil
end

function c_UMG_BW_WPUI_Content:ReleaseClickBind()
  for k, v in pairs(self.BlessClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BlessClickBind = {}
  for k, v in pairs(self.BlessHoveredBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BlessHoveredBind = {}
  for k, v in pairs(self.BlessUnhoveredBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BlessUnhoveredBind = {}
  for k, v in pairs(self.RelicsClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RelicsClickBind = {}
  for k, v in pairs(self.RelicsHoveredBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RelicsHoveredBind = {}
  for k, v in pairs(self.RelicsUnhoveredBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RelicsUnhoveredBind = {}
  for k, v in pairs(self.RewardClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardClickBind = {}
  for k, v in pairs(self.RewardHoverBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardHoverBind = {}
end

function c_UMG_BW_WPUI_Content:OnSnapShotUpdate()
  self:CheckSnapShot()
  local NewItemIdx = self.bSnapShot and self.SnapShotID or self.WPUISystem.SelectIdx
  self:UpdateEntryInfoByDifficulty(NewItemIdx, false)
end

function c_UMG_BW_WPUI_Content:OnBattlePassUpdate()
  local DataInfo = self.WPUISystem:GetBattlePassDate()
  self.WidgetBP.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("Text_BT_Level", 1910000149, nil, DataInfo.Level)
  local BattlePassBar = self.WidgetBP.Image_Bar:GetDynamicMaterial()
  BattlePassBar:SetScalarParameterValue("Percent", DataInfo.CurExp / DataInfo.MaxExp)
  self:SetWidgetLuaBindingValue("Txt_CurrentExperience_Visibility", DataInfo.Vis_MaxLevel)
  if DataInfo.MaxLevel == DataInfo.Level then
    self:SetWidgetLuaBindingLocalizedText("Text_BT_MaxExp", 1910000163)
  else
    self:SetWidgetLuaBindingValue("Text_BT_CurExp", DataInfo.CurExp)
    self:SetWidgetLuaBindingValue("Text_BT_MaxExp", "/" .. DataInfo.MaxExp)
  end
  self:SetWidgetLuaBindingValue("Panel_Prompt_Visibility", DataInfo.PromptVis)
end

function c_UMG_BW_WPUI_Content:OnLoadIcon(Texture, Index, List, IconName)
  if not Texture then
    return
  end
  local Widget = List:GetEntryWidgetFromItem(Index)
  if not Widget then
    return
  end
  Widget[IconName]:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_Content:OnEntriesBtnInitialized(DelegateID, Index, Widget)
  local IndexNum = Index + 1
  local CurEntryInfo = self.EntryInfo[IndexNum]
  if CurEntryInfo then
    local ImgNumPathTab = {
      "/Game/UI/Common/Atlas/Sprites/Common/Roman_numerals/img_fuben_rukou_tab_shuzi_",
      "",
      "",
      ".img_fuben_rukou_tab_shuzi_",
      "",
      ""
    }
    if IndexNum < 10 then
      ImgNumPathTab[2] = "0"
      ImgNumPathTab[5] = ImgNumPathTab[2]
    end
    ImgNumPathTab[3] = tostring(IndexNum)
    ImgNumPathTab[6] = ImgNumPathTab[3]
    local ImgNumPath = table.concat(ImgNumPathTab)
    local ItemIconPath = ImgNumPath
    if ItemIconPath and "" ~= ItemIconPath then
      self.IconLoader:LoadIcon(ItemIconPath, self, self.OnLoadIcon, Index, self.WidgetBP.List_TabBtn, "ImgNum")
    end
  end
  local EntriesBtnText = _SP.MultiLanguageManager:GetLanguageTransData(1910000128) .. self.WPUISystem:Trans2Roman(CurEntryInfo.Difficulty)
  Widget.Txt_LevelTitle:SetText(EntriesBtnText)
  Widget.Img_New:SetVisibility(UE.ESlateVisibility.Collapsed)
  if CurEntryInfo.bIsUnlock then
    Widget.BoxNormal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.BoxLocked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.ImgLock:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.BoxNormal:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.BoxLocked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.ImgLock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.EntriesBtnClickBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn.OnClicked, self, self.OnClicked_EntriesBtn, IndexNum)
  self.EntriesBtnHoveredBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn.OnHovered, self, self.OnHovered_EntriesBtn, IndexNum, true)
  self.EntriesBtnUnhoveredBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn.OnUnhovered, self, self.OnHovered_EntriesBtn, IndexNum, false)
end

function c_UMG_BW_WPUI_Content:OnEntriesBtnReleased(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  if self.EntriesBtnClickBind[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntriesBtnClickBind[NewIndex])
    self.EntriesBtnClickBind[NewIndex] = nil
  end
  if self.EntriesBtnHoveredBind[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntriesBtnHoveredBind[NewIndex])
    self.EntriesBtnHoveredBind[NewIndex] = nil
  end
  if self.EntriesBtnUnhoveredBind[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntriesBtnUnhoveredBind[NewIndex])
    self.EntriesBtnUnhoveredBind[NewIndex] = nil
  end
end

function c_UMG_BW_WPUI_Content:OnClicked_EntriesBtn(DelegateID, IndexNum)
  self.WPUISystem:OnGuideAction("WantedPosterGuide_Step4")
  if self:HandleSnapShot(IndexNum) then
    return
  end
  local NewItemIdx = IndexNum - 1
  self.WPUISystem:SetSelectIdx(IndexNum)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    local ItemWidget = self.WidgetBP.List_TabBtn:GetEntryWidgetFromItem(NewItemIdx)
    local SelectItemIdx = self.WidgetBP.List_TabBtn:BP_GetSelectedItem()
    if SelectItemIdx == NewItemIdx then
      return
    end
    local SelectItemIdx = self.WidgetBP.List_TabBtn:GetEntryWidgetFromItem(SelectItemIdx)
    if SelectItemIdx then
      SelectItemIdx:PlayAnimationReverse(ItemWidget.Select_In)
    end
    ItemWidget:PlayAnimation(ItemWidget.Select_In)
    self.WidgetBP.List_TabBtn:BP_SetSelectedItem(NewItemIdx)
    self:UpdateEntryInfoByDifficulty(IndexNum, true)
  else
    if self.HoverItemIndex == IndexNum then
      self:NavigationToRightPanel()
      return
    end
    if not self.bNavigationToRight then
      self.WidgetBP.List_TabBtn:BP_SetSelectedItem(NewItemIdx)
      self:UpdateEntryInfoByDifficulty(IndexNum, true)
    end
  end
  self.WidgetBP.List_Award:ScrollToTop()
  self.WidgetBP.List_Award_1:ScrollToTop()
  self.WidgetBP.List_Bless:ScrollToTop()
  self.WidgetBP.List_Relics:ScrollToTop()
end

function c_UMG_BW_WPUI_Content:OnHovered_EntriesBtn(DelegateID, IndexNum, bHovered)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if bHovered then
      if self.HoverItemIndex == IndexNum then
        return
      end
      self:OnClicked_EntriesBtn(nil, IndexNum)
      self.HoverItemIndex = IndexNum
      self.bNavigationToRight = false
    end
    return
  end
  local ItemWidget = self.WidgetBP.List_TabBtn:GetEntryWidgetFromItem(IndexNum - 1)
  if ItemWidget then
    if bHovered then
      ItemWidget:PlayAnimation(ItemWidget.Hover)
    else
      ItemWidget:PlayAnimationReverse(ItemWidget.Hover)
    end
  end
end

function c_UMG_BW_WPUI_Content:OnEntriesBtnInitFinished()
  self:CheckSnapShot()
  local IndexNum = self.bSnapShot and self.SnapShotID or self.WPUISystem:GetHighestLevel()
  local ItemWidget = self.WidgetBP.List_TabBtn:GetEntryWidgetFromItem(IndexNum - 1)
  self.WidgetBP.List_TabBtn:BP_SetSelectedItem(IndexNum - 1)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if self.SnapShotID then
      self.WidgetBP.List_TabBtn:LockListNavigation(self.SnapShotID - 1, self.SnapShotID - 1)
    else
      self.WidgetBP.List_TabBtn:UnlockListNavigation()
    end
    _SP.UIManager:ResetAllNavigation()
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_TabBtn, IndexNum - 1)
  else
    ItemWidget:PlayAnimation(ItemWidget.Select_In)
    self:UpdateEntryInfoByDifficulty(IndexNum, false)
  end
end

function c_UMG_BW_WPUI_Content:UpdateEntryInfoByDifficulty(Difficulty, bPlayAnim)
  self:SetWidgetLuaBindingValue("Vis_ContinueBtn", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Vis_UnlockMsg", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Vis_StartBtn", UE.ESlateVisibility.Collapsed)
  local CurEntryInfo = self.EntryInfo[Difficulty]
  if not CurEntryInfo then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Content:UpdateEntryInfoByDifficulty self.EntryInfo[Difficulty] Difficulty:%q is nil", Difficulty)
    return
  end
  self.bIsFinish = CurEntryInfo.FinishCount > 0
  local EntriesBtnText = _SP.MultiLanguageManager:GetLanguageTransData(1910000128) .. self.WPUISystem:Trans2Roman(CurEntryInfo.Difficulty)
  self:SetWidgetLuaBindingValue("Text_Difficulty", EntriesBtnText)
  self:SetWidgetLuaBindingLocalizedText("Text_NeedLevelNumber", 1910000151, nil, CurEntryInfo.RecommendLevel)
  self:SetWidgetLuaBindingLocalizedText("Text_ExpNumber", 1910000147, nil, CurEntryInfo.ExpAwardDisplay)
  if self.bSnapShot then
    self:SetWidgetLuaBindingValue("Vis_ContinueBtn", UE.ESlateVisibility.SelfHitTestInvisible)
  elseif CurEntryInfo.bIsUnlock then
    self:SetWidgetLuaBindingValue("Vis_StartBtn", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Vis_UnlockMsg", UE.ESlateVisibility.SelfHitTestInvisible)
    if CurEntryInfo.UnlockCondition then
      local global_event_module = self:GetOtherSubModule("GlobalEvent")
      local unlock_desc, unlock_params
      if nil ~= global_event_module then
        unlock_desc, unlock_params = global_event_module:GetUnlockConditionUnFinishDesc(CurEntryInfo.UnlockCondition, true)
      end
      if unlock_desc then
        if type(unlock_params) == "table" and #unlock_params > 0 then
          self:SetWidgetLuaBindingLocalizedText("Text_UnlockTips", unlock_desc, nil, table.unpack(unlock_params))
        else
          self:SetWidgetLuaBindingLocalizedText("Text_UnlockTips", unlock_desc)
        end
      else
        _SP.Logger.LogCfgError("P_UnlockConditionTable", CurEntryInfo.UnlockCondition, "UnFinishDesc", "c_UMG_BW_WPUI_Content:UpdateEntryInfoByDifficulty: Table  P_UnlockConditionTable Get UnFinishDesc is nil EntryID:%d", CurEntryInfo.EntryID)
      end
    end
  end
  self:ReleaseClickBind()
  if CurEntryInfo.UnlockBlessDisplay then
    self:SetWidgetLuaBindingValue("Vis_Blessing", UE.ESlateVisibility.SelfHitTestInvisible)
    self.BlessTable = CurEntryInfo.UnlockBlessDisplay
    self.WidgetBP.List_Bless:BP_ResetItems(#self.BlessTable)
  else
    self:SetWidgetLuaBindingValue("Vis_Blessing", UE.ESlateVisibility.Collapsed)
  end
  if CurEntryInfo.UnlockRelicDisplay then
    self:SetWidgetLuaBindingValue("Vis_Relics", UE.ESlateVisibility.SelfHitTestInvisible)
    self.RelicTable = CurEntryInfo.UnlockRelicDisplay
    self.WidgetBP.List_Relics:BP_ResetItems(#self.RelicTable)
  else
    self:SetWidgetLuaBindingValue("Vis_Relics", UE.ESlateVisibility.Collapsed)
  end
  if not CurEntryInfo.FirstAwardDisplay and not CurEntryInfo.OptionalAwardDisplay then
    self:SetWidgetLuaBindingValue("Vis_FirstReward", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Vis_FirstReward", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if CurEntryInfo.FirstAwardDisplay then
    self:SetWidgetLuaBindingValue("Vis_FirstReward", UE.ESlateVisibility.SelfHitTestInvisible)
    self.FirstRewardTable = self.WPUISystem:AnalysisReward(CurEntryInfo.FirstAwardDisplay)
    self.WidgetBP.List_Award:BP_ResetItems(#self.FirstRewardTable)
  else
    self:SetWidgetLuaBindingValue("Vis_FirstReward", UE.ESlateVisibility.Collapsed)
  end
  if CurEntryInfo.OptionalAwardDisplay then
    self:SetWidgetLuaBindingValue("Vis_RefreshReward", UE.ESlateVisibility.SelfHitTestInvisible)
    self.OptionalRewardTable = self.WPUISystem:AnalysisReward(CurEntryInfo.OptionalAwardDisplay)
    self.WidgetBP.List_Award_1:BP_ResetItems(#self.OptionalRewardTable)
  else
    self:SetWidgetLuaBindingValue("Vis_RefreshReward", UE.ESlateVisibility.Collapsed)
  end
  self.CurEntryID = CurEntryInfo.EntryID
  if bPlayAnim then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Change_In)
  end
  self.WPUISystem:SetSelectIdx(Difficulty)
end

function c_UMG_BW_WPUI_Content:CheckSnapShot()
  local WantedPosterEnter = self:GetOtherSubModule("WantedPosterEnter")
  if WantedPosterEnter then
    local WPSnapShot = WantedPosterEnter:GetSnapShot(101)
    if nil ~= WPSnapShot then
      if 0 ~= WPSnapShot.EntryID then
        for i, v in ipairs(self.EntryInfo) do
          if v.EntryID == WPSnapShot.EntryID then
            self.SnapShotID = v.Difficulty
          end
        end
        self.bSnapShot = true
      else
        self.bSnapShot = false
      end
    else
      self.bSnapShot = false
    end
  end
end

function c_UMG_BW_WPUI_Content:HandleSnapShot(IndexNum)
  if self.bSnapShot and IndexNum ~= self.SnapShotID then
    local EntryName = _SP.MultiLanguageManager:GetLanguageTransData(self.WPUISystem:GetEntryName())
    local RomaLevel = self.WPUISystem:Trans2Roman(self.SnapShotID)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1910000141, nil, EntryName, RomaLevel)
    return true
  end
  return false
end

function c_UMG_BW_WPUI_Content:OnBlessingInitialized(DelegateID, Index, Widget)
  local IndexNum = Index + 1
  local BlessID = self.BlessTable[IndexNum]
  local BlessInfo = self.WPUISystem:GetBlessInfo(BlessID)
  if BlessInfo and BlessInfo.MainIconPath then
    self.IconLoader:LoadIcon(BlessInfo.MainIconPath, self, self.OnLoadIcon, Index, self.WidgetBP.List_Bless, "img_icon")
  end
  if BlessInfo and BlessInfo.SubIconPath then
    self.IconLoader:LoadIcon(BlessInfo.SubIconPath, self, self.OnLoadIcon, Index, self.WidgetBP.List_Bless, "img_Effect")
  end
  if not self.bIsFinish then
    Widget.CanvasPanel_Received:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.CanvasPanel_Received:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local Color = self.WPUISystem:GetQualityColorByRewardName(BlessInfo.BlessType)
  Widget.img_icon_bg_quality:SetColorAndOpacity(Color)
  self.BlessClickBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnBlessClick, IndexNum)
  self.BlessHoveredBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnHovered, self, self.OnBlessHoveredChanged, Index, true)
  self.BlessUnhoveredBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnUnhovered, self, self.OnBlessHoveredChanged, Index, false)
end

function c_UMG_BW_WPUI_Content:OnBlessingReleased(DelegateID, Index, Widget)
  local IndexNum = Index
  if self.BlessClickBind[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BlessClickBind[IndexNum])
    self.BlessClickBind[IndexNum] = nil
  end
  if self.BlessHoveredBind[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BlessHoveredBind[IndexNum])
    self.BlessHoveredBind[IndexNum] = nil
  end
  if self.BlessUnhoveredBind[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BlessUnhoveredBind[IndexNum])
    self.BlessUnhoveredBind[IndexNum] = nil
  end
end

function c_UMG_BW_WPUI_Content:OnBlessClick(DelegateID, TableIndex)
  local BlessingID = self.BlessTable[TableIndex]
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Bless", {BlessingID}, false)
end

function c_UMG_BW_WPUI_Content:OnBlessHoveredChanged(DelegateID, Index, bIsHovered)
  local ItemWidget = self.WidgetBP.List_Bless:GetEntryWidgetFromItem(Index)
  local VisHover = bIsHovered and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  ItemWidget.Img_Hover:SetVisibility(VisHover)
  self.bNavigationToRight = true
end

function c_UMG_BW_WPUI_Content:OnRelicsInitialized(DelegateID, Index, Widget)
  local IndexNum = Index + 1
  local RelicsID = self.RelicTable[IndexNum]
  local RelicsInfo = self.WPUISystem:GetRelicInfo(RelicsID)
  if not self.bIsFinish then
    Widget.CanvasPanel_Received:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.CanvasPanel_Received:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if RelicsInfo and RelicsInfo.IconPath then
    self.IconLoader:LoadIcon(RelicsInfo.IconPath, self, self.OnLoadIcon, Index, self.WidgetBP.List_Relics, "img_icon")
  end
  local Rare = RelicsInfo.Quality
  local TextRareColor = "Color_Relic_" .. tostring(Rare)
  Widget.img_icon_bg_quality:SetColorAndOpacity(_SP.TypeConversion.toUELinearColor(self.ViewModel[TextRareColor]))
  self.RelicsClickBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnRelicClick, IndexNum)
  self.RelicsHoveredBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnHovered, self, self.OnRelicsHoveredChanged, Index, true)
  self.RelicsUnhoveredBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnUnhovered, self, self.OnRelicsHoveredChanged, Index, false)
end

function c_UMG_BW_WPUI_Content:OnRelicsReleased(DelegateID, Index, Widget)
  local IndexNum = Index + 1
  if self.RelicsClickBind[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RelicsClickBind[IndexNum])
  end
  if self.RelicsHoveredBind[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RelicsHoveredBind[IndexNum])
  end
  if self.RelicsUnhoveredBind[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RelicsUnhoveredBind[IndexNum])
  end
end

function c_UMG_BW_WPUI_Content:OnRelicClick(DelegateID, TableIndex)
  local RelicsID = self.RelicTable[TableIndex]
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Relic", {RelicsID}, false)
end

function c_UMG_BW_WPUI_Content:OnRelicsHoveredChanged(DelegateID, Index, bIsHovered)
  local ItemWidget = self.WidgetBP.List_Relics:GetEntryWidgetFromItem(Index)
  local VisHover = bIsHovered and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  ItemWidget.Img_Hover:SetVisibility(VisHover)
  self.bNavigationToRight = true
end

function c_UMG_BW_WPUI_Content:OnRewardInitialized(DelegateID, Index, Widget, bFirst)
  local IndexNum = Index + 1
  local RewardInfo = bFirst and self.FirstRewardTable[IndexNum] or self.OptionalRewardTable[IndexNum]
  local ItemID = tonumber(RewardInfo.ItemID)
  local ItemNum = tonumber(RewardInfo.Num)
  local Args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false
  }
  if not self.bIsFinish or not bFirst then
    Widget.BoxCompleted:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.BoxCompleted:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.ImgTable[#self.ImgTable + 1] = _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget.UMG_Common_Item, ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, Args, true)
  Widget.UMG_Common_Item.TextBlock_ItemNum:SetText(ItemNum)
  local BindIndex = IndexNum
  if bFirst then
    BindIndex = IndexNum + 100
  end
  self.RewardClickBind[BindIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Item.Button_OnSele.OnClicked, self, self.OnClicked_RewardListChild, IndexNum, bFirst)
  self.RewardHoverBind[BindIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Item.Button_OnSele.OnHovered, self, self.OnHovered_RewardListChild, IndexNum)
end

function c_UMG_BW_WPUI_Content:OnRewardReleased(DelegateID, Index, Widget, bFirst)
  local BindIndex = Index + 1
  if bFirst then
    BindIndex = BindIndex + 100
  end
  if self.RewardClickBind[BindIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardClickBind[BindIndex])
    self.RewardClickBind[BindIndex] = nil
  end
  if self.RewardHoverBind[BindIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardHoverBind[BindIndex])
    self.RewardHoverBind[BindIndex] = nil
  end
end

function c_UMG_BW_WPUI_Content:OnClicked_RewardListChild(delegateID, SelectIndex, IsFirstReward)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Content : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local RewardIdIntTab = {}
  RewardIdIntTab = IsFirstReward and self.FirstRewardTable or self.OptionalRewardTable
  local ItemListIds = {}
  for i, v in ipairs(RewardIdIntTab) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = SelectIndex}
  self.PopupSystem:OnShowPropsTips(args, "WantedPosterEnterUI")
end

function c_UMG_BW_WPUI_Content:OnHovered_RewardListChild(delegateID, SelectIndex)
  self.bNavigationToRight = true
end

function c_UMG_BW_WPUI_Content:OnHovered_BattlePass(DelegateID, bHovered)
  if bHovered then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Bar_Hover)
  else
    self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Bar_Hover)
  end
end

function c_UMG_BW_WPUI_Content:Btn_Continue_OnButtonClicked()
  local WantedPosterEnter = self:GetOtherSubModule("WantedPosterEnter")
  if WantedPosterEnter then
    WantedPosterEnter:RequestEnterWP(self.CurEntryID)
  end
end

function c_UMG_BW_WPUI_Content:Btn_Settlement_OnButtonClicked()
  local WantedPosterEnter = self:GetOtherSubModule("WantedPosterEnter")
  if WantedPosterEnter then
    local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.CurEntryID)
    if not EntryData then
      _SP.Logger.LogCfgError("P_WantedPosterEntryTable", self.CurEntryID, nil, "c_UMG_BW_WPUI_Content:Btn_Settlement_OnButtonClicked EntryID:%q not found in P_WantedPosterEntryTable", self.CurEntryID)
      return
    end
    local SnapShot = WantedPosterEnter:GetSnapShot(EntryData.WantedPosterID)
    if not SnapShot then
      _SP.Logger.LogWarn("c_UMG_BW_WPUI_Content:Btn_Settlement_OnButtonClicked no SnapShot, Settlement failed")
      return
    end
    local WantedPosterSettlement = self:GetOtherSubModule("WantedPosterSettlement")
    if WantedPosterSettlement then
      WantedPosterSettlement:OpenWPSettlementConfirmPopup(SnapShot.EntryID, SnapShot.EntryStep)
    end
  end
end

function c_UMG_BW_WPUI_Content:OnEndSettlementConfirm(bConfirmSettlement)
  if true == bConfirmSettlement then
    local WantedPosterSettlement = self:GetOtherSubModule("WantedPosterSettlement")
    if WantedPosterSettlement then
      WantedPosterSettlement:RequestOutsideWPSettlement(self.CurEntryID)
    end
  end
end

function c_UMG_BW_WPUI_Content:Btn_Start_OnButtonClicked()
  local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.CurEntryID)
  local SwitchParamTable = {
    TmpTeamType = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED,
    TmpTeamID = self.CurEntryID,
    TmpTeamData = {
      WantedPosterID = self.CurEntryID,
      RecommendLevel = EntryData and EntryData.RecommendLevel or 1
    }
  }
  _SP.SystemFunctionController:SwitchMutexGroup("MainMenu_TeamShow_WantedPoster", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TmpTeamShow", SwitchParamTable, false)
  self.WPUISystem:OnGuideAction("WantedPosterGuide_Step5")
end

function c_UMG_BW_WPUI_Content:Btn_StandingOrder_OnButtonClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterBattlePassUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "WPEntry", {}, false)
end

function c_UMG_BW_WPUI_Content:OnInputDeviceChanged(deviceType)
  self.bNavigationToRight = false
  local selectItem = self.WidgetBP.List_TabBtn:BP_GetSelectedItem()
  local ItemWidget = self.WidgetBP.List_TabBtn:GetEntryWidgetFromItem(selectItem)
  if not ItemWidget then
    return
  end
  if 2 == deviceType then
    ItemWidget:PlayAnimationReverse(ItemWidget.Select_In)
    _SP.UIManager:ResetAllNavigation()
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_TabBtn, selectItem)
  else
    ItemWidget:PlayAnimation(ItemWidget.Select_In)
  end
end

function c_UMG_BW_WPUI_Content:NavigationToRightPanel()
  self.HoverItemIndex = nil
  if self.bNavigationToRight then
    return false
  end
  local bNavigationToTarget = false
  local curDifficulty = self.WidgetBP.List_TabBtn:BP_GetSelectedItem() + 1
  local curEntryInfo = self.EntryInfo[curDifficulty]
  if not curEntryInfo then
    return false
  end
  if curEntryInfo.UnlockBlessDisplay then
    bNavigationToTarget = _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Bless, 0)
  elseif curEntryInfo.UnlockRelicDisplay then
    bNavigationToTarget = _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Relics, 0)
  elseif curEntryInfo.FirstAwardDisplay then
    bNavigationToTarget = _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Award, 0)
  elseif curEntryInfo.OptionalAwardDisplay then
    bNavigationToTarget = _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Award_1, 0)
  end
  return bNavigationToTarget
end

function c_UMG_BW_WPUI_Content:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  local selectItem = self.WidgetBP.List_TabBtn:BP_GetSelectedItem()
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
    self:Btn_StandingOrder_OnButtonClicked()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
    self:Btn_Start_OnButtonClicked()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
    self:Btn_Settlement_OnButtonClicked()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
    local bIsFirstReward = #self.FirstRewardTable > 0
    self:OnClicked_RewardListChild(-1, 1, bIsFirstReward)
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Right then
    return self:NavigationToRightPanel()
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Left and self.bNavigationToRight then
    return _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_TabBtn, selectItem)
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
    if UIInputEvent.NavInputKey == _SP.UIManager.UIManagerConfig.UINavigationEvent.Right then
      return self:NavigationToRightPanel()
    elseif UIInputEvent.NavInputKey == _SP.UIManager.UIManagerConfig.UINavigationEvent.Left and self.bNavigationToRight then
      return _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_TabBtn, selectItem)
    elseif UIInputEvent.NavInputKey == _SP.UIManager.UIManagerConfig.UINavigationEvent.Up and not self.bNavigationToRight then
      return self:HandleSnapShot(selectItem)
    elseif UIInputEvent.NavInputKey == _SP.UIManager.UIManagerConfig.UINavigationEvent.Down and not self.bNavigationToRight then
      return self:HandleSnapShot(selectItem + 2)
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    if self.bNavigationToRight then
      _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_TabBtn, selectItem)
    else
      local UMG_BW_WPUI_Outsiders_Main = self.ViewModel:GetWidgetLuaObject("UMG_BW_WPUI_Outsiders_Main")
      if UMG_BW_WPUI_Outsiders_Main then
        UMG_BW_WPUI_Outsiders_Main:Close_Btn_OnButtonClicked()
      end
    end
    return true
  end
  return false
end

return c_UMG_BW_WPUI_Content
