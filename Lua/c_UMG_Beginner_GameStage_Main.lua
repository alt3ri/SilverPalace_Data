local c_UMG_Beginner_GameStage_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Beginner_GameStage_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Stage_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Stage_Pro_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Finish_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Stage_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Stage_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Stage_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BeginnerGameStageUISystem = self:GetSubModuleSystem("BeginnerGameStage")
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self.DataModule_Newbie = self:GetOtherSubModule("Newbie")
  if self.DataModule_Newbie then
    self.DataUpdateHandle = self.DataModule_Newbie:RegisterNewbieUpdate(self, self.StageInfoOnChanged)
    self.StageUnlockHandle = self.DataModule_Newbie:RegisterNewbieStageUnlock(self, self.StageUnlockNew)
  else
    _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main:OnInitialize DataModule_Newbie not found")
  end
  self.bindItem_ProgBtn = {}
  self.bindItem_RewardList = {}
  self.bindItem_RewardList_SearchBtn = {}
  self.AwardItemListBindEvents = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RedDotLeftStageRegisterID = nil
  self.RedDotRightStageRegisterID = nil
  self.RedDotEventRewardRegisterIDMap = {}
  self.StageCur = 0
  self.ItemAwardClick = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Beginner_GameStage_Main:OnUnInitialize()
  if self.DataModule_Newbie then
    if self.DataUpdateHandle then
      self.DataModule_Newbie:UnRegisterNewbieUpdate(self.DataUpdateHandle)
      self.DataUpdateHandle = nil
    end
    if self.StageUnlockHandle then
      self.DataModule_Newbie:UnRegisterNewbieStageUnlock(self.StageUnlockHandle)
      self.StageUnlockHandle = nil
    end
  end
  for key, Itemvalue in pairs(self.ItemAwardClick) do
    for key, value in pairs(Itemvalue) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.ItemAwardClick = {}
  if self.RedDotUIModule then
    if self.RedDotLeftStageRegisterID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLeftStageRegisterID)
      self.RedDotLeftStageRegisterID = nil
    end
    if self.RedDotRightStageRegisterID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotRightStageRegisterID)
      self.RedDotRightStageRegisterID = nil
    end
    for newbieID, registerId in pairs(self.RedDotEventRewardRegisterIDMap) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(registerId)
    end
    self.RedDotEventRewardRegisterIDMap = {}
  end
  for key, Events in pairs(self.AwardItemListBindEvents) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Events)
  end
  self.bindItem_ProgBtn = {}
  self.bindItem_RewardList = {}
  self.bindItem_RewardList_SearchBtn = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.DataModule_Newbie = nil
  self.BeginnerGameStageUISystem = nil
  self.RedDotUIModule = nil
  self:UnRegisterAllRedDot()
end

function c_UMG_Beginner_GameStage_Main:OnShow()
  self:InitStaticTrans()
  self.BeginnerGameStageUISystem:InitStageInfo()
  self:RefreshUI_StageInfo()
  self:RefreshUI_ListInfo()
end

function c_UMG_Beginner_GameStage_Main:OnHidden()
  for key, value in pairs(self.bindItem_RewardList) do
    self:UnInitAwardItemListHandle(key)
  end
  self:UnRegisterStageRewardRedDot()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_Beginner_GameStage_Main:BindEvent_Btn_Left_ButtonClickedEvent()
  self:OnClick_StagePrevious()
end

function c_UMG_Beginner_GameStage_Main:OnClick_StagePrevious()
  local Re = self.BeginnerGameStageUISystem:ReqShowPreviousStageInfo()
  if Re then
    self:OnStageChanged()
  end
end

function c_UMG_Beginner_GameStage_Main:BindEvent_Btn_Right_ButtonClickedEvent()
  self:OnClick_StageNext()
end

function c_UMG_Beginner_GameStage_Main:OnClick_StageNext()
  local Re = self.BeginnerGameStageUISystem:ReqShowNextStageInfo()
  if Re then
    self:OnStageChanged()
  end
end

function c_UMG_Beginner_GameStage_Main:OnStageChanged()
  self:PlayAnimation("Switch")
  self:RefreshUI_StageInfo()
  self:RefreshUI_ListInfo()
