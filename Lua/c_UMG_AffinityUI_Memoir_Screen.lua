local c_UMG_AffinityUI_Memoir_Screen = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Memoir_Screen:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PhotoAlbum_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Cp_Photo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Cp_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Invite_Again_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Invite_Again_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Invite_Again_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Invite_Again_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyPlaceHolder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Event_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_AffinityUI_Memoir_Event_EmptyPlaceHolder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_AffinityUI_Memoir_Event_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Corridor_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_AffinityUI_Memoir_Event_Text_Favorite_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_AffinityUI_Memoir_Event_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Event_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.AffinityModule = self.ParentSubModule:GetOtherSubModule("Affinity")
  self.RedDotUIModule = self.ParentSubModule:GetOtherSubModule("RedDotUI")
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Rule_Cell_Text_Info_Text", 1951000002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("Btn_Left_Key_Console_WBPText", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("Btn_Right_Key_Console_WBPText", 1000001006)
  self:SetWidgetLuaBindingLocalizedText("Btn_Invite_Again_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Invite_Again_Text_Info_Text", 1951000153)
  self:SetWidgetLuaBindingLocalizedText("UMG_AffinityUI_Memoir_Event_Text_Favorite_Text", 1951000200)
  self:SetWidgetLuaBindingLocalizedText("UMG_AffinityUI_Memoir_Event_UMG_InputPrompt_WBPText", 1000001009)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
  self.TabReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event.BP_OnEntryReleased, self, self.OnTabEntryReleased)
  self.TabFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event.BP_OnListInitFinished, self, self.OnTabEntryFinished)
  self.YearItemClickBind = {}
  self.MemoirEventRedDotRegIDs = {}
  self.MemoirAlbumButtonRedDotRegID = nil
  self.YearTabInitHandles = {}
  self.YearTabReleasedHandles = {}
  self._MemoirPhotoReadCharUID = 0
  self._MemoirDisplayedPhotoIDs = {}
  self._MemoirRequestedPhotoIDs = {}
  self._MemoirDeferredFirstPhotoID = nil
  self._MemoirPhotoFirstDisplayHandled = false
  self.CommonTop = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if not self.CommonTop then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:OnInitialize CommonTop is nil")
  end
end

function c_UMG_AffinityUI_Memoir_Screen:OnUnInitialize()
  self.bMemoirScreenShowing = false
  self:_FlushMemoirPhotosRead("OnUnInitialize")
  self:_ResetMemoirPhotoReadContext(0)
  self:_UnRegisterMemoirEventsRedDots()
  self:_UnRegisterMemoirAlbumButtonRedDot()
  self:_CleanMemoirEventsRedDotIndicator()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.PhotoAlbumClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PhotoAlbumClickBind)
    self.PhotoAlbumClickBind = nil
  end
  if self.CorridorClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CorridorClickBind)
    self.CorridorClickBind = nil
  end
  if self.BackButtonClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BackButtonClickBind)
    self.BackButtonClickBind = nil
  end
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
  if self.TabReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle)
    self.TabReleasedHandle = nil
  end
  if self.TabFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabFinishedHandle)
    self.TabFinishedHandle = nil
  end
  self.YearItemClickBind = nil
  self.YearTabInitHandles = nil
  self.YearTabReleasedHandles = nil
end

function c_UMG_AffinityUI_Memoir_Screen:OnShow()
  self.bMemoirScreenShowing = true
  self.bFavoriteOfView = false
  self.ShowPhotoAlbum_Btn = false
  self.WidgetBP.UMG_AffinityUI_Memoir_Event.Btn_Switch:WBPSetActive(self.bFavoriteOfView)
  self:_ResetMemoirPhotoReadContext(self.AffinityMainUI:GetCurrentCharacterUID() or 0)
  self:RefreshUI()
  self:RefreshCorridorUI()
  self:_RegisterMemoirAlbumButtonRedDot()
  self:_RegisterMemoirEventsButtonRedDot()
  self.bPhotoAlbumEntered = false
  self.bCorridorEntered = false
  self.bExiting = false
  self.WidgetBP.DecorationBtn:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Invite_Again_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Slot_Event_RenderOpacity", 0)
  if self.PhotoAlbumClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PhotoAlbumClickBind)
    self.PhotoAlbumClickBind = nil
  end
  self.PhotoAlbumClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PhotoAlbum_Btn.Btn_ClickArea.OnClicked, self, self.OnPhotoAlbumClicked)
  if self.CorridorClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CorridorClickBind)
    self.CorridorClickBind = nil
  end
  self.CorridorClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Corridor_Btn.Btn_ClickArea.OnClicked, self, self.OnCorridorClicked)
  self.WidgetBP.Btn_Back:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.BackButtonClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BackButtonClickBind)
    self.BackButtonClickBind = nil
  end
  self.BackButtonClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Back.Btn_ClickArea.OnClicked, self, self.OnBackClicked)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 0, false)
  self.BindIDOnAffinityChanged = self.AffinityModule:RegisterOnAffinityChanged(self, self.OnAffinityChanged)
  self.MemoirEventsChangedBindID = self.AffinityModule:RegisterOnMemoirEventsChanged(self, self.OnMemoirEventsChanged)
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if TopInfoController then
    TopInfoController:SetFeatureKey("AffinityMemoir")
  else
    _SP.Logger.LogError("c_UMG_AffinityUI_Memoir_Screen:OnShow TopInfoController is nil")
  end
  if self.CommonTop then
    self.CommonTop:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
end

