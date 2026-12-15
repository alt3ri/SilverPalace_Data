local c_UMG_LetterUI_Favorability = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

local function UnRegisterCppDelegateHandleEntry(HandleEntry)
  if not HandleEntry then
    return
  end
  if type(HandleEntry) == "table" then
    if HandleEntry.Handle then
      HandleEntry = HandleEntry.Handle
    else
      for _, Handle in ipairs(HandleEntry) do
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
      end
      return
    end
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(HandleEntry)
end

local function GetRichTextTransData(LanguageID)
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(LanguageID)
  return _SP.RichTextUtil.TryRichTextConversation(Text)
end

c_UMG_LetterUI_Favorability.BgState = {
  WithButton = 0,
  Default = 1,
  ReplyOverlay = 2,
  ReplyItem = 3,
  ReplyText = 4
}
c_UMG_LetterUI_Favorability.FavorabilityButtonText = {
  Reply = 1980500010,
  Cancel = 1980500011,
  Confirm = 1980500012,
  Receive = 1980500013,
  Received = 1980500014
}
local ViewMode = {
  Detail = 1,
  RelatedList = 2,
  RewardList = 3,
  ReplyText = 4,
  ReplyNormalItem = 5,
  ReplyAffinityItem = 6,
  ReplyResult = 7
}
local ActionState = {
  Hidden = 1,
  ReplyEntry = 2,
  ReplyEditing = 3,
  RewardClaim = 4,
  RewardClaimed = 5
}

function c_UMG_LetterUI_Favorability:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_LetterUI_Title_Item_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Letter_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Letter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Letter_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Letter_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_LetterUI_Content_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LetterUI_Line_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LetterUI_Content_Item_1_CP_RewardInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_LetterUI_Content_Item_1_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_LetterUI_Content_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Reply_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HorizontalBox_RewardText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tex_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Empty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Back_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Back_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Back_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reply_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reply_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Reply_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Reply_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reply_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.LetterUISystem = self:GetSubModuleSystem("LetterUI")
  self.RelatedListState = {
    Data = {},
    EntryHandles = {},
    SourceLetterId = nil
  }
  self.ReplyOptionListState = {
    Data = {},
    EntryHandles = {}
  }
  self.SharedItemListState = {
    Data = {},
    ClickHandles = {},
    ReduceHandles = {},
    ShowHandles = {}
  }
  self.CommitItemListState = {
    Data = {},
    ClickHandles = {},
    ReduceHandles = {},
    ShowHandles = {}
  }
  self.ReplyEditorState = {
    SelectedReplyOptionIndex = nil,
    SelectedSourceItemIndex = nil,
    PreviousViewMode = nil
  }
  self.NormalReplySelection = {
    OptionIndex = nil,
    SelectedMap = {},
    OrderList = {}
  }
  self.AffinityReplySelection = {
    OptionIndex = nil,
    CountMap = {},
    OrderList = {}
  }
  self.ReplyRequest = {LetterId = nil, OptionId = nil}
  self.RewardRequest = {LetterId = nil}
  self.InputDeviceChangedHandle = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.LetterOpenRequestedOwner = nil
  self.LetterOpenRequestedCallback = nil
  self.bVisible = false
  self.CurrentViewMode = ViewMode.Detail
  self.DetailRenderVersion = 0
  self.RelatedListRenderVersion = 0
  local ReplyCommitItemUniFallView = self.WidgetBP.UMG_LetterUI_Content_Item_1.UniFallView_Item
  self.ReplyCommitItemInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(ReplyCommitItemUniFallView.BP_OnEntryInitialized, self, self.BindEvent_UMG_LetterUI_Content_Item_1_UniFallView_Item_BP_OnEntryInitialized)
  self.ReplyCommitItemReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(ReplyCommitItemUniFallView.BP_OnEntryReleased, self, self.BindEvent_UMG_LetterUI_Content_Item_1_UniFallView_Item_BP_OnEntryReleased)
end

function c_UMG_LetterUI_Favorability:OnUnInitialize()
  if self.ReplyCommitItemInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ReplyCommitItemInitHandle)
    self.ReplyCommitItemInitHandle = nil
  end
  if self.ReplyCommitItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ReplyCommitItemReleasedHandle)
    self.ReplyCommitItemReleasedHandle = nil
  end
  self:ResetDetailSession()
  self:ReleaseDetailResources()
end

function c_UMG_LetterUI_Favorability:OnShow()
  self:SetVisibility(self.bVisible == true)
  if self.InputDeviceChangedHandle == nil then
    self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  end
  self:SetLocalizedText()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_LetterUI_Favorability:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self:UpdateReplyItemInputPromptVisibility(false)
end

function c_UMG_LetterUI_Favorability:ReleaseDetailResources()
  self.LetterOpenRequestedOwner = nil
  self.LetterOpenRequestedCallback = nil
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_LetterUI_Favorability:ResetDetailSession()
  self.DetailRenderVersion = (self.DetailRenderVersion or 0) + 1
  self.RelatedListRenderVersion = (self.RelatedListRenderVersion or 0) + 1
  self:ClearRelatedWidgetHandles()
  self:ClearReplyPresentationState()
  self:ClearReplyCommitItemList()
  self:ClearReplyRequestContext()
  self.RewardRequest.LetterId = nil
  self.CurrentLetterTaskTarget = nil
  self:ApplyViewMode(ViewMode.Detail)
end

function c_UMG_LetterUI_Favorability:SetVisibility(bVisible)
  self.bVisible = true == bVisible
  local Vis = self.bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP:SetVisibility(Vis)
end

function c_UMG_LetterUI_Favorability:SetLetterOpenRequestedCallback(Owner, Callback)
  self.LetterOpenRequestedOwner = Owner
  self.LetterOpenRequestedCallback = Callback
end

