local c_UMG_NewsPaper = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DRAG_VISUAL_TAG_INDEX = -1
local AUDIO_ID_PLACE_OR_REPLACE = 251033
local AUDIO_ID_UNLOAD = 250286
local PublishFlowState = {
  None = "None",
  Requesting = "Requesting",
  Completed = "Completed"
}
local PUBLISH_REPLY_TEXT_BINDINGS = {
  "Reply2_1_Text_Detail_Text",
  "Reply2_2_Text_Detail_Text",
  "Reply2_3_Text_Detail_Text",
  "Reply2_4_Text_Detail_Text"
}
local PUBLISH_REPLY_HEAD_BINDINGS = {
  "Reply2_1_ReplyHead_Img_Head_SetBrushFromTexture",
  "Reply2_2_ReplyHead_Img_Head_SetBrushFromTexture",
  "Reply2_3_ReplyHead_Img_Head_SetBrushFromTexture",
  "Reply2_4_ReplyHead_Img_Head_SetBrushFromTexture"
}

function c_UMG_NewsPaper:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ok_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reply2_4_Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reply2_3_Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reply2_4_ReplyHead_Img_Head_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Reply2_2_Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reply2_3_ReplyHead_Img_Head_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Reply2_1_Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reply2_2_ReplyHead_Img_Head_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Reply2_1_ReplyHead_Img_Head_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reply_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_History_Text_History_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightList_Text_RightTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightList_Panel_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightList_Panel_DragTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightList_VB_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightList_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightList_Btn_Ok_Text_BtnOk_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Publish_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Publish_Reply_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Reply_Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reply_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reply_ReplyHead_Img_Head_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Panel_Main_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ok_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ok_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RightList_Img_Shadow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RightList_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NewsPaper_Smooth_Text_Smooth_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Canvas_DragHit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.NewspaperMainUI = self.ParentSubModule:GetSubModuleSystem("NewspaperMainUI")
  self.bExitConfirmShowing = false
  self.bPublishConfirmShowing = false
  self.PublishFlowState = PublishFlowState.None
  self.InfoListMessages = {}
  self.ScrollToMessageID = nil
  self.InfoTagBinds = {}
  self.InfoCheckBinds = {}
  self.InfoClickBinds = {}
  self.InfoDragBinds = {}
  self.DragPayload = nil
  self.DragJudgeRegion = nil
  self.DragJudgeContext = nil
  self.DragTo = nil
  self.bDragToCommitted = false
  self.MainDragBinds = nil
  self.ReceiveDragBinds = nil
  self.InfoTagIconHandles = {}
  self.InfoTagIconSeqs = {}
  self.CompositionChangedBindID = nil
  self.MessageDataUpdatedBindID = nil
  self.PeriodChangedBindID = nil
  self.CommentResultBindID = nil
  self.PublishResultBindID = nil
  self.GreenCommentTimerHandle = nil
  self.GreenCommentIconHandle = nil
  self.GreenCommentIconSeq = 0
  self.PublishReplyIconHandles = {}
  self.PublishReplyIconSeqs = {}
  self.RewardItems = {}
  self.RewardShowHandles = {}
  self.RewardClickBinds = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName or "UMG_NewsPaper")
end

function c_UMG_NewsPaper:OnUnInitialize()
  self:_StopPublishCountdownTimer()
  self:_HideGreenComment(true)
  self:_ReleasePublishReplyHeads()
  self:_ReleaseRewardShows()
  self:_CancelNewspaperDrag()
  self:_UnbindMainDragRegion()
  self.DragPayload = nil
  self:_UnregisterListeners()
  self:_ReleaseInfoList()
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.InfoListMessages = nil
  self.ScrollToMessageID = nil
  self.InfoTagBinds = nil
  self.InfoCheckBinds = nil
  self.InfoClickBinds = nil
  self.InfoDragBinds = nil
  self.DragPayload = nil
  self.DragJudgeRegion = nil
  self.DragJudgeContext = nil
  self.DragTo = nil
  self.bDragToCommitted = false
  self.MainDragBinds = nil
  self.ReceiveDragBinds = nil
  self.InfoTagIconHandles = nil
  self.InfoTagIconSeqs = nil
  self.GreenCommentTimerHandle = nil
  self.GreenCommentIconHandle = nil
  self.PublishReplyIconHandles = nil
  self.PublishReplyIconSeqs = nil
  self.PaperController = nil
  self.PaperSlotDatas = nil
  self.PublishFlowState = nil
  self.NewspaperMainUI = nil
end

function c_UMG_NewsPaper:OnShow()
  self:_EnsureCompositionSession()
  if self.NewspaperMainUI ~= nil then
    self.NewspaperMainUI:TrackDataReport_Newspaper_NewspaperStart()
  end
  self:_SetPublishFlowState(PublishFlowState.None)
  self:_SetDragTipsVisible(false)
  self:_SetDragHitVisible(false)
  self:_HideGreenComment(true)
  local TextID = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.TextID
  if nil ~= TextID then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", TextID.Newspaper)
    self:SetWidgetLuaBindingLocalizedText("Text_RewardTitle_Text", TextID.RevenueEstimate)
    self:SetWidgetLuaBindingLocalizedText("Btn_History_Text_History_Text", TextID.HistoryPaper)
    self:SetWidgetLuaBindingLocalizedText("RightList_Text_RightTitle_Text", TextID.InfoList)
    self:SetWidgetLuaBindingLocalizedText("RightList_TextBlock_NoItemTips_Text", TextID.NoMessageYet)
    self:SetWidgetLuaBindingLocalizedText("Btn_Ok_Text_Info_Text", TextID.Complete)
    self:SetWidgetLuaBindingLocalizedText("RightList_Text_Tips_Text", TextID.ReturnToList)
    self:SetWidgetLuaBindingLocalizedText("UMG_NewsPaper_Smooth_Text_Smooth_Text", TextID.PublishSuccess)
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_Ok_Key_Console_WBPText", 1000001001)
  self:_RegisterListeners()
  self.ScrollToMessageID = self.NewspaperMainUI ~= nil and nil ~= self.NewspaperMainUI.TakePendingScrollMessageID and self.NewspaperMainUI:TakePendingScrollMessageID() or nil
  self:_RefreshInfoList(true)
  self:_RefreshPublishState()
  self:_InitPaper()
  self:_InitRewardEstimate()
  self:_BindMainDragRegion()
end

function c_UMG_NewsPaper:OnHidden()
  self.ScrollToMessageID = nil
  self.bExitConfirmShowing = false
  self.bPublishConfirmShowing = false
  self:_SetPublishFlowState(PublishFlowState.None)
  self:_CancelNewspaperDrag()
  self:_HideGreenComment(true)
  self:_ReleaseRewardShows()
  self:_UnbindMainDragRegion()
  self:_StopPublishCountdownTimer()
  self:_UnregisterListeners()
end

function c_UMG_NewsPaper:Common_Out_OnAnimationEnd()
  self:_ReleaseInfoList()
  c_UMG_NewsPaper.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_NewsPaper:_ReleaseInfoList()
  self:_ReleaseAllInfoListEntries()
  self.InfoListMessages = {}
  self:_SetInfoListShadowVisible(false)
  local List = self:_GetInfoListWidget()
  if nil ~= List and nil ~= List.ClearItems then
    List:ClearItems()
  end
end

function c_UMG_NewsPaper:_GetPaperController()
  if self.PaperController ~= nil then
    return self.PaperController
  end
  local PaperWidget = self.WidgetBP and self.WidgetBP.Paper
  if nil == PaperWidget or nil == self.ViewModel or nil == self.ViewModel.GetWidgetLuaObjectByUserWidget then
    return nil
  end
  self.PaperController = self.ViewModel:GetWidgetLuaObjectByUserWidget(PaperWidget)
  return self.PaperController
end

function c_UMG_NewsPaper:_GetEditingPeriodID()
  if self.NewspaperMainUI ~= nil and nil ~= self.NewspaperMainUI.GetEditingPeriodID then
    return self.NewspaperMainUI:GetEditingPeriodID() or 0
  end
  return 0
end

function c_UMG_NewsPaper:_InitPaper()
  local Paper = self:_GetPaperController()
  if nil == Paper or nil == Paper.SetPaperData then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_InitPaper] paper controller missing")
    return
  end
  local SlotDatas = self:_CollectPaperSlotDatas()
  Paper:SetPaperData(self:_GetEditingPeriodID(), SlotDatas)
  self.PaperSlotDatas = SlotDatas
end

function c_UMG_NewsPaper:_RefreshPaper()
  local Paper = self:_GetPaperController()
  if nil == Paper or nil == Paper.RefreshPaperSlot or type(self.PaperSlotDatas) ~= "table" then
    self:_InitPaper()
    return
  end
  local SlotDatas = self:_CollectPaperSlotDatas()
  local OldSlotDatas = self.PaperSlotDatas
  for Index = 1, self:_GetPaperSlotCount() do
    if not self:_IsSamePaperSlotData(OldSlotDatas[Index], SlotDatas[Index]) then
      Paper:RefreshPaperSlot(Index, SlotDatas[Index])
    end
  end
  self.PaperSlotDatas = SlotDatas
end

function c_UMG_NewsPaper:_IsSamePaperSlotData(Left, Right)
  local LeftID = type(Left) == "table" and Left.ID or nil
  local RightID = type(Right) == "table" and Right.ID or nil
  return LeftID == RightID
end

function c_UMG_NewsPaper:_GetPaperSlotCount()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local Config = Newspaper and Newspaper.SubModuleConfig and Newspaper.SubModuleConfig.NewspaperConfig
  local SlotCount = Config and Config.SlotCount or 4
  if type(SlotCount) ~= "number" or SlotCount < 1 then
    return 4
  end
  return math.floor(SlotCount)
end

function c_UMG_NewsPaper:_RefreshPaperPeriod()
  local Paper = self:_GetPaperController()
  if nil == Paper or nil == Paper.RefreshPaperPeriod then
    return
  end
  Paper:RefreshPaperPeriod(self:_GetEditingPeriodID())
end

function c_UMG_NewsPaper:_CollectPaperSlotDatas()
  local SlotDatas = {}
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local Config = Newspaper and Newspaper.SubModuleConfig and Newspaper.SubModuleConfig.NewspaperConfig
  local EmptyMessageID = Config and Config.EmptyMessageID or 0
  local SlotCount = self:_GetPaperSlotCount()
  local Slots = nil ~= Newspaper and nil ~= Newspaper.GetSlotComposition and Newspaper:GetSlotComposition() or {}
  for Index = 1, SlotCount do
    local MessageID = type(Slots) == "table" and Slots[Index] or nil
    if type(MessageID) == "number" and MessageID ~= EmptyMessageID and nil ~= Newspaper.GetMessageDisplayData then
      SlotDatas[Index] = Newspaper:GetMessageDisplayData(MessageID, Index)
    else
      SlotDatas[Index] = nil
    end
  end
  return SlotDatas
