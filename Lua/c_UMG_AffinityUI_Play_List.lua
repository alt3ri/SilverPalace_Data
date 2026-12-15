local c_UMG_AffinityUI_Play_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Play_List:OnInitialize()
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.VoiceRedDotRegIDs = {}
  self.PlayItemListBindEvents = {}
  self._ViewedVoiceIDs = {}
  self._ReadCtxCharUID = 0
  self.PlayItemList = self.WidgetBP.UniFallView_Intelligence_Item
  self.PlayItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.PlayItemList.BP_OnEntryInitialized, self, self.OnPlayItemListInitialized)
  self.PlayItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.PlayItemList.BP_OnEntryReleased, self, self.OnPlayItemListReleased)
  self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.OnSwitchCharacterShow)
  self.OnSelectedPlayItemEndDelID = self.AffinityMainUI:RegisterOnSelectedPlayItemEnd(self, self.OnSelectedPlayItemEnd)
  self.EPlayState = {NotPlayed = 0, IsPlaying = 1}
  self.AudioSystem = _SP.GetSPGameSystem(UE.USPAudioSystem.StaticClass())
end

function c_UMG_AffinityUI_Play_List:OnUnInitialize()
  self:_FlushVoiceRead()
  if self.PlayItemListInitHandle ~= nil then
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
end

function c_UMG_AffinityUI_Play_List:OnShow()
  self:_CaptureVoiceReadCtx()
  self.AffinityMainUI:SetCurrPlayingID(-1)
  self:RefreshPlayList()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_AffinityUI_Play_List:OnHidden()
  self:_FlushVoiceRead()
end

function c_UMG_AffinityUI_Play_List:_CaptureVoiceReadCtx()
  self._ReadCtxCharUID = self.AffinityMainUI:GetCurrentCharacterUID() or 0
  self._ViewedVoiceIDs = {}
end

function c_UMG_AffinityUI_Play_List:_FlushVoiceRead()
  local CharUID = self._ReadCtxCharUID
  local Ids = {}
  for VoiceID, _ in pairs(self._ViewedVoiceIDs) do
    Ids[#Ids + 1] = VoiceID
  end
  self._ViewedVoiceIDs = {}
  if self.AffinityModule and CharUID and CharUID > 0 and #Ids > 0 then
    self.AffinityModule:ReqReadVoice(CharUID, Ids)
  end
end

function c_UMG_AffinityUI_Play_List:OnPlayItemListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local VoiceData = CurrentAffinityCharacterDetailData.Voices[ItemIndex] or {}
  if _SP.SPUtil.CountTableNum(VoiceData) <= 0 then
    _SP.Logger.LogFormat("c_UMG_AffinityUI_Play_List OnPlayItemListInitialized \229\165\189\230\132\159\229\186\166\232\175\173\233\159\179\229\136\151\232\161\168\233\161\185\230\149\176\230\141\174\228\184\186\231\169\186, \229\136\151\232\161\168\233\161\185\231\180\162\229\188\149\228\184\186:%s", ItemIndex)
  end
  if VoiceData.IsUnlocked and VoiceData.ID then
    self._ViewedVoiceIDs[VoiceData.ID] = true
  end
  self:BindPlayItemEvent(ItemIndex, Widget)
  Widget.WidgetSwitcher_Play:SetActiveWidgetIndex(self.EPlayState.NotPlayed)
  Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(VoiceData.IsUnlocked and 1 or 0)
  Widget.Image_Viewing:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.CanvasPanel_Play:SetVisibility(VoiceData.IsUnlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Image_Lock:SetVisibility(VoiceData.IsUnlocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(VoiceData.Title))
  self:RegisterVoiceRedDot(ItemIndex, Widget, VoiceData)
end

function c_UMG_AffinityUI_Play_List:OnPlayItemListReleased(DelegateID, Index, Widget)
  self:UnBindPlayItemEvent(Index + 1)
  self:UnRegisterVoiceRedDot(Index + 1)
end

function c_UMG_AffinityUI_Play_List:RegisterVoiceRedDot(ItemIndex, Widget, VoiceData)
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

function c_UMG_AffinityUI_Play_List:UnRegisterVoiceRedDot(ItemIndex)
  if self.RedDotUIModule and self.VoiceRedDotRegIDs[ItemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.VoiceRedDotRegIDs[ItemIndex])
    self.VoiceRedDotRegIDs[ItemIndex] = nil
  end
end

function c_UMG_AffinityUI_Play_List:UnRegisterAllVoiceRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.VoiceRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.VoiceRedDotRegIDs = {}
end

function c_UMG_AffinityUI_Play_List:BindPlayItemEvent(ItemIndex, Widget)
  self:UnBindPlayItemEvent(ItemIndex)
  self.PlayItemListBindEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnPlayItemClicked, ItemIndex)
  }
end

function c_UMG_AffinityUI_Play_List:UnBindPlayItemEvent(ItemIndex)
  local PlayItemEvent = self.PlayItemListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(PlayItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(PlayItemEvent.OnClicked)
  end
  self.PlayItemListBindEvents[ItemIndex] = nil
end

function c_UMG_AffinityUI_Play_List:UnBindPlayItemEvents()
  for index, bindEvents in pairs(self.PlayItemListBindEvents) do
    if _SP.SPUtil.CountTableNum(bindEvents) > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bindEvents.OnClicked)
    end
  end
  self.PlayItemListBindEvents = {}