function c_UMG_LetterUI_Favorability:ShowLetter(bPlayInAnimation)
  local LetterId = self.LetterUISystem.CurrentLetterId
  if not LetterId then
    return
  end
  local LetterModule = self:GetLetterModule()
  local Data = LetterModule and LetterModule:GetLetterDataByLetterId(LetterId) or nil
  if Data and Data.State == _SP.MsgEnum.EnmLetterState.ENM_LETTER_STATE_UNREAD then
    self.LetterUISystem:TrackDataReport_LetterUI_MainClick(LetterId, 1)
    LetterModule:RequestLetterRead(LetterId)
  end
  self:RefreshCurrentLetter(LetterId)
  self:ScrollContentToStart()
  if bPlayInAnimation then
    self.WidgetBP:StopAnimation(self.WidgetBP.Common_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
    local ContentItem = self.WidgetBP.UMG_LetterUI_Content_Item
    ContentItem:StopAnimation(ContentItem.Common_In)
    ContentItem:PlayAnimation(ContentItem.Common_In)
  end
end

function c_UMG_LetterUI_Favorability:HideLetter(bClearState)
  self:SetVisibility(false)
  if bClearState then
    self:ResetDetailSession()
  end
end

function c_UMG_LetterUI_Favorability:HandleDataChanged(DirtyLetterIds)
  local CurrentLetterId = self.LetterUISystem.CurrentLetterId
  if self.bVisible and CurrentLetterId and DirtyLetterIds and true == DirtyLetterIds[CurrentLetterId] then
    self:RefreshCurrentLetter(CurrentLetterId)
  end
  if self.RewardRequest.LetterId ~= nil and self.RewardRequest.LetterId then
    local Data = self.LetterUISystem.LetterModule:GetLetterDataByLetterId(self.RewardRequest.LetterId)
    if Data and true == Data.bRewarded then
      self.RewardRequest.LetterId = nil
      self:RefreshSubmitButtonState()
    end
  end
  if nil ~= self.ReplyRequest.LetterId and self.ReplyRequest.LetterId then
    local PendingLetterId = self.ReplyRequest.LetterId
    local Data = self.LetterUISystem.LetterModule:GetLetterDataByLetterId(PendingLetterId)
    if self:IsLetterReplied(Data) then
      local OptionId = Data.RepliedOptionId and Data.RepliedOptionId > 0 and Data.RepliedOptionId or self.ReplyRequest.OptionId
      if self.bVisible and self.LetterUISystem.CurrentLetterId == PendingLetterId then
        self:ShowReplyResultView(OptionId, true)
      end
      self:ClearReplyRequestContext()
    end
  end
end

function c_UMG_LetterUI_Favorability:OnInputDeviceChanged(_InputDeviceType)
  local bIsGamepad = 2 == _InputDeviceType
  self:UpdateReplyItemInputPromptVisibility(bIsGamepad)
end

function c_UMG_LetterUI_Favorability:SetLocalizedText()
  self:SetWidgetLuaBindingLocalizedText("Btn_Letter_UMG_InputPrompt_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("Btn_Back_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("Btn_Reply_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1980500003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Letter_Text_Info_Text", 1980500006)
  self:SetWidgetLuaBindingLocalizedText("Tex_Title_Text", 1980500008)
  self:SetWidgetLuaBindingLocalizedText("UMG_LetterUI_Content_Item_1_TextBlock_NoItemTips_Text", 1980500022)
  self:SetWidgetLuaBindingLocalizedText("Text_Empty_Text", 1980500015)
  self:UpdateReplyItemInputPromptVisibility(false)
end

function c_UMG_LetterUI_Favorability:GetLetterModule()
  if not self.LetterUISystem then
    return nil
  end
  if self.LetterUISystem.LetterModule then
    return self.LetterUISystem.LetterModule
  end
  local LetterModule = self:GetOtherSubModule("Letter")
  self.LetterUISystem.LetterModule = LetterModule
  return LetterModule
end

function c_UMG_LetterUI_Favorability:ResolveLetterDetailContext(LetterId)
  local LetterModule = self:GetLetterModule()
  local UIInfo = LetterModule and LetterModule:GetLetterUIInfoByLetterId(LetterId) or nil
  local Data = LetterModule and LetterModule:GetLetterDataByLetterId(LetterId) or nil
  if not UIInfo or not Data then
    return nil
  end
  local HasReplyMechanism = Data.bNeedReply == true or (UIInfo.ReplyOptionType or 0) > 0
  return {
    LetterId = LetterId,
    Data = Data,
    UIInfo = UIInfo,
    HasReplyMechanism = HasReplyMechanism,
    IsReplied = self:IsLetterReplied(Data),
    HasRewardList = self:ShouldShowLetterRewardList(Data, UIInfo),
    ReplyOptionList = LetterModule:GetLetterReplyOptionListByLetterId(LetterId) or {}
  }
end

function c_UMG_LetterUI_Favorability:RefreshCurrentLetter(LetterId)
  local Context = self:ResolveLetterDetailContext(LetterId)
  if not Context then
    return
  end
  self.DetailRenderVersion = (self.DetailRenderVersion or 0) + 1
  local DetailRenderVersion = self.DetailRenderVersion
  self:PrepareLetterDetailRefresh(LetterId, Context)
  self:RenderLetterDetailContent(LetterId, Context, DetailRenderVersion)
  self:RenderLetterTaskPanel(LetterId, Context, DetailRenderVersion)
  self:ApplyLetterDetailActionState(Context)
  self:RefreshRelatedLetterButtonVisibility(false, Context.LetterId, Context.UIInfo)
  self:RouteLetterDetailPresentation(Context)
  self:RefreshSubmitButtonState()
  if not Context.IsReplied then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  end
end

function c_UMG_LetterUI_Favorability:PrepareLetterDetailRefresh(LetterId, Context)
  self.RelatedListState.SourceLetterId = nil
  self.RelatedListRenderVersion = (self.RelatedListRenderVersion or 0) + 1
  local bKeepRewardList = Context.HasRewardList and self.CurrentViewMode == ViewMode.RewardList
  self:ClearRelatedWidgetHandles()
  if not bKeepRewardList then
    self:ClearReplyPresentationState()
  else
    self:ClearReplyOptionWidgetHandles()
    self.WidgetBP.UniFallView_1:ClearItems()
    self.ReplyEditorState.PreviousViewMode = nil
    self:UpdateReplyItemInputPromptVisibility(false)
  end
  self.ReplyOptionListState.Data = Context.ReplyOptionList
  if Context.HasRewardList and Context.Data.bRewarded == true and self.RewardRequest.LetterId == LetterId then
    self.RewardRequest.LetterId = nil
  end
end

function c_UMG_LetterUI_Favorability:RenderLetterDetailContent(LetterId, Context, DetailRenderVersion)
  local UIInfo = Context.UIInfo
  self.WidgetBinding.SW_Bg_ActiveWidgetIndex = Context.HasReplyMechanism and Context.IsReplied and c_UMG_LetterUI_Favorability.BgState.WithButton or c_UMG_LetterUI_Favorability.BgState.Default
  self:SetWidgetLuaBindingLocalizedText("Btn_Letter_Text_Info_Text", 1980500006)
  self.WidgetBinding.UMG_LetterUI_Title_Item_Text_Title_Text = GetRichTextTransData(UIInfo.Title)
  local SenderContentItem = self.WidgetBP.UMG_LetterUI_Content_Item
  SenderContentItem.Text_Content:SetText(GetRichTextTransData(UIInfo.Content))
  SenderContentItem.Text_Name:SetText(self:GetSenderText(UIInfo, "SenderName"))
  SenderContentItem.Text_Title:SetText(self:GetSenderText(UIInfo, "ReceiverName"))
  if UIInfo.SenderIcon and UIInfo.SenderIcon ~= "" then
    self.IconLoader:LoadIcon(UIInfo.SenderIcon, self, self.OnSenderIconLoaded, SenderContentItem.UMG_Letter_UI_Character_Head_Item.Img_Photo_Bg, {
      Type = "Detail",
      LetterId = LetterId,
      RenderVersion = DetailRenderVersion
    })
  end
end

function c_UMG_LetterUI_Favorability:RenderLetterTaskPanel(LetterId, Context, DetailRenderVersion)
  local TaskTabTaskInfo
  if Context.IsReplied then
    local OptionData = self:ResolveReplyOptionData(LetterId, Context.Data.RepliedOptionId or self.ReplyRequest.OptionId, Context.Data)
    local TaskType, TaskID = self:ResolveReplyTriggerTaskTarget(OptionData)
    if TaskType and TaskID then
      TaskTabTaskInfo = self.LetterUISystem:GetReplyTriggerTaskInfo(TaskType, TaskID)
    end
  end
  self:FillLetterTaskTabItem(self.WidgetBP.UMG_LetterUI_Content_Item.UMG_TaskTab_Item, TaskTabTaskInfo, LetterId, DetailRenderVersion)
end

function c_UMG_LetterUI_Favorability:ApplyLetterDetailActionState(Context)
  local Vis = UE.ESlateVisibility
  self.WidgetBinding.HorizontalBox_Btn_Visibility = (Context.HasReplyMechanism or Context.HasRewardList) and Vis.SelfHitTestInvisible or Vis.Collapsed
  if Context.HasReplyMechanism then
    if Context.IsReplied then
      self:ApplyBottomActionState(ActionState.Hidden)
    else
      self:ApplyBottomActionState(ActionState.ReplyEntry)
    end
  elseif Context.HasRewardList then
    self:ApplyBottomActionState(Context.Data.bRewarded == true and ActionState.RewardClaimed or ActionState.RewardClaim)
  else
    self:ApplyBottomActionState(ActionState.Hidden)
  end
end

function c_UMG_LetterUI_Favorability:RouteLetterDetailPresentation(Context)
  if Context.IsReplied then
    self:ShowReplyResultView(Context.Data.RepliedOptionId or self.ReplyRequest.OptionId, false, Context)
  elseif Context.HasRewardList then
    self:ShowLetterRewardList(Context.Data)
  else
    self:ApplyViewMode(ViewMode.Detail)
  end
end

function c_UMG_LetterUI_Favorability:ClearReplyPresentationState()
  self:ClearReplyOptionWidgetHandles()
  self.WidgetBP.UniFallView_1:ClearItems()
  self:ClearSharedItemList()
  self:ClearReplyItemSelectionState()
  self.ReplyEditorState.PreviousViewMode = nil
  self:UpdateReplyItemInputPromptVisibility(false)
end

function c_UMG_LetterUI_Favorability:RestoreDetailPresentation(Context)
  self:ClearReplyPresentationState()
  self:SetWidgetLuaBindingLocalizedText("Btn_Letter_Text_Info_Text", 1980500006)
  self.WidgetBinding.SW_Bg_ActiveWidgetIndex = Context.HasReplyMechanism and Context.IsReplied and c_UMG_LetterUI_Favorability.BgState.WithButton or c_UMG_LetterUI_Favorability.BgState.Default
  self:RefreshRelatedLetterButtonVisibility(false, Context.LetterId, Context.UIInfo)
  self:ApplyLetterDetailActionState(Context)
  self:ApplyViewMode(ViewMode.Detail)
  self:RefreshSubmitButtonState()
end

function c_UMG_LetterUI_Favorability:GetSenderText(UIInfo, NameField)
  local SenderTextId = UIInfo and NameField and UIInfo[NameField] or nil
  if not SenderTextId or "" == SenderTextId or 0 == tonumber(SenderTextId) then
    return ""
  end
  return GetRichTextTransData(SenderTextId)
end

function c_UMG_LetterUI_Favorability:IsLetterReplied(Data)
  if not Data then
    return false
  end
  local EnmLetterState = _SP.MsgEnum.EnmLetterState
  if Data.State == EnmLetterState.ENM_LETTER_STATE_REPLIED then
    return true
  end
  return (Data.RepliedOptionId or 0) > 0
end

function c_UMG_LetterUI_Favorability:ShouldShowLetterRewardList(Data, UIInfo)
  if not Data then
    return false
  end
  local HasReplyMechanism = Data.bNeedReply == true or UIInfo and (UIInfo.ReplyOptionType or 0) > 0
  if HasReplyMechanism then
    return false
  end
  for _, RewardData in pairs(Data.Rewards or {}) do
    if RewardData and RewardData.item_id then
      return true
    end
  end
  return false
end

function c_UMG_LetterUI_Favorability:ResolveReplyTriggerTaskTarget(OptionData)
  if not OptionData then
    return nil, nil
  end
  local LetterReplyTriggerType = _SP.DataManager.DataEnumTypeConfig.LetterReplyTriggerType
  if OptionData.ReplyTriggerEventType ~= LetterReplyTriggerType.Task then
    return nil, nil
  end
  local Param = OptionData.ReplyTriggerEventParam
  if type(Param) ~= "table" then
    return nil, nil
  end
  local TaskType = tonumber(Param[1])
  local TaskID = tonumber(Param[2])
  if TaskType and TaskID and TaskID > 0 then
    return TaskType, TaskID
  end
  return nil, nil
end

function c_UMG_LetterUI_Favorability:FillLetterTaskTabItem(TaskTabItem, TaskInfo, LetterId, DetailRenderVersion)
  self.CurrentLetterTaskTarget = nil
  if not TaskTabItem then
    return
  end
  local Hide = UE.ESlateVisibility.Collapsed
  TaskTabItem:SetVisibility(Hide)
  if TaskTabItem.Text_TaskName then
    TaskTabItem.Text_TaskName:SetText("")
  end
  if TaskTabItem.TextBlock_AreaName then
    TaskTabItem.TextBlock_AreaName:SetText("")
  end
  if TaskTabItem.TextBlock_Dis then
    TaskTabItem.TextBlock_Dis:SetText("")
  end
  if TaskTabItem.Img_Nav_Type then
    TaskTabItem.Img_Nav_Type:SetVisibility(Hide)
  end
  if TaskTabItem.Img_Tracking_Circle_W then
    TaskTabItem.Img_Tracking_Circle_W:SetVisibility(Hide)
  end
  if TaskTabItem.Img_Tracking_Circle_B then
    TaskTabItem.Img_Tracking_Circle_B:SetVisibility(Hide)
  end
  if TaskTabItem.Hover then
    TaskTabItem.Hover:SetVisibility(Hide)
  end
  if TaskTabItem.WS_TaskSelect then
    TaskTabItem.WS_TaskSelect:SetActiveWidgetIndex(0)
  end
  if TaskTabItem.Switcher_Icon then
    TaskTabItem.Switcher_Icon:SetActiveWidgetIndex(0)
  end
  if not TaskInfo then
    return
  end
  TaskTabItem:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if TaskTabItem.Text_TaskName then
    TaskTabItem.Text_TaskName:SetText(TaskInfo.TaskName or "")
  end
  if TaskTabItem.TextBlock_AreaName then
    TaskTabItem.TextBlock_AreaName:SetText(TaskInfo.AreaName or "")
  end
  if TaskTabItem.TextBlock_Dis then
    local DisString = self.LetterUISystem:GetReplyTriggerTaskDistance(TaskInfo.TaskType, TaskInfo.TaskID)
    if DisString then
      TaskTabItem.TextBlock_Dis:SetText(string.format("%dm", DisString))
    end
  end
  if TaskInfo.LeftDecorationPath and "" ~= TaskInfo.LeftDecorationPath then
    self.IconLoader:LoadIcon(TaskInfo.LeftDecorationPath, self, self.OnLetterTaskIconLoaded, TaskTabItem, "Img_Left_Type", LetterId, DetailRenderVersion)
  end
  if TaskInfo.TaskTypeIconPath and "" ~= TaskInfo.TaskTypeIconPath then
    self.IconLoader:LoadIcon(TaskInfo.TaskTypeIconPath, self, self.OnLetterTaskIconLoaded, TaskTabItem, "Img_Nav_Type", LetterId, DetailRenderVersion)
  end
  self.CurrentLetterTaskTarget = {
    TaskType = TaskInfo.TaskType,
    TaskID = TaskInfo.TaskID
  }
end

function c_UMG_LetterUI_Favorability:OnLetterTaskIconLoaded(IconObject, TaskTabItem, ImgWidgetName, LetterId, DetailRenderVersion)
  if not IconObject or self.LetterUISystem.CurrentLetterId ~= LetterId or self.DetailRenderVersion ~= DetailRenderVersion then
    return
  end
  if TaskTabItem and ImgWidgetName and TaskTabItem[ImgWidgetName] then
    TaskTabItem[ImgWidgetName]:SetBrushFromTexture(IconObject)
  end
end

function c_UMG_LetterUI_Favorability:ApplyBottomActionState(State)
  local Vis = UE.ESlateVisibility
  local BackVisibility = State == ActionState.ReplyEditing and Vis.SelfHitTestInvisible or Vis.Collapsed
  local ReplyVisibility = (State == ActionState.ReplyEntry or State == ActionState.ReplyEditing or State == ActionState.RewardClaim or State == ActionState.RewardClaimed) and Vis.SelfHitTestInvisible or Vis.Collapsed
  self.WidgetBinding.Btn_Back_Visibility = BackVisibility
  self.WidgetBinding.Btn_Reply_Visibility = ReplyVisibility
  if BackVisibility ~= Vis.Collapsed or ReplyVisibility ~= Vis.Collapsed then
    self.WidgetBinding.SW_Bg_ActiveWidgetIndex = c_UMG_LetterUI_Favorability.BgState.WithButton
  end
  if State == ActionState.ReplyEditing then
    self.WidgetBP.Btn_Back:WBPSetType_Static(2)
    self.WidgetBP.Btn_Reply:WBPSetType_Static(2)
    self:SetWidgetLuaBindingLocalizedText("Btn_Back_Text_Info_Text", c_UMG_LetterUI_Favorability.FavorabilityButtonText.Cancel)
    self:SetWidgetLuaBindingLocalizedText("Btn_Reply_Text_Info_Text", c_UMG_LetterUI_Favorability.FavorabilityButtonText.Confirm)
    self:SetWidgetLuaBindingLocalizedText("Btn_Reply_Key_Console_Txt_Key_Text", 1000001004)
  elseif State == ActionState.ReplyEntry then
    self.WidgetBP.Btn_Reply:WBPSetType_Static(3)
    self:SetWidgetLuaBindingLocalizedText("Btn_Reply_Text_Info_Text", c_UMG_LetterUI_Favorability.FavorabilityButtonText.Reply)
    self:SetWidgetLuaBindingLocalizedText("Btn_Reply_Key_Console_Txt_Key_Text", 1000001001)
  elseif State == ActionState.RewardClaim or State == ActionState.RewardClaimed then
    self.WidgetBP.Btn_Reply:WBPSetType_Static(3)
    self:SetWidgetLuaBindingLocalizedText("Btn_Reply_Text_Info_Text", State == ActionState.RewardClaimed and c_UMG_LetterUI_Favorability.FavorabilityButtonText.Received or c_UMG_LetterUI_Favorability.FavorabilityButtonText.Receive)
    self:SetWidgetLuaBindingLocalizedText("Btn_Reply_Key_Console_Txt_Key_Text", 1000001001)
  end
end

function c_UMG_LetterUI_Favorability:ApplyViewMode(Mode)
  local Vis = UE.ESlateVisibility
  local bRelatedListMode = Mode == ViewMode.RelatedList
  local bRewardListMode = Mode == ViewMode.RewardList
  local bTextReplyMode = Mode == ViewMode.ReplyText
  local bNormalItemReplyMode = Mode == ViewMode.ReplyNormalItem
  local bAffinityItemReplyMode = Mode == ViewMode.ReplyAffinityItem
  local bItemReplyMode = bNormalItemReplyMode or bAffinityItemReplyMode
  local bReplyResultMode = Mode == ViewMode.ReplyResult
  local bBottomButtonOnlyMode = Mode == ViewMode.Detail and self.WidgetBinding.HorizontalBox_Btn_Visibility == Vis.SelfHitTestInvisible and (self.WidgetBinding.Btn_Back_Visibility == Vis.SelfHitTestInvisible or self.WidgetBinding.Btn_Reply_Visibility == Vis.SelfHitTestInvisible)
  local bShowDetailContent = Mode == ViewMode.Detail or bRewardListMode or bReplyResultMode
  local bShowReplyContent = bTextReplyMode or bItemReplyMode or bReplyResultMode
  local RelatedListData = self.RelatedListState.Data or {}
  local SharedItemListData = self.SharedItemListState.Data or {}
  self.CurrentViewMode = Mode
  self.WidgetBinding.SW_Letter_ActiveWidgetIndex = bRelatedListMode and (#RelatedListData > 0 and 1 or 2) or 0
  self.WidgetBinding.UMG_LetterUI_Content_Item_Visibility = bShowDetailContent and Vis.SelfHitTestInvisible or Vis.Collapsed
  self.WidgetBinding.UMG_LetterUI_Content_Item_1_Visibility = bShowReplyContent and Vis.SelfHitTestInvisible or Vis.Collapsed
  self.WidgetBinding.UMG_LetterUI_Line_Item_Visibility = bReplyResultMode and Vis.SelfHitTestInvisible or Vis.Collapsed
  local TextReplyListVisibility = bTextReplyMode and Vis.SelfHitTestInvisible or Vis.Collapsed
  self.WidgetBP.UniFallView_1:SetVisibility(TextReplyListVisibility)
  local bShowSharedItemList = bRewardListMode or bItemReplyMode and self:HasAvailableItemReplySource(Mode, SharedItemListData)
  local SharedItemListVisibility = bShowSharedItemList and Vis.SelfHitTestInvisible or Vis.Collapsed
  self.WidgetBP.UniFallView_Item:SetVisibility(SharedItemListVisibility)
  if bTextReplyMode then
    self:SetReplyViewIndex(1, true)
    self.WidgetBinding.SW_Bg_ActiveWidgetIndex = c_UMG_LetterUI_Favorability.BgState.ReplyText
  elseif bItemReplyMode then
    self:SetReplyViewIndex(bShowSharedItemList and 2 or 3, true)
    self.WidgetBinding.SW_Bg_ActiveWidgetIndex = c_UMG_LetterUI_Favorability.BgState.ReplyItem
  elseif bRewardListMode then
    self:SetReplyViewIndex(2, false)
    self.WidgetBinding.SW_Bg_ActiveWidgetIndex = c_UMG_LetterUI_Favorability.BgState.ReplyItem
  elseif bReplyResultMode then
    self:SetReplyViewIndex(0, true)
    self.WidgetBinding.SW_Bg_ActiveWidgetIndex = c_UMG_LetterUI_Favorability.BgState.ReplyOverlay
  else
    self:SetReplyViewIndex(bBottomButtonOnlyMode and 4 or 0, false)
    if bRelatedListMode then
      self.WidgetBinding.SW_Bg_ActiveWidgetIndex = c_UMG_LetterUI_Favorability.BgState.Default
    end
  end
end

function c_UMG_LetterUI_Favorability:IsReplyEditorMode()
  return self.CurrentViewMode == ViewMode.ReplyText or self.CurrentViewMode == ViewMode.ReplyNormalItem or self.CurrentViewMode == ViewMode.ReplyAffinityItem
end

function c_UMG_LetterUI_Favorability:RefreshRelatedLetterButtonVisibility(bForceHide, LetterId, UIInfo)
  local Vis = UE.ESlateVisibility
  local Visibility = Vis.Collapsed
  LetterId = LetterId or self.LetterUISystem.CurrentLetterId
  if not bForceHide and LetterId then
    local LetterModule = self:GetLetterModule()
    local SameGroupMap = LetterModule and LetterModule:GetSameGroupLetterIdList(LetterId)
    UIInfo = UIInfo or LetterModule and LetterModule:GetLetterUIInfoByLetterId(LetterId) or nil
    local LetterCategory = _SP.DataManager.DataEnumTypeConfig.LetterCategory
    if UIInfo and LetterCategory and 0 ~= UIInfo.GroupId and SameGroupMap and next(SameGroupMap) then
      Visibility = Vis.SelfHitTestInvisible
    end
  end
  self.WidgetBinding.Btn_Letter_Visibility = Visibility
end

function c_UMG_LetterUI_Favorability:CanSubmitCurrentAction()
  local LetterModule = self:GetLetterModule()
  local CurrentLetterId = self.LetterUISystem.CurrentLetterId
  if self.CurrentViewMode == ViewMode.RewardList and CurrentLetterId then
    local Data = LetterModule and LetterModule:GetLetterDataByLetterId(CurrentLetterId) or nil
    return nil ~= Data and Data.bRewarded ~= true and self.RewardRequest.LetterId ~= CurrentLetterId
  end
  if self:IsReplyEditorMode() and CurrentLetterId then
    if not LetterModule then
      return false
    end
    local UIInfo = LetterModule:GetLetterUIInfoByLetterId(CurrentLetterId)
    if self:IsTextReplyMode(UIInfo) then
      return nil ~= self.ReplyEditorState.SelectedReplyOptionIndex
    end
    local _, _, bSelectionReady = self:BuildItemReplySelectionSnapshot(self.ReplyEditorState.SelectedReplyOptionIndex)
    return bSelectionReady
  end
  return true
end

function c_UMG_LetterUI_Favorability:RefreshSubmitButtonState()
  local bDisable = not self:CanSubmitCurrentAction()
  self.WidgetBinding.Btn_Reply_bDisable = bDisable
  self.WidgetBinding.Btn_Reply_Btn_ClickArea_bIsEnabled = not bDisable
end

function c_UMG_LetterUI_Favorability:SetReplyViewIndex(SWReplyIndex, bIsReplyState)
  local Vis = UE.ESlateVisibility
  local bShowRewardPreview = 2 == SWReplyIndex and true ~= bIsReplyState
  self.WidgetBinding.SW_Reply_ActiveWidgetIndex = SWReplyIndex
  self.WidgetBinding.HorizontalBox_RewardText_Visibility = bShowRewardPreview and Vis.SelfHitTestInvisible or Vis.Collapsed
end

function c_UMG_LetterUI_Favorability:ScrollContentToStart()
  local ScrollBox = self.WidgetBP.SPScrollBox_Content
  ScrollBox:EndInertialScrolling()
  ScrollBox:SetSPScrollOffset(0)
  ScrollBox:ScrollToStart()
end

function c_UMG_LetterUI_Favorability:ScrollContentToEnd()
  local ScrollBox = self.WidgetBP.SPScrollBox_Content
  ScrollBox:EndInertialScrolling()
  ScrollBox:ScrollToEnd()
end

function c_UMG_LetterUI_Favorability:ResolveReplyOptionData(LetterId, OptionId, LetterData)
  local LetterModule = self:GetLetterModule()
  local ResolvedOptionId = OptionId
  if (not ResolvedOptionId or ResolvedOptionId <= 0) and LetterId and LetterModule then
    local Data = LetterData or LetterModule:GetLetterDataByLetterId(LetterId)
    if Data and Data.RepliedOptionId and Data.RepliedOptionId > 0 then
      ResolvedOptionId = Data.RepliedOptionId
    end
  end
  if ResolvedOptionId and ResolvedOptionId > 0 and LetterModule then
    local DataByOptionId = LetterModule:GetLetterReplyOptionDataByOptionId(ResolvedOptionId)
    if DataByOptionId then
      return DataByOptionId, ResolvedOptionId
    end
  end
  for _, Candidate in ipairs(self.ReplyOptionListState.Data or {}) do
    if Candidate then
      return Candidate, Candidate.ReplyOptionId
    end
  end
  return nil, nil
end

function c_UMG_LetterUI_Favorability:OnSenderIconLoaded(Texture, ImgWidget, LoadContext)
  if not Texture or not ImgWidget then
    return
  end
  if LoadContext and LoadContext.Type == "Detail" then
    if self.LetterUISystem.CurrentLetterId ~= LoadContext.LetterId or self.DetailRenderVersion ~= LoadContext.RenderVersion then
      return
    end
  elseif LoadContext and LoadContext.Type == "RelatedEntry" then
    if self.RelatedListRenderVersion ~= LoadContext.RenderVersion or self.RelatedListState.SourceLetterId ~= LoadContext.SourceLetterId or self.RelatedListState.Data[LoadContext.ItemIndex] ~= LoadContext.LetterId then
      return
    end
    local ItemWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(LoadContext.ItemIndex - 1)
    if not ItemWidget then
      return
    end
    ImgWidget = ItemWidget.UMG_LetterUI_Head_Item.Img_Photo_Bg_3
  end
  ImgWidget:SetBrushFromTexture(Texture, false)
end

function c_UMG_LetterUI_Favorability:BindEvent_Btn_Back_ButtonClickedEvent()
  if self.CurrentViewMode == ViewMode.ReplyResult or self:IsReplyEditorMode() then
    self:RestoreCurrentLetterDetail()
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
end

function c_UMG_LetterUI_Favorability:BindEvent_Btn_Reply_ButtonClickedEvent()
  if self.CurrentViewMode == ViewMode.RewardList then
    self:RequestCurrentLetterReward()
  elseif self:IsReplyEditorMode() then
    self:SubmitReplyOption()
  else
    self:ShowReplyOptionsView()
  end
end

function c_UMG_LetterUI_Favorability:BindEvent_Btn_Letter_ButtonClickedEvent()
  local CurrentLetterPanelIndex = self.WidgetBinding.SW_Letter_ActiveWidgetIndex
  if (1 == CurrentLetterPanelIndex or 2 == CurrentLetterPanelIndex) and self.RelatedListState.SourceLetterId then
    local LetterId = self.RelatedListState.SourceLetterId
    self:RefreshCurrentLetter(LetterId)
    self:ScrollContentToStart()
    self:SetWidgetLuaBindingLocalizedText("Btn_Letter_Text_Info_Text", 1980500006)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_Letter_Text_Info_Text", 1980500007)
  self:ShowRelatedLetterList()
end

function c_UMG_LetterUI_Favorability:BindEvent_UMG_LetterUI_Content_Item_UMG_TaskTab_Item_Button_Click_OnClicked()
  local TaskTarget = self.CurrentLetterTaskTarget
  if not TaskTarget or not TaskTarget.TaskID then
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("TaskPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TaskID", TaskTarget.TaskID)
end

function c_UMG_LetterUI_Favorability:BindEvent_UMG_LetterUI_Content_Item_1_Button_InputPrompt_OnClicked()
  self:OnItemDetailPopupClicked(0, "CommitItemList", 1)
end

function c_UMG_LetterUI_Favorability:IsTextReplyMode(UIInfo)
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  if UIInfo and UIInfo.ReplyOptionType == LetterOptionType.Text then
    return true
  end
  return false
end

function c_UMG_LetterUI_Favorability:ResolveReplyEditorMode(UIInfo)
  if self:IsTextReplyMode(UIInfo) then
    return ViewMode.ReplyText
  end
  local Type = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  if UIInfo and UIInfo.ReplyOptionType == Type.AffinityItem then
    return ViewMode.ReplyAffinityItem
  end
  if self:GetFirstAffinityReplyOptionIndex() ~= nil then
    return ViewMode.ReplyAffinityItem
  end
  return ViewMode.ReplyNormalItem
end

function c_UMG_LetterUI_Favorability:HasAvailableItemReplySource(Mode, ItemList)
  ItemList = ItemList or self.SharedItemListState.Data or {}
  if Mode == ViewMode.ReplyAffinityItem then
    return self.AffinityReplySelection.OptionIndex ~= nil and #ItemList > 0
  end
  if Mode ~= ViewMode.ReplyNormalItem then
    return false
  end
  for _, EntryData in ipairs(ItemList) do
    if EntryData and not EntryData.bEmpty and EntryData.bCanSelect then
      return true
    end
  end
  return false
end

function c_UMG_LetterUI_Favorability:GetReplyOptionDataByIndex(ItemIndex)
  local OptionDataInList = ItemIndex and self.ReplyOptionListState.Data and self.ReplyOptionListState.Data[ItemIndex] or nil
  if not OptionDataInList then
    return nil
  end
  local ReplyOptionId = OptionDataInList.ReplyOptionId
  local LetterModule = self:GetLetterModule()
  return ReplyOptionId and LetterModule and LetterModule:GetLetterReplyOptionDataByOptionId(ReplyOptionId) or OptionDataInList
end

function c_UMG_LetterUI_Favorability:PlayReplyContentIn()
  local ReplyContentItem = self.WidgetBP.UMG_LetterUI_Content_Item_1
  if not ReplyContentItem or not ReplyContentItem.Common_In then
    return
  end
  ReplyContentItem:StopAnimation(ReplyContentItem.Common_In)
  ReplyContentItem:PlayAnimation(ReplyContentItem.Common_In)
end

function c_UMG_LetterUI_Favorability:PrepareReplyEditorView(UIInfo, EditorMode)
  local PreviousViewMode = self.CurrentViewMode
  self:ClearReplyPresentationState()
  self.ReplyEditorState.PreviousViewMode = PreviousViewMode
  self:RefreshRelatedLetterButtonVisibility(true)
  self:ClearReplyCommitItemList()
  local ReplyContentItem = self.WidgetBP.UMG_LetterUI_Content_Item_1
  self:RefreshReplyContentPlayerHeader(ReplyContentItem)
  if EditorMode == ViewMode.ReplyText then
    local TitleText = self:GetSenderText(UIInfo, "ReplyRecieverName")
    TitleText = "" == TitleText and self:GetSenderText(UIInfo, "SenderName") or TitleText
    ReplyContentItem.Text_Title:SetText(TitleText)
  else
    local ItemReplyTitle = GetRichTextTransData(1980500009)
    ReplyContentItem.Text_Title:SetText(ItemReplyTitle)
  end
end

function c_UMG_LetterUI_Favorability:EnterTextReplyMode()
  local Vis = UE.ESlateVisibility
  local ReplyContentItem = self.WidgetBP.UMG_LetterUI_Content_Item_1
  ReplyContentItem.Nothing:SetVisibility(Vis.SelfHitTestInvisible)
  ReplyContentItem.TextBlock_NoItemTips:SetVisibility(Vis.SelfHitTestInvisible)
  ReplyContentItem.RetainerBox_Information:SetVisibility(Vis.Collapsed)
  ReplyContentItem.UniFallView_Item:SetVisibility(Vis.Collapsed)
  ReplyContentItem.UMG_LetterUI_Favorability_Item:SetVisibility(Vis.Collapsed)
  local DataLen = #self.ReplyOptionListState.Data
  if DataLen > 0 then
    self.WidgetBP.UniFallView_1:BP_ResetItems(DataLen)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 3, true)
end

function c_UMG_LetterUI_Favorability:EnterNormalItemReplyMode()
  local ReplyOptionItemList = self:BuildReplyOptionItemList()
  local ReplyOptionIndex = self:GetFirstNormalReplyOptionIndex(ReplyOptionItemList)
  self:EnterItemReplyMode(ViewMode.ReplyNormalItem, ReplyOptionIndex, ReplyOptionItemList)
end

function c_UMG_LetterUI_Favorability:EnterAffinityItemReplyMode()
  self.AffinityReplySelection.OptionIndex = self:GetFirstAffinityReplyOptionIndex()
  self.ReplyEditorState.SelectedReplyOptionIndex = nil
  self.ReplyEditorState.SelectedSourceItemIndex = nil
  local ReplyOptionItemList = self:BuildAffinityReplyOptionItemList()
  self:EnterItemReplyMode(ViewMode.ReplyAffinityItem, self.AffinityReplySelection.OptionIndex, ReplyOptionItemList)
end

function c_UMG_LetterUI_Favorability:EnterItemReplyMode(Mode, ReplyOptionIndex, ReplyOptionItemList)
  self:InitReplyCommitEmptyState((self:BuildItemReplySelectionSnapshot(ReplyOptionIndex, ReplyOptionItemList, nil, Mode)))
  if not self:HasAvailableItemReplySource(Mode, ReplyOptionItemList) then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 5, true)
    return
  end
  local UniFallView = self.WidgetBP.UniFallView_Item
  if not UniFallView then
    return
  end
  self:UpdateItemList(self.SharedItemListState, UniFallView, ReplyOptionItemList, self.RefreshFavorabilityItemWidget, false)
end

function c_UMG_LetterUI_Favorability:ShowReplyOptionsView()
  local CurrentLetterId = self.LetterUISystem.CurrentLetterId
  if not CurrentLetterId then
    return
  end
  local Data = self.LetterUISystem.LetterModule:GetLetterDataByLetterId(CurrentLetterId)
  local UIInfo = self.LetterUISystem.LetterModule:GetLetterUIInfoByLetterId(CurrentLetterId)
  local HasReplyMechanism = Data and Data.bNeedReply == true or UIInfo and (UIInfo.ReplyOptionType or 0) > 0
  if not HasReplyMechanism or self:IsLetterReplied(Data) then
    return
  end
  local EditorMode = self:ResolveReplyEditorMode(UIInfo)
  self:PrepareReplyEditorView(UIInfo, EditorMode)
  if EditorMode == ViewMode.ReplyText then
    self:EnterTextReplyMode()
  elseif EditorMode == ViewMode.ReplyAffinityItem then
    self:EnterAffinityItemReplyMode()
  else
    self:EnterNormalItemReplyMode()
  end
  self:ApplyBottomActionState(ActionState.ReplyEditing)
  self:ApplyViewMode(EditorMode)
  self:PlayReplyContentIn()
  self:RefreshSubmitButtonState()
end

function c_UMG_LetterUI_Favorability:RestoreCurrentLetterDetail()
  local CurrentLetterId = self.LetterUISystem.CurrentLetterId
  local Context = CurrentLetterId and self:ResolveLetterDetailContext(CurrentLetterId) or nil
  if Context then
    self:RestoreDetailPresentation(Context)
  end
end

function c_UMG_LetterUI_Favorability:ShowReplyResultView(ReplyOptionId, bScrollToEnd, DetailContext)
  local CurrentLetterId = self.LetterUISystem.CurrentLetterId
  if not CurrentLetterId then
    return
  end
  local Data = DetailContext and DetailContext.Data or self.LetterUISystem.LetterModule:GetLetterDataByLetterId(CurrentLetterId)
  if not self:IsLetterReplied(Data) then
    return
  end
  local OptionData, ConfirmedOptionId = self:ResolveReplyOptionData(CurrentLetterId, ReplyOptionId, Data)
  if not OptionData then
    return
  end
  self:FillReplyContentItem(OptionData, true)
  if not DetailContext then
    self:ClearReplyPresentationState()
  end
  self:ApplyViewMode(ViewMode.ReplyResult)
  self:ApplyBottomActionState(ActionState.Hidden)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  self:UpdateReplyItemInputPromptVisibility()
  self:PlayReplyContentIn()
  if bScrollToEnd then
    self:ScrollContentToEnd()
  end
end

function c_UMG_LetterUI_Favorability:FillReplyContentItem(OptionData, bConfirmedReply)
  local ReplyContentItem = self.WidgetBP.UMG_LetterUI_Content_Item_1
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  local LetterReplyTriggerType = _SP.DataManager.DataEnumTypeConfig.LetterReplyTriggerType
  local bAffinityTrigger = tonumber(OptionData.ReplyTriggerEventType) == LetterReplyTriggerType.Affinity
  local LetterModule = self:GetLetterModule()
  local UIInfo = LetterModule and LetterModule:GetLetterUIInfoByLetterId(self.LetterUISystem.CurrentLetterId) or nil
  self:RefreshReplyContentPlayerHeader(ReplyContentItem)
  local TitleText = self:GetSenderText(UIInfo, "ReplyRecieverName")
  TitleText = "" == TitleText and self:GetSenderText(UIInfo, "SenderName") or TitleText
  ReplyContentItem.Text_Title:SetText(TitleText)
  ReplyContentItem.Tex_Content:SetText(GetRichTextTransData(OptionData.Content))
  local PlayerHeadTexture = self.LetterUISystem:GetPlayerHeadTexture()
  if PlayerHeadTexture and OptionData.ReplyOptionType ~= LetterOptionType.AffinityItem and not bAffinityTrigger then
    ReplyContentItem.UMG_LetterUI_Favorability_Item.Img_OwnerHead:SetBrushFromTexture(PlayerHeadTexture, false)
  end
  local Show = UE.ESlateVisibility.SelfHitTestInvisible
  local Hide = UE.ESlateVisibility.Collapsed
  local bItemLikeReply = self:IsItemLikeReplyOption(OptionData)
  local bShowAffinityReplyGain = bConfirmedReply and bAffinityTrigger
  if bItemLikeReply and OptionData.ReplyOptionType == LetterOptionType.Text then
    _SP.Logger.LogWarn("c_UMG_LetterUI_Favorability:FillReplyContentItem reply option type mismatched with commit item. LetterId:%s ReplyOptionId:%s", tostring(self.LetterUISystem.CurrentLetterId), tostring(OptionData.ReplyOptionId))
  end
  ReplyContentItem.Nothing:SetVisibility(Hide)
  ReplyContentItem.UniFallView_Item:SetVisibility(Hide)
  ReplyContentItem.RetainerBox_Information:SetVisibility(Hide)
  ReplyContentItem.TextBlock_NoItemTips:SetVisibility(Hide)
  ReplyContentItem.UMG_LetterUI_Favorability_Item:SetVisibility(Hide)
  if not bItemLikeReply and OptionData.ReplyOptionType == LetterOptionType.Text then
    self:ClearReplyCommitItemList()
    ReplyContentItem.RetainerBox_Information:SetVisibility(Show)
    if bShowAffinityReplyGain then
      self:RefreshTextAffinityReplyGainDisplay(ReplyContentItem, OptionData)
    end
    return 1
  elseif bItemLikeReply then
    local CommitItemList, bCanReply, bHasPreviewCommit = self:BuildReplyCommitPreviewList(OptionData, bConfirmedReply)
    ReplyContentItem.UniFallView_Item:SetVisibility(Show)
    local bInitializedCommitList = self:UpdateItemList(self.CommitItemListState, ReplyContentItem.UniFallView_Item, CommitItemList, self.RefreshReplyCommitItemWidget)
    if not bInitializedCommitList then
      ReplyContentItem.UniFallView_Item:SetVisibility(Hide)
    end
    local bAffinityConfirmed = OptionData.ReplyOptionType == LetterOptionType.AffinityItem and bShowAffinityReplyGain
    if bAffinityConfirmed then
      self:RefreshAffinityReplyGainDisplay(ReplyContentItem, OptionData, CommitItemList)
    end
    if bInitializedCommitList and (bCanReply or bHasPreviewCommit or bConfirmedReply) then
      return 2
    end
    ReplyContentItem.TextBlock_NoItemTips:SetVisibility(Show)
    return 4
  else
    ReplyContentItem.RetainerBox_Information:SetVisibility(Show)
    return 1
  end
end

function c_UMG_LetterUI_Favorability:RefreshReplyContentPlayerHeader(ReplyContentItem)
  if not ReplyContentItem then
    return
  end
  local PlayerName = self.LetterUISystem:GetPlayerName()
  ReplyContentItem.Text_Name1:SetText(PlayerName)
  local PlayerHeadTexture = self.LetterUISystem:GetPlayerHeadTexture()
  if PlayerHeadTexture then
    ReplyContentItem.UMG_Letter_UI_Character_Head_Item_1.Img_Photo_Bg:SetBrushFromTexture(PlayerHeadTexture, false)
  end
end

function c_UMG_LetterUI_Favorability:OnReplyOptionClicked(_DelegateID, ItemIndex)
  if not (self.ReplyRequest.LetterId == nil and self.LetterUISystem.CurrentLetterId) or not self:IsReplyEditorMode() then
    return
  end
  if self.ReplyEditorState.SelectedReplyOptionIndex == ItemIndex then
    return
  end
  local PreviewOptionData = self:GetReplyOptionDataByIndex(ItemIndex)
  if not PreviewOptionData then
    return
  end
  local WidgetBP = self.WidgetBP
  local UniFallView = WidgetBP.UniFallView_1
  if not UniFallView or not UniFallView:IsValid() then
    return
  end
  local Vis = UE.ESlateVisibility
  if self.ReplyEditorState.SelectedReplyOptionIndex and self.ReplyEditorState.SelectedReplyOptionIndex ~= ItemIndex then
    local OldWidget = UniFallView:GetEntryWidgetFromItem(self.ReplyEditorState.SelectedReplyOptionIndex - 1)
    if OldWidget and OldWidget.Img_Select then
      OldWidget.Img_Select:SetVisibility(Vis.Collapsed)
    end
  end
  local NewWidget = UniFallView:GetEntryWidgetFromItem(ItemIndex - 1)
  if NewWidget and NewWidget.Img_Select then
    NewWidget.Img_Select:SetVisibility(Vis.SelfHitTestInvisible)
  end
  UniFallView:BP_SetSelectedItem(ItemIndex - 1)
  self.ReplyEditorState.SelectedReplyOptionIndex = ItemIndex
  self:SetReplyViewIndex(self:FillReplyContentItem(PreviewOptionData, false), true)
  self:PlayReplyContentIn()
  self:RefreshSubmitButtonState()
end

function c_UMG_LetterUI_Favorability:ClearReplyOptionWidgetHandle(ItemIndex)
  local Handle = self.ReplyOptionListState.EntryHandles and self.ReplyOptionListState.EntryHandles[ItemIndex] or nil
  if Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  if self.ReplyOptionListState.EntryHandles then
    self.ReplyOptionListState.EntryHandles[ItemIndex] = nil
  end
end

function c_UMG_LetterUI_Favorability:ClearReplyOptionWidgetHandles()
  for ItemIndex, _ in pairs(self.ReplyOptionListState.EntryHandles or {}) do
    self:ClearReplyOptionWidgetHandle(ItemIndex)
  end
end

function c_UMG_LetterUI_Favorability:BindEvent_UniFallView_1_BP_OnEntryInitialized(Index, Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  local OptionData = self.ReplyOptionListState.Data[ItemIndex]
  if not OptionData then
    return
  end
  Widget.Text_Content:SetText(GetRichTextTransData(OptionData.Title))
  if Widget.Img_Select then
    local SelectVis = self.ReplyEditorState.SelectedReplyOptionIndex == ItemIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    Widget.Img_Select:SetVisibility(SelectVis)
  end
  self:ClearReplyOptionWidgetHandle(ItemIndex)
  local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnReplyOptionClicked, ItemIndex)
  self.ReplyOptionListState.EntryHandles[ItemIndex] = Handle
end

function c_UMG_LetterUI_Favorability:BindEvent_UniFallView_1_BP_OnEntryReleased(Index, Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  self:ClearReplyOptionWidgetHandle(ItemIndex)
end

function c_UMG_LetterUI_Favorability:BindEvent_UniFallView_Item_BP_OnEntryInitialized(Index, Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  self:RefreshFavorabilityItemWidget(Widget, ItemIndex, self.CurrentViewMode == ViewMode.RewardList)
end

function c_UMG_LetterUI_Favorability:RefreshFavorabilityItemWidget(Widget, ItemIndex, bRewardMode)
  if not Widget then
    return
  end
  local EntryData, bHasItem = self:RefreshItemWidget(self.SharedItemListState, Widget, ItemIndex, false)
  if bRewardMode then
    local State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
    if bHasItem and EntryData.bRewarded == true then
      State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
    end
    _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, State)
    if Widget.WBPSetSelect then
      Widget:WBPSetSelect(false)
    end
    if Widget.Slot_Reduce then
      Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:BindItemDetailClick(self.SharedItemListState, "SharedItemList", Widget, ItemIndex, bHasItem)
    return
  end
  local bCanClick = bHasItem and (true == EntryData.bAffinityReply or EntryData.bCanSelect ~= false)
  if Widget.Btn_ClickArea then
    Widget.Btn_ClickArea:SetIsEnabled(bCanClick)
  end
  if not EntryData then
    if Widget.WBPSetSelect then
      Widget:WBPSetSelect(false)
    end
    return
  end
  self:RefreshReplyOptionItemWidgetState(Widget, ItemIndex)
  if Widget.Btn_ClickArea and bCanClick then
    local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.SelectReplyOptionItemByIndex, ItemIndex)
    self.SharedItemListState.ClickHandles[ItemIndex] = Handle
  end
end

function c_UMG_LetterUI_Favorability:BindEvent_UniFallView_Item_BP_OnEntryReleased(Index, _Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  self:ClearItemClickHandle(self.SharedItemListState, ItemIndex)
  self:ClearItemReduceHandle(self.SharedItemListState, ItemIndex)
  self:ClearItemShowHandle(self.SharedItemListState, ItemIndex)
end

function c_UMG_LetterUI_Favorability:BuildLetterRewardItemList(Data)
  local ResultList = {}
  local bRewarded = Data and Data.bRewarded == true
  for _, RewardData in pairs(Data and Data.Rewards or {}) do
    local ItemId = RewardData and tonumber(RewardData.item_id) or nil
    local Count = RewardData and tonumber(RewardData.count) or 1
    if ItemId then
      ResultList[#ResultList + 1] = {
        ItemID = ItemId,
        Count = Count,
        DisplayText = tostring(Count),
        bRewarded = bRewarded
      }
    end
  end
  return ResultList
end

function c_UMG_LetterUI_Favorability:ShowLetterRewardList(Data)
  local UniFallView = self.WidgetBP.UniFallView_Item
  if not UniFallView then
    return
  end
  self:ApplyViewMode(ViewMode.RewardList)
  self:UpdateItemList(self.SharedItemListState, UniFallView, self:BuildLetterRewardItemList(Data), self.RefreshFavorabilityItemWidget, true)
  self:UpdateReplyItemInputPromptVisibility(false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_LetterUI_Content_Item_1, 1, false)
end

function c_UMG_LetterUI_Favorability:ClearItemShowHandle(ListState, ItemIndex)
  local Handle = ListState.ShowHandles[ItemIndex]
  if Handle then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  ListState.ShowHandles[ItemIndex] = nil
end

function c_UMG_LetterUI_Favorability:ClearItemClickHandle(ListState, ItemIndex)
  UnRegisterCppDelegateHandleEntry(ListState.ClickHandles[ItemIndex])
  ListState.ClickHandles[ItemIndex] = nil
end

function c_UMG_LetterUI_Favorability:ClearItemReduceHandle(ListState, ItemIndex)
  UnRegisterCppDelegateHandleEntry(ListState.ReduceHandles[ItemIndex])
  ListState.ReduceHandles[ItemIndex] = nil
end

function c_UMG_LetterUI_Favorability:ClearItemEntryResources(ListState)
  for ItemIndex in pairs(ListState.ClickHandles or {}) do
    self:ClearItemClickHandle(ListState, ItemIndex)
  end
  for ItemIndex in pairs(ListState.ReduceHandles or {}) do
    self:ClearItemReduceHandle(ListState, ItemIndex)
  end
  for ItemIndex in pairs(ListState.ShowHandles or {}) do
    self:ClearItemShowHandle(ListState, ItemIndex)
  end
end

function c_UMG_LetterUI_Favorability:BindItemDetailClick(ListState, EntryListName, Widget, ItemIndex, bCanClick)
  self:ClearItemClickHandle(ListState, ItemIndex)
  if Widget and Widget.Btn_ClickArea then
    Widget.Btn_ClickArea:SetIsEnabled(bCanClick)
  end
  local ClickDelegate = Widget and Widget.ButtonClickedEvent or Widget and Widget.Btn_ClickArea and Widget.Btn_ClickArea.OnClicked or nil
  if bCanClick and ClickDelegate then
    ListState.ClickHandles[ItemIndex] = {
      Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickDelegate, self, self.OnItemDetailPopupClicked, EntryListName, ItemIndex)
    }
  end
end

function c_UMG_LetterUI_Favorability:RegisterItemReduceHandles(ListState, Widget, ItemIndex, bCanReduce, bSourceItemList)
  self:ClearItemReduceHandle(ListState, ItemIndex)
  if not (Widget and Widget.Slot_Reduce) or not bCanReduce then
    return
  end
  Widget.Slot_Reduce:SetActiveByTag("Reduce")
  local Handles = {}
  if Widget.Slot_Reduce_Btn_ClickArea then
    Handles[#Handles + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slot_Reduce_Btn_ClickArea.OnClicked, self, self.OnReplyItemReduceClicked, ItemIndex, bSourceItemList)
  end
  local ReduceItemWidget = Widget.Slot_Reduce:GetActiveChildWidget()
  if ReduceItemWidget and ReduceItemWidget.UMG_Common_Btn_Reduce then
    Handles[#Handles + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ReduceItemWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnReplyItemReduceClicked, ItemIndex, bSourceItemList)
  end
  if #Handles > 0 then
    ListState.ReduceHandles[ItemIndex] = Handles
  end
end

function c_UMG_LetterUI_Favorability:RefreshItemWidget(ListState, Widget, ItemIndex, bRequireItemInfo)
  local EntryData = ListState.Data[ItemIndex]
  self:ClearItemClickHandle(ListState, ItemIndex)
  self:ClearItemReduceHandle(ListState, ItemIndex)
  self:ClearItemShowHandle(ListState, ItemIndex)
  local bHasItem = nil ~= EntryData and EntryData.bEmpty ~= true and nil ~= EntryData.ItemID
  if bHasItem and bRequireItemInfo then
    local PlayerDetailModule = self.LetterUISystem and self.LetterUISystem.PlayerDetailModule or nil
    bHasItem = PlayerDetailModule and nil ~= PlayerDetailModule:GetOtherSubModule("ItemTableReader"):GetItemInfoById(EntryData.ItemID)
  end
  if bHasItem then
    ListState.ShowHandles[ItemIndex] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, EntryData.ItemID, EntryData.DisplayText, nil, true)
  elseif not bRequireItemInfo or EntryData and EntryData.bEmpty == true then
    ListState.ShowHandles[ItemIndex] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, -1)
  end
  return EntryData, bHasItem
end

function c_UMG_LetterUI_Favorability:UpdateItemList(ListState, UniFallView, ItemList, RefreshCallback, RefreshArg)
  local NewItemList = ItemList or {}
  local DataLen = #NewItemList
  local bRefreshExisting = DataLen > 0 and UniFallView:GetEntryListNum() == DataLen
  self:ClearItemEntryResources(ListState)
  ListState.Data = NewItemList
  if 0 == DataLen then
    UniFallView:ClearItems()
    return false
  end
  if bRefreshExisting then
    for ItemIndex = 1, DataLen do
      local Widget = UniFallView:GetEntryWidgetFromItem(ItemIndex - 1)
      if Widget then
        RefreshCallback(self, Widget, ItemIndex, RefreshArg)
      end
    end
  else
    UniFallView:BP_ResetItems(DataLen)
  end
  return true
end

function c_UMG_LetterUI_Favorability:ShowItemDetailPopupByEntryList(EntryList, SourceItemIndex)
  local ClickIndex
  local ItemListIds = {}
  for ItemIndex, EntryData in ipairs(EntryList or {}) do
    if EntryData and EntryData.ItemID and EntryData.bEmpty ~= true then
      ItemListIds[#ItemListIds + 1] = tonumber(EntryData.ItemID)
      if ItemIndex == SourceItemIndex then
        ClickIndex = #ItemListIds
      end
    end
  end
  if #ItemListIds <= 0 or not ClickIndex then
    return
  end
  local PopupSM = self:GetOtherSubModule("Popup")
  if not PopupSM then
    _SP.Logger.LogWarn("c_UMG_LetterUI_Favorability:ShowItemDetailPopupByEntryList Popup is nil")
    return
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = ClickIndex}
  PopupSM:OnShowPropsTips(args, "LetterUI")
end

function c_UMG_LetterUI_Favorability:OnItemDetailPopupClicked(_DelegateID, EntryListName, ItemIndex)
  if not (self.bVisible and EntryListName) or not ItemIndex then
    return
  end
  local EntryList
  if "SharedItemList" == EntryListName then
    if self.CurrentViewMode ~= ViewMode.RewardList then
      return
    end
    self.WidgetBP.UniFallView_Item:BP_SetSelectedItem(ItemIndex - 1)
    EntryList = self.SharedItemListState.Data
  elseif "CommitItemList" == EntryListName then
    self.WidgetBP.UMG_LetterUI_Content_Item_1.UniFallView_Item:BP_SetSelectedItem(ItemIndex - 1)
    EntryList = self.CommitItemListState.Data
  end
  if EntryList then
    self:ShowItemDetailPopupByEntryList(EntryList, ItemIndex)
  end
end

function c_UMG_LetterUI_Favorability:ClearSharedItemList()
  self:ClearItemEntryResources(self.SharedItemListState)
  local FavorabilityWidget = self.WidgetBP
  local UniFallView = FavorabilityWidget.UniFallView_Item
  if UniFallView then
    UniFallView:ClearItems()
  end
  self.SharedItemListState.Data = {}
end

function c_UMG_LetterUI_Favorability:RequestCurrentLetterReward()
  local LetterId = self.LetterUISystem.CurrentLetterId
  if self.RewardRequest.LetterId ~= nil or not LetterId then
    return
  end
  local Data = self.LetterUISystem.LetterModule:GetLetterDataByLetterId(LetterId)
  local UIInfo = self.LetterUISystem.LetterModule:GetLetterUIInfoByLetterId(LetterId)
  if not self:ShouldShowLetterRewardList(Data, UIInfo) or Data and Data.bRewarded == true then
    self:RefreshSubmitButtonState()
    return
  end
  self.RewardRequest.LetterId = LetterId
  self:RefreshSubmitButtonState()
  self.LetterUISystem:TrackDataReport_LetterUI_MainClick(LetterId, 4)
  self.LetterUISystem.LetterModule:RequestLetterGetReward(LetterId)
end

function c_UMG_LetterUI_Favorability:GetNormalizedReplyCommitItemList(OptionData)
  local ResultList = {}
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  if OptionData and OptionData.ReplyOptionType == LetterOptionType.AffinityItem then
    return ResultList
  end
  local SeenMap = {}
  
  local function AddEntry(ItemId, Count)
    if ItemId and Count and Count > 0 and not SeenMap[ItemId] then
      SeenMap[ItemId] = true
      ResultList[#ResultList + 1] = {ItemID = ItemId, NeedCount = Count}
    end
  end
  
  local CommitItemStr = OptionData and OptionData.CommitItemStr or nil
  local ConfigList = type(CommitItemStr) == "string" and "" ~= CommitItemStr and _SP.SPUtil.split(CommitItemStr, ",") or {}
  for _, Config in ipairs(ConfigList or {}) do
    local ItemCountSplitArray = _SP.SPUtil.split(Config or "", "=")
    AddEntry(tonumber(ItemCountSplitArray[1]), tonumber(ItemCountSplitArray[2]))
  end
  if #ResultList > 0 then
    return ResultList
  end
  local SortedItemIdList = {}
  for ItemId, Count in pairs(OptionData and OptionData.CommitItem or {}) do
    if ItemId and Count and Count > 0 then
      SortedItemIdList[#SortedItemIdList + 1] = ItemId
    end
  end
  table.sort(SortedItemIdList)
  for _, ItemId in ipairs(SortedItemIdList) do
    AddEntry(ItemId, OptionData.CommitItem[ItemId])
  end
  return ResultList
end

function c_UMG_LetterUI_Favorability:BuildReplyOptionItemList()
  local ResultList = {}
  local LetterModule = self:GetLetterModule()
  local PlayerDetailModule = self.LetterUISystem and self.LetterUISystem.PlayerDetailModule or nil
  for ReplyOptionIndex, OptionDataInList in ipairs(self.ReplyOptionListState.Data or {}) do
    local ReplyOptionId = OptionDataInList.ReplyOptionId
    local OptionData = LetterModule and LetterModule:GetLetterReplyOptionDataByOptionId(ReplyOptionId) or OptionDataInList
    local CommitItemEntryList = self:GetNormalizedReplyCommitItemList(OptionData)
    local bCanReply = #CommitItemEntryList > 0
    local OptionEntryList = {}
    for CommitItemIndex, CommitItemEntry in ipairs(CommitItemEntryList) do
      local ItemId = CommitItemEntry and CommitItemEntry.ItemID or nil
      local NeedCount = CommitItemEntry and CommitItemEntry.NeedCount or nil
      local OwnCount = ItemId and PlayerDetailModule and (PlayerDetailModule:GetItemCount(ItemId) or 0) or 0
      bCanReply = bCanReply and OwnCount >= (NeedCount or 0)
      OptionEntryList[#OptionEntryList + 1] = {
        ReplyOptionIndex = ReplyOptionIndex,
        ReplyOptionId = ReplyOptionId,
        CommitItemIndex = CommitItemIndex,
        ItemID = ItemId,
        NeedCount = NeedCount,
        OwnCount = OwnCount,
        BaseOwnCount = OwnCount,
        CurrentOwnCount = OwnCount,
        DisplayText = ItemId and NeedCount and tostring(OwnCount) .. "/" .. tostring(NeedCount) or nil,
        bCanSelect = OwnCount > 0,
        bEmpty = nil == ItemId
      }
    end
    for _, EntryData in ipairs(OptionEntryList) do
      EntryData.bCanReply = bCanReply
      ResultList[#ResultList + 1] = EntryData
    end
  end
  return ResultList
end

function c_UMG_LetterUI_Favorability:GetFirstClickableReplyCommitItemIndex()
  if self.CurrentViewMode ~= ViewMode.ReplyResult then
    return nil
  end
  for ItemIndex, EntryData in ipairs(self.CommitItemListState.Data or {}) do
    if EntryData and EntryData.bEmpty ~= true and EntryData.ItemID ~= nil then
      return ItemIndex
    end
  end
  return nil
end

function c_UMG_LetterUI_Favorability:UpdateReplyItemInputPromptVisibility(bForceShow)
  local Vis = UE.ESlateVisibility
  local bIsGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  local bShow = true == bIsGamepad and (true == bForceShow or false ~= bForceShow and self:GetFirstClickableReplyCommitItemIndex() ~= nil)
  self.WidgetBinding.UMG_LetterUI_Content_Item_1_CP_RewardInputPrompt_Visibility = bShow and Vis.SelfHitTestInvisible or Vis.Collapsed
end

function c_UMG_LetterUI_Favorability:RefreshReplyOptionItemEntry(ItemIndex)
  local UniFallView = self.WidgetBP.UniFallView_Item
  if not UniFallView then
    return
  end
  if not self.SharedItemListState.Data[ItemIndex] then
    return
  end
  local Widget = UniFallView:GetEntryWidgetFromItem(ItemIndex - 1)
  if not Widget then
    return
  end
  self:RefreshNormalReplyOptionEntryData(ItemIndex)
  self:RefreshFavorabilityItemWidget(Widget, ItemIndex, false)
end

function c_UMG_LetterUI_Favorability:RefreshReplyOptionItemEntryList(ItemIndexList)
  local RefreshedMap = {}
  for _, ItemIndex in ipairs(ItemIndexList or {}) do
    if ItemIndex and not RefreshedMap[ItemIndex] then
      RefreshedMap[ItemIndex] = true
      self:RefreshReplyOptionItemEntry(ItemIndex)
    end
  end
end

function c_UMG_LetterUI_Favorability:ClearReplyItemSelectionState()
  self.ReplyEditorState.SelectedSourceItemIndex = nil
  self.ReplyEditorState.SelectedReplyOptionIndex = nil
  self:ClearNormalReplySelection()
  self:ClearAffinityReplySelection()
end

function c_UMG_LetterUI_Favorability:RefreshReplyOptionItemWidgetState(Widget, ItemIndex)
  if not Widget then
    return
  end
  local EntryData = self.SharedItemListState.Data and self.SharedItemListState.Data[ItemIndex] or nil
  local bSelected = false
  if EntryData and EntryData.bAffinityReply then
    bSelected = (EntryData.SelectedCount or 0) > 0
  else
    bSelected = self.NormalReplySelection.SelectedMap and self.NormalReplySelection.SelectedMap[ItemIndex] == true
  end
  if Widget.WBPSetSelect then
    Widget:WBPSetSelect(bSelected)
  end
  if Widget.Slot_Reduce then
    Widget.Slot_Reduce:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  self:RegisterItemReduceHandles(self.SharedItemListState, Widget, ItemIndex, bSelected, true)
end

function c_UMG_LetterUI_Favorability:ClearNormalReplySelection()
  self.NormalReplySelection.OptionIndex = nil
  self.NormalReplySelection.SelectedMap = {}
  self.NormalReplySelection.OrderList = {}
end

function c_UMG_LetterUI_Favorability:RefreshNormalReplyOptionEntryData(ItemIndex)
  local EntryData = self.SharedItemListState.Data and self.SharedItemListState.Data[ItemIndex] or nil
  if not EntryData or EntryData.bAffinityReply or EntryData.bEmpty then
    return
  end
  local OwnCount = EntryData.BaseOwnCount or EntryData.OwnCount or 0
  local CommitCount = 0
  if self.NormalReplySelection.SelectedMap and self.NormalReplySelection.SelectedMap[ItemIndex] then
    CommitCount = math.min(EntryData.NeedCount or 0, OwnCount)
  end
  EntryData.CurrentOwnCount = math.max(0, OwnCount - CommitCount)
  EntryData.DisplayText = EntryData.NeedCount and string.format("%d/%d", EntryData.CurrentOwnCount, EntryData.NeedCount) or nil
end

function c_UMG_LetterUI_Favorability:GetFirstNormalReplyOptionIndex(ReplyOptionItemList)
  for _, EntryData in ipairs(ReplyOptionItemList or self.SharedItemListState.Data or {}) do
    if EntryData and not EntryData.bAffinityReply and not EntryData.bEmpty and EntryData.ReplyOptionIndex then
      return EntryData.ReplyOptionIndex
    end
  end
  return nil
end

function c_UMG_LetterUI_Favorability:BuildNormalReplyCommitDisplayList(ReplyOptionIndex, ReplyOptionItemList)
  local ResultList = {}
  local ItemIdCountList = {}
  local SourceItemList = self.SharedItemListState.Data or {}
  ReplyOptionIndex = ReplyOptionIndex or self.NormalReplySelection.OptionIndex or self:GetFirstNormalReplyOptionIndex(SourceItemList)
  if not ReplyOptionIndex then
    return ResultList, false, ItemIdCountList
  end
  local bSelectionReady = self.NormalReplySelection.OptionIndex == ReplyOptionIndex and self.ReplyEditorState.SelectedReplyOptionIndex == ReplyOptionIndex
  local bHasCommitItem = false
  for SourceItemIndex, EntryData in ipairs(SourceItemList) do
    if EntryData and EntryData.ReplyOptionIndex == ReplyOptionIndex and EntryData.ItemID and EntryData.bEmpty ~= true then
      bHasCommitItem = true
      local OwnCount = EntryData.BaseOwnCount or EntryData.OwnCount or 0
      local PreviewCount = math.min(EntryData.NeedCount or 0, OwnCount)
      local bSelected = true == self.NormalReplySelection.SelectedMap[SourceItemIndex]
      bSelectionReady = bSelectionReady and bSelected and OwnCount >= (EntryData.NeedCount or 0)
      ItemIdCountList[#ItemIdCountList + 1] = {
        item_id = EntryData.ItemID,
        count = EntryData.NeedCount
      }
      if PreviewCount > 0 and bSelected then
        ResultList[#ResultList + 1] = {
          bNormalItemReply = true,
          SourceItemIndex = SourceItemIndex,
          ItemID = EntryData.ItemID,
          NeedCount = EntryData.NeedCount,
          DisplayText = tostring(PreviewCount),
          bEmpty = false
        }
      else
        ResultList[#ResultList + 1] = {bEmpty = true, SourceItemIndex = SourceItemIndex}
      end
    end
  end
  return ResultList, bHasCommitItem and bSelectionReady, ItemIdCountList
end

function c_UMG_LetterUI_Favorability:RefreshReplyCommitItemPresentation(CommitDisplayList)
  local ReplyContentItem = self.WidgetBP.UMG_LetterUI_Content_Item_1
  local Show = UE.ESlateVisibility.SelfHitTestInvisible
  local Hide = UE.ESlateVisibility.Collapsed
  self:UpdateItemList(self.CommitItemListState, ReplyContentItem.UniFallView_Item, CommitDisplayList, self.RefreshReplyCommitItemWidget)
  self:SetReplyViewIndex(2, true)
  ReplyContentItem.Nothing:SetVisibility(Hide)
  ReplyContentItem.TextBlock_NoItemTips:SetVisibility(Hide)
  ReplyContentItem.RetainerBox_Information:SetVisibility(Hide)
  ReplyContentItem.UniFallView_Item:SetVisibility(Show)
  ReplyContentItem.UMG_LetterUI_Favorability_Item:SetVisibility(Hide)
end

function c_UMG_LetterUI_Favorability:RemoveReplyItemSelection(EntryData, ItemIndex, bRemoveAllSameItem)
  if not EntryData or EntryData.bEmpty then
    return
  end
  if EntryData.bAffinityReply then
    local ItemID = EntryData.ItemID
    if not ItemID then
      return
    end
    if bRemoveAllSameItem then
      local NewOrderList = {}
      for _, SelectedItemID in ipairs(self.AffinityReplySelection.OrderList or {}) do
        if SelectedItemID ~= ItemID then
          NewOrderList[#NewOrderList + 1] = SelectedItemID
        end
      end
      self.AffinityReplySelection.OrderList = NewOrderList
      self.AffinityReplySelection.CountMap[ItemID] = nil
    else
      if self.AffinityReplySelection.OrderList[ItemIndex] == ItemID then
        table.remove(self.AffinityReplySelection.OrderList, ItemIndex)
      else
        for Index, SelectedItemID in ipairs(self.AffinityReplySelection.OrderList) do
          if SelectedItemID == ItemID then
            table.remove(self.AffinityReplySelection.OrderList, Index)
            break
          end
        end
      end
      local SelectedCount = self:GetAffinityReplySelectedCountByItemId(ItemID)
      if SelectedCount <= 1 then
        self.AffinityReplySelection.CountMap[ItemID] = nil
      else
        self.AffinityReplySelection.CountMap[ItemID] = SelectedCount - 1
      end
    end
    self:RefreshAffinityReplySelectionViews(ItemID)
    return
  end
  local SourceItemIndex = EntryData.SourceItemIndex or ItemIndex
  if not (SourceItemIndex and self.NormalReplySelection.SelectedMap) or not self.NormalReplySelection.SelectedMap[SourceItemIndex] then
    return
  end
  local RemovedEntryData = self.SharedItemListState.Data and self.SharedItemListState.Data[SourceItemIndex] or nil
  self.NormalReplySelection.SelectedMap[SourceItemIndex] = nil
  local NewOrderList = {}
  for _, SelectedSourceItemIndex in ipairs(self.NormalReplySelection.OrderList or {}) do
    if SelectedSourceItemIndex ~= SourceItemIndex then
      NewOrderList[#NewOrderList + 1] = SelectedSourceItemIndex
    end
  end
  self.NormalReplySelection.OrderList = NewOrderList
  self.ReplyEditorState.SelectedSourceItemIndex = NewOrderList[#NewOrderList]
  if #NewOrderList <= 0 then
    local ReplyOptionIndex = RemovedEntryData and RemovedEntryData.ReplyOptionIndex or self.NormalReplySelection.OptionIndex
    self:ClearNormalReplySelection()
    self.ReplyEditorState.SelectedReplyOptionIndex = nil
    self.ReplyEditorState.SelectedSourceItemIndex = nil
    self:RefreshReplyOptionItemEntry(SourceItemIndex)
    self:InitReplyCommitEmptyState((self:BuildItemReplySelectionSnapshot(ReplyOptionIndex)))
  else
    self:RefreshReplyOptionItemEntry(SourceItemIndex)
    local ReplyOptionIndex = self.NormalReplySelection.OptionIndex
    self:RefreshReplyCommitItemPresentation((self:BuildItemReplySelectionSnapshot(ReplyOptionIndex)))
  end
  self:RefreshSubmitButtonState()
end

function c_UMG_LetterUI_Favorability:SelectReplyOptionItemByIndex(_DelegateID, ItemIndex)
  if not (self.ReplyRequest.LetterId == nil and self.LetterUISystem.CurrentLetterId) or not self:IsReplyEditorMode() then
    return false
  end
  local EntryData = self.SharedItemListState.Data[ItemIndex]
  if not EntryData then
    return false
  end
  local WidgetBP = self.WidgetBP
  local UniFallView = WidgetBP.UniFallView_Item
  if not UniFallView or not UniFallView:IsValid() then
    return false
  end
  UniFallView:BP_SetSelectedItem(ItemIndex - 1)
  if EntryData.bAffinityReply then
    return self:AddAffinityReplyItemByIndex(ItemIndex)
  end
  if self.NormalReplySelection.SelectedMap and self.NormalReplySelection.SelectedMap[ItemIndex] then
    return true
  end
  if EntryData.bCanSelect == false then
    return false
  end
  local ReplyOptionIndex = EntryData.ReplyOptionIndex
  local OptionDataInList = ReplyOptionIndex and self.ReplyOptionListState.Data[ReplyOptionIndex] or nil
  if not OptionDataInList then
    return false
  end
  local RefreshItemIndexList = {ItemIndex}
  if self.NormalReplySelection.OptionIndex and self.NormalReplySelection.OptionIndex ~= ReplyOptionIndex then
    for _, SelectedItemIndex in ipairs(self.NormalReplySelection.OrderList or {}) do
      RefreshItemIndexList[#RefreshItemIndexList + 1] = SelectedItemIndex
    end
    self:ClearNormalReplySelection()
  end
  self.ReplyEditorState.SelectedReplyOptionIndex = ReplyOptionIndex
  self.ReplyEditorState.SelectedSourceItemIndex = ItemIndex
  self.NormalReplySelection.OptionIndex = ReplyOptionIndex
  if not self.NormalReplySelection.SelectedMap[ItemIndex] then
    self.NormalReplySelection.SelectedMap[ItemIndex] = true
    self.NormalReplySelection.OrderList[#self.NormalReplySelection.OrderList + 1] = ItemIndex
  end
  self:RefreshReplyOptionItemEntryList(RefreshItemIndexList)
  self:RefreshReplyCommitItemPresentation((self:BuildItemReplySelectionSnapshot(ReplyOptionIndex)))
  self:RefreshSubmitButtonState()
  self:UpdateReplyItemInputPromptVisibility(false)
  return true
end

function c_UMG_LetterUI_Favorability:BuildReplyCommitEmptyItemListByCount(EmptyCount)
  local ResultList = {}
  local Count = math.max(1, EmptyCount or 1)
  for Index = 1, Count do
    ResultList[Index] = {bEmpty = true}
  end
  return ResultList
end

function c_UMG_LetterUI_Favorability:InitReplyCommitEmptyState(EmptyItemList, bPlayContentIn)
  self:RefreshReplyCommitItemPresentation(EmptyItemList or self:BuildReplyCommitEmptyItemListByCount(1))
  if bPlayContentIn then
    self:PlayReplyContentIn()
  end
end

function c_UMG_LetterUI_Favorability:ClearSelectedReplyItemOption()
  if not self:IsReplyEditorMode() then
    return
  end
  local OldReplyOptionIndex = self.NormalReplySelection.OptionIndex
  local OldSelectedOrderList = self.NormalReplySelection.OrderList or {}
  self:ClearReplyItemSelectionState()
  self:RefreshReplyOptionItemEntryList(OldSelectedOrderList)
  self:InitReplyCommitEmptyState((self:BuildItemReplySelectionSnapshot(OldReplyOptionIndex)))
  self:RefreshSubmitButtonState()
end

function c_UMG_LetterUI_Favorability:OnReplyItemReduceClicked(_DelegateID, ItemIndex, bSourceItemList)
  if not bSourceItemList and not self:IsReplyEditorMode() then
    return
  end
  local ListState = bSourceItemList and self.SharedItemListState or self.CommitItemListState
  local EntryData = ItemIndex and ListState.Data and ListState.Data[ItemIndex] or nil
  if bSourceItemList or EntryData and (EntryData.bAffinityReply or EntryData.bNormalItemReply) then
    self:RemoveReplyItemSelection(EntryData, ItemIndex, bSourceItemList)
    return
  end
  self:ClearSelectedReplyItemOption()
end

function c_UMG_LetterUI_Favorability:GetFirstAffinityReplyOptionIndex()
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  for ItemIndex, _ in ipairs(self.ReplyOptionListState.Data or {}) do
    local OptionData = self:GetReplyOptionDataByIndex(ItemIndex)
    if OptionData and OptionData.ReplyOptionType == LetterOptionType.AffinityItem then
      return ItemIndex
    end
  end
  return nil
end

function c_UMG_LetterUI_Favorability:GetAffinityReplyCommitItemLimit()
  return _SP.MsgEnum and _SP.MsgEnum.EnmSizeLimit and _SP.MsgEnum.EnmSizeLimit.MAX_LETTER_COMMIT_ITEM_LEN or 1
end

function c_UMG_LetterUI_Favorability:ClearAffinityReplySelection()
  self.AffinityReplySelection.OptionIndex = nil
  self.AffinityReplySelection.CountMap = {}
  self.AffinityReplySelection.OrderList = {}
end

function c_UMG_LetterUI_Favorability:GetAffinityReplySelectedCount()
  return #(self.AffinityReplySelection.OrderList or {})
end

function c_UMG_LetterUI_Favorability:GetAffinityReplySelectedCountByItemId(ItemID)
  if not ItemID then
    return 0
  end
  return self.AffinityReplySelection.CountMap and self.AffinityReplySelection.CountMap[ItemID] or 0
end

function c_UMG_LetterUI_Favorability:GetAffinityReplyTriggerCharacterID(OptionData)
  if OptionData and OptionData.ReplyOptionId and (OptionData.ReplyTriggerEventType == nil or nil == OptionData.ReplyTriggerEventParam) then
    local LetterModule = self:GetLetterModule()
    OptionData = LetterModule and LetterModule:GetLetterReplyOptionDataByOptionId(OptionData.ReplyOptionId) or OptionData
  end
  local LetterReplyTriggerType = _SP.DataManager.DataEnumTypeConfig.LetterReplyTriggerType
  if not OptionData or tonumber(OptionData.ReplyTriggerEventType) ~= LetterReplyTriggerType.Affinity then
    return nil
  end
  return tonumber(OptionData.ReplyTriggerEventParam and OptionData.ReplyTriggerEventParam[1])
end

function c_UMG_LetterUI_Favorability:GetAffinityReplyGiftPreferAndExp(CharacterID, ItemID)
  CharacterID = tonumber(CharacterID)
  ItemID = tonumber(ItemID)
  if not (CharacterID and not (CharacterID <= 0) and ItemID) or ItemID <= 0 then
    return false, 0
  end
  local LetterModule = self:GetLetterModule()
  if not LetterModule then
    return false, 0
  end
  local bPreferGift, AffinityExp = LetterModule:GetGiftItemAffinityPreferGiftAndAffinityExp(CharacterID, ItemID)
  return true == bPreferGift, AffinityExp or 0
end

function c_UMG_LetterUI_Favorability:RefreshAffinityReplyFavorabilityItem(FavorabilityItem, CharacterID, AffinityValue)
  if not FavorabilityItem then
    return false
  end
  CharacterID = tonumber(CharacterID)
  AffinityValue = tonumber(AffinityValue)
  if not CharacterID or CharacterID <= 0 or nil == AffinityValue then
    FavorabilityItem:SetVisibility(UE.ESlateVisibility.Collapsed)
    return false
  end
  local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
  local HeadIconPath = nil ~= player_detail_data and player_detail_data:GetCharacterHeadIconFromTable(CharacterID) or nil
  if HeadIconPath and "" ~= HeadIconPath and FavorabilityItem.Img_OwnerHead then
    self.IconLoader:LoadIcon(HeadIconPath, self, self.OnSenderIconLoaded, FavorabilityItem.Img_OwnerHead)
  end
  if FavorabilityItem.Tex_Content then
    FavorabilityItem.Tex_Content:SetText(GetRichTextTransData(1980500016) .. string.format("+%d", AffinityValue))
  end
  FavorabilityItem:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  return true
end

function c_UMG_LetterUI_Favorability:RefreshTextAffinityReplyGainDisplay(ReplyContentItem, OptionData)
  local FavorabilityItem = ReplyContentItem and ReplyContentItem.UMG_LetterUI_Favorability_Item or nil
  if not FavorabilityItem then
    return false
  end
  FavorabilityItem:SetVisibility(UE.ESlateVisibility.Collapsed)
  if FavorabilityItem.Tex_Content then
    FavorabilityItem.Tex_Content:SetText("")
  end
  local CharacterID = self:GetAffinityReplyTriggerCharacterID(OptionData)
  local LetterModule = self:GetLetterModule()
  local AffinityValue = LetterModule and LetterModule:GetReplyAffinityValue() or 0
  return self:RefreshAffinityReplyFavorabilityItem(FavorabilityItem, CharacterID, AffinityValue)
end

function c_UMG_LetterUI_Favorability:RefreshAffinityReplyGainDisplay(ReplyContentItem, OptionData, CommitItemList)
  local FavorabilityItem = ReplyContentItem and ReplyContentItem.UMG_LetterUI_Favorability_Item or nil
  if not FavorabilityItem then
    return false
  end
  local Hide = UE.ESlateVisibility.Collapsed
  FavorabilityItem:SetVisibility(Hide)
  if FavorabilityItem.Tex_Content then
    FavorabilityItem.Tex_Content:SetText("")
  end
  local CharacterID = self:GetAffinityReplyTriggerCharacterID(OptionData)
  if not CharacterID then
    return false
  end
  local bHasCommitItem = false
  local TotalAffinityExp = 0
  for _, EntryData in ipairs(CommitItemList or {}) do
    local ItemID = EntryData and EntryData.ItemID or nil
    if ItemID and not EntryData.bEmpty then
      bHasCommitItem = true
    end
  end
  local LetterModule = self:GetLetterModule()
  if LetterModule then
    TotalAffinityExp = LetterModule:GetReplyAffinityValue()
  end
  if not bHasCommitItem then
    return false
  end
  return self:RefreshAffinityReplyFavorabilityItem(FavorabilityItem, CharacterID, TotalAffinityExp)
end

function c_UMG_LetterUI_Favorability:BuildAffinityReplyOptionItemDisplayText(SelectedCount, OwnCount)
  OwnCount = OwnCount or 0
  SelectedCount = SelectedCount or 0
  if SelectedCount > 0 then
    return string.format("%d/%d", SelectedCount, OwnCount)
  end
  return tostring(OwnCount)
end

function c_UMG_LetterUI_Favorability:SortAffinityReplyBagGiftItemList(BagGiftItemList, OptionData)
  if not BagGiftItemList then
    return
  end
  local CharacterID = self:GetAffinityReplyTriggerCharacterID(OptionData) or 0
  for _, ItemData in ipairs(BagGiftItemList) do
    local ItemID = ItemData.ItemID
    local bPreferGift, AffinityExp = self:GetAffinityReplyGiftPreferAndExp(CharacterID, ItemID)
    ItemData.bPreferGift = bPreferGift
    ItemData.AffinityExp = AffinityExp
  end
  table.sort(BagGiftItemList, c_UMG_LetterUI_Favorability.SortAffinityReplyBagGiftItemListFunc)
end

function c_UMG_LetterUI_Favorability.SortAffinityReplyBagGiftItemListFunc(A, B)
  if A.bPreferGift ~= B.bPreferGift then
    return A.bPreferGift
  elseif A.AffinityExp ~= B.AffinityExp then
    return (A.AffinityExp or 0) > (B.AffinityExp or 0)
  elseif A.Rare ~= B.Rare then
    return (A.Rare or 0) > (B.Rare or 0)
  elseif A.item_num ~= B.item_num then
    return (A.item_num or 0) > (B.item_num or 0)
  else
    return (A.ItemID or 0) < (B.ItemID or 0)
  end
end

function c_UMG_LetterUI_Favorability:BuildAffinityReplyOptionItemList()
  local ResultList = {}
  local PlayerDetailModule = self.LetterUISystem and self.LetterUISystem.PlayerDetailModule or nil
  if not PlayerDetailModule then
    return ResultList
  end
  local ItemTypeList = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.AffinityReplyItemTypeList or {}
  local BagGiftItemList = PlayerDetailModule:GetItemListByShowType(ItemTypeList) or {}
  local OptionData = self:GetReplyOptionDataByIndex(self.AffinityReplySelection.OptionIndex or self:GetFirstAffinityReplyOptionIndex())
  self:SortAffinityReplyBagGiftItemList(BagGiftItemList, OptionData)
  for _, ItemData in ipairs(BagGiftItemList) do
    local ItemID = ItemData.ItemID
    local OwnCount = ItemData.item_num or ItemID and PlayerDetailModule:GetItemCount(ItemID) or 0
    if ItemID and OwnCount and OwnCount > 0 then
      local SelectedCount = self:GetAffinityReplySelectedCountByItemId(ItemID)
      ResultList[#ResultList + 1] = {
        bAffinityReply = true,
        ItemID = ItemID,
        OwnCount = OwnCount,
        BaseOwnCount = OwnCount,
        SelectedCount = SelectedCount,
        DisplayText = self:BuildAffinityReplyOptionItemDisplayText(SelectedCount, OwnCount),
        bCanReply = true,
        bEmpty = false,
        bPreferGift = ItemData.bPreferGift,
        AffinityExp = ItemData.AffinityExp,
        Rare = ItemData.Rare
      }
    end
  end
  return ResultList
end

function c_UMG_LetterUI_Favorability:BuildAffinityReplyCommitDisplayList()
  local ResultList = {}
  local Limit = self:GetAffinityReplyCommitItemLimit()
  for Index = 1, math.min(self:GetAffinityReplySelectedCount(), Limit) do
    local ItemID = self.AffinityReplySelection.OrderList[Index]
    ResultList[#ResultList + 1] = {
      bAffinityReply = true,
      ItemID = ItemID,
      DisplayText = "1",
      bEmpty = false
    }
  end
  for Index = #ResultList + 1, Limit do
    ResultList[Index] = {bEmpty = true}
  end
  return ResultList
end

function c_UMG_LetterUI_Favorability:BuildAffinityReplyCommitItemCountList()
  local ItemIdList = {}
  for ItemID, Count in pairs(self.AffinityReplySelection.CountMap or {}) do
    if ItemID and Count and Count > 0 then
      ItemIdList[#ItemIdList + 1] = ItemID
    end
  end
  table.sort(ItemIdList)
  local ItemIdCountList = {}
  for _, ItemID in ipairs(ItemIdList) do
    ItemIdCountList[#ItemIdCountList + 1] = {
      item_id = ItemID,
      count = self.AffinityReplySelection.CountMap[ItemID]
    }
  end
  return ItemIdCountList
end

function c_UMG_LetterUI_Favorability:BuildConfirmedCommittedItemList(bExpandCount, Limit)
  local LetterModule = self:GetLetterModule()
  local CurrentLetterId = self.LetterUISystem.CurrentLetterId
  local LetterData = CurrentLetterId and LetterModule and LetterModule:GetLetterDataByLetterId(CurrentLetterId) or nil
  local ItemIdCountList = LetterData and LetterData.CommittedItems or nil
  local ResultList = {}
  for _, ItemIdCount in ipairs(ItemIdCountList or {}) do
    local ItemID = ItemIdCount.item_id or ItemIdCount.ItemID
    local Count = ItemIdCount.count or ItemIdCount.ItemCount or 0
    if ItemID and Count > 0 then
      if bExpandCount then
        for _ = 1, Count do
          if Limit and Limit <= #ResultList then
            break
          end
          ResultList[#ResultList + 1] = {
            bAffinityReply = true,
            bConfirmedReply = true,
            ItemID = ItemID,
            DisplayText = "1",
            bEmpty = false
          }
        end
      else
        ResultList[#ResultList + 1] = {
          bConfirmedReply = true,
          ItemID = ItemID,
          NeedCount = Count,
          DisplayText = tostring(Count),
          bEmpty = false
        }
      end
    end
    if Limit and Limit <= #ResultList then
      break
    end
  end
  return ResultList, #ResultList > 0
end

function c_UMG_LetterUI_Favorability:RefreshAffinityReplySelectionViews(RefreshItemID)
  RefreshItemID = tonumber(RefreshItemID)
  for ItemIndex, EntryData in ipairs(self.SharedItemListState.Data or {}) do
    if EntryData and EntryData.bAffinityReply then
      local SelectedCount = self:GetAffinityReplySelectedCountByItemId(EntryData.ItemID)
      EntryData.SelectedCount = SelectedCount
      EntryData.DisplayText = self:BuildAffinityReplyOptionItemDisplayText(SelectedCount, EntryData.OwnCount)
      if not RefreshItemID or EntryData.ItemID == RefreshItemID then
        self:RefreshReplyOptionItemEntry(ItemIndex)
      end
    end
  end
  if self:GetAffinityReplySelectedCount() > 0 then
    self.ReplyEditorState.SelectedReplyOptionIndex = self.AffinityReplySelection.OptionIndex
  else
    self.ReplyEditorState.SelectedReplyOptionIndex = nil
    self.ReplyEditorState.SelectedSourceItemIndex = nil
  end
  self:RefreshReplyCommitItemPresentation((self:BuildItemReplySelectionSnapshot(self.AffinityReplySelection.OptionIndex)))
  self:RefreshSubmitButtonState()
end

function c_UMG_LetterUI_Favorability:AddAffinityReplyItemByIndex(ItemIndex)
  if self.ReplyRequest.LetterId ~= nil or not self.LetterUISystem.CurrentLetterId then
    return false
  end
  local EntryData = self.SharedItemListState.Data and self.SharedItemListState.Data[ItemIndex] or nil
  if not (EntryData and EntryData.bAffinityReply) or not EntryData.ItemID then
    return false
  end
  if self:GetAffinityReplySelectedCount() >= self:GetAffinityReplyCommitItemLimit() then
    return false
  end
  local SelectedCount = self:GetAffinityReplySelectedCountByItemId(EntryData.ItemID)
  if SelectedCount >= (EntryData.OwnCount or 0) then
    return false
  end
  self.AffinityReplySelection.OptionIndex = self.AffinityReplySelection.OptionIndex or self:GetFirstAffinityReplyOptionIndex()
  if not self.AffinityReplySelection.OptionIndex then
    return false
  end
  self.ReplyEditorState.SelectedReplyOptionIndex = self.AffinityReplySelection.OptionIndex
  self.ReplyEditorState.SelectedSourceItemIndex = ItemIndex
  self.AffinityReplySelection.CountMap[EntryData.ItemID] = SelectedCount + 1
  self.AffinityReplySelection.OrderList[#self.AffinityReplySelection.OrderList + 1] = EntryData.ItemID
  self:RefreshAffinityReplySelectionViews(EntryData.ItemID)
  self:UpdateReplyItemInputPromptVisibility(false)
  return true
end

function c_UMG_LetterUI_Favorability:ClearReplyCommitItemList()
  self:ClearItemEntryResources(self.CommitItemListState)
  self.CommitItemListState.Data = {}
  local ReplyContentItem = self.WidgetBP.UMG_LetterUI_Content_Item_1
  local UniFallView = ReplyContentItem and ReplyContentItem.UniFallView_Item or nil
  if UniFallView then
    UniFallView:ClearItems()
  end
end

function c_UMG_LetterUI_Favorability:IsItemLikeReplyOption(OptionData)
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  if not OptionData then
    return false
  end
  if OptionData.ReplyOptionType == LetterOptionType.Item or OptionData.ReplyOptionType == LetterOptionType.AffinityItem then
    return true
  end
  return #self:GetNormalizedReplyCommitItemList(OptionData) > 0
end

function c_UMG_LetterUI_Favorability:BuildItemReplySelectionSnapshot(ReplyOptionIndex, ReplyOptionItemList, OptionData, Mode)
  OptionData = OptionData or self:GetReplyOptionDataByIndex(ReplyOptionIndex)
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  local bAffinityItemReply = Mode == ViewMode.ReplyAffinityItem or OptionData and OptionData.ReplyOptionType == LetterOptionType.AffinityItem
  if bAffinityItemReply then
    local bSelectionReady = self:GetAffinityReplySelectedCount() > 0
    return self:BuildAffinityReplyCommitDisplayList(), self:BuildAffinityReplyCommitItemCountList(), bSelectionReady
  end
  if not self:IsItemLikeReplyOption(OptionData) then
    return {}, {}, false
  end
  local CommitDisplayList, bSelectionReady, ItemIdCountList = self:BuildNormalReplyCommitDisplayList(ReplyOptionIndex, ReplyOptionItemList)
  return CommitDisplayList, ItemIdCountList, bSelectionReady
end

function c_UMG_LetterUI_Favorability:BuildReplyCommitPreviewList(OptionData, bConfirmedReply)
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  local bAffinityItemReply = OptionData and OptionData.ReplyOptionType == LetterOptionType.AffinityItem
  if bConfirmedReply then
    return self:BuildConfirmedCommittedItemList(bAffinityItemReply, bAffinityItemReply and self:GetAffinityReplyCommitItemLimit() or nil)
  end
  if bAffinityItemReply then
    return self:BuildAffinityReplyCommitDisplayList(), self:GetAffinityReplySelectedCount() > 0
  end
  local ResultList = {}
  local bCanReply = true
  local bHasPreviewCommit = false
  local PlayerDetailModule = self.LetterUISystem and self.LetterUISystem.PlayerDetailModule or nil
  local CommitItemEntryList = self:GetNormalizedReplyCommitItemList(OptionData)
  if #CommitItemEntryList <= 0 then
    return ResultList, false
  end
  for _, CommitItemEntry in ipairs(CommitItemEntryList) do
    local ItemId = CommitItemEntry.ItemID
    local NeedCount = CommitItemEntry.NeedCount
    local OwnCount = PlayerDetailModule and (PlayerDetailModule:GetItemCount(ItemId) or 0) or 0
    local PreviewCount = math.min(NeedCount or 0, OwnCount)
    local EntryData = {
      ItemID = ItemId,
      NeedCount = NeedCount,
      DisplayText = tostring(PreviewCount),
      bEmpty = false,
      bConfirmedReply = true == bConfirmedReply
    }
    if not bConfirmedReply then
      if PreviewCount > 0 then
        bHasPreviewCommit = true
      end
      if OwnCount < (NeedCount or 0) then
        bCanReply = false
      end
    end
    ResultList[#ResultList + 1] = EntryData
  end
  return ResultList, bConfirmedReply and true or bCanReply, bHasPreviewCommit
end

function c_UMG_LetterUI_Favorability:RefreshReplyCommitItemWidget(Widget, ItemIndex)
  if not Widget then
    return
  end
  local EntryData, bHasItem = self:RefreshItemWidget(self.CommitItemListState, Widget, ItemIndex, true)
  if Widget.Slot_Reduce then
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:BindItemDetailClick(self.CommitItemListState, "CommitItemList", Widget, ItemIndex, bHasItem)
  if not bHasItem then
    return
  end
  local bShowReduce = self:IsReplyEditorMode() and EntryData.bConfirmedReply ~= true and (true == EntryData.bAffinityReply or self.ReplyEditorState.SelectedSourceItemIndex ~= nil)
  if bShowReduce and Widget.Slot_Reduce then
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:RegisterItemReduceHandles(self.CommitItemListState, Widget, ItemIndex, bShowReduce, false)
end

function c_UMG_LetterUI_Favorability:BindEvent_UMG_LetterUI_Content_Item_1_UniFallView_Item_BP_OnEntryInitialized(_DelegateID, Index, Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  self:RefreshReplyCommitItemWidget(Widget, ItemIndex)
end

function c_UMG_LetterUI_Favorability:BindEvent_UMG_LetterUI_Content_Item_1_UniFallView_Item_BP_OnEntryReleased(_DelegateID, Index, _Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  self:ClearItemReduceHandle(self.CommitItemListState, ItemIndex)
  self:ClearItemClickHandle(self.CommitItemListState, ItemIndex)
  self:ClearItemShowHandle(self.CommitItemListState, ItemIndex)
end

function c_UMG_LetterUI_Favorability:ClearReplyRequestContext()
  self.ReplyRequest.LetterId = nil
  self.ReplyRequest.OptionId = nil
end

function c_UMG_LetterUI_Favorability:ResolveReplySubmission()
  if self.ReplyRequest.LetterId ~= nil or not self.LetterUISystem.CurrentLetterId then
    return
  end
  local ReplyOptionIndex = self.ReplyEditorState.SelectedReplyOptionIndex
  local OptionDataInList = ReplyOptionIndex and self.ReplyOptionListState.Data[ReplyOptionIndex] or nil
  if not OptionDataInList then
    return
  end
  local ReplyOptionId = OptionDataInList.ReplyOptionId
  local LetterModule = self:GetLetterModule()
  if not LetterModule then
    return
  end
  local OptionData = LetterModule:GetLetterReplyOptionDataByOptionId(ReplyOptionId) or OptionDataInList
  local ItemIdCountList = {}
  if self:IsItemLikeReplyOption(OptionData) then
    local _, SnapshotItemIdCountList, bSelectionReady = self:BuildItemReplySelectionSnapshot(ReplyOptionIndex, nil, OptionData)
    if not bSelectionReady then
      return
    end
    ItemIdCountList = SnapshotItemIdCountList
  end
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  local ReportType = (OptionData.ReplyOptionType == LetterOptionType.AffinityItem or OptionData.ReplyOptionType == LetterOptionType.Item) and 3 or 2
  return OptionData, ReplyOptionId, ItemIdCountList, ReportType
end

function c_UMG_LetterUI_Favorability:SubmitReplyOption()
  local _, ReplyOptionId, ItemIdCountList, ReportType = self:ResolveReplySubmission()
  if not ReplyOptionId then
    return
  end
  local LetterId = self.LetterUISystem.CurrentLetterId
  if not LetterId or self.ReplyRequest.LetterId ~= nil then
    return
  end
  self.ReplyRequest.LetterId = LetterId
  self.ReplyRequest.OptionId = ReplyOptionId
  self.LetterUISystem:TrackDataReport_LetterUI_MainClick(LetterId, ReportType)
  self:GetLetterModule():RequestLetterReply(LetterId, ReplyOptionId, ItemIdCountList or {})
end

function c_UMG_LetterUI_Favorability:BuildRelatedLetterIdList(CurrentLetterId)
  local LetterModule = self:GetLetterModule()
  local SameGroupMap = LetterModule and LetterModule:GetSameGroupLetterIdList(CurrentLetterId) or {}
  local AllLetterData = LetterModule and LetterModule:GetLetterData() or {}
  local Result = {}
  for _, LetterId in pairs(SameGroupMap) do
    Result[#Result + 1] = LetterId
  end
  table.sort(Result, function(A, B)
    local TimeA = AllLetterData[A] and AllLetterData[A].RecvTime or 0
    local TimeB = AllLetterData[B] and AllLetterData[B].RecvTime or 0
    return TimeA > TimeB
  end)
  return Result
end

function c_UMG_LetterUI_Favorability:ShowRelatedLetterList()
  local CurrentLetterId = self.LetterUISystem.CurrentLetterId
  if not CurrentLetterId then
    return
  end
  self:ApplyBottomActionState(ActionState.Hidden)
  self.RelatedListState.SourceLetterId = CurrentLetterId
  self.RelatedListState.Data = self:BuildRelatedLetterIdList(CurrentLetterId)
  self:ClearRelatedWidgetHandles()
  self.RelatedListRenderVersion = (self.RelatedListRenderVersion or 0) + 1
  local UniFallView = self.WidgetBP.UniFallView
  local DataLen = #self.RelatedListState.Data
  if 0 == DataLen then
    UniFallView:ClearItems()
  else
    UniFallView:BP_ResetItems(DataLen)
  end
  self:ApplyViewMode(ViewMode.RelatedList)
  if 0 == DataLen then
    return
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
end

function c_UMG_LetterUI_Favorability:ClearRelatedWidgetHandles()
  for ItemIndex, Handle in pairs(self.RelatedListState.EntryHandles or {}) do
    if Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.RelatedListState.EntryHandles[ItemIndex] = nil
  end
end

function c_UMG_LetterUI_Favorability:BindEvent_UniFallView_BP_OnEntryInitialized(Index, _Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  local LetterId = self.RelatedListState.Data[ItemIndex]
  if not LetterId then
    return
  end
  local ItemWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index)
  if not ItemWidget then
    return
  end
  local UIInfo = self.LetterUISystem.LetterModule:GetLetterUIInfoByLetterId(LetterId)
  if UIInfo then
    ItemWidget.Tex_Describe:SetText(GetRichTextTransData(UIInfo.Title))
    ItemWidget.UMG_LetterUI_Head_Item.Tex_Name:SetText(self:GetSenderText(UIInfo, "SenderName"))
    if UIInfo.SenderIcon and UIInfo.SenderIcon ~= "" then
      self.IconLoader:LoadIcon(UIInfo.SenderIcon, self, self.OnSenderIconLoaded, ItemWidget.UMG_LetterUI_Head_Item.Img_Photo_Bg_3, {
        Type = "RelatedEntry",
        SourceLetterId = self.RelatedListState.SourceLetterId,
        LetterId = LetterId,
        ItemIndex = ItemIndex,
        RenderVersion = self.RelatedListRenderVersion
      })
    end
  end
  local OldHandle = self.RelatedListState.EntryHandles[ItemIndex]
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(OldHandle)
  local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemWidget.Btn_ClickArea.OnClicked, self, self.OnRelatedLetterItemClicked, ItemIndex)
  self.RelatedListState.EntryHandles[ItemIndex] = Handle
end

function c_UMG_LetterUI_Favorability:BindEvent_UniFallView_BP_OnEntryReleased(Index, _Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  local Handle = self.RelatedListState.EntryHandles[ItemIndex]
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  self.RelatedListState.EntryHandles[ItemIndex] = nil
end

function c_UMG_LetterUI_Favorability:OnRelatedLetterItemClicked(_DelegateID, ItemIndex)
  if not self.bVisible then
    return
  end
  local LetterId = self.RelatedListState.Data[ItemIndex]
  if not LetterId then
    return
  end
  self.WidgetBP.UniFallView:BP_SetSelectedItem(ItemIndex - 1)
  if LetterId == self.LetterUISystem.CurrentLetterId then
    self:RefreshCurrentLetter(LetterId)
    self:ScrollContentToStart()
    self:SetWidgetLuaBindingLocalizedText("Btn_Letter_Text_Info_Text", 1980500006)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
    return
  end
  if self.LetterOpenRequestedOwner and self.LetterOpenRequestedCallback then
    self.LetterOpenRequestedCallback(self.LetterOpenRequestedOwner, LetterId)
  end
end

return c_UMG_LetterUI_Favorability