end

function c_UMG_NewsPaper:IsInfoListEmpty()
  return type(self.InfoListMessages) ~= "table" or 0 == #self.InfoListMessages
end

function c_UMG_NewsPaper:IsPanelPaperVisible()
  return self.PublishFlowState ~= PublishFlowState.Completed
end

function c_UMG_NewsPaper:IsPublishFlowNone()
  return self.PublishFlowState == PublishFlowState.None
end

function c_UMG_NewsPaper:_RefreshPaperNavigationContexts()
  local Paper = self:_GetPaperController()
  if nil ~= Paper and nil ~= Paper.RefreshSlotNavigationContexts then
    Paper:RefreshSlotNavigationContexts()
  end
end

function c_UMG_NewsPaper:_GetInfoListWidget()
  local RightList = self.WidgetBP and self.WidgetBP.RightList
  return RightList and RightList.UniFallView_RightList or nil
end

function c_UMG_NewsPaper:_SetInfoListShadowVisible(bVisible)
  local Visibility = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("RightList_Img_Shadow_Visibility", Visibility)
end

function c_UMG_NewsPaper:_RefreshInfoListShadow()
  local Messages = self.InfoListMessages
  local List = self:_GetInfoListWidget()
  local bHasItems = type(Messages) == "table" and #Messages > 0
  local bShow = bHasItems and nil ~= List and nil ~= List.IsScrollable and List:IsScrollable() == true
  self:_SetInfoListShadowVisible(bShow)
end

function c_UMG_NewsPaper:SwitchFocusToRightList()
  local RightList = self.WidgetBP and self.WidgetBP.RightList
  if nil == RightList then
    return
  end
  local List = self:_GetInfoListWidget()
  local Count = type(self.InfoListMessages) == "table" and #self.InfoListMessages or 0
  if nil ~= List and Count > 0 then
    local ListIndex = 0
    if nil ~= List.BP_IsItemVisible then
      for Index = 0, Count - 1 do
        if List:BP_IsItemVisible(Index) then
          ListIndex = Index
          break
        end
      end
    end
    if List.BP_SetSelectedItem then
      List:BP_SetSelectedItem(ListIndex)
    end
    if List.BP_ScrollItemIntoView then
      List:BP_ScrollItemIntoView(ListIndex)
    end
  end
  _SP.UIManager:SwitchFocus(RightList)
end

function c_UMG_NewsPaper:RemovePadSelectedSlotMessage()
  local Slot = self.NewspaperMainUI ~= nil and nil ~= self.NewspaperMainUI.GetPadSelectedSlot and self.NewspaperMainUI:GetPadSelectedSlot() or nil
  if type(Slot) ~= "number" then
    return
  end
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.RemoveMessage then
    return
  end
  local bOk, Err = Newspaper:RemoveMessage(Slot)
  if not bOk then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:RemovePadSelectedSlotMessage] slot=%s error=%s", tostring(Slot), tostring(Err))
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(AUDIO_ID_UNLOAD)
end

function c_UMG_NewsPaper:_SetInfoListScrollEnabled(bEnabled)
  local List = self:_GetInfoListWidget()
  if nil == List or nil == List.SetIsPointerScrollingEnabled then
    return
  end
  List:SetIsPointerScrollingEnabled(true == bEnabled)
end

function c_UMG_NewsPaper:_RegisterListeners()
  self:_UnregisterListeners()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper then
    return
  end
  if nil ~= Newspaper.RegisterOnCompositionChanged then
    self.CompositionChangedBindID = Newspaper:RegisterOnCompositionChanged(self, self.OnCompositionChanged)
  end
  if nil ~= Newspaper.RegisterOnMessageDataUpdated then
    self.MessageDataUpdatedBindID = Newspaper:RegisterOnMessageDataUpdated(self, self.OnMessageDataUpdated)
  end
  if nil ~= Newspaper.RegisterOnPeriodChanged then
    self.PeriodChangedBindID = Newspaper:RegisterOnPeriodChanged(self, self.OnPeriodChanged)
  end
  if nil ~= Newspaper.RegisterOnCommentResult then
    self.CommentResultBindID = Newspaper:RegisterOnCommentResult(self, self.OnCommentResult)
  end
  if nil ~= Newspaper.RegisterOnPublishResult then
    self.PublishResultBindID = Newspaper:RegisterOnPublishResult(self, self.OnPublishResult)
  end
end

function c_UMG_NewsPaper:_UnregisterListeners()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil ~= Newspaper and nil ~= self.CompositionChangedBindID and nil ~= Newspaper.UnRegisterOnCompositionChanged then
    Newspaper:UnRegisterOnCompositionChanged(self.CompositionChangedBindID)
  end
  if nil ~= Newspaper and nil ~= self.MessageDataUpdatedBindID and nil ~= Newspaper.UnRegisterOnMessageDataUpdated then
    Newspaper:UnRegisterOnMessageDataUpdated(self.MessageDataUpdatedBindID)
  end
  if nil ~= Newspaper and nil ~= self.PeriodChangedBindID and nil ~= Newspaper.UnRegisterOnPeriodChanged then
    Newspaper:UnRegisterOnPeriodChanged(self.PeriodChangedBindID)
  end
  if nil ~= Newspaper and nil ~= self.CommentResultBindID and nil ~= Newspaper.UnRegisterOnCommentResult then
    Newspaper:UnRegisterOnCommentResult(self.CommentResultBindID)
  end
  if nil ~= Newspaper and nil ~= self.PublishResultBindID and nil ~= Newspaper.UnRegisterOnPublishResult then
    Newspaper:UnRegisterOnPublishResult(self.PublishResultBindID)
  end
  self.CompositionChangedBindID = nil
  self.MessageDataUpdatedBindID = nil
  self.PeriodChangedBindID = nil
  self.CommentResultBindID = nil
  self.PublishResultBindID = nil
end

function c_UMG_NewsPaper:OnCompositionChanged()
  self:_RefreshInfoList()
  if self.PublishFlowState ~= PublishFlowState.Requesting and self.PublishFlowState ~= PublishFlowState.Completed then
    self:_RefreshPaper()
  end
  self:_RefreshPublishState()
end

function c_UMG_NewsPaper:OnCommentResult(Slot, MessageID, Comment, CommentError)
  if type(Comment) ~= "table" then
    if nil ~= CommentError then
      _SP.Logger.LogWarn("[c_UMG_NewsPaper:OnCommentResult] slot=%s message=%s error=%s", tostring(Slot), tostring(MessageID), tostring(CommentError))
    end
    return
  end
  self:_ShowGreenComment(Comment)
end

function c_UMG_NewsPaper:_GetGreenBubbleDuration()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil ~= Newspaper and nil ~= Newspaper.GetGreenBubbleDuration then
    return Newspaper:GetGreenBubbleDuration()
  end
  local Config = Newspaper and Newspaper.SubModuleConfig and Newspaper.SubModuleConfig.NewspaperConfig
  return Config and Config.DefaultGreenBubbleDuration or 3
end

