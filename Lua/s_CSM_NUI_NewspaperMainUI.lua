local s_CSM_NUI_NewspaperMainUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WIDGET_NAME = "UMG_NewsPaper"

function s_CSM_NUI_NewspaperMainUI:OnConstruct(waitingList)
  self._TrackNewspaperActionID = nil
  self.bSkipNewspaperStartOnShow = false
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.NewspaperMainUI,
    WidgetName = WIDGET_NAME
  })
end

function s_CSM_NUI_NewspaperMainUI:OnInitialize(waitingList)
  self.PadSelectedSlot = nil
end

function s_CSM_NUI_NewspaperMainUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_NUI_NewspaperMainUI:OnActive()
end

function s_CSM_NUI_NewspaperMainUI:OnSystemFunctionSwitchStart(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, SystemFunctionType)
  if "NewspaperMainUI" == SystemFunctionGroup_Belong and "NewspaperMainUI" == SystemFunctionGroup_To then
    self.bSkipNewspaperStartOnShow = "NewspaperHistoryUI" == SystemFunctionGroup_From
  end
end

function s_CSM_NUI_NewspaperMainUI:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result, SystemFunctionType)
  if "NewspaperMainUI" == SystemFunctionGroup_Belong and "NewspaperMainUI" == SystemFunctionGroup_To then
    self.bSkipNewspaperStartOnShow = false
  end
end

function s_CSM_NUI_NewspaperMainUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  local MessageID = self:_ReadScrollMessageID(Params)
  if type(MessageID) == "number" and MessageID > 0 and 0 == MessageID % 1 then
    self.PendingScrollMessageID = MessageID
  else
    self.PendingScrollMessageID = nil
  end
end

function s_CSM_NUI_NewspaperMainUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self.PadSelectedSlot = nil
  s_CSM_NUI_NewspaperMainUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_CSM_NUI_NewspaperMainUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.PadSelectedSlot = nil
  s_CSM_NUI_NewspaperMainUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_CSM_NUI_NewspaperMainUI:OnSystemFunctionUnLoad(Params, SystemFunctionType)
  self.PendingScrollMessageID = nil
  self.PadSelectedSlot = nil
end

function s_CSM_NUI_NewspaperMainUI:_ReadScrollMessageID(Params)
  if type(Params) ~= "table" then
    return nil
  end
  local LoadParams = Params.LoadParams
  if type(LoadParams) == "table" then
    local OpenParams = LoadParams.NewspaperMainUI
    if type(OpenParams) == "table" and type(OpenParams.MessageID) == "number" then
      return OpenParams.MessageID
    end
    for _, Value in pairs(LoadParams) do
      if type(Value) == "table" and type(Value.MessageID) == "number" then
        return Value.MessageID
      end
    end
  end
  local SwitcherParams = Params.SwitcherParams
  if type(SwitcherParams) == "table" and type(SwitcherParams.MessageID) == "number" then
    return SwitcherParams.MessageID
  end
  return nil
end

function s_CSM_NUI_NewspaperMainUI:GetPadSelectedSlot()
  return self.PadSelectedSlot
end

function s_CSM_NUI_NewspaperMainUI:SetPadSelectedSlot(SlotIndex)
  if type(SlotIndex) ~= "number" or SlotIndex < 1 or SlotIndex > 4 or 0 ~= SlotIndex % 1 then
    self.PadSelectedSlot = nil
    return
  end
  self.PadSelectedSlot = SlotIndex
end

function s_CSM_NUI_NewspaperMainUI:TakePendingScrollMessageID()
  local MessageID = self.PendingScrollMessageID
  self.PendingScrollMessageID = nil
  if type(MessageID) ~= "number" or MessageID <= 0 then
    return nil
  end
  return MessageID
end

