local c_UMG_DetectiveGuide_GameStage_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuide_GameStage_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VFX_RingPraticle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VFX_RingPraticle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Button_Page_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Button_Page_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Finish_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_In_Pro_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Finish_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Claimed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Total_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SysGuideGameStage = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideGameStage")
  self.SysDetectiveGuideCommon = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideCommon")
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self.DataModule_Newbie = self:GetOtherSubModule("Newbie")
  if self.DataModule_Newbie then
    self.DataUpdateHandle = self.DataModule_Newbie:RegisterNewbieUpdate(self, self.StageInfoOnChanged)
    self.StageUnlockHandle = self.DataModule_Newbie:RegisterNewbieStageUnlock(self, self.StageUnlockNew)
  else
    _SP.Logger.LogWarn("c_UMG_DetectiveGuide_GameStage_New:OnInitialize DataModule_Newbie not found")
  end
  self.bindId1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.RefreshStageRewards)
  self.bindId1_1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.RefreshStageRewardsReleased)
  self.bindId2 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Task.BP_OnEntryInitialized, self, self.RefreshEventItems)
  self.bindId2_1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Task.BP_OnEntryReleased, self, self.RefreshEventItemsReleased)
  self.bindItem_ProgBtn = {}
  self.bindItem_RewardList = {}
  self.bindItem_RewardList_Release = {}
  self.bindItem_RewardList_Click = {}
  self.bindItem_RewardList_SearchBtn = {}
  self.BarDynMat1 = self.WidgetBP.Img_Pro:GetDynamicMaterial()
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RedDotStageRewardRegisterID = nil
  self.RedDotEventRewardRegisterIDMap = {}
end

function c_UMG_DetectiveGuide_GameStage_New:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId1_1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId2)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId2_1)
  for _, v in pairs(self.bindItem_ProgBtn) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItem_RewardList_SearchBtn) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItem_RewardList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItem_RewardList_Release) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.bindItem_RewardList_Click) do
    for _, vv in pairs(v) do
      _SP.DelegateEntry:UnRegisterCppDelegate(vv)
    end
  end
  if self.DataModule_Newbie then
    if self.DataUpdateHandle then
      self.DataModule_Newbie:UnRegisterNewbieUpdate(self.DataUpdateHandle)
      self.DataUpdateHandle = nil
    end
    if self.StageUnlockHandle then
      self.DataModule_Newbie:UnRegisterNewbieStageUnlock(self.StageUnlockHandle)
      self.StageUnlockHandle = nil
    end
    self.DataModule_Newbie = nil
  end
  self:UnRegisterAllRedDot()
end

function c_UMG_DetectiveGuide_GameStage_New:OnShow()
  self:InitStaticTrans()
  self.SysGuideGameStage:InitStageInfo()
  self:PercentProgressTurnOnShow()
  self:RefreshUI_StageInfo()
  self:RefreshUI_ListInfo()
end

function c_UMG_DetectiveGuide_GameStage_New:OnHidden()
  if self.PercentProgressTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PercentProgressTickHandle)
    self.PercentProgressTickHandle = nil
  end
  self:UnRegisterStageRewardRedDot()
  self:TrackOnStageButtonClick("2", nil, nil)
end

function c_UMG_DetectiveGuide_GameStage_New:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("Txt_Reward_Text", 1011600002)
  self:SetWidgetLuaBindingLocalizedText("Txt_In_Pro_Text", 1011400006)
  self:SetWidgetLuaBindingLocalizedText("Btn_Finish_ButtonText_Text", 1011600004)
  self:SetWidgetLuaBindingLocalizedText("Txt_Claimed_Text", 1030000208)
  self.ItemTrans_Ongoing = _SP.MultiLanguageManager:GetLanguageTransData(1011400006)
  self.ItemTrans_Goto = _SP.MultiLanguageManager:GetLanguageTransData(1880000108)
  self.ItemTrans_Goto = _SP.RichTextUtil.TryRichTextConversation(self.ItemTrans_Goto)
  self.ItemTrans_RewardGet = _SP.MultiLanguageManager:GetLanguageTransData(1980500013)
  self.ItemTrans_RewardGet = _SP.RichTextUtil.TryRichTextConversation(self.ItemTrans_RewardGet)
