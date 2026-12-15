local lt_RealtySystem_QuestList = {}

function lt_RealtySystem_QuestList:OnConstruct(ViewModel, ParentController, WidgetBP)
  self.ViewModel = ViewModel
  self.ParentController = ParentController
  self.WidgetBP = WidgetBP
  self.HouseModule = self.ParentController:GetOtherSubModule("House")
  self.RealtyMainUI = self.ParentController:GetSubModuleSystem("RealtyMainUI")
  self.QuestItemUniFallView = self.WidgetBP.UniFallView_Quest
  self.QuestItemUniFallViewBindEvents = {}
  self.TargetRewardWidget = self.WidgetBP.UMG_RS_Reward
  self.TargetRewardUniFallView = self.TargetRewardWidget.UniFallView_Reward
  self.TargetRewardAniWidget = self.WidgetBP.UMG_RS_Reward_Ani
  self.TargetRewardAniUniFallView = self.TargetRewardAniWidget.UniFallView_Reward
  self.TargetRewardAniWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.TargetRewardAniWidget.bIsAni = true
  self.HouseInfoList = self.RealtyMainUI:GetHouseInfoList()
  self.ResponseReward = {}
  self.bIsCurrentTargetGroupFinalStage = false
  self._bSkipNextQuestListIn = false
  self:InitUniFallView()
end

function lt_RealtySystem_QuestList:OnDestruct()
  self._bSkipNextQuestListIn = false
  self:UnBindAllQuestItemUniFallViewEvents()
  self:UnInitUniFallView()
end

function lt_RealtySystem_QuestList:OnPlayTargetRewardRewardInAniEnd()
  if not self.RealtyMainUI:GetTargetRewardAniDisplayState() then
    return
  end
  self.ParentController:PlayUserWidgetAnimation({
    WidgetBP = self.TargetRewardAniWidget,
    AnimationName = "Reward_Out",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayTargetRewardRewardOutAniEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  })
end

function lt_RealtySystem_QuestList:OnPlayTargetRewardRewardOutAniEnd()
  if not self.RealtyMainUI:GetTargetRewardAniDisplayState() then
    return
  end
  self:RestoreTargetRewardDisplayIfNeeded()
  local TargetCount = _SP.SPUtil.CountTableNum(self.RealtyMainUI:GetCurrentTargetIDList())
  local bRewardWasVisible = self.TargetRewardWidget:GetVisibility() ~= UE.ESlateVisibility.Collapsed
  self._bSkipNextQuestListIn = bRewardWasVisible and TargetCount > 0
  self:RefreshUI()
  if self.TargetRewardWidget:GetVisibility() ~= UE.ESlateVisibility.Collapsed then
    self.TargetRewardWidget:PlayAnimation(self.TargetRewardWidget.Anim_In)
  else
    self._bSkipNextQuestListIn = false
  end
end

function lt_RealtySystem_QuestList:RefreshUI(bInPlace)
  self:RestoreTargetRewardDisplayIfNeeded(bInPlace)
  self.bIsCurrentTargetGroupFinalStage = self.RealtyMainUI:IsCurrentTargetGroupFinalStage()
  self:RefreshQuestItemUniFallView(bInPlace)
  self:RefreshTargetRewardPanel()
  self:RefreshTargetRewardRedDot()
end

