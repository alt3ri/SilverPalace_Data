local c_UMG_RenoHB_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CurProTextColorRichText = "<Highlight>%s</>"
local RedDotCfgType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
local ChapterRedDotType = RedDotCfgType.Homestead_HandBookChapterTab
local TaskRedDotType = RedDotCfgType.Homestead_HandBookTask
local ChapterRewardDotType = RedDotCfgType.Homestead_HandBookChapterReward
local INPUT_DEVICE_PC, INPUT_DEVICE_GAMEPAD, INPUT_DEVICE_TOUCH = 1, 2, 3

function c_UMG_RenoHB_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Inprocess_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Inprocess_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Claimed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Claimed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Label_Content_Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Label_Content_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTab_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTab_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Claim_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Claim_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Claim_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTab_Key_Keyboard_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTab_Key_Keyboard_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HomesteadHandbookUISystem = self:GetSubModuleSystem("HomesteadHandbookUI")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.Log("[HomesteadHandbookUI] c_UMG_RenoHB_Panel:OnInitialize  RedDotUIModule missing!!!")
  end
  if not self.HomesteadHandbookUISystem then
    _SP.Logger.Log("[HomesteadHandbookUI] c_UMG_RenoHB_Panel:OnInitialize  HomesteadHandbookUISystem missing!!!")
  end
  self.TaskRewardBtnBinds = {}
  self.ChapterTabBtnBinds = {}
  self.ChapterRewardBinds = {}
  self.TaskRewardInitBinds = {}
  self.TaskRewardReleasedBinds = {}
  self.ChapterRedDotBinds = {}
  self.ChapterRewardRedDotBinds = {}
  self.TaskRedDotBinds = {}
  self.ChapterClaimRedDotBind = nil
  self.ChapterRewardClaimBtnBind = nil
  self.DisplayingTaskDataList = {}
  self.DisplayingChapterID = nil
end

function c_UMG_RenoHB_Panel:OnUnInitialize()
end

function c_UMG_RenoHB_Panel:OnShow()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Label_Content, 1)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.ChapterTab, 1)
  self:SetWidgetLuaBindingLocalizedText("ChapterTab_Key_L_WBPText", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("ChapterTab_Key_R_WBPText", 1000001006)
  self:SetWidgetLuaBindingLocalizedText("ChapterTab_Key_Keyboard_L_WBPText", 1000001216)
  self:SetWidgetLuaBindingLocalizedText("ChapterTab_Key_Keyboard_R_WBPText", 1000001204)
  self:SetWidgetLuaBindingLocalizedText("Label_Content_Text_Effect_Text", 1925100104)
  self:SetWidgetLuaBindingLocalizedText("Label_Content_UMG_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Text_Claimed_Text", 1925100106)
  self:SetWidgetLuaBindingLocalizedText("Text_Inprocess_Text", 1925100105)
  self:SetWidgetLuaBindingLocalizedText("Btn_Claim_Text_Info_Text", 1925100107)
  self:SetWidgetLuaBindingLocalizedText("Btn_Claim_Key_Console_WBPText", 1000001004)
  self:_BindPinDisplays()
  self:_RefreshDisplays()
end

function c_UMG_RenoHB_Panel:OnHidden()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Label_Content, 0)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.ChapterTab, 0)
  self:_ClearDisplays()
  self.WidgetBP.UniFallView_Reward:ClearItems()
  self.WidgetBP.List_Task:ClearItems()
  self:_UnBindPinDisplays()
end

function c_UMG_RenoHB_Panel:_BindPinDisplays()
  self:_UnBindPinDisplays()
  if self.HomesteadHandbookUISystem == nil then
    return
  end
  self.CommonTopController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.CommonTopController then
    self.CommonTopController:SetCommonTitle(nil, nil, 1925100110)
    self.CommonTopController:BindCloseBtnClick(self, self._OnCloseGroupButtonClickedEvent)
  end
  self.ChapterRewardClaimBtnBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Claim.Btn_ClickArea.OnClicked, self, self._OnChapterClaimBtnClick)