function c_UMG_NewsPaper:_ShowGreenComment(Comment)
  local TextID = Comment.Text or 0
  self:SetWidgetLuaBindingLocalizedText("Reply_Text_Detail_Text", type(TextID) == "number" and TextID or 0)
  local UITextID = self:_GetTextID()
  self:SetWidgetLuaBindingLocalizedText("Reply_Text_Name_Text", UITextID and UITextID.GreenCommentName or 0)
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local AvatarPath = nil ~= Newspaper and nil ~= Newspaper.GetGreenAvatarPath and Newspaper:GetGreenAvatarPath() or nil
  self:_LoadGreenCommentHead(AvatarPath)
  self.GreenCommentHideSeq = (self.GreenCommentHideSeq or 0) + 1
  self:SetWidgetLuaBindingValue("Reply_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local Reply = self.WidgetBP and self.WidgetBP.Reply
  self:_PlayGreenCommentReplyIn(Reply)
  self:_StartGreenCommentTimer()
end

function c_UMG_NewsPaper:_PlayGreenCommentReplyIn(Widget)
  if nil == Widget or nil == Widget.Reply1_In then
    return
  end
  self:StopUserWidgetAnimation(Widget, "Reply1_Out")
  self:StopUserWidgetAnimation(Widget, "Reply1_In")
  self:PlayUserWidgetAnimation({
    WidgetBP = Widget,
    AnimationName = "Reply1_In",
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  })
end

function c_UMG_NewsPaper:_StartGreenCommentTimer()
  self:_StopGreenCommentTimer()
  if self.ViewModel == nil or nil == self.ViewModel.StartTimer_Callback then
    return
  end
  self.GreenCommentTimerHandle = self.ViewModel:StartTimer_Callback(self:_GetGreenBubbleDuration(), self, self._HideGreenComment, {})
end

function c_UMG_NewsPaper:_StopGreenCommentTimer()
  if self.GreenCommentTimerHandle ~= nil and nil ~= self.ViewModel and nil ~= self.ViewModel.ClearTimer then
    self.ViewModel:ClearTimer(self.GreenCommentTimerHandle)
  end
  self.GreenCommentTimerHandle = nil
end

function c_UMG_NewsPaper:_HideGreenComment(bImmediate)
  self:_StopGreenCommentTimer()
  local Seq = (self.GreenCommentHideSeq or 0) + 1
  self.GreenCommentHideSeq = Seq
  if true == bImmediate or not self:_PlayGreenCommentOut(Seq) then
    self:_CollapseGreenComment()
  end
end

function c_UMG_NewsPaper:_PlayGreenCommentOut(Seq)
  local Reply = self.WidgetBP and self.WidgetBP.Reply
  if nil == Reply or nil == Reply.Reply1_Out then
    return false
  end
  self:StopUserWidgetAnimation(Reply, "Reply1_In")
  local bPlayed = self:PlayUserWidgetAnimation({
    WidgetBP = Reply,
    AnimationName = "Reply1_Out",
    LuaObject = self,
    Callback = self.OnGreenCommentOutAnimEnd,
    CallbackParams = {Seq},
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  })
  return true == bPlayed
end

function c_UMG_NewsPaper:OnGreenCommentOutAnimEnd(Seq)
  if Seq ~= self.GreenCommentHideSeq then
    return
  end
  self:_CollapseGreenComment()
end

function c_UMG_NewsPaper:_CollapseGreenComment()
  self:_ReleaseGreenCommentIcon()
  self:SetWidgetLuaBindingValue("Reply_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_NewsPaper:_LoadGreenCommentHead(IconPath)
  self:_ReleaseGreenCommentIcon()
  if type(IconPath) ~= "string" or "" == IconPath or self.IconLoader == nil then
    return
  end
  local Handle = self.IconLoader:LoadIcon(IconPath, self, self.OnGreenCommentHeadLoaded, {
    Seq = self.GreenCommentIconSeq
  })
  if nil ~= Handle then
    self.GreenCommentIconHandle = Handle
  end
end

function c_UMG_NewsPaper:_ReleaseGreenCommentIcon()
  local Handle = self.GreenCommentIconHandle
  self.GreenCommentIconHandle = nil
  self.GreenCommentIconSeq = (self.GreenCommentIconSeq or 0) + 1
  if nil ~= self.IconLoader and nil ~= Handle then
    self.IconLoader:ReleaseHandle(Handle)
  end
end

function c_UMG_NewsPaper:OnGreenCommentHeadLoaded(Texture, UserData)
  self.GreenCommentIconHandle = nil
  if type(UserData) ~= "table" or self.GreenCommentIconSeq ~= UserData.Seq or nil == Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Reply_ReplyHead_Img_Head_SetBrushFromTexture", Texture)
end

function c_UMG_NewsPaper:_ReleasePublishReplyHeads()
  local Handles = self.PublishReplyIconHandles
  local Seqs = self.PublishReplyIconSeqs
  if type(Handles) ~= "table" then
    return
  end
  for Index, Handle in pairs(Handles) do
    if type(Seqs) == "table" then
      Seqs[Index] = (Seqs[Index] or 0) + 1
    end
    if self.IconLoader ~= nil and nil ~= Handle then
      self.IconLoader:ReleaseHandle(Handle)
    end
    Handles[Index] = nil
  end
end

function c_UMG_NewsPaper:_LoadPublishReplyHead(Index, IconPath)
  if type(Index) ~= "number" or nil == PUBLISH_REPLY_HEAD_BINDINGS[Index] then
    return
  end
  self.PublishReplyIconHandles = self.PublishReplyIconHandles or {}
  self.PublishReplyIconSeqs = self.PublishReplyIconSeqs or {}
  local OldHandle = self.PublishReplyIconHandles[Index]
  self.PublishReplyIconSeqs[Index] = (self.PublishReplyIconSeqs[Index] or 0) + 1
  self.PublishReplyIconHandles[Index] = nil
  if nil ~= self.IconLoader and nil ~= OldHandle then
    self.IconLoader:ReleaseHandle(OldHandle)
  end
  if type(IconPath) ~= "string" or "" == IconPath or nil == self.IconLoader then
    return
  end
  local Seq = self.PublishReplyIconSeqs[Index]
  local Handle = self.IconLoader:LoadIcon(IconPath, self, self.OnPublishReplyHeadLoaded, {Index = Index, Seq = Seq})
  if nil ~= Handle and self.PublishReplyIconSeqs[Index] == Seq then
    self.PublishReplyIconHandles[Index] = Handle
  end
end

function c_UMG_NewsPaper:OnPublishReplyHeadLoaded(Texture, UserData)
  if type(UserData) ~= "table" or type(UserData.Index) ~= "number" then
    return
  end
  local Index = UserData.Index
  if self.PublishReplyIconHandles ~= nil then
    self.PublishReplyIconHandles[Index] = nil
  end
  if nil == self.PublishReplyIconSeqs or self.PublishReplyIconSeqs[Index] ~= UserData.Seq or nil == Texture then
    return
  end
  local Binding = PUBLISH_REPLY_HEAD_BINDINGS[Index]
  if nil ~= Binding then
    self:SetWidgetLuaBindingValue(Binding, Texture)
  end
end

function c_UMG_NewsPaper:OnPeriodChanged(OldPeriodID, NewPeriodID)
  self:_RefreshPaperPeriod()
end

function c_UMG_NewsPaper:OnMessageDataUpdated(Reason, ResultCode)
  if "full" == Reason and 0 == ResultCode and self.PublishFlowState ~= PublishFlowState.Completed then
    self:_SetPublishFlowState(PublishFlowState.None)
    self:_EnsureCompositionSession()
    self:_RefreshPaper()
  end
  self:_RefreshInfoList()
  self:_RefreshPublishState()
end

function c_UMG_NewsPaper:_GetPublishButton()
  local RightList = self.WidgetBP and self.WidgetBP.RightList
  return RightList and RightList.Btn_Ok or nil
end

function c_UMG_NewsPaper:_GetTextID()
  return self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.TextID
end

function c_UMG_NewsPaper:_RefreshPublishState()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local State = nil ~= Newspaper and nil ~= Newspaper.GetPublicationState and Newspaper:GetPublicationState() or nil
  local bPublished = type(State) == "table" and State.bPublished == true
  if bPublished then
    self:_SetPublishButtonState(true, false)
    self:_RefreshPublishCountdownText()
    self:_StartPublishCountdownTimer()
    return
  end
  self:_StopPublishCountdownTimer()
  local bCanPublish = self:_IsCompositionReady()
  self:_SetPublishButtonState(false, not bCanPublish)
  local TextID = self:_GetTextID()
  local LabelID = 0
  if nil ~= TextID then
    LabelID = bCanPublish and TextID.ConfirmPublish or TextID.UnfinishedEdit
  end
  self:SetWidgetLuaBindingLocalizedText("RightList_Btn_Ok_Text_BtnOk_Text", LabelID)
end

function c_UMG_NewsPaper:BindEvent_RightList_Btn_Ok_Btn_Ok_OnClicked()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local State = nil ~= Newspaper and nil ~= Newspaper.GetPublicationState and Newspaper:GetPublicationState() or nil
  if type(State) == "table" and State.bPublished == true then
    return
  end
  if self:_IsCompositionReady() then
    self:_TryShowPublishConfirm()
    return
  end
  local TextID = self:_GetTextID()
  local ContentID = TextID and TextID.UnfinishedEdit or 0
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup or nil == Popup.ShowToastWidgetByID or 0 == ContentID then
    return
  end
  Popup:ShowToastWidgetByID(ContentID)
end

function c_UMG_NewsPaper:_TryShowPublishConfirm()
  if self.bPublishConfirmShowing then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  local PopupSystem = Popup and Popup:GetSubModuleSystem("PopupSystem")
  if nil == PopupSystem or nil == PopupSystem.OnOpenDialog then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_TryShowPublishConfirm] PopupSystem missing")
    return
  end
  local TextID = self:_GetTextID()
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(TextID and TextID.ExitConfirmTitle or 0)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(TextID and TextID.ConfirmPublishContent or 0)
  args.luaObject = self
  args.confirmCallBack = self.OnPublishConfirm
  args.cancelCallBack = self.OnPublishConfirmCancel
  args.closeCallBack = self.OnPublishConfirmCancel
  self.bPublishConfirmShowing = true
  PopupSystem:OnOpenDialog(args)
end

function c_UMG_NewsPaper:OnPublishConfirm()
  self.bPublishConfirmShowing = false
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.Publish then
    return
  end
  if self.PublishFlowState == PublishFlowState.Requesting or self.PublishFlowState == PublishFlowState.Completed then
    return
  end
  self:_SetPublishFlowState(PublishFlowState.Requesting)
  if nil ~= self.NewspaperMainUI then
    self.NewspaperMainUI:TrackDataReport_Newspaper_NewspaperPublish()
  end
  local bOk, Err = Newspaper:Publish()
  if true ~= bOk and self.PublishFlowState == PublishFlowState.Requesting then
    self:_SetPublishFlowState(PublishFlowState.None)
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:OnPublishConfirm] %s", tostring(Err))
  end
end

function c_UMG_NewsPaper:OnPublishResult(bSuccess, ResultCode, IssueView, LocalError)
  if self.PublishFlowState ~= PublishFlowState.Requesting then
    return
  end
  if true ~= bSuccess or type(IssueView) ~= "table" then
    self:_SetPublishFlowState(PublishFlowState.None)
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:OnPublishResult] result=%s error=%s", tostring(ResultCode), tostring(LocalError))
    return
  end
  self:_SetPublishFlowState(PublishFlowState.Completed)
  self:_PresentPublishResult(IssueView)
end

function c_UMG_NewsPaper:_SetPublishFlowState(State)
  self.PublishFlowState = State
  if State ~= PublishFlowState.None then
    local Paper = self:_GetPaperController()
    if nil ~= Paper and nil ~= Paper._ClearPadSelectedSlot then
      Paper:_ClearPadSelectedSlot()
    elseif nil ~= self.NewspaperMainUI and nil ~= self.NewspaperMainUI.SetPadSelectedSlot then
      self.NewspaperMainUI:SetPadSelectedSlot(nil)
    end
  end
  if State == PublishFlowState.Requesting then
    self:_CancelNewspaperDrag()
    return
  end
  if State == PublishFlowState.None then
    self:_ReleasePublishReplyHeads()
  end
  if State ~= PublishFlowState.None and State ~= PublishFlowState.Completed then
    return
  end
  local bCompleted = State == PublishFlowState.Completed
  local MainVisibility = bCompleted and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  local PublishVisibility = bCompleted and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Panel_Main_Visibility", MainVisibility)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", MainVisibility)
  self:SetWidgetLuaBindingValue("Panel_Publish_Visibility", PublishVisibility)
  self:SetWidgetLuaBindingValue("Panel_Publish_Reply_Visibility", PublishVisibility)
  self:SetWidgetLuaBindingValue("Btn_Ok_Visibility", PublishVisibility)
  if nil ~= self.WidgetBP then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, bCompleted and 2 or 1, true)
  end
end

function c_UMG_NewsPaper:_PresentPublishResult(IssueView)
  self:_ShowPublishedPaper(IssueView)
  self:_InitPublishReplies(IssueView)
  self:PlayAnimation("Publish_In")
end

function c_UMG_NewsPaper:_ShowPublishedPaper(IssueView)
  local Paper = self:_GetPaperController()
  if nil == Paper or nil == Paper.SetPaperData or type(IssueView) ~= "table" then
    return
  end
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local MessageIDs = IssueView.MessageIDs
  local SlotDatas = {}
  if nil ~= Newspaper and nil ~= Newspaper.GetMessageDisplayData and type(MessageIDs) == "table" then
    for Index = 1, self:_GetPaperSlotCount() do
      local MessageID = MessageIDs[Index]
      if type(MessageID) == "number" and MessageID > 0 then
        SlotDatas[Index] = Newspaper:GetMessageDisplayData(MessageID, Index)
      end
    end
  end
  Paper:SetPaperData(IssueView.PeriodID or 0, SlotDatas)
  if nil ~= Paper.HideAllCheckButtons then
    Paper:HideAllCheckButtons()
  end
  self.PaperSlotDatas = SlotDatas
end

function c_UMG_NewsPaper:_InitPublishReplies(IssueView)
  local Feedbacks = type(IssueView) == "table" and IssueView.FeedbackConfigs or {}
  local Newspaper = self:GetOtherSubModule("Newspaper")
  self:_ReleasePublishReplyHeads()
  for Index, Binding in ipairs(PUBLISH_REPLY_TEXT_BINDINGS) do
    local Feedback = type(Feedbacks) == "table" and Feedbacks[Index] or nil
    local TextID = type(Feedback) == "table" and Feedback.Text or 0
    if type(TextID) == "number" and TextID > 0 then
      self:SetWidgetLuaBindingLocalizedText(Binding, TextID)
    else
      self:SetWidgetLuaBindingValue(Binding, "")
    end
    local AvatarPath = nil ~= Newspaper and nil ~= Newspaper.GetPublishNpcAvatarPath and Newspaper:GetPublishNpcAvatarPath(Index) or nil
    self:_LoadPublishReplyHead(Index, AvatarPath)
  end