function c_UMG_AffinityUI_Memoir_Screen:_ResetMemoirPhotoReadContext(CharUID)
  self._MemoirPhotoReadCharUID = CharUID or 0
  self._MemoirDisplayedPhotoIDs = {}
  self._MemoirRequestedPhotoIDs = {}
  self._MemoirDeferredFirstPhotoID = nil
  self._MemoirPhotoFirstDisplayHandled = false
end

function c_UMG_AffinityUI_Memoir_Screen:_RequestMemoirPhotosRead(CharUID, PhotoIDs, Reason)
  if not self.AffinityModule or type(CharUID) ~= "number" or CharUID <= 0 then
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] MemoirPhoto RequestSkipped Reason=%s CharUID=%s DataValid=false", tostring(Reason), tostring(CharUID))
    return false
  end
  local AffinityData = self.AffinityModule:GetAffinityData(CharUID)
  if not AffinityData then
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] MemoirPhoto RequestSkipped Reason=%s CharUID=%s DataValid=false", tostring(Reason), tostring(CharUID))
    return false
  end
  local UnlockedSet = {}
  for _, PhotoID in pairs(AffinityData.UnlockedMemoirPhotos or {}) do
    UnlockedSet[PhotoID] = true
  end
  local ReadSet = {}
  local ReadPhotoIDs = AffinityData.RedPointInfo and AffinityData.RedPointInfo.ReadMemoirPhotos or {}
  for _, PhotoID in pairs(ReadPhotoIDs) do
    ReadSet[PhotoID] = true
  end
  self._MemoirRequestedPhotoIDs = self._MemoirRequestedPhotoIDs or {}
  local RequestedSet = self._MemoirRequestedPhotoIDs[CharUID] or {}
  self._MemoirRequestedPhotoIDs[CharUID] = RequestedSet
  local RequestIDs = {}
  local RequestIDStrings = {}
  local CandidateIDStrings = {}
  local SeenIDs = {}
  for _, PhotoID in ipairs(PhotoIDs or {}) do
    CandidateIDStrings[#CandidateIDStrings + 1] = tostring(PhotoID)
    if type(PhotoID) == "number" and PhotoID > 0 and not SeenIDs[PhotoID] then
      SeenIDs[PhotoID] = true
      if UnlockedSet[PhotoID] and not ReadSet[PhotoID] and not RequestedSet[PhotoID] then
        RequestIDs[#RequestIDs + 1] = PhotoID
        RequestIDStrings[#RequestIDStrings + 1] = tostring(PhotoID)
        RequestedSet[PhotoID] = true
      end
    end
  end
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] MemoirPhoto Request Reason=%s CharUID=%s CandidateIDs=%s RequestIDs=%s RequestCount=%s WillRequest=%s", tostring(Reason), tostring(CharUID), table.concat(CandidateIDStrings, ","), table.concat(RequestIDStrings, ","), tostring(#RequestIDs), tostring(#RequestIDs > 0))
  if #RequestIDs > 0 then
    self.AffinityModule:ReqReadMemoirPhoto(CharUID, RequestIDs)
  end
  return true
end

function c_UMG_AffinityUI_Memoir_Screen:_TrackMemoirPhotoDisplay(PhotoID, CharUID, Reason)
  if not self.bMemoirScreenShowing or type(PhotoID) ~= "number" or PhotoID <= 0 then
    return false
  end
  if type(CharUID) ~= "number" or CharUID <= 0 then
    CharUID = self._MemoirPhotoReadCharUID
  end
  if (type(CharUID) ~= "number" or CharUID <= 0) and self.AffinityMainUI then
    CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
    if type(CharUID) == "number" and CharUID > 0 then
      self._MemoirPhotoReadCharUID = CharUID
    end
  end
  if type(CharUID) ~= "number" or CharUID <= 0 or CharUID ~= self._MemoirPhotoReadCharUID then
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] MemoirPhoto DisplaySkipped Reason=%s CharUID=%s PhotoID=%s", tostring(Reason), tostring(CharUID), tostring(PhotoID))
    return false
  end
  local AffinityData = self.AffinityModule and self.AffinityModule:GetAffinityData(CharUID)
  if not AffinityData then
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] MemoirPhoto DisplaySkipped Reason=%s CharUID=%s PhotoID=%s DataValid=false", tostring(Reason), tostring(CharUID), tostring(PhotoID))
    return false
  end
  local bUnlocked = false
  for _, UnlockedPhotoID in pairs(AffinityData.UnlockedMemoirPhotos or {}) do
    if UnlockedPhotoID == PhotoID then
      bUnlocked = true
      break
    end
  end
  if not bUnlocked then
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] MemoirPhoto DisplaySkipped Reason=%s CharUID=%s PhotoID=%s IsUnlocked=false", tostring(Reason), tostring(CharUID), tostring(PhotoID))
    return false
  end
  self._MemoirDisplayedPhotoIDs = self._MemoirDisplayedPhotoIDs or {}
  local DisplayedSet = self._MemoirDisplayedPhotoIDs[CharUID] or {}
  self._MemoirDisplayedPhotoIDs[CharUID] = DisplayedSet
  if DisplayedSet[PhotoID] then
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] MemoirPhoto DisplayDuplicate Reason=%s CharUID=%s PhotoID=%s DeferredPhotoID=%s", tostring(Reason), tostring(CharUID), tostring(PhotoID), tostring(self._MemoirDeferredFirstPhotoID))
    return true
  end
  DisplayedSet[PhotoID] = true
  local bFirstDisplay = not self._MemoirPhotoFirstDisplayHandled
  self._MemoirPhotoFirstDisplayHandled = true
  if bFirstDisplay then
    local ReadPhotoIDs = AffinityData.RedPointInfo and AffinityData.RedPointInfo.ReadMemoirPhotos or {}
    local bAlreadyRead = false
    for _, ReadPhotoID in pairs(ReadPhotoIDs) do
      if ReadPhotoID == PhotoID then
        bAlreadyRead = true
        break
      end
    end
    if not bAlreadyRead then
      self._MemoirDeferredFirstPhotoID = PhotoID
    end
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] MemoirPhoto Display Reason=%s CharUID=%s PhotoID=%s IsUnlocked=true IsRead=%s DeferredFirst=%s", tostring(Reason), tostring(CharUID), tostring(PhotoID), tostring(bAlreadyRead), tostring(self._MemoirDeferredFirstPhotoID))
    return true
  end
  local CandidateIDs = {}
  if self._MemoirDeferredFirstPhotoID then
    CandidateIDs[#CandidateIDs + 1] = self._MemoirDeferredFirstPhotoID
  end
  CandidateIDs[#CandidateIDs + 1] = PhotoID
  local bResolved = self:_RequestMemoirPhotosRead(CharUID, CandidateIDs, Reason)
  if bResolved then
    self._MemoirDeferredFirstPhotoID = nil
  end
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] MemoirPhoto Display Reason=%s CharUID=%s PhotoID=%s IsUnlocked=true DeferredFirst=%s Resolved=%s", tostring(Reason), tostring(CharUID), tostring(PhotoID), tostring(self._MemoirDeferredFirstPhotoID), tostring(bResolved))
  return bResolved
end

function c_UMG_AffinityUI_Memoir_Screen:_FlushMemoirPhotosRead(Reason)
  local PhotoID = self._MemoirDeferredFirstPhotoID
  if not PhotoID then
    return true
  end
  local CharUID = self._MemoirPhotoReadCharUID
  local bResolved = self:_RequestMemoirPhotosRead(CharUID, {PhotoID}, Reason)
  if bResolved then
    self._MemoirDeferredFirstPhotoID = nil
  end
  return bResolved
end

function c_UMG_AffinityUI_Memoir_Screen:_UnRegisterMemoirEventItemRedDot(WidgetIndex)
  local RegIDs = self.MemoirEventRedDotRegIDs
  local RegID = RegIDs and RegIDs[WidgetIndex]
  if RegID and self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
  end
  if RegIDs then
    RegIDs[WidgetIndex] = nil
  end
end

function c_UMG_AffinityUI_Memoir_Screen:_UnRegisterMemoirEventsButtonRedDot()
  if self.MemoirEventsButtonRedDotRegID and self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.MemoirEventsButtonRedDotRegID)
  end
  self.MemoirEventsButtonRedDotRegID = nil