end

function c_UMG_RenoHB_Panel:_UnBindPinDisplays()
  if self.CommonTopController then
    self.CommonTopController:UnBindCloseBtnClick()
    self.CommonTopController = nil
  end
  for _, DelegateID in pairs(self.ChapterTabBtnBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateID)
  end
  self.ChapterTabBtnBinds = {}
  if self.ChapterRewardClaimBtnBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ChapterRewardClaimBtnBind)
    self.ChapterRewardClaimBtnBind = nil
  end
  if self.RedDotUIModule then
    if self.ChapterClaimRedDotBind then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ChapterClaimRedDotBind)
      self.ChapterClaimRedDotBind = nil
    end
    for i = 1, #self.ChapterRedDotBinds or {} do
      if self.ChapterRedDotBinds[i] then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ChapterRedDotBinds[i])
        self.ChapterRedDotBinds[i] = nil
      end
    end
    for i = 1, #self.ChapterRewardRedDotBinds or {} do
      if self.ChapterRewardRedDotBinds[i] then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ChapterRewardRedDotBinds[i])
        self.ChapterRewardRedDotBinds[i] = nil
      end
    end
    for i = 1, #self.TaskRedDotBinds or {} do
      if self.TaskRedDotBinds[i] then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TaskRedDotBinds[i])
        self.TaskRedDotBinds[i] = nil
      end
    end
  end
end

function c_UMG_RenoHB_Panel:_RefreshDisplays()
  local ChapterTab = self.WidgetBP and self.WidgetBP.ChapterTab
  if ChapterTab and ChapterTab.List_Tab then
    local ChapterTabListView = ChapterTab.List_Tab
    if ChapterTabListView and self.HomesteadHandbookUISystem then
      local ChapterIDList = self.HomesteadHandbookUISystem:GetChapterIDList()
      ChapterTabListView:ClearItems()
      ChapterTabListView:BP_SetListItems(#ChapterIDList)
      if self.HomesteadHandbookUISystem.GetSelectedIndexInCurrentChapterIdList then
        local SelectIndex = self.HomesteadHandbookUISystem:GetSelectedIndexInCurrentChapterIdList()
        ChapterTabListView:BP_SetSelectedItem(SelectIndex - 1)
        self:_OnChapterTabClick(nil, SelectIndex)
      end
    end
  end
end

function c_UMG_RenoHB_Panel:_ClearDisplays()
  self.DisplayingTaskDataList = {}
  self.DisplayingChapterID = nil
end

function c_UMG_RenoHB_Panel:BindEvent_ChapterTab_List_Tab_BP_OnEntryInitialized(ChapterTabIndex, ChapterTabWidget, _EntryWidgetControllerID)
  ChapterTabIndex = ChapterTabIndex + 1
  local ChapterData
  if self.HomesteadHandbookUISystem and self.HomesteadHandbookUISystem.GetChapterDataByShowIndex then
    ChapterData = self.HomesteadHandbookUISystem:GetChapterDataByShowIndex(ChapterTabIndex)
  end
  local RomaText = _SP.LocalizeUtil.GetRomaNumberText(ChapterTabIndex)
  ChapterTabWidget.Txt_Title:SetText(RomaText)
  if ChapterTabWidget.Btn_ClickArea then
    self.ChapterTabBtnBinds[ChapterTabIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ChapterTabWidget.Btn_ClickArea.OnClicked, self, self._OnChapterTabClick, ChapterTabIndex)
  end
  self:_RefreshChapterTabFinishStateDisplays(ChapterTabIndex, ChapterTabWidget)
  if ChapterData then
    ChapterTabWidget:NativeSetSelect(self.DisplayingChapterID == ChapterData.ChapterId)
  end
  if self.RedDotUIModule and ChapterData then
    if self.ChapterRedDotBinds[ChapterTabIndex] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ChapterRedDotBinds[ChapterTabIndex])
    end
    self.ChapterRedDotBinds[ChapterTabIndex] = self.RedDotUIModule:RegisterRedDotWidget(ChapterRedDotType, ChapterTabWidget.UMG_Common_RedDot, ChapterData.ChapterId)
    if self.ChapterRewardRedDotBinds[ChapterTabIndex] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ChapterRewardRedDotBinds[ChapterTabIndex])
    end
    self.ChapterRewardRedDotBinds[ChapterTabIndex] = self.RedDotUIModule:RegisterRedDotWidget(ChapterRewardDotType, ChapterTabWidget.UMG_Common_RedDot, ChapterData.ChapterId)
  end
