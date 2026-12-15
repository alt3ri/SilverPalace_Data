local c_UMG_Friend_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Friend_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PlayerHead_Img_PlayerHead_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    PlayerHead_Img_Frame_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    PlayerHead_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Accept_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FriendTitle_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    FriendTitle_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Cancel_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FriendTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Signature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    OnlineState_Img_Online_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    OnlineState_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    OnlineId_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Platform_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Remove_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AddFriend_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AddFriend_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Chat_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Remove_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Friend_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Applied_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Signature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OnlineId_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Overlay_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Spacer_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.FriendApplyRedDotRegisterID = nil
  self.FriendListItemInfoUpdateBindID = nil
  self.FriendListChangedBindID = nil
end

function c_UMG_Friend_List:OnUnInitialize()
  self:UnRegisterFriendListItemInfoUpdate()
  self:UnRegisterFriendListChanged()
  self:UnRegisterFriendApplyRedDot()
  self:CloseFriendListMenu()
  self:UnBindPlayerHeadClick()
  self:UnBindFriendTitleClick()
  self:UnBindDisplayCharacterList()
  self:CancelLoadIcon(self, self.OnPlayerHeadIconLoaded)
  self:CancelLoadIcon(self, self.OnPlayerHeadFrameLoaded)
  self:CancelLoadIcon(self, self.OnFriendTitleBgLoaded)
  self:ClearApplyFriendResultDelegate()
  self:ClearHandleFriendApplyResultDelegate()
  self:ClearCreateConversationResultDelegate()
  self.FriendData = nil
  self.DisplayCharacterList = nil
  self.bCanViewProfile = nil
  self.bShowOnlineId = nil
  self.ProfileDecorationBgWidget = nil
  self.MenuCloseBindID = nil
  self.MenuGFP = nil
  self.RedDotUIModule = nil
  self.FriendApplyRedDotRegisterID = nil
end

function c_UMG_Friend_List:OnShow()
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "FriendApplyList" == SourceType then
    self:RegisterFriendApplyRedDot()
  end
end

function c_UMG_Friend_List:OnHidden()
  self:UnRegisterFriendApplyRedDot()
  self:CloseFriendListMenu()
end

function c_UMG_Friend_List:NormalizeFriendApplyUID(UID)
  local NumberUID = tonumber(UID)
  if nil == NumberUID or NumberUID <= 0 then
    return nil
  end
  return math.floor(NumberUID)
end

function c_UMG_Friend_List:RegisterFriendApplyRedDot()
  if self.FriendApplyRedDotRegisterID ~= nil then
    return
  end
  local UID = self:NormalizeFriendApplyUID(self:GetFriendUID())
  local RedDotUI = self.RedDotUIModule
  local DataEnumTypeConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local ConfigType = DataEnumTypeConfig and DataEnumTypeConfig.RedDotClientConfigType
  local RedDotWidget = self.WidgetBP and self.WidgetBP.UMG_Common_RedDot
  if nil == UID then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RegisterFriendApplyRedDot] invalid FriendUID")
    return
  end
  if not (RedDotUI and ConfigType) or not ConfigType.Socialization_Friend_ApplyItem then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RegisterFriendApplyRedDot] RedDotUI/config missing, UID=%s", tostring(UID))
    return
  end
  if not RedDotWidget then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RegisterFriendApplyRedDot] entry red dot widget missing, UID=%s", tostring(UID))
    return
  end
  self.FriendApplyRedDotRegisterID = RedDotUI:RegisterRedDotWidget(ConfigType.Socialization_Friend_ApplyItem, RedDotWidget, UID)
end

function c_UMG_Friend_List:UnRegisterFriendApplyRedDot()
  if self.RedDotUIModule and self.FriendApplyRedDotRegisterID ~= nil then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.FriendApplyRedDotRegisterID)
  end
  self.FriendApplyRedDotRegisterID = nil
end

function c_UMG_Friend_List:MarkFriendApplyRedDotRead(UID)
  local ApplyUID = self:NormalizeFriendApplyUID(UID)
  local DataEnumTypeConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local ConfigType = DataEnumTypeConfig and DataEnumTypeConfig.RedDotClientConfigType
  if not (nil ~= ApplyUID and self.RedDotUIModule and ConfigType) or not ConfigType.Socialization_Friend_ApplyItem then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:MarkFriendApplyRedDotRead] RedDotUI/config/UID missing, UID=%s", tostring(UID))
    return
  end
  if self.RedDotUIModule.MarkDynamicRedDotRead then
    self.RedDotUIModule:MarkDynamicRedDotRead(ConfigType.Socialization_Friend_ApplyItem, {ApplyUID})
  end
end

function c_UMG_Friend_List:GetParentList()
  local ParentController = self:GetParentController()
  return ParentController and ParentController.WidgetBP and ParentController.WidgetBP.UniFallView_List
end