end

function c_UMG_Beginner_GameStage_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.BeginnerGameStageUISystem:TryExitSystem()
end

function c_UMG_Beginner_GameStage_Main:RefreshUI_ListInfo()
  self.BeginnerGameStageUISystem:InitItemListInfo()
  self:UnRegisterEventRewardRedDotList()
  local ItemListSortedCount = self.BeginnerGameStageUISystem:GetItemListSortedCount()
  self.WidgetBP.List_Stage:BP_SetListItems(ItemListSortedCount)
end

function c_UMG_Beginner_GameStage_Main:BindEvent_List_Stage_BP_OnEntryInitialized(itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local EventItemInfo, NewbieItemInfo = self.BeginnerGameStageUISystem:GetEventItemInfoByListIndex(IndexNum)
  if not EventItemInfo or not NewbieItemInfo then
    _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main:RefreshEventItems invalid data at index " .. IndexNum)
    return
  end
  local TempStr = _SP.MultiLanguageManager:GetLanguageTransData(NewbieItemInfo.Desc)
  if NewbieItemInfo.Args then
    TempStr = _SP.LocalizeUtil.FormatText(TempStr, NewbieItemInfo.NeedCount, table.unpack(NewbieItemInfo.Args))
  else
    TempStr = _SP.LocalizeUtil.FormatText(TempStr, NewbieItemInfo.NeedCount)
  end
  itemWidget.Txt_Des:SetText(TempStr)
  local RewardCount = NewbieItemInfo.Reward and #NewbieItemInfo.Reward or 0
  itemWidget.List_Item:BP_SetListItems(RewardCount)
  local Widget = itemWidget.List_Item
  self:InitAwardItemListHandle(IndexNum, Widget, NewbieItemInfo.Reward)
  if RewardCount > 0 then
    self.bindItem_RewardList_SearchBtn[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.OpenRewardPopup.OnClicked, self, self.OnClick_ItemRewards, 1, NewbieItemInfo.Reward)
  end
  local ClaimStr = self.ItemTrans_RewardGet
  local Completed = false
  local ItemBGName = false
  local bSetReddotActive = false
  if 2 == EventItemInfo.RewardState then
    Completed = true
    itemWidget:SetState(0)
    itemWidget.Img_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Txt_Num:SetText(EventItemInfo.ProgressNumStr)
    ClaimStr = self.ItemTrans_Completed
  else
    itemWidget.Img_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Txt_Num:SetText(EventItemInfo.ProgressNumStr)
    if 0 == EventItemInfo.RewardState then
      Completed = true
      self.bindItem_ProgBtn[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Stage.OnClicked, self, self.OnClick_EventItemExecBtn, IndexNum)
      self:RegisterEventRewardRedDot(EventItemInfo.ItemId)
      itemWidget:SetState(1)
      bSetReddotActive = true
    else
      itemWidget:SetState(2)
      if NewbieItemInfo.JumpID then
        ClaimStr = self.ItemTrans_Goto
        self.bindItem_ProgBtn[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Stage.OnClicked, self, self.OnClick_EventItemExecBtn, IndexNum)
      else
        ClaimStr = self.ItemTrans_Doing
      end
    end
  end
  self:SetEventRewardRedDotActive(EventItemInfo.ItemId, bSetReddotActive)
  if Completed then
    ItemBGName = self.ParentSubModule.SubModuleConfig.Bg01BPPath
    itemWidget.CanvasPanel_Vx:SetRenderOpacity(1)
    itemWidget.Img_BG_decorate_01:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.Img_BG_decorate_02:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    ItemBGName = self.ParentSubModule.SubModuleConfig.Bg02BPPath
    itemWidget.CanvasPanel_Vx:SetRenderOpacity(0.15)
    itemWidget.Img_BG_decorate_01:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.Img_BG_decorate_02:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.IconLoader:LoadIcon(ItemBGName, self, self.SetMaterialParam, itemWidget.Img_BG)
  self.IconLoader:LoadIcon(ItemBGName, self, self.SetMaterialParam, itemWidget.Img_BG_02)
  itemWidget.Txt_Claim:SetText(ClaimStr)
end

function c_UMG_Beginner_GameStage_Main:UpdateUI_ListInfo(Changed_IndexList)
  if 0 == #Changed_IndexList then
    return
  end
  for _, IndexN in pairs(Changed_IndexList) do
    local itemWidget = self.WidgetBP.List_Stage:GetEntryWidgetFromItem(IndexN - 1)
    if itemWidget then
      local EventItemInfo, _ = self.BeginnerGameStageUISystem:GetEventItemInfoByListIndex(IndexN)
      if not EventItemInfo then
        return
      end
      self:SetEventRewardRedDotActive(EventItemInfo.ItemId, false)
      if 2 == EventItemInfo.RewardState then
        itemWidget.Img_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        itemWidget.Txt_Claim:SetText(self.ItemTrans_Completed)
        itemWidget:SetState(0)
      else
        itemWidget.Img_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
        itemWidget.Txt_Num:SetText(EventItemInfo.ProgressNumStr)
        if 0 == EventItemInfo.RewardState then
          itemWidget.Switcher_Type:SetActiveWidgetIndex(0)
          itemWidget.Txt_Claim:SetText(self.ItemTrans_RewardGet)
          itemWidget:SetState(1)
          if self.bindItem_ProgBtn[IndexN] then
            _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItem_ProgBtn[IndexN])
          end
          self.bindItem_ProgBtn[IndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Stage.OnClicked, self, self.OnClick_EventItemExecBtn, IndexN)
          self:RegisterEventRewardRedDot(EventItemInfo.ItemId)
          self:SetEventRewardRedDotActive(EventItemInfo.ItemId, true)
        else
          itemWidget.Txt_Claim:SetText(self.ItemTrans_Goto)
          itemWidget:SetState(2)
        end
      end
    end
  end