end

function c_UMG_DetectiveGuide_GameStage_New:StageInfoOnChanged()
  local IsJudgeGoNextStage = self.SysGuideGameStage:UpdateCurStageInfo(true)
  if IsJudgeGoNextStage and self.SysGuideGameStage:ReqShowNextStageInfo() then
    self:OnStageChanged()
    return
  end
  self:PercentProgressTurnOnChangeVal()
  self:RefreshUI_StageInfo()
  local Changed_IndexList, NeedSort = self.SysGuideGameStage:UpdateItemListInfo()
  if NeedSort then
    for _, v in pairs(self.bindItem_ProgBtn) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    for _, v in pairs(self.bindItem_RewardList_SearchBtn) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    for _, v in pairs(self.bindItem_RewardList) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    for _, v in pairs(self.bindItem_RewardList_Release) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    for _, v in pairs(self.bindItem_RewardList_Click) do
      for _, vv in pairs(v) do
        _SP.DelegateEntry:UnRegisterCppDelegate(vv)
      end
    end
    self.bindItem_ProgBtn = {}
    self.bindItem_RewardList_SearchBtn = {}
    self.bindItem_RewardList = {}
    self.bindItem_RewardList_Release = {}
    self.bindItem_RewardList_Click = {}
    self:RefreshUI_ListInfo()
  else
    self:UpdateUI_ListInfo(Changed_IndexList)
    self:RefreshEventRewardRedDotAfterUpdate(Changed_IndexList)
  end
end

function c_UMG_DetectiveGuide_GameStage_New:StageUnlockNew()
  _SP.Logger.Log("c_UMG_DetectiveGuide_GameStage_New:StageUnlockNew")
end

function c_UMG_DetectiveGuide_GameStage_New:RefreshUI_StageInfo()
  local Stage_Max, Stage_Cur, CurEventCount_Sum, CurEventCount_Completed, CurStageRewardState = self.SysGuideGameStage:GetStageInfo()
  local StageNameId = self.SysGuideGameStage:GetStageNameId() or 0
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", StageNameId)
  local NumStr = tostring(CurEventCount_Completed)
  if CurEventCount_Completed < 10 then
    NumStr = "0" .. NumStr
  end
  self:SetWidgetLuaBindingValue("Txt_Num_Text", NumStr)
  local NumStrTab = {
    "/",
    "",
    ""
  }
  if CurEventCount_Sum < 10 then
    NumStrTab[2] = "0"
    NumStrTab[3] = tostring(CurEventCount_Sum)
  end
  NumStr = table.concat(NumStrTab)
  self:SetWidgetLuaBindingValue("Txt_Total_Num_Text", NumStr)
  self:SetWidgetLuaBindingValue("Btn_Left_Button_Page_bIsEnabled", 1 ~= Stage_Cur)
  self:SetWidgetLuaBindingValue("Btn_Right_Button_Page_bIsEnabled", Stage_Cur ~= Stage_Max)
  if 2 == CurStageRewardState then
    self:SetWidgetLuaBindingValue("Switcher_Finish_ActiveWidgetIndex", 2)
  elseif 1 == CurStageRewardState then
    self:SetWidgetLuaBindingValue("Switcher_Finish_ActiveWidgetIndex", 0)
  else
    self:SetWidgetLuaBindingValue("Switcher_Finish_ActiveWidgetIndex", 1)
  end
  self:SetStageRewardRedDotActive(0 == CurStageRewardState)
  local StageRewardCount = self.SysGuideGameStage:GetStageRewardCount()
  self.WidgetBP.List_Reward:BP_SetListItems(StageRewardCount)
end

function c_UMG_DetectiveGuide_GameStage_New:PercentProgressTurnOnShow()
  self:PercentProgressAnimVFX(0.3, 0.9, true)
end

function c_UMG_DetectiveGuide_GameStage_New:PercentProgressTurnOnChangeStage()
  self:PercentProgressAnimVFX(0.2, 0.8, true)
end

function c_UMG_DetectiveGuide_GameStage_New:PercentProgressTurnOnChangeVal()
  local CurStagePercent = self.SysGuideGameStage:GetCurStagePercent()
  if CurStagePercent == self.PercentProgress then
    return
  end
  self:PercentProgressAnimVFX(0, 0.4, false)
