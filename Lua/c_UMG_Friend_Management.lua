local c_UMG_Friend_Management = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DEFAULT_FRIEND_LIMIT = 50
local FRIEND_LIST_ICON_PATH = "/Game/UI/Common/Atlas/Icon/Title/icon_title_friendlist.icon_title_friendlist"
local ADD_FRIEND_ICON_PATH = "/Game/UI/Common/Atlas/Icon/Title/icon_title_stranger.icon_title_stranger"
local BTN_REPLACE_TEXT_LOC_ID = 1011200022
local REPLACE_COOLDOWN_REFRESH_INTERVAL = 1
local REPLACE_COOLDOWN_TIME_TEMPLATE_COUNT = 4
local APPLY_POPUP_WIDGET_NAME = "UMG_Friend_ApplyPopup"
local BLACKLIST_WIDGET_NAME = "UMG_Friend_Blacklist"

function c_UMG_Friend_Management:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Friend_AddSearch_Text_Search_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Friend_AddSearch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Friend_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_Friend_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_Search_Text_Search_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_Search_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Filter_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Blacklist_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Blacklist_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Apply_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Replace_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Friend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Friend_AddSearch_Key_Close_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_Paste_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_Search_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Blacklist_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Apply_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Replace_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_AddSearch_Key_View_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_Search_Horizontal_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Full_Tag_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Full_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_ApplyBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.FriendUI = self.ParentSubModule:GetSubModuleSystem("FriendUI")
  self.FriendRecommendedUI = self.ParentSubModule:GetSubModuleSystem("FriendRecommendedUI")
  self.FriendUICommon = self:GetOtherSubModule("FriendUICommon")
  self.Socialization = self:GetOtherSubModule("Socialization")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.ApplyRedDotRegisterID = nil
  self.ReceivedFriendApplyListChangedBindID = nil
  self.bFriendApplyListDataReady = false
  self.SelectedSortID = 1
  self.SortOrder = 2
  self.DisplayFriendList = {}
  self.DisplayFriendAddList = {}
  self.SearchKeyword = ""
  self.FriendListChangedBindID = nil
  self.RecommendedFriendListChangedBindID = nil
  self.PSFriendListChangedBindID = nil
  self.PSFriendListScrolledBindID = nil
  self.bHasNextPSFriendPage = false
  self.bSuppressSearchRefresh = false
  self.ReplaceCooldownTimer = nil
  self.ReplaceCooldownTickHandle = nil
  self.OpenedApplyUIControllerID = nil
  self.OpenedBlacklistControllerID = nil
  self.bNeedRestoreApplyUI = false
  self.bNeedRestoreBlacklistUI = false
  self.bPendingFriendListRefresh = false
  self.DisplayPSFriendList = {}
  self.WidgetOpenedListenHandle = nil
  self.WidgetClosedListenHandle = nil
  self:UpdateFriendSearchCloseBtnVisibility("")
  self:UpdateFriendAddSearchSwitcherState("")
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Friend_Management:OnUnInitialize()
  self:UnRegisterApplyRedDotWidget()
  self:UnBindReceivedFriendApplyListChangedDelegate()
  self:StopReplaceCooldownRefresh()
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self:UnBindDelegates()
  self:ClearDisplayList()
  self.SelectedSortID = nil
  self.SortOrder = nil
  self.SearchKeyword = nil
  self.bSuppressSearchRefresh = nil
  self.bHasNextPSFriendPage = nil
  self.FriendUI = nil
  self.FriendRecommendedUI = nil
  self.FriendUICommon = nil
  self.Socialization = nil
  self.RedDotUIModule = nil
  self.bFriendApplyListDataReady = nil
end

function c_UMG_Friend_Management:OnShow()
  self.bClearedDisplayOnHidden = nil
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:RegisterMainFrameContent(self)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Blacklist, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Apply, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Replace, 1, false)
  self:SetWidgetLuaBindingLocalizedText("Btn_Blacklist_Key_Console_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Apply_Text_Info_Text", 1011200027)
  self:SetWidgetLuaBindingLocalizedText("Btn_Apply_Key_Console_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("Btn_Replace_Text_Info_Text", BTN_REPLACE_TEXT_LOC_ID)
  self:SetWidgetLuaBindingLocalizedText("Btn_Replace_Key_Console_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_Search_Text_Search_HintText", 1011200023)
  self:BindReceivedFriendApplyListChangedDelegate()
  self:RequestFriendApplyListIfNeeded()
  self:RefreshApplyRedDotWidget()
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Text_Search_HintText", 1011200021)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Key_View_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Key_Close_Txt_Key_Text", 1000001029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Key_Paste_Txt_Key_Text", 1000001029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Friend_AddSearch_Key_Search_Txt_Key_Text", 1000001003)
  self:BindDelegates()
  self:RefreshForCurrentTab()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
  local TabSwitchParams = MainFrameModule and MainFrameModule.GetPendingTabSwitchParams and MainFrameModule:GetPendingTabSwitchParams()
  if type(TabSwitchParams) == "table" then
    if TabSwitchParams.bOpenApplyUI then
      self:BindEvent_Btn_Apply_ButtonClickedEvent()
    elseif TabSwitchParams.bOpenBlacklistUI then
      self:BindEvent_Btn_Blacklist_ButtonClickedEvent()
    end
  end
end

function c_UMG_Friend_Management:OnHidden()
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local bTrueExit = nil ~= MainFrameModule and nil ~= MainFrameModule.IsDeActiveByTrueExit and MainFrameModule:IsDeActiveByTrueExit()
  if not bTrueExit then
    self:ClearDisplayList()
    if nil ~= MainFrameModule then
      MainFrameModule:UnRegisterMainFrameContent(self)
    end
    self.bClearedDisplayOnHidden = true
  end
  self:UnBindDelegates()
end

function c_UMG_Friend_Management:Common_Out_OnAnimationEnd()
  self:UnRegisterApplyRedDotWidget()
  self:UnBindReceivedFriendApplyListChangedDelegate()
  self:StopReplaceCooldownRefresh()
  self:UnBindDelegates()
  self:ClearFriendSearchInput(false)
  self:ClearFriendAddSearchInput()
  if not self.bClearedDisplayOnHidden then
    self:ClearDisplayList()
    local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
    if nil ~= MainFrameModule then
      MainFrameModule:UnRegisterMainFrameContent(self)
    end
  end
  self.bClearedDisplayOnHidden = nil
  c_UMG_Friend_Management.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Friend_Management:GetApplyRedDotWidget()
  local Button = self.WidgetBP and self.WidgetBP.Btn_Apply
  if not Button then
    return nil
  end
  return Button.UMG_Common_RedDot
end

function c_UMG_Friend_Management:IsFriendApplyListFull()
  local Socialization = self.Socialization
  if not (Socialization and Socialization.GetReceivedFriendApplyList) or not Socialization.GetMaxFriendApplyCount then
    return false
  end
  local ApplyList = Socialization:GetReceivedFriendApplyList() or {}
  local ApplyLimit = tonumber(Socialization:GetMaxFriendApplyCount())
  return nil ~= ApplyLimit and ApplyLimit > 0 and ApplyLimit <= #ApplyList
end