end

function c_UMG_RenoHB_Panel:BindEvent_ChapterTab_List_Tab_BP_OnEntryReleased(ChapterTabIndex, ChapterTabWidget, _EntryWidgetControllerID)
  ChapterTabIndex = ChapterTabIndex + 1
  if self.ChapterTabBtnBinds[ChapterTabIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ChapterTabBtnBinds[ChapterTabIndex])
    self.ChapterTabBtnBinds[ChapterTabIndex] = nil
  end
  if self.RedDotUIModule then
    if self.ChapterRedDotBinds[ChapterTabIndex] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ChapterRedDotBinds[ChapterTabIndex])
      self.ChapterRedDotBinds[ChapterTabIndex] = nil
    end
    if self.ChapterRewardRedDotBinds[ChapterTabIndex] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ChapterRewardRedDotBinds[ChapterTabIndex])
      self.ChapterRewardRedDotBinds[ChapterTabIndex] = nil
    end
  end
end

function c_UMG_RenoHB_Panel:BindEvent_UniFallView_Reward_BP_OnEntryInitialized(RewardIndex, ChapterRewardWidget, _EntryWidgetControllerID)
  RewardIndex = RewardIndex + 1
  _SP.UIManager:SetNavigationContextId(ChapterRewardWidget, 6)
  if self.HomesteadHandbookUISystem and self.DisplayingChapterID then
    local ChapterID = self.DisplayingChapterID
    local ChapterData = self.HomesteadHandbookUISystem:GetChapterDataById(ChapterID) or {}
    local RewardData = ChapterData.Rewards and ChapterData.Rewards[RewardIndex]
    if RewardData and RewardData.item_id then
      local item_id = tonumber(RewardData.item_id)
      local ItemNum = tonumber(RewardData.count or 0)
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, ChapterRewardWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, item_id, 0 ~= ItemNum and ItemNum or nil, nil, true)
      if self.ChapterRewardBinds[RewardIndex] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ChapterRewardBinds[RewardIndex])
      end
      self.ChapterRewardBinds[RewardIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ChapterRewardWidget.Btn_ClickArea.OnClicked, self, self._OnChapterRewardBtnClick, ChapterID, RewardIndex)
    end
  end
end

function c_UMG_RenoHB_Panel:BindEvent_UniFallView_Reward_BP_OnEntryReleased(RewardIndex, _ChapterRewardWidget, _EntryWidgetControllerID)
  RewardIndex = RewardIndex + 1
  if self.ChapterRewardBinds[RewardIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ChapterRewardBinds[RewardIndex])
    self.ChapterRewardBinds[RewardIndex] = nil
  end
end