function lt_RealtySystem_QuestList:RestoreTargetRewardDisplayIfNeeded(bInPlace)
  if not self.WidgetBP or not self.WidgetBP.Ol_Normal then
    return
  end
  local bNeedRestore = self.RealtyMainUI and self.RealtyMainUI:GetTargetRewardAniDisplayState()
  _SP.Logger.LogFormat("lt_RealtySystem_QuestList RestoreTargetRewardDisplayIfNeeded bNeedRestore:%s", bNeedRestore)
  if not bNeedRestore then
    return
  end
  self.RealtyMainUI:SetTargetRewardAniDisplayState(false)
  if self.TargetRewardAniWidget then
    self.TargetRewardAniWidget:StopAllAnimations()
    self.TargetRewardAniWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local TargetCount = _SP.SPUtil.CountTableNum(self.RealtyMainUI:GetCurrentTargetIDList())
  local bWaitListInit = not bInPlace and TargetCount > 0
  self.WidgetBP.Ol_Normal:SetRenderOpacity(bWaitListInit and 0 or 1)
  self.WidgetBP.Ol_Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function lt_RealtySystem_QuestList:RefreshQuestItemUniFallView(bInPlace)
  local CurrentTargetIDList = self.RealtyMainUI:GetCurrentTargetIDList()
  local TargetCount = _SP.SPUtil.CountTableNum(CurrentTargetIDList)
  if bInPlace then
    if TargetCount > 0 and self.QuestItemUniFallView:GetListItems() == TargetCount then
      for i = 1, TargetCount do
        local EntryIndex = i - 1
        local EntryWidget = self.QuestItemUniFallView:GetEntryWidgetFromItem(EntryIndex)
        self:_RefreshQuestItem(EntryIndex, EntryWidget)
      end
    end
    return
  end
  self.QuestItemUniFallView:BP_ResetItems(TargetCount)
end

function lt_RealtySystem_QuestList:RefreshTargetRewardPanel()
  if self.bIsCurrentTargetGroupFinalStage then
    self.TargetRewardUniFallView:BP_ResetItems(0)
    self.TargetRewardWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local CurrentHouseGroupData = self.RealtyMainUI:GetCurrentHouseGroupData()
  if not CurrentHouseGroupData then
    self.TargetRewardUniFallView:BP_ResetItems(0)
    self.TargetRewardWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local TotalReward = CurrentHouseGroupData.TotalReward or {}
  local RewardLen = _SP.SPUtil.CountTableNum(TotalReward)
  self.TargetRewardUniFallView:BP_ResetItems(RewardLen)
  self.TargetRewardWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local FindHouseID = tonumber(CurrentHouseGroupData.FindHouse) or 0
  local TaskID = tonumber(CurrentHouseGroupData.TaskId) or 0
  if FindHouseID > 0 then
    local HouseInfo = self.HouseInfoList[FindHouseID]
    if HouseInfo then
      local HouseTypeDesc = "\230\136\191\228\186\167"
      local HouseServerData = self.HouseModule:GetHouseV2Data(FindHouseID)
      if HouseServerData then
        if HouseServerData:IsCentralHouse() then
          HouseTypeDesc = "\230\160\184\229\191\131\230\136\191\228\186\167"
        end
        local HouseIconPath = self.RealtyMainUI:GetHouseIconPath(FindHouseID)
        self.ParentController.IconLoader:LoadIcon(HouseIconPath, self.ParentController, self.ParentController.OnLoadIcon, self.TargetRewardWidget.Icon_Realty)
      end
      local HouseAddrDesc = string.format("\232\167\163\233\148\129%s[%s]", HouseTypeDesc, HouseInfo.FullShopAddressSub)
      self.TargetRewardWidget.Text_Realty:SetText(HouseAddrDesc)
    end
    self.TargetRewardWidget.SW_Reward:SetActiveWidgetIndex(1)
  elseif TaskID > 0 then
    local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
    if TaskUIConfig then
      self.TargetRewardWidget.Text_Quest:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TaskUIConfig.task_name))
    end
    self.TargetRewardWidget.SW_Reward:SetActiveWidgetIndex(0)
  else
    self.TargetRewardWidget.SW_Reward:SetActiveWidgetIndex(2)
  end
end