end

function c_UMG_AffinityUI_Memoir_Screen:_UnRegisterMemoirAlbumButtonRedDot()
  if self.MemoirAlbumButtonRedDotRegID and self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.MemoirAlbumButtonRedDotRegID)
  end
  self.MemoirAlbumButtonRedDotRegID = nil
end

function c_UMG_AffinityUI_Memoir_Screen:_UnRegisterMemoirEventsRedDots()
  self:_UnRegisterMemoirEventsButtonRedDot()
  if self.MemoirEventRedDotRegIDs then
    for WidgetIndex in pairs(self.MemoirEventRedDotRegIDs) do
      self:_UnRegisterMemoirEventItemRedDot(WidgetIndex)
    end
  end
end

function c_UMG_AffinityUI_Memoir_Screen:_RegisterMemoirEventsButtonRedDot()
  self:_UnRegisterMemoirEventsButtonRedDot()
  if not self.RedDotUIModule or not self.AffinityMainUI then
    _SP.Logger.LogWarn("[AffinityRedDot] MemoirEventsButton registration skipped: RedDotUIModule=%s AffinityMainUI=%s", tostring(self.RedDotUIModule ~= nil), tostring(self.AffinityMainUI ~= nil))
    return
  end
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not CharUID or CharUID <= 0 then
    _SP.Logger.LogWarn("[AffinityRedDot] MemoirEventsButton registration skipped: invalid CharUID=%s", tostring(CharUID))
    return
  end
  local CorridorBtn = self.WidgetBP and self.WidgetBP.Corridor_Btn
  local RedDotWidget = CorridorBtn and CorridorBtn.UMG_Common_RedDot
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_MemoirEvents
  if RedDotWidget and RedDotType then
    self.MemoirEventsButtonRedDotRegID = self.RedDotUIModule:RegisterRedDotWidget(RedDotType, RedDotWidget, CharUID)
    _SP.Logger.LogFormat("[AffinityRedDot] MemoirEventsButton registered CharUID:%d RedDotType:%s Widget:%s RegisterID:%s IsActive:%s", CharUID, tostring(RedDotType), tostring(RedDotWidget), tostring(self.MemoirEventsButtonRedDotRegID), tostring(self.RedDotUIModule:IsRedDotActive(RedDotType, CharUID)))
  else
    _SP.Logger.LogWarn("[AffinityRedDot] MemoirEventsButton registration skipped: RedDotWidget=%s RedDotType=%s", tostring(nil ~= RedDotWidget), tostring(RedDotType))
  end
end