end

function c_UMG_DetectiveGuide_GameStage_New:PercentProgressAnimVFX(time_begin, time_end, b_reset_val)
  local CurStagePercent = self.SysGuideGameStage:GetCurStagePercent()
  if b_reset_val then
    self.PercentProgress = 0
    self:SetWidgetLuaBindingValue("VFX_RingPraticle_Visibility", UE.ESlateVisibility.Collapsed)
  elseif self.NextPercentProgress then
    self.PercentProgress = self.NextPercentProgress
  end
  self.NextPercentProgress = CurStagePercent
  if 0 == CurStagePercent then
    self:PercentProgressTurnEndEvent()
    return
  end
  self.PercentProgressTimeBegin = time_begin
  self.PercentProgressTimeEnd = time_end
  self.PercentProgressTimeCur = 0
  self.PercentProgressRate = nil
  self:UpdatePercentProgressVal()
  if not self.PercentProgressTickHandle then
    self.PercentProgressTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.PercentProgressTurnTick)
  end
end

function c_UMG_DetectiveGuide_GameStage_New:PercentProgressTurnTick(DeltaTime)
  self.PercentProgressTimeCur = self.PercentProgressTimeCur + DeltaTime
  if self.PercentProgressTimeCur < self.PercentProgressTimeBegin then
    return
  end
  if not self.PercentProgressRate then
    self.PercentProgressRate = (self.NextPercentProgress - self.PercentProgress) / (self.PercentProgressTimeEnd - self.PercentProgressTimeBegin)
    self:SetWidgetLuaBindingValue("VFX_RingPraticle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.PercentProgress = self.PercentProgress + self.PercentProgressRate * DeltaTime
  if self.PercentProgress >= self.NextPercentProgress then
    self:PercentProgressTurnEndEvent()
    return
  end
  self:UpdatePercentProgressVal()
end

function c_UMG_DetectiveGuide_GameStage_New:PercentProgressTurnEndEvent()
  self.PercentProgress = self.NextPercentProgress
  self.NextPercentProgress = nil
  self:UpdatePercentProgressVal()
  if self.PercentProgressTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PercentProgressTickHandle)
    self.PercentProgressTickHandle = nil
  end
end

function c_UMG_DetectiveGuide_GameStage_New:UpdatePercentProgressVal()
  if not self.BarDynMat1 then
    return
  end
  self.BarDynMat1:SetScalarParameterValue("Percent", self.PercentProgress)
  if self.PercentProgress > 0 then
    local AngleVal = 360 * self.PercentProgress
    self:SetWidgetLuaBindingValue("VFX_RingPraticle_SetRenderTransformAngle", AngleVal)
  end
end

function c_UMG_DetectiveGuide_GameStage_New:RefreshStageRewards(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardId, RewardNumStr = self.SysGuideGameStage:GetStageRewardInfoByListIndex(IndexNum)
  if not RewardId then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuide_GameStage_New:RefreshStageRewards GetStageRewardInfoByListIndex failed, IndexNum:" .. IndexNum)
    return
  end
  local args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false
  }
  _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, itemWidget.UMG_Common_Item, RewardId, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, args)
  itemWidget.UMG_Common_Item.TextBlock_ItemNum:SetText(RewardNumStr)
  local StageRewardState = self.SysGuideGameStage:GetStageRewardState()
  if 2 == StageRewardState then
    itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    itemWidget.BoxCompleted:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if not self.bindItem_RewardList_Click[0] then
    self.bindItem_RewardList_Click[0] = {}
  end
  self.bindItem_RewardList_Click[0][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.UMG_Common_Item.Button_OnSele.OnClicked, self, self.OnClicked_StageRewardItem, itemIndex)
  self:RegisterStageRewardRedDot()
  self:SetStageRewardRedDotActive(0 == StageRewardState)
end

function c_UMG_DetectiveGuide_GameStage_New:RefreshStageRewardsReleased(delegateID, itemIndex, itemWidget)
  self:UnRegisterStageRewardRedDot()
  if self.bindItem_RewardList_Click[0] then
    local bindHandle = self.bindItem_RewardList_Click[0][itemIndex + 1]
    if bindHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(bindHandle)
      self.bindItem_RewardList_Click[0][itemIndex + 1] = nil
    end
  end