function s_CSM_NUI_NewspaperMainUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_NUI_NewspaperMainUI:ShowPublishRewardThenExit(ItemList)
  if self._bWaitingPublishRewardClose then
    return
  end
  if type(ItemList) ~= "table" or 0 == #ItemList then
    _SP.Logger.LogWarn("[NewspaperMainUI] publish reward list is empty, exit to HUD")
    self:TryExitToHUD()
    return
  end
  local Controller = _SP.SystemFunctionController
  if nil == Controller or nil == Controller.SwitchGroupBySystemLogic then
    _SP.Logger.LogWarn("[NewspaperMainUI] SystemFunctionController missing, exit to HUD")
    self:TryExitToHUD()
    return
  end
  self:_BindPublishRewardClosed()
  if nil == self._publishRewardClosedBindID then
    _SP.Logger.LogWarn("[NewspaperMainUI] ObtainItemsPopup close callback missing, exit to HUD")
    self:TryExitToHUD()
    return
  end
  self._bWaitingPublishRewardClose = true
  local Handle = Controller:SwitchGroupBySystemLogic("ObtainItemsPopup", ItemList, "ObtainItemsUI", {
    DependentGroups = {
      "NewspaperMainUI"
    }
  })
  if nil == Handle then
    self._bWaitingPublishRewardClose = false
    _SP.Logger.LogWarn("[NewspaperMainUI] ObtainItemsPopup switch failed, exit to HUD")
    self:TryExitToHUD()
  end
end

function s_CSM_NUI_NewspaperMainUI:TryExitToHUD()
  if self.HandleProxy and self.HandleProxy.TryExitSystemToHUD then
    self.HandleProxy:TryExitSystemToHUD()
  end
end

function s_CSM_NUI_NewspaperMainUI:_BindPublishRewardClosed()
  if self._publishRewardClosedBindID ~= nil then
    return
  end
  local Popup = self:GetOtherSubModule("ObtainItemsPopup")
  if nil == Popup or nil == Popup.RegisterOnObtainItemsUIClosedDelegate then
    return
  end
  self._publishRewardClosedBindID = Popup:RegisterOnObtainItemsUIClosedDelegate(self, self.OnPublishRewardClosed)
end

function s_CSM_NUI_NewspaperMainUI:_UnbindPublishRewardClosed()
  if self._publishRewardClosedBindID ~= nil then
    local Popup = self:GetOtherSubModule("ObtainItemsPopup")
    if nil ~= Popup and nil ~= Popup.UnRegisterOnObtainItemsUIClosedDelegate then
      Popup:UnRegisterOnObtainItemsUIClosedDelegate(self._publishRewardClosedBindID)
    end
    self._publishRewardClosedBindID = nil
  end
  self._bWaitingPublishRewardClose = false
end

function s_CSM_NUI_NewspaperMainUI:OnPublishRewardClosed()
  if not self._bWaitingPublishRewardClose then
    return
  end
  self._bWaitingPublishRewardClose = false
  self:TryExitToHUD()
end

function s_CSM_NUI_NewspaperMainUI:GetEditingPeriodID()
  local Newspaper = self.ParentSubModule and self.ParentSubModule:GetOtherSubModule("Newspaper")
  if nil == Newspaper or nil == Newspaper.GetPublicationState then
    return 0
  end
  local State = Newspaper:GetPublicationState()
  local PeriodID = type(State) == "table" and State.PeriodID or 0
  if type(PeriodID) ~= "number" then
    return 0
  end
  if State.bPublished == true then
    return PeriodID + 1
  end
  return PeriodID
end

function s_CSM_NUI_NewspaperMainUI:_IsValidSlotComposition(Slots, ExpectedCount)
  if type(Slots) ~= "table" or #Slots ~= ExpectedCount then
    return false
  end
  local Count = 0
  for Index, MessageID in pairs(Slots) do
    if type(Index) ~= "number" or Index <= 0 or 0 ~= Index % 1 or ExpectedCount < Index or type(MessageID) ~= "number" or MessageID <= 0 or 0 ~= MessageID % 1 then
      return false
    end
    Count = Count + 1
  end
  return Count == ExpectedCount
end