function c_UMG_Friend_Management:SetApplyRedDotVisualVisible(bVisible)
  local RedDotWidget = self:GetApplyRedDotWidget()
  if not RedDotWidget then
    return
  end
  local RedDotRootOverlay = RedDotWidget.RedDotRootOverlay
  local Visibility = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  if RedDotRootOverlay and RedDotRootOverlay.SetVisibility then
    RedDotRootOverlay:SetVisibility(Visibility)
  elseif RedDotWidget.SetVisibility then
    RedDotWidget:SetVisibility(Visibility)
  end
end

function c_UMG_Friend_Management:SetFriendApplyFullTagVisible(bVisible)
  local Visibility = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Full_Tag_Visibility", Visibility)
  if not bVisible then
    return
  end
  local FullTag = self.WidgetBP and self.WidgetBP.Full_Tag
  if not FullTag then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:SetFriendApplyFullTagVisible] Full_Tag missing")
    return
  end
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local LocIDs = SubModuleConfig and SubModuleConfig.LocIDs
  local FullTagLocID = LocIDs and LocIDs.FriendApplyFullTag
  if not FullTagLocID then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:SetFriendApplyFullTagVisible] Full_Tag LocID missing")
    return
  end
  if FullTag.WBPSetState then
    FullTag:WBPSetState(3)
  end
  self:SetWidgetLuaBindingLocalizedText("Full_Tag_WBPText", FullTagLocID)
  local FullTagText = _SP.MultiLanguageManager:GetLanguageTransData(FullTagLocID)
  if FullTag.Text_CornerTag and FullTag.Text_CornerTag.SetText and FullTagText then
    FullTag.Text_CornerTag:SetText(FullTagText)
  elseif FullTag.WBPSetText and FullTagText then
    FullTag:WBPSetText(FullTagText)
  end
end

function c_UMG_Friend_Management:RefreshApplyRedDotWidget()
  self:RegisterApplyRedDotWidget()
  local bIsFull = self:IsFriendApplyListFull()
  self:SetApplyRedDotVisualVisible(not bIsFull)
  self:SetFriendApplyFullTagVisible(bIsFull)
end

function c_UMG_Friend_Management:RequestFriendApplyListIfNeeded()
  if self.bFriendApplyListDataReady then
    return
  end
  local Socialization = self.Socialization
  if not Socialization or not Socialization.Request_ReceivedFriendApplyList then
    return
  end
  if Socialization.CanReceiveFriendApply and not Socialization:CanReceiveFriendApply() then
    return
  end
  if Socialization.IsFriendInitialRequestPending and Socialization:IsFriendInitialRequestPending("Friend_ReceivedFriendApplyList") then
    return
  end
  Socialization:Request_ReceivedFriendApplyList()
end

function c_UMG_Friend_Management:BindReceivedFriendApplyListChangedDelegate()
  local Socialization = self.Socialization
  if not Socialization or self.ReceivedFriendApplyListChangedBindID ~= nil then
    return
  end
  if Socialization.RegisterOnReceivedFriendApplyListChangedDelegate then
    self.ReceivedFriendApplyListChangedBindID = Socialization:RegisterOnReceivedFriendApplyListChangedDelegate(self, self.OnReceivedFriendApplyListChanged)
  end
end

function c_UMG_Friend_Management:UnBindReceivedFriendApplyListChangedDelegate()
  if self.ReceivedFriendApplyListChangedBindID == nil then
    return
  end
  if self.Socialization and self.Socialization.UnRegisterOnReceivedFriendApplyListChangedDelegate then
    self.Socialization:UnRegisterOnReceivedFriendApplyListChangedDelegate(self.ReceivedFriendApplyListChangedBindID)
  end
  self.ReceivedFriendApplyListChangedBindID = nil
end

function c_UMG_Friend_Management:OnReceivedFriendApplyListChanged()
  self.bFriendApplyListDataReady = true
  self:RefreshApplyRedDotWidget()
end

function c_UMG_Friend_Management:RegisterApplyRedDotWidget()
  if self.ApplyRedDotRegisterID ~= nil then
    return
  end
  local RedDotUI = self.RedDotUIModule
  local DataEnumTypeConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local ConfigType = DataEnumTypeConfig and DataEnumTypeConfig.RedDotClientConfigType
  local RedDotWidget = self:GetApplyRedDotWidget()
  if not (RedDotUI and ConfigType) or not ConfigType.Socialization_Friend_Apply then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RegisterApplyRedDotWidget] RedDotUI/config missing")
    return
  end
  if not RedDotWidget then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RegisterApplyRedDotWidget] Btn_Apply red dot widget missing")
    return
  end
  self.ApplyRedDotRegisterID = RedDotUI:RegisterRedDotWidget(ConfigType.Socialization_Friend_Apply, RedDotWidget)
end

function c_UMG_Friend_Management:UnRegisterApplyRedDotWidget()
  if self.RedDotUIModule and self.ApplyRedDotRegisterID ~= nil then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ApplyRedDotRegisterID)
  end
  self.ApplyRedDotRegisterID = nil
end

function c_UMG_Friend_Management:OnFriendPopupWidgetOpened(ControllerID, WidgetPath)
  local Controller = self.ViewModel and self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if nil == Controller then
    return
  end
  if Controller.WidgetName == APPLY_POPUP_WIDGET_NAME then
    self.OpenedApplyUIControllerID = ControllerID
    self.bNeedRestoreApplyUI = true
    self.bNeedRestoreBlacklistUI = false
  elseif Controller.WidgetName == BLACKLIST_WIDGET_NAME then
    self.OpenedBlacklistControllerID = ControllerID
    self.bNeedRestoreBlacklistUI = true
    self.bNeedRestoreApplyUI = false
  end
end

function c_UMG_Friend_Management:ClearNeedRestoreApplyUI()
  self.bNeedRestoreApplyUI = false
end

function c_UMG_Friend_Management:ClearNeedRestoreBlacklistUI()
  self.bNeedRestoreBlacklistUI = false
end

function c_UMG_Friend_Management:OnFriendPopupWidgetClosed(ControllerID)
  local Controller = self.ViewModel and self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  local WidgetName = Controller and Controller.WidgetName
  local bIsApply = WidgetName == APPLY_POPUP_WIDGET_NAME or self.OpenedApplyUIControllerID == ControllerID
  local bIsBlacklist = WidgetName == BLACKLIST_WIDGET_NAME or self.OpenedBlacklistControllerID == ControllerID
  if not bIsApply and not bIsBlacklist then
    return
  end
  if bIsApply then
    self.OpenedApplyUIControllerID = nil
  end
  if bIsBlacklist then
    self.OpenedBlacklistControllerID = nil
  end
  if self.bPendingFriendListRefresh and self.OpenedApplyUIControllerID == nil and self.OpenedBlacklistControllerID == nil then
    self.bPendingFriendListRefresh = false
    self:RefreshFriendList(false)
  end
end

