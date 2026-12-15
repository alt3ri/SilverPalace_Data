local c_UMG_Profile_EditPreview = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DISPLAY_CHARACTER_SLOT_COUNT = 3

function c_UMG_Profile_EditPreview:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PreviewList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PreviewList_WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_Overlay_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_Platform_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_OnlineId_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_OnlineState_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PreviewList_Text_Signature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_Text_Signature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PreviewList_FriendTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_FriendTitle_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PreviewList_Text_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerInfo_PersonalSignature_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerInfo_WidgetSwitcher_BtnState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerInfo_PlayerInformation_Btn_More_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PlayerInfo_PlayerInformation_PlayerUID_Img_Copy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UtilFuncs = self:GetSubModuleSystem("UtilFuncs")
  self.PreviewUI = self:GetSubModuleSystem("PreviewUI")
  self.GetMethodLuaObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GetMethod)
  if not self.GetMethodLuaObject then
    _SP.Logger.LogWarn("c_UMG_Profile_EditPreview:GetMethodLuaObject is nil")
  end
end

function c_UMG_Profile_EditPreview:OnUnInitialize()
  self:CleanupPreviewState()
end

function c_UMG_Profile_EditPreview:OnShow()
  self:SetWidgetLuaBindingValue("PlayerInfo_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:SetWidgetLuaBindingValue("PreviewList_Visibility", UE.ESlateVisibility.HitTestInvisible)
  if self.PreviewUI == nil then
    _SP.Logger.LogWarn("c_UMG_Profile_EditPreview:OnShow PreviewUI == nil")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader("ProfileEditPreview")
  self:SetWidgetLuaBindingValue("Text_Time_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:BindDisplayCharacterList()
  self:RefreshLeftPreview()
  self:RefreshPreviewTitle()
  self:InitPlayerOverview()
  self:RefreshPlayerOverview()
  self:RefreshBottomPreviewList()
  self:RefreshCharacterEntryList()
end

function c_UMG_Profile_EditPreview:OnHidden()
  self:CleanupPreviewState()
end

function c_UMG_Profile_EditPreview:CleanupPreviewState()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:Destroy()
    self.PlayerInfoLogic = nil
  end
  self:ReleaseIconLoader()
  self.PreviewListDecorationBgWidget = nil
  self:UnBindDisplayCharacterList()
end

function c_UMG_Profile_EditPreview:ReleaseIconLoader()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Profile_EditPreview:BindDisplayCharacterList()
  local List = self.WidgetBP.PreviewList.UniFallView_Item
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

function c_UMG_Profile_EditPreview:UnBindDisplayCharacterList()
  if self.DisplayCharacterInitBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DisplayCharacterInitBindID)
    self.DisplayCharacterInitBindID = nil
  end
  if self.DisplayCharacterReleaseBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DisplayCharacterReleaseBindID)
    self.DisplayCharacterReleaseBindID = nil
  end
end

function c_UMG_Profile_EditPreview:RefreshLeftPreview(Row)
  if nil == Row then
    Row = self.PreviewUI:GetPreviewElementRow()
  end
  if nil == Row then
    return
  end
  local TabConfig = self.PreviewUI:GetPreviewTabConfig()
  if nil ~= self.WidgetBP.WidgetSwitcher_State then
    self.WidgetBP.WidgetSwitcher_State:SetActiveWidgetIndex(TabConfig and TabConfig.SwitcherIndex or 0)
  end
  local TabKey = self.PreviewUI:GetTabKey()
  local PlayerHead = self.WidgetBP and self.WidgetBP.PlayerHead
  if "HeadIcon" == TabKey then
    self.UtilFuncs:SetHeadIcon(self.IconLoader, self, Row, PlayerHead)
  elseif "HeadFrame" == TabKey then
    self.UtilFuncs:SetHeadFrame(self.IconLoader, self, Row, PlayerHead)
  elseif "Title" == TabKey then
    local PlayerTitle = self.WidgetBP and self.WidgetBP.PlayerTitle
    self.UtilFuncs:SetTitle(self.IconLoader, self, Row, PlayerTitle)
  elseif "Decoration" == TabKey then
    self.UtilFuncs:SetDecoration(self.IconLoader, self, Row, self.WidgetBP)
  end
  self:SetCurReviewContent(Row)
  self:RefreshItemName(Row)