function lt_RealtySystem_QuestList:RefreshTargetRewardAniPanel(TargetInfo)
  if TargetInfo.accept_task_id and TargetInfo.accept_task_id > 0 then
    local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TargetInfo.accept_task_id)
    if TaskUIConfig then
      self.TargetRewardAniWidget.Text_Quest:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TaskUIConfig.task_name))
    end
    self.TargetRewardAniWidget.SW_Reward:SetActiveWidgetIndex(0)
  elseif TargetInfo.unlock_house_id and TargetInfo.unlock_house_id > 0 then
    local HouseInfo = self.HouseInfoList[TargetInfo.unlock_house_id]
    if HouseInfo then
      local HouseTypeDesc = "\230\136\191\228\186\167"
      local HouseServerData = self.HouseModule:GetHouseV2Data(TargetInfo.unlock_house_id)
      if HouseServerData then
        if HouseServerData:IsCentralHouse() then
          HouseTypeDesc = "\230\160\184\229\191\131\230\136\191\228\186\167"
        end
        local HouseIconPath = self.RealtyMainUI:GetHouseIconPath(TargetInfo.unlock_house_id)
        self.ParentController.IconLoader:LoadIcon(HouseIconPath, self.ParentController, self.ParentController.OnLoadIcon, self.TargetRewardAniWidget.Icon_Realty)
      end
      local HouseAddrDesc = string.format("\232\167\163\233\148\129%s[%s]", HouseTypeDesc, HouseInfo.FullShopAddressSub)
      self.TargetRewardAniWidget.Text_Realty:SetText(HouseAddrDesc)
    end
    self.TargetRewardAniWidget.SW_Reward:SetActiveWidgetIndex(1)
  else
    local ResponseReward = self.RealtyMainUI:GetFilterTargetGroupRewardResponse(TargetInfo)
    self.ResponseReward = ResponseReward
    self.TargetRewardAniUniFallView:BP_ResetItems(_SP.SPUtil.CountTableNum(ResponseReward))
  end
  if self.RealtyMainUI then
    self.RealtyMainUI:SetTargetRewardAniDisplayState(true)
  end
  self.WidgetBP.Ol_Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.TargetRewardAniWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.ParentController:PlayUserWidgetAnimation({
    WidgetBP = self.TargetRewardAniWidget,
    AnimationName = "Reward_In",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayTargetRewardRewardInAniEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  })
end

function lt_RealtySystem_QuestList:RefreshTargetRewardRedDot()
  if self.bIsCurrentTargetGroupFinalStage then
    self.TargetRewardWidget.RedDot_Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.TargetRewardWidget:IsAnimationPlaying(self.TargetRewardWidget.CanGet) then
      self.TargetRewardWidget:StopAnimation(self.TargetRewardWidget.CanGet)
    end
    self.TargetRewardWidget.VX_CanGet:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local TargetSatisfactionChangedList = self.RealtyMainUI:GetSatisfiedTargetIDList()
  local bShowRedDot = _SP.SPUtil.CountTableNum(TargetSatisfactionChangedList) == _SP.SPUtil.CountTableNum(self.HouseModule:GetCurrentTargetInfoConst())
  self.TargetRewardWidget.RedDot_Reward:SetVisibility(bShowRedDot and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local bIsAnimationPlaying = self.TargetRewardWidget:IsAnimationPlaying(self.TargetRewardWidget.CanGet)
  if bShowRedDot then
    if not bIsAnimationPlaying then
      self.TargetRewardWidget:PlayAnimation(self.TargetRewardWidget.CanGet)
    end
  else
    if bIsAnimationPlaying then
      self.TargetRewardWidget:StopAnimation(self.TargetRewardWidget.CanGet)
    end
    self.TargetRewardWidget.VX_CanGet:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_RealtySystem_QuestList:InitUniFallView()
  self.QuestItemUniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.QuestItemUniFallView.BP_OnEntryInitialized, self, self.OnQuestItemUniFallViewInitialized)
  self.QuestItemUniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.QuestItemUniFallView.BP_OnEntryReleased, self, self.OnQuestItemUniFallViewReleased)
  self.QuestItemUniFallViewInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.QuestItemUniFallView.BP_OnListInitFinished, self, self.OnQuestItemUniFallViewInitFinished)
  self.TargetRewardUniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TargetRewardUniFallView.BP_OnEntryInitialized, self, self.OnTargetRewardUniFallViewInitialized)
  self.TargetRewardUniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TargetRewardUniFallView.BP_OnEntryReleased, self, self.OnTargetRewardUniFallViewReleased)
  self.TargetRewardAniUniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TargetRewardAniUniFallView.BP_OnEntryInitialized, self, self.OnTargetRewardAniUniFallViewInitialized)
  self.TargetRewardAniUniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TargetRewardAniUniFallView.BP_OnEntryReleased, self, self.OnTargetRewardAniUniFallViewReleased)