function c_UMG_AffinityUI_Memoir_Screen:_RegisterMemoirAlbumButtonRedDot()
  self:_UnRegisterMemoirAlbumButtonRedDot()
  if not self.RedDotUIModule or not self.AffinityMainUI then
    _SP.Logger.LogWarn("[AffinityRedDot] MemoirAlbumButton registration skipped: RedDotUIModule=%s AffinityMainUI=%s", tostring(self.RedDotUIModule ~= nil), tostring(self.AffinityMainUI ~= nil))
    return
  end
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not CharUID or CharUID <= 0 then
    _SP.Logger.LogWarn("[AffinityRedDot] MemoirAlbumButton registration skipped: invalid CharUID=%s", tostring(CharUID))
    return
  end
  local PhotoAlbumBtn = self.WidgetBP and self.WidgetBP.PhotoAlbum_Btn
  local RedDotWidget = PhotoAlbumBtn and PhotoAlbumBtn.UMG_Common_RedDot
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_MemoirAlbum
  if RedDotWidget and RedDotType then
    self.MemoirAlbumButtonRedDotRegID = self.RedDotUIModule:RegisterRedDotWidget(RedDotType, RedDotWidget, CharUID)
    _SP.Logger.LogFormat("[AffinityRedDot] MemoirAlbumButton registered CharUID:%s RedDotType:%s Widget:%s RegisterID:%s IsActive:%s", tostring(CharUID), tostring(RedDotType), tostring(RedDotWidget), tostring(self.MemoirAlbumButtonRedDotRegID), tostring(self.RedDotUIModule:IsRedDotActive(RedDotType, CharUID)))
  else
    _SP.Logger.LogWarn("[AffinityRedDot] MemoirAlbumButton registration skipped: RedDotWidget=%s RedDotType=%s", tostring(nil ~= RedDotWidget), tostring(RedDotType))
  end
end

function c_UMG_AffinityUI_Memoir_Screen:_GetMemoirEventsRedDotIndicatorController()
  if not self.ViewModel or not self.ViewModel.GetWidgetLuaObjectByUserWidget then
    return nil
  end
  local EventWidget = self.WidgetBP and self.WidgetBP.UMG_AffinityUI_Memoir_Event
  local IndicatorWidget = EventWidget and EventWidget.RedDot
  if not IndicatorWidget then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByUserWidget(IndicatorWidget)
end

function c_UMG_AffinityUI_Memoir_Screen:_CleanMemoirEventsRedDotIndicator()
  local Controller = self:_GetMemoirEventsRedDotIndicatorController()
  if Controller and Controller.CleanRedDot then
    Controller:CleanRedDot()
  end
end

function c_UMG_AffinityUI_Memoir_Screen:_UpdateMemoirEventsRedDotIndicator()
  local Controller = self:_GetMemoirEventsRedDotIndicatorController()
  if not Controller then
    return
  end
  Controller:CleanRedDot()
  if not self.AffinityModule or type(self.Index2Year) ~= "table" then
    return
  end
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_MemoirEvent
  if not RedDotType then
    return
  end
  for YearIndex, Year in ipairs(self.Index2Year) do
    for _, MemoirEvent in ipairs(self.MemoirEventsByYear[Year] or {}) do
      local DynamicId = self.AffinityModule:GetMemoirEventRedDotDynamicId(MemoirEvent.CharacterUID, MemoirEvent.RecordID)
      if DynamicId then
        Controller:AddEntryRedDotInfo(RedDotType, YearIndex - 1, DynamicId)
      end
    end
  end
  Controller:UpdateRedDot()
end

function c_UMG_AffinityUI_Memoir_Screen:OnHidden()
  self.bMemoirScreenShowing = false
  self:_FlushMemoirPhotosRead("OnHidden")
  self:_ResetMemoirPhotoReadContext(0)
  self:_UnRegisterMemoirEventsRedDots()
  self:_UnRegisterMemoirAlbumButtonRedDot()
  self:_CleanMemoirEventsRedDotIndicator()
  if self.PhotoAlbumClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PhotoAlbumClickBind)
    self.PhotoAlbumClickBind = nil
  end
  if self.CorridorClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CorridorClickBind)
    self.CorridorClickBind = nil
  end
  if self.BackButtonClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BackButtonClickBind)
    self.BackButtonClickBind = nil
  end
  if self.BindIDOnAffinityChanged then
    self.AffinityModule:UnRegisterOnAffinityChanged(self.BindIDOnAffinityChanged)
    self.BindIDOnAffinityChanged = nil
  end
  if self.MemoirEventsChangedBindID then
    self.AffinityModule:UnRegisterOnMemoirEventsChanged(self.MemoirEventsChangedBindID)
    self.MemoirEventsChangedBindID = nil
  end
  if self.CommonTop then
    self.CommonTop:UnBindCloseBtnClick()
  end
end

function c_UMG_AffinityUI_Memoir_Screen:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_AffinityUI_Memoir_Screen:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:_ReportMemoirTrack("2")
  if self.bExiting then
    return
  end
  if self.bPhotoAlbumEntered or self.bCorridorEntered then
    self:OnBackClicked()
    return
  end
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_AffinityUI_MainUI")
end

function c_UMG_AffinityUI_Memoir_Screen:SwitchOut_End()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_AffinityUI_MainUI")
end