end

function c_UMG_Beginner_GameStage_Main:GetWidgetByNewbieID(NewbieID)
  local Count = self.BeginnerGameStageUISystem:GetItemListSortedCount()
  for i = 0, Count - 1 do
    local ItemWidget = self.WidgetBP.List_Stage:GetEntryWidgetFromItem(i)
    if ItemWidget then
      local EventItemInfo, _ = self.BeginnerGameStageUISystem:GetEventItemInfoByListIndex(i + 1)
      if EventItemInfo and EventItemInfo.ItemId == NewbieID then
        return ItemWidget
      end
    end
  end
  return nil
end

function c_UMG_Beginner_GameStage_Main:OnClick_EventItemExecBtn(delegateID, itemIndexN)
  local ChildWidget = self.WidgetBP.List_Stage:GetEntryWidgetFromItem(itemIndexN - 1)
  if ChildWidget then
    local EventItemInfo, EventItemTabInfo = self.BeginnerGameStageUISystem:GetEventItemInfoByListIndex(itemIndexN)
    local IsJumpBtn = self.BeginnerGameStageUISystem:IsItemRewardAvailableByIndexN(itemIndexN)
    IsJumpBtn = not IsJumpBtn
    if not EventItemTabInfo then
      _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main:OnClick_EventItemExecBtn EventItemTabInfo not found")
      return
    end
    if IsJumpBtn then
      if EventItemTabInfo.JumpID and 0 ~= EventItemTabInfo.JumpID then
        _SP.SystemFunctionController:ExecuteSystemJump(EventItemTabInfo.JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
      end
    else
      self.BeginnerGameStageUISystem:ReqReceiveEventRewards(itemIndexN)
      if EventItemInfo then
        self:MarkEventRewardRedDotRead(EventItemInfo.ItemId)
        self:SetEventRewardRedDotActive(EventItemInfo.ItemId, false)
        self:UnRegisterEventRewardRedDot(EventItemInfo.ItemId)
      end
    end
  end
end

function c_UMG_Beginner_GameStage_Main:RefreshUI_StageInfo()
  local Stage_Max, Stage_Cur, CurEventCount_Sum, CurEventCount_Completed, CurStageRewardState = self.BeginnerGameStageUISystem:GetStageInfo()
  self.StageCur = Stage_Cur
  local StageCurStr = tostring(Stage_Cur)
  self:SetWidgetLuaBindingValue("Txt_Stage_Num_Text", StageCurStr)
  local NumStr = tostring(CurEventCount_Completed)
  local TotalNumStr = tostring(CurEventCount_Sum)
  local ProgressNumStrTab = {
    NumStr,
    "/",
    TotalNumStr
  }
  local ProgressNumStr = table.concat(ProgressNumStrTab)
  self:SetWidgetLuaBindingValue("Txt_Stage_Pro_Text", ProgressNumStr)
  self:SetWidgetLuaBindingValue("Btn_Left_Btn_ClickArea_bIsEnabled", 1 ~= Stage_Cur)
  self.WidgetBP.Btn_Left:WBPSetDisableNotHit(1 == Stage_Cur)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Left, 1, false)
  self:SetWidgetLuaBindingValue("Btn_Right_Btn_ClickArea_bIsEnabled", Stage_Cur ~= Stage_Max)
  self.WidgetBP.Btn_Right:WBPSetDisableNotHit(Stage_Cur == Stage_Max)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Right, 1, false)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.WidgetBP.Btn_Left.Key_Console:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Btn_Right.Key_Console:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:RegisterStageRewardRedDot()
  if 2 == CurStageRewardState then
    self:SetWidgetLuaBindingValue("Panel_Finish_Visibility", UE.ESlateVisibility.Collapsed)
  elseif 1 == CurStageRewardState then
    self:SetWidgetLuaBindingValue("Panel_Finish_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Panel_Finish_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local StageRewardCount = self.BeginnerGameStageUISystem:GetStageRewardCount()
  self.WidgetBP.List_Item:BP_SetListItems(StageRewardCount)
end

function c_UMG_Beginner_GameStage_Main:BindEvent_List_Item_BP_OnEntryInitialized(itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardId, RewardNumStr = self.BeginnerGameStageUISystem:GetStageRewardInfoByListIndex(IndexNum)
  if not RewardId then
    _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main:RefreshStageRewards GetStageRewardInfoByListIndex failed, IndexNum:" .. IndexNum)
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardId, RewardNumStr, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  self.AwardItemListBindEvents[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnAwardItemClicked, {RewardId})
  local StageRewardState = self.BeginnerGameStageUISystem:GetStageRewardState()
  local state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  if 2 == StageRewardState then
    state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
  end
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(itemWidget, state)
end

function c_UMG_Beginner_GameStage_Main:BindEvent_List_Stage_BP_OnEntryReleased(Index)
  local IndexNum = Index + 1
  local EventItemInfo, NewbieItemInfo = self.BeginnerGameStageUISystem:GetEventItemInfoByListIndex(IndexNum)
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
  local AwardItemListHandle = self.bindItem_RewardList[IndexNum]
  if AwardItemListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(AwardItemListHandle.InitHandle)
    _SP.DelegateEntry:UnRegisterCppDelegate(AwardItemListHandle.ReleaseHandle)
    self.bindItem_RewardList[IndexNum] = {}
  end
  self:UnInitAwardItemListHandle(IndexNum)
end

function c_UMG_Beginner_GameStage_Main:StageUnlockNew()
  _SP.Logger.Log("c_UMG_Beginner_GameStage_Main:StageUnlockNew")
end

function c_UMG_Beginner_GameStage_Main:StageInfoOnChanged()
  local IsJudgeGoNextStage = self.BeginnerGameStageUISystem:UpdateCurStageInfo(true)
  if IsJudgeGoNextStage and self.BeginnerGameStageUISystem:ReqShowNextStageInfo() then
    self:OnStageChanged()
    return
  end
  self:RefreshUI_StageInfo()
  local Changed_IndexList, NeedSort = self.BeginnerGameStageUISystem:UpdateItemListInfo()
  if NeedSort then
    for _, v in pairs(self.bindItem_ProgBtn) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    for _, v in pairs(self.bindItem_RewardList_SearchBtn) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    for ItemIndex, AwardItemListHandle in pairs(self.bindItem_RewardList) do
      if _SP.SPUtil.CountTableNum(AwardItemListHandle) > 0 then
        _SP.DelegateEntry:UnRegisterCppDelegate(AwardItemListHandle.InitHandle)
        _SP.DelegateEntry:UnRegisterCppDelegate(AwardItemListHandle.ReleaseHandle)
      end
      self.bindItem_RewardList[ItemIndex] = {}
    end
    self.bindItem_ProgBtn = {}
    self.bindItem_RewardList_SearchBtn = {}
    self.bindItem_RewardList = {}
    self:RefreshUI_ListInfo()
  else
    self:UpdateUI_ListInfo(Changed_IndexList)
    self:RefreshEventRewardRedDotAfterUpdate(Changed_IndexList)
  end
end

function c_UMG_Beginner_GameStage_Main:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("Txt_Reward_Text", 1011600002)
  self:SetWidgetLuaBindingLocalizedText("Txt_In_Pro_Text", 1011400006)
  self:SetWidgetLuaBindingLocalizedText("Txt_Claimed_Text", 1030000208)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1011600001)
  self:SetWidgetLuaBindingLocalizedText("Txt_Stage_Title_Text", 1011600007)
  self:SetWidgetLuaBindingLocalizedText("Txt_Stage_Des_Text", 1011600008)
  self:SetWidgetLuaBindingLocalizedText("Txt_Stage_Text", 1011600006)
  self.ItemTrans_Ongoing = _SP.MultiLanguageManager:GetLanguageTransData(1011400006)
  self.ItemTrans_Goto = _SP.MultiLanguageManager:GetLanguageTransData(1880000108)
  self.ItemTrans_Goto = _SP.RichTextUtil.TryRichTextConversation(self.ItemTrans_Goto)
  self.ItemTrans_RewardGet = _SP.MultiLanguageManager:GetLanguageTransData(1980500013)
  self.ItemTrans_RewardGet = _SP.RichTextUtil.TryRichTextConversation(self.ItemTrans_RewardGet)
  self.ItemTrans_Completed = _SP.MultiLanguageManager:GetLanguageTransData(1830500039)
  self.ItemTrans_Completed = _SP.RichTextUtil.TryRichTextConversation(self.ItemTrans_Completed)
  self.ItemTrans_Doing = _SP.MultiLanguageManager:GetLanguageTransData(1011400006)
  self.ItemTrans_Doing = _SP.RichTextUtil.TryRichTextConversation(self.ItemTrans_Doing)
  self.WidgetBP.Txt_Stage_1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1890210200))
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Beginner_GameStage_Main:SetEventRewardRedDotActive(NewbieID, bActive)
  if self.RedDotUIModule then
    self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_EventReward, NewbieID, bActive, "Beginner_GameStage")
  end