end

function lt_RealtySystem_QuestList:UnInitUniFallView()
  if self.QuestItemUniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.QuestItemUniFallViewInitHandle)
    self.QuestItemUniFallViewInitHandle = nil
  end
  if self.QuestItemUniFallViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.QuestItemUniFallViewReleaseHandle)
    self.QuestItemUniFallViewReleaseHandle = nil
  end
  if self.QuestItemUniFallViewInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.QuestItemUniFallViewInitFinishedHandle)
    self.QuestItemUniFallViewInitFinishedHandle = nil
  end
  if self.TargetRewardUniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TargetRewardUniFallViewInitHandle)
    self.TargetRewardUniFallViewInitHandle = nil
  end
  if self.TargetRewardUniFallViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TargetRewardUniFallViewReleaseHandle)
    self.TargetRewardUniFallViewReleaseHandle = nil
  end
  if self.TargetRewardAniUniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TargetRewardAniUniFallViewInitHandle)
    self.TargetRewardAniUniFallViewInitHandle = nil
  end
  if self.TargetRewardAniUniFallViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TargetRewardAniUniFallViewReleaseHandle)
    self.TargetRewardAniUniFallViewReleaseHandle = nil
  end
end

function lt_RealtySystem_QuestList:GetTargetProgressText(TargetID, CurrProgress, TargetProgress)
  local CurrentTargetInfo = self.HouseModule:GetCurrentTargetInfoConst()
  local TargetInfo = CurrentTargetInfo and CurrentTargetInfo[TargetID]
  local TargetType = TargetInfo and TargetInfo.TargetType
  local HouseTargetType = _SP.DataManager.DataEnumTypeConfig.HouseTargetType
  if HouseTargetType and (TargetType == HouseTargetType.Money or TargetType == HouseTargetType.Revenue) then
    return string.format("<Highlight>%s</>/%s", self.HouseModule:FormatNumber(CurrProgress), self.HouseModule:FormatNumber(TargetProgress))
  end
  return string.format("<Highlight>%s</>/%s", tostring(CurrProgress), tostring(TargetProgress))
end

function lt_RealtySystem_QuestList:OnQuestItemUniFallViewInitialized(DelegateID, Index, Widget)
  if not self._bSkipNextQuestListIn and Widget and Widget.List_In then
    Widget:PlayAnimation(Widget.List_In)
  end
  self:_RefreshQuestItem(Index, Widget)
end