end

function c_UMG_Profile_EditPreview:RefreshItemName(Row)
  local ItemUIInfo
  if nil ~= Row and type(Row.ID) == "number" and Row.ID > 0 then
    ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, Row.ID)
  end
  if nil ~= ItemUIInfo and nil ~= ItemUIInfo.Name then
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", ItemUIInfo.Name)
  else
    self:SetWidgetLuaBindingValue("Text_Name_Text", "")
  end
end

function c_UMG_Profile_EditPreview:RefreshPreviewTitle()
  if self.PreviewUI == nil then
    return
  end
  local TabKey = self.PreviewUI:GetTabKey()
  local TitleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.EditPreviewTitleText
  local textID
  if "Title" == TabKey then
    textID = TitleConfig and TitleConfig.Title or nil
  elseif "Decoration" == TabKey then
    textID = TitleConfig and TitleConfig.Decoration or nil
  end
  if nil ~= textID then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Label_Text_Title_Text", textID)
  end
end

function c_UMG_Profile_EditPreview:SetCurReviewContent(Row)
  self.UtilFuncs:SetCurReviewContent(self, Row, false, "BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent")
  local GetMethodLuaObject = self.GetMethodLuaObject
  local IsExistMethod = nil ~= GetMethodLuaObject and GetMethodLuaObject:IsExistMethod() or false
  self:SetWidgetLuaBindingValue("GetMethod_Visibility", IsExistMethod and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local NavigationContextID = IsExistMethod and 0 or 1
  if self.CurNavigationContextID ~= NavigationContextID then
    self.CurNavigationContextID = NavigationContextID
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, NavigationContextID, false)
  end
end