end

function c_UMG_Beginner_GameStage_Main:InitAwardItemListHandle(ItemIndex, Widget, RewardData)
  self:UnInitAwardItemListHandle(ItemIndex)
  self.bindItem_RewardList[ItemIndex] = {
    InitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.BP_OnEntryInitialized, self, self.OnAwardItemListInitialized, ItemIndex, RewardData),
    ReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.BP_OnEntryReleased, self, self.UnInitAwardItemListHandle, ItemIndex)
  }
end

function c_UMG_Beginner_GameStage_Main:OnAwardItemListInitialized(DelegateID, Index, Widget, ItemIndex, RewardData)
  Index = Index + 1
  if not RewardData then
    return
  end
  local RewardSoloStr = RewardData[Index]
  if RewardSoloStr then
    local RewardIdStr, RewardNumStr = self.BeginnerGameStageUISystem:SplitRewardStrKeyValue(RewardSoloStr)
    if RewardIdStr then
      local RewardId = tonumber(RewardIdStr)
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardId, RewardNumStr, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
      if not self.ItemAwardClick[ItemIndex] then
        self.ItemAwardClick[ItemIndex] = {}
      end
      self.ItemAwardClick[ItemIndex][Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClick_ItemRewards, Index, RewardData)
    else
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, -1)
      Widget.Slot_Empty:SetActiveByTag("EmptyPlaceholder")
      Widget.Btn_ClickArea:SetIsEnabled(false)
    end
  end