function lt_RealtySystem_QuestList:_RefreshQuestItem(Index, Widget)
  if not Index then
    _SP.Logger.LogWarn("lt_RealtySystem_QuestList:_RefreshQuestItem Index is nil")
    return
  end
  if not Widget then
    _SP.Logger.LogWarn("lt_RealtySystem_QuestList:_RefreshQuestItem Widget is nil")
    return
  end
  _SP.Logger.LogFormat("lt_RealtySystem_QuestList:_RefreshQuestItem Index:%s", Index)
  local ItemIndex = Index + 1
  self:BindQuestItemUniFallViewEvents(ItemIndex, Widget)
  local TargetIDList = self.RealtyMainUI:GetCurrentTargetIDList()
  local CurrTargetID = TargetIDList[ItemIndex]
  if CurrTargetID then
    local Desc = self.HouseModule:GetTargetDescription(CurrTargetID)
    local bProgress, CurrProgress, TargetProgress = self.HouseModule:GetTargetProgressInfo(CurrTargetID)
    local bIsSatisfied = self.HouseModule:IsTargetSatisfied(CurrTargetID)
    Widget.Btn_Click:SetIsEnabled(not bIsSatisfied)
    Widget.CP_Counting:SetVisibility(bProgress and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.ProgressBar_Quest:SetVisibility(bProgress and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.CheckBox_State:SetVisibility(self.bIsCurrentTargetGroupFinalStage and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.CheckBox_State:SetCheckedState(bIsSatisfied and UE.ECheckBoxState.Checked or UE.ECheckBoxState.Unchecked)
    Widget.Overlay:SetRenderOpacity(bIsSatisfied and 0.5 or 1)
    if bProgress then
      Widget.Text_Pro:SetText(self:GetTargetProgressText(CurrTargetID, CurrProgress, TargetProgress))
      if 0 ~= TargetProgress then
        Widget.ProgressBar_Quest:SetPercent(CurrProgress / TargetProgress)
      end
    end
    Widget.Text_QuestDesc:SetText(Desc)
    local bShowArrow = self.HouseModule:ShouldShowTargetArrow(CurrTargetID)
    Widget.Img_Arrow:SetVisibility(bShowArrow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function lt_RealtySystem_QuestList:OnQuestItemUniFallViewReleased(DelegateID, Index, Widget)
  self:UnBindQuestItemUniFallViewEvents(Index + 1)
end

function lt_RealtySystem_QuestList:OnQuestItemUniFallViewInitFinished()
  if self.WidgetBP.Ol_Normal then
    self.WidgetBP.Ol_Normal:SetRenderOpacity(1)
  end
  self._bSkipNextQuestListIn = false
end

function lt_RealtySystem_QuestList:BindQuestItemUniFallViewEvents(ItemIndex, Widget)
  self:UnBindQuestItemUniFallViewEvents(ItemIndex)
  self.QuestItemUniFallViewBindEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnQuestItemClicked, ItemIndex)
  }
end

function lt_RealtySystem_QuestList:UnBindQuestItemUniFallViewEvents(ItemIndex)
  local BindEvent = self.QuestItemUniFallViewBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(BindEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
end

function lt_RealtySystem_QuestList:UnBindAllQuestItemUniFallViewEvents()
  for index, BindEvent in pairs(self.QuestItemUniFallViewBindEvents) do
    if _SP.SPUtil.CountTableNum(BindEvent) > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
    end
  end
  self.QuestItemUniFallViewBindEvents = {}
end

function lt_RealtySystem_QuestList:OnQuestItemClicked(DelegateID, ItemIndex)
  local TargetIDList = self.RealtyMainUI:GetCurrentTargetIDList()
  local CurrTargetID = TargetIDList[ItemIndex]
  if CurrTargetID then
    self.HouseModule:OnTargetClicked(CurrTargetID)
  end
  self.RealtyMainUI:SetSelectedQuestItemIndex(ItemIndex)
end

function lt_RealtySystem_QuestList:GetRewardCountText(RewardInfo)
  local Count = RewardInfo and (RewardInfo.Count or RewardInfo.count) or 0
  if self.HouseModule and self.HouseModule.FormatNumber then
    return self.HouseModule:FormatNumber(tonumber(Count) or 0)
  end
  return tostring(Count or 0)
end

function lt_RealtySystem_QuestList:OnTargetRewardUniFallViewInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local CurrentHouseGroupData = self.RealtyMainUI:GetCurrentHouseGroupData()
  if CurrentHouseGroupData then
    local TotalReward = CurrentHouseGroupData.TotalReward or {}
    local RewardInfo = TotalReward[ItemIndex]
    if RewardInfo then
      self.ParentController.IconLoader:LoadIcon(RewardInfo.IconPath, self.ParentController, self.ParentController.OnLoadIcon, Widget.Img_Attribute)
      Widget.Text_Num:SetText(self:GetRewardCountText(RewardInfo))
    end
  end
end

function lt_RealtySystem_QuestList:OnTargetRewardUniFallViewReleased(DelegateID, Index, Widget)
end

function lt_RealtySystem_QuestList:OnTargetRewardAniUniFallViewInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if self.ResponseReward and self.ResponseReward[ItemIndex] then
    local RewardInfo = self.ResponseReward[ItemIndex]
    self.ParentController.IconLoader:LoadIcon(RewardInfo.icon_path, self.ParentController, self.ParentController.OnLoadIcon, Widget.Img_Attribute)
    Widget.Text_Num:SetText(self:GetRewardCountText(RewardInfo))
  end
end

function lt_RealtySystem_QuestList:OnTargetRewardAniUniFallViewReleased(DelegateID, Index, Widget)
end

return lt_RealtySystem_QuestList