function c_UMG_Friend_Management:BindDelegates()
  local Socialization = self.Socialization
  if nil == Socialization then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:BindDelegates] Socialization missing")
    return
  end
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CurrentTabID = self.FriendUI and self.FriendUI:GetCurrentTabID() or CfgTabID.FriendList
  if CurrentTabID == CfgTabID.FriendList then
    if nil ~= _SP.UIManager then
      if nil == self.WidgetOpenedListenHandle then
        self.WidgetOpenedListenHandle = _SP.UIManager:RegisterListenOnWidgetOpened(self, self.OnFriendPopupWidgetOpened)
      end
      if nil == self.WidgetClosedListenHandle then
        self.WidgetClosedListenHandle = _SP.UIManager:RegisterListenOnWidgetClosed(self, self.OnFriendPopupWidgetClosed)
      end
    end
    if nil == self.FriendListChangedBindID and Socialization.RegisterOnFriendListChangedDelegate then
      self.FriendListChangedBindID = Socialization:RegisterOnFriendListChangedDelegate(self, self.OnFriendListChanged)
    end
  elseif CurrentTabID == CfgTabID.AddFriend then
    if nil == self.RecommendedFriendListChangedBindID and Socialization.RegisterOnRecommendedFriendListChangedDelegate then
      self.RecommendedFriendListChangedBindID = Socialization:RegisterOnRecommendedFriendListChangedDelegate(self, self.OnRecommendedFriendListChanged)
    end
  elseif CurrentTabID == CfgTabID.PSPlatformFriend then
    if nil == self.PSFriendListChangedBindID and Socialization.RegisterOnPSFriendListChangedDelegate then
      self.PSFriendListChangedBindID = Socialization:RegisterOnPSFriendListChangedDelegate(self, self.OnPSFriendListChanged)
    end
    self:BindPSFriendListScrolled()
  end
end

function c_UMG_Friend_Management:UnBindDelegates()
  if _SP.UIManager ~= nil then
    if nil ~= self.WidgetOpenedListenHandle then
      _SP.UIManager:UnRegisterListenOnWidgetOpened(self.WidgetOpenedListenHandle)
      self.WidgetOpenedListenHandle = nil
    end
    if nil ~= self.WidgetClosedListenHandle then
      _SP.UIManager:UnRegisterListenOnWidgetClosed(self.WidgetClosedListenHandle)
      self.WidgetClosedListenHandle = nil
    end
  end
  self.OpenedApplyUIControllerID = nil
  self.OpenedBlacklistControllerID = nil
  self.bNeedRestoreApplyUI = false
  self.bNeedRestoreBlacklistUI = false
  self.bPendingFriendListRefresh = false
  self:UnBindPSFriendListScrolled()
  local Socialization = self.Socialization
  if nil == Socialization then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:UnBindDelegates] Socialization missing")
    return
  end
  if nil ~= self.FriendListChangedBindID then
    if Socialization.UnRegisterOnFriendListChangedDelegate then
      Socialization:UnRegisterOnFriendListChangedDelegate(self.FriendListChangedBindID)
    end
    self.FriendListChangedBindID = nil
  end
  if nil ~= self.RecommendedFriendListChangedBindID then
    if Socialization.UnRegisterOnRecommendedFriendListChangedDelegate then
      Socialization:UnRegisterOnRecommendedFriendListChangedDelegate(self.RecommendedFriendListChangedBindID)
    end
    self.RecommendedFriendListChangedBindID = nil
  end
  if nil ~= self.PSFriendListChangedBindID then
    if Socialization.UnRegisterOnPSFriendListChangedDelegate then
      Socialization:UnRegisterOnPSFriendListChangedDelegate(self.PSFriendListChangedBindID)
    end
    self.PSFriendListChangedBindID = nil
  end
end

function c_UMG_Friend_Management:OnFriendListChanged()
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CurrentTabID = self.FriendUI and self.FriendUI:GetCurrentTabID() or CfgTabID.FriendList
  if CurrentTabID ~= CfgTabID.FriendList then
    return
  end
  if self.OpenedApplyUIControllerID ~= nil or nil ~= self.OpenedBlacklistControllerID then
    self.bPendingFriendListRefresh = true
    return
  end
  self:RefreshFriendList(false)
end

function c_UMG_Friend_Management:OnRecommendedFriendListChanged()
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CurrentTabID = self.FriendUI and self.FriendUI:GetCurrentTabID() or CfgTabID.FriendList
  if CurrentTabID == CfgTabID.AddFriend then
    local DisplayedCount = self:RefreshFriendAddList(false)
    local FriendRecommendedUI = self.FriendRecommendedUI
    if nil ~= DisplayedCount and FriendRecommendedUI and FriendRecommendedUI.TrackDataReport_Friend_FriendRecom then
      FriendRecommendedUI:TrackDataReport_Friend_FriendRecom(DisplayedCount)
    end
  end
end

function c_UMG_Friend_Management:OnPSFriendListChanged()
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CurrentTabID = self.FriendUI and self.FriendUI:GetCurrentTabID() or CfgTabID.FriendList
  if CurrentTabID ~= CfgTabID.PSPlatformFriend then
    return
  end
  self:RefreshPSFriendList(false, true)
end

function c_UMG_Friend_Management:RefreshForCurrentTab()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CurrentTabID = self.FriendUI and self.FriendUI:GetCurrentTabID() or CfgTabID.FriendList
  local bOverlayFriendVisible = false
  local bFriendSearchVisible = false
  local bAddSearchVisible = false
  local bFilterGroupVisible = false
  local bBlacklistVisible = false
  local bApplyVisible = false
  local bReplaceVisible = false
  if CurrentTabID == CfgTabID.FriendList then
    bOverlayFriendVisible = true
    bFriendSearchVisible = true
    bFilterGroupVisible = true
    bBlacklistVisible = true
    bApplyVisible = true
    self:SetupFriendOverlay(FRIEND_LIST_ICON_PATH)
    self:SetWidgetLuaBindingLocalizedText("Btn_Blacklist_Text_Info_Text", 1011200026)
    self:SetupFriendSort()
    self:RefreshFriendList()
  elseif CurrentTabID == CfgTabID.AddFriend then
    bOverlayFriendVisible = true
    bAddSearchVisible = true
    bFilterGroupVisible = true
    bReplaceVisible = true
    self:SetupFriendOverlay(ADD_FRIEND_ICON_PATH)
    self:SetWidgetLuaBindingLocalizedText("Text_Friend_Text", 1011200100)
    self:SetupFriendAddSort()
    self:InitFriendAddSearchTextFromPending()
    local DisplayedCount = self:RefreshFriendAddList()
    local FriendRecommendedUI = self.FriendRecommendedUI
    if nil ~= DisplayedCount and FriendRecommendedUI and FriendRecommendedUI.TrackDataReport_Friend_FriendRecom then
      FriendRecommendedUI:TrackDataReport_Friend_FriendRecom(DisplayedCount)
    end
  elseif CurrentTabID == CfgTabID.PSPlatformFriend then
    bOverlayFriendVisible = true
    bFriendSearchVisible = true
    bFilterGroupVisible = true
    bBlacklistVisible = true
    self:SetupFriendOverlay(FRIEND_LIST_ICON_PATH)
    self:SetWidgetLuaBindingLocalizedText("Text_Friend_Text", 1011200114)
    self:SetWidgetLuaBindingLocalizedText("Btn_Blacklist_Text_Info_Text", 1011200090)
    self:SetupPSFriendSort()
    self:RefreshPSFriendList(true, false)
  else
    self:ClearDisplayList()
  end
  self:SetWidgetLuaBindingValue("Overlay_Friend_Visibility", bOverlayFriendVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Friend_Search_Visibility", bFriendSearchVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Friend_AddSearch_Visibility", bAddSearchVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Common_Filter_Group:SetVisibility(bFilterGroupVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Blacklist_Visibility", bBlacklistVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_ApplyBtn_Visibility", bApplyVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Replace_Visibility", bReplaceVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if bReplaceVisible then
    self:RefreshReplaceBtnCooldownState()
  else
    self:StopReplaceCooldownRefresh()
  end
end

function c_UMG_Friend_Management:GetRecommendRefreshRemaining()
  local Socialization = self.Socialization
  if not Socialization or not Socialization.GetRecommendRefreshRemaining then
    return 0
  end
  return tonumber(Socialization:GetRecommendRefreshRemaining()) or 0
end

function c_UMG_Friend_Management:FormatReplaceCooldownText(Remaining)
  Remaining = math.max(0, math.floor(tonumber(Remaining) or 0))
  local TimeStr = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(Remaining, REPLACE_COOLDOWN_TIME_TEMPLATE_COUNT)
  if type(TimeStr) == "string" and "" ~= TimeStr then
    return TimeStr
  end
  return tostring(Remaining)
end

function c_UMG_Friend_Management:EnsureReplaceCooldownTimer()
  if self.ReplaceCooldownTimer == nil then
    self.ReplaceCooldownTimer = _SP.DeclarationUtil.LuaTimerEvent()
    self.ReplaceCooldownTimer:Bind(self, self.RefreshReplaceBtnCooldownState)
  end
  if not self.ReplaceCooldownTimer:IsStart() then
    self.ReplaceCooldownTimer:Start(true, REPLACE_COOLDOWN_REFRESH_INTERVAL)
  end
  if nil == self.ReplaceCooldownTickHandle then
    self.ReplaceCooldownTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnReplaceCooldownCoreTick)
  end
end

function c_UMG_Friend_Management:StopReplaceCooldownRefresh()
  if self.ReplaceCooldownTimer ~= nil then
    self.ReplaceCooldownTimer:Reset()
  end
  if nil ~= self.ReplaceCooldownTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ReplaceCooldownTickHandle)
    self.ReplaceCooldownTickHandle = nil
  end