end

function c_UMG_Beginner_GameStage_Main:UnInitAwardItemListHandle(ItemIndex)
  local ItemAwardClick = self.ItemAwardClick[ItemIndex]
  if _SP.SPUtil.CountTableNum(ItemAwardClick) > 0 then
    for key, value in pairs(ItemAwardClick) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  local AwardItemListHandle = self.bindItem_RewardList[ItemIndex]
  if AwardItemListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(AwardItemListHandle.InitHandle)
    _SP.DelegateEntry:UnRegisterCppDelegate(AwardItemListHandle.ReleaseHandle)
    self.bindItem_RewardList[ItemIndex] = {}
  end
  self.ItemAwardClick[ItemIndex] = {}
end

function c_UMG_Beginner_GameStage_Main:OnClick_StageReceive()
  self.BeginnerGameStageUISystem:ReqReceiveStageRewards()
  self:MarkStageRewardRedDotRead()
end

function c_UMG_Beginner_GameStage_Main:SetMaterialParam(Texture, ImgWidget)
  if not Texture or not ImgWidget then
    return
  end
  local Material = ImgWidget:GetDynamicMaterial()
  if Material then
    Material:SetTextureParameterValue("BaseColorTexture", Texture)
  end
end

function c_UMG_Beginner_GameStage_Main:BindEvent_Btn_Claim_OnClicked()
  self:OnClick_StageReceive()