function c_UMG_Profile_EditPreview:InitPlayerOverview()
  local PlayerInfoWidget = self.WidgetBP.PlayerInfo
  if nil == PlayerInfoWidget then
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:InitPlayerOverview] PlayerOverview.PlayerInfo missing")
    return
  end
  if nil == self.PlayerInfoLogic then
    self.PlayerInfoLogic = _SP.MakeClass("Module/CommonSubModule/SubModule_Profile/Controller/lt_CSM_P_PlayerInfo"):New()
    self.PlayerInfoLogic.HideFunctionButtons = true
    self.PlayerInfoLogic:InitPlayerInfo(PlayerInfoWidget, self)
  end
  local ProfileData = nil ~= self.PreviewUI and self.PreviewUI:GetProfileData() or nil
  if nil ~= ProfileData then
    self.PlayerInfoLogic:RefreshPlayerInfo(ProfileData)
    self.PlayerInfoLogic:InitDecorationHUDImg(ProfileData, self.WidgetBP.PlayerbBg)
  end
  self:SetWidgetLuaBindingValue("PlayerInfo_WidgetSwitcher_BtnState_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("PlayerInfo_PlayerInformation_Btn_More_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("PlayerInfo_PersonalSignature_Img_Icon_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("PlayerInfo_PlayerInformation_PlayerUID_Img_Copy_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Profile_EditPreview:RefreshPlayerOverview()
  self:SetWidgetLuaBindingValue("PlayerInfo_PersonalSignature_Img_Icon_Visibility", UE.ESlateVisibility.Collapsed)
  local Row = self.PreviewUI:GetPreviewElementRow()
  local TabKey = self.PreviewUI:GetTabKey()
  if "HeadIcon" == TabKey then
    self:SetPlayerOverviewHeadIcon(Row)
  elseif "HeadFrame" == TabKey then
    self:SetPlayerOverviewHeadFrame(Row)
  elseif "Title" == TabKey then
    self:SetPlayerOverviewTitle(Row)
  elseif "Decoration" == TabKey then
    self:SetPlayerOverviewBackground(Row)
  end
end

function c_UMG_Profile_EditPreview:SetPlayerOverviewHeadIcon(Row)
  if nil == Row then
    return
  end
  local PlayerHead = self.WidgetBP.PlayerInfo.PlayerInformation.PlayerHead
  self.UtilFuncs:SetHeadIcon(self.IconLoader, self, Row, PlayerHead)
end

function c_UMG_Profile_EditPreview:SetPlayerOverviewHeadFrame(Row)
  if nil == Row then
    return
  end
  local PlayerHead = self.WidgetBP.PlayerInfo.PlayerInformation.PlayerHead
  self.UtilFuncs:SetHeadFrame(self.IconLoader, self, Row, PlayerHead)
end

function c_UMG_Profile_EditPreview:SetPlayerOverviewTitle(Row)
  local PlayerTitle = self.WidgetBP.PlayerInfo.PlayerInformation.PlayerTitle
  if nil == PlayerTitle then
    return
  end
  PlayerTitle:SetVisibility(nil ~= Row and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if nil ~= Row then
    self.UtilFuncs:SetTitle(self.IconLoader, self, Row, PlayerTitle)
  end
end

function c_UMG_Profile_EditPreview:SetPlayerOverviewBackground(Row)
  if nil == Row then
    return
  end
  self.UtilFuncs:InitDecorationHUDImg(self.IconLoader, self, Row, self.WidgetBP.PlayerbBg)
end

function c_UMG_Profile_EditPreview:RefreshBottomPreviewList()
  if self.PreviewUI == nil then
    return
  end
  local Profile = self.PreviewUI:GetProfileData()
  if nil == Profile then
    return
  end
  local PreviewList = self.WidgetBP and self.WidgetBP.PreviewList
  if nil == PreviewList then
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:RefreshBottomPreviewList] PreviewList missing")
    return
  end
  self:SetWidgetLuaBindingValue("PreviewList_Text_PlayerName_Text", Profile:GetNameWithCode())
  local Introduction = Profile.Introduction
  if nil == Introduction or "" == Introduction then
    self:SetWidgetLuaBindingLocalizedText("PreviewList_Text_Signature_Text", 1011200057)
  else
    self:SetWidgetLuaBindingValue("PreviewList_Text_Signature_Text", tostring(Introduction))
  end
  self:SetWidgetLuaBindingValue("PreviewList_Text_Signature_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:FormatPreviewListHead(Profile)
  self:FormatPreviewListTitle(Profile)
  self:FormatPreviewListDecoration(Profile)
  self:FormatPreviewListOnlineState()
  self:FormatPreviewListPlatformInfo()
  self.DisplayCharacterList = Profile.DisplayCharacterList or {}
  self:SetWidgetLuaBindingValue("PreviewList_Overlay_Item_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("PreviewList_WidgetSwitcher_State_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Profile_EditPreview:FormatPreviewListHead(Profile)
  local PlayerHead = self.WidgetBP.PreviewList.PlayerHead
  if nil == PlayerHead then
    return
  end
  local HeadIconRow = self.UtilFuncs:GetHeadTableRowByID(Profile.HeadIconID)
  if nil ~= HeadIconRow then
    self.UtilFuncs:SetHeadIcon(self.IconLoader, self, HeadIconRow, PlayerHead)
  end
  local HeadFrameRow = self.UtilFuncs:GetHeadFrameTableRowByID(Profile.HeadFrameID)
  if nil ~= HeadFrameRow then
    self.UtilFuncs:SetHeadFrame(self.IconLoader, self, HeadFrameRow, PlayerHead)
  end
  if PlayerHead.Text_Level and PlayerHead.Text_Level.SetText then
    PlayerHead.Text_Level:SetText(tostring(Profile.Level))
  end
end

function c_UMG_Profile_EditPreview:FormatPreviewListTitle(Profile)
  local FriendTitle = self.WidgetBP.PreviewList.FriendTitle
  if nil == FriendTitle then
    return
  end
  local TitleRow = self.UtilFuncs:GetTitleTableRowByID(Profile.TitleID)
  if nil == TitleRow then
    self:SetWidgetLuaBindingValue("PreviewList_FriendTitle_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("PreviewList_FriendTitle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if nil ~= TitleRow.Text then
    self:SetWidgetLuaBindingLocalizedText("PreviewList_FriendTitle_Text_Title_Text", TitleRow.Text)
  else
    self:SetWidgetLuaBindingValue("PreviewList_FriendTitle_Text_Title_Text", "")
  end
  self.UtilFuncs:SetTitleBg(self.IconLoader, self, TitleRow, FriendTitle)
end

function c_UMG_Profile_EditPreview:FormatPreviewListOnlineState()
  local PreviewList = self.WidgetBP and self.WidgetBP.PreviewList
  local OnlineWidget = PreviewList and PreviewList.OnlineState
  if nil == OnlineWidget then
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:FormatPreviewListOnlineState] OnlineState missing")
    return
  end
  local ImgColor = OnlineWidget.ImgColor
  local Color = nil ~= ImgColor and ImgColor[1] or nil
  if nil ~= Color and nil ~= OnlineWidget.Img_Online then
    OnlineWidget.Img_Online:SetColorAndOpacity(Color)
  else
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:FormatPreviewListOnlineState] ImgColor missing")
  end
  self:SetWidgetLuaBindingLocalizedText("PreviewList_OnlineState_Text_Online_Text", 1011200060)
end

function c_UMG_Profile_EditPreview:FormatPreviewListPlatformInfo()
  self:SetWidgetLuaBindingValue("PreviewList_OnlineId_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("PreviewList_Platform_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Profile_EditPreview:FormatPreviewListDecoration(Profile)
  local PreviewList = self.WidgetBP and self.WidgetBP.PreviewList
  local BgSlot = PreviewList and PreviewList.SPNamedSlot_Bg
  local BgWidget = BgSlot and BgSlot.GetActiveChildWidget and BgSlot:GetActiveChildWidget()
  if nil == BgWidget then
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:FormatPreviewListDecoration] active BgWidget missing")
    return
  end
  self.PreviewListDecorationBgWidget = BgWidget
  local DecorationRow
  if nil ~= self.PreviewUI and self.PreviewUI:GetTabKey() == "Decoration" then
    DecorationRow = self.PreviewUI:GetPreviewElementRow()
  end
  if nil == DecorationRow then
    local DecorationID = nil ~= Profile and tonumber(Profile.DecorationID) or 0
    if DecorationID <= 0 then
      return
    end
    DecorationRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ProfileDecorationTable, DecorationID)
  end
  if nil == DecorationRow then
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:FormatPreviewListDecoration] Decoration row missing, ID=%s", tostring(Profile and Profile.DecorationID or DecorationRow and DecorationRow.ID))
    return
  end
  local IconLoader = self.IconLoader
  if nil == IconLoader then
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:FormatPreviewListDecoration] IconLoader missing")
    return
  end
  local StrapPath = DecorationRow.StrapPath
  if type(StrapPath) == "string" and "" ~= StrapPath then
    IconLoader:LoadIcon(StrapPath, self, self.OnPreviewListDecorationTextureLoaded, "Img_Bg")
  else
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:FormatPreviewListDecoration] StrapPath missing, ID=%s", tostring(DecorationRow.ID))
  end
  local DecalPath = DecorationRow.DecalPath
  if type(DecalPath) == "string" and "" ~= DecalPath then
    IconLoader:LoadIcon(DecalPath, self, self.OnPreviewListDecorationTextureLoaded, "Img_BgMask")
  else
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:FormatPreviewListDecoration] DecalPath missing, ID=%s", tostring(DecorationRow.ID))
  end