end

function c_UMG_AffinityUI_Play_List:OnPlayItemClicked(DelegateID, ItemIndex)
  local _, CurrItemIndex = self.AffinityMainUI:GetSelectedPlayItemIndex()
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local VoiceData = CurrentAffinityCharacterDetailData.Voices[ItemIndex] or {}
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
      PrevItem.WidgetSwitcher_Play:SetActiveWidgetIndex(self.EPlayState.NotPlayed)
      PrevItem:StopAnimation(PrevItem.Play_Loop)
      PrevItem:PlayAnimation(PrevItem.Play_Reset)
      PrevItem.Image_Viewing:SetVisibility(UE.ESlateVisibility.Collapsed)
      _SP.UIManager:SetNavigationContextId(PrevItem, self.EPlayState.NotPlayed, false)
    end
  end
  if CurrItem then
    if VoiceData.IsUnlocked then
      CurrItem.WidgetSwitcher_Play:SetActiveWidgetIndex(self.EPlayState.IsPlaying)
      CurrItem:PlayAnimation(CurrItem.Play_Loop, 0, 0)
      CurrItem.Image_Viewing:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      _SP.UIManager:SetNavigationContextId(CurrItem, self.EPlayState.IsPlaying, false)
      self.AffinityMainUI:SetSelectedPlayItemIndex(ItemIndex)
      if VoiceData.VoiceID then
        local CurrPlayingID = self.AffinityMainUI:GetCurrPlayingID()
        if self.AudioSystem then
          local bIsPlayingVoice = self.AudioSystem:IsPlayingIDActive(CurrPlayingID)
          _SP.Logger.LogFormat("c_UMG_AffinityUI_Play_List OnPlayItemClicked CurrPlayingID:%s bIsPlayingVoice:%s", CurrPlayingID, bIsPlayingVoice)
          if CurrPlayingID >= -1 and bIsPlayingVoice then
            _SP.AudioUtil.StopPlayAudio(CurrPlayingID)
            self:OnSelectedPlayItemEnd(ItemIndex)
            return
          end
        end
        if CurrPlayingID > -1 then
          _SP.AudioUtil.StopPlayAudio(CurrPlayingID)
        end
        local PlayingID = _SP.AudioUtil.PlayConversionAudioAt2DSync(CurrentAffinityCharacterDetailData.CharacterID, VoiceData.VoiceID)
        _SP.Logger.LogFormat("c_UMG_AffinityUI_Play_List OnPlayItemClicked PlayingID:%s", PlayingID)
        self.AffinityMainUI:SetCurrPlayingID(PlayingID)
      end
      if VoiceData.ID and self.AffinityModule and CurrentAffinityCharacterDetailData.UniqueID then
        self.AffinityModule:ReqReadVoice(CurrentAffinityCharacterDetailData.UniqueID, {
          VoiceData.ID
        })
      end
    elseif not self.PopupModule then
      _SP.Logger.LogWarn("c_UMG_AffinityUI_Play_List PopupModule is nil!")
    else
      self.PopupModule:ShowToastWidgetByID(1951000105, nil, VoiceData.Level)
    end
  end
end

function c_UMG_AffinityUI_Play_List:RefreshPlayList()
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  self.PlayItemList:BP_ResetItems(_SP.SPUtil.CountTableNum(CurrentAffinityCharacterDetailData.Voices))
end

function c_UMG_AffinityUI_Play_List:OnSwitchCharacterShow()
  self:_FlushVoiceRead()
  self:_CaptureVoiceReadCtx()
  self:_StopVoiceForSwitchCharacterShow()
  self:RefreshPlayList()
  self.PlayItemList:SetScrollOffset(0)
  self.AffinityMainUI:SetSelectedPlayItemIndex(-1)
  _SP.UIManager:SwitchFocus(self.WidgetBP, false)
end

function c_UMG_AffinityUI_Play_List:OnSelectedPlayItemEnd(PlayItemIndex)
  local CurrPlayItem = self.PlayItemList:GetEntryWidgetFromItem(PlayItemIndex - 1)
  if CurrPlayItem then
    CurrPlayItem.WidgetSwitcher_Play:SetActiveWidgetIndex(self.EPlayState.NotPlayed)
    CurrPlayItem:StopAnimation(CurrPlayItem.Play_Loop)
    CurrPlayItem:PlayAnimation(CurrPlayItem.Play_Reset)
    CurrPlayItem.Image_Viewing:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:SetNavigationContextId(CurrPlayItem, self.EPlayState.NotPlayed, false)
    self.AffinityMainUI:SetCurrPlayingID(-1)
  end
end

function c_UMG_AffinityUI_Play_List:_StopVoiceForSwitchCharacterShow()
  local CurrPlayingID = self.AffinityMainUI:GetCurrPlayingID()
  if CurrPlayingID > -1 then
    _SP.AudioUtil.StopPlayAudio(CurrPlayingID)
  end
end

return c_UMG_AffinityUI_Play_List