function s_CSM_NUI_NewspaperMainUI:TrackDataReport_Newspaper_NewspaperStart()
  if self.bSkipNewspaperStartOnShow then
    self.bSkipNewspaperStartOnShow = false
    return false
  end
  self._TrackNewspaperActionID = nil
  local TrackSystem = _SP.TrackSystem
  if nil == TrackSystem then
    _SP.Logger.LogWarn("[NewspaperMainUI] TrackDataReport_Newspaper_NewspaperStart: TrackSystem unavailable")
    return false
  end
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper then
    _SP.Logger.LogWarn("[NewspaperMainUI] TrackDataReport_Newspaper_NewspaperStart: Newspaper unavailable")
    return false
  end
  local ActionID = TrackSystem:UpdateActionID("Newspaper")
  if type(ActionID) ~= "number" or ActionID <= 0 or 0 ~= ActionID % 1 then
    _SP.Logger.LogWarn("[NewspaperMainUI] TrackDataReport_Newspaper_NewspaperStart: invalid action ID")
    return false
  end
  self._TrackNewspaperActionID = ActionID
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.action_id = ActionID
  EventData.news_id = tostring(Newspaper:GetPeriodID())
  EventData.if_published = Newspaper:GetPublicationState().bPublished and "1" or "0"
  TrackSystem:ActiveFunctionalTrack(TrackSystem.Config.Event_ID.Click, TrackSystem.Config.CategoryType.Newspaper, TrackSystem.Config.SubCategoryType.Newspaper_Start, EventData)
  return true
end

function s_CSM_NUI_NewspaperMainUI:TrackDataReport_Newspaper_NewspaperPublish()
  local TrackSystem = _SP.TrackSystem
  if nil == TrackSystem then
    _SP.Logger.LogWarn("[NewspaperMainUI] TrackDataReport_Newspaper_NewspaperPublish: TrackSystem unavailable")
    return false
  end
  if nil == self._TrackNewspaperActionID then
    _SP.Logger.LogWarn("[NewspaperMainUI] TrackDataReport_Newspaper_NewspaperPublish: no start track for this opening")
    return false
  end
  if TrackSystem:GetActionID("Newspaper") ~= self._TrackNewspaperActionID then
    _SP.Logger.LogWarn("[NewspaperMainUI] TrackDataReport_Newspaper_NewspaperPublish: action ID mismatch")
    return false
  end
  local Newspaper = self:GetOtherSubModule("Newspaper")
  if nil == Newspaper then
    _SP.Logger.LogWarn("[NewspaperMainUI] TrackDataReport_Newspaper_NewspaperPublish: Newspaper unavailable")
    return false
  end
  local Slots = Newspaper:GetSlotComposition()
  local SlotCount = Newspaper.SubModuleConfig.NewspaperConfig.SlotCount
  if not self:_IsValidSlotComposition(Slots, SlotCount) then
    _SP.Logger.LogWarn("[NewspaperMainUI] TrackDataReport_Newspaper_NewspaperPublish: incomplete composition")
    return false
  end
  local ClueParts = {}
  for Slot = 1, SlotCount do
    ClueParts[#ClueParts + 1] = string.format("%d:%d", Slot, Slots[Slot])
  end
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.clue_list = table.concat(ClueParts, ";")
  EventData.click_result = "1"
  EventData.news_id = tostring(Newspaper:GetPeriodID())
  EventData.action_id = self._TrackNewspaperActionID
  TrackSystem:ActiveFunctionalTrack(TrackSystem.Config.Event_ID.Click, TrackSystem.Config.CategoryType.Newspaper, TrackSystem.Config.SubCategoryType.Newspaper_Publish, EventData)
  return true
end

function s_CSM_NUI_NewspaperMainUI:OnClear(waitingList)
  self._TrackNewspaperActionID = nil
  self.bSkipNewspaperStartOnShow = false
end

function s_CSM_NUI_NewspaperMainUI:OnUnInitialize()
  self:_UnbindPublishRewardClosed()
  self._TrackNewspaperActionID = nil
  self.bSkipNewspaperStartOnShow = false
  self.HandleProxy = nil
  self.PadSelectedSlot = nil
end

return s_CSM_NUI_NewspaperMainUI