end

function c_UMG_DetectiveGuide_GameStage_New:RefreshUI_ListInfo()
  self.SysGuideGameStage:InitItemListInfo()
  local ItemListSortedCount = self.SysGuideGameStage:GetItemListSortedCount()
  self.WidgetBP.List_Task:BP_SetListItems(ItemListSortedCount)
end

function c_UMG_DetectiveGuide_GameStage_New:RefreshEventItems(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local EventItemInfo, NewbieItemInfo = self.SysGuideGameStage:GetEventItemInfoByListIndex(IndexNum)
  if not EventItemInfo or not NewbieItemInfo then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuide_GameStage_New:RefreshEventItems invalid data at index " .. IndexNum)
    return
  end
  itemWidget.Switcher_Pro:SetActiveWidgetIndex(0)
  itemWidget.Img_Finish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  itemWidget.Txt_Title:SetVisibility(UE.ESlateVisibility.Collapsed)
  itemWidget.HandleKey:SetVisibility(UE.ESlateVisibility.Collapsed)
  itemWidget.Panel_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  itemWidget.OpenRewardPopup:SetVisibility(UE.ESlateVisibility.Collapsed)
  itemWidget.Btn_Enter.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  itemWidget.Btn_Finish.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  local TempStr = _SP.MultiLanguageManager:GetLanguageTransData(NewbieItemInfo.Desc)
  if NewbieItemInfo.Args then
    TempStr = _SP.LocalizeUtil.FormatText(TempStr, NewbieItemInfo.NeedCount, table.unpack(NewbieItemInfo.Args))
  else
    TempStr = _SP.LocalizeUtil.FormatText(TempStr, NewbieItemInfo.NeedCount)
  end
  itemWidget.Txt_Desc:SetText(TempStr)
  self.bindItem_RewardList[IndexNum] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(itemWidget.List_Reward.BP_OnEntryInitialized, self, self.RefreshEventItemsRewards, NewbieItemInfo.Reward, IndexNum)
  self.bindItem_RewardList_Release[IndexNum] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(itemWidget.List_Reward.BP_OnEntryReleased, self, self.RefreshEventItemsRewardsReleased, IndexNum)
  self.bindItem_RewardList_Click[IndexNum] = {}
  local RewardCount = NewbieItemInfo.Reward and #NewbieItemInfo.Reward or 0
  itemWidget.List_Reward:BP_SetListItems(RewardCount)
  itemWidget.KeySearchSwitcher:SetVisibility(UE.ESlateVisibility.Collapsed)
  if RewardCount > 0 then
    self.bindItem_RewardList_SearchBtn[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.OpenRewardPopup.OnClicked, self, self.OnClick_ItemRewards, 1, NewbieItemInfo.Reward)
  end
  if 2 == EventItemInfo.RewardState then
    itemWidget.Panel_UnFinish:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Panel_Finish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    itemWidget.Panel_UnFinish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Panel_Finish:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Txt_Pro:SetText(EventItemInfo.ProgressNumStr)
    if 0 == EventItemInfo.RewardState then
      itemWidget.Switcher_Type:SetActiveWidgetIndex(0)
      itemWidget.Btn_Finish.ButtonText:SetText(self.ItemTrans_RewardGet)
      self.bindItem_ProgBtn[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Finish.Button.OnClicked, self, self.OnClick_EventItemExecBtn, IndexNum)
      self:RegisterEventRewardRedDotForWidget(EventItemInfo.ItemId, itemWidget.Btn_Finish)
      self:SetEventRewardRedDotActive(EventItemInfo.ItemId, true)
    elseif NewbieItemInfo.JumpID then
      itemWidget.Switcher_Type:SetActiveWidgetIndex(1)
      itemWidget.Btn_Enter.ButtonText:SetText(self.ItemTrans_Goto)
      self.bindItem_ProgBtn[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Enter.Button.OnClicked, self, self.OnClick_EventItemExecBtn, IndexNum)
    else
      itemWidget.Switcher_Type:SetActiveWidgetIndex(2)
      itemWidget.Txt_InPro:SetText(self.ItemTrans_Ongoing)
    end
  end
  if itemWidget.Btn_Finish and itemWidget.Btn_Enter then
    _SP.UIManager:SetNavigationContextId(itemWidget.Btn_Finish, 1, false)
    _SP.UIManager:SetNavigationContextId(itemWidget.Btn_Enter, 1, false)
    if itemWidget.Btn_Enter.UMG_InputPrompt then
      itemWidget.Btn_Enter.UMG_InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
    end
    if itemWidget.Btn_Finish.UMG_InputPrompt then
      itemWidget.Btn_Finish.UMG_InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
    end
  end
end

function c_UMG_DetectiveGuide_GameStage_New:UpdateUI_ListInfo(Changed_IndexList)
  if 0 == #Changed_IndexList then
    return
  end
  for _, IndexN in pairs(Changed_IndexList) do
    local itemWidget = self.WidgetBP.List_Task:GetEntryWidgetFromItem(IndexN - 1)
    if itemWidget then
      local EventItemInfo, _ = self.SysGuideGameStage:GetEventItemInfoByListIndex(IndexN)
      if not EventItemInfo then
        return
      end
      self:SetEventRewardRedDotActive(EventItemInfo.ItemId, false)
      if 2 == EventItemInfo.RewardState then
        itemWidget.Panel_UnFinish:SetVisibility(UE.ESlateVisibility.Collapsed)
        itemWidget.Panel_Finish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        itemWidget.Panel_UnFinish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        itemWidget.Panel_Finish:SetVisibility(UE.ESlateVisibility.Collapsed)
        itemWidget.Txt_Pro:SetText(EventItemInfo.ProgressNumStr)
        if 0 == EventItemInfo.RewardState then
          itemWidget.Switcher_Type:SetActiveWidgetIndex(0)
          itemWidget.Btn_Finish.ButtonText:SetText(self.ItemTrans_RewardGet)
          if self.bindItem_ProgBtn[IndexN] then
            _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItem_ProgBtn[IndexN])
          end
          self.bindItem_ProgBtn[IndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Finish.Button.OnClicked, self, self.OnClick_EventItemExecBtn, IndexN)
          self:RegisterEventRewardRedDotForWidget(EventItemInfo.ItemId, itemWidget.Btn_Finish)
          self:SetEventRewardRedDotActive(EventItemInfo.ItemId, true)
        end
      end
    end
  end