end

function c_UMG_Beginner_GameStage_Main:OnAwardItemClicked(DelegateID, RewardList)
  if not self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main : PopupModule is nil")
    return
  end
  local Args = {
    ItemListIds = RewardList,
    CurClickIndex = 1,
    isShowJumpLocked = false
  }
  self.PopupModule:OnShowPropsTips(Args)
end

function c_UMG_Beginner_GameStage_Main:OnClick_ItemRewards(delegateID, RewardIndexN, RewardStrTab)
  if not self.PopupSystem then
    return
  end
  local ItemIdIntTab = {}
  local RewardLen = #RewardStrTab
  for i = 1, RewardLen do
    local RewardIdStr, _ = self.BeginnerGameStageUISystem:SplitRewardStrKeyValue(RewardStrTab[i])
    ItemIdIntTab[i] = tonumber(RewardIdStr)
  end
  local args = {
    ItemListIds = ItemIdIntTab,
    CurClickIndex = RewardIndexN or 1
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_Beginner_GameStage_Main:BindEvent_StageOpenRewardPopup_OnClicked()
  if not self.PopupSystem then
    return
  end
  local StageReward = {}
  local StageRewardCount = self.BeginnerGameStageUISystem:GetStageRewardCount()
  for i = 1, StageRewardCount do
    local RewardIdStr, _ = self.BeginnerGameStageUISystem:GetStageRewardInfoByListIndex(i)
    StageReward[i] = tonumber(RewardIdStr)
  end
  local args = {ItemListIds = StageReward, CurClickIndex = 1}
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_Beginner_GameStage_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Q then
    self:OnClick_StagePrevious()
    return true
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E then
    self:OnClick_StageNext()
    return true
  end
  return false
end

function c_UMG_Beginner_GameStage_Main:RegisterAllRedDot()
  self:RegisterStageRewardRedDot()
  self:RegisterEventRewardRedDotList()
end

function c_UMG_Beginner_GameStage_Main:UnRegisterAllRedDot()
  self:UnRegisterStageRewardRedDot()
  self:UnRegisterEventRewardRedDotList()
end

function c_UMG_Beginner_GameStage_Main:RegisterStageRewardRedDot()
  if not self.RedDotUIModule or not self.DataModule_Newbie then
    return
  end
  self:UnRegisterStageRewardRedDot()
  local Btn_Left = self.WidgetBP.Btn_Left
  local StageIndex = self.StageCur
  if Btn_Left and Btn_Left.Common_RedDot then
    self.RedDotLeftStageRegisterID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_ProgressReward, Btn_Left.Common_RedDot, StageIndex + self.DataModule_Newbie.SubModuleConfig.PrevOffset)
  end
  local Btn_Right = self.WidgetBP.Btn_Right
  if Btn_Right and Btn_Right.Common_RedDot then
    self.RedDotRightStageRegisterID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_ProgressReward, Btn_Right.Common_RedDot, StageIndex + self.DataModule_Newbie.SubModuleConfig.NextOffset)
  end
