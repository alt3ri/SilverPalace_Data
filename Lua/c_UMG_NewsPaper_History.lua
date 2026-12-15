local c_UMG_NewsPaper_History = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NewsPaper_History:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_History_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._historyUISys = self.ParentSubModule:GetSubModuleSystem("NewspaperHistoryUI")
  self._mainUISys = self.ParentSubModule:GetSubModuleSystem("NewspaperMainUI")
  self._replyIconHandles = {}
  self._replyIconSeqs = {}
  self._iconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName or "UMG_NewsPaper_History")
end

function c_UMG_NewsPaper_History:OnUnInitialize()
  self:_releaseReplyHeads()
  if self._iconLoader ~= nil then
    self._iconLoader:UnInitializeIconLoader()
    self._iconLoader = nil
  end
  self._mainUISys = nil
  self._historyUISys = nil
end

function c_UMG_NewsPaper_History:OnShow()
  self._lastTrackedPeriodID = nil
  self:_initUI()
  self:_refreshHistoryList()
  self:_selectHistory(1)
end

function c_UMG_NewsPaper_History:OnHidden()
  self:_unInitUI()
  self._lastTrackedPeriodID = nil
end

function c_UMG_NewsPaper_History:_initUI()
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if self._historyUISys == nil or nil ~= CurrencyController then
  end
  if nil ~= self.ParentSubModule and nil ~= self.ParentSubModule.SubModuleConfig then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", self.ParentSubModule.SubModuleConfig.TextID.HistoryPaper)
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.ParentSubModule.SubModuleConfig.TextID.HistoryPaper)
    self:SetWidgetLuaBindingLocalizedText("Text_History_Title_Text", self.ParentSubModule.SubModuleConfig.TextID.PastIssues)
  end
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if nil ~= PlatformUIModule then
    self._historyListController = PlatformUIModule:GetWidgetController("UniFallView", self.WidgetBP.UniFallView_HistoryTab)
    if nil ~= self._historyListController then
      local InData = {
        LuaObject = self,
        BP_OnEntryInitialized = self._onHistoryListEntryInitialized,
        BP_OnEntryReleased = self._onHistoryListEntryReleased
      }
      self._historyListController:RegisterUniFallViewBind(InData)
      self._historyListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_HistoryTab.BP_OnListInitFinished, self, self._onHistoryListInitFinished)
    end
    self._replyListController = PlatformUIModule:GetWidgetController("UniFallView", self.WidgetBP.UniFallView_Reply)
    if nil ~= self._replyListController then
      local InData = {
        LuaObject = self,
        BP_OnEntryInitialized = self._onReplyListEntryInitialized,
        BP_OnEntryReleased = self._onReplyListEntryReleased
      }
      self._replyListController:RegisterUniFallViewBind(InData)
      self._replyListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Reply.BP_OnListInitFinished, self, self._onReplyListInitFinished)
    end
    self:PlayAnimation("List_Common_InOut")
  end
  self._paper = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Paper)
end

function c_UMG_NewsPaper_History:_unInitUI()
  self:_releaseReplyHeads()
  if self._replyListInitFinishedHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._replyListInitFinishedHandle)
    self._replyListInitFinishedHandle = nil
  end
  if nil ~= self._replyListController then
    self._replyListController:Release()
    self._replyListController = nil
  end
  if nil ~= self._historyOnClickedHandleList then
    for w, h in pairs(self._historyOnClickedHandleList) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(h)
    end
  end
  self._historyOnClickedHandleList = {}
  if nil ~= self._historyListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._historyListInitFinishedHandle)
    self._historyListInitFinishedHandle = nil
  end
  if nil ~= self._historyListController then
    self._historyListController:Release()
    self._historyListController = nil
  end
end