end

function c_UMG_DetectiveGuide_GameStage_New:RefreshEventItemsReleased(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local EventItemInfo, NewbieItemInfo = self.SysGuideGameStage:GetEventItemInfoByListIndex(IndexNum)
  if EventItemInfo then
    self:UnRegisterEventRewardRedDot(EventItemInfo.ItemId)
  end
  local bindHandle = self.bindItem_ProgBtn[IndexNum]
  if bindHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(bindHandle)
    self.bindItem_ProgBtn[IndexNum] = nil
  end
  local bindHandle = self.bindItem_RewardList_SearchBtn[IndexNum]
  if bindHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(bindHandle)
    self.bindItem_RewardList_SearchBtn[IndexNum] = nil
  end
  bindHandle = self.bindItem_RewardList[IndexNum]
  if bindHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(bindHandle)
    self.bindItem_RewardList[IndexNum] = nil
  end
  bindHandle = self.bindItem_RewardList_Release[IndexNum]
  if bindHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(bindHandle)
    self.bindItem_RewardList_Release[IndexNum] = nil
  end
  local bindHandleTab = self.bindItem_RewardList_Click[IndexNum]
  if bindHandleTab then
    for _, v in pairs(bindHandleTab) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.bindItem_RewardList_Click[IndexNum] = nil
  end
end

function c_UMG_DetectiveGuide_GameStage_New:RefreshEventItemsRewards(delegateID, rewardItemIndex, rewardItemWidget, RewardStrTab, ListIndexNum)
  local IndexNum = rewardItemIndex + 1
  local RewardSoloStr = RewardStrTab[IndexNum]
  local RewardIdStr, RewardNumStr = self.SysGuideGameStage:SplitRewardStrKeyValue(RewardSoloStr)
  local RewardId = tonumber(RewardIdStr)
  local args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false
  }
  _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, rewardItemWidget, RewardId, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, args)
  rewardItemWidget.TextBlock_ItemNum:SetText(RewardNumStr)
  self.bindItem_RewardList_Click[ListIndexNum][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(rewardItemWidget.Button_OnSele.OnClicked, self, self.OnClick_ItemRewards, IndexNum, RewardStrTab)
  _SP.UIManager:SetNavigationContextId(rewardItemWidget, 2)
end

function c_UMG_DetectiveGuide_GameStage_New:RefreshEventItemsRewardsReleased(delegateID, rewardItemIndex, rewardItemWidget, ListIndexNum)
  if self.bindItem_RewardList_Click[ListIndexNum] then
    local Handle = self.bindItem_RewardList_Click[ListIndexNum][rewardItemIndex + 1]
    if Handle then
      _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
      self.bindItem_RewardList_Click[ListIndexNum][rewardItemIndex + 1] = nil
    end
  end
end

function c_UMG_DetectiveGuide_GameStage_New:BindEvent_Btn_Left_Button_Page_OnClicked()
  self:OnClick_StagePrevious()
end

function c_UMG_DetectiveGuide_GameStage_New:OnClick_StagePrevious()
  local Re = self.SysGuideGameStage:ReqShowPreviousStageInfo()
  if Re then
    self:OnStageChanged()
  end
end

function c_UMG_DetectiveGuide_GameStage_New:BindEvent_Btn_Right_Button_Page_OnClicked()
  self:OnClick_StageNext()
end

function c_UMG_DetectiveGuide_GameStage_New:OnClick_StageNext()
  local Re = self.SysGuideGameStage:ReqShowNextStageInfo()
  if Re then
    self:OnStageChanged()
  end
end

function c_UMG_DetectiveGuide_GameStage_New:OnStageChanged()
  self:PlayAnimation("Switch")
  self:PercentProgressTurnOnChangeStage()
  self:RefreshUI_StageInfo()
  self:RefreshUI_ListInfo()
end

function c_UMG_DetectiveGuide_GameStage_New:BindEvent_Btn_Finish_Button_OnClicked()
  self:OnClick_StageReceive()
end

function c_UMG_DetectiveGuide_GameStage_New:OnClick_StageReceive()
  self.SysGuideGameStage:ReqReceiveStageRewards()
  self:MarkStageRewardRedDotRead()
end

function c_UMG_DetectiveGuide_GameStage_New:BindEvent_OpenRewardPopup_OnClicked()
  local RewardLen = self.SysGuideGameStage:GetStageRewardCount()
  if RewardLen > 0 then
    self:OnClicked_StageRewardItem(nil, 0)
  end
end

function c_UMG_DetectiveGuide_GameStage_New:OnClicked_StageRewardItem(delegateID, itemIndex)
  if not self.PopupSystem then
    return
  end
  local RewardIndexN = itemIndex + 1
  local ItemIdIntTab = {}
  local RewardLen = self.SysGuideGameStage:GetStageRewardCount()
  if RewardLen > 0 then
    for i = 1, RewardLen do
      local RewardIdInt, _ = self.SysGuideGameStage:GetStageRewardInfoByListIndex(i)
      ItemIdIntTab[i] = RewardIdInt
    end
  end
  local args = {
    ItemListIds = ItemIdIntTab,
    CurClickIndex = RewardIndexN or 1
  }
  self.PopupSystem:OnShowPropsTips(args, "DetectiveGuide")
end

function c_UMG_DetectiveGuide_GameStage_New:OnClick_ItemRewards(delegateID, RewardIndexN, RewardStrTab)
  if not self.PopupSystem then
    return
  end
  local ItemIdIntTab = {}
  local RewardLen = #RewardStrTab
  for i = 1, RewardLen do
    local RewardIdStr, _ = self.SysGuideGameStage:SplitRewardStrKeyValue(RewardStrTab[i])
    ItemIdIntTab[i] = tonumber(RewardIdStr)
  end
  local args = {
    ItemListIds = ItemIdIntTab,
    CurClickIndex = RewardIndexN or 1
  }
  self.PopupSystem:OnShowPropsTips(args, "DetectiveGuide")
end

function c_UMG_DetectiveGuide_GameStage_New:RegisterAllRedDot()
  self:RegisterStageRewardRedDot()
  self:RegisterEventRewardRedDotList()
end

function c_UMG_DetectiveGuide_GameStage_New:UnRegisterAllRedDot()
  self:UnRegisterStageRewardRedDot()
  self:UnRegisterEventRewardRedDotList()
end

function c_UMG_DetectiveGuide_GameStage_New:RegisterStageRewardRedDot()
  if not self.RedDotUIModule then
    return
  end
  self:UnRegisterStageRewardRedDot()
  local BtnFinish = self.WidgetBP.Btn_Finish
  if BtnFinish and BtnFinish.UMG_Common_RedDot then
    self.RedDotStageRewardRegisterID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_ProgressReward, BtnFinish.UMG_Common_RedDot)
  end
