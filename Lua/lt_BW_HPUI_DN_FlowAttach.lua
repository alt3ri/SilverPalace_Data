local M = {}

function M.Attach(Cls)
  local RewardNodeState = {
    Claimed = 0,
    Normal = 1,
    Claimable = 2
  }
  local ProgressNodeState = {
    Completed = 0,
    Normal = 1,
    Activated = 2
  }
  local TruthNodeState = {
    Completed = 0,
    Normal = 1,
    Activated = 2
  }
  
  function Cls:InitFlowChartState()
    self.FlowChartState = {
      SelectedEntry = nil,
      EventMap = {},
      RewardClaimed = false
    }
    self.EventSlotNodeMap = {}
    self.RuntimeCurrentStage = 1
    self.CurrentHuntObject = nil
    self.CurrentHuntUIConfig = nil
    self.CurrentHuntConfig = nil
    self.HuntStatusChangedEventID = nil
    self.ClueStatusUpdatedEventID = nil
    self.EventIconPathMap = {}
    self.EventIconAppliedPathMap = {}
    self.BossAvatarIconPath = ""
    self.BossAvatarIconAppliedPath = ""
    self.BossBuffIconList = {}
    self.BossBuffEntryInitializedHandle = nil
    self._PendingHuntRewardClaim = false
    self._RewardEntryClickHandle = nil
    self._ProgressRibbonFocusClickHandles = {}
    self.EventUiPrefixClickRouteByPrefix = {}
    self.NotebookFlowChartEventConfig = {}
  end
  
  function Cls:GetHuntModule()
    if self.HuntModule == nil then
      self.HuntModule = _SP.ModuleManager:GetSubModule("MonsterHunt")
    end
    return self.HuntModule
  end
  
  function Cls:GetBossStagePresentationNodeID()
    local cfg = self.CurrentHuntConfig
    if not cfg then
      return 0
    end
    return self:GetFlowChartDataSystem():GetBossNodeID(cfg)
  end
  
  function Cls:GetRightPanelSystem()
    return self.ParentSubModule.SubSystems.RightPanelSystem
  end
  
  function Cls:GetFlowChartDataSystem()
    return self.ParentSubModule.SubSystems.FlowChartDataSystem
  end
  
  function Cls:GetLocalizedText(TextID)
    if nil == TextID or 0 == TextID or "" == TextID then
      return ""
    end
    local IntegerTextID = tonumber(TextID)
    if not IntegerTextID then
      return ""
    end
    local LocalizedTextID = IntegerTextID
    return _SP.MultiLanguageManager:GetLanguageTransData(LocalizedTextID) or ""
  end
  
  function Cls:GetClueConfigByNodeID(NodeID)
    if not NodeID or 0 == NodeID then
      return nil
    end
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
  end
  
  function Cls:SyncFormalFlowData()
    local FormalFlowData = self:GetFlowChartDataSystem():BuildSyncedDetectiveNotebookFormalFlowData()
    self:ApplyDetectiveNotebookFormalFlowData(FormalFlowData)
    return FormalFlowData
  end
  
  function Cls:ApplyDetectiveNotebookFormalFlowData(FormalFlowData)
    FormalFlowData = FormalFlowData or {}
    self.CurrentHuntObject = FormalFlowData.CurrentHuntObject
    self.CurrentHuntUIConfig = FormalFlowData.CurrentHuntUIConfig
    self.CurrentHuntConfig = FormalFlowData.CurrentHuntConfig
    self.EventSlotNodeMap = FormalFlowData.EventSlotNodeMap or {}
    self.NotebookFlowChartEventConfig = FormalFlowData.NotebookFlowChartEventConfig or {}
    self.FlowChartState = self.FlowChartState or {
      EventMap = {},
      GroupMap = {}
    }
    self.FlowChartState.EventMap = FormalFlowData.FlowChartState and FormalFlowData.FlowChartState.EventMap or {}
    self.RuntimeCurrentStage = FormalFlowData.RuntimeCurrentStage or 1
  end
  
  function Cls:ResetFlowChartState()
    self:InitFlowChartState()
  end
  
  function Cls:IsEventGroupCompleted(EventIDList)
    for _, EventID in ipairs(EventIDList) do
      local EventInfo = self.FlowChartState.EventMap[EventID]
      if not EventInfo or not EventInfo.Completed then
        return false
      end
    end
    return true
  end
  
  function Cls:GetCurrentStage()
    return self.RuntimeCurrentStage or 1
  end
  
  function Cls:GetNotebookActualColumnCount()
    local maxCol = self:GetFlowChartDataSystem():GetDetectiveNotebookColumnCount()
    if self.CurrentHuntObject and self.CurrentHuntObject.GetNotebookDisplaySegmentCount then
      local segCount = self.CurrentHuntObject:GetNotebookDisplaySegmentCount()
      if segCount > 0 then
        return math.min(segCount, maxCol)
      end
    end
    return maxCol
  end
  
  function Cls:IsBossFlowSplitForCurrentHunt()
    local HuntConfig = self.CurrentHuntConfig
    if not HuntConfig then
      return false
    end
    return self:GetFlowChartDataSystem():IsBossFlowSplit(HuntConfig, self.CurrentHuntUIConfig)
  end
  
  function Cls:GetFlowChartEventStage(EventID)
    return self:GetFlowChartDataSystem():GetDetectiveNotebookFlowChartEventStage(self, EventID)
  end
  
  function Cls:GetRewardUnlockStageP_ID()
    local HuntConfig = self.CurrentHuntConfig
    if not HuntConfig then
      return 0
    end
    return self:GetFlowChartDataSystem():GetBossNodeStageID(HuntConfig)
  end
  
  function Cls:HasAcceptedHunt()
    local HuntModule = self:GetHuntModule()
    return nil ~= HuntModule and nil ~= HuntModule:GetCurrentHuntObject() or false
  end
  
  function Cls:IsNodeTracked(NodeID)
    if not NodeID or 0 == NodeID then
      return false
    end
    local HuntModule = self:GetHuntModule()
    return nil ~= HuntModule and HuntModule:IsHuntNodeTrack(NodeID) or false
  end
  
  function Cls:IsEntrySelected(EntryType, EntryID)
    return self.FlowChartState.SelectedEntry ~= nil and self.FlowChartState.SelectedEntry.Type == EntryType and self.FlowChartState.SelectedEntry.Id == EntryID
  end
  
  function Cls:SetEntrySelected(EntryType, EntryID)
    self.FlowChartState.SelectedEntry = {Type = EntryType, Id = EntryID}
  end
  
  function Cls:SetSelectedEntryAndApplyVisual(EntryType, EntryID)
    local OldSelectedEntry = self.FlowChartState.SelectedEntry
    if OldSelectedEntry and OldSelectedEntry.Type == EntryType and OldSelectedEntry.Id == EntryID then
      return
    end
    self:SetEntrySelected(EntryType, EntryID)
    self:ApplyEntrySelectedVisual(OldSelectedEntry, false)
    self:ApplyEntrySelectedVisual(self.FlowChartState.SelectedEntry, true)
  end
  
  function Cls:RefreshFlowChartNewStageSectionUI(OldStage, NewStage)
    self:RefreshSectionVisibility()
    self:ApplyProgressArea()
    self:RefreshColumnSlotBoxes()
    self:PhaseRowsRefreshAllColumnPanels()
    self:ApplyBossAvatar()
    if OldStage ~= NewStage and self.RefreshAllEventItems then
      self:RefreshAllEventItems()
    end
  end
  
  function Cls:CanInteractEvent(EventID)
    return self:IsEventVisible(EventID)
  end
  
  function Cls:IsEventVisible(EventID)
    if 0 == self:GetFlowChartDataSystem():GetDetectiveNotebookFlowChartEventStage(self, EventID) then
      return false
    end
    local Cfg = self.NotebookFlowChartEventConfig and self.NotebookFlowChartEventConfig[EventID]
    if Cfg and Cfg.Column and self.IsStageColumnRevealDeferred and self:IsStageColumnRevealDeferred(Cfg.Column) then
      return false
    end
    local NodeID = self.EventSlotNodeMap[EventID]
    return nil ~= NodeID and 0 ~= NodeID and self:GetCurrentStage() >= self:GetFlowChartEventStage(EventID)
  end
  
  function Cls:IsEventCompleted(EventID)
    return self:GetFlowChartDataSystem():IsDetectiveNotebookFlowEventCompleted(self, EventID)
  end
  
  function Cls:IsStageConclusionVisible(StageIndex)
    local maxCol = self:GetNotebookActualColumnCount()
    if StageIndex < 1 or StageIndex > maxCol then
      return false
    end
    if not self.CurrentHuntObject then
      return false
    end
    local dataStageIdx = maxCol - StageIndex + 1
    return dataStageIdx >= 1 and maxCol >= dataStageIdx
  end
  
  function Cls:IsStageConclusionUnlocked(StageIndex)
    if not self.CurrentHuntObject or not self.CurrentHuntConfig then
      return false
    end
    local displayStage = self.RuntimeCurrentStage or 1
    return StageIndex <= displayStage
  end
  
  function Cls:GetRewardNodeState()
    local HuntObject = self.CurrentHuntObject
    if not HuntObject then
      return RewardNodeState.Normal
    end
    if self:IsRewardUnlockStageCompleted() then
      return RewardNodeState.Claimed
    end
    if HuntObject:CanClaimReward() then
      return RewardNodeState.Claimable
    end
    return RewardNodeState.Normal
  end
  
  function Cls:IsRewardUnlockStageCompleted()
    local HuntObject = self.CurrentHuntObject
    if not HuntObject then
      return false
    end
    local bCompleted = HuntObject:IsCompleted()
    return bCompleted
  end
  
  function Cls:CanClaimReward()
    local HuntObject = self.CurrentHuntObject
    if not HuntObject or not HuntObject.CanClaimReward then
      return false
    end
    return HuntObject:CanClaimReward()
  end
  
  function Cls:GetProgressNodeState(ProgressNodeID)
    local CurrentStage = self:GetCurrentStage()
    local HuntObject = self.CurrentHuntObject
    local L = self:GetFlowChartDataSystem():GetDetectiveNotebookLayoutConstants()
    local colMin = L.DisplayShowColumnMinStage
    local secondSeg = colMin[2] or 2
    local thirdSeg = colMin[3] or 3
    local segCount = HuntObject and HuntObject:GetNotebookDisplaySegmentCount() or 1
    local threshold = 1 == ProgressNodeID and secondSeg or thirdSeg
    if CurrentStage > threshold then
      return ProgressNodeState.Completed
    end
    if CurrentStage == threshold and CurrentStage <= segCount then
      if HuntObject and HuntObject:IsCurStageCompleted() then
        return ProgressNodeState.Activated
      end
      return ProgressNodeState.Normal
    end
    return ProgressNodeState.Normal
  end
  
  function Cls:GetTruthNodeState()
    local HuntObject = self.CurrentHuntObject
    if HuntObject and HuntObject.GetTruthNodeDisplayState then
      return HuntObject:GetTruthNodeDisplayState(self.CurrentHuntConfig, self.CurrentHuntUIConfig)
    end
    return TruthNodeState.Normal
  end
  
  function Cls:AreAllStage5NodesCompleted()
    local HuntObject = self.CurrentHuntObject
    local HuntConfig = self.CurrentHuntConfig
    local HuntUIConfig = self.CurrentHuntUIConfig
    if not HuntObject or not HuntConfig then
      return false
    end
    local FDS = self:GetFlowChartDataSystem()
    local bSplit = FDS:IsBossFlowSplit(HuntConfig, HuntUIConfig)
    if bSplit then
      local invSid = FDS:GetBossInvestigateStageID(HuntConfig, HuntUIConfig)
      local invCfg = 0 ~= invSid and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntStageTable, invSid) or nil
      local UINodeList = invCfg and invCfg.NodeIDList
      if UINodeList and #UINodeList > 0 then
        local sawNonZero = false
        for _, NodeID in ipairs(UINodeList) do
          local IntegerNodeID = NodeID
          if nil ~= IntegerNodeID and 0 ~= IntegerNodeID then
            sawNonZero = true
            if not HuntObject:IsNodeCompleted(IntegerNodeID) and not HuntObject:IsNodeAbandoned(IntegerNodeID) then
              return false
            end
          end
        end
        return sawNonZero
      end
    end
    local TargetStageP_ID = bSplit and FDS:GetBossInvestigateStageID(HuntConfig, HuntUIConfig) or FDS:GetBossNodeStageID(HuntConfig)
    if 0 == TargetStageP_ID then
      return false
    end
    local IntegerBossStageID = TargetStageP_ID
    local BossStageConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntStageTable, IntegerBossStageID)
    local NodeIDList = BossStageConfig and BossStageConfig.NodeIDList or nil
    if not NodeIDList or #NodeIDList <= 0 then
      return false
    end
    local sawTracked = false
    for _, NodeID in ipairs(NodeIDList) do
      local IntegerNodeID = NodeID
      if 0 ~= IntegerNodeID then
        sawTracked = true
        if not HuntObject:IsNodeCompleted(IntegerNodeID) and not HuntObject:IsNodeAbandoned(IntegerNodeID) then
          return false
        end
      end
    end
    return sawTracked
  end
  
  function Cls:ParseHuntRewardShow()
    local Result = {}
    local HuntModule = self:GetOtherSubModule("MonsterHunt")
    if HuntModule then
      local RewardInfoList = HuntModule:GetHuntRewardInfoList(self.CurrentHuntObject:GetHuntID())
      for _, RewardInfo in ipairs(RewardInfoList) do
        Result[#Result + 1] = {
          itemId = RewardInfo.ItemID,
          count = RewardInfo.ItemNum
        }
      end
    end
    return Result
  end
  
  function Cls:ShowHuntRewardPropsTips(CurClickIndex)
    local ParsedRewards = self:ParseHuntRewardShow()
    if #ParsedRewards <= 0 then
      _SP.Logger.LogWarn("lt_BW_HPUI_DN_FlowAttach:ShowHuntRewardPropsTips RewardShow empty, HuntID=%s", tostring(self.CurrentHuntObject and self.CurrentHuntObject:GetHuntID() or 0))
      return
    end
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      _SP.Logger.LogWarn("lt_BW_HPUI_DN_FlowAttach:ShowHuntRewardPropsTips Popup is nil")
      return
    end
    local ItemListIds = {}
    local ItemNumList = {}
    for _, Reward in ipairs(ParsedRewards) do
      ItemListIds[#ItemListIds + 1] = Reward.itemId
      ItemNumList[#ItemNumList + 1] = Reward.count
    end
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    PopupSystem:OnShowPropsTips({
      ItemListIds = ItemListIds,
      CurClickIndex = CurClickIndex or 1,
      ItemNumList = ItemNumList
    }, "HuntProcessBoardUI")
  end
  
  function Cls:ShowHuntObtainItemsPopup()
    local UIParam = {}
    for _, Reward in ipairs(self:ParseHuntRewardShow()) do
      UIParam[#UIParam + 1] = {
        id = Reward.itemId,
        num = Reward.count
      }
    end
    if #UIParam <= 0 then
      _SP.Logger.LogWarn("lt_BW_HPUI_DN_FlowAttach:ShowHuntObtainItemsPopup RewardShow empty")
      return
    end
    _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", UIParam, "ObtainItemsUI", {
      DependentGroups = {
        "HuntProcessBoardUI"
      }
    })
  end
  
  function Cls:TryCompletePendingHuntRewardClaim()
    if self:GetRewardNodeState() ~= RewardNodeState.Claimed then
      return
    end
    self._PendingHuntRewardClaim = false
    self:RefreshRewardNode()
  end
  
  function Cls:RequestRewardStageUnlock()
    local HuntObject = self.CurrentHuntObject
    if not HuntObject then
      return
    end
    local HuntModule = self:GetHuntModule()
    local NetworkSystem = HuntModule and HuntModule:GetNetworkSystem() or nil
    if not NetworkSystem then
      return
    end
    NetworkSystem:ReqUnlockNode(HuntObject:GetHuntID(), self:GetRewardUnlockStageP_ID())
  end
  
  function Cls:RefreshRewardNode()
    self:ApplyRewardNode()
  end
  
  function Cls:UnRegisterBossBuffDelegates()
    if self.BossBuffEntryInitializedHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BossBuffEntryInitializedHandle)
      self.BossBuffEntryInitializedHandle = nil
    end
  end
  
  function Cls:RegisterBossBuffDelegates()
    local ListWidget = self:GetBossBuffIconListWidget()
    if not ListWidget or self.BossBuffEntryInitializedHandle ~= nil then
      return
    end
    if ListWidget.BP_OnEntryInitialized then
      self.BossBuffEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ListWidget.BP_OnEntryInitialized, self, self.OnBossBuffEntryInitialized)
    end
  end
  
  function Cls:SetListItemCount(ListWidget, Count)
    if ListWidget and ListWidget.BP_SetListItems then
      ListWidget:BP_SetListItems(Count)
    end
  end
  
  function Cls:GetEntryWidget(ListWidget, ItemIndex)
    if not ListWidget or not ListWidget.GetEntryWidgetFromItem then
      return nil
    end
    return ListWidget:GetEntryWidgetFromItem(ItemIndex)
  end
  
  function Cls:LoadTextureToBuffIcon(IconPath, TargetWidget)
    if not IconPath or "" == IconPath or not TargetWidget then
      return
    end
    self._BossBuffIconLoadHandle = self._BossBuffIconLoadHandle or {}
    local Handle = _SP.LoadManager:AsyncLoadAsset(IconPath, self, self.OnLoadBossBuffIconFinished, {TargetWidget, IconPath}, "BigWorld")
    self._BossBuffIconLoadHandle[Handle] = true
  end
  
  function Cls:OnLoadBossBuffIconFinished(DelegateID, Texture, TargetWidget, IconPath, ErrorCode)
    if self._BossBuffIconLoadHandle then
      self._BossBuffIconLoadHandle[DelegateID] = nil
    end
    if nil ~= ErrorCode and 0 ~= ErrorCode then
      return
    end
    if not Texture or not TargetWidget then
      return
    end
    if TargetWidget.SetBrushFromTexture then
      TargetWidget:SetBrushFromTexture(Texture)
    end
  end
  
  function Cls:CollectBossBuffIconPathList()
    local Result = {}
    local EffectGroupID = self.CurrentHuntUIConfig and self.CurrentHuntUIConfig.EffectGroupID or 0
    if not EffectGroupID or 0 == EffectGroupID then
      return Result
    end
    local EffectConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntEffectGroupTable)
    for _, EffectConfig in pairs(EffectConfigTable or {}) do
      if EffectConfig.EffectGroupID == EffectGroupID then
        local IconPath = EffectConfig.EffectIcon or ""
        if "" ~= IconPath then
          Result[#Result + 1] = IconPath
        end
      end
    end
    table.sort(Result, function(A, B)
      return (A or "") < (B or "")
    end)
    return Result
  end
  
  function Cls:OnBossBuffEntryInitialized(DelegateID, ItemIndex, EntryWidget)
    local IconPath = self.BossBuffIconList and self.BossBuffIconList[ItemIndex + 1] or nil
    if not (EntryWidget and IconPath) or "" == IconPath then
      return
    end
    local IconWidget = EntryWidget.Icon_Buff
    if IconWidget then
      self:LoadTextureToBuffIcon(IconPath, IconWidget)
    end
  end
  
  function Cls:RefreshEventIcon(EventID, PrefixOverride)
    local Prefix = PrefixOverride or self:GetEventPrefix(EventID)
    local BindingName = Prefix .. "_Icon_Event_SetBrushFromTexture"
    local NodeID = self.EventSlotNodeMap[EventID]
    local ClueConfig = self:GetClueConfigByNodeID(NodeID)
    local IconPath = ClueConfig and ClueConfig.BoardImagePath or ""
    self:ApplyAsyncIconLoad("Event", EventID, BindingName, IconPath, self:IsEventVisible(EventID))
  end
  
  function Cls:RefreshEventItem(EventID, PrefixOverride)
    self:ApplyEventItem(EventID, PrefixOverride)
  end
  
  function Cls:ApplyEventItem(EventID, PrefixOverride)
    local EventInfo = self.FlowChartState.EventMap[EventID]
    local Prefix = PrefixOverride or self:GetEventPrefix(EventID)
    local bVisible = self:IsEventVisible(EventID)
    self:SetBindingVisibility(Prefix .. "_Visibility", bVisible)
    local bFinishedShown = EventInfo and EventInfo.Completed or false
    self:SetBindingVisibility(Prefix .. "_Overlay_Finished_Visibility", bFinishedShown)
    self:SetBindingVisibility(Prefix .. "_Img_Finished_Visibility", bFinishedShown)
    self:SetBindingVisibility(Prefix .. "_Icon_Event_Visibility", not bFinishedShown)
    self:SetBindingVisibility(Prefix .. "_Overlay_Hover_Visibility", false)
    self:SetBindingVisibility(Prefix .. "_Img_Selected_Visibility", bVisible and self:IsEntrySelected("Event", EventID))
    self:SetBindingProperty(Prefix .. "_Btn_Click_bIsEnabled", bVisible)
    self:RefreshEventIcon(EventID, Prefix)
  end
  
  function Cls:RefreshStageConclusionItem(StageIndex)
    self:ApplyStageConclusionItem(StageIndex)
  end
  
  function Cls:RefreshAllEventItems()
    for EventID, _ in pairs(self:GetFlowChartDataSystem():GetDetectiveNotebookFlowChartEventConfig(self)) do
      self:RefreshEventItem(EventID)
    end
  end
  
  function Cls:RefreshAllConclusionItems()
    local maxCol = self:GetNotebookActualColumnCount()
    for stageIdx = 1, maxCol do
      self:RefreshStageConclusionItem(stageIdx)
    end
  end
  
  function Cls:OpenRightPanelByNodeID(NodeID)
    if not NodeID or 0 == NodeID then
      return
    end
    self:GetRightPanelSystem():OpenRightPanelByNodeID(NodeID)
  end
  
  function Cls:HandleEventClicked(EventID)
    if not self:CanInteractEvent(EventID) then
      return
    end
    self:SetSelectedEntryAndApplyVisual("Event", EventID)
    self:OpenRightPanelByNodeID(self.EventSlotNodeMap[EventID] or 0)
  end
  
  function Cls:HandleStageConclusionClicked(StageIndex)
    if not self:IsStageConclusionVisible(StageIndex) then
      return
    end
    if not self.CurrentHuntObject or not self.CurrentHuntConfig then
      return
    end
    local FDS = self:GetFlowChartDataSystem()
    local maxCol = self:GetNotebookActualColumnCount()
    local dataStageIdx = maxCol - StageIndex + 1
    if self.RuntimeCurrentStage == dataStageIdx and self.CurrentHuntObject:IsCurStageCompleted() then
      self:RequestStageAdvance(dataStageIdx)
      local prefix = self:GetStageConclusionPrefix(StageIndex)
      self:SetBindingVisibility(prefix .. "_Overlay_NotActivated_Visibility", false)
      return
    end
    local stagePId = FDS:GetPStageIDForDisplayOrder(self.CurrentHuntConfig, dataStageIdx)
    if 0 ~= stagePId then
      self:OpenRightPanelByNodeID(stagePId)
    end
  end
  
  function Cls:RequestStageAdvance(dataStageIdx)
    local HuntObject = self.CurrentHuntObject
    if not HuntObject then
      return
    end
    local FDS = self:GetFlowChartDataSystem()
    local stagePId = FDS:GetPStageIDForDisplayOrder(self.CurrentHuntConfig, dataStageIdx)
    if 0 == stagePId then
      return
    end
    local HuntModule = self:GetHuntModule()
    local NetworkSystem = HuntModule and HuntModule:GetNetworkSystem() or nil
    if not NetworkSystem then
      return
    end
    NetworkSystem:ReqUnlockNode(HuntObject:GetHuntID(), stagePId)
  end
  
  function Cls:RegisterHuntEvents()
    local HuntModule = self:GetHuntModule()
    if not HuntModule then
      return
    end
    if not self.HuntStatusChangedEventID then
      self.HuntStatusChangedEventID = HuntModule:RegistHuntTargetStatusChangedEvent(self, self.OnHuntTargetStatusChanged)
    end
    if not self.ClueStatusUpdatedEventID then
      self.ClueStatusUpdatedEventID = HuntModule:RegistClueStatusUpdatedEvent(self, self.OnClueStatusUpdated)
    end
  end
  
  function Cls:UnRegisterHuntEvents()
    local HuntModule = self:GetHuntModule()
    if not HuntModule then
      return
    end
    if self.HuntStatusChangedEventID then
      HuntModule:_UnRegistHuntTargetStatusChangedEvent(self.HuntStatusChangedEventID)
      self.HuntStatusChangedEventID = nil
    end
    if self.ClueStatusUpdatedEventID then
      HuntModule:_UnRegistClueStatusUpdatedEvent(self.ClueStatusUpdatedEventID)
      self.ClueStatusUpdatedEventID = nil
    end
  end
  
  function Cls:OnHuntTargetStatusChanged(HuntID, _HuntData)
    if not self.WidgetBP or not self.WidgetBP:IsValid() then
      return
    end
    if not self.CurrentHuntObject or self.CurrentHuntObject:GetHuntID() ~= HuntID then
      self:ResetFlowChartState()
      self:RefreshFlowChartUI()
      return
    end
    local OldDisplayStage = self.RuntimeCurrentStage or 1
    self:SyncFormalFlowData()
    local NewDisplayStage = self.RuntimeCurrentStage or 1
    if OldDisplayStage < NewDisplayStage then
      self._DeferStageColumnRevealUntilCommonIn = NewDisplayStage
      self:RefreshFlowChartNewStageSectionUI(OldDisplayStage, NewDisplayStage)
      local maxCol = self:GetNotebookActualColumnCount()
      local umgCol = maxCol - OldDisplayStage + 1
      if self.PlayStageConclusionUnlockAnim then
        self:PlayStageConclusionUnlockAnim(umgCol, NewDisplayStage)
      end
    else
      self:ApplyProgressArea()
      self:RefreshAllConclusionItems()
    end
    self:TryCompletePendingHuntRewardClaim()
  end
  
  function Cls:OnClueStatusUpdated(ClueID, _ClueData)
    if not self.WidgetBP or not self.WidgetBP:IsValid() then
      return
    end
    if not self.CurrentHuntObject then
      return
    end
    local bNeedRefreshConclusion = false
    for EventID, NodeID in pairs(self.EventSlotNodeMap or {}) do
      if NodeID == ClueID then
        local EventInfo = self.FlowChartState.EventMap[EventID]
        EventInfo.Completed = self:IsEventCompleted(EventID)
        self:RefreshEventItem(EventID)
        bNeedRefreshConclusion = true
      end
    end
    local presNid = self:GetBossStagePresentationNodeID()
    if 0 ~= presNid and presNid == ClueID then
      self:ApplyBossAvatar()
      bNeedRefreshConclusion = true
    end
    if bNeedRefreshConclusion then
      self:RefreshAllConclusionItems()
      self:RefreshSectionVisibility()
      self:ApplyProgressArea()
    end
  end
  
  function Cls:HandleBossClicked()
    if not self.CurrentHuntObject then
      return
    end
    self:SetSelectedEntryAndApplyVisual("Boss", 1)
    local nid = self:GetBossStagePresentationNodeID()
    self:OpenRightPanelByNodeID(nid > 0 and nid or 0)
  end
  
  function Cls:HandleBossHovered()
    if not self.CurrentHuntObject then
      return
    end
    for _, Prefix in ipairs(self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()) do
      self:SetBindingVisibility(Prefix .. "_Overlay_Hover_Visibility", true)
    end
  end
  
  function Cls:HandleBossUnhovered()
    local bSel = self:IsEntrySelected("Boss", 1)
    for _, Prefix in ipairs(self:GetFlowChartDataSystem():EnumerateDetectiveNotebookBossAvatarPrefixes()) do
      self:SetBindingVisibility(Prefix .. "_Overlay_Hover_Visibility", bSel)
    end
  end
  
  function Cls:UnBindProgressRibbonFocusEntryClick(ItemIndex)
    local Handle = self._ProgressRibbonFocusClickHandles and self._ProgressRibbonFocusClickHandles[ItemIndex]
    if Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
      self._ProgressRibbonFocusClickHandles[ItemIndex] = nil
    end
  end
  
  function Cls:UnBindProgressRewardEntryClick()
    if self._RewardEntryClickHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardEntryClickHandle)
      self._RewardEntryClickHandle = nil
    end
  end
  
  function Cls:UnBindAllProgressRibbonEntryClicks()
    self:UnBindProgressRewardEntryClick()
    if self._ProgressRibbonFocusClickHandles then
      for ItemIndex, Handle in pairs(self._ProgressRibbonFocusClickHandles) do
        if Handle then
          _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
        end
        self._ProgressRibbonFocusClickHandles[ItemIndex] = nil
      end
    end
  end
  
  function Cls:BindProgressRibbonEntryClick(EntryWidget, ItemIndex)
    if not EntryWidget then
      return
    end
    local Node = EntryWidget.Node
    if not Node then
      return
    end
    local BtnClick = Node.Btn_ClickArea
    if not BtnClick or not BtnClick.OnClicked then
      return
    end
    if 0 == ItemIndex then
      self:UnBindProgressRewardEntryClick()
      self._RewardEntryClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(BtnClick.OnClicked, self, self.HandleRewardClicked)
      return
    end
    self:UnBindProgressRibbonFocusEntryClick(ItemIndex)
    self._ProgressRibbonFocusClickHandles = self._ProgressRibbonFocusClickHandles or {}
    self._ProgressRibbonFocusClickHandles[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(BtnClick.OnClicked, self, self.HandleProgressRibbonFocusClicked, ItemIndex)
  end
  
  function Cls:HandleProgressRibbonFocusClicked(DelegateID, ItemIndex)
    if not self.CurrentHuntObject or not self.WidgetBP then
      return
    end
    local L = self:GetFlowChartDataSystem():GetDetectiveNotebookLayoutConstants()
    local slotCount = self:ComputeNotebookProgressRibbonListSlotCount()
    if ItemIndex < 0 or ItemIndex >= slotCount then
      return
    end
    if ItemIndex == L.ProgressRibbonEntryTruth then
      self:FocusDragAtBoss(true)
      return
    end
    local segIndex = slotCount - ItemIndex
    if segIndex < 1 then
      return
    end
    self:FocusDragAtDataStage(segIndex, true)
  end
  
  function Cls:HandleRewardClicked()
    local RewardState = self:GetRewardNodeState()
    if RewardState == RewardNodeState.Claimed then
      return
    end
    if RewardState == RewardNodeState.Normal then
      self:ShowHuntRewardPropsTips()
      return
    end
    if RewardState == RewardNodeState.Claimable then
      self:RequestRewardStageUnlock()
      self.ParentSubModule:CloseRightPanel()
    end
  end
  
  function Cls:HandleOpenHuntBag()
    local HuntModule = self:GetHuntModule()
    if HuntModule then
      HuntModule:OpenHuntBagUI()
    end
  end
  
  function Cls:CancelFlowAttachAsyncIconLoads()
    if self._BossBuffIconLoadHandle then
      for Handle, _ in pairs(self._BossBuffIconLoadHandle) do
        _SP.LoadManager:ReleaseLoadHandle(Handle)
      end
      self._BossBuffIconLoadHandle = {}
    end
  end
end

return M