function c_UMG_Friend_List:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
  local ParentController = self:GetParentController()
  if nil == ParentController or nil == ParentController.GetFriendDataByIndex then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OnEntryWidgetInitialized] parent controller or GetFriendDataByIndex missing, ParentControllerID=%s", tostring(self.ParentControllerID))
    return
  end
  local List = self:GetParentList()
  local ListIndex = List and List.GetIndexInList and List:GetIndexInList(EntryIndex) or EntryIndex
  local EntryInfo = ParentController:GetFriendDataByIndex(ListIndex)
  if not EntryInfo or not EntryInfo.Data then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OnEntryWidgetInitialized] Data missing, EntryIndex=%s ListIndex=%s", tostring(EntryIndex), tostring(ListIndex))
    return
  end
  self:UnRegisterFriendListItemInfoUpdate()
  self:UnRegisterFriendListChanged()
  self:UnRegisterFriendApplyRedDot()
  self:ClearApplyFriendResultDelegate()
  self:ClearHandleFriendApplyResultDelegate()
  self:ClearCreateConversationResultDelegate()
  self.FriendData = EntryInfo
  self:SetWidgetLuaBindingLocalizedText("Btn_AddFriend_Text_Info_Text", 1011200020)
  self:SetWidgetLuaBindingLocalizedText("Btn_AddFriend_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Remove_Text_Info_Text", 1011200099)
  self:SetWidgetLuaBindingLocalizedText("Btn_Remove_Key_Console_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Text_Friend_Text", 1011200088)
  self:SetWidgetLuaBindingLocalizedText("Text_Applied_Text", 1011200087)
  self:SetWidgetLuaBindingLocalizedText("Key_Cancel_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Key_Accept_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Key_Chat_Txt_Key_Text", 1000001004)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_AddFriend, 2, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Remove, 2, false)
  local Collapsed = UE.ESlateVisibility.Collapsed
  self.WidgetBP.Btn_AddFriend.Key_Console:SetVisibility(Collapsed)
  self.WidgetBP.Btn_Remove.Key_Console:SetVisibility(Collapsed)
  self.WidgetBP.Key_Cancel:SetVisibility(Collapsed)
  self.WidgetBP.Key_Accept:SetVisibility(Collapsed)
  self.WidgetBP.Key_Chat:SetVisibility(Collapsed)
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local BgSlot = self.WidgetBP and self.WidgetBP.SPNamedSlot_Bg
  local SourceType = self.FriendData.SourceType
  if "FriendList" == SourceType or "ChatInitiateFriendList" == SourceType then
    if BgSlot and BgSlot.SetActiveByTag then
      BgSlot:SetActiveByTag("NormalBg")
    end
    self:SetWidgetLuaBindingValue("Spacer_Item_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:RegisterFriendListItemInfoUpdate()
  elseif "FriendPSList" == SourceType then
    if BgSlot and BgSlot.SetActiveByTag then
      BgSlot:SetActiveByTag("NormalBg")
    end
    self:SetWidgetLuaBindingValue("Spacer_Item_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 0)
    self:RegisterFriendListItemInfoUpdate()
  elseif "FriendAddList" == SourceType or "FriendSearchResultList" == SourceType then
    if BgSlot and BgSlot.SetActiveByTag then
      BgSlot:SetActiveByTag("NormalBg")
    end
    self:SetWidgetLuaBindingValue("Spacer_Item_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:UpdateFriendAddSwitcherState()
    self:RegisterFriendListChanged()
  elseif "FriendApplyList" == SourceType then
    if BgSlot and BgSlot.SetActiveByTag then
      BgSlot:SetActiveByTag("PopupBg")
    end
    self:SetWidgetLuaBindingValue("Spacer_Item_Visibility", Collapsed)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 3)
    self:RegisterFriendApplyRedDot()
  elseif "BlacklistList" == SourceType then
    if BgSlot and BgSlot.SetActiveByTag then
      BgSlot:SetActiveByTag("PopupBg")
    end
    self:SetWidgetLuaBindingValue("Spacer_Item_Visibility", Collapsed)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 2)
  elseif "BlacklistPSList" == SourceType then
    if BgSlot and BgSlot.SetActiveByTag then
      BgSlot:SetActiveByTag("PopupBg")
    end
    self:SetWidgetLuaBindingValue("Spacer_Item_Visibility", Collapsed)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", 2)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OnEntryWidgetInitialized] unknown SourceType=%s", tostring(SourceType))
  end
  local Profile = self.FriendData.Data.Profile
  local bCanViewProfile = self:CanViewFriendProfile()
  self.bCanViewProfile = bCanViewProfile
  self:FormatOnlineState()
  self:FormatPlayerHead()
  self:FormatProfileDecoration()
  self:FormatPlatformInfo()
  self:SetWidgetLuaBindingValue("Text_PlayerName_Text", self:BuildFriendDisplayName())
  local bIsBlacklist = "BlacklistList" == SourceType or "BlacklistPSList" == SourceType
  if bIsBlacklist then
    if "BlacklistList" == SourceType then
      local AddTime = tonumber(self.FriendData.Data and self.FriendData.Data.AddTime) or 0
      local AddTimeText = _SP.GameTimeClockSystem and _SP.GameTimeClockSystem.FormatDate and _SP.GameTimeClockSystem:FormatDate("%Y-%m-%d", AddTime) or tostring(AddTime)
      self:SetWidgetLuaBindingLocalizedText("Text_Signature_Text", 1011200091, nil, AddTimeText)
      self:SetWidgetLuaBindingValue("HorizontalBox_Signature_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("HorizontalBox_Signature_Visibility", UE.ESlateVisibility.Collapsed)
    end
  elseif not bCanViewProfile then
    self:SetWidgetLuaBindingValue("HorizontalBox_Signature_Visibility", UE.ESlateVisibility.Collapsed)
  else
    local Socialization = self:GetOtherSubModule("Socialization")
    if nil ~= Socialization and nil ~= Socialization.IsPSCommunicationRestricted and Socialization:IsPSCommunicationRestricted() == true then
      self:SetWidgetLuaBindingValue("HorizontalBox_Signature_Visibility", UE.ESlateVisibility.Collapsed)
    else
      local Introduction = Profile and Profile.Introduction
      if nil == Introduction or "" == Introduction then
        self:SetWidgetLuaBindingLocalizedText("Text_Signature_Text", 1011200057)
      else
        self:SetWidgetLuaBindingValue("Text_Signature_Text", tostring(Introduction))
      end
      self:SetWidgetLuaBindingValue("HorizontalBox_Signature_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  if not bCanViewProfile or bIsBlacklist then
    self:CancelLoadIcon(self, self.OnFriendTitleBgLoaded)
    self:UnBindFriendTitleClick()
    self:SetWidgetLuaBindingValue("FriendTitle_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Overlay_Item_Visibility", UE.ESlateVisibility.Collapsed)
    self.DisplayCharacterList = {}
    local CharacterList = self.WidgetBP and self.WidgetBP.UniFallView_Item
    if CharacterList and CharacterList.BP_SetListItems then
      CharacterList:BP_SetListItems(0)
    end
  else
    self:SetWidgetLuaBindingValue("Overlay_Item_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:FormatTitle()
    self:FormatDisplayCharacterList()
  end
  self:ApplyFriendListNavigationContextId()
end

function c_UMG_Friend_List:ApplyFriendListNavigationContextId()
  if not self.WidgetBP then
    return
  end
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "FriendList" ~= SourceType and "ChatInitiateFriendList" ~= SourceType and "FriendPSList" ~= SourceType and "FriendAddList" ~= SourceType and "FriendSearchResultList" ~= SourceType and "FriendApplyList" ~= SourceType and "BlacklistList" ~= SourceType and "BlacklistPSList" ~= SourceType then
    return
  end
  if "BlacklistList" == SourceType or "BlacklistPSList" == SourceType then
    local ContextId = 13
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, false)
    return
  end
  local Profile = self.FriendData and self.FriendData.Data and self.FriendData.Data.Profile
  local bCanViewProfile = self.bCanViewProfile
  if nil == bCanViewProfile then
    bCanViewProfile = self:CanViewFriendProfile()
  end
  local TitleID = tonumber(Profile and Profile.TitleID) or 0
  local bHasTitle = bCanViewProfile and TitleID > 0
  if bHasTitle then
    local TitleRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TitleTable, TitleID)
    bHasTitle = nil ~= TitleRow
  end
  local DisplayList = self.DisplayCharacterList or Profile and Profile.DisplayCharacterList or {}
  local bHasCharacters = bCanViewProfile and type(DisplayList) == "table" and #DisplayList > 0
  local ContextIdBase = 1
  if "FriendAddList" == SourceType or "FriendSearchResultList" == SourceType then
    ContextIdBase = 5
  elseif "FriendApplyList" == SourceType then
    ContextIdBase = 9
  end
  local ContextId
  if bHasTitle and bHasCharacters then
    ContextId = ContextIdBase
  elseif bHasTitle then
    ContextId = ContextIdBase + 1
  elseif bHasCharacters then
    ContextId = ContextIdBase + 2
  else
    ContextId = ContextIdBase + 3
  end
  _SP.Logger.LogFormat("[c_UMG_Friend_List:ApplyFriendListNavigationContextId] SourceType=%s ContextId=%s bHasTitle=%s bHasCharacters=%s UID=%s", tostring(SourceType), tostring(ContextId), tostring(bHasTitle), tostring(bHasCharacters), tostring(self:GetFriendUID()))
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, false)
end