end

function c_UMG_DetectiveGuide_GameStage_New:UnRegisterStageRewardRedDot()
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotStageRewardRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotStageRewardRegisterID)
    self.RedDotStageRewardRegisterID = nil
  end
end

function c_UMG_DetectiveGuide_GameStage_New:RegisterEventRewardRedDotList()
  if not self.RedDotUIModule then
    return
  end
  local ClaimableList = self.SysGuideGameStage:GetClaimableEventRewardList()
  for _, NewbieID in ipairs(ClaimableList) do
    self:RegisterEventRewardRedDot(NewbieID)
  end
end

function c_UMG_DetectiveGuide_GameStage_New:RegisterEventRewardRedDot(NewbieID)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotEventRewardRegisterIDMap[NewbieID] then
    return
  end
  local Widget = self:GetWidgetByNewbieID(NewbieID)
  if Widget and Widget.UMG_Common_RedDot then
    local RegisterID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_EventReward, Widget.UMG_Common_RedDot, NewbieID)
    self.RedDotEventRewardRegisterIDMap[NewbieID] = RegisterID
  else
    _SP.Logger.LogWarn("c_UMG_DetectiveGuide_GameStage_New:RegisterEventRewardRedDot Widget or UMG_Common_RedDot not found, NewbieID: " .. tostring(NewbieID))
  end