end

function c_UMG_Friend_Management:OnReplaceCooldownCoreTick(DeltaTime)
  if self.ReplaceCooldownTimer and self.ReplaceCooldownTimer:IsStart() then
    self.ReplaceCooldownTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Friend_Management:RefreshReplaceBtnCooldownState()
  local Btn = self.WidgetBP and self.WidgetBP.Btn_Replace
  if nil == Btn then
    self:StopReplaceCooldownRefresh()
    return
  end
  local Remaining = self:GetRecommendRefreshRemaining()
  local bInCooldown = Remaining > 0
  if Btn.WBPSetDisableNotHit then
    Btn:WBPSetDisableNotHit(bInCooldown)
  end
  if bInCooldown then
    Btn:WBPSetText(self:FormatReplaceCooldownText(Remaining))
    self:EnsureReplaceCooldownTimer()
  else
    Btn:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(BTN_REPLACE_TEXT_LOC_ID))
    self:StopReplaceCooldownRefresh()
  end
end

function c_UMG_Friend_Management:SetupFriendOverlay(IconPath)
  self:LoadIcon(IconPath, self, self.OnFriendTitleIconLoaded)
end

function c_UMG_Friend_Management:OnFriendTitleIconLoaded(IconTexture)
  self:SetWidgetLuaBindingValue("Img_Friend_SetBrushFromTexture", IconTexture)
end

function c_UMG_Friend_Management:GetFriendLimit()
  local Socialization = self and self.Socialization
  if not Socialization or not Socialization.GetMaxFriendCount then
    return DEFAULT_FRIEND_LIMIT
  end
  local Limit = tonumber(Socialization:GetMaxFriendCount())
  if Limit and Limit > 0 then
    return Limit
  end
  return DEFAULT_FRIEND_LIMIT
end

function c_UMG_Friend_Management:GetFriendCount()
  local Socialization = self and self.Socialization
  if not Socialization or not Socialization.GetFriendRelationCount then
    return 0
  end
  return Socialization:GetFriendRelationCount() or 0
end

function c_UMG_Friend_Management:RefreshFriendCountText()
  self:SetWidgetLuaBindingLocalizedText("Text_Friend_Text", 1011200058, nil, self:GetFriendCount(), self:GetFriendLimit())
end

function c_UMG_Friend_Management:ClearDisplayList()
  self.DisplayFriendList = {}
  self.DisplayFriendAddList = {}
  self.DisplayPSFriendList = {}
  self.bHasNextPSFriendPage = false
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if List and List.ClearItems then
    List:ClearItems()
  end
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(1)
  end
end

function c_UMG_Friend_Management:GetCurrentDisplayFriendList()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CurrentTabID = self.FriendUI and self.FriendUI:GetCurrentTabID() or CfgTabID.FriendList
  if CurrentTabID == CfgTabID.AddFriend then
    return self.DisplayFriendAddList or {}
  end
  if CurrentTabID == CfgTabID.PSPlatformFriend then
    return self.DisplayPSFriendList or {}
  end
  return self.DisplayFriendList or {}
end

function c_UMG_Friend_Management:GetCurrentFriendDataSourceType()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CurrentTabID = self.FriendUI and self.FriendUI:GetCurrentTabID() or CfgTabID.FriendList
  if CurrentTabID == CfgTabID.AddFriend then
    return "FriendAddList"
  end
  if CurrentTabID == CfgTabID.PSPlatformFriend then
    return "FriendPSList"
  end
  return "FriendList"
end

function c_UMG_Friend_Management:GetFriendDataByIndex(Index)
  if nil == Index then
    return nil
  end
  local Friend = self:GetCurrentDisplayFriendList()[Index + 1]
  if nil == Friend then
    return nil
  end
  return {
    SourceType = self:GetCurrentFriendDataSourceType(),
    Data = Friend,
    SearchKeyword = self.SearchKeyword or ""
  }
end

function c_UMG_Friend_Management:GetFriendSearchTextWidget()
  local SearchWidget = self.WidgetBP and self.WidgetBP.UMG_Friend_Search
  return SearchWidget and SearchWidget.Text_Search or nil
end

function c_UMG_Friend_Management:BindEvent_UMG_Friend_Search_Text_Search_OnTextChanged(Text)
  local TextSearch = self:GetFriendSearchTextWidget()
  if TextSearch and TextSearch.IsComposing and TextSearch:IsComposing() then
    return
  end
  self:OnFriendSearchTextChanged()
end

function c_UMG_Friend_Management:BindEvent_UMG_Friend_Search_Text_Search_OnTextCommitted(Text, CommitMethod)
  self:OnFriendSearchTextChanged()
end

function c_UMG_Friend_Management:OnFriendSearchTextChanged()
  local TextSearch = self:GetFriendSearchTextWidget()
  local Keyword = TextSearch and TextSearch.GetText and tostring(TextSearch:GetText()) or ""
  self:UpdateFriendSearchCloseBtnVisibility(Keyword)
  if self.SearchKeyword == Keyword then
    return
  end
  self.SearchKeyword = Keyword
  if self.bSuppressSearchRefresh then
    return
  end
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CurrentTabID = self.FriendUI and self.FriendUI:GetCurrentTabID() or CfgTabID.FriendList
  if CurrentTabID == CfgTabID.PSPlatformFriend then
    self:RefreshPSFriendList(true, false)
    return
  end
  self:RefreshFriendList()
end