function c_UMG_AffinityUI_Memoir_Screen:RefreshUI()
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Memoir_Screen:RefreshUI CurrDetailData is nil.")
    return
  end
  local curCharacterID = CurrDetailData.CharacterID
  local info = self.AffinityModule:GetMemoirListByCharacterID(curCharacterID)
  if not info then
    _SP.Logger.LogError("c_UMG_AffinityUI_Memoir_Screen:RefreshUI info is nil.")
    return
  end
  local Photos = info.Photos or {}
  self.UnlockPhotos = {}
  local Name = self.AffinityModule:GetAffinityCharacterName(curCharacterID)
  self.CharacterName = Name
  self.UnlockedCount = 0
  self.CoverPhotoID = nil
  self.CurPhotoIndex = 1
  self:SetWidgetLuaBindingValue("Btn_Invite_Again_bDisable", true)
  for Index, Photo in pairs(Photos) do
    if Photo.bUnlock then
      self.UnlockedCount = self.UnlockedCount + 1
      table.insert(self.UnlockPhotos, Photo)
      if Photo.bCoverPhotoID then
        self.IconLoader:LoadIcon(Photo.IconPath, self, self.OnLoadIcon, self.WidgetBP, "Img_Photo", Photo.ID, self._MemoirPhotoReadCharUID, "DefaultCover")
        self.CoverPhotoID = Photo.ID
      end
    end
  end
  if #self.UnlockPhotos > 1 then
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Left_bDisable", false)
    self:SetWidgetLuaBindingValue("Btn_Right_bDisable", false)
  else
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.HitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.HitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Left_bDisable", true)
    self:SetWidgetLuaBindingValue("Btn_Right_bDisable", true)
  end
  if self.CoverPhotoID then
    self:SetWidgetLuaBindingValue("Cp_Photo_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Cp_Empty_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Cp_Photo_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Cp_Empty_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", Name)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1951000124, nil, info.TotalCompanionDays, info.TotalGiftCount)
  local ProgressText = string.format("%s/%s", tostring(self.CurPhotoIndex), tostring(#self.UnlockPhotos))
  self:SetWidgetLuaBindingValue("Text_Progress_Text", ProgressText)
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1951000122)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", Name)
  local textID = 1951000151
  if nil == next(Photos) then
    self.WidgetBP.PhotoAlbum_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
    textID = 1951000152
  else
    self.WidgetBP.PhotoAlbum_Btn:SetVisibility(UE.ESlateVisibility.Visible)
    self.ShowPhotoAlbum_Btn = true
  end
  self:SetWidgetLuaBindingLocalizedText("EmptyPlaceHolder_TextBlock_NoItemTips_Text", textID)
  self:SetWidgetLuaBindingLocalizedText("PhotoAlbum_Btn_Text_Info_Text", 1951000150)
  self:SetWidgetLuaBindingLocalizedText("Corridor_Btn_Text_Info_Text", 1951000197)
  local BtnCorridor = self.WidgetBP.Corridor_Btn
  local MemoirIconPath = "/Game/UI/Common/Atlas/Icon/AffinityUI/Icon/T_AffinityUI_Icon_017.T_AffinityUI_Icon_017"
  self.IconLoader:LoadIcon(MemoirIconPath, self, self.OnLoadIcon, BtnCorridor, "Img_Icon")
end

function c_UMG_AffinityUI_Memoir_Screen:OnPhotoAlbumClicked()
  self:_ReportMemoirTrack("1")
  if not self.UnlockedCount or self.UnlockedCount <= 0 then
    local Popup = self.ParentSubModule:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1951000154)
    end
    return
  end
  self.bPhotoAlbumEntered = true
  self:RefreshPhoto()
  self.WidgetBP.Btn_Back:SetVisibility(UE.ESlateVisibility.Visible)
  self:PlayAnimation("Switch_In", 0, 1, 0, 1, false, "", false)
  self:SetWidgetLuaBindingValue("Btn_Invite_Again_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.PhotoAlbum_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Corridor_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
end

function c_UMG_AffinityUI_Memoir_Screen:OnCorridorClicked()
  self.bCorridorEntered = true
  self.WidgetBP.Btn_Back:SetVisibility(UE.ESlateVisibility.Visible)
  self:PlayAnimation("Switch_Memoirs_In", 0, 1, 0, 1, false, "", false)
  self.WidgetBP.UMG_AffinityUI_Memoir_Event:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.PhotoAlbum_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Corridor_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBinding.Btn_Event_Close_Visibility = UE.ESlateVisibility.Visible
  self.WidgetBP.UMG_AffinityUI_Memoir_Event:PlayAnimation("Common_In", 0, 1, 0, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1951000197)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self.bFavoriteOfView = false
  self:ProcessFavoriteState()
end

function c_UMG_AffinityUI_Memoir_Screen:OnBackClicked()
  if self.bExiting then
    return
  end
  self.bExiting = true
  if self.bPhotoAlbumEntered and self.bCorridorEntered then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:OnBackClicked both bPhotoAlbumEntered and bCorridorEntered are true, this should not happen.")
  end
  self.WidgetBP.Btn_Back:SetVisibility(UE.ESlateVisibility.Collapsed)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  if self.bPhotoAlbumEntered then
    self.bPhotoAlbumEntered = false
    self:PlayAnimation("Switch_Out", 0, 1, 0, 1, false, "SwitchOut_Back_End", false)
    self:SetWidgetLuaBindingValue("Btn_Invite_Again_Visibility", UE.ESlateVisibility.Collapsed)
    if self.ShowPhotoAlbum_Btn then
      self.WidgetBP.PhotoAlbum_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.WidgetBP.Corridor_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.bCorridorEntered then
    self.bCorridorEntered = false
    self:PlayAnimation("Switch_Memoirs_Out", 0, 1, 0, 1, false, "SwitchMemoirs_Back_End", false)
    self.WidgetBP.UMG_AffinityUI_Memoir_Event:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.ShowPhotoAlbum_Btn then
      self.WidgetBP.PhotoAlbum_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.WidgetBP.Corridor_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBinding.Btn_Event_Close_Visibility = UE.ESlateVisibility.Collapsed
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.CharacterName)
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_AffinityUI_Memoir_Screen:SwitchOut_Back_End()
  self.bExiting = false
end

function c_UMG_AffinityUI_Memoir_Screen:SwitchMemoirs_Back_End()
  self.bExiting = false
end

function c_UMG_AffinityUI_Memoir_Screen:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName, PhotoID, CharUID, DisplayReason)
  if not IconObject then
    return
  end
  if ImgWidget[ImgWidgetIconName] then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
    if "Img_Photo" == ImgWidgetIconName then
      self:_TrackMemoirPhotoDisplay(PhotoID, CharUID, DisplayReason)
    end
  end