end

function c_UMG_Beginner_GameStage_Main:UnRegisterStageRewardRedDot()
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotLeftStageRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotLeftStageRegisterID)
    self.RedDotLeftStageRegisterID = nil
  end
  if self.RedDotRightStageRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotRightStageRegisterID)
    self.RedDotRightStageRegisterID = nil
  end
end

function c_UMG_Beginner_GameStage_Main:RegisterEventRewardRedDotList()
  if not self.RedDotUIModule then
    return
  end
  self:UnRegisterEventRewardRedDotList()
  local ClaimableList = self.BeginnerGameStageUISystem:GetClaimableEventRewardList()
  for _, NewbieID in ipairs(ClaimableList) do
    self:RegisterEventRewardRedDot(NewbieID)
  end
end

function c_UMG_Beginner_GameStage_Main:RefreshEventRewardRedDotAfterUpdate(Changed_IndexList)
  if not Changed_IndexList or 0 == #Changed_IndexList then
    return
  end
  for _, IndexN in ipairs(Changed_IndexList) do
    local EventItemInfo, _ = self.BeginnerGameStageUISystem:GetEventItemInfoByListIndex(IndexN)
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

function c_UMG_Beginner_GameStage_Main:UnRegisterEventRewardRedDot(NewbieID)
  if not self.RedDotUIModule then
    return
  end
  local RegisterID = self.RedDotEventRewardRegisterIDMap[NewbieID]
  if RegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.RedDotEventRewardRegisterIDMap[NewbieID] = nil
  end
end

function c_UMG_Beginner_GameStage_Main:UnRegisterEventRewardRedDotList()
  if not self.RedDotUIModule then
    return
  end
  for _, RegisterID in pairs(self.RedDotEventRewardRegisterIDMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
  end
  self.RedDotEventRewardRegisterIDMap = {}
end

function c_UMG_Beginner_GameStage_Main:MarkEventRewardRedDotRead(NewbieID)
  if self.RedDotUIModule then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_EventReward, {NewbieID})
  end
end

function c_UMG_Beginner_GameStage_Main:MarkStageRewardRedDotRead()
  if self.RedDotUIModule then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_ProgressReward, {
      self.StageCur
    })
  end
end

function c_UMG_Beginner_GameStage_Main:RegisterEventRewardRedDot(NewbieID)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotEventRewardRegisterIDMap[NewbieID] then
    self:UnRegisterEventRewardRedDot(NewbieID)
  end
  local Widget = self:GetWidgetByNewbieID(NewbieID)
  if Widget and Widget.Common_RedDot then
    local RegisterID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_EventReward, Widget.Common_RedDot, NewbieID)
    self.RedDotEventRewardRegisterIDMap[NewbieID] = RegisterID
  else
    _SP.Logger.LogWarn("c_UMG_Beginner_GameStage_Main:RegisterEventRewardRedDot Widget or Common_RedDot not found, NewbieID: " .. tostring(NewbieID))
  end
end

function c_UMG_Beginner_GameStage_Main:OnInputDeviceChanged(InputDeviceType)
  if 1 == InputDeviceType then
    self.WidgetBP.Btn_Left.Key_Console:WBPSetText("<img id=\"Q\"/>")
    self.WidgetBP.Btn_Right.Key_Console:WBPSetText("<img id=\"E\"/>")
  end
end

function c_UMG_Beginner_GameStage_Main:BindEvent_List_Item_BP_OnEntryReleased(Index)
  local IndexNum = Index + 1
  local ParentEvents = self.AwardItemListBindEvents[IndexNum]
  if ParentEvents then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ParentEvents)
  end
end

return c_UMG_Beginner_GameStage_Main