function c_UMG_Friend_Management:UpdateFriendSearchCloseBtnVisibility(Keyword)
  local bHasText = nil ~= Keyword and "" ~= Keyword
  self:SetWidgetLuaBindingValue("UMG_Friend_Search_Horizontal_Close_Visibility", bHasText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Friend_Management:OnInputDeviceChanged(DeviceType)
end

function c_UMG_Friend_Management:ClearFriendSearchInput(bRefreshList)
  local bShouldRefresh = false ~= bRefreshList
  self.bSuppressSearchRefresh = not bShouldRefresh
  local TextSearch = self:GetFriendSearchTextWidget()
  if TextSearch and TextSearch.SetText then
    TextSearch:SetText("")
  end
  self:OnFriendSearchTextChanged()
  self.bSuppressSearchRefresh = false
end

function c_UMG_Friend_Management:GetFriendAddSearchTextWidget()
  local SearchWidget = self.WidgetBP and self.WidgetBP.UMG_Friend_AddSearch
  return SearchWidget and SearchWidget.Text_Search or nil
end

function c_UMG_Friend_Management:GetFriendAddSearchText()
  local TextSearch = self:GetFriendAddSearchTextWidget()
  if TextSearch and TextSearch.GetText then
    return tostring(TextSearch:GetText()) or ""
  end
  return ""
end

function c_UMG_Friend_Management:BindEvent_UMG_Friend_AddSearch_Text_Search_OnTextChanged(Text)
  local TextSearch = self:GetFriendAddSearchTextWidget()
  if TextSearch and TextSearch.IsComposing and TextSearch:IsComposing() then
    return
  end
  self:OnFriendAddSearchTextChanged()
end

function c_UMG_Friend_Management:BindEvent_UMG_Friend_AddSearch_Text_Search_OnTextCommitted(Text, CommitMethod)
  self:OnFriendAddSearchTextChanged()
  if CommitMethod == UE.ETextCommit.OnEnter then
    self:BindEvent_UMG_Friend_AddSearch_Btn_Search_OnClicked()
  end
end

function c_UMG_Friend_Management:OnFriendAddSearchTextChanged()
  self:UpdateFriendAddSearchSwitcherState(self:GetFriendAddSearchText())
end

function c_UMG_Friend_Management:InitFriendAddSearchTextFromPending()
  local FriendRecommendedUI = self.FriendRecommendedUI
  if not FriendRecommendedUI or not FriendRecommendedUI.ConsumePendingAddSearchKeyword then
    return
  end
  local PendingKeyword = FriendRecommendedUI:ConsumePendingAddSearchKeyword()
  if nil == PendingKeyword or "" == PendingKeyword then
    return
  end
  local TextSearch = self:GetFriendAddSearchTextWidget()
  if not TextSearch or not TextSearch.SetText then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:InitFriendAddSearchTextFromPending] Text_Search missing")
    return
  end
  TextSearch:SetText(PendingKeyword)
  self:OnFriendAddSearchTextChanged()
end

function c_UMG_Friend_Management:UpdateFriendAddSearchSwitcherState(Keyword)
  local bHasText = nil ~= Keyword and "" ~= Keyword
  self:SetWidgetLuaBindingValue("UMG_Friend_AddSearch_WidgetSwitcher_State_ActiveWidgetIndex", bHasText and 0 or 1)
  local AddSearchWidget = self.WidgetBP and self.WidgetBP.UMG_Friend_AddSearch
  if AddSearchWidget then
    _SP.UIManager:SetNavigationContextId(AddSearchWidget, bHasText and 2 or 1, false, false)
  end
end

function c_UMG_Friend_Management:ClearFriendAddSearchInput()
  local TextSearch = self:GetFriendAddSearchTextWidget()
  if TextSearch and TextSearch.SetText then
    TextSearch:SetText("")
  end
  self:OnFriendAddSearchTextChanged()
end

function c_UMG_Friend_Management:PasteFriendAddSearchInput()
  local ClipboardText = ""
  if UE.USPUIFunctionLibrary and UE.USPUIFunctionLibrary.ClipboardPaste then
    ClipboardText = tostring(UE.USPUIFunctionLibrary.ClipboardPaste() or "")
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:PasteFriendAddSearchInput] ClipboardPaste missing")
    return
  end
  ClipboardText = string.gsub(ClipboardText, "%s", "")
  if "" == ClipboardText then
    local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
    if MainFrameModule and MainFrameModule.ShowToastWidgetByID then
      MainFrameModule:ShowToastWidgetByID(1011200109)
    else
      _SP.Logger.LogWarn("[c_UMG_Friend_Management:PasteFriendAddSearchInput] ShowToastWidgetByID missing")
    end
    return
  end
  local TextSearch = self:GetFriendAddSearchTextWidget()
  if not TextSearch or not TextSearch.SetText then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:PasteFriendAddSearchInput] Text_Search missing")
    return
  end
  local FriendUI = self.FriendUI
  if not FriendUI or not FriendUI.ClipFriendAddSearchKeyword then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:PasteFriendAddSearchInput] FriendUI missing")
    return
  end
  TextSearch:SetText(FriendUI:ClipFriendAddSearchKeyword(ClipboardText))
  self:OnFriendAddSearchTextChanged()
end

function c_UMG_Friend_Management:SetupFriendSort()
  local FilterWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Filter_Group
  local FilterController = self.ViewModel:GetWidgetLuaObjectByUserWidget(FilterWidget)
  local Config = self.FriendUICommon and self.FriendUICommon.SubModuleConfig
  if not (FilterController and FilterController.SetShowData) or not Config then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:SetupFriendSort] filter controller or FriendUICommon missing")
    return
  end
  self.SelectedSortID = Config.FriendListSortID.LastOnline or 1
  self.SortOrder = Config.SortOrder.Desc or 2
  FilterController:SetShowData({
    OptionList = Config.FriendListSortOptionList,
    SelectedID = self.SelectedSortID,
    SortOrder = self.SortOrder,
    bShowFilter = false,
    bShowReverse = true,
    OnFilterRuleChanged = function(Rule)
      if type(Rule) ~= "table" then
        _SP.Logger.LogWarn("[c_UMG_Friend_Management:SetupFriendSort] invalid filter rule")
        return
      end
      local SelectedSortID = Rule.SelectedID
      local SortOrder = Rule.SortOrder
      if self.SelectedSortID == SelectedSortID and self.SortOrder == SortOrder then
        return
      end
      self.SelectedSortID = SelectedSortID
      self.SortOrder = SortOrder
      self:RefreshFriendList()
    end
  })
end

function c_UMG_Friend_Management:SetupFriendAddSort()
  local FilterWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Filter_Group
  local FilterController = self.ViewModel:GetWidgetLuaObjectByUserWidget(FilterWidget)
  local Config = self.FriendUICommon and self.FriendUICommon.SubModuleConfig
  if not (FilterController and FilterController.SetShowData) or not Config then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:SetupFriendAddSort] filter controller or FriendUICommon missing")
    return
  end
  self.SelectedSortID = Config.FriendAddSortID.LastOnline or 1
  self.SortOrder = Config.SortOrder.Desc or 2
  FilterController:SetShowData({
    OptionList = Config.FriendAddSortOptionList,
    SelectedID = self.SelectedSortID,
    SortOrder = self.SortOrder,
    bShowFilter = false,
    bShowReverse = true,
    OnFilterRuleChanged = function(Rule)
      if type(Rule) ~= "table" then
        _SP.Logger.LogWarn("[c_UMG_Friend_Management:SetupFriendAddSort] invalid filter rule")
        return
      end
      local SelectedSortID = Rule.SelectedID
      local SortOrder = Rule.SortOrder
      if self.SelectedSortID == SelectedSortID and self.SortOrder == SortOrder then
        return
      end
      self.SelectedSortID = SelectedSortID
      self.SortOrder = SortOrder
      self:RefreshFriendAddList()
    end
  })