function c_UMG_Friend_List:FormatPlayerHead()
  local Profile = self.FriendData and self.FriendData.Data and self.FriendData.Data.Profile
  if type(Profile) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatPlayerHead] Profile invalid")
    self:BindPlayerHeadClick()
    return
  end
  local bCanViewProfile = self.bCanViewProfile
  if nil == bCanViewProfile then
    bCanViewProfile = self:CanViewFriendProfile()
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  local HeadIconID, HeadFrameID
  if bCanViewProfile then
    self:SetWidgetLuaBindingValue("PlayerHead_Overlay_Level_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local Level = tonumber(Profile.Level) or 0
    self:SetWidgetLuaBindingValue("PlayerHead_Text_Level_Text", tostring(Level))
    self:SetWidgetLuaBindingValue("PlayerHead_Text_Title_Text", "LV.")
    HeadIconID = tonumber(Profile.HeadIconID) or 0
    HeadFrameID = tonumber(Profile.HeadFrameID) or 0
  else
    self:SetWidgetLuaBindingValue("PlayerHead_Overlay_Level_Visibility", UE.ESlateVisibility.Collapsed)
    HeadIconID = Socialization and Socialization:GetDefaultHeadIconID(Profile.Gender) or 0
    HeadFrameID = Socialization and Socialization:GetDefaultHeadFrameID() or 0
  end
  self:CancelLoadIcon(self, self.OnPlayerHeadIconLoaded)
  self:CancelLoadIcon(self, self.OnPlayerHeadFrameLoaded)
  local HeadIconRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadIconTable, HeadIconID)
  local HeadIconPath = HeadIconRow and HeadIconRow.AssetPath
  if type(HeadIconPath) == "string" and "" ~= HeadIconPath then
    self:LoadIcon(HeadIconPath, self, self.OnPlayerHeadIconLoaded)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatPlayerHead] HeadIcon missing, ID=%s", tostring(HeadIconID))
  end
  local HeadFrameRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadFrameTable, HeadFrameID)
  local HeadFramePath = HeadFrameRow and HeadFrameRow.AssetPath
  if type(HeadFramePath) == "string" and "" ~= HeadFramePath then
    self:LoadIcon(HeadFramePath, self, self.OnPlayerHeadFrameLoaded)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatPlayerHead] HeadFrame missing, ID=%s", tostring(HeadFrameID))
  end
  self:BindPlayerHeadClick()
end

function c_UMG_Friend_List:OnPlayerHeadIconLoaded(Texture)
  if nil == Texture then
    return
  end
  self:SetWidgetLuaBindingValue("PlayerHead_Img_PlayerHead_SetBrushFromTexture", Texture)
end

function c_UMG_Friend_List:OnPlayerHeadFrameLoaded(Texture)
  if nil == Texture then
    return
  end
  self:SetWidgetLuaBindingValue("PlayerHead_Img_Frame_SetBrushFromTexture", Texture)
end

function c_UMG_Friend_List:FormatTitle()
  local Profile = self.FriendData and self.FriendData.Data and self.FriendData.Data.Profile
  if type(Profile) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatTitle] Profile invalid")
    self:UnBindFriendTitleClick()
    self:SetWidgetLuaBindingValue("FriendTitle_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:CancelLoadIcon(self, self.OnFriendTitleBgLoaded)
  local TitleID = tonumber(Profile.TitleID) or 0
  if TitleID <= 0 then
    self:UnBindFriendTitleClick()
    self:SetWidgetLuaBindingValue("FriendTitle_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local TitleRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TitleTable, TitleID)
  if nil == TitleRow then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatTitle] Title missing, ID=%s", tostring(TitleID))
    self:UnBindFriendTitleClick()
    self:SetWidgetLuaBindingValue("FriendTitle_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("FriendTitle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if nil ~= TitleRow.Text then
    self:SetWidgetLuaBindingLocalizedText("FriendTitle_Text_Title_Text", TitleRow.Text)
  else
    self:SetWidgetLuaBindingValue("FriendTitle_Text_Title_Text", "")
  end
  local TitleAssetPath = TitleRow.AssetPath
  if type(TitleAssetPath) == "string" and "" ~= TitleAssetPath then
    self:LoadIcon(TitleAssetPath, self, self.OnFriendTitleBgLoaded)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatTitle] AssetPath missing, ID=%s", tostring(TitleID))
  end
  self:BindFriendTitleClick()
end

function c_UMG_Friend_List:OnFriendTitleBgLoaded(Texture)
  if nil == Texture then
    return
  end
  self:SetWidgetLuaBindingValue("FriendTitle_Img_Bg_SetBrushFromTexture", Texture)
  local FriendTitle = self.WidgetBP and self.WidgetBP.FriendTitle
  local ImgHover = FriendTitle and FriendTitle.Img_Hover
  if ImgHover and ImgHover.GetDynamicMaterial then
    local HoverMaterial = ImgHover:GetDynamicMaterial()
    if HoverMaterial then
      HoverMaterial:SetTextureParameterValue("BaseColorTexture", Texture)
    end
  end
end

function c_UMG_Friend_List:FormatProfileDecoration()
  local Profile = self.FriendData and self.FriendData.Data and self.FriendData.Data.Profile
  if type(Profile) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatProfileDecoration] Profile invalid")
    return
  end
  local BgSlot = self.WidgetBP and self.WidgetBP.SPNamedSlot_Bg
  local BgWidget = BgSlot and BgSlot.GetActiveChildWidget and BgSlot:GetActiveChildWidget()
  if nil == BgWidget then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatProfileDecoration] active BgWidget missing")
    return
  end
  self.ProfileDecorationBgWidget = BgWidget
  local bCanViewProfile = self.bCanViewProfile
  if nil == bCanViewProfile then
    bCanViewProfile = self:CanViewFriendProfile()
  end
  local DecorationID = tonumber(Profile.DecorationID) or 0
  if not bCanViewProfile then
    local Socialization = self:GetOtherSubModule("Socialization")
    DecorationID = Socialization and Socialization:GetDefaultDecorationID() or 0
  end
  if DecorationID <= 0 then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatProfileDecoration] DecorationID invalid")
    return
  end
  local DecorationRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ProfileDecorationTable, DecorationID)
  if nil == DecorationRow then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatProfileDecoration] Decoration missing, ID=%s", tostring(DecorationID))
    return
  end
  local IconLoader = self:GetIconLoader()
  if nil == IconLoader then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatProfileDecoration] IconLoader missing")
    return
  end
  local StrapPath = DecorationRow.StrapPath
  if type(StrapPath) == "string" and "" ~= StrapPath then
    IconLoader:LoadIcon(StrapPath, self, self.OnProfileDecorationTextureLoaded, "Img_Bg")
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatProfileDecoration] StrapPath missing, ID=%s", tostring(DecorationID))
  end
  local DecalPath = DecorationRow.DecalPath
  if type(DecalPath) == "string" and "" ~= DecalPath then
    IconLoader:LoadIcon(DecalPath, self, self.OnProfileDecorationTextureLoaded, "Img_BgMask")
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatProfileDecoration] DecalPath missing, ID=%s", tostring(DecorationID))
  end
end

function c_UMG_Friend_List:OnProfileDecorationTextureLoaded(Texture, ImgName)
  if nil == Texture or type(ImgName) ~= "string" then
    return
  end
  local BgWidget = self.ProfileDecorationBgWidget
  local Image = BgWidget and BgWidget[ImgName]
  if nil == Image then
    return
  end
  local BgSlot = self.WidgetBP and self.WidgetBP.SPNamedSlot_Bg
  local ActiveTag = BgSlot and BgSlot.GetActiveTag and BgSlot:GetActiveTag()
  if "PopupBg" == ActiveTag and "Img_Bg" == ImgName then
    self:SetProfileDecorationMaterialTexture(Image, Texture)
  elseif Image.SetBrushFromTexture then
    Image:SetBrushFromTexture(Texture)
  end
  if Image.SetVisibility then
    Image:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Friend_List:SetProfileDecorationMaterialTexture(Image, Texture)
  if nil == Image or nil == Texture or nil == Image.GetDynamicMaterial then
    return
  end
  local Material = Image:GetDynamicMaterial()
  if Material then
    Material:SetTextureParameterValue("BaseColorTexture", Texture)
  end
end

local DISPLAY_CHARACTER_SLOT_COUNT = 3

function c_UMG_Friend_List:FormatDisplayCharacterList()
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Item
  if nil == List or nil == List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatDisplayCharacterList] UniFallView_Item missing")
    return
  end
  local Profile = self.FriendData and self.FriendData.Data and self.FriendData.Data.Profile
  self.DisplayCharacterList = Profile and Profile.DisplayCharacterList or {}
  self:BindDisplayCharacterList(List)
  local Count = DISPLAY_CHARACTER_SLOT_COUNT
  local ListLen = List.GetEntryListNum and List:GetEntryListNum() or 0
  if ListLen <= 0 then
    List:BP_SetListItems(Count)
  elseif Count ~= ListLen then
    List:BP_ResetItems(Count)
  elseif List.ResetAllItems then
    List:ResetAllItems()
  end