end

function c_UMG_AffinityUI_Memoir_Screen:_ReportMemoirTrack(ButtonName)
  if not self.AffinityModule or not self.AffinityMainUI then
    return
  end
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  self.AffinityModule:TrackDataReport_Affinity_Memoir({
    fav_character_id = CurrDetailData and CurrDetailData.CharacterID or 0,
    button_name = ButtonName
  })
end

function c_UMG_AffinityUI_Memoir_Screen:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo("AffinityMemoir")
  end
end

function c_UMG_AffinityUI_Memoir_Screen:BindEvent_Btn_Left_ButtonClickedEvent()
  if #self.UnlockPhotos <= 1 then
    return
  end
  if 1 == self.CurPhotoIndex then
    self.CurPhotoIndex = #self.UnlockPhotos
  else
    self.CurPhotoIndex = self.CurPhotoIndex - 1
  end
  self:RefreshPhoto()
end

function c_UMG_AffinityUI_Memoir_Screen:BindEvent_Btn_Right_ButtonClickedEvent()
  if #self.UnlockPhotos <= 1 then
    return
  end
  if self.CurPhotoIndex == #self.UnlockPhotos then
    self.CurPhotoIndex = 1
  else
    self.CurPhotoIndex = self.CurPhotoIndex + 1
  end
  self:RefreshPhoto()
end