end

function c_UMG_Friend_Management:SetupPSFriendSort()
  local FilterWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Filter_Group
  local FilterController = self.ViewModel:GetWidgetLuaObjectByUserWidget(FilterWidget)
  local Config = self.FriendUICommon and self.FriendUICommon.SubModuleConfig
  if not (FilterController and FilterController.SetShowData) or not Config then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:SetupPSFriendSort] filter controller or FriendUICommon missing")
    return
  end
  self.SelectedSortID = Config.FriendAddSortID.LastOnline or 1
  self.SortOrder = Config.SortOrder.Desc or 2
  FilterController:SetShowData({
    OptionList = Config.FriendAddSortOptionList,
    SelectedID = self.SelectedSortID,
    SortOrder = self.SortOrder,
    bShowFilter = false,
    bShowReverse = true,
    OnFilterRuleChanged = function(Rule)
      if type(Rule) ~= "table" then
        _SP.Logger.LogWarn("[c_UMG_Friend_Management:SetupPSFriendSort] invalid filter rule")
        return
      end
      local SelectedSortID = Rule.SelectedID
      local SortOrder = Rule.SortOrder
      if self.SelectedSortID == SelectedSortID and self.SortOrder == SortOrder then
        return
      end
      self.SelectedSortID = SelectedSortID
      self.SortOrder = SortOrder
      self:RefreshPSFriendList(true, false)
    end
  })
end

function c_UMG_Friend_Management:ApplyManagementNavigationContextId(bIsAddFriendTab, bHasItem)
  if not self.WidgetBP then
    return
  end
  local ContextId
  if bIsAddFriendTab then
    ContextId = bHasItem and 2 or 4
  else
    ContextId = bHasItem and 1 or 3
  end
  local bFocusReplaced = not self:IsBlacklistOrApplyPopupOpened()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, bFocusReplaced)
end

function c_UMG_Friend_Management:IsBlacklistOrApplyPopupOpened()
  local ViewModel = self.ViewModel
  if not ViewModel or not ViewModel.GetWidgetIDByWidgetName then
    return false
  end
  
  local function IsOpened(WidgetName)
    local ControllerID = ViewModel:GetWidgetIDByWidgetName(WidgetName)
    return nil ~= ControllerID and _SP.UIManager:IsWidgetOpened(ControllerID)
  end
  
  return IsOpened(BLACKLIST_WIDGET_NAME) or IsOpened(APPLY_POPUP_WIDGET_NAME)
end

function c_UMG_Friend_Management:GetFriendListUID(Friend)
  local UID = Friend
  if type(Friend) == "table" then
    UID = Friend.Profile and Friend.Profile.UID
  end
  local NumberUID = tonumber(UID)
  if nil == NumberUID or NumberUID <= 0 then
    return nil
  end
  return math.floor(NumberUID)
end