function c_UMG_RenoHB_Panel:BindEvent_List_Task_BP_OnEntryInitialized(TaskIndex, TaskViewWidget, _EntryWidgetControllerID)
  TaskIndex = TaskIndex + 1
  self:_InitTaskWidgetDisplay(TaskViewWidget)
  local TaskData = self.DisplayingTaskDataList[TaskIndex]
  if not TaskData then
    _SP.Logger.Log("[HomesteadHandbookUI]c_UMG_RenoHB_Panel:BindEvent_List_Task_BP_OnEntryInitialized TaskData is invalid  TaskIndex:", tostring(TaskIndex))
    return
  end
  local bClaimable = TaskData.bClaimed == false and TaskData.bFinished == true
  local bClaimed = TaskData.bClaimed == true and TaskData.bFinished == true
  if TaskViewWidget.Text_Content then
    local ContentTest = self:GetFormattedTransText(TaskData.TaskName, table.unpack(TaskData.Args or {}))
    TaskViewWidget.Text_Content:SetText(ContentTest)
  end
  if TaskViewWidget.Text_Num then
    local ProText = table.concat({
      tostring(TaskData.Progress or 0),
      "/",
      tostring(TaskData.NeedCount or 0)
    })
    TaskViewWidget.Text_Num:SetText(ProText)
  end
  if TaskViewWidget.Text_Claimed then
    local ClaimTextId = bClaimed and 1925100109 or bClaimable and 1925100107 or 1925100108
    TaskViewWidget.Text_Claimed:SetVisibility(bClaimable and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    TaskViewWidget.Text_Claimed:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ClaimTextId))
  end
  if TaskViewWidget.Img_Complete then
    TaskViewWidget.Img_Complete:SetVisibility(bClaimed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if self.TaskRewardBtnBinds[TaskIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskRewardBtnBinds[TaskIndex])
    self.TaskRewardBtnBinds[TaskIndex] = nil
  end
  if TaskViewWidget.Btn_Get then
    TaskViewWidget.Btn_Get:SetVisibility(bClaimable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    TaskViewWidget.Btn_Get.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1925100107))
    if bClaimable and TaskViewWidget.Btn_Get.Btn_ClickArea then
      self.TaskRewardBtnBinds[TaskIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(TaskViewWidget.Btn_Get.Btn_ClickArea.OnClicked, self, self._OnTaskClaimBtnClick, TaskData.TaskId)
    end
    if self.RedDotUIModule then
      if self.TaskRedDotBinds[TaskIndex] then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TaskRedDotBinds[TaskIndex])
      end
      self.TaskRedDotBinds[TaskIndex] = self.RedDotUIModule:RegisterRedDotWidget(TaskRedDotType, TaskViewWidget.Btn_Get.UMG_Common_RedDot, TaskData.TaskId)
    end
  end
  if TaskViewWidget.List_Reward then
    TaskViewWidget.List_Reward:ClearItems()
    if self.TaskRewardInitBinds[TaskIndex] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskRewardInitBinds[TaskIndex])
      self.TaskRewardInitBinds[TaskIndex] = nil
    end
    if self.TaskRewardReleasedBinds[TaskIndex] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskRewardReleasedBinds[TaskIndex])
      self.TaskRewardReleasedBinds[TaskIndex] = nil
    end
    self.TaskRewardInitBinds[TaskIndex] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(TaskViewWidget.List_Reward.BP_OnEntryInitialized, self, self.OnTaskRewardEntryInitialized, TaskIndex)
    self.TaskRewardReleasedBinds[TaskIndex] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(TaskViewWidget.List_Reward.BP_OnEntryReleased, self, self.OnTaskRewardEntryReleased, TaskIndex)
    TaskViewWidget.List_Reward:BP_SetListItems(#(TaskData.Rewards or {}))
  end
end

function c_UMG_RenoHB_Panel:BindEvent_List_Task_BP_OnEntryReleased(TaskIndex, TaskViewWidget, _EntryWidgetControllerID)
  TaskIndex = TaskIndex + 1
  if self.TaskRewardBtnBinds[TaskIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskRewardBtnBinds[TaskIndex])
    self.TaskRewardBtnBinds[TaskIndex] = nil
  end
  if self.TaskRewardInitBinds[TaskIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskRewardInitBinds[TaskIndex])
    self.TaskRewardInitBinds[TaskIndex] = nil
  end
  if self.TaskRewardReleasedBinds[TaskIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskRewardReleasedBinds[TaskIndex])
    self.TaskRewardReleasedBinds[TaskIndex] = nil
  end
  if TaskViewWidget.List_Reward then
    TaskViewWidget.List_Reward:ClearItems()
  end
  if self.RedDotUIModule and self.TaskRedDotBinds[TaskIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TaskRedDotBinds[TaskIndex])
    self.TaskRedDotBinds[TaskIndex] = nil
  end
  TaskViewWidget.InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  if TaskViewWidget.Btn_Get and TaskViewWidget.Btn_Get.Key_Console then
    TaskViewWidget.Btn_Get.Key_Console:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RenoHB_Panel:OnTaskRewardEntryInitialized(_DelegateID, RewardIndex, RewardWidget, TaskIndex)
  _SP.UIManager:SetNavigationContextId(RewardWidget, 1)
  RewardIndex = RewardIndex + 1
  local TaskData = self.DisplayingTaskDataList[TaskIndex]
  if TaskData then
    local RewardData = TaskData.Rewards and TaskData.Rewards[RewardIndex]
    if RewardData and RewardData.item_id then
      local item_id = tonumber(RewardData.item_id)
      local ItemNum = tonumber(RewardData.count or 0)
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, RewardWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, item_id, 0 ~= ItemNum and ItemNum or nil, nil, true)
      local State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
      if TaskData.bClaimed == true and true == TaskData.bFinished then
        State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
      end
      _SP.UIManager.UIItemBPManager:SetItemSpecialState(RewardWidget, State)
      self.TaskRewardClickBinds = self.TaskRewardClickBinds or {}
      self.TaskRewardClickBinds[TaskIndex] = self.TaskRewardClickBinds[TaskIndex] or {}
      if self.TaskRewardClickBinds[TaskIndex] and self.TaskRewardClickBinds[TaskIndex][RewardIndex] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskRewardClickBinds[TaskIndex][RewardIndex])
        self.TaskRewardClickBinds[TaskIndex][RewardIndex] = nil
      end
      self.TaskRewardClickBinds[TaskIndex][RewardIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(RewardWidget.Btn_ClickArea.OnClicked, self, self._OnTaskRewardItemClick, TaskIndex, RewardIndex)
    end
  end
end

function c_UMG_RenoHB_Panel:OnTaskRewardEntryReleased(_DelegateID, RewardIndex, RewardWidget, TaskIndex)
  RewardIndex = RewardIndex + 1
  if self.TaskRewardClickBinds and self.TaskRewardClickBinds[TaskIndex] and self.TaskRewardClickBinds[TaskIndex][RewardIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TaskRewardClickBinds[TaskIndex][RewardIndex])
    self.TaskRewardClickBinds[TaskIndex][RewardIndex] = nil
  end
end

function c_UMG_RenoHB_Panel:_OnChapterTabClick(_DelegateID, ChapterTabIndex)
  if not self.HomesteadHandbookUISystem then
    _SP.Logger.Log("[HomesteadHandbookUI]c_UMG_RenoHB_Panel:_OnChapterTabClick HomesteadHandbookUISystem is invalid")
    return
  end
  if not ChapterTabIndex then
    _SP.Logger.Log("[HomesteadHandbookUI]c_UMG_RenoHB_Panel:_OnChapterTabClick ChapterTabIndex is invalid")
    return
  end
  local ChapterIDList = self.HomesteadHandbookUISystem:GetChapterIDList()
  if not ChapterIDList then
    _SP.Logger.Log("[HomesteadHandbookUI]c_UMG_RenoHB_Panel:_OnChapterTabClick ChapterIDList is invalid")
    return
  end
  if ChapterIDList[ChapterTabIndex] == self.DisplayingChapterID then
    return
  end
  local OldSelectIndex = self.HomesteadHandbookUISystem:GetCutChapterShowIndexById(self.DisplayingChapterID)
  local ChapterTab = self.WidgetBP and self.WidgetBP.ChapterTab
  local ChapterTabListView = ChapterTab and ChapterTab.List_Tab
  if ChapterTabListView and OldSelectIndex then
    local OldItemWidget = ChapterTabListView:GetEntryWidgetFromItem(OldSelectIndex - 1)
    if OldItemWidget then
      OldItemWidget:NativeSetSelect(false)
    end
  end
  self:_RefreshChapterInfoDisplay(ChapterIDList[ChapterTabIndex])
  local NewSelectIndex = self.HomesteadHandbookUISystem:GetCutChapterShowIndexById(self.DisplayingChapterID)
  if ChapterTabListView and NewSelectIndex then
    local NewItemWidget = ChapterTabListView:GetEntryWidgetFromItem(NewSelectIndex - 1)
    if NewItemWidget then
      NewItemWidget:NativeSetSelect(true)
      ChapterTabListView:BP_SetSelectedItem(NewSelectIndex - 1)
    end
  end
  if self.WidgetBP.Switch_In then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
  end
end

function c_UMG_RenoHB_Panel:_OnTaskClaimBtnClick(_DelegateID, TaskId)
  if TaskId and self.HomesteadHandbookUISystem then
    self.HomesteadHandbookUISystem:ClaimTaskReward(TaskId)
  end
end

function c_UMG_RenoHB_Panel:_OnChapterClaimBtnClick(_DelegateID)
  if self.DisplayingChapterID and self.HomesteadHandbookUISystem then
    self.HomesteadHandbookUISystem:ClaimChapterReward(self.DisplayingChapterID)
  end
end

function c_UMG_RenoHB_Panel:_OnTaskRewardItemClick(_DelegateID, TaskIndex, RewardIndex)
  local TaskData = self.DisplayingTaskDataList[TaskIndex]
  if not TaskData then
    _SP.Logger.Log("[HomesteadHandbookUI]c_UMG_RenoHB_Panel :_OnTaskRewardItemClick TaskData is nil! TaskIndex:", tostring(TaskIndex))
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("[HomesteadHandbookUI]c_UMG_RenoHB_Panel : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {}
  for i, v in ipairs(TaskData.Rewards or {}) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.item_id)
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = RewardIndex}
  PopupSystem:OnShowPropsTips(args, "UMG_RenoHB_Panel")