end

function c_UMG_Friend_List:BindDisplayCharacterList(List)
  if nil == List then
    return
  end
  if nil == self.DisplayCharacterInitBindID and List.BP_OnEntryInitialized then
    self.DisplayCharacterInitBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(List.BP_OnEntryInitialized, self, self.OnDisplayCharacterEntryInitialized)
  end
  if nil == self.DisplayCharacterReleaseBindID and List.BP_OnEntryReleased then
    self.DisplayCharacterReleaseBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(List.BP_OnEntryReleased, self, self.OnDisplayCharacterEntryReleased)
  end
end

function c_UMG_Friend_List:UnBindDisplayCharacterList()
  if self.DisplayCharacterInitBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DisplayCharacterInitBindID)
    self.DisplayCharacterInitBindID = nil
  end
  if self.DisplayCharacterReleaseBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DisplayCharacterReleaseBindID)
    self.DisplayCharacterReleaseBindID = nil
  end
  self:UnBindAllDisplayCharacterClicks()
end

function c_UMG_Friend_List:OnDisplayCharacterEntryInitialized(_, Index, Widget)
  if nil == Widget then
    return
  end
  local LuaIndex = (tonumber(Index) or 0) + 1
  self:UnBindDisplayCharacterClick(LuaIndex)
  local DisplayCharacter = self.DisplayCharacterList and self.DisplayCharacterList[LuaIndex]
  local CharacterID = DisplayCharacter and DisplayCharacter:GetCharacterID() or 0
  local CharacterLevel = DisplayCharacter and DisplayCharacter:GetLevel() or 0
  local RareType = DisplayCharacter and DisplayCharacter.CharacterData and DisplayCharacter.CharacterData.Rare_Type
  if CharacterID <= 0 then
    if Widget.WidgetSwitcher_State and Widget.WidgetSwitcher_State.SetActiveWidgetIndex then
      Widget.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    end
    self:BindDisplayCharacterClick(LuaIndex, Widget, CharacterID)
    return
  end
  if Widget.WidgetSwitcher_State and Widget.WidgetSwitcher_State.SetActiveWidgetIndex then
    Widget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
  end
  if Widget.Txt_Num and Widget.Txt_Num.SetText then
    Widget.Txt_Num:SetText(tostring(CharacterLevel))
  end
  local IconLoader = self:GetIconLoader()
  if nil == IconLoader then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OnDisplayCharacterEntryInitialized] IconLoader missing")
    self:BindDisplayCharacterClick(LuaIndex, Widget, CharacterID)
    return
  end
  local CardIconPath = _SP.UIManager.UIIconManager:GetCharacterCardIcon(CharacterID)
  if type(CardIconPath) == "string" and "" ~= CardIconPath then
    IconLoader:LoadIcon(CardIconPath, self, self.OnDisplayCharacterTextureLoaded, LuaIndex, "Img_Item")
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OnDisplayCharacterEntryInitialized] CardIcon missing, CharacterID=%s", tostring(CharacterID))
  end
  local QualityPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Friend_Item, tonumber(RareType))
  if type(QualityPath) == "string" and "" ~= QualityPath then
    IconLoader:LoadIcon(QualityPath, self, self.OnDisplayCharacterTextureLoaded, LuaIndex, "Img_Bg_Quality")
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OnDisplayCharacterEntryInitialized] QualityBg missing, RareType=%s CharacterID=%s", tostring(RareType), tostring(CharacterID))
  end
  self:BindDisplayCharacterClick(LuaIndex, Widget, CharacterID)
end

function c_UMG_Friend_List:OnDisplayCharacterEntryReleased(_, Index, _)
  local LuaIndex = (tonumber(Index) or 0) + 1
  self:UnBindDisplayCharacterClick(LuaIndex)
end

function c_UMG_Friend_List:OnDisplayCharacterTextureLoaded(Texture, LuaIndex, ImgName)
  if nil == Texture or type(ImgName) ~= "string" then
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Item
  local Widget = List and List.GetEntryWidgetFromItem and List:GetEntryWidgetFromItem(LuaIndex - 1)
  local Image = Widget and Widget[ImgName]
  if nil == Image then
    return
  end
  if "Img_Item" == ImgName and Image.GetDynamicMaterial then
    local Material = Image:GetDynamicMaterial()
    if Material then
      Material:SetTextureParameterValue("BaseColorTexture", Texture)
    end
  elseif Image.SetBrushFromTexture then
    Image:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Friend_List:BindDisplayCharacterClick(LuaIndex, Widget, CharacterID)
  self:UnBindDisplayCharacterClick(LuaIndex)
  if nil == Widget or nil == Widget.Btn_ClickArea or nil == Widget.Btn_ClickArea.OnClicked then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:BindDisplayCharacterClick] Btn_ClickArea missing, Index=%s", tostring(LuaIndex))
    return
  end
  self.DisplayCharacterClickBindIDs = self.DisplayCharacterClickBindIDs or {}
  self.DisplayCharacterClickBindIDs[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnDisplayCharacterClicked, LuaIndex, CharacterID)
end

function c_UMG_Friend_List:UnBindDisplayCharacterClick(LuaIndex)
  if self.DisplayCharacterClickBindIDs == nil then
    return
  end
  local BindID = self.DisplayCharacterClickBindIDs[LuaIndex]
  if nil == BindID then
    return
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  self.DisplayCharacterClickBindIDs[LuaIndex] = nil
end

function c_UMG_Friend_List:UnBindAllDisplayCharacterClicks()
  if self.DisplayCharacterClickBindIDs == nil then
    return
  end
  for LuaIndex, _ in pairs(self.DisplayCharacterClickBindIDs) do
    self:UnBindDisplayCharacterClick(LuaIndex)
  end
  self.DisplayCharacterClickBindIDs = nil
end

function c_UMG_Friend_List:OnDisplayCharacterClicked(_, LuaIndex, CharacterID)
  self:SetParentListSelectedToSelf()
  _SP.Logger.LogFormat("[c_UMG_Friend_List:OnDisplayCharacterClicked] Index=%s CharacterID=%s FriendUID=%s", tostring(LuaIndex), tostring(CharacterID), tostring(self:GetFriendUID()))
end

