local c_UMG_AffinityUI_Play_List_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function CountAffinityReadDebugIDs(IDSet)
  local Count = 0
  for _ in pairs(IDSet or {}) do
    Count = Count + 1
  end
  return Count
end

local function FormatAffinityReadDebugIDSet(IDSet)
  local IDs = {}
  for ID in pairs(IDSet or {}) do
    IDs[#IDs + 1] = tostring(ID)
  end
  table.sort(IDs)
  return table.concat(IDs, ",")
end

local function FormatAffinityReadDebugIDList(IDList)
  local IDs = {}
  for _, ID in ipairs(IDList or {}) do
    IDs[#IDs + 1] = tostring(ID)
  end
  table.sort(IDs)
  return table.concat(IDs, ",")
end

function c_UMG_AffinityUI_Play_List_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.VoiceRedDotRegIDs = {}
  self.PlayItemListBindEvents = {}
  self._ViewedVoiceIDs = {}
  self._ReadRequestedVoiceIDs = {}
  self._ReadCtxCharUID = 0
  self.bVoiceListShown = false
  self.PlayItemList = self.WidgetBP.UniFallView_Play
  if self.PlayItemList and self.PlayItemList.BP_OnListViewScrolled then
    self.PlayListScrolledHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.PlayItemList.BP_OnListViewScrolled, self, self.OnPlayListViewScrolled)
  end
  self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.OnSwitchCharacterShow)
  self.OnSelectedPlayItemEndDelID = self.AffinityMainUI:RegisterOnSelectedPlayItemEnd(self, self.OnSelectedPlayItemEnd)
  self.EPlayState = {NotPlayed = false, IsPlaying = true}
  self.AudioSystem = _SP.GetSPGameSystem(UE.USPAudioSystem.StaticClass())
end

function c_UMG_AffinityUI_Play_List_V2:OnUnInitialize()
  self.bVoiceListShown = false
  self:_FlushVoiceRead("OnUnInitialize")
  if self.PlayListScrolledHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PlayListScrolledHandle)
    self.PlayListScrolledHandle = nil
  end
  if nil ~= self.PlayItemListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PlayItemListInitHandle)
    self.PlayItemListInitHandle = nil
  end
  if nil ~= self.PlayItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PlayItemListReleaseHandle)
    self.PlayItemListReleaseHandle = nil
  end
  if self.OnSwitchCharacterShowDeleID then
    self.AffinityMainUI:UnRegisterOnSwitchCharacterShow(self.OnSwitchCharacterShowDeleID)
    self.OnSwitchCharacterShowDeleID = nil
  end
  self:UnBindPlayItemEvents()
  self:UnRegisterAllVoiceRedDot()
  self:_CleanVoiceRedDotIndicator()
end

function c_UMG_AffinityUI_Play_List_V2:OnShow()
  self.bVoiceListShown = true
  self:_CaptureVoiceReadCtx()
  self.AffinityMainUI:SetCurrPlayingID(-1)
  self:RefreshPlayList()
end

function c_UMG_AffinityUI_Play_List_V2:FlushReadOnPageLeave(Reason)
  self.bVoiceListShown = false
  self:_FlushVoiceRead(Reason or "MainPageSwitch")
end

function c_UMG_AffinityUI_Play_List_V2:OnHidden()
  self:FlushReadOnPageLeave("OnHidden")
  self:_CleanVoiceRedDotIndicator()
end

function c_UMG_AffinityUI_Play_List_V2:_ResolveVoiceReadCharUID(DetailData)
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID() or 0
  if type(CharUID) == "number" and CharUID > 0 then
    return CharUID, "CurrentCharacterUID"
  end
  DetailData = DetailData or self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  CharUID = DetailData and DetailData.UniqueID or 0
  if type(CharUID) == "number" and CharUID > 0 then
    return CharUID, "DetailData.UniqueID"
  end
  return 0, "Unavailable"
end