end

function c_UMG_RenoHB_Panel:_OnChapterRewardBtnClick(_, ChapterID, RewardIndex)
  local ChapterData = self.HomesteadHandbookUISystem:GetChapterDataById(ChapterID)
  if not ChapterData then
    _SP.Logger.Log("[HomesteadHandbookUI]c_UMG_RenoHB_Panel:_OnChapterRewardBtnClick ChapterData is nil! ChapterID:", tostring(ChapterID))
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("[HomesteadHandbookUI]c_UMG_RenoHB_Panel : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {}
  for i, v in ipairs(ChapterData.Rewards or {}) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.item_id)
  end
  local Args = {ItemListIds = ItemListIds, CurClickIndex = RewardIndex}
  PopupSystem:OnShowPropsTips(Args, "UMG_RenoHB_Panel")
end

function c_UMG_RenoHB_Panel:_RefreshChapterInfoDisplay(ChapterID)
  if not ChapterID or not self.HomesteadHandbookUISystem then
    _SP.Logger.Log("[HomesteadHandbookUI]c_UMG_RenoHB_Panel:_RefreshChapterInfoDisplay ChapterID or HomesteadHandbookUISystem is invalid")
    return
  end
  local ChapterData = self.HomesteadHandbookUISystem:GetChapterDataById(ChapterID)
  if not ChapterData then
    _SP.Logger.Log("[HomesteadHandbookUI]c_UMG_RenoHB_Panel:_RefreshChapterInfoDisplay ChapterData is invalid  ChapterID:", tostring(ChapterID))
    return
  end
  self.DisplayingChapterID = ChapterID
  self.DisplayingTaskDataList = self.HomesteadHandbookUISystem:GetSortedTaskDataList(ChapterID) or {}
  if self.HomesteadHandbookUISystem.GetChapterProgress then
    local CurPro, TotalPro = self.HomesteadHandbookUISystem:GetChapterProgress(ChapterID)
    local CurrentProText = string.format(CurProTextColorRichText, tostring(CurPro))
    local ProText = table.concat({
      CurrentProText,
      "/",
      tostring(TotalPro)
    })
    self:SetWidgetLuaBindingValue("Text_Num_Text", ProText)
  end
  if ChapterData.Rewards and "table" == type(ChapterData.Rewards) then
    self.WidgetBP.UniFallView_Reward:ClearItems()
    self.WidgetBP.UniFallView_Reward:BP_SetListItems(#ChapterData.Rewards)
  end
  if ChapterData.TaskIdList and "table" == type(ChapterData.TaskIdList) then
    self.WidgetBP.List_Task:ClearItems()
    self.WidgetBP.List_Task:BP_SetListItems(#ChapterData.TaskIdList)
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", ChapterData.ChapterName)
  local ClaimedPanelVis = UE.ESlateVisibility.Collapsed
  local InprocessPanelVis = UE.ESlateVisibility.Collapsed
  local ClaimBtnVisibly = UE.ESlateVisibility.Collapsed
  if ChapterData.bFinished then
    if ChapterData.bClaimed then
      ClaimedPanelVis = UE.ESlateVisibility.SelfHitTestInvisible
    else
      ClaimBtnVisibly = UE.ESlateVisibility.SelfHitTestInvisible
    end
  else
    InprocessPanelVis = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:SetWidgetLuaBindingValue("Claimed_Visibility", ClaimedPanelVis)
  self:SetWidgetLuaBindingValue("Inprocess_Visibility", InprocessPanelVis)
  self:SetWidgetLuaBindingValue("Btn_Claim_Visibility", ClaimBtnVisibly)
  if self.RedDotUIModule then
    if self.ChapterClaimRedDotBind then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ChapterClaimRedDotBind)
    end
    self.ChapterClaimRedDotBind = self.RedDotUIModule:RegisterRedDotWidget(ChapterRewardDotType, self.WidgetBP.Btn_Claim.UMG_Common_RedDot, ChapterData.ChapterId)
  end
end

function c_UMG_RenoHB_Panel:_InitTaskWidgetDisplay(TaskViewWidget)
  local BtnGetWidget = TaskViewWidget.Btn_Get
  if BtnGetWidget then
    BtnGetWidget.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1925100107))
    BtnGetWidget.Key_Console:WBPSetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(1000001001)))
  end
  if TaskViewWidget.InputPrompt then
    TaskViewWidget.InputPrompt:WBPSetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(1000001025)))
  end