end

function c_UMG_Profile_EditPreview:OnPreviewListDecorationTextureLoaded(Texture, ImgName)
  if nil == Texture or type(ImgName) ~= "string" then
    return
  end
  local BgWidget = self.PreviewListDecorationBgWidget
  local Image = BgWidget and BgWidget[ImgName]
  if nil == Image then
    return
  end
  local PreviewList = self.WidgetBP and self.WidgetBP.PreviewList
  local BgSlot = PreviewList and PreviewList.SPNamedSlot_Bg
  local ActiveTag = BgSlot and BgSlot.GetActiveTag and BgSlot:GetActiveTag()
  if "PopupBg" == ActiveTag and "Img_Bg" == ImgName then
    self:SetPreviewListDecorationMaterialTexture(Image, Texture)
  elseif Image.SetBrushFromTexture then
    Image:SetBrushFromTexture(Texture)
  end
  if Image.SetVisibility then
    Image:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Profile_EditPreview:SetPreviewListDecorationMaterialTexture(Image, Texture)
  if nil == Image or nil == Texture or nil == Image.GetDynamicMaterial then
    return
  end
  local Material = Image:GetDynamicMaterial()
  if Material then
    Material:SetTextureParameterValue("BaseColorTexture", Texture)
  end
end

function c_UMG_Profile_EditPreview:RefreshCharacterEntryList()
  local List = self.WidgetBP.PreviewList.UniFallView_Item
  if nil == List then
    return
  end
  if List.BP_SetListItems then
    List:BP_SetListItems(DISPLAY_CHARACTER_SLOT_COUNT)
  end