function c_UMG_Friend_List:FormatPlatformInfo()
  self.bShowOnlineId = false
  self:SetWidgetLuaBindingValue("OnlineId_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Platform_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Friend_List:FormatOnlineState()
  local OnlineWidget = self.WidgetBP and self.WidgetBP.OnlineState
  local Data = self.FriendData and self.FriendData.Data
  if nil == OnlineWidget or type(Data) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatOnlineState] OnlineState/Data invalid")
    return
  end
  local bOnline = Data.bOnline == true
  local ImgColor = OnlineWidget.ImgColor
  if nil ~= ImgColor then
    local Color = bOnline and ImgColor[1] or ImgColor[2]
    if nil ~= Color then
      self:SetWidgetLuaBindingValue("OnlineState_Img_Online_ColorAndOpacity", _SP.TypeConversion.toLuaLinearColor(Color))
    else
      _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatOnlineState] color nil, bOnline=%s", tostring(bOnline))
    end
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:FormatOnlineState] ImgColor missing")
  end
  if bOnline then
    self:SetWidgetLuaBindingLocalizedText("OnlineState_Text_Online_Text", 1011200060)
    return
  end
  local LastOnlineTime = Data.LastOnlineTime
  if type(LastOnlineTime) ~= "number" then
    LastOnlineTime = tonumber(LastOnlineTime) or 0
  end
  local Now = 0
  if _SP.GameTimeClockSystem and _SP.GameTimeClockSystem.GetGameServerTimeInSeconds then
    local ServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    if type(ServerTime) == "number" then
      Now = ServerTime
    else
      Now = tonumber(ServerTime) or 0
    end
  end
  local Elapsed = math.max(0, Now - (LastOnlineTime or 0))
  local SECONDS_PER_MINUTE = 60
  local SECONDS_PER_HOUR = 3600
  local SECONDS_PER_DAY = 86400
  local DAYS_PER_MONTH_DISPLAY = 30
  local OfflineText
  if Elapsed < SECONDS_PER_MINUTE then
    OfflineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200061)
  elseif Elapsed < SECONDS_PER_HOUR then
    OfflineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200062, nil, math.floor(Elapsed / SECONDS_PER_MINUTE))
  elseif Elapsed < SECONDS_PER_DAY then
    OfflineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200063, nil, math.floor(Elapsed / SECONDS_PER_HOUR))
  elseif Elapsed < DAYS_PER_MONTH_DISPLAY * SECONDS_PER_DAY then
    OfflineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200064, nil, math.floor(Elapsed / SECONDS_PER_DAY))
  else
    OfflineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200065)
  end
  self:SetWidgetLuaBindingValue("OnlineState_Text_Online_Text", string.format("<H_Grey30_A>%s</>", OfflineText))
end

function c_UMG_Friend_List:UpdateFriendAddSwitcherState()
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "FriendAddList" ~= SourceType and "FriendSearchResultList" ~= SourceType then
    return
  end
  local StateIndex = 1
  local FriendUID = self:GetFriendUID()
  local Data = self.FriendData and self.FriendData.Data
  local Socialization = self:GetOtherSubModule("Socialization")
  if nil ~= FriendUID and Socialization and Socialization.GetFriendData and nil ~= Socialization:GetFriendData(FriendUID) then
    StateIndex = 4
  elseif Data and Data.bHasSentFriendApply == true or nil ~= FriendUID and Socialization and Socialization.HasSentFriendApply and Socialization:HasSentFriendApply(FriendUID) then
    StateIndex = 5
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", StateIndex)
end

function c_UMG_Friend_List:GetFriendUID()
  local Data = self.FriendData and self.FriendData.Data
  return Data and Data.Profile and Data.Profile.UID or nil
end

function c_UMG_Friend_List:CanViewFriendProfile()
  local Profile = self.FriendData and self.FriendData.Data and self.FriendData.Data.Profile
  local UID = Profile and Profile.UID or self:GetFriendUID()
  local Visibility = Profile and Profile.ProfileVisibility
  local Socialization = self:GetOtherSubModule("Socialization")
  if nil == Socialization or nil == Socialization.CanViewProfile then
    return true
  end
  return Socialization:CanViewProfile(UID, Visibility) == true
end

function c_UMG_Friend_List:HighlightSearchKeyword(Text, Keyword)
  if nil == Text or "" == Text then
    return ""
  end
  if nil == Keyword or "" == Keyword then
    return Text
  end
  local LowerText = string.lower(Text)
  local LowerKeyword = string.lower(Keyword)
  local KeywordLen = #Keyword
  if KeywordLen <= 0 then
    return Text
  end
  local Parts = {}
  local Pos = 1
  local TextLen = #Text
  while Pos <= TextLen do
    local FoundAt = string.find(LowerText, LowerKeyword, Pos, true)
    if not FoundAt then
      Parts[#Parts + 1] = string.sub(Text, Pos)
      break
    end
    if Pos < FoundAt then
      Parts[#Parts + 1] = string.sub(Text, Pos, FoundAt - 1)
    end
    local Matched = string.sub(Text, FoundAt, FoundAt + KeywordLen - 1)
    Parts[#Parts + 1] = string.format("<S_Yellow38_A>%s</>", Matched)
    Pos = FoundAt + KeywordLen
  end
  return table.concat(Parts)
end

function c_UMG_Friend_List:BuildRemarkRichText(RemarkName, Keyword, RemarkStyle)
  if nil == RemarkName or "" == RemarkName then
    return ""
  end
  local Style = RemarkStyle or "S_Blue38_A"
  if nil == Keyword or "" == Keyword then
    return string.format("<%s>%s</>", Style, RemarkName)
  end
  local LowerText = string.lower(RemarkName)
  local LowerKeyword = string.lower(Keyword)
  local KeywordLen = #Keyword
  if KeywordLen <= 0 then
    return string.format("<%s>%s</>", Style, RemarkName)
  end
  local Parts = {}
  local Pos = 1
  local TextLen = #RemarkName
  while Pos <= TextLen do
    local FoundAt = string.find(LowerText, LowerKeyword, Pos, true)
    if not FoundAt then
      Parts[#Parts + 1] = string.format("<%s>%s</>", Style, string.sub(RemarkName, Pos))
      break
    end
    if Pos < FoundAt then
      Parts[#Parts + 1] = string.format("<%s>%s</>", Style, string.sub(RemarkName, Pos, FoundAt - 1))
    end
    local Matched = string.sub(RemarkName, FoundAt, FoundAt + KeywordLen - 1)
    Parts[#Parts + 1] = string.format("<S_Yellow38_A>%s</>", Matched)
    Pos = FoundAt + KeywordLen
  end
  return table.concat(Parts)
end

function c_UMG_Friend_List:BuildFriendDisplayName(EnableSearchHighlight, RemarkStyle, DefaultStyle)
  local Data = self.FriendData and self.FriendData.Data
  local Profile = Data and Data.Profile
  local Nickname = tostring(Profile and Profile.Name or "")
  local NameCode = tonumber(Profile and Profile.NameCode) or 0
  local NameCodeText = string.format("%04d", NameCode)
  local RemarkName = Data and Data.RemarkName
  if self.FriendData and (self.FriendData.SourceType == "BlacklistList" or self.FriendData.SourceType == "BlacklistPSList") then
    RemarkName = nil
  end
  local Keyword = ""
  if false ~= EnableSearchHighlight then
    Keyword = self.FriendData and self.FriendData.SearchKeyword and tostring(self.FriendData.SearchKeyword) or ""
  end
  local HighlightedNickname = self:HighlightSearchKeyword(Nickname, Keyword)
  if nil ~= RemarkName and "" ~= RemarkName then
    local NameWithCode = string.format("(%s#%s)", HighlightedNickname, NameCodeText)
    if DefaultStyle then
      NameWithCode = string.format("<%s>%s</>", DefaultStyle, NameWithCode)
    end
    return string.format("%s%s", self:BuildRemarkRichText(tostring(RemarkName), Keyword, RemarkStyle), NameWithCode)
  end
  local PlainName = string.format("%s#%s", HighlightedNickname, NameCodeText)
  if DefaultStyle then
    return string.format("<%s>%s</>", DefaultStyle, PlainName)
  end
  return PlainName
end

function c_UMG_Friend_List:OnEntryWidgetReleased(EntryIndex, EntryWidget)
  self:UnRegisterFriendListItemInfoUpdate()
  self:UnRegisterFriendListChanged()
  self:UnRegisterFriendApplyRedDot()
  self:CloseFriendListMenu()
  self:UnBindPlayerHeadClick()
  self:UnBindFriendTitleClick()
  self:UnBindDisplayCharacterList()
  self:CancelLoadIcon(self, self.OnPlayerHeadIconLoaded)
  self:CancelLoadIcon(self, self.OnPlayerHeadFrameLoaded)
  self:CancelLoadIcon(self, self.OnFriendTitleBgLoaded)
  self:ClearApplyFriendResultDelegate()
  self:ClearHandleFriendApplyResultDelegate()
  self:ClearCreateConversationResultDelegate()
  self.FriendData = nil
  self.DisplayCharacterList = nil
  self.bShowOnlineId = nil
  self.ProfileDecorationBgWidget = nil
end

function c_UMG_Friend_List:RegisterFriendListItemInfoUpdate()
  if self.FriendListItemInfoUpdateBindID ~= nil then
    return
  end
  local FriendUICommon = self:GetOtherSubModule("FriendUICommon")
  if nil == FriendUICommon or nil == FriendUICommon.RegisterOnFriendListItemInfoUpdateDelegate then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RegisterFriendListItemInfoUpdate] FriendUICommon missing")
    return
  end
  self.FriendListItemInfoUpdateBindID = FriendUICommon:RegisterOnFriendListItemInfoUpdateDelegate(self, self.OnFriendListItemInfoUpdate)
end

function c_UMG_Friend_List:RegisterFriendListChanged()
  if self.FriendListChangedBindID ~= nil then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  if nil == Socialization or nil == Socialization.RegisterOnFriendListChangedDelegate then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RegisterFriendListChanged] Socialization missing")
    return
  end
  self.FriendListChangedBindID = Socialization:RegisterOnFriendListChangedDelegate(self, self.OnFriendListChanged)
end

function c_UMG_Friend_List:UnRegisterFriendListChanged()
  if self.FriendListChangedBindID == nil then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  if nil ~= Socialization and Socialization.UnRegisterOnFriendListChangedDelegate then
    Socialization:UnRegisterOnFriendListChangedDelegate(self.FriendListChangedBindID)
  end
  self.FriendListChangedBindID = nil
end

function c_UMG_Friend_List:OnFriendListChanged()
  self:UpdateFriendAddSwitcherState()
end

function c_UMG_Friend_List:UnRegisterFriendListItemInfoUpdate()
  if self.FriendListItemInfoUpdateBindID == nil then
    return
  end
  local FriendUICommon = self:GetOtherSubModule("FriendUICommon")
  if nil ~= FriendUICommon and FriendUICommon.UnRegisterOnFriendListItemInfoUpdateDelegate then
    FriendUICommon:UnRegisterOnFriendListItemInfoUpdateDelegate(self.FriendListItemInfoUpdateBindID)
  end
  self.FriendListItemInfoUpdateBindID = nil
end

function c_UMG_Friend_List:OnFriendListItemInfoUpdate()
  local EntryIndex = self.EntryWidgetIndex
  local EntryWidget = self.WidgetBP
  if nil == EntryIndex or nil == EntryWidget then
    return
  end
  self:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
end

function c_UMG_Friend_List:BindPlayerHeadClick()
  self:UnBindPlayerHeadClick()
  local PlayerHead = self.WidgetBP and self.WidgetBP.PlayerHead
  if not PlayerHead then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:BindPlayerHeadClick] PlayerHead missing")
    return
  end
  local SourceType = self.FriendData and self.FriendData.SourceType
  local bIsBlacklist = "BlacklistList" == SourceType or "BlacklistPSList" == SourceType
  if PlayerHead.WBPSetDisableNotHit then
    PlayerHead:WBPSetDisableNotHit(bIsBlacklist)
  end
  if bIsBlacklist then
    return
  end
  if not PlayerHead.ButtonClickedEvent then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:BindPlayerHeadClick] PlayerHead.ButtonClickedEvent missing")
    return
  end
  self.PlayerHeadClickBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(PlayerHead.ButtonClickedEvent, self, self.OpenFriendListMenu)
end

function c_UMG_Friend_List:UnBindPlayerHeadClick()
  if self.PlayerHeadClickBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PlayerHeadClickBindID)
    self.PlayerHeadClickBindID = nil
  end
end

function c_UMG_Friend_List:BindFriendTitleClick()
  self:UnBindFriendTitleClick()
  local FriendTitle = self.WidgetBP and self.WidgetBP.FriendTitle
  if not FriendTitle or not FriendTitle.ButtonClickedEvent then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:BindFriendTitleClick] FriendTitle or ButtonClickedEvent missing")
    return
  end
  self.FriendTitleClickBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(FriendTitle.ButtonClickedEvent, self, self.OnFriendTitleClicked)