end

function c_UMG_RenoHB_Panel:_RefreshChapterTabFinishStateDisplays(ChapterTabIndex, ChapterTabWidget)
  local ChapterTabListView = self.WidgetBP.ChapterTab.List_Tab
  if nil == ChapterTabWidget and ChapterTabListView then
    ChapterTabWidget = ChapterTabListView:GetEntryWidgetFromItem(ChapterTabIndex - 1)
  end
  if ChapterTabWidget and ChapterTabWidget.Slot_CornerTag and self.HomesteadHandbookUISystem then
    local IsShowComplete = self.HomesteadHandbookUISystem:CheckChapterAllTaskFinishedAndRewardClaimed(ChapterTabIndex)
    ChapterTabWidget.Slot_CornerTag:SetVisibility(IsShowComplete and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    ChapterTabWidget.Slot_CornerTag:SetActiveByTag("Complete")
  end
end

function c_UMG_RenoHB_Panel:_OnCloseGroupButtonClickedEvent()
  self:_TryExitFromUI()
end

function c_UMG_RenoHB_Panel:_TryExitFromUI()
  if self.HomesteadHandbookUISystem ~= nil then
    self.HomesteadHandbookUISystem:TryExitSystem()
  end
end

function c_UMG_RenoHB_Panel:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local LK = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local Device = _SP.GameSettingSystem:GetCurrentInputDevice()
  if Device == INPUT_DEVICE_PC and bIsTrigger and (UIInputEvent.InputLogicKey == LK.LK_Key_Q or UIInputEvent.InputLogicKey == LK.LK_Key_E) then
    if self.HomesteadHandbookUISystem then
      local ShowIndex = self.HomesteadHandbookUISystem:GetCutChapterShowIndexById(self.DisplayingChapterID)
      if ShowIndex then
        local ChapterTotalCount = #self.HomesteadHandbookUISystem:GetChapterIDList()
        if UIInputEvent.InputLogicKey == LK.LK_Key_Q then
          local TargetIndex = ShowIndex - 1
          TargetIndex = TargetIndex <= 0 and ChapterTotalCount or TargetIndex
          if TargetIndex ~= ShowIndex then
            self:_OnChapterTabClick(nil, TargetIndex)
            return true
          end
        elseif UIInputEvent.InputLogicKey == LK.LK_Key_E then
          local TargetIndex = ShowIndex + 1
          TargetIndex = TargetIndex >= ChapterTotalCount + 1 and 1 or TargetIndex
          if TargetIndex ~= ShowIndex then
            self:_OnChapterTabClick(nil, TargetIndex)
            return true
          end
        end
      end
    end
    return false
  end
  return false
end

function c_UMG_RenoHB_Panel:OnTaskClaimSuccess(ChangedTaskIdList, ChapterID)
  if self.HomesteadHandbookUISystem and ChapterID then
    local ChapterShowIndex = self.HomesteadHandbookUISystem:GetCutChapterShowIndexById(ChapterID)
    if ChapterShowIndex then
      self:_RefreshChapterTabFinishStateDisplays(ChapterShowIndex)
    end
  end
  if ChapterID == self.DisplayingChapterID then
    self:_RefreshChapterInfoDisplay(self.DisplayingChapterID)
  end
end

function c_UMG_RenoHB_Panel:OnHouseInteriorAllTaskInfoChanged()
  self:_RefreshChapterInfoDisplay(self.DisplayingChapterID)
end

function c_UMG_RenoHB_Panel:OnChapterClaimSuccess(ChapterID)
  if self.HomesteadHandbookUISystem then
    local ChapterShowIndex = self.HomesteadHandbookUISystem:GetCutChapterShowIndexById(ChapterID)
    if ChapterShowIndex then
      self:_RefreshChapterTabFinishStateDisplays(ChapterShowIndex)
    end
  end
  if not self.DisplayingChapterID or self.DisplayingChapterID ~= ChapterID then
    _SP.Logger.Log("[HomesteadHandbookUI]c_UMG_RenoHB_Panel:OnChapterClaimSuccess DisplayingChapterID ~= ChapterID")
    return
  end
  self:SetWidgetLuaBindingValue("Claimed_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Inprocess_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Claim_Visibility", UE.ESlateVisibility.Collapsed)
  local ChapterRewardList = self.WidgetBP.UniFallView_Reward
  if ChapterRewardList then
    local EntryIndexes = _SP.TypeConversion.toLuaTArray(ChapterRewardList:GetEntryIndexArray())
    for _, Index in ipairs(EntryIndexes) do
      local RewardWidget = ChapterRewardList:GetEntryWidgetFromItem(Index)
      if RewardWidget then
        _SP.UIManager.UIItemBPManager:SetItemSpecialState(RewardWidget, _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received)
      end
    end
  end
end

function c_UMG_RenoHB_Panel:GetFormattedTransText(TransID, ...)
  local SourceStr = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
  if type(SourceStr) ~= "string" then
    return tostring(TransID)
  end
  local Args = {
    ...
  }
  if 0 == #Args then
    return SourceStr
  end
  return (string.gsub(SourceStr, "{(%d+)}", function(Key)
    local Val = Args[tonumber(Key) + 1]
    return nil ~= Val and tostring(Val) or "{" .. Key .. "}"
  end))
end

return c_UMG_RenoHB_Panel