end

function c_UMG_NewsPaper:OnPublishConfirmCancel()
  self.bPublishConfirmShowing = false
end

function c_UMG_NewsPaper:_RefreshPublishCountdownText()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local Remain = nil ~= Newspaper and nil ~= Newspaper.GetCurrentPeriodCountdown and Newspaper:GetCurrentPeriodCountdown() or 0
  if type(Remain) ~= "number" then
    Remain = 0
  end
  local TimeText = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(Remain, 3) or ""
  local TextID = self:_GetTextID()
  local TemplateID = TextID and TextID.WaitRefresh or 0
  local Template = _SP.MultiLanguageManager:GetLanguageTransData(TemplateID) or ""
  self:SetWidgetLuaBindingValue("RightList_Btn_Ok_Text_BtnOk_Text", string.gsub(Template, "{0}", TimeText))
end

function c_UMG_NewsPaper:_IsCompositionReady()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.GetSlotComposition then
    return false
  end
  local Config = Newspaper.SubModuleConfig and Newspaper.SubModuleConfig.NewspaperConfig
  local EmptyMessageID = Config and Config.EmptyMessageID or 0
  local SlotCount = Config and Config.SlotCount or 4
  local Slots = Newspaper:GetSlotComposition()
  if type(Slots) ~= "table" then
    return false
  end
  for Index = 1, SlotCount do
    local MessageID = Slots[Index]
    if type(MessageID) ~= "number" or MessageID == EmptyMessageID then
      return false
    end
  end
  return true
end

function c_UMG_NewsPaper:_SetPublishButtonState(bWaitingRefresh, bDisable)
  local Button = self:_GetPublishButton()
  if nil == Button then
    return
  end
  if bWaitingRefresh then
    if nil ~= Button.WBPSetDisableNotHit then
      Button:WBPSetDisableNotHit(true)
    end
    return
  end
  if nil ~= Button.WBPSetDisable then
    Button:WBPSetDisable(true == bDisable)
  end
end

function c_UMG_NewsPaper:_StartPublishCountdownTimer()
  if self.PublishCountdownTimer ~= nil and self.PublishCountdownTimer:IsStart() then
    return
  end
  self.PublishCountdownTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.PublishCountdownTimer:Bind(self, self.OnPublishCountdownTick)
  if nil == self.PublishCountdownTickHandle then
    self.PublishCountdownTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnPublishCountdownCoreTick)
  end
  self.PublishCountdownTimer:Start(true, 1)
end

function c_UMG_NewsPaper:_StopPublishCountdownTimer()
  if self.PublishCountdownTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PublishCountdownTickHandle)
    self.PublishCountdownTickHandle = nil
  end
  if nil ~= self.PublishCountdownTimer then
    self.PublishCountdownTimer:UnBind()
    self.PublishCountdownTimer = nil
  end
end

function c_UMG_NewsPaper:OnPublishCountdownCoreTick(DeltaTime)
  if self.PublishCountdownTimer ~= nil and self.PublishCountdownTimer:IsStart() then
    self.PublishCountdownTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_NewsPaper:OnPublishCountdownTick()
  self:_RefreshPublishCountdownText()
end

function c_UMG_NewsPaper:_IsSameInfoListMessageOrder(Left, Right)
  if type(Left) ~= "table" or type(Right) ~= "table" or #Left ~= #Right then
    return false
  end
  for Index = 1, #Left do
    local LeftMessage = Left[Index]
    local RightMessage = Right[Index]
    local LeftID = type(LeftMessage) == "table" and LeftMessage.ID or nil
    local RightID = type(RightMessage) == "table" and RightMessage.ID or nil
    if LeftID ~= RightID then
      return false
    end
  end
  return true
end

function c_UMG_NewsPaper:_RefreshInfoList(bInit)
  local Messages = self:_CollectInfoListMessages()
  if true ~= bInit and self:_IsSameInfoListMessageOrder(self.InfoListMessages, Messages) then
    return
  end
  self:_ReleaseAllInfoListEntries()
  self.InfoListMessages = Messages
  self:_RefreshPaperNavigationContexts()
  local List = self:_GetInfoListWidget()
  if nil == List then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_RefreshInfoList] UniFallView_RightList missing")
    return
  end
  local Count = #self.InfoListMessages
  local ListLen = List.GetEntryListNum and List:GetEntryListNum() or 0
  if ListLen <= 0 then
    List:BP_SetListItems(Count)
  elseif Count ~= ListLen then
    List:BP_ResetItems(Count)
  elseif List.ResetAllItems then
    List:ResetAllItems()
  end
  if true == bInit then
    if Count > 0 and nil ~= List.BP_SetSelectedItem then
      List:BP_SetSelectedItem(0)
    end
    self:_TryScrollInfoListToPendingMessage()
  end
  local bEmpty = 0 == #self.InfoListMessages
  local ListVis = bEmpty and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  local EmptyVis = bEmpty and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("RightList_Panel_Normal_Visibility", ListVis)
  self:SetWidgetLuaBindingValue("RightList_VB_Empty_Visibility", EmptyVis)
  self:_RefreshInfoListShadow()
end

function c_UMG_NewsPaper:_TryScrollInfoListToPendingMessage()
  local MessageID = self.ScrollToMessageID
  if type(MessageID) ~= "number" or MessageID <= 0 then
    return
  end
  local Messages = self.InfoListMessages
  if type(Messages) ~= "table" or 0 == #Messages then
    return
  end
  local ListIndex
  for Index, Message in ipairs(Messages) do
    if type(Message) == "table" and Message.ID == MessageID then
      ListIndex = Index - 1
      break
    end
  end
  if nil == ListIndex then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_TryScrollInfoListToPendingMessage] message not in right list, MessageID=%s", tostring(MessageID))
    self.ScrollToMessageID = nil
    return
  end
  local List = self:_GetInfoListWidget()
  if nil == List then
    return
  end
  if nil ~= List.BP_ScrollItemIntoView then
    List:BP_ScrollItemIntoView(ListIndex)
  end
  if nil ~= List.BP_SetSelectedItem then
    List:BP_SetSelectedItem(ListIndex)
  end
  self.ScrollToMessageID = nil
end