end

function c_UMG_Friend_List:UnBindFriendTitleClick()
  if self.FriendTitleClickBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FriendTitleClickBindID)
    self.FriendTitleClickBindID = nil
  end
end

function c_UMG_Friend_List:OnFriendTitleClicked()
  local TitleID = tonumber(self.FriendData and self.FriendData.Data and self.FriendData.Data.Profile and self.FriendData.Data.Profile.TitleID) or 0
  _SP.Logger.LogFormat("[c_UMG_Friend_List:OnFriendTitleClicked] UID=%s TitleID=%s", tostring(self:GetFriendUID()), tostring(TitleID))
  if TitleID <= 0 then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OnFriendTitleClicked] invalid TitleID=%s", tostring(TitleID))
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup then
    _SP.Logger.LogError("[c_UMG_Friend_List:OnFriendTitleClicked] Popup == nil")
    return
  end
  local args = {
    ItemListIds = {TitleID},
    CurClickIndex = 1
  }
  Popup:OnShowPropsTips(args)
end

function c_UMG_Friend_List:OpenFriendListMenu()
  local PlayerHead = self.WidgetBP and self.WidgetBP.PlayerHead
  local Anchor = PlayerHead and PlayerHead.Slot_Right
  local FilterCommon = self:GetOtherSubModule("FilterCommon")
  local CommonListMenuAction = FilterCommon and FilterCommon.SubModuleConfig and FilterCommon.SubModuleConfig.CommonListMenuAction
  if type(CommonListMenuAction) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OpenFriendListMenu] CommonListMenuAction missing")
    return
  end
  local SourceType = self.FriendData and self.FriendData.SourceType
  local OptionList
  if "FriendList" == SourceType or "ChatInitiateFriendList" == SourceType then
    OptionList = {
      CommonListMenuAction.Chat,
      CommonListMenuAction.ViewCard,
      CommonListMenuAction.EditRemark,
      CommonListMenuAction.AddBlacklist,
      CommonListMenuAction.Report
    }
    if self.bShowOnlineId and CommonListMenuAction.ViewPSCard ~= nil then
      OptionList[#OptionList + 1] = CommonListMenuAction.ViewPSCard
    end
    OptionList[#OptionList + 1] = CommonListMenuAction.RemoveFriend
  elseif "FriendPSList" == SourceType then
    OptionList = {
      CommonListMenuAction.ViewCard
    }
  elseif "FriendAddList" == SourceType or "FriendSearchResultList" == SourceType then
    OptionList = {
      CommonListMenuAction.ViewCard,
      CommonListMenuAction.AddBlacklist,
      CommonListMenuAction.Report
    }
  elseif "FriendApplyList" == SourceType then
    OptionList = {
      CommonListMenuAction.ViewCard,
      CommonListMenuAction.AddBlacklist,
      CommonListMenuAction.Report
    }
  elseif "BlacklistList" == SourceType or "BlacklistPSList" == SourceType then
    return
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OpenFriendListMenu] unknown SourceType=%s", tostring(SourceType))
    return
  end
  if "FriendList" ~= SourceType and "ChatInitiateFriendList" ~= SourceType and self.bShowOnlineId and CommonListMenuAction.ViewPSCard ~= nil then
    OptionList[#OptionList + 1] = CommonListMenuAction.ViewPSCard
  end
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if not (GFP and GFP.AddFloatingWindowToTarget) or not Anchor then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OpenFriendListMenu] GFP or anchor missing")
    return
  end
  self:SetParentListSelectedToSelf()
  self:CloseFriendListMenu()
  self.MenuGFP = GFP
  local CommonListSystem = FilterCommon and FilterCommon.GetSubModuleSystem and FilterCommon:GetSubModuleSystem("CommonList")
  if GFP.RegisterFloatingWindowCloseCallBack then
    self.MenuCloseBindID = GFP:RegisterFloatingWindowCloseCallBack(self, self.OnFriendListMenuClosed)
  end
  GFP:AddFloatingWindowToTarget(Anchor, 10004, {
    DisplayDirectionType = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.Right
  }, {
    OptionList = OptionList,
    OnOptionSelected = function(ConfigID)
      if ConfigID == CommonListMenuAction.Chat then
        if "FriendList" == SourceType or "ChatInitiateFriendList" == SourceType then
          self:RequestInitiateChatWithFriend()
        end
        return
      end
      if not CommonListSystem then
        return
      end
      if ConfigID == CommonListMenuAction.ViewCard then
        if CommonListSystem.OnViewCardSelected then
          local FriendData = self.FriendData
          CommonListSystem:OnViewCardSelected(FriendData and FriendData.Data, FriendData and FriendData.SourceType, FriendData and FriendData.SearchKeyword)
        end
      elseif ConfigID == CommonListMenuAction.ViewPSCard then
        if CommonListSystem.OnViewPSCardSelected then
          CommonListSystem:OnViewPSCardSelected(self.FriendData and self.FriendData.Data)
        end
      elseif ConfigID == CommonListMenuAction.EditRemark then
        if CommonListSystem.OnEditRemarkSelected then
          local ViewModel = not self.ViewModel and self.ParentSubModule and self.ParentSubModule.GetViewModel and self.ParentSubModule:GetViewModel()
          local ViewModelID = ViewModel and ViewModel.ViewModelID
          CommonListSystem:OnEditRemarkSelected(self.FriendData and self.FriendData.Data, ViewModelID)
        end
      elseif ConfigID == CommonListMenuAction.AddBlacklist then
        if CommonListSystem.OnAddBlacklistSelected then
          local FriendData = self.FriendData
          local AddChannel = CommonListSystem.GetFriendBlackAddChannel and CommonListSystem:GetFriendBlackAddChannel(FriendData and FriendData.SourceType) or nil
          CommonListSystem:OnAddBlacklistSelected(FriendData and FriendData.Data, AddChannel)
        end
      elseif ConfigID == CommonListMenuAction.RemoveFriend then
        if CommonListSystem.OnRemoveFriendSelected then
          CommonListSystem:OnRemoveFriendSelected(self.FriendData and self.FriendData.Data)
        end
      elseif ConfigID == CommonListMenuAction.Report and CommonListSystem.OnReportPopupSelected then
        local ViewModel = not self.ViewModel and self.ParentSubModule and self.ParentSubModule.GetViewModel and self.ParentSubModule:GetViewModel()
        local ViewModelID = ViewModel and ViewModel.ViewModelID
        CommonListSystem:OnReportPopupSelected(self.FriendData and self.FriendData.Data, ViewModelID)
      end
    end
  })
end

function c_UMG_Friend_List:RequestHandleFriendApply(bAccept)
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "FriendApplyList" ~= SourceType then
    return
  end
  local FriendUID = self:GetFriendUID()
  local Socialization = self:GetOtherSubModule("Socialization")
  if not (nil ~= FriendUID and Socialization) or not Socialization.Request_HandleFriendApply then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RequestHandleFriendApply] Socialization or FriendUID missing")
    return
  end
  self:MarkFriendApplyRedDotRead(FriendUID)
  _SP.Logger.LogFormat("[c_UMG_Friend_List:RequestHandleFriendApply] UID=%s bAccept=%s", tostring(FriendUID), tostring(true == bAccept))
  Socialization:Request_HandleFriendApply({FriendUID}, true == bAccept)