function c_UMG_AffinityUI_Memoir_Screen:RefreshPhoto()
  if not self.UnlockPhotos or #self.UnlockPhotos <= 0 then
    return
  end
  local Photo = self.UnlockPhotos[self.CurPhotoIndex]
  if not Photo then
    return
  end
  if self.CoverPhotoID == Photo.ID then
    self:SetWidgetLuaBindingValue("Btn_Invite_Again_bDisable", true)
  else
    self:SetWidgetLuaBindingValue("Btn_Invite_Again_bDisable", false)
  end
  self.IconLoader:LoadIcon(Photo.IconPath, self, self.OnLoadIcon, self.WidgetBP, "Img_Photo", Photo.ID, self._MemoirPhotoReadCharUID, "AlbumPage")
  local ProgressText = string.format("%s/%s", tostring(self.CurPhotoIndex), tostring(#self.UnlockPhotos))
  self:SetWidgetLuaBindingValue("Text_Progress_Text", ProgressText)
end

function c_UMG_AffinityUI_Memoir_Screen:BindEvent_Btn_Invite_Again_ButtonClickedEvent()
  if not self.UnlockPhotos or #self.UnlockPhotos <= 0 then
    return
  end
  local Photo = self.UnlockPhotos[self.CurPhotoIndex]
  if not Photo then
    return
  end
  if self.CoverPhotoID == Photo.ID then
    local Popup = self.ParentSubModule:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1951000155)
    end
    return
  end
  local CharacterUID, MemoirPhotoID = self.AffinityMainUI:GetCurrentCharacterUID(), Photo.ID
  _SP.Logger.LogFormat("c_UMG_AffinityUI_Memoir_Screen:BindEvent_Btn_Invite_Again_ButtonClickedEvent CharacterUID:" .. tostring(CharacterUID) .. " MemoirPhotoID:" .. tostring(MemoirPhotoID))
  self.AffinityModule:ReqSetCoverPhoto(CharacterUID, MemoirPhotoID)
end

function c_UMG_AffinityUI_Memoir_Screen:OnAffinityChanged(CharacterUID, CharacterID, UpdateType)
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not CharUID or CharUID <= 0 then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:OnAffinityChanged CharUID is invalid.")
    return
  end
  if CharUID ~= CharacterUID then
    return
  end
  local AffinityData = self.AffinityModule:GetAffinityData(CharacterUID)
  local CoverPhotoID = AffinityData and AffinityData.CoverPhotoID or 0
  if 0 == CoverPhotoID then
    return
  end
  self.CoverPhotoID = CoverPhotoID
  local Popup = self.ParentSubModule:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowToastWidgetByID(1951000156)
  end
  self:SetWidgetLuaBindingValue("Btn_Invite_Again_bDisable", true)
end

function c_UMG_AffinityUI_Memoir_Screen:GetbFavorite(RecordID)
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not CharUID or CharUID <= 0 then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:GetbFavorite CharUID is invalid.")
    return
  end
  local MemoirEvents = self.AffinityModule:GetMemoirEventsByCharacterUID(CharUID) or {}
  for i = 1, #MemoirEvents do
    if MemoirEvents[i].RecordID == RecordID then
      return MemoirEvents[i].bFavorite
    end
  end
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:GetbFavorite RecordID is invalid. RecordID:" .. tostring(RecordID))
  return false
end

function c_UMG_AffinityUI_Memoir_Screen:OnMemoirEventsChanged()
  if not self.CurClickMemoirItemIndex then
    return
  end
  local RecordID, TargetWidget
  local EventWidget = self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:GetEntryWidgetFromItem(self.CurClickMemoirItemIndex - 1)
  if EventWidget then
    RecordID = self.SettingListIndex2ID[self.CurClickMemoirItemIndex]
    TargetWidget = EventWidget
  end
  if RecordID and TargetWidget then
    local bFavorite = self:GetbFavorite(RecordID)
    TargetWidget.Img_Favorite:SetVisibility(bFavorite and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_Memoir_Screen:MemoirItemDetailOnClose()
  _SP.Logger.LogFormat("c_UMG_AffinityUI_Memoir_Screen:MemoirItemDetailOnClose CurClickMemoirItemIndex:%s", tostring(self.CurClickMemoirItemIndex))
  local FloatingPrompt = self:GetOtherSubModule("GlobalFloatingPrompt")
  if FloatingPrompt and self.FloatingWindowRegisterID then
    FloatingPrompt:UnRegisterFloatingWindowCloseCallBack(self.FloatingWindowRegisterID)
    self.FloatingWindowRegisterID = nil
  end
  if not self.CurClickMemoirItemIndex then
    return
  end
  local EventItemWidget = self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:GetEntryWidgetFromItem(self.CurClickMemoirItemIndex - 1)
  if EventItemWidget then
    EventItemWidget:StopAnimation(EventItemWidget.Select_In)
    EventItemWidget:StopAnimation(EventItemWidget.Select_Out)
    EventItemWidget:PlayAnimation(EventItemWidget.Select_Out)
    EventItemWidget:WBPSetSelect(false)
  end
  self.CurClickMemoirItemIndex = nil
end

function c_UMG_AffinityUI_Memoir_Screen:RefreshCorridorUI()
  self:_CleanMemoirEventsRedDotIndicator()
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not CharUID or CharUID <= 0 then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:RefreshCorridorUI CharUID is invalid.")
    return
  end
  self.MemoirEvents = self.AffinityModule:GetMemoirEventsByCharacterUID(CharUID) or {}
  self.MemoirEventsByYear = {}
  self.MemoirEventsByRecordID = {}
  if type(self.MemoirEvents) ~= "table" then
    self.MemoirEvents = {}
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:RefreshCorridorUI MemoirEvents is not a table.")
  end
  local FavoriteInvalid = true
  if self.bFavoriteOfView then
    for _, Event in ipairs(self.MemoirEvents) do
      if Event.bFavorite then
        FavoriteInvalid = false
        break
      end
    end
  else
    FavoriteInvalid = false
  end
  if #self.MemoirEvents <= 0 or FavoriteInvalid then
    self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_AffinityUI_Memoir_Event_EmptyPlaceHolder_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("UMG_AffinityUI_Memoir_Event_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1951000198, nil, _SP.MultiLanguageManager:GetLanguageTransData(self.CharacterName))
  else
    self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:SetVisibility(UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("UMG_AffinityUI_Memoir_Event_EmptyPlaceHolder_Visibility", UE.ESlateVisibility.Collapsed)
    self.YearCount = 0
    self.Index2Year = {}
    for _, Event in ipairs(self.MemoirEvents) do
      local CreateTime = tonumber(Event.CreateTime) or 0
      CreateTime = math.max(CreateTime, 0)
      local t = os.date("*t", CreateTime)
      if not self.MemoirEventsByYear[t.year] then
        self.MemoirEventsByYear[t.year] = {}
        self.YearCount = self.YearCount + 1
        self.Index2Year[self.YearCount] = t.year
      end
      table.insert(self.MemoirEventsByYear[t.year], Event)
      self.MemoirEventsByRecordID[Event.RecordID] = Event
    end
    local entryList = _SP.BaseType.TArray:new()
    self.SettingListIndex2ID = {}
    self.SettingIDToIndex = {}
    for _, Year in ipairs(self.Index2Year) do
      entryList:Add(0)
      self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = Year
      for i, Event in ipairs(self.MemoirEventsByYear[Year]) do
        entryList:Add(1)
        self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = Event.RecordID
        self.SettingIDToIndex[Event.RecordID] = #self.SettingListIndex2ID
      end
    end
    entryList = _SP.TypeConversion.toUETArray(entryList, _SP.TypeConversion.CppBaseType.int)
    self.CurClickMemoirItemIndex = nil
    self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:SetEntryList(entryList)
    self:_UpdateMemoirEventsRedDotIndicator()
  end
end

function c_UMG_AffinityUI_Memoir_Screen:BindEvent_UMG_AffinityUI_Memoir_Event_Btn_Switch_ButtonClickedEvent()
  self.bFavoriteOfView = not self.bFavoriteOfView
  self:ProcessFavoriteState()
end

function c_UMG_AffinityUI_Memoir_Screen:ProcessFavoriteState()
  self.WidgetBP.UMG_AffinityUI_Memoir_Event.Btn_Switch:WBPSetActive(self.bFavoriteOfView)
  local GlobalFloatingPrompt = self:GetOtherSubModule("GlobalFloatingPrompt")
  if GlobalFloatingPrompt then
    GlobalFloatingPrompt:CloseFloatingWindow()
  end
  self:RefreshCorridorUI()
end

function c_UMG_AffinityUI_Memoir_Screen:OnTabEntryInitialized(DelegateID, Index, Widget, IsManual)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:OnTabEntryInitialized Widget is nil!")
    return
  end
  local entryClassIndex = self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:GetEntryClassIndex(Index - 1)
  if 0 == entryClassIndex then
    local Year = self.SettingListIndex2ID[Index]
    if not Year then
      _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:OnTabEntryInitialized Index not in SettingListIndex2ID! Index: %s", tostring(Index))
      return
    end
    Widget.Text_Year:SetText(tostring(Year))
  elseif 1 == entryClassIndex then
    local RecordID = self.SettingListIndex2ID[Index]
    if not RecordID then
      _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:OnTabEntryInitialized Index not in SettingListIndex2ID! Index: %s", tostring(Index))
      return
    end
    local MemoirEvent = self.MemoirEventsByRecordID[RecordID]
    if not MemoirEvent then
      _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Screen:OnYearTabEntryInitialized Index not in MemoirEvents! Index: %s RecordID: %s", tostring(Index), tostring(RecordID))
      return
    end
    Widget:WBPSetSelect(false)
    local entryClassIndexLast = self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:GetEntryClassIndex(Index - 2)
    if 0 == entryClassIndexLast then
      Widget.Img_CirCle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Img_CirCle:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.YearItemClickBind[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.YearItemClickBind[Index])
      self.YearItemClickBind[Index] = nil
    end
    self.YearItemClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnYearItemClick, Index, Widget, MemoirEvent)
    self:_UnRegisterMemoirEventItemRedDot(Index)
    if self.bMemoirScreenShowing and self.RedDotUIModule and self.AffinityModule then
      local RedDotWidget = Widget.UMG_Common_RedDot
      local DynamicId = self.AffinityModule:GetMemoirEventRedDotDynamicId(MemoirEvent.CharacterUID, MemoirEvent.RecordID)
      local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_MemoirEvent
      if RedDotWidget and DynamicId and RedDotType then
        self.MemoirEventRedDotRegIDs[Index] = self.RedDotUIModule:RegisterRedDotWidget(RedDotType, RedDotWidget, DynamicId)
      end
    end
    local CreateTime = tonumber(MemoirEvent.CreateTime) or 0
    CreateTime = math.max(CreateTime, 0)
    Widget.Text_Day:SetText(os.date("%m/%d", CreateTime))
    Widget.Text_Time:SetText(os.date("%H:%M", CreateTime))
    Widget.Img_NoSel:SetRenderOpacity(1)
    Widget.Select_Group:SetRenderOpacity(0)
    Widget.Img_Favorite:SetVisibility(MemoirEvent.bFavorite and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.Text_Detail:SetText(UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(MemoirEvent.TitleID), _SP.MultiLanguageManager:GetLanguageTransData(self.CharacterName)))
    self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:SetItemIsVisible(Index - 1, true)
    if self.bFavoriteOfView and not MemoirEvent.bFavorite then
      self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:SetItemIsVisible(Index - 1, false)
    end
  end
end

function c_UMG_AffinityUI_Memoir_Screen:OnTabEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.YearItemClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.YearItemClickBind[Index])
    self.YearItemClickBind[Index] = nil
  end
  self:_UnRegisterMemoirEventItemRedDot(Index)
end

function c_UMG_AffinityUI_Memoir_Screen:OnTabEntryFinished()
  self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:BP_SetSelectedItem(1)
end

function c_UMG_AffinityUI_Memoir_Screen:_MarkMemoirEventRead(MemoirEvent)
  if not self.AffinityModule or not MemoirEvent then
    return
  end
  local CharUID = MemoirEvent.CharacterUID
  local RecordID = MemoirEvent.RecordID
  if type(CharUID) ~= "number" or CharUID <= 0 or type(RecordID) ~= "number" or RecordID <= 0 then
    return
  end
  local CurrentCharUID = self.AffinityMainUI and self.AffinityMainUI:GetCurrentCharacterUID()
  if CurrentCharUID ~= CharUID then
    return
  end
  local AffinityData = self.AffinityModule:GetAffinityData(CharUID)
  if not AffinityData then
    return
  end
  local ReadIDs = AffinityData.RedPointInfo and AffinityData.RedPointInfo.ReadMemoirEvents or {}
  if type(ReadIDs) == "table" then
    for _, ReadID in ipairs(ReadIDs) do
      if ReadID == RecordID then
        return
      end
    end
  end
  self.AffinityModule:ReqReadMemoirEvent(CharUID, {RecordID})
end

function c_UMG_AffinityUI_Memoir_Screen:OnYearItemClick(DelegateID, Index, Widget, MemoirEvent)
  _SP.Logger.LogFormat("c_UMG_AffinityUI_Memoir_Screen:OnYearItemClick Index: %s", tostring(Index))
  self:_MarkMemoirEventRead(MemoirEvent)
  local LastCurClickMemoirItemIndex = self.CurClickMemoirItemIndex
  self.CurClickMemoirItemIndex = Index
  for i, _ in ipairs(self.SettingListIndex2ID) do
    local entryClassIndex = self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:GetEntryClassIndex(i - 1)
    if 1 == entryClassIndex then
      local EventItemWidget = self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event:GetEntryWidgetFromItem(i - 1)
      if EventItemWidget then
        if i == self.CurClickMemoirItemIndex then
          EventItemWidget:StopAnimation(EventItemWidget.Select_In)
          EventItemWidget:StopAnimation(EventItemWidget.Select_Out)
          EventItemWidget:PlayAnimation(EventItemWidget.Select_In)
          EventItemWidget:WBPSetSelect(true)
        elseif i == LastCurClickMemoirItemIndex then
          EventItemWidget:StopAnimation(EventItemWidget.Select_In)
          EventItemWidget:StopAnimation(EventItemWidget.Select_Out)
          EventItemWidget:PlayAnimation(EventItemWidget.Select_Out)
          EventItemWidget:WBPSetSelect(false)
        end
      end
    end
  end
  local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  if OtherSubModule then
    local FlootLuaObject = OtherSubModule:AddFloatingWindowToTarget(Widget, 10009, nil, MemoirEvent)
    if FlootLuaObject and FlootLuaObject.WidgetBP then
      _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.UMG_AffinityUI_Memoir_Event.CustomView_Event, FlootLuaObject.WidgetBP.Btn_Toggle)
      if self.FloatingWindowRegisterID then
        OtherSubModule:UnRegisterFloatingWindowCloseCallBack(self.FloatingWindowRegisterID)
        self.FloatingWindowRegisterID = nil
      end
      self.FloatingWindowRegisterID = OtherSubModule:RegisterFloatingWindowCloseCallBack(self, self.MemoirItemDetailOnClose)
    end
  end
end

function c_UMG_AffinityUI_Memoir_Screen:BindEvent_Btn_Event_Close_OnClicked()
  self:OnBackClicked()
end

return c_UMG_AffinityUI_Memoir_Screen