function c_UMG_NewsPaper:_CollectInfoListMessages()
  local Result = {}
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.GetAvailableMessages then
    return Result
  end
  local Placed = {}
  local Config = Newspaper.SubModuleConfig and Newspaper.SubModuleConfig.NewspaperConfig
  local EmptyMessageID = Config and Config.EmptyMessageID or 0
  local Slots = nil ~= Newspaper.GetSlotComposition and Newspaper:GetSlotComposition() or {}
  if type(Slots) == "table" then
    for _, MessageID in ipairs(Slots) do
      if type(MessageID) == "number" and MessageID ~= EmptyMessageID then
        Placed[MessageID] = true
      end
    end
  end
  local Available = Newspaper:GetAvailableMessages()
  if type(Available) ~= "table" then
    return Result
  end
  for _, Message in ipairs(Available) do
    if type(Message) == "table" and not Placed[Message.ID] then
      Result[#Result + 1] = Message
    end
  end
  return Result
end

function c_UMG_NewsPaper:_SetEntryText(Widget, TextID)
  if nil == Widget or nil == Widget.SetText then
    return
  end
  if type(TextID) ~= "number" or TextID <= 0 then
    Widget:SetText("")
    return
  end
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
  Widget:SetText(UE.USPFunctionLibrary.NamedFormatText_CPP(Text, _SP.LocalizeUtil.GetScenarioArgs()))
end

function c_UMG_NewsPaper:_OnInfoListEntryInitialized(EntryIndex, EntryWidget)
  local Index = tonumber(EntryIndex)
  if nil == Index or nil == EntryWidget then
    return
  end
  Index = math.floor(Index)
  local Message = self.InfoListMessages and self.InfoListMessages[Index + 1]
  self:_ApplyInfoListEntryContent(EntryWidget, Message, Index)
  self:_BindInfoCheck(Index, EntryWidget)
  self:_BindInfoGamepadClick(Index, EntryWidget)
  self:_BindInfoDrag(Index, EntryWidget, Message and Message.ID)
end

function c_UMG_NewsPaper:_ApplyInfoListEntryContent(EntryWidget, Message, TagListIndex)
  if nil == EntryWidget then
    return
  end
  local Config = Message and Message.Config
  self:_SetEntryText(EntryWidget.Text_Title, Config and Config.Title)
  self:_SetEntryText(EntryWidget.Text_Detail, Config and Config.Content)
  self:_SetInfoEntryShown(EntryWidget, true)
  local bDragVisual = TagListIndex == DRAG_VISUAL_TAG_INDEX
  if bDragVisual then
    self.DragVisualMessage = Message
  end
  if nil ~= EntryWidget.Img_DragSl and nil ~= EntryWidget.Img_DragSl.SetVisibility then
    local DragSlVis = bDragVisual and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    EntryWidget.Img_DragSl:SetVisibility(DragSlVis)
  end
  self:_BindInfoTagList(TagListIndex, EntryWidget, Config)
end

function c_UMG_NewsPaper:_SetInfoEntryShown(EntryWidget, bShown)
  if nil == EntryWidget then
    return
  end
  local NormalVis = bShown and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local NoneVis = bShown and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  if nil ~= EntryWidget.Panel_Normal and nil ~= EntryWidget.Panel_Normal.SetVisibility then
    EntryWidget.Panel_Normal:SetVisibility(NormalVis)
  end
  if nil ~= EntryWidget.Panel_None and nil ~= EntryWidget.Panel_None.SetVisibility then
    EntryWidget.Panel_None:SetVisibility(NoneVis)
  end
end

function c_UMG_NewsPaper:_FindInfoListMessage(MessageID)
  local Messages = self.InfoListMessages
  if type(Messages) ~= "table" then
    return nil
  end
  for _, Message in ipairs(Messages) do
    if type(Message) == "table" and Message.ID == MessageID then
      return Message
    end
  end
  return nil
end

function c_UMG_NewsPaper:_OnInfoListEntryReleased(EntryIndex, EntryWidget)
  local Index = tonumber(EntryIndex)
  if nil == Index then
    return
  end
  Index = math.floor(Index)
  if nil == EntryWidget then
    local List = self:_GetInfoListWidget()
    EntryWidget = List and List.GetEntryWidgetFromItem and List:GetEntryWidgetFromItem(Index) or nil
  end
  if nil ~= EntryWidget and nil ~= EntryWidget.Panel_Focus and nil ~= EntryWidget.Panel_Focus.SetVisibility then
    EntryWidget.Panel_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if nil ~= EntryWidget and nil ~= EntryWidget.UMG_InputPrompt and nil ~= EntryWidget.UMG_InputPrompt.SetVisibility then
    EntryWidget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:_UnbindInfoTagList(Index)
  self:_UnbindInfoCheck(Index)
  self:_UnbindInfoGamepadClick(Index)
  self:_UnbindInfoDrag(Index)
end

function c_UMG_NewsPaper:_BindInfoTagList(ListIndex, EntryWidget, Config)
  self:_UnbindInfoTagList(ListIndex)
  local TagList = EntryWidget.UniFallView_Tag
  if nil == TagList or nil == TagList.BP_SetListItems or nil == TagList.BP_OnEntryInitialized then
    return
  end
  local Tags = Config and type(Config.Tags) == "table" and Config.Tags or {}
  self.InfoTagBinds = self.InfoTagBinds or {}
  self.InfoTagBinds[ListIndex] = {
    InitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(TagList.BP_OnEntryInitialized, self, self.OnInfoTagEntryInitialized, ListIndex),
    ReleaseHandle = nil ~= TagList.BP_OnEntryReleased and _SP.DelegateEntry:RegisterEntryInitializedDelegate(TagList.BP_OnEntryReleased, self, self.OnInfoTagEntryReleased, ListIndex) or nil
  }
  TagList:BP_SetListItems(#Tags)
end

function c_UMG_NewsPaper:_BindInfoCheck(ListIndex, EntryWidget)
  self:_UnbindInfoCheck(ListIndex)
  local Button = EntryWidget and EntryWidget.Btn_Check
  local ClickEvent = Button and (Button.ButtonClickedEvent or Button.OnClicked)
  if nil == ClickEvent then
    return
  end
  self.InfoCheckBinds = self.InfoCheckBinds or {}
  self.InfoCheckBinds[ListIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickEvent, self, self.OnInfoListCheckClicked, ListIndex)
end

function c_UMG_NewsPaper:_UnbindInfoCheck(ListIndex)
  local BindID = self.InfoCheckBinds and self.InfoCheckBinds[ListIndex]
  if nil == BindID then
    return
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  self.InfoCheckBinds[ListIndex] = nil
end

function c_UMG_NewsPaper:_BindInfoGamepadClick(ListIndex, EntryWidget)
  self:_UnbindInfoGamepadClick(ListIndex)
  local Button = EntryWidget and EntryWidget.Btn_Gamepad_Click
  local ClickEvent = Button and (Button.OnClicked or Button.ButtonClickedEvent)
  if nil == ClickEvent then
    return
  end
  self.InfoClickBinds = self.InfoClickBinds or {}
  self.InfoClickBinds[ListIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickEvent, self, self.OnInfoGamepadClickClicked, ListIndex)
end

function c_UMG_NewsPaper:_UnbindInfoGamepadClick(ListIndex)
  local BindID = self.InfoClickBinds and self.InfoClickBinds[ListIndex]
  if nil == BindID then
    return
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  self.InfoClickBinds[ListIndex] = nil
end

function c_UMG_NewsPaper:OnInfoGamepadClickClicked(DelegateID, ListIndex)
  if _SP.GameSettingSystem:GetCurrentInputDevice() ~= UE.EHardwareDevicePrimaryType.Gamepad then
    return
  end
  local Index = tonumber(ListIndex)
  if nil == Index then
    return
  end
  local Message = self.InfoListMessages and self.InfoListMessages[math.floor(Index) + 1]
  local MessageID = type(Message) == "table" and Message.ID or nil
  local Slot = nil ~= self.NewspaperMainUI and nil ~= self.NewspaperMainUI.GetPadSelectedSlot and self.NewspaperMainUI:GetPadSelectedSlot() or nil
  if type(MessageID) ~= "number" or type(Slot) ~= "number" then
    return
  end
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.PlaceMessage or nil == Newspaper.ReplaceMessage then
    return
  end
  self:_EnsureCompositionSession()
  local Config = Newspaper.SubModuleConfig and Newspaper.SubModuleConfig.NewspaperConfig
  local EmptyMessageID = Config and Config.EmptyMessageID or 0
  local Slots = nil ~= Newspaper.GetSlotComposition and Newspaper:GetSlotComposition() or {}
  local Current = type(Slots) == "table" and Slots[Slot] or nil
  local bEmpty = type(Current) ~= "number" or Current == EmptyMessageID
  local bOk, Err
  if bEmpty then
    bOk, Err = Newspaper:PlaceMessage(Slot, MessageID)
  else
    bOk, Err = Newspaper:ReplaceMessage(Slot, MessageID)
  end
  if not bOk then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:OnInfoGamepadClickClicked] slot=%s message=%s error=%s", tostring(Slot), tostring(MessageID), tostring(Err))
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(AUDIO_ID_PLACE_OR_REPLACE)
  local Paper = self.WidgetBP and self.WidgetBP.Paper
  local Item = Paper and Paper[string.format("Item%d", Slot)]
  if nil ~= Item then
    _SP.UIManager:SwitchFocus(Item)
  end
end

function c_UMG_NewsPaper:OnInfoListCheckClicked(DelegateID, ListIndex)
  local Index = tonumber(ListIndex)
  if nil == Index then
    return
  end
  local Message = self.InfoListMessages and self.InfoListMessages[math.floor(Index) + 1]
  if type(Message) ~= "table" then
    return
  end
  local NewspaperUI = self:GetParentSubModule()
  if nil == NewspaperUI or nil == NewspaperUI.OpenNewspaperPopup then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:OnInfoListCheckClicked] OpenNewspaperPopup missing")
    return
  end
  NewspaperUI:OpenNewspaperPopup(Message)
end

function c_UMG_NewsPaper:_UnbindInfoTagList(ListIndex)
  local BindInfo = self.InfoTagBinds and self.InfoTagBinds[ListIndex]
  if nil ~= BindInfo then
    if nil ~= BindInfo.InitHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.InitHandle)
    end
    if nil ~= BindInfo.ReleaseHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.ReleaseHandle)
    end
    self.InfoTagBinds[ListIndex] = nil
  end
  local Handles = self.InfoTagIconHandles and self.InfoTagIconHandles[ListIndex]
  if type(Handles) == "table" then
    for TagIndex in pairs(Handles) do
      self:_ReleaseInfoTagIcon(ListIndex, TagIndex)
    end
    self.InfoTagIconHandles[ListIndex] = nil
  end
  if nil ~= self.InfoTagIconSeqs then
    self.InfoTagIconSeqs[ListIndex] = nil
  end
end

function c_UMG_NewsPaper:_ReleaseAllInfoListEntries()
  local Binds = self.InfoTagBinds
  if type(Binds) ~= "table" then
    return
  end
  for ListIndex in pairs(Binds) do
    self:_OnInfoListEntryReleased(ListIndex)
  end
end

function c_UMG_NewsPaper:_ReleaseInfoTagIcon(ListIndex, TagIndex)
  if self.InfoTagIconSeqs ~= nil and self.InfoTagIconSeqs[ListIndex] ~= nil then
    self.InfoTagIconSeqs[ListIndex][TagIndex] = (self.InfoTagIconSeqs[ListIndex][TagIndex] or 0) + 1
  end
  local Handles = self.InfoTagIconHandles and self.InfoTagIconHandles[ListIndex]
  if type(Handles) ~= "table" then
    return
  end
  local Handle = Handles[TagIndex]
  if nil ~= self.IconLoader and nil ~= Handle then
    self.IconLoader:ReleaseHandle(Handle)
  end
  Handles[TagIndex] = nil
end

function c_UMG_NewsPaper:OnInfoTagEntryInitialized(DelegateID, EntryIndex, EntryWidget, ListIndex)
  if nil == EntryWidget then
    return
  end
  local TagIndex = tonumber(EntryIndex)
  if nil == TagIndex then
    return
  end
  TagIndex = math.floor(TagIndex)
  self:_ReleaseInfoTagIcon(ListIndex, TagIndex)
  local Message
  if ListIndex == DRAG_VISUAL_TAG_INDEX then
    Message = self.DragVisualMessage
  else
    Message = self.InfoListMessages and self.InfoListMessages[ListIndex + 1]
  end
  local Tags = Message and Message.Config and Message.Config.Tags
  local TagID = type(Tags) == "table" and Tags[TagIndex + 1] or nil
  if type(TagID) ~= "number" or TagID <= 0 then
    return
  end
  local TagRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Newspaper_Tag, TagID)
  if nil == TagRow then
    return
  end
  if type(TagRow.BgColor) == "string" and TagRow.BgColor ~= "" and nil ~= EntryWidget.Img_Tag_Bg and nil ~= EntryWidget.Img_Tag_Bg.SetColorAndOpacity then
    local Color = _SP.UIUtil.HexToFLinearColor(TagRow.BgColor)
    if nil ~= Color then
      EntryWidget.Img_Tag_Bg:SetColorAndOpacity(Color)
    end
  end
  local IconPath = TagRow.IconPath
  if type(IconPath) ~= "string" or "" == IconPath or nil == self.IconLoader or nil == EntryWidget.Img_Icon then
    return
  end
  self.InfoTagIconSeqs = self.InfoTagIconSeqs or {}
  self.InfoTagIconSeqs[ListIndex] = self.InfoTagIconSeqs[ListIndex] or {}
  local Seq = (self.InfoTagIconSeqs[ListIndex][TagIndex] or 0) + 1
  self.InfoTagIconSeqs[ListIndex][TagIndex] = Seq
  local Handle = self.IconLoader:LoadIcon(IconPath, self, self.OnInfoTagIconLoaded, {
    ListIndex = ListIndex,
    TagIndex = TagIndex,
    Seq = Seq
  })
  self.InfoTagIconHandles = self.InfoTagIconHandles or {}
  self.InfoTagIconHandles[ListIndex] = self.InfoTagIconHandles[ListIndex] or {}
  if nil ~= Handle then
    self.InfoTagIconHandles[ListIndex][TagIndex] = Handle
  end
end

function c_UMG_NewsPaper:OnInfoTagEntryReleased(DelegateID, EntryIndex, EntryWidget, ListIndex)
  local TagIndex = tonumber(EntryIndex)
  if nil == TagIndex then
    return
  end
  self:_ReleaseInfoTagIcon(ListIndex, math.floor(TagIndex))
end