end

function c_UMG_Friend_List:CloseFriendListMenu()
  local GFP = self.MenuGFP
  if GFP and GFP.CloseFloatingWindow then
    GFP:CloseFloatingWindow()
  end
  self:ClearFriendListMenuCloseCallback()
  self.MenuGFP = nil
end

function c_UMG_Friend_List:ClearFriendListMenuCloseCallback()
  if self.MenuCloseBindID and self.MenuGFP and self.MenuGFP.UnRegisterFloatingWindowCloseCallBack then
    self.MenuGFP:UnRegisterFloatingWindowCloseCallBack(self.MenuCloseBindID)
  end
  self.MenuCloseBindID = nil
end

function c_UMG_Friend_List:OnFriendListMenuClosed()
  self:ClearFriendListMenuCloseCallback()
  self.MenuGFP = nil
end

function c_UMG_Friend_List:ClearApplyFriendResultDelegate()
  if self.ApplyFriendResultBindID == nil then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  if Socialization and Socialization.UnRegisterOnApplyFriendResultDelegate then
    Socialization:UnRegisterOnApplyFriendResultDelegate(self.ApplyFriendResultBindID)
  end
  self.ApplyFriendResultBindID = nil
end

function c_UMG_Friend_List:OnApplyFriendResult(UID, bSuccess)
  if UID ~= self:GetFriendUID() then
    return
  end
  self:ClearApplyFriendResultDelegate()
  if bSuccess then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup and Popup.ShowToastWidgetByID then
      Popup:ShowToastWidgetByID(1011200110)
    else
      _SP.Logger.LogWarn("[c_UMG_Friend_List:OnApplyFriendResult] ShowToastWidgetByID missing")
    end
  end
  self:UpdateFriendAddSwitcherState()
end

function c_UMG_Friend_List:ClearHandleFriendApplyResultDelegate()
  if self.HandleFriendApplyResultBindID == nil then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  if Socialization and Socialization.UnRegisterOnHandleFriendApplyResultDelegate then
    Socialization:UnRegisterOnHandleFriendApplyResultDelegate(self.HandleFriendApplyResultBindID)
  end
  self.HandleFriendApplyResultBindID = nil
end

function c_UMG_Friend_List:OnHandleFriendApplyResult(UIDList, bAccept, bSuccess)
  if not bAccept then
    return
  end
  local FriendUID = self:GetFriendUID()
  if nil == FriendUID then
    return
  end
  local bMatched = false
  if type(UIDList) == "table" then
    for _, UID in ipairs(UIDList) do
      if UID == FriendUID then
        bMatched = true
        break
      end
    end
  end
  if not bMatched then
    return
  end
  self:ClearHandleFriendApplyResultDelegate()
  if not bSuccess then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if Popup and Popup.ShowToastWidgetByID then
    local Profile = self.FriendData and self.FriendData.Data and self.FriendData.Data.Profile
    local PlayerName = tostring(Profile and Profile.Name or "")
    Popup:ShowToastWidgetByID(1011200111, nil, PlayerName)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OnHandleFriendApplyResult] ShowToastWidgetByID missing")
  end
end

function c_UMG_Friend_List:BindEvent_Btn_Remove_ButtonClickedEvent()
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "BlacklistList" ~= SourceType then
    return
  end
  local FriendUID = self:GetFriendUID()
  local Socialization = self:GetOtherSubModule("Socialization")
  if not (nil ~= FriendUID and Socialization) or not Socialization.Request_RemoveFromBlacklist then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:BindEvent_Btn_Remove_ButtonClickedEvent] Socialization or FriendUID missing")
    return
  end
  _SP.Logger.LogFormat("[c_UMG_Friend_List:BindEvent_Btn_Remove_ButtonClickedEvent] Request_RemoveFromBlacklist UID=%s", tostring(FriendUID))
  Socialization:Request_RemoveFromBlacklist(FriendUID)
end