function c_UMG_NewsPaper_History:_refreshHistoryList()
  self._historyList = self._historyUISys:GetHistory()
  self._historyTabWidgetList = {}
  self._historyOnClickedHandleList = {}
  self.WidgetBP.UniFallView_HistoryTab:BP_CancelScrollIntoView()
  self.WidgetBP.UniFallView_HistoryTab:SetScrollOffset(0)
  self.WidgetBP.UniFallView_HistoryTab:BP_SetListItems(#self._historyList)
end

function c_UMG_NewsPaper_History:_refreshReplyList()
  self._replyList = {}
  local data = self._historyList[self._selectedIndex]
  if nil ~= data then
    local replyList = {}
    local replys = data.FeedbackConfigs
    for i, v in ipairs(replys) do
      if v then
        replyList[#replyList + 1] = v
      else
      end
    end
    self._replyList = replyList
  end
  self.WidgetBP.UniFallView_Reply:BP_CancelScrollIntoView()
  self.WidgetBP.UniFallView_Reply:SetScrollOffset(0)
  self.WidgetBP.UniFallView_Reply:BP_SetListItems(#self._replyList)
end

function c_UMG_NewsPaper_History:_selectHistory(index)
  local lastWidget = self._historyTabWidgetList[self._selectedIndex]
  local widget = self._historyTabWidgetList[index]
  if nil ~= lastWidget and lastWidget ~= widget then
    lastWidget:NativeSetSelect(false)
  end
  self._selectedIndex = index
  local data = self._historyList[self._selectedIndex]
  self.WidgetBP.UniFallView_HistoryTab:BP_SetSelectedItem(index - 1)
  if data and self._paper then
    local displayData = self._historyUISys:GetHistoryMessageDisplayData(data)
    if nil ~= displayData then
      self._paper:SetPaperData(data.PeriodID, displayData)
      if self._lastTrackedPeriodID ~= data.PeriodID and self._historyUISys:TrackDataReport_Newspaper_ViewPaper(data.PeriodID) then
        self._lastTrackedPeriodID = data.PeriodID
      end
    end
  end
  if nil ~= widget then
    widget:NativeSetSelect(true)
  end
  self:_refreshReplyList()
end

function c_UMG_NewsPaper_History:_onHistoryListInitFinished()
  self.WidgetBP.UniFallView_HistoryTab:BP_ScrollItemIntoView(self._selectedIndex)
  self:_selectHistory(self._selectedIndex)
end

function c_UMG_NewsPaper_History:_onHistoryListEntryInitialized(index, widget)
  if self.ParentSubModule ~= nil then
    local title = _SP.LocalizeUtil.GetLocalizeText(self.ParentSubModule.SubModuleConfig.TextID.PublishPublication)
    widget.Text_Title_Sel:SetText(title)
  end
  local data = self._historyList[index]
  if nil ~= data then
    widget.Text_Number_Sel:SetText(tostring(data.PeriodID))
    widget.Text_Num_NoSel:SetText(tostring(data.PeriodID))
  end
  if nil ~= self._historyOnClickedHandleList[widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._historyOnClickedHandleList[widget])
    self._historyOnClickedHandleList[widget] = nil
  end
  local handler = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Click.OnClicked, self, self._onClickHistoryTab, index)
  self._historyOnClickedHandleList[widget] = handler
  self._historyTabWidgetList[index] = widget
  widget.Panel_Sel:SetRenderOpacity(self._selectedIndex == index and 1 or 0)
  widget.Panel_NoSel:SetRenderOpacity(self._selectedIndex == index and 0 or 1)
end

function c_UMG_NewsPaper_History:_onHistoryListEntryReleased(index, widget)
  if self._historyOnClickedHandleList[widget] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._historyOnClickedHandleList[widget])
    self._historyOnClickedHandleList[widget] = nil
  end
end

function c_UMG_NewsPaper_History:_onClickHistoryTab(delegateID, index)
  if self._selectedIndex ~= index then
    self:_selectHistory(index)
  end
end

function c_UMG_NewsPaper_History:_onReplyListInitFinished()
end

function c_UMG_NewsPaper_History:_onReplyListEntryInitialized(index, widget)
  local data = self._replyList[index]
  if nil == data then
    self:_releaseReplyHead(index)
    return
  end
  local content = _SP.LocalizeUtil.GetLocalizeText(data.Text)
  widget.Text_Detail:SetText(content)
  local Newspaper = self:GetOtherSubModule("Newspaper")
  local IconPath = nil ~= Newspaper and nil ~= Newspaper.GetPublishNpcAvatarPath and Newspaper:GetPublishNpcAvatarPath(index) or nil
  self:_loadReplyHead(index, IconPath)
end

function c_UMG_NewsPaper_History:_onReplyListEntryReleased(index, widget)
  self:_releaseReplyHead(index)
end

function c_UMG_NewsPaper_History:_releaseReplyHead(Index)
  if type(Index) ~= "number" then
    return
  end
  self._replyIconSeqs = self._replyIconSeqs or {}
  self._replyIconHandles = self._replyIconHandles or {}
  self._replyIconSeqs[Index] = (self._replyIconSeqs[Index] or 0) + 1
  local Handle = self._replyIconHandles[Index]
  self._replyIconHandles[Index] = nil
  if nil ~= self._iconLoader and nil ~= Handle then
    self._iconLoader:ReleaseHandle(Handle)
  end
end

function c_UMG_NewsPaper_History:_releaseReplyHeads()
  local Handles = self._replyIconHandles
  if type(Handles) ~= "table" then
    return
  end
  for Index in pairs(Handles) do
    self:_releaseReplyHead(Index)
  end
end

function c_UMG_NewsPaper_History:_loadReplyHead(Index, IconPath)
  if type(Index) ~= "number" then
    return
  end
  self:_releaseReplyHead(Index)
  if type(IconPath) ~= "string" or "" == IconPath or self._iconLoader == nil then
    return
  end
  local Seq = self._replyIconSeqs[Index]
  local Handle = self._iconLoader:LoadIcon(IconPath, self, self.OnReplyHeadLoaded, {Index = Index, Seq = Seq})
  if nil ~= Handle and self._replyIconSeqs[Index] == Seq then
    self._replyIconHandles[Index] = Handle
  end
end

function c_UMG_NewsPaper_History:OnReplyHeadLoaded(Texture, UserData)
  if type(UserData) ~= "table" or type(UserData.Index) ~= "number" then
    return
  end
  local Index = UserData.Index
  if self._replyIconSeqs == nil or self._replyIconSeqs[Index] ~= UserData.Seq or nil == Texture then
    return
  end
  if nil ~= self._replyIconHandles then
    self._replyIconHandles[Index] = nil
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Reply
  local Widget = nil ~= List and nil ~= List.GetEntryWidgetFromItem and List:GetEntryWidgetFromItem(Index - 1) or nil
  local Image = nil ~= Widget and nil ~= Widget.ReplyHead and Widget.ReplyHead.Img_Head or nil
  if nil ~= Image and nil ~= Image.SetBrushFromTexture then
    Image:SetBrushFromTexture(Texture)
  end
end

function c_UMG_NewsPaper_History:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self._historyUISys ~= nil and nil ~= self._historyUISys.TryExitSystem then
    self._historyUISys:TryExitSystem()
  end
end

return c_UMG_NewsPaper_History