end

function c_UMG_DetectiveGuide_GameStage_New:UnRegisterEventRewardRedDot(NewbieID)
  if not self.RedDotUIModule then
    return
  end
  local RegisterID = self.RedDotEventRewardRegisterIDMap[NewbieID]
  if RegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.RedDotEventRewardRegisterIDMap[NewbieID] = nil
  end
end

function c_UMG_DetectiveGuide_GameStage_New:UnRegisterEventRewardRedDotList()
  if not self.RedDotUIModule then
    return
  end
  for _, RegisterID in pairs(self.RedDotEventRewardRegisterIDMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
  end
  self.RedDotEventRewardRegisterIDMap = {}
end

function c_UMG_DetectiveGuide_GameStage_New:GetWidgetByNewbieID(NewbieID)
  local Count = self.SysGuideGameStage:GetItemListSortedCount()
  for i = 0, Count - 1 do
    local ItemWidget = self.WidgetBP.List_Task:GetEntryWidgetFromItem(i)
    if ItemWidget then
      local EventItemInfo, _ = self.SysGuideGameStage:GetEventItemInfoByListIndex(i + 1)
      if EventItemInfo and EventItemInfo.ItemId == NewbieID then
        return ItemWidget.Btn_Finish
      end
    end
  end
  return nil
end

function c_UMG_DetectiveGuide_GameStage_New:RefreshEventRewardRedDotAfterUpdate(Changed_IndexList)
  if not Changed_IndexList or 0 == #Changed_IndexList then
    return
  end
  for _, IndexN in ipairs(Changed_IndexList) do
    local EventItemInfo, _ = self.SysGuideGameStage:GetEventItemInfoByListIndex(IndexN)
    if EventItemInfo then
      if 0 == EventItemInfo.RewardState then
        self:RegisterEventRewardRedDot(EventItemInfo.ItemId)
        self:SetEventRewardRedDotActive(EventItemInfo.ItemId, true)
      else
        self:UnRegisterEventRewardRedDot(EventItemInfo.ItemId)
        self:SetEventRewardRedDotActive(EventItemInfo.ItemId, false)
        if 2 == EventItemInfo.RewardState then
          self:MarkEventRewardRedDotRead(EventItemInfo.ItemId)
        end
      end
    end
  end
end

function c_UMG_DetectiveGuide_GameStage_New:MarkEventRewardRedDotRead(NewbieID)
  if self.RedDotUIModule then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_EventReward, {NewbieID})
  end