function c_UMG_AffinityUI_Play_List_V2:_EnsureVoiceReadCtxUID(DetailData)
  if type(self._ReadCtxCharUID) == "number" and self._ReadCtxCharUID > 0 then
    return self._ReadCtxCharUID
  end
  local CharUID, Source = self:_ResolveVoiceReadCharUID(DetailData)
  if CharUID > 0 then
    self._ReadCtxCharUID = CharUID
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] Voice ReadCtxResolved CharUID=%s Source=%s ViewedCount=%s", tostring(CharUID), tostring(Source), tostring(CountAffinityReadDebugIDs(self._ViewedVoiceIDs)))
  end
  return self._ReadCtxCharUID or 0
end

function c_UMG_AffinityUI_Play_List_V2:_CaptureVoiceReadCtx()
  local DetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local CharUID, Source = self:_ResolveVoiceReadCharUID(DetailData)
  self._ReadCtxCharUID = CharUID
  self._ViewedVoiceIDs = {}
  self._ReadRequestedVoiceIDs = {}
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Voice ReadCtxCapture CharUID=%s Source=%s DetailUID=%s", tostring(CharUID), tostring(Source), tostring(DetailData and DetailData.UniqueID))
end

function c_UMG_AffinityUI_Play_List_V2:_CollectVisibleVoiceIDs(Reason)
  if not self.bVoiceListShown or not self.PlayItemList then
    return
  end
  local DetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local CharUID = self:_EnsureVoiceReadCtxUID(DetailData)
  local Voices = DetailData and DetailData.Voices or {}
  local ItemCount = self.PlayItemList:GetListItems() or 0
  local VisibleIndexes = {}
  local AddedIDs = {}
  for Index = 0, ItemCount - 1 do
    if self.PlayItemList:BP_IsItemVisible(Index) then
      VisibleIndexes[#VisibleIndexes + 1] = Index
      local VoiceData = Voices[Index + 1]
      local VoiceID = VoiceData and VoiceData.ID
      if CharUID > 0 and VoiceData and VoiceData.IsUnlocked and type(VoiceID) == "number" and VoiceID > 0 and not self._ViewedVoiceIDs[VoiceID] then
        self._ViewedVoiceIDs[VoiceID] = true
        AddedIDs[#AddedIDs + 1] = VoiceID
      end
    end
  end
  if #AddedIDs > 0 then
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] Voice ViewportCollect Reason=%s CharUID=%s ItemCount=%s VisibleIndexes=%s AddedIDs=%s ViewedCount=%s ViewedIDs=%s", tostring(Reason), tostring(CharUID), tostring(ItemCount), FormatAffinityReadDebugIDList(VisibleIndexes), FormatAffinityReadDebugIDList(AddedIDs), tostring(CountAffinityReadDebugIDs(self._ViewedVoiceIDs)), FormatAffinityReadDebugIDSet(self._ViewedVoiceIDs))
  end
end

function c_UMG_AffinityUI_Play_List_V2:OnPlayListViewScrolled(DelegateID, ItemOffset, DistanceRemaining)
  self:_CollectVisibleVoiceIDs("ListViewScrolled")
end

function c_UMG_AffinityUI_Play_List_V2:_RequestVoiceReadOnClick(VoiceID)
  self:_EnsureVoiceReadCtxUID()
  local CharUID = self._ReadCtxCharUID
  if type(CharUID) ~= "number" or CharUID <= 0 or type(VoiceID) ~= "number" or VoiceID <= 0 then
    return
  end
  local CurrentCharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if type(CurrentCharUID) == "number" and CurrentCharUID > 0 and CurrentCharUID ~= CharUID then
    return
  end
  if not self.AffinityModule or self._ReadRequestedVoiceIDs[VoiceID] then
    return
  end
  local AffinityData = self.AffinityModule:GetAffinityData(CharUID)
  local RedPointInfo = AffinityData and AffinityData.RedPointInfo
  if not RedPointInfo then
    return
  end
  for _, ReadID in pairs(RedPointInfo.ReadVoiceIDs or {}) do
    if ReadID == VoiceID then
      self._ReadRequestedVoiceIDs[VoiceID] = true
      _SP.Logger.LogFormat("[AffinityRead-DEBUG] Voice SingleRead SkipAuthoritativeRead CharUID=%s VoiceID=%s AuthoritativeReadIDs=%s", tostring(CharUID), tostring(VoiceID), FormatAffinityReadDebugIDList(RedPointInfo.ReadVoiceIDs))
      return
    end
  end
  self._ReadRequestedVoiceIDs[VoiceID] = true
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Voice SingleRead Request CharUID=%s VoiceID=%s AuthoritativeReadIDs=%s", tostring(CharUID), tostring(VoiceID), FormatAffinityReadDebugIDList(RedPointInfo.ReadVoiceIDs))
  self.AffinityModule:ReqReadVoice(CharUID, {VoiceID})
end

function c_UMG_AffinityUI_Play_List_V2:_FlushVoiceRead(Reason)
  local CharUID = self._ReadCtxCharUID
  local ReadVoiceSet = {}
  if self.AffinityModule and type(CharUID) == "number" and CharUID > 0 then
    local AffinityData = self.AffinityModule:GetAffinityData(CharUID)
    local ReadVoiceIDs = AffinityData and AffinityData.RedPointInfo and AffinityData.RedPointInfo.ReadVoiceIDs or {}
    for _, ReadID in pairs(ReadVoiceIDs) do
      ReadVoiceSet[ReadID] = true
    end
  end
  local VoiceIDs = {}
  for VoiceID in pairs(self._ViewedVoiceIDs) do
    if not self._ReadRequestedVoiceIDs[VoiceID] and not ReadVoiceSet[VoiceID] then
      VoiceIDs[#VoiceIDs + 1] = VoiceID
    end
  end
  local DisplayedEntryWidgets = self.PlayItemList and self.PlayItemList:GetDisplayedEntryWidgets() or {}
  local DisplayedEntryCount = 0
  for _ in pairs(DisplayedEntryWidgets) do
    DisplayedEntryCount = DisplayedEntryCount + 1
  end
  local TotalItemCount = self.PlayItemList and self.PlayItemList:GetListItems() or -1
  local bWillRequest = self.AffinityModule and type(CharUID) == "number" and CharUID > 0 and #VoiceIDs > 0
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Voice Flush Reason=%s CharUID=%s DisplayedEntryCount=%s TotalItemCount=%s ViewedCount=%s ViewedIDs=%s HandledIDs=%s AuthoritativeReadCount=%s AuthoritativeReadIDs=%s RequestCount=%s RequestIDs=%s WillRequest=%s", tostring(Reason), tostring(CharUID), tostring(DisplayedEntryCount), tostring(TotalItemCount), tostring(CountAffinityReadDebugIDs(self._ViewedVoiceIDs)), FormatAffinityReadDebugIDSet(self._ViewedVoiceIDs), FormatAffinityReadDebugIDSet(self._ReadRequestedVoiceIDs), tostring(CountAffinityReadDebugIDs(ReadVoiceSet)), FormatAffinityReadDebugIDSet(ReadVoiceSet), tostring(#VoiceIDs), FormatAffinityReadDebugIDList(VoiceIDs), tostring(bWillRequest))
  self:_ResetVoiceReadCtx()
  if bWillRequest then
    self.AffinityModule:ReqReadVoice(CharUID, VoiceIDs)
  end
end

function c_UMG_AffinityUI_Play_List_V2:_ResetVoiceReadCtx()
  self._ReadCtxCharUID = 0
  self._ViewedVoiceIDs = {}
  self._ReadRequestedVoiceIDs = {}
end

function c_UMG_AffinityUI_Play_List_V2:BindEvent_UniFallView_Play_BP_OnEntryInitialized(Index, Widget)
  local ItemIndex = Index + 1
  local bItemVisible = self.PlayItemList:BP_IsItemVisible(Index)
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local VoiceData = CurrentAffinityCharacterDetailData.Voices[ItemIndex] or {}
  local CharUID = self:_EnsureVoiceReadCtxUID(CurrentAffinityCharacterDetailData)
  if _SP.SPUtil.CountTableNum(VoiceData) <= 0 then
    _SP.Logger.LogFormat("c_UMG_AffinityUI_Play_List_V2 BindEvent_UniFallView_Play_BP_OnEntryInitialized \229\165\189\230\132\159\229\186\166\232\175\173\233\159\179\229\136\151\232\161\168\233\161\185\230\149\176\230\141\174\228\184\186\231\169\186, \229\136\151\232\161\168\233\161\185\231\180\162\229\188\149\228\184\186:%s", ItemIndex)
  end
  self:BindPlayItemEvent(ItemIndex, Widget)
  Widget.Img_PlayIng_Group:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_PlayNormal:SetVisibility(VoiceData.IsUnlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Img_PlayLock:SetVisibility(VoiceData.IsUnlocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(VoiceData.Title))
  self:RegisterVoiceRedDot(ItemIndex, Widget, VoiceData)
  local bQueueAdded = self.bVoiceListShown and CharUID > 0 and bItemVisible and VoiceData.IsUnlocked and type(VoiceData.ID) == "number" and VoiceData.ID > 0
  if bQueueAdded then
    self._ViewedVoiceIDs[VoiceData.ID] = true
  end
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Voice EntryInit Index=%s ItemIndex=%s CharUID=%s VoiceID=%s IsUnlocked=%s IsVisible=%s PageShown=%s QueueAdded=%s ViewedUniqueCount=%s", tostring(Index), tostring(ItemIndex), tostring(CharUID), tostring(VoiceData.ID), tostring(VoiceData.IsUnlocked or false), tostring(bItemVisible), tostring(self.bVoiceListShown), tostring(bQueueAdded), tostring(CountAffinityReadDebugIDs(self._ViewedVoiceIDs)))
  if self.bVoiceListShown and bItemVisible then
    self:_CollectVisibleVoiceIDs("EntryInitialized")
  end
end

function c_UMG_AffinityUI_Play_List_V2:BindEvent_UniFallView_Play_BP_OnEntryReleased(Index)
  self:UnBindPlayItemEvent(Index + 1)
  self:UnRegisterVoiceRedDot(Index + 1)
end

function c_UMG_AffinityUI_Play_List_V2:RegisterVoiceRedDot(ItemIndex, Widget, VoiceData)
  self:UnRegisterVoiceRedDot(ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidget = Widget and Widget.UMG_Common_RedDot
  local VoiceID = VoiceData and VoiceData.ID
  if RedDotWidget and VoiceID then
    self.VoiceRedDotRegIDs[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_VoiceItem, RedDotWidget, VoiceID)
  end
end

function c_UMG_AffinityUI_Play_List_V2:UnRegisterVoiceRedDot(ItemIndex)
  if self.RedDotUIModule and self.VoiceRedDotRegIDs[ItemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.VoiceRedDotRegIDs[ItemIndex])
    self.VoiceRedDotRegIDs[ItemIndex] = nil
  end
end

function c_UMG_AffinityUI_Play_List_V2:UnRegisterAllVoiceRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.VoiceRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.VoiceRedDotRegIDs = {}
end

function c_UMG_AffinityUI_Play_List_V2:_GetVoiceRedDotIndicatorController()
  if not self.ViewModel or not self.ViewModel.GetWidgetLuaObjectByUserWidget then
    return nil
  end
  local IndicatorWidget = self.WidgetBP and self.WidgetBP.UMG_RedDotIndicator_Vertical
  if not IndicatorWidget then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByUserWidget(IndicatorWidget)
end

function c_UMG_AffinityUI_Play_List_V2:_CleanVoiceRedDotIndicator()
  local Controller = self:_GetVoiceRedDotIndicatorController()
  if Controller and Controller.CleanRedDot then
    Controller:CleanRedDot()
  end
end

function c_UMG_AffinityUI_Play_List_V2:_UpdateVoiceRedDotIndicator()
  local Controller = self:_GetVoiceRedDotIndicatorController()
  if not (Controller and Controller.AddEntryRedDotInfo) or not Controller.UpdateRedDot then
    return
  end
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_VoiceItem
  if not RedDotType then
    return
  end
  local DetailData = self.AffinityMainUI and self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  for Index, VoiceData in ipairs(DetailData and DetailData.Voices or {}) do
    local VoiceID = VoiceData and VoiceData.ID
    if type(VoiceID) == "number" and VoiceID > 0 then
      Controller:AddEntryRedDotInfo(RedDotType, Index - 1, VoiceID)
    end
  end
  Controller:UpdateRedDot()
end

function c_UMG_AffinityUI_Play_List_V2:BindPlayItemEvent(ItemIndex, Widget)
  self:UnBindPlayItemEvent(ItemIndex)
  self.PlayItemListBindEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnPlayItemClicked, ItemIndex)
  }
end

function c_UMG_AffinityUI_Play_List_V2:UnBindPlayItemEvent(ItemIndex)
  local PlayItemEvent = self.PlayItemListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(PlayItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(PlayItemEvent.OnClicked)
  end
  self.PlayItemListBindEvents[ItemIndex] = nil
end

function c_UMG_AffinityUI_Play_List_V2:UnBindPlayItemEvents()
  for index, bindEvents in pairs(self.PlayItemListBindEvents) do
    if _SP.SPUtil.CountTableNum(bindEvents) > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bindEvents.OnClicked)
    end
  end
  self.PlayItemListBindEvents = {}
end

function c_UMG_AffinityUI_Play_List_V2:OnPlayItemClicked(DelegateID, ItemIndex)
  local _, CurrItemIndex = self.AffinityMainUI:GetSelectedPlayItemIndex()
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local VoiceData = CurrentAffinityCharacterDetailData.Voices[ItemIndex] or {}
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Voice OnPlayItemClicked ItemIndex=%s CharUID=%s VoiceID=%s IsUnlocked=%s", tostring(ItemIndex), tostring(self._ReadCtxCharUID), tostring(VoiceData.ID), tostring(VoiceData.IsUnlocked or false))
  if VoiceData.IsUnlocked and VoiceData.ID then
    self:_RequestVoiceReadOnClick(VoiceData.ID)
  end
  local VoiceRedDot = "0"
  if self.RedDotUIModule and VoiceData.ID and self.RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_VoiceItem, VoiceData.ID) then
    VoiceRedDot = "1"
  end
  local VoiceStatus = ""
  if VoiceData.IsUnlocked then
    if CurrItemIndex == ItemIndex then
      VoiceStatus = "2"
    else
      VoiceStatus = "1"
    end
  end
  self.AffinityMainUI:ReportMainClick("13", {
    is_unlock = VoiceData.IsUnlocked and "1" or "0",
    voice_id = tostring(VoiceData.ID or ""),
    status = VoiceStatus,
    red_dot = VoiceRedDot
  })
  local CurrItem = self.PlayItemList:GetEntryWidgetFromItem(ItemIndex - 1)
  if CurrItemIndex ~= ItemIndex then
    local PrevItem = self.PlayItemList:GetEntryWidgetFromItem(CurrItemIndex - 1)
    if PrevItem then
      PrevItem.Img_PlayIng_Group:SetVisibility(UE.ESlateVisibility.Collapsed)
      PrevItem.Img_PlayNormal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  if CurrItem then
    if VoiceData.IsUnlocked then
      CurrItem.Img_PlayIng_Group:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      CurrItem.Img_PlayNormal:SetVisibility(UE.ESlateVisibility.Collapsed)
      local AffinityUIMainUI = self.ViewModel:GetWidgetLuaObject("UMG_AffinityUI_MainUI")
      if not AffinityUIMainUI then
        _SP.Logger.LogWarn("c_UMG_AffinityUI_Play_List_V2 OnPlayItemClicked AffinityUIMainUI is nil!")
      end
      if VoiceData.VoiceID then
        local CurrPlayingID = self.AffinityMainUI:GetCurrPlayingID()
        if self.AudioSystem then
          local bIsPlayingVoice = self.AudioSystem:IsPlayingIDActive(CurrPlayingID)
          _SP.Logger.LogFormat("c_UMG_AffinityUI_Play_List_V2 OnPlayItemClicked CurrPlayingID:%s bIsPlayingVoice:%s", CurrPlayingID, bIsPlayingVoice)
          if CurrPlayingID >= -1 and bIsPlayingVoice then
            _SP.AudioUtil.StopPlayAudio(CurrPlayingID)
            self:OnSelectedPlayItemEnd(ItemIndex)
            return
          end
        end
        self.AffinityMainUI:SetSelectedPlayItemIndex(ItemIndex)
        if CurrPlayingID > -1 then
          _SP.AudioUtil.StopPlayAudio(CurrPlayingID)
        end
        local LanguagePrompts
        if AffinityUIMainUI and AffinityUIMainUI.GetLanguagePrompts then
          LanguagePrompts = AffinityUIMainUI:GetLanguagePrompts()
        end
        local PlayingID = _SP.AudioUtil.PlayConversionAudioAt2DSync(CurrentAffinityCharacterDetailData.CharacterID, VoiceData.VoiceID, nil, nil, LanguagePrompts, LanguagePrompts and LanguagePrompts.OnAudioEnd, VoiceData.PlayAudioID)
        _SP.Logger.LogFormat("c_UMG_AffinityUI_Play_List_V2 OnPlayItemClicked PlayingID:%s", PlayingID)
        self.AffinityMainUI:SetCurrPlayingID(PlayingID)
      end
    elseif not self.PopupModule then
      _SP.Logger.LogWarn("c_UMG_AffinityUI_Play_List_V2 PopupModule is nil!")
    else
      self.PopupModule:ShowToastWidgetByID(1951000105, nil, VoiceData.Level)
    end
  end
end

function c_UMG_AffinityUI_Play_List_V2:RefreshPlayList()
  self:_CleanVoiceRedDotIndicator()
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  self.PlayItemList:BP_ResetItems(_SP.SPUtil.CountTableNum(CurrentAffinityCharacterDetailData.Voices))
  self:_UpdateVoiceRedDotIndicator()
end

function c_UMG_AffinityUI_Play_List_V2:OnSwitchCharacterShow()
  self:_FlushVoiceRead("CharacterSwitch")
  self:_CaptureVoiceReadCtx()
  self:_StopVoiceForSwitchCharacterShow()
  self:RefreshPlayList()
  self.PlayItemList:SetScrollOffset(0)
  self.AffinityMainUI:SetSelectedPlayItemIndex(-1)
end

function c_UMG_AffinityUI_Play_List_V2:OnSelectedPlayItemEnd(PlayItemIndex)
  local CurrPlayItem = self.PlayItemList:GetEntryWidgetFromItem(PlayItemIndex - 1)
  if CurrPlayItem then
    CurrPlayItem.Img_PlayIng_Group:SetVisibility(UE.ESlateVisibility.Collapsed)
    CurrPlayItem.Img_PlayNormal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.AffinityMainUI:SetCurrPlayingID(-1)
  end
end

function c_UMG_AffinityUI_Play_List_V2:_StopVoiceForSwitchCharacterShow()
  local CurrPlayingID = self.AffinityMainUI:GetCurrPlayingID()
  if CurrPlayingID > -1 then
    _SP.AudioUtil.StopPlayAudio(CurrPlayingID)
  end
end

return c_UMG_AffinityUI_Play_List_V2