function c_UMG_Friend_List:BindEvent_Btn_AddFriend_ButtonClickedEvent()
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "FriendAddList" ~= SourceType and "FriendSearchResultList" ~= SourceType then
    return
  end
  local FriendUID = self:GetFriendUID()
  local Socialization = self:GetOtherSubModule("Socialization")
  if not (nil ~= FriendUID and Socialization) or not Socialization.Request_ApplyFriend then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:BindEvent_Btn_AddFriend_ButtonClickedEvent] Socialization or FriendUID missing")
    return
  end
  if nil ~= Socialization.CanAddFriend and not Socialization:CanAddFriend() then
    local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
    Socialization:ShowSystemFunctionDisableToast(SystemFunctionType.AddFriend)
    return
  end
  if "FriendSearchResultList" == SourceType then
    local LocalPlayerUID = nil ~= Socialization.GetPlayerUID and Socialization:GetPlayerUID() or nil
    if nil ~= LocalPlayerUID and FriendUID ~= LocalPlayerUID then
      local ParentController = self:GetParentController()
      local FriendSearchUI = ParentController and ParentController.FriendSearchUI
      if FriendSearchUI and FriendSearchUI.TrackDataReport_Friend_FriendApplySend then
        FriendSearchUI:TrackDataReport_Friend_FriendApplySend(FriendUID, self.FriendData and self.FriendData.SearchKeyword)
      end
    end
  end
  self:ClearApplyFriendResultDelegate()
  if Socialization.RegisterOnApplyFriendResultDelegate then
    self.ApplyFriendResultBindID = Socialization:RegisterOnApplyFriendResultDelegate(self, self.OnApplyFriendResult)
  end
  _SP.Logger.LogFormat("[c_UMG_Friend_List:BindEvent_Btn_AddFriend_ButtonClickedEvent] Request_ApplyFriend UID=%s", tostring(FriendUID))
  Socialization:Request_ApplyFriend(FriendUID)
end

function c_UMG_Friend_List:BindEvent_Btn_Cancel_ButtonClickedEvent()
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "FriendApplyList" ~= SourceType then
    return
  end
  self:RequestHandleFriendApply(false)
end

function c_UMG_Friend_List:BindEvent_Btn_Accept_ButtonClickedEvent()
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "FriendApplyList" ~= SourceType then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  self:ClearHandleFriendApplyResultDelegate()
  if Socialization and Socialization.RegisterOnHandleFriendApplyResultDelegate then
    self.HandleFriendApplyResultBindID = Socialization:RegisterOnHandleFriendApplyResultDelegate(self, self.OnHandleFriendApplyResult)
  end
  self:RequestHandleFriendApply(true)
end

function c_UMG_Friend_List:ClearCreateConversationResultDelegate()
  if self.CreateConversationResultBindID == nil then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  if Socialization and Socialization.UnRegisterOnChatCreateConversationResultDelegate then
    Socialization:UnRegisterOnChatCreateConversationResultDelegate(self.CreateConversationResultBindID)
  end
  self.CreateConversationResultBindID = nil
end

function c_UMG_Friend_List:OpenChatUIWithPeer(PeerRoleID)
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "ChatInitiateFriendList" == SourceType then
    local ChatUIModule = self:GetOtherSubModule("ChatUI")
    local ChatMainUI = ChatUIModule and ChatUIModule.GetSubModuleSystem and ChatUIModule:GetSubModuleSystem("ChatMainUI")
    local ChatInitiateUI = ChatUIModule and ChatUIModule.GetSubModuleSystem and ChatUIModule:GetSubModuleSystem("ChatInitiateUI")
    if ChatMainUI and ChatMainUI.SetRestoreSelectedPeerRoleID then
      ChatMainUI:SetRestoreSelectedPeerRoleID(PeerRoleID)
    else
      _SP.Logger.LogWarn("[c_UMG_Friend_List:OpenChatUIWithPeer] ChatMainUI.SetRestoreSelectedPeerRoleID missing")
    end
    if ChatInitiateUI and ChatInitiateUI.TryExitSystem then
      ChatInitiateUI:TryExitSystem()
    else
      _SP.Logger.LogWarn("[c_UMG_Friend_List:OpenChatUIWithPeer] ChatInitiateUI.TryExitSystem missing")
    end
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("ChatUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ChatUI", {SelectedPeerRoleID = PeerRoleID}, false)
end

function c_UMG_Friend_List:OnCreateConversationResult(Result, PeerRoleID, ConversationData)
  self:ClearCreateConversationResultDelegate()
  local FriendUID = tonumber(self:GetFriendUID())
  local ResultPeerRoleID = tonumber(PeerRoleID)
  if nil == FriendUID or ResultPeerRoleID ~= FriendUID then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  local bSuccess = 0 == tonumber(Result)
  local bAlreadyInList = nil ~= ConversationData or nil ~= Socialization and nil ~= Socialization.GetChatConversationData and nil ~= Socialization:GetChatConversationData(FriendUID)
  if not bSuccess and not bAlreadyInList then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:OnCreateConversationResult] failed, Result=%s PeerRoleID=%s", tostring(Result), tostring(FriendUID))
    return
  end
  self:OpenChatUIWithPeer(FriendUID)
end

function c_UMG_Friend_List:RequestInitiateChatWithFriend()
  local PeerRoleID = tonumber(self:GetFriendUID())
  if nil == PeerRoleID or PeerRoleID <= 0 then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RequestInitiateChatWithFriend] invalid FriendUID=%s", tostring(self:GetFriendUID()))
    return
  end
  PeerRoleID = math.floor(PeerRoleID)
  local Socialization = self:GetOtherSubModule("Socialization")
  if nil == Socialization then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RequestInitiateChatWithFriend] Socialization missing")
    return
  end
  if nil ~= Socialization.CanSendChat and not Socialization:CanSendChat() then
    local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
    Socialization:ShowSystemFunctionDisableToast(SystemFunctionType.ChatInitiateUI)
    return
  end
  if Socialization.GetChatConversationData and nil ~= Socialization:GetChatConversationData(PeerRoleID) then
    self:OpenChatUIWithPeer(PeerRoleID)
    return
  end
  if nil == Socialization.Request_CreateChatConversation then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RequestInitiateChatWithFriend] Request_CreateChatConversation missing")
    return
  end
  self:ClearCreateConversationResultDelegate()
  if Socialization.RegisterOnChatCreateConversationResultDelegate then
    self.CreateConversationResultBindID = Socialization:RegisterOnChatCreateConversationResultDelegate(self, self.OnCreateConversationResult)
  end
  local bAccepted = Socialization:Request_CreateChatConversation(PeerRoleID)
  if not bAccepted then
    _SP.Logger.LogWarn("[c_UMG_Friend_List:RequestInitiateChatWithFriend] Request_CreateChatConversation rejected, PeerRoleID=%s", tostring(PeerRoleID))
    self:ClearCreateConversationResultDelegate()
  end
end

function c_UMG_Friend_List:BindEvent_Btn_Chat_ButtonClickedEvent()
  local SourceType = self.FriendData and self.FriendData.SourceType
  if "FriendList" ~= SourceType and "ChatInitiateFriendList" ~= SourceType then
    return
  end
  self:SetParentListSelectedToSelf()
  _SP.Logger.LogFormat("[c_UMG_Friend_List:BindEvent_Btn_Chat_ButtonClickedEvent] SourceType=%s UID=%s", tostring(SourceType), tostring(self:GetFriendUID()))
  self:RequestInitiateChatWithFriend()
end

function c_UMG_Friend_List:SetParentListSelectedToSelf()
  local List = self:GetParentList()
  local EntryIndex = self.EntryWidgetIndex
  if List and List.BP_SetSelectedItem and nil ~= EntryIndex then
    List:BP_SetSelectedItem(EntryIndex)
  end
end

return c_UMG_Friend_List