function c_UMG_Friend_Management:CompareFriendListUIDDiff(OldList, NewList)
  if type(OldList) ~= "table" or type(NewList) ~= "table" then
    return false, nil
  end
  local OldCount = #OldList
  local NewCount = #NewList
  if OldCount <= 0 then
    return false, nil
  end
  if NewCount == OldCount then
    for Index = 1, OldCount do
      local OldUID = self:GetFriendListUID(OldList[Index])
      local NewUID = self:GetFriendListUID(NewList[Index])
      if nil == OldUID or nil == NewUID or OldUID ~= NewUID then
        return false, nil
      end
    end
    return true, nil
  end
  if OldCount <= NewCount then
    return false, nil
  end
  local RemoveIndexes = {}
  local NewIdx = 1
  for OldIdx = 1, OldCount do
    local OldUID = self:GetFriendListUID(OldList[OldIdx])
    local NewUID = NewCount >= NewIdx and self:GetFriendListUID(NewList[NewIdx]) or nil
    if NewCount >= NewIdx and nil ~= OldUID and OldUID == NewUID then
      NewIdx = NewIdx + 1
    else
      RemoveIndexes[#RemoveIndexes + 1] = OldIdx - 1
    end
  end
  if NewCount >= NewIdx or #RemoveIndexes + NewCount ~= OldCount then
    return false, nil
  end
  return false, RemoveIndexes
end

function c_UMG_Friend_Management:IsFriendListUIDPrefixMatch(OldList, NewList)
  local OldCount = #OldList
  local NewCount = #NewList
  if OldCount <= 0 or OldCount >= NewCount then
    return false
  end
  for Index = 1, OldCount do
    local OldUID = self:GetFriendListUID(OldList[Index])
    local NewUID = self:GetFriendListUID(NewList[Index])
    if nil == OldUID or nil == NewUID or OldUID ~= NewUID then
      return false
    end
  end
  return true
end

function c_UMG_Friend_Management:TryRestoreFriendListSelectionAfterRemove(List, RemoveIndexes, NewListCount)
  if nil == List or nil == RemoveIndexes or 0 == #RemoveIndexes or NewListCount <= 0 then
    return
  end
  if not List.BP_SetSelectedItem or not List.GetEntryIndex then
    return
  end
  local ListIndex = 0
  local bIsGamepad = _SP.GameSettingSystem and nil ~= _SP.GameSettingSystem.GetCurrentInputDevice and 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  if bIsGamepad then
    ListIndex = RemoveIndexes[1]
    if NewListCount <= ListIndex then
      ListIndex = NewListCount - 1
    end
  end
  if ListIndex < 0 then
    return
  end
  local EntryIndex = List:GetEntryIndex(ListIndex)
  if nil == EntryIndex or EntryIndex < 0 then
    return
  end
  List:BP_SetSelectedItem(EntryIndex)
end

function c_UMG_Friend_Management:RefreshFriendList(bMoveToTop)
  if not self.FriendUICommon or not self.FriendUICommon.GetSortedFriendList then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RefreshFriendList] FriendUICommon missing")
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if not List or not List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RefreshFriendList] UniFallView_List missing")
    return
  end
  local OldList = self.DisplayFriendList or {}
  local NewList = self.FriendUICommon:GetSortedFriendList(self.SelectedSortID, self.SortOrder, self.SearchKeyword) or {}
  local bSameUIDOrder, RemoveIndexes = self:CompareFriendListUIDDiff(OldList, NewList)
  self.DisplayFriendList = NewList
  local bUseVisibleItemRefresh = false
  if bSameUIDOrder and self.FriendUICommon and self.FriendUICommon.NotifyFriendListItemInfoUpdate then
    bUseVisibleItemRefresh = true
    self.FriendUICommon:NotifyFriendListItemInfoUpdate()
  end
  local bUseIncrementalRemove = false
  if not bUseVisibleItemRefresh and #NewList > 0 and nil ~= RemoveIndexes and 1 == #RemoveIndexes and List.RemoveItemByIndexArray then
    local EntryIndexes = {}
    for _, IndexInList in ipairs(RemoveIndexes) do
      local EntryIndex = List.GetEntryIndex and List:GetEntryIndex(IndexInList)
      if nil ~= EntryIndex and EntryIndex >= 0 then
        EntryIndexes[#EntryIndexes + 1] = EntryIndex
      end
    end
    if #EntryIndexes > 0 then
      bUseIncrementalRemove = true
      List:RemoveItemByIndexArray(EntryIndexes)
      self:TryRestoreFriendListSelectionAfterRemove(List, RemoveIndexes, #NewList)
    end
  end
  local bHasFriend = #self.DisplayFriendList > 0
  if not bUseVisibleItemRefresh and not bUseIncrementalRemove then
    local Count = #NewList
    local ListLen = List.GetEntryListNum and List:GetEntryListNum() or 0
    if ListLen <= 0 then
      List:BP_SetListItems(Count)
    elseif Count ~= ListLen then
      List:BP_ResetItems(Count)
    elseif List.ResetAllItems then
      List:ResetAllItems()
    end
    if bHasFriend then
      List:BP_SetSelectedItem(0)
    end
  end
  if not bUseVisibleItemRefresh and false ~= bMoveToTop and List.ScrollToTop then
    List:ScrollToTop()
  end
  self:RefreshFriendCountText()
  if not bHasFriend then
    local EmptyTipTextID = self.SearchKeyword and self.SearchKeyword ~= "" and 1011200066 or 1011200067
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", EmptyTipTextID)
  end
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(bHasFriend and 0 or 1)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RefreshFriendList] WidgetSwitcher_State missing")
  end
  self:ApplyManagementNavigationContextId(false, bHasFriend)
end

function c_UMG_Friend_Management:RefreshFriendAddList(bMoveToTop)
  if not self.FriendUICommon or not self.FriendUICommon.GetSortedRecommendedFriendList then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RefreshFriendAddList] FriendUICommon missing")
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if not List or not List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RefreshFriendAddList] UniFallView_List missing")
    return
  end
  local OldList = self.DisplayFriendAddList or {}
  local NewList = self.FriendUICommon:GetSortedRecommendedFriendList(self.SelectedSortID, self.SortOrder) or {}
  local bSameUIDOrder, RemoveIndexes = self:CompareFriendListUIDDiff(OldList, NewList)
  self.DisplayFriendAddList = NewList
  local bUseVisibleItemRefresh = false
  if bSameUIDOrder and self.FriendUICommon and self.FriendUICommon.NotifyFriendListItemInfoUpdate then
    bUseVisibleItemRefresh = true
    self.FriendUICommon:NotifyFriendListItemInfoUpdate()
  end
  local bUseIncrementalRemove = false
  if not bUseVisibleItemRefresh and #NewList > 0 and nil ~= RemoveIndexes and 1 == #RemoveIndexes and List.RemoveItemByIndexArray then
    local EntryIndexes = {}
    for _, IndexInList in ipairs(RemoveIndexes) do
      local EntryIndex = List.GetEntryIndex and List:GetEntryIndex(IndexInList)
      if nil ~= EntryIndex and EntryIndex >= 0 then
        EntryIndexes[#EntryIndexes + 1] = EntryIndex
      end
    end
    if #EntryIndexes > 0 then
      bUseIncrementalRemove = true
      List:RemoveItemByIndexArray(EntryIndexes)
      self:TryRestoreFriendListSelectionAfterRemove(List, RemoveIndexes, #NewList)
    end
  end
  local bHasPlayer = #self.DisplayFriendAddList > 0
  if not bUseVisibleItemRefresh and not bUseIncrementalRemove then
    local Count = #NewList
    local ListLen = List.GetEntryListNum and List:GetEntryListNum() or 0
    if ListLen <= 0 then
      List:BP_SetListItems(Count)
    elseif Count ~= ListLen then
      List:BP_ResetItems(Count)
    elseif List.ResetAllItems then
      List:ResetAllItems()
    end
    if bHasPlayer then
      List:BP_SetSelectedItem(0)
    end
  end
  if not bUseVisibleItemRefresh and false ~= bMoveToTop and List.ScrollToTop then
    List:ScrollToTop()
  end
  if not bHasPlayer then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1011200101)
  end
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(bHasPlayer and 0 or 1)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RefreshFriendAddList] WidgetSwitcher_State missing")
  end
  self:ApplyManagementNavigationContextId(true, bHasPlayer)
  return #self.DisplayFriendAddList
end

function c_UMG_Friend_Management:RefreshPSFriendList(bMoveToTop, bPreserveOrderOnRequest)
  if not self.FriendUICommon or not self.FriendUICommon.GetSortedPSFriendList then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RefreshPSFriendList] FriendUICommon missing")
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if not List or not List.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RefreshPSFriendList] UniFallView_List missing")
    return
  end
  local OldList = self.DisplayPSFriendList or {}
  local FullSortedList = self.FriendUICommon:GetSortedPSFriendList(self.SelectedSortID, self.SortOrder, self.SearchKeyword) or {}
  local NewList = FullSortedList
  if bPreserveOrderOnRequest and self.FriendUICommon.MergeFriendListPreserveOrder then
    NewList = self.FriendUICommon:MergeFriendListPreserveOrder(OldList, FullSortedList) or FullSortedList
  end
  local bSameUIDOrder, RemoveIndexes = self:CompareFriendListUIDDiff(OldList, NewList)
  self.DisplayPSFriendList = NewList
  local NewCount = #NewList
  local bUseVisibleItemRefresh = false
  if bSameUIDOrder and self.FriendUICommon and self.FriendUICommon.NotifyFriendListItemInfoUpdate then
    bUseVisibleItemRefresh = true
    self.FriendUICommon:NotifyFriendListItemInfoUpdate()
  end
  local bUseIncrementalRemove = false
  if not bUseVisibleItemRefresh and #NewList > 0 and nil ~= RemoveIndexes and 1 == #RemoveIndexes and List.RemoveItemByIndexArray then
    local EntryIndexes = {}
    for _, IndexInList in ipairs(RemoveIndexes) do
      local EntryIndex = List.GetEntryIndex and List:GetEntryIndex(IndexInList)
      if nil ~= EntryIndex and EntryIndex >= 0 then
        EntryIndexes[#EntryIndexes + 1] = EntryIndex
      end
    end
    if #EntryIndexes > 0 then
      bUseIncrementalRemove = true
      List:RemoveItemByIndexArray(EntryIndexes)
      self:TryRestoreFriendListSelectionAfterRemove(List, RemoveIndexes, NewCount)
    end
  end
  local bUseIncrementalAppend = false
  if not bUseVisibleItemRefresh and not bUseIncrementalRemove and List.AddItems and self:IsFriendListUIDPrefixMatch(OldList, NewList) then
    bUseIncrementalAppend = true
    List:AddItems(NewCount - #OldList)
  end
  local bHasFriend = NewCount > 0
  if not bUseVisibleItemRefresh and not bUseIncrementalRemove and not bUseIncrementalAppend then
    local ListLen = List.GetEntryListNum and List:GetEntryListNum() or 0
    if ListLen <= 0 then
      List:BP_SetListItems(NewCount)
    elseif NewCount ~= ListLen then
      List:BP_ResetItems(NewCount)
    elseif List.ResetAllItems then
      List:ResetAllItems()
    end
    if bHasFriend and false ~= bMoveToTop then
      List:BP_SetSelectedItem(0)
    end
  end
  if not bUseVisibleItemRefresh and not bUseIncrementalRemove and not bUseIncrementalAppend and false ~= bMoveToTop and List.ScrollToTop then
    List:ScrollToTop()
  end
  if not bHasFriend then
    local EmptyTipTextID = self.SearchKeyword and self.SearchKeyword ~= "" and 1011200066 or 1011200067
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", EmptyTipTextID)
  end
  local StateSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if StateSwitcher and StateSwitcher.SetActiveWidgetIndex then
    StateSwitcher:SetActiveWidgetIndex(bHasFriend and 0 or 1)
  else
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:RefreshPSFriendList] WidgetSwitcher_State missing")
  end
  local Socialization = self.Socialization
  if Socialization and Socialization.GetPSFriendListHasMore then
    self.bHasNextPSFriendPage = Socialization:GetPSFriendListHasMore()
  else
    self.bHasNextPSFriendPage = false
  end
  self:ApplyManagementNavigationContextId(false, bHasFriend)
end

function c_UMG_Friend_Management:BindPSFriendListScrolled()
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if nil == List then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:BindPSFriendListScrolled] UniFallView_List missing")
    return
  end
  if nil == self.PSFriendListScrolledBindID and List.BP_OnListViewScrolled then
    self.PSFriendListScrolledBindID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(List.BP_OnListViewScrolled, self, self.OnPSFriendListScrolled)
  end