function c_UMG_NewsPaper:OnInfoTagIconLoaded(Texture, UserData)
  if type(UserData) ~= "table" then
    return
  end
  local ListIndex = UserData.ListIndex
  local TagIndex = UserData.TagIndex
  if self.InfoTagIconHandles ~= nil and self.InfoTagIconHandles[ListIndex] ~= nil then
    self.InfoTagIconHandles[ListIndex][TagIndex] = nil
  end
  if nil == self.InfoTagIconSeqs or nil == self.InfoTagIconSeqs[ListIndex] or self.InfoTagIconSeqs[ListIndex][TagIndex] ~= UserData.Seq then
    return
  end
  if nil == Texture then
    return
  end
  local TagList
  if ListIndex == DRAG_VISUAL_TAG_INDEX then
    local DropBP = self.DragPayload and self.DragPayload.DropBP
    TagList = DropBP and DropBP.UniFallView_Tag
  else
    local List = self:_GetInfoListWidget()
    local Item = List and List.GetEntryWidgetFromItem and List:GetEntryWidgetFromItem(ListIndex)
    TagList = Item and Item.UniFallView_Tag
  end
  local EntryWidget = TagList and TagList.GetEntryWidgetFromItem and TagList:GetEntryWidgetFromItem(TagIndex)
  if nil ~= EntryWidget and nil ~= EntryWidget.Img_Icon and nil ~= EntryWidget.Img_Icon.SetBrushFromTexture then
    EntryWidget.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_NewsPaper:_EnsureCompositionSession()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.BeginComposition then
    return
  end
  if nil ~= Newspaper.IsCompositionActive and Newspaper:IsCompositionActive() then
    return
  end
  local bOk, Err = Newspaper:BeginComposition()
  if not bOk then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_EnsureCompositionSession] %s", tostring(Err))
  end
end

function c_UMG_NewsPaper:_SetDragTipsVisible(bVisible)
  local PanelVis = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("RightList_Panel_DragTips_Visibility", PanelVis)
end

function c_UMG_NewsPaper:_SetDragHitVisible(bVisible)
  local HitVis = bVisible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Canvas_DragHit_Visibility", HitVis)
end

function c_UMG_NewsPaper:_AddDragDelegate(Binds, Delegate, Func, ...)
  if nil == Delegate then
    return
  end
  Binds[#Binds + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Delegate, self, Func, ...)
end

function c_UMG_NewsPaper:_BindInfoDrag(ListIndex, EntryWidget, MessageID)
  self:_UnbindInfoDrag(ListIndex)
  local Button = EntryWidget and EntryWidget.Btn_ClickArea
  if nil == Button or type(MessageID) ~= "number" then
    return
  end
  local Binds = {}
  local PressedWidget = EntryWidget
  local PressedMessageID = MessageID
  self:_AddDragDelegate(Binds, Button.OnPressed, function(Controller)
    Controller:OnInfoDragPressed(nil, PressedWidget, PressedMessageID)
  end)
  self.InfoDragBinds = self.InfoDragBinds or {}
  self.InfoDragBinds[ListIndex] = Binds
end

function c_UMG_NewsPaper:_UnbindInfoDrag(ListIndex)
  local Binds = self.InfoDragBinds and self.InfoDragBinds[ListIndex]
  if type(Binds) ~= "table" then
    return
  end
  for _, BindID in ipairs(Binds) do
    if nil ~= BindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
    end
  end
  self.InfoDragBinds[ListIndex] = nil
end

function c_UMG_NewsPaper:_StartInfoDrag(EntryWidget, MessageID, Visual)
  self.DragJudgeRegion = nil
  self.DragJudgeContext = nil
  self.DragPayload = {
    MessageID = MessageID,
    EntryWidget = EntryWidget,
    DropBP = Visual
  }
  self:_SetInfoEntryShown(EntryWidget, false)
  self:_SetDragHitVisible(true)
  self:_SetInfoListScrollEnabled(false)
end

function c_UMG_NewsPaper:_FinishInfoDrag()
  local Payload = self.DragPayload
  self:_UnbindInfoTagList(DRAG_VISUAL_TAG_INDEX)
  self.DragVisualMessage = nil
  if type(Payload) == "table" then
    self:_SetInfoEntryShown(Payload.EntryWidget, true)
  end
  self.DragPayload = nil
  self:_SetDragHitVisible(false)
  self:_SetInfoListScrollEnabled(true)
end

function c_UMG_NewsPaper:_FinishActiveDrag()
  local Payload = self.DragPayload
  if type(Payload) == "table" and type(Payload.SourceSlot) == "number" then
    self:_FinishPaperDrag()
    return
  end
  self:_FinishInfoDrag()
end

function c_UMG_NewsPaper:_GetPaperItem(Slot)
  local Paper = self:_GetPaperController()
  local Root = Paper and Paper.WidgetBP
  return Root and Root["Item" .. tostring(Slot)] or nil
end

function c_UMG_NewsPaper:_GetPaperSlotMessageID(Slot)
  if type(Slot) ~= "number" then
    return nil
  end
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.GetSlotComposition then
    return nil
  end
  local Config = Newspaper.SubModuleConfig and Newspaper.SubModuleConfig.NewspaperConfig
  local EmptyMessageID = Config and Config.EmptyMessageID or 0
  local Slots = Newspaper:GetSlotComposition()
  local MessageID = type(Slots) == "table" and Slots[Slot] or nil
  if type(MessageID) ~= "number" or MessageID == EmptyMessageID then
    return nil
  end
  return MessageID
end

function c_UMG_NewsPaper:_SetPaperSlotShown(Item, bShown)
  if nil == Item or nil == Item.Panel_Content or nil == Item.Panel_Content.SetVisibility then
    return
  end
  local ContentVis = bShown and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Item.Panel_Content:SetVisibility(ContentVis)
end

function c_UMG_NewsPaper:_InitPaperDragVisual(DropBP, MessageID, Slot)
  if nil == DropBP then
    return
  end
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local Display = nil ~= Newspaper and nil ~= Newspaper.GetMessageDisplayData and Newspaper:GetMessageDisplayData(MessageID, Slot) or nil
  local Config = Display and Display.Config
  self:_ApplyInfoListEntryContent(DropBP, {ID = MessageID, Config = Config}, DRAG_VISUAL_TAG_INDEX)
end

function c_UMG_NewsPaper:_StartPaperDrag(Item, Slot, MessageID, Visual)
  self.DragJudgeRegion = nil
  self.DragJudgeContext = nil
  self.DragPayload = {
    MessageID = MessageID,
    EntryWidget = Item,
    DropBP = Visual,
    SourceSlot = Slot
  }
  self:_SetPaperSlotShown(Item, false)
  self:_SetDragTipsVisible(true)
  self:_SetInfoListScrollEnabled(false)
end

function c_UMG_NewsPaper:_FinishPaperDrag()
  local Payload = self.DragPayload
  if type(Payload) ~= "table" or type(Payload.SourceSlot) ~= "number" then
    return
  end
  self:_UnbindInfoTagList(DRAG_VISUAL_TAG_INDEX)
  self.DragVisualMessage = nil
  self:_SetDragTipsVisible(false)
  self:_SetPaperSlotShown(Payload.EntryWidget, true)
  self.DragPayload = nil
  self:_SetInfoListScrollEnabled(true)
end

function c_UMG_NewsPaper:_TryMovePaperDragToSlot(TargetSlot)
  local Payload = self.DragPayload
  if type(Payload) ~= "table" or type(Payload.SourceSlot) ~= "number" then
    return false
  end
  local SourceSlot = Payload.SourceSlot
  local MessageID = Payload.MessageID
  if type(TargetSlot) ~= "number" or TargetSlot == SourceSlot then
    self:_FinishPaperDrag()
    return true
  end
  local Newspaper = self:GetOtherSubModule("Newspaper")
  self:_FinishPaperDrag()
  if nil == Newspaper or nil == Newspaper.SwapMessageSlots then
    return true
  end
  local bOk, Err = Newspaper:SwapMessageSlots(SourceSlot, TargetSlot)
  if not bOk then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_TryMovePaperDragToSlot] from=%s to=%s message=%s error=%s", tostring(SourceSlot), tostring(TargetSlot), tostring(MessageID), tostring(Err))
    return true
  end
  _SP.AudioUtil.PlayAudioAt2DSync(AUDIO_ID_PLACE_OR_REPLACE)
  return true
end

function c_UMG_NewsPaper:_TryReturnPaperDragToList()
  local Payload = self.DragPayload
  if type(Payload) ~= "table" or type(Payload.SourceSlot) ~= "number" then
    return false
  end
  local SourceSlot = Payload.SourceSlot
  local MessageID = Payload.MessageID
  local Newspaper = self:GetOtherSubModule("Newspaper")
  self:_FinishPaperDrag()
  if nil == Newspaper or nil == Newspaper.RemoveMessage then
    return true
  end
  local bOk, Err = Newspaper:RemoveMessage(SourceSlot)
  if not bOk then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_TryReturnPaperDragToList] slot=%s message=%s error=%s", tostring(SourceSlot), tostring(MessageID), tostring(Err))
    return true
  end
  _SP.AudioUtil.PlayAudioAt2DSync(AUDIO_ID_UNLOAD)
  return true
end

function c_UMG_NewsPaper:_CancelNewspaperDrag()
  local Context = self.DragJudgeContext
  self.DragJudgeRegion = nil
  self.DragJudgeContext = nil
  self:_ClearDragTo()
  if nil ~= self.DragPayload then
    self:_FinishActiveDrag()
    return
  end
  self:_UnbindInfoTagList(DRAG_VISUAL_TAG_INDEX)
  self.DragVisualMessage = nil
  if type(Context) == "table" and Context.Kind == "Paper" then
    self:_SetDragTipsVisible(false)
  end
  if type(Context) ~= "table" or Context.Kind == "Info" then
    self:_SetInfoListScrollEnabled(true)
  end
end

function c_UMG_NewsPaper:_CanBeginDragJudge()
  if self.PublishFlowState == PublishFlowState.Requesting then
    return false
  end
  return self.DragPayload == nil and nil == self.DragJudgeRegion
end

function c_UMG_NewsPaper:_PrepareDragVisual(Region, MessageID, Slot)
  local Visual = nil ~= Region and Region.GetDragInWidget and Region:GetDragInWidget() or nil
  if nil == Visual then
    return nil
  end
  if nil ~= Slot then
    self:_InitPaperDragVisual(Visual, MessageID, Slot)
  else
    self:_ApplyInfoListEntryContent(Visual, self:_FindInfoListMessage(MessageID), DRAG_VISUAL_TAG_INDEX)
  end
  if nil ~= Visual.Btn_ClickArea and nil ~= Visual.Btn_ClickArea.SetVisibility then
    Visual.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  return Visual
end

function c_UMG_NewsPaper:_GetDragRegion()
  return self.WidgetBP and self.WidgetBP.DragRegion_Paper or nil
end

function c_UMG_NewsPaper:_BindMainDragRegion()
  self:_UnbindMainDragRegion()
  local Region = self:_GetDragRegion()
  if nil ~= Region and nil ~= Region.OnDragStart then
    self.MainDragBinds = {}
    self:_AddDragDelegate(self.MainDragBinds, Region.OnDragStart, self.OnNewspaperDragStart)
    self:_AddDragDelegate(self.MainDragBinds, Region.OnDragEnd, self.OnNewspaperDragEnd)
    self:_AddDragDelegate(self.MainDragBinds, Region.OnDragJudgeFail, self.OnNewspaperDragJudgeFail)
  end
  self:_BindDragReceiveRegions()