end

function c_UMG_Profile_EditPreview:OnDisplayCharacterEntryInitialized(_, Index, Widget)
  if nil == Widget then
    return
  end
  local EntryIndex = (Index or 0) + 1
  local DisplayCharacter = self.DisplayCharacterList and self.DisplayCharacterList[EntryIndex]
  local CharacterID = DisplayCharacter and DisplayCharacter:GetCharacterID() or 0
  local CharacterLevel = DisplayCharacter and DisplayCharacter:GetLevel() or 0
  local RareType = DisplayCharacter and DisplayCharacter.CharacterData and DisplayCharacter.CharacterData.Rare_Type
  if CharacterID <= 0 then
    if Widget.WidgetSwitcher_State and Widget.WidgetSwitcher_State.SetActiveWidgetIndex then
      Widget.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    end
    return
  end
  if Widget.WidgetSwitcher_State and Widget.WidgetSwitcher_State.SetActiveWidgetIndex then
    Widget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
  end
  if Widget.Txt_Num and Widget.Txt_Num.SetText then
    Widget.Txt_Num:SetText(tostring(CharacterLevel))
  end
  local IconLoader = self.IconLoader
  if nil == IconLoader then
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:OnDisplayCharacterEntryInitialized] IconLoader missing")
    return
  end
  local CardIconPath = DisplayCharacter.CharacterData and DisplayCharacter.CharacterData:GetCardIcon() or nil
  if type(CardIconPath) == "string" and "" ~= CardIconPath then
    IconLoader:LoadIcon(CardIconPath, self, self.OnDisplayCharacterTextureLoaded, EntryIndex, "Img_Item")
  else
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:OnDisplayCharacterEntryInitialized] CardIcon missing, CharacterID=%s", tostring(CharacterID))
  end
  local QualityPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, tonumber(RareType))
  if type(QualityPath) == "string" and "" ~= QualityPath then
    IconLoader:LoadIcon(QualityPath, self, self.OnDisplayCharacterTextureLoaded, EntryIndex, "Img_Bg_Quality")
  else
    _SP.Logger.LogWarn("[c_UMG_Profile_EditPreview:OnDisplayCharacterEntryInitialized] QualityBg missing, RareType=%s CharacterID=%s", tostring(RareType), tostring(CharacterID))
  end
end

function c_UMG_Profile_EditPreview:OnDisplayCharacterEntryReleased(_, Index, _)
end

function c_UMG_Profile_EditPreview:OnDisplayCharacterTextureLoaded(Texture, EntryIndex, ImgName)
  if nil == Texture or type(ImgName) ~= "string" then
    return
  end
  local List = self.WidgetBP and self.WidgetBP.PreviewList and self.WidgetBP.PreviewList.UniFallView_Item
  local EntryWidget = List and List.GetEntryWidgetFromItem and List:GetEntryWidgetFromItem(EntryIndex - 1)
  local Image = EntryWidget and EntryWidget[ImgName]
  if Image and Image.SetBrushFromTexture then
    Image:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Profile_EditPreview:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local PreviewUI = self:GetSubModuleSystem("PreviewUI")
  if nil ~= PreviewUI then
    PreviewUI:TryExitSystem()
  end
end

function c_UMG_Profile_EditPreview:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

return c_UMG_Profile_EditPreview