end

function c_UMG_Friend_Management:UnBindPSFriendListScrolled()
  if self.PSFriendListScrolledBindID ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PSFriendListScrolledBindID)
    self.PSFriendListScrolledBindID = nil
  end
end

function c_UMG_Friend_Management:RequestNextPSFriendPage()
  local Socialization = self.Socialization
  if nil == Socialization or not Socialization.Request_PSFriendList then
    return false
  end
  if Socialization.IsPSFriendListRequestPending and Socialization:IsPSFriendListRequestPending() then
    return true
  end
  return Socialization:Request_PSFriendList() == true
end

function c_UMG_Friend_Management:OnPSFriendListScrolled(_, _ItemOffset, _DistanceRemaining)
  if not self.bHasNextPSFriendPage then
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_List
  if nil == List or not List.BP_IsItemVisible then
    return
  end
  local ItemCount = #(self.DisplayPSFriendList or {})
  if ItemCount <= 0 and List.GetListItems then
    ItemCount = List:GetListItems() or 0
  end
  local LastIndex = ItemCount - 1
  if LastIndex < 0 or not List:BP_IsItemVisible(LastIndex) then
    return
  end
  if not self:RequestNextPSFriendPage() then
    local Socialization = self.Socialization
    if Socialization and Socialization.GetPSFriendListHasMore then
      self.bHasNextPSFriendPage = Socialization:GetPSFriendListHasMore()
    else
      self.bHasNextPSFriendPage = false
    end
  end
end

function c_UMG_Friend_Management:BindEvent_UniFallView_List_BP_OnEntryInitialized(_, _, _)
end

function c_UMG_Friend_Management:BindEvent_UniFallView_List_BP_OnEntryReleased(_, _, _)
end

function c_UMG_Friend_Management:BindEvent_UMG_Friend_AddSearch_Btn_Close_ButtonClickedEvent()
  self:ClearFriendAddSearchInput()
end

function c_UMG_Friend_Management:BindEvent_UMG_Friend_AddSearch_Btn_Paste_OnClicked()
  self:PasteFriendAddSearchInput()
end

function c_UMG_Friend_Management:BindEvent_UMG_Friend_AddSearch_Btn_Search_OnClicked()
  local Keyword = self:GetFriendAddSearchText()
  if "" == Keyword then
    local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
    if MainFrameModule and MainFrameModule.ShowToastWidgetByID then
      MainFrameModule:ShowToastWidgetByID(1011200102)
    end
    return
  else
    local FriendUI = self.FriendUI
    local MaxLength = FriendUI and FriendUI.GetFriendAddSearchKeywordMaxLength and FriendUI:GetFriendAddSearchKeywordMaxLength() or 20
    local KeywordLength = FriendUI and FriendUI.GetFriendAddSearchKeywordLength and FriendUI:GetFriendAddSearchKeywordLength(Keyword) or 0
    if MaxLength < KeywordLength then
      local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
      if MainFrameModule and MainFrameModule.ShowToastWidgetByID then
        MainFrameModule:ShowToastWidgetByID(6436)
      end
      return
    end
  end
  _SP.SystemFunctionController:SwitchMutexGroup("FriendSearchUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "FriendSearchUI", {Keyword = Keyword}, false)
end

function c_UMG_Friend_Management:BindEvent_UMG_Friend_Search_Btn_Close_ButtonClickedEvent()
  self:ClearFriendSearchInput()
end

function c_UMG_Friend_Management:BindEvent_Btn_Blacklist_ButtonClickedEvent()
  _SP.Logger.Log("[c_UMG_Friend_Management:BindEvent_Btn_Blacklist_ButtonClickedEvent] clicked")
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CurrentTabID = self.FriendUI and self.FriendUI:GetCurrentTabID() or CfgTabID.FriendList
  local BlacklistType = CurrentTabID == CfgTabID.PSPlatformFriend and 2 or 1
  _SP.SystemFunctionController:SwitchMutexGroup("FriendBlackUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "FriendBlackUI", {BlacklistType}, false)
end

function c_UMG_Friend_Management:BindEvent_Btn_Apply_ButtonClickedEvent()
  _SP.Logger.Log("[c_UMG_Friend_Management:BindEvent_Btn_Apply_ButtonClickedEvent] clicked")
  _SP.SystemFunctionController:SwitchMutexGroup("FriendApplyUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "FriendApplyUI", {}, false)
end

function c_UMG_Friend_Management:BindEvent_Btn_Replace_ButtonClickedEvent()
  _SP.Logger.Log("[c_UMG_Friend_Management:BindEvent_Btn_Replace_ButtonClickedEvent] clicked")
  local Socialization = self.Socialization
  if not Socialization or not Socialization.Request_RecommendFriendList then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:BindEvent_Btn_Replace_ButtonClickedEvent] Socialization missing")
    return
  end
  local Remaining = self:GetRecommendRefreshRemaining()
  if Remaining > 0 then
    _SP.Logger.LogWarn("[c_UMG_Friend_Management:BindEvent_Btn_Replace_ButtonClickedEvent] blocked by cooldown, remaining = %s", tostring(Remaining))
    self:RefreshReplaceBtnCooldownState()
    return
  end
  local FriendRecommendedUI = self.FriendRecommendedUI
  if FriendRecommendedUI and FriendRecommendedUI.BeginFriendRecommendTrack then
    FriendRecommendedUI:BeginFriendRecommendTrack(2)
  end
  Socialization:Request_RecommendFriendList(false)
  self:RefreshReplaceBtnCooldownState()
end

function c_UMG_Friend_Management:GetTabSwitchParams()
  return {
    bOpenApplyUI = self.bNeedRestoreApplyUI == true,
    bOpenBlacklistUI = true == self.bNeedRestoreBlacklistUI
  }
end

return c_UMG_Friend_Management