end

function c_UMG_NewsPaper:_UnbindMainDragRegion()
  local Binds = self.MainDragBinds
  self.MainDragBinds = nil
  if type(Binds) == "table" then
    for _, BindID in ipairs(Binds) do
      if nil ~= BindID then
        _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
      end
    end
  end
  self:_UnbindDragReceiveRegions()
end

function c_UMG_NewsPaper:_BindDragReceiveRegions()
  self.ReceiveDragBinds = {}
  local SlotCount = self:_GetPaperSlotCount()
  for Slot = 1, SlotCount do
    local Item = self:_GetPaperItem(Slot)
    local Region = Item and Item.DragRegionReceive_Paper or nil
    self:_BindDragReceiveRegion(Region, {Kind = "Slot", Slot = Slot}, "Paper.Item" .. tostring(Slot))
  end
  local RightList = self.WidgetBP and self.WidgetBP.RightList
  local ListRegion = RightList and RightList.DragRegionReceive_Paper or nil
  self:_BindDragReceiveRegion(ListRegion, {Kind = "List"}, "RightList")
end

function c_UMG_NewsPaper:_BindDragReceiveRegion(Region, Target, Label)
  if nil == Region or nil == Region.OnDragRegionEnter then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_BindDragReceiveRegion] missing %s", tostring(Label))
    return
  end
  local Binds = self.ReceiveDragBinds
  Binds[#Binds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragRegionReceive(Region.OnDragRegionEnter, self, self._OnDragRegionReceive, "Enter", Target)
  Binds[#Binds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragRegionReceive(Region.OnDragRegionLeave, self, self._OnDragRegionReceive, "Leave", Target)
  Binds[#Binds + 1] = _SP.DelegateEntry:RegisterCPPDelegate_DragRegionReceive(Region.OnDragRegionDrop, self, self._OnDragRegionReceive, "Drop", Target)
end

function c_UMG_NewsPaper:_UnbindDragReceiveRegions()
  local Binds = self.ReceiveDragBinds
  self.ReceiveDragBinds = nil
  if type(Binds) ~= "table" then
    return
  end
  for _, BindID in ipairs(Binds) do
    if nil ~= BindID then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    end
  end
end

function c_UMG_NewsPaper:_SetDragTo(Target)
  local Old = self.DragTo
  if Old == Target then
    return
  end
  self:_ApplyDragToHighlight(Old, false)
  self.DragTo = Target
  self:_ApplyDragToHighlight(Target, true)
end

function c_UMG_NewsPaper:_ApplyDragToHighlight(Target, bActive)
  if type(Target) ~= "table" then
    return
  end
  if Target.Kind == "Slot" then
    local Paper = self:_GetPaperController()
    if nil ~= Paper and nil ~= Paper._SetSlotSelected then
      Paper:_SetSlotSelected(Target.Slot, bActive)
    end
    return
  end
  if Target.Kind == "List" then
    self:_PlayRightListTipsBgHover(true == bActive)
  end
end

function c_UMG_NewsPaper:_PlayRightListTipsBgHover(bForward)
  local RightList = self.WidgetBP and self.WidgetBP.RightList
  if nil == RightList or nil == RightList.TipsBgHover then
    return
  end
  self:StopUserWidgetAnimation(RightList, "TipsBgHover")
  self:PlayUserWidgetAnimation({
    WidgetBP = RightList,
    AnimationName = "TipsBgHover",
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = bForward and UE.EUMGSequencePlayMode.Forward or UE.EUMGSequencePlayMode.Reverse,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  })
end

function c_UMG_NewsPaper:_ClearDragTo()
  self:_SetDragTo(nil)
  self.bDragToCommitted = false
end

function c_UMG_NewsPaper:_OnDragRegionReceive(DelegateID, DragRegion, DragKey, EventType, Target)
  local Kind = type(Target) == "table" and Target.Kind or nil
  local Slot = type(Target) == "table" and Target.Slot or nil
  local SourceName = nil ~= DragRegion and nil ~= DragRegion.GetName and DragRegion:GetName() or nil
  _SP.Logger.LogFormat("[c_UMG_NewsPaper:_OnDragRegionReceive] Event=%s Kind=%s Slot=%s Key=%s Source=%s Tracking=%s Committed=%s", tostring(EventType), tostring(Kind), tostring(Slot), tostring(DragKey), tostring(SourceName), tostring(self:_IsDragTracking()), tostring(self.bDragToCommitted))
  if not self:_IsDragTracking() or type(Target) ~= "table" then
    return
  end
  if "Enter" == EventType then
    self.bDragToCommitted = false
    self:_SetDragTo(Target)
    return
  end
  if "Leave" == EventType then
    if self.bDragToCommitted and self.DragTo == Target then
      return
    end
    if self.DragTo == Target then
      self:_SetDragTo(nil)
    end
    return
  end
  if "Drop" == EventType then
    self:_SetDragTo(Target)
    self.bDragToCommitted = true
  end
end

function c_UMG_NewsPaper:_BeginDragJudge(Region, Context)
  self.DragJudgeRegion = Region
  self.DragJudgeContext = Context
  self:_ClearDragTo()
  if Context.Kind == "Info" then
    Region:SetDragDirection(UE.EDragDirection.X)
  elseif Context.Kind == "Paper" then
    Region:SetDragDirection(UE.EDragDirection.All)
  end
  Region:StartJudgeDrag()
end

function c_UMG_NewsPaper:_IsDragTracking()
  return self.DragPayload ~= nil or nil ~= self.DragJudgeRegion
end

function c_UMG_NewsPaper:OnInfoDragPressed(DelegateID, EntryWidget, MessageID)
  if not self:_CanBeginDragJudge() or nil == EntryWidget or type(MessageID) ~= "number" then
    return
  end
  local Region = self:_GetDragRegion()
  if nil == Region or nil == Region.StartJudgeDrag then
    return
  end
  _SP.Logger.LogFormat("[c_UMG_NewsPaper:OnInfoDragPressed] MessageID=%s", tostring(MessageID))
  self:_BeginDragJudge(Region, {
    Kind = "Info",
    EntryWidget = EntryWidget,
    MessageID = MessageID
  })
end

function c_UMG_NewsPaper:OnPaperDragPressed(DelegateID, SlotIndex)
  if not self:_CanBeginDragJudge() then
    return
  end
  local Slot = tonumber(SlotIndex)
  Slot = nil ~= Slot and math.floor(Slot) or nil
  local MessageID = nil ~= Slot and self:_GetPaperSlotMessageID(Slot) or nil
  local Item = nil ~= Slot and self:_GetPaperItem(Slot) or nil
  local Region = self:_GetDragRegion()
  if nil == MessageID or nil == Region or nil == Region.StartJudgeDrag then
    return
  end
  _SP.Logger.LogFormat("[c_UMG_NewsPaper:OnPaperDragPressed] Slot=%s MessageID=%s", tostring(Slot), tostring(MessageID))
  self:_BeginDragJudge(Region, {
    Kind = "Paper",
    Item = Item,
    Slot = Slot,
    MessageID = MessageID
  })
end

function c_UMG_NewsPaper:OnNewspaperDragStart()
  local Context = self.DragJudgeContext
  if type(Context) ~= "table" then
    return
  end
  local Slot = Context.Kind == "Paper" and Context.Slot or nil
  Context.Visual = self:_PrepareDragVisual(self.DragJudgeRegion, Context.MessageID, Slot)
  if Context.Kind == "Info" then
    _SP.Logger.LogFormat("[c_UMG_NewsPaper:OnNewspaperDragStart] MessageID=%s", tostring(Context.MessageID))
    self:_StartInfoDrag(Context.EntryWidget, Context.MessageID, Context.Visual)
    return
  end
  if Context.Kind == "Paper" then
    _SP.Logger.LogFormat("[c_UMG_NewsPaper:OnNewspaperDragStart] Slot=%s MessageID=%s", tostring(Context.Slot), tostring(Context.MessageID))
    self:_StartPaperDrag(Context.Item, Context.Slot, Context.MessageID, Context.Visual)
  end
end

function c_UMG_NewsPaper:OnNewspaperDragEnd()
  local Payload = self.DragPayload
  local Target = self.DragTo
  self:_ClearDragTo()
  if type(Payload) ~= "table" then
    return
  end
  local TargetKind = type(Target) == "table" and Target.Kind or nil
  if type(Payload.SourceSlot) == "number" then
    _SP.Logger.LogFormat("[c_UMG_NewsPaper:OnNewspaperDragEnd] From=%s Target=%s Slot=%s", tostring(Payload.SourceSlot), tostring(TargetKind), tostring(Target and Target.Slot))
    if "Slot" == TargetKind then
      self:_TryMovePaperDragToSlot(Target.Slot)
      return
    end
    if "List" == TargetKind then
      self:_TryReturnPaperDragToList()
      return
    end
    self:_FinishPaperDrag()
    return
  end
  _SP.Logger.LogFormat("[c_UMG_NewsPaper:OnNewspaperDragEnd] MessageID=%s Target=%s Slot=%s", tostring(Payload.MessageID), tostring(TargetKind), tostring(Target and Target.Slot))
  if "Slot" == TargetKind then
    self:_PlaceInfoDragOnSlot(Target.Slot)
    return
  end
  self:_FinishInfoDrag()
end

function c_UMG_NewsPaper:OnNewspaperDragJudgeFail()
  if self.DragJudgeRegion == nil and nil == self.DragJudgeContext then
    return
  end
  _SP.Logger.LogFormat("[c_UMG_NewsPaper:OnNewspaperDragJudgeFail] Kind=%s", tostring(self.DragJudgeContext and self.DragJudgeContext.Kind))
  self:_CancelNewspaperDrag()
end

function c_UMG_NewsPaper:_PlaceInfoDragOnSlot(Slot)
  local Payload = self.DragPayload
  local MessageID = type(Payload) == "table" and Payload.MessageID or nil
  self:_FinishInfoDrag()
  if type(MessageID) ~= "number" or nil == Slot then
    return
  end
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.PlaceMessage or nil == Newspaper.ReplaceMessage then
    return
  end
  self:_EnsureCompositionSession()
  local Config = Newspaper.SubModuleConfig and Newspaper.SubModuleConfig.NewspaperConfig
  local EmptyMessageID = Config and Config.EmptyMessageID or 0
  local Slots = nil ~= Newspaper.GetSlotComposition and Newspaper:GetSlotComposition() or {}
  local Current = type(Slots) == "table" and Slots[Slot] or nil
  local bEmpty = type(Current) ~= "number" or Current == EmptyMessageID
  local bOk, Err
  if bEmpty then
    bOk, Err = Newspaper:PlaceMessage(Slot, MessageID)
  else
    bOk, Err = Newspaper:ReplaceMessage(Slot, MessageID)
  end
  if not bOk then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_PlaceInfoDragOnSlot] slot=%s message=%s error=%s", tostring(Slot), tostring(MessageID), tostring(Err))
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(AUDIO_ID_PLACE_OR_REPLACE)
end

function c_UMG_NewsPaper:_InitRewardEstimate()
  self:_ReleaseRewardShows()
  self.RewardItems = {}
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local RewardID = nil ~= Newspaper and nil ~= Newspaper.GetPublishRewardID and Newspaper:GetPublishRewardID() or nil
  local RawList = nil ~= RewardID and _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(RewardID) or nil
  if type(RawList) == "table" then
    for _, Entry in ipairs(RawList) do
      local Parts = _SP.SPUtil.split(tostring(Entry), "=")
      local ItemID = tonumber(Parts and Parts[1])
      local Num = tonumber(Parts and Parts[2]) or 0
      if nil ~= ItemID and ItemID > 0 then
        self.RewardItems[#self.RewardItems + 1] = {ItemID = ItemID, Num = Num}
      end
    end
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Reward_Item
  if nil == List or nil == List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_InitRewardEstimate] UniFallView_Reward_Item missing")
    return
  end
  List:BP_SetListItems(#self.RewardItems)
end

function c_UMG_NewsPaper:_ReleaseRewardShows()
  local Handles = self.RewardShowHandles
  local Manager = _SP.UIManager and _SP.UIManager.UIItemBPManager
  if type(Handles) == "table" and nil ~= Manager and nil ~= Manager.ReleaseShowItemLoad then
    for Index, Handle in pairs(Handles) do
      if nil ~= Handle then
        Manager:ReleaseShowItemLoad(Handle)
      end
      Handles[Index] = nil
    end
  end
  self.RewardShowHandles = {}
  self:_UnbindRewardClicks()
end

function c_UMG_NewsPaper:_BindRewardClick(Index, EntryWidget)
  self:_UnbindRewardClick(Index)
  local Button = EntryWidget and EntryWidget.Btn_ClickArea
  if nil == Button or nil == Button.OnClicked then
    return
  end
  self.RewardClickBinds = self.RewardClickBinds or {}
  self.RewardClickBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, self, self.OnRewardItemClicked, Index)
end

function c_UMG_NewsPaper:_UnbindRewardClick(Index)
  local Binds = self.RewardClickBinds
  local BindID = type(Binds) == "table" and Binds[Index] or nil
  if nil ~= BindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
    Binds[Index] = nil
  end
end

function c_UMG_NewsPaper:_UnbindRewardClicks()
  local Binds = self.RewardClickBinds
  if type(Binds) ~= "table" then
    self.RewardClickBinds = {}
    return
  end
  for Index, BindID in pairs(Binds) do
    if nil ~= BindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
    end
    Binds[Index] = nil
  end
end

function c_UMG_NewsPaper:OnRewardItemClicked(DelegateID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup or nil == Popup.OnShowPropsTips then
    _SP.Logger.LogError("[c_UMG_NewsPaper:OnRewardItemClicked] Popup missing")
    return
  end
  local ItemListIds = {}
  for _, Item in ipairs(self.RewardItems or {}) do
    ItemListIds[#ItemListIds + 1] = Item.ItemID
  end
  if nil == ItemListIds[Index] then
    return
  end
  Popup:OnShowPropsTips({ItemListIds = ItemListIds, CurClickIndex = Index})
end

function c_UMG_NewsPaper:BindEvent_Btn_Gamepad_Reward_OnClicked()
  if _SP.GameSettingSystem:GetCurrentInputDevice() ~= UE.EHardwareDevicePrimaryType.Gamepad then
    return
  end
  self:OnRewardItemClicked(nil, 1)
end

function c_UMG_NewsPaper:BindEvent_UniFallView_Reward_Item_BP_OnEntryInitialized(EntryIndex, EntryWidget)
  local Index = tonumber(EntryIndex)
  if nil == Index or nil == EntryWidget then
    return
  end
  Index = math.floor(Index) + 1
  local Item = self.RewardItems and self.RewardItems[Index]
  if nil == Item then
    return
  end
  local Handle = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, EntryWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, Item.ItemID, 0 ~= Item.Num and Item.Num or "", _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true, nil)
  if nil ~= Handle then
    self.RewardShowHandles = self.RewardShowHandles or {}
    self.RewardShowHandles[Index] = Handle
  end
  self:_BindRewardClick(Index, EntryWidget)
end

function c_UMG_NewsPaper:BindEvent_UniFallView_Reward_Item_BP_OnEntryReleased(EntryIndex)
  local Index = tonumber(EntryIndex)
  if nil == Index then
    return
  end
  Index = math.floor(Index) + 1
  self:_UnbindRewardClick(Index)
  if type(self.RewardShowHandles) ~= "table" then
    return
  end
  local Handle = self.RewardShowHandles[Index]
  local Manager = _SP.UIManager and _SP.UIManager.UIItemBPManager
  if nil ~= Handle and nil ~= Manager and nil ~= Manager.ReleaseShowItemLoad then
    Manager:ReleaseShowItemLoad(Handle)
  end
  self.RewardShowHandles[Index] = nil
end

function c_UMG_NewsPaper:BindEvent_UniFallView_Reward_Item_BP_OnListInitFinished()
end

function c_UMG_NewsPaper:BindEvent_RightList_UniFallView_RightList_BP_OnListInitFinished()
  self:_RefreshInfoListShadow()
end

function c_UMG_NewsPaper:BindEvent_RightList_UniFallView_RightList_BP_OnEntryInitialized(EntryIndex, EntryWidget)
  self:_OnInfoListEntryInitialized(EntryIndex, EntryWidget)
end

function c_UMG_NewsPaper:BindEvent_RightList_UniFallView_RightList_BP_OnEntryReleased(EntryIndex, EntryWidget)
  self:_OnInfoListEntryReleased(EntryIndex, EntryWidget)
end

function c_UMG_NewsPaper:_NeedExitConfirm()
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.GetPublicationState or nil == Newspaper.GetSlotComposition then
    return false
  end
  local State = Newspaper:GetPublicationState()
  if type(State) ~= "table" or State.bPublished == true then
    return false
  end
  local Config = Newspaper.SubModuleConfig and Newspaper.SubModuleConfig.NewspaperConfig
  local EmptyMessageID = Config and Config.EmptyMessageID or 0
  local Slots = Newspaper:GetSlotComposition()
  if type(Slots) ~= "table" then
    return false
  end
  for _, MessageID in ipairs(Slots) do
    if type(MessageID) == "number" and MessageID ~= EmptyMessageID then
      return true
    end
  end
  return false
end

function c_UMG_NewsPaper:_RequestExitNewspaper()
  local NewspaperMainUI = self.NewspaperMainUI
  if NewspaperMainUI and NewspaperMainUI.TryExitSystem then
    NewspaperMainUI:TryExitSystem()
  end
end

function c_UMG_NewsPaper:_TryShowExitConfirm()
  if not self:_NeedExitConfirm() then
    return false
  end
  if self.bExitConfirmShowing then
    return true
  end
  local Popup = self:GetOtherSubModule("Popup")
  local PopupSystem = Popup and Popup:GetSubModuleSystem("PopupSystem")
  if nil == PopupSystem or nil == PopupSystem.OnOpenDialog then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper:_TryShowExitConfirm] PopupSystem missing")
    return false
  end
  local TextID = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.TextID
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(TextID and TextID.ExitConfirmTitle or 0)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(TextID and TextID.ExitConfirmContent or 0)
  args.luaObject = self
  args.confirmCallBack = self.OnExitConfirm
  args.cancelCallBack = self.OnExitConfirmCancel
  args.closeCallBack = self.OnExitConfirmCancel
  self.bExitConfirmShowing = true
  PopupSystem:OnOpenDialog(args)
  return true
end

function c_UMG_NewsPaper:OnExitConfirm()
  self.bExitConfirmShowing = false
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil ~= Newspaper and nil ~= Newspaper.EndComposition then
    Newspaper:EndComposition()
  end
  self:_RequestExitNewspaper()
end

function c_UMG_NewsPaper:OnExitConfirmCancel()
  self.bExitConfirmShowing = false
end

function c_UMG_NewsPaper:OnExitKeyExecute()
  if self.PublishFlowState ~= PublishFlowState.None then
    return true
  end
  if self:_TryShowExitConfirm() then
    return true
  end
  return c_UMG_NewsPaper.Super.OnExitKeyExecute(self)
end

function c_UMG_NewsPaper:BindEvent_Btn_Ok_ButtonClickedEvent()
  local ItemList = {}
  local Items = self.RewardItems
  if type(Items) == "table" then
    for _, Item in ipairs(Items) do
      local ItemID = type(Item) == "table" and Item.ItemID or nil
      local Num = type(Item) == "table" and Item.Num or 0
      if type(ItemID) == "number" and ItemID > 0 then
        ItemList[#ItemList + 1] = {id = ItemID, num = Num}
      end
    end
  end
  local NewspaperMainUI = self.NewspaperMainUI
  if nil ~= NewspaperMainUI and nil ~= NewspaperMainUI.ShowPublishRewardThenExit then
    NewspaperMainUI:ShowPublishRewardThenExit(ItemList)
    return
  end
  self:_RequestExitNewspaper()
end

function c_UMG_NewsPaper:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self:_TryShowExitConfirm() then
    return
  end
  self:_RequestExitNewspaper()
end

function c_UMG_NewsPaper:BindEvent_Paper_Item1_Btn_ClickArea_OnPressed()
  self:OnPaperDragPressed(nil, 1)
end

function c_UMG_NewsPaper:BindEvent_Paper_Item2_Btn_ClickArea_OnPressed()
  self:OnPaperDragPressed(nil, 2)
end

function c_UMG_NewsPaper:BindEvent_Paper_Item3_Btn_ClickArea_OnPressed()
  self:OnPaperDragPressed(nil, 3)
end

function c_UMG_NewsPaper:BindEvent_Paper_Item4_Btn_ClickArea_OnPressed()
  self:OnPaperDragPressed(nil, 4)
end

function c_UMG_NewsPaper:BindEvent_Btn_History_Btn_History_OnClicked()
  local _historyUISys = self.ParentSubModule:GetSubModuleSystem("NewspaperHistoryUI")
  local _historyList = _historyUISys:GetHistory()
  if nil == _historyList or 0 == #_historyList then
    local Popup = self:GetOtherSubModule("Popup")
    Popup:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.TextID.NoHistoryPaper)
  else
    _SP.SystemFunctionController:SwitchMutexGroup("NewspaperHistoryUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "NewspaperHistoryUI", {}, false)
  end
end

return c_UMG_NewsPaper