end

function c_UMG_DetectiveGuide_GameStage_New:MarkStageRewardRedDotRead()
  if self.RedDotUIModule then
    self.RedDotUIModule:MarkStaticRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_ProgressReward)
  end
end

function c_UMG_DetectiveGuide_GameStage_New:SetStageRewardRedDotActive(bActive)
  if self.RedDotUIModule then
    self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_ProgressReward, nil, bActive, "DetectiveGuideGameStage")
  end
end

function c_UMG_DetectiveGuide_GameStage_New:SetEventRewardRedDotActive(NewbieID, bActive)
  if self.RedDotUIModule then
    self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_EventReward, NewbieID, bActive, "DetectiveGuideGameStage")
  end
end

function c_UMG_DetectiveGuide_GameStage_New:OnClick_EventItemExecBtn(delegateID, itemIndexN)
  local ChildWidget = self.WidgetBP.List_Task:GetEntryWidgetFromItem(itemIndexN - 1)
  if ChildWidget then
    local EventItemInfo, EventItemTabInfo = self.SysGuideGameStage:GetEventItemInfoByListIndex(itemIndexN)
    local IsJumpBtn = self.SysGuideGameStage:IsItemRewardAvailableByIndexN(itemIndexN)
    IsJumpBtn = not IsJumpBtn
    if not EventItemTabInfo then
      _SP.Logger.LogWarn("c_UMG_DetectiveGuide_GameStage_New:OnClick_EventItemExecBtn EventItemTabInfo not found")
      return
    end
    local hasRedDot = EventItemInfo and 0 == EventItemInfo.RewardState
    self:TrackOnStageButtonClick("1", EventItemInfo and tostring(EventItemInfo.ItemId), hasRedDot)
    if IsJumpBtn then
      if EventItemTabInfo.JumpID and 0 ~= EventItemTabInfo.JumpID then
        _SP.SystemFunctionController:ExecuteSystemJump(EventItemTabInfo.JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
      end
    else
      self.SysGuideGameStage:ReqReceiveEventRewards(itemIndexN)
      if EventItemInfo then
        self:MarkEventRewardRedDotRead(EventItemInfo.ItemId)
        self:SetEventRewardRedDotActive(EventItemInfo.ItemId, false)
        self:UnRegisterEventRewardRedDot(EventItemInfo.ItemId)
      end
    end
  end
end

function c_UMG_DetectiveGuide_GameStage_New:OnClick_ShowToast(ToastID)
  local Popup = self:GetOtherSubModule("Popup")
  if nil ~= Popup then
    Popup:ShowToastWidgetByID(ToastID)
  end
end

function c_UMG_DetectiveGuide_GameStage_New:RegisterEventRewardRedDotForWidget(NewbieID, BtnWidget)
  if not (self.RedDotUIModule and NewbieID) or not BtnWidget then
    return
  end
  if self.RedDotEventRewardRegisterIDMap[NewbieID] then
    return
  end
  if BtnWidget.UMG_Common_RedDot then
    local RegisterID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_EventReward, BtnWidget.UMG_Common_RedDot, NewbieID)
    self.RedDotEventRewardRegisterIDMap[NewbieID] = RegisterID
  end
end

function c_UMG_DetectiveGuide_GameStage_New:TrackOnStageButtonClick(button_name, item_id, red_dot)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.button_name = button_name
  event_data.stage_id = self.SysGuideGameStage:GetCurStageId() or 0
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideGameStage")
  event_data.red_dot = red_dot and "1" or "0"
  event_data.process_event_id = item_id or ""
  local _, _, _, CurEventCount_Completed = self.SysGuideGameStage:GetStageInfo()
  event_data.process = tostring(CurEventCount_Completed or 0) .. "_" .. tostring(self.SysGuideGameStage.CurEventCount_Sum or 0)
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Process_Event, _SP.TrackSystem.Config.SubCategoryType.Event_Stage, event_data)
end

return c_UMG_DetectiveGuide_GameStage_New
