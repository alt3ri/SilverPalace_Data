local lt_CSM_P_PlayerInfo = {}
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function lt_CSM_P_PlayerInfo:InitPlayerInfo(PlayerInfoWidget, HostController)
  self.PlayerInfoWidget = PlayerInfoWidget
  self.HostController = HostController
  self.UtilFuncs = HostController and HostController.GetSubModuleSystem and HostController:GetSubModuleSystem("UtilFuncs") or nil
  if self.UtilFuncs == nil then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:InitPlayerInfo] UtilFuncs missing, icon load requires a Profile submodule host")
  end
  self.ShareSystem = HostController and HostController.GetSubModuleSystem and HostController:GetSubModuleSystem("Share") or nil
  if nil == self.ShareSystem then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:InitPlayerInfo] Share System missing")
  end
  self:RegisterRightBottomListDelegate()
  self.SelfEntryRedDotHandleMap = {}
end

function lt_CSM_P_PlayerInfo:RefreshPlayerInfo(Profile)
  if self.PlayerInfoWidget == nil then
    return
  end
  self.CurProfile = Profile
  if nil == self.IconLoader then
    self.IconLoader = _SP.UIManager:CreateIconLoader("ProfilePlayerInfo")
  end
  local AddFriendText = self:localizationTextByKey("AddFriend")
  self.PlayerInfoWidget.Btn_AddFriend.Text_Info:SetText(AddFriendText)
  local HasSendApplyText = self:localizationTextByKey("HasSendApply")
  self.PlayerInfoWidget.Text_Applied:SetText(HasSendApplyText)
  self.PlayerInfoWidget.PlayerInformation.PlayerUID.Text_UID:SetText(Profile.UID)
  self.PlayerInfoWidget.PlayerInformation.PlayerHead.Text_Title:SetText("LV.")
  self.PlayerInfoWidget.PlayerInformation.PlayerHead.Text_Level:SetText(Profile.Level)
  self.PlayerInfoWidget.PlayerInformation.Text_IntelNumber:SetText(Profile.IntelCenterLevel)
  self.PlayerInfoWidget.PlayerInformation.Text_IntelLevel:SetText(self:localizationTextByKey("IntelCenterLevel"))
  self.PlayerInfoWidget.PlayerInformation.Text_EstateNumber:SetText(Profile.RealtyLevel)
  self.PlayerInfoWidget.PlayerInformation.Text_EstateLevel:SetText(self:localizationTextByKey("EstateLevel"))
  self.PlayerInfoWidget.PlayerInformation.Text_MotivationNumber:SetText(Profile.MotiveUnlockCount)
  self.PlayerInfoWidget.PlayerInformation.Text_MotivationLevel:SetText(self:localizationTextByKey("Motivation"))
  self.PlayerInfoWidget.PlayerInformation.Text_CharacterNumber:SetText(Profile.CharacterUnlockCount)
  self.PlayerInfoWidget.PlayerInformation.Text_CharacterLevel:SetText(self:localizationTextByKey("Character"))
  self.PlayerInfoWidget.PlayerInformation.Text_Number:SetText(Profile.WorldLevel)
  self.PlayerInfoWidget.PlayerInformation.Text_Level:SetText(self:localizationTextByKey("DamageLevel"))
  self.PlayerInfoWidget.Txt_BronzeMedal:SetText(Profile.AchievementLowCount)
  self.PlayerInfoWidget.Txt_SilverMedal:SetText(Profile.AchievementMiddleCount)
  self.PlayerInfoWidget.Txt_GoldMedal:SetText(Profile.AchievementHighCount)
  self:RefreshHeadIcon(Profile.HeadIconID)
  self:RefreshHeadFrame(Profile.HeadFrameID)
  self:RefreshTitle(Profile.TitleID)
  self:RefreshRelationDependentUI()
  if not self:IsSelfProfile() then
    self:RegisterRemarkResultDelegate()
    local MainUI = nil ~= self.HostController and self.HostController:GetSubModuleSystem("MainUI") or nil
    self:RegisterRelationChangedDelegate(MainUI)
  end
  self:RefreshPSNOnlineState(Profile)
end

function lt_CSM_P_PlayerInfo:OnHidePlayerInfo()
  self:ClearSelfEntryRedDot()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:CloseProfileListMenu()
end

function lt_CSM_P_PlayerInfo:Destroy()
  if self.ShareSystem ~= nil then
    self.ShareSystem:CancelShareFlow(self)
  end
  self:CloseProfileListMenu()
  self:UnRegisterRightBottomListDelegate()
  self:ClearRightBottomClickHandles()
  self:UnRegisterRelationChangedDelegate()
  self:UnRegisterRemarkResultDelegate()
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.PlayerInfoWidget = nil
  self.CurProfile = nil
  self.bShowOnlineId = nil
  self.HostController = nil
  self:ClearSelfEntryRedDot()
  self.SelfEntryRedDotHandleMap = nil
  self.UtilFuncs = nil
  self.ShareSystem = nil
  self.RightBottomButtonList = nil
  self.RelationChangedBindID = nil
  self.RemarkResultBindID = nil
  if nil ~= self._delay_tick_handle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._delay_tick_handle)
    self._delay_tick_handle = nil
  end
end

function lt_CSM_P_PlayerInfo:RefreshPSNOnlineState(Profile)
  self.bShowOnlineId = false
  local PlayerInformation = self.PlayerInfoWidget and self.PlayerInfoWidget.PlayerInformation
  local OnlineOverlay = PlayerInformation and PlayerInformation.Overlay_Online
  local SpacerOnline = PlayerInformation and PlayerInformation.Spacer_Online
  if nil == OnlineOverlay or nil == SpacerOnline then
    return
  end
  OnlineOverlay:SetVisibility(UE.ESlateVisibility.Collapsed)
  SpacerOnline:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function lt_CSM_P_PlayerInfo:RefreshSelfEntryRedDot()
  if self.PlayerInfoWidget == nil or nil == self.UtilFuncs then
    return
  end
  self:ClearSelfEntryRedDot()
  self.SelfEntryRedDotHandleMap = self.SelfEntryRedDotHandleMap or {}
  if self.HideFunctionButtons then
    return
  end
  if nil == self.CurProfile or not self:IsSelfProfile() then
    return
  end
  local PlayerInformation = self.PlayerInfoWidget.PlayerInformation
  if nil == PlayerInformation then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if PlayerInformation.PlayerHead and PlayerInformation.PlayerHead.UMG_Common_RedDot then
    self.SelfEntryRedDotHandleMap.PlayerHead = self.UtilFuncs:RegisterTabRedDotWidget(RedDotClientConfigType.Socialization_Profile_HeadIconTab, PlayerInformation.PlayerHead.UMG_Common_RedDot)
  end
  if PlayerInformation.PlayerTitle and PlayerInformation.PlayerTitle.UMG_Common_RedDot then
    self.SelfEntryRedDotHandleMap.PlayerTitle = self.UtilFuncs:RegisterTabRedDotWidget(RedDotClientConfigType.Socialization_Profile_TitleTab, PlayerInformation.PlayerTitle.UMG_Common_RedDot)
  end
  if PlayerInformation.Btn_More and PlayerInformation.Btn_More.UMG_Common_RedDot then
    self.SelfEntryRedDotHandleMap.BtnMore = self.UtilFuncs:RegisterTabRedDotWidget(RedDotClientConfigType.Socialization_Profile_EditEntry, PlayerInformation.Btn_More.UMG_Common_RedDot)
  end
end

function lt_CSM_P_PlayerInfo:ClearSelfEntryRedDot()
  if self.SelfEntryRedDotHandleMap == nil then
    return
  end
  if nil ~= self.UtilFuncs then
    self.UtilFuncs:UnRegisterRedDotWidget(self.SelfEntryRedDotHandleMap.PlayerHead)
    self.UtilFuncs:UnRegisterRedDotWidget(self.SelfEntryRedDotHandleMap.PlayerTitle)
    self.UtilFuncs:UnRegisterRedDotWidget(self.SelfEntryRedDotHandleMap.BtnMore)
  end
  self.SelfEntryRedDotHandleMap = {}
end

function lt_CSM_P_PlayerInfo:RegisterRelationChangedDelegate(MainUI)
  if self.RelationChangedBindID ~= nil then
    return
  end
  if nil ~= MainUI and nil ~= MainUI.RegisterOnFriendRelationChangedDelegate then
    self.RelationChangedBindID = MainUI:RegisterOnFriendRelationChangedDelegate(self, self.OnFriendRelationChanged)
  end
end

function lt_CSM_P_PlayerInfo:UnRegisterRelationChangedDelegate()
  if self.RelationChangedBindID == nil then
    return
  end
  local MainUI = nil ~= self.HostController and self.HostController:GetSubModuleSystem("MainUI") or nil
  if nil ~= MainUI and nil ~= MainUI.UnRegisterOnFriendRelationChangedDelegate then
    MainUI:UnRegisterOnFriendRelationChangedDelegate(self.RelationChangedBindID)
  end
  self.RelationChangedBindID = nil
end

function lt_CSM_P_PlayerInfo:RegisterRemarkResultDelegate()
  if self.RemarkResultBindID ~= nil then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  if nil == Socialization or nil == Socialization.RegisterOnUpdateFriendRemarkNameResultDelegate then
    return
  end
  self.RemarkResultBindID = Socialization:RegisterOnUpdateFriendRemarkNameResultDelegate(self, self.OnUpdateFriendRemarkNameResult)
end

function lt_CSM_P_PlayerInfo:UnRegisterRemarkResultDelegate()
  if self.RemarkResultBindID == nil then
    return
  end
  local Socialization = self:GetOtherSubModule("Socialization")
  if nil ~= Socialization and nil ~= Socialization.UnRegisterOnUpdateFriendRemarkNameResultDelegate then
    Socialization:UnRegisterOnUpdateFriendRemarkNameResultDelegate(self.RemarkResultBindID)
  end
  self.RemarkResultBindID = nil
end

function lt_CSM_P_PlayerInfo:RegisterRightBottomListDelegate()
  local List = self.PlayerInfoWidget.UniFallView_List
  if nil == List then
    return
  end
  self:UnRegisterRightBottomListDelegate()
  self.Handle_RightBottomListInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(List.BP_OnEntryInitialized, self, self.OnRightBottomEntryInitialized)
  self.Handle_RightBottomListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(List.BP_OnEntryReleased, self, self.OnRightBottomEntryReleased)
end

function lt_CSM_P_PlayerInfo:UnRegisterRightBottomListDelegate()
  if self.Handle_RightBottomListInit then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Handle_RightBottomListInit)
    self.Handle_RightBottomListInit = nil
  end
  if self.Handle_RightBottomListReleased then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Handle_RightBottomListReleased)
    self.Handle_RightBottomListReleased = nil
  end
end

function lt_CSM_P_PlayerInfo:RegisterProfileListMenuCloseCallback(GFP)
  self.MenuGFP = GFP
  if nil ~= GFP and nil ~= GFP.RegisterFloatingWindowCloseCallBack then
    self.MenuCloseBindID = GFP:RegisterFloatingWindowCloseCallBack(self, self.OnProfileListMenuClosed)
  end
end

function lt_CSM_P_PlayerInfo:ClearProfileListMenuCloseCallback()
  if self.MenuCloseBindID and self.MenuGFP and self.MenuGFP.UnRegisterFloatingWindowCloseCallBack then
    self.MenuGFP:UnRegisterFloatingWindowCloseCallBack(self.MenuCloseBindID)
  end
  self.MenuCloseBindID = nil
end

function lt_CSM_P_PlayerInfo:RefreshName(Name)
  self:RefreshNameDisplay(Name)
end

function lt_CSM_P_PlayerInfo:RefreshNameDisplay(Name)
  if self.PlayerInfoWidget == nil or nil == self.CurProfile then
    return
  end
  local TextName = self.PlayerInfoWidget.PlayerInformation.PlayerName.Text_Name
  if self:IsSelfProfile() then
    if nil ~= Name then
      local Socialization = self:GetOtherSubModule("Socialization")
      local NameCode = nil ~= Socialization and nil ~= Socialization.GetPlayerNameCode and Socialization:GetPlayerNameCode() or 0
      TextName:SetText(string.format("%s#%04d", Name or "", NameCode))
    else
      TextName:SetText(self.CurProfile:GetNameWithCode())
    end
    return
  end
  local RemarkName = self:GetFriendRemarkName()
  if nil ~= RemarkName then
    TextName:SetText(string.format("%s(%s)", RemarkName, self.CurProfile:GetNameWithCode()))
  else
    TextName:SetText(self.CurProfile:GetNameWithCode())
  end
end

function lt_CSM_P_PlayerInfo:GetFriendRemarkName()
  local Profile = self.CurProfile
  if nil == Profile or type(Profile.UID) ~= "number" then
    return nil
  end
  local MainUI = nil ~= self.HostController and self.HostController:GetSubModuleSystem("MainUI") or nil
  if nil == MainUI or nil == MainUI.GetFriendRemarkName then
    return nil
  end
  return MainUI:GetFriendRemarkName(Profile.UID)
end

function lt_CSM_P_PlayerInfo:RefreshHeadIcon(HeadIconID)
  if self.IconLoader == nil or nil == self.PlayerInfoWidget or nil == self.UtilFuncs then
    return
  end
  local PlayerHead = self.PlayerInfoWidget.PlayerInformation.PlayerHead
  local HeadIconRow = self.UtilFuncs:GetHeadTableRowByID(HeadIconID)
  if nil ~= HeadIconRow then
    self.UtilFuncs:SetHeadIcon(self.IconLoader, self, HeadIconRow, PlayerHead)
  end
end

function lt_CSM_P_PlayerInfo:RefreshHeadFrame(HeadFrameID)
  if self.IconLoader == nil or nil == self.PlayerInfoWidget or nil == self.UtilFuncs then
    return
  end
  local PlayerHead = self.PlayerInfoWidget.PlayerInformation.PlayerHead
  local HeadFrameRow = self.UtilFuncs:GetHeadFrameTableRowByID(HeadFrameID)
  if nil ~= HeadFrameRow then
    self.UtilFuncs:SetHeadFrame(self.IconLoader, self, HeadFrameRow, PlayerHead)
  end
end

function lt_CSM_P_PlayerInfo:RefreshTitle(TitleID)
  if self.IconLoader == nil or nil == self.PlayerInfoWidget or nil == self.UtilFuncs then
    return
  end
  local PlayerTitle = self.PlayerInfoWidget.PlayerInformation.PlayerTitle
  local TitleRow = self.UtilFuncs:GetTitleTableRowByID(TitleID)
  if nil == TitleRow then
    PlayerTitle:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  PlayerTitle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  PlayerTitle.Text_Title:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(TitleRow.Text))
  self.UtilFuncs:SetTitleBg(self.IconLoader, self, TitleRow, PlayerTitle)
end

function lt_CSM_P_PlayerInfo:RefreshDecoration(DecorationID, BgWidgetBP)
  if self.IconLoader == nil or nil == self.UtilFuncs or nil == BgWidgetBP then
    return
  end
  BgWidgetBP.CanvasPanel_PC:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  BgWidgetBP.CanvasPanel_Mobile:SetVisibility(UE.ESlateVisibility.Collapsed)
  local DecorationRow = self.UtilFuncs:GetDecorationTableRowByID(DecorationID)
  if nil ~= DecorationRow then
    self.UtilFuncs:InitDecorationHUDImg(self.IconLoader, self, DecorationRow, BgWidgetBP)
  end
end

function lt_CSM_P_PlayerInfo:InitDecorationHUDImg(Profile, BgWidgetBP)
  self:RefreshDecoration(Profile and Profile.DecorationID, BgWidgetBP)
end

function lt_CSM_P_PlayerInfo:RefreshIntroduction(Introduction)
  self:RefreshIntroductionDisplay(Introduction)
end

function lt_CSM_P_PlayerInfo:RefreshIntroductionDisplay(Introduction)
  if self.PlayerInfoWidget == nil then
    return
  end
  local bSelf = self:IsSelfProfile()
  local bHasContent = type(Introduction) == "string" and "" ~= Introduction
  if not bSelf then
    local Socialization = self:GetOtherSubModule("Socialization")
    if nil ~= Socialization and nil ~= Socialization.IsPSCommunicationRestricted and Socialization:IsPSCommunicationRestricted() == true then
      self.PlayerInfoWidget.Overlay_0:SetVisibility(UE.ESlateVisibility.Collapsed)
      return
    end
  end
  self.PlayerInfoWidget.Overlay_0:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local bShowPersonalSignatureButton = not self.HideFunctionButtons and bSelf
  self.PlayerInfoWidget.PersonalSignature.Img_Icon:SetVisibility(bShowPersonalSignatureButton and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if bHasContent then
    self.PlayerInfoWidget.PersonalSignature.Text_Content:SetText(Introduction)
  elseif bSelf then
    self.PlayerInfoWidget.PersonalSignature.Text_Content:SetText(self:localizationTextByKey("InputPlayerDecision") or "")
  else
    self.PlayerInfoWidget.PersonalSignature.Text_Content:SetText(self:localizationTextByKey("TempNoDecision") or "")
  end
end

function lt_CSM_P_PlayerInfo:RefreshCharacterList(CharacterDataList)
  local bSelf = self:IsSelfProfile()
  local CharacterRareToSwitchMap = {
    [4] = 1,
    [5] = 2
  }
  for i = 1, 3 do
    local curCharacterBox = self.PlayerInfoWidget.PlayerInformation and self.PlayerInfoWidget.PlayerInformation["ProfileItem0" .. i]
    if nil ~= curCharacterBox then
      curCharacterBox.WidgetSwitcher_Line:SetActiveWidgetIndex(i - 1)
      local bHasData = nil ~= CharacterDataList and nil ~= CharacterDataList[i] and nil ~= CharacterDataList[i].CharacterData
      local Visible, Hidden, noHit = UE.ESlateVisibility.SelfHitTestInvisible, UE.ESlateVisibility.Collapsed, UE.ESlateVisibility.HitTestInvisible
      curCharacterBox:SetVisibility(bSelf and Visible or noHit)
      curCharacterBox.Img_HaveHover:SetVisibility(bHasData and Visible or Hidden)
      curCharacterBox.Img_NormalHover:SetVisibility(bHasData and Hidden or Visible)
      curCharacterBox.CanvasPanel_Item:SetVisibility(bHasData and Visible or Hidden)
      curCharacterBox.Img_HaveBg:SetVisibility(bHasData and Visible or Hidden)
      curCharacterBox.Img_NormalBg:SetVisibility(bHasData and Hidden or Visible)
      curCharacterBox.WidgetSwitcher_State:SetActiveWidgetIndex(not (bHasData or bSelf) and 1 or 0)
      curCharacterBox.WidgetSwitcher_Level:SetActiveWidgetIndex(0)
      curCharacterBox.Btn_ClickArea:SetVisibility(bSelf and UE.ESlateVisibility.Visible or Hidden)
      self:SetCharacterBoxStarCount(0, curCharacterBox)
      if bHasData then
        local DisplayCharacter = CharacterDataList[i]
        local CharacterData = DisplayCharacter.CharacterData
        local CurLevelIconIndex = CharacterRareToSwitchMap[CharacterData.Rare_Type] or 0
        curCharacterBox.WidgetSwitcher_Level:SetActiveWidgetIndex(CurLevelIconIndex)
        local CardLargeIconPath = CharacterData and CharacterData:GetCardLargeIcon() or nil
        self.UtilFuncs:LoadAssetIcon(self.IconLoader, self, CardLargeIconPath, curCharacterBox, "Img_Item")
        self:SetCharacterBoxStarCount(DisplayCharacter:GetConstellation(), curCharacterBox)
      end
    end
  end
end

function lt_CSM_P_PlayerInfo:SetCharacterBoxStarCount(count, CharacterBoxWidget)
  if nil == CharacterBoxWidget then
    return
  end
  local constellation = count or 0
  local bHasStar = constellation > 0
  CharacterBoxWidget.Overlay_Constellation:SetVisibility(bHasStar and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  for i = 1, 6 do
    local ConstellationImg = CharacterBoxWidget[string.format("Img_Constellation%02d", i)]
    if ConstellationImg then
      ConstellationImg:SetVisibility(i <= constellation and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
    end
  end
end

function lt_CSM_P_PlayerInfo:OnFriendRelationChanged(PlayerUID, Flag)
  if self.CurProfile == nil or nil == self.PlayerInfoWidget then
    return
  end
  if type(PlayerUID) ~= "number" or self.CurProfile.UID ~= PlayerUID then
    return
  end
  self:RefreshRelationDependentUI()
end

function lt_CSM_P_PlayerInfo:RefreshRelationDependentUI()
  if self.PlayerInfoWidget == nil or nil == self.CurProfile then
    return
  end
  self:RefreshNameDisplay()
  self:RefreshCharacterList(self.CurProfile.DisplayCharacterList)
  self:RefreshIntroductionDisplay(self.CurProfile.Introduction)
  self:UpdateRightBottomButtons()
  self:RefreshButtonsByRelation()
  self:RefreshInformationNavigationContextID()
end

function lt_CSM_P_PlayerInfo:OnUpdateFriendRemarkNameResult(UID, bSuccess)
  if self.CurProfile == nil or nil == self.PlayerInfoWidget then
    return
  end
  local bOk = true == bSuccess or 1 == tonumber(bSuccess)
  if not bOk then
    return
  end
  local TargetUID = tonumber(UID)
  if nil == TargetUID or self.CurProfile.UID ~= TargetUID then
    return
  end
  self:RefreshNameDisplay()
end

function lt_CSM_P_PlayerInfo:IsSelfProfile()
  local Profile = self.CurProfile
  return nil ~= Profile and type(Profile.UID) == "number" and Profile.UID == _SP.NetWork:GetPlayerUID()
end

function lt_CSM_P_PlayerInfo:GetRelationFlagForUI()
  if self:IsSelfProfile() then
    return ProtoCommMacroEnum.EnmFriendRelationFlag.FRIEND_RELATION_SELF
  end
  local MainUI = self.HostController ~= nil and self.HostController:GetSubModuleSystem("MainUI") or nil
  if nil == MainUI or nil == MainUI.GetRelationFlag then
    return nil
  end
  local Profile = self.CurProfile
  return MainUI:GetRelationFlag(nil ~= Profile and Profile.UID or nil)
end

function lt_CSM_P_PlayerInfo:RefreshButtonsByRelation()
  if self.HideFunctionButtons then
    return
  end
  local bSelf = self:IsSelfProfile()
  local Visibility = bSelf and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.HitTestInvisible
  self.PlayerInfoWidget.PersonalSignature:SetVisibility(Visibility)
  self.PlayerInfoWidget.PlayerInformation.PlayerHead:SetVisibility(Visibility)
  self.PlayerInfoWidget.PlayerInformation.PlayerName:SetVisibility(Visibility)
end

function lt_CSM_P_PlayerInfo:UpdateRightBottomButtons()
  local Switcher = self.PlayerInfoWidget.WidgetSwitcher_BtnState
  if nil == Switcher then
    return
  end
  if self.HideFunctionButtons then
    return
  end
  local BtnState = self:GetRightBottomBtnState()
  if nil == BtnState then
    Switcher:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Switcher:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Switcher:SetActiveWidgetIndex(BtnState)
  local CollapsedAddFriendBtn = 1 == BtnState
  if self.PlayerInfoWidget.Btn_AddFriend.Btn_ClickArea then
    self.PlayerInfoWidget.Btn_AddFriend.Btn_ClickArea:SetVisibility(CollapsedAddFriendBtn and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  end
  if 2 == BtnState then
    self:RefreshRightBottomList()
  end
end

function lt_CSM_P_PlayerInfo:RefreshInformationNavigationContextID()
  if not self.PlayerInfoWidget.PlayerInformation then
    return
  end
  local bSelf = self:IsSelfProfile()
  local contextID = bSelf and 0 or 1
  _SP.UIManager:SetNavigationContextId(self.PlayerInfoWidget.PlayerInformation, contextID, false)
end

function lt_CSM_P_PlayerInfo:OpenProfileListMenu(MoreWidget)
  local Profile = self.CurProfile
  if nil == Profile or nil == Profile.UID then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OpenProfileListMenu] CurProfile missing")
    return
  end
  local Anchor = MoreWidget and (MoreWidget.Slot_Right or MoreWidget)
  if nil == Anchor then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OpenProfileListMenu] anchor missing")
    return
  end
  local FriendRelationFlag = ProtoCommMacroEnum.EnmFriendRelationFlag
  local MainUI = nil ~= self.HostController and self.HostController:GetSubModuleSystem("MainUI") or nil
  local PrimaryFlag = nil ~= MainUI and MainUI:GetPrimaryRelationFlag(Profile.UID) or nil
  local bIsEditMenu = nil ~= FriendRelationFlag and PrimaryFlag == FriendRelationFlag.FRIEND_RELATION_SELF
  local MenuItemList
  local ProfileMenuOptionList = self:GetProfileMenuOptionList()
  if nil ~= ProfileMenuOptionList and nil ~= PrimaryFlag then
    MenuItemList = ProfileMenuOptionList[PrimaryFlag]
  end
  if nil == MenuItemList then
    return
  end
  local FilterCommon = self:GetOtherSubModule("FilterCommon")
  local CommonListMenuAction = FilterCommon and FilterCommon.SubModuleConfig and FilterCommon.SubModuleConfig.CommonListMenuAction
  local ActionToConfigID
  if bIsEditMenu then
    ActionToConfigID = self:GetProfileEditMenuAction()
  else
    ActionToConfigID = CommonListMenuAction
  end
  if type(ActionToConfigID) ~= "table" then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OpenProfileListMenu] menu action mapping missing, bIsEditMenu=%s", tostring(bIsEditMenu))
    return
  end
  local OptionList = {}
  local RedDotInfoList = {}
  for _, MenuItem in ipairs(MenuItemList) do
    if MenuItem.Action == "ViewPSCard" and not self.bShowOnlineId then
    else
      local ConfigID
      if MenuItem.Action == "ViewPSCard" then
        ConfigID = CommonListMenuAction and CommonListMenuAction.ViewPSCard
      else
        ConfigID = ActionToConfigID[MenuItem.Action]
      end
      if nil ~= ConfigID then
        local ListIndex = _SP.SPUtil.CountTableNum(OptionList) + 1
        OptionList[ListIndex] = ConfigID
        if nil ~= MenuItem.RedDotType then
          RedDotInfoList[ListIndex] = {
            RedDotConfigType = MenuItem.RedDotType
          }
        end
      end
    end
  end
  if 0 == _SP.SPUtil.CountTableNum(OptionList) then
    return
  end
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if not GFP or not GFP.AddFloatingWindowToTarget then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OpenProfileListMenu] GlobalFloatingPrompt missing")
    return
  end
  self:CloseProfileListMenu()
  self:RegisterProfileListMenuCloseCallback(GFP)
  local CommonListSystem = FilterCommon and FilterCommon.GetSubModuleSystem and FilterCommon:GetSubModuleSystem("CommonList")
  local Socialization = self:GetOtherSubModule("Socialization")
  local FriendData = Socialization and Socialization.GetFriendData and Socialization:GetFriendData(Profile.UID)
  local MenuData = FriendData or {Profile = Profile}
  GFP:AddFloatingWindowToTarget(Anchor, 10004, {
    DisplayDirectionType = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.Right
  }, {
    OptionList = OptionList,
    RedDotInfoList = RedDotInfoList,
    OnOptionSelected = function(ConfigID)
      if nil ~= CommonListMenuAction and ConfigID == CommonListMenuAction.ViewPSCard then
        if CommonListSystem and CommonListSystem.OnViewPSCardSelected then
          CommonListSystem:OnViewPSCardSelected(MenuData)
        end
        return
      end
      if bIsEditMenu then
        self:OnProfileEditActionSelected(ConfigID)
        return
      end
      if nil == CommonListMenuAction then
        _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OpenProfileListMenu] CommonListMenuAction missing")
        return
      end
      if ConfigID == CommonListMenuAction.Chat then
        self:RequestInitiateChatWithFriend(Profile.UID)
        return
      end
      if not CommonListSystem then
        return
      end
      if ConfigID == CommonListMenuAction.EditRemark then
        if CommonListSystem.OnEditRemarkSelected then
          local ViewModel = self.HostController and self.HostController.ViewModel
          CommonListSystem:OnEditRemarkSelected(MenuData, ViewModel and ViewModel.ViewModelID)
        end
      elseif ConfigID == CommonListMenuAction.AddBlacklist then
        if CommonListSystem.OnAddBlacklistSelected then
          local MainUI = nil ~= self.HostController and self.HostController.GetSubModuleSystem and self.HostController:GetSubModuleSystem("MainUI") or nil
          local AddChannel = nil ~= MainUI and nil ~= MainUI.GetFriendBlackAddChannel and MainUI:GetFriendBlackAddChannel() or nil
          CommonListSystem:OnAddBlacklistSelected(MenuData, AddChannel)
        end
      elseif ConfigID == CommonListMenuAction.RemoveFriend then
        if CommonListSystem.OnRemoveFriendSelected then
          CommonListSystem:OnRemoveFriendSelected(MenuData)
        end
      elseif ConfigID == CommonListMenuAction.Report and CommonListSystem.OnReportPopupSelected then
        local ViewModel = self.HostController and self.HostController.ViewModel
        CommonListSystem:OnReportPopupSelected(MenuData, ViewModel and ViewModel.ViewModelID)
      end
    end
  })
end

function lt_CSM_P_PlayerInfo:OnProfileEditActionSelected(ConfigID)
  local FriendRelationFlag = ProtoCommMacroEnum.EnmFriendRelationFlag
  local ProfileMenuOptionList = self:GetProfileMenuOptionList()
  local SelfMenuList = FriendRelationFlag and ProfileMenuOptionList and ProfileMenuOptionList[FriendRelationFlag.FRIEND_RELATION_SELF] or nil
  local ProfileEditMenuAction = self:GetProfileEditMenuAction()
  if nil == SelfMenuList or type(ProfileEditMenuAction) ~= "table" then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OnProfileEditActionSelected] Self menu config missing, ConfigID=%s", tostring(ConfigID))
    return
  end
  local MenuItem
  for _, Item in ipairs(SelfMenuList) do
    if ProfileEditMenuAction[Item.Action] == ConfigID then
      MenuItem = Item
      break
    end
  end
  if nil == MenuItem then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OnProfileEditActionSelected] unknown ConfigID=%s", tostring(ConfigID))
    return
  end
  local Action = MenuItem.Action
  local MainUISystem = self.HostController:GetSubModuleSystem("MainUI")
  if nil == MainUISystem then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OnProfileEditActionSelected] MainUISystem is nil")
    return
  end
  if "Introduction" == Action then
    self:DelayOpenPersonalSignature()
  elseif "Rename" == Action then
    MainUISystem:OpenRenameSystem("Self")
  elseif "ReParentName" == Action then
    MainUISystem:OpenRenameSystem("Parent")
  else
    MainUISystem:OpenProfileEditUI(Action)
  end
end

function lt_CSM_P_PlayerInfo:OnProfileListMenuClosed()
  self:ClearProfileListMenuCloseCallback()
  self.MenuGFP = nil
end

function lt_CSM_P_PlayerInfo:CheckCanEditProfile()
  local MainUI = self.HostController ~= nil and self.HostController:GetSubModuleSystem("MainUI") or nil
  if nil == MainUI or nil == MainUI.CheckCanEditProfile then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:CheckCanEditProfile] MainUI or CheckCanEditProfile missing, block edit")
    return false
  end
  return MainUI:CheckCanEditProfile()
end

function lt_CSM_P_PlayerInfo:OpenChangeDisplay()
  if not self:CheckCanEditProfile() then
    return
  end
  self:OpenProfileWidget("UMG_Profile_ChangeDisplay")
end

function lt_CSM_P_PlayerInfo:DelayOpenPersonalSignature()
  if self._delay_tick_handle ~= nil then
    return
  end
  self._delay_tick_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OpenPersonalSignature)
end

function lt_CSM_P_PlayerInfo:OpenPersonalSignature()
  if self._delay_tick_handle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._delay_tick_handle)
    self._delay_tick_handle = nil
  end
  if not self:CheckCanEditProfile() then
    return
  end
  self:OpenProfileWidget("UMG_Profile_PersonalSignature_Popup")
end

function lt_CSM_P_PlayerInfo:OnClickPlayerTitle()
  local MainUI = self.HostController ~= nil and self.HostController:GetSubModuleSystem("MainUI") or nil
  if nil == MainUI then
    return
  end
  if self:IsSelfProfile() then
    if nil ~= MainUI.OpenProfileEditUI then
      MainUI:OpenProfileEditUI("Title")
    end
    return
  end
  local TitleID = nil ~= self.CurProfile and self.CurProfile.TitleID or nil
  if nil ~= MainUI.OpenTitleItemDetail then
    MainUI:OpenTitleItemDetail(TitleID)
  end
end

function lt_CSM_P_PlayerInfo:RequestInitiateChatWithFriend(PeerRoleID)
  local MainUI = self.HostController ~= nil and self.HostController:GetSubModuleSystem("MainUI") or nil
  if nil ~= MainUI and nil ~= MainUI.RequestInitiateChatWithFriend then
    MainUI:RequestInitiateChatWithFriend(PeerRoleID)
  else
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:RequestInitiateChatWithFriend] MainUI missing")
  end
end

function lt_CSM_P_PlayerInfo:CloseProfileListMenu()
  local GFP = self.MenuGFP
  if GFP and GFP.CloseFloatingWindow then
    GFP:CloseFloatingWindow()
  end
  self:OnProfileListMenuClosed()
end

function lt_CSM_P_PlayerInfo:RequestAddFriend()
  local Profile = self.CurProfile
  if nil == Profile or type(Profile.UID) ~= "number" then
    return
  end
  if self:IsSelfProfile() then
    return
  end
  local MainUI = nil ~= self.HostController and self.HostController:GetSubModuleSystem("MainUI") or nil
  if nil ~= MainUI and nil ~= MainUI.Request_ApplyFriend then
    MainUI:Request_ApplyFriend(Profile.UID)
  else
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:RequestAddFriend] MainUI or Request_ApplyFriend missing")
  end
end

function lt_CSM_P_PlayerInfo:GetRightBottomBtnState()
  if self:IsSelfProfile() then
    return 2
  end
  local FriendRelationFlag = ProtoCommMacroEnum.EnmFriendRelationFlag
  if nil == FriendRelationFlag then
    return nil
  end
  local Flag = self:GetRelationFlagForUI()
  if type(Flag) ~= "number" then
    return 0
  end
  if 0 ~= Flag & FriendRelationFlag.FRIEND_RELATION_FRIEND then
    return nil
  end
  if 0 ~= Flag & FriendRelationFlag.FRIEND_RELATION_IN_BLACKLIST then
    return nil
  end
  if 0 ~= Flag & FriendRelationFlag.FRIEND_RELATION_SENT_APPLY then
    return 1
  end
  return 0
end

function lt_CSM_P_PlayerInfo:GetRightBottomButtonConfig()
  local SubModuleConfig = self:GetSubModuleConfig()
  local Config = SubModuleConfig and SubModuleConfig.RightBottomButtonList
  return type(Config) == "table" and Config or {}
end

function lt_CSM_P_PlayerInfo:RefreshRightBottomList()
  local List = self.PlayerInfoWidget.UniFallView_List
  if nil == List then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:RefreshRightBottomList] UniFallView_List missing")
    return
  end
  self.RightBottomButtonList = self:GetRightBottomButtonConfig()
  if nil == self.RightBottomButtonList or _SP.SPUtil.CountTableNum(self.RightBottomButtonList) < 1 then
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:RefreshRightBottomList] RightBottomButtonList is nil")
    self.PlayerInfoWidget.WidgetSwitcher_BtnState:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  List:ClearItems()
  List:BP_SetListItems(_SP.SPUtil.CountTableNum(self.RightBottomButtonList))
end

function lt_CSM_P_PlayerInfo:OnRightBottomEntryInitialized(DelegateID, Index, EntryWidget)
  if nil == EntryWidget or nil == self.RightBottomButtonList then
    return
  end
  local EntryIndex = Index + 1
  local ButtonConfig = self.RightBottomButtonList[EntryIndex]
  if nil == ButtonConfig then
    return
  end
  if EntryWidget.Text_Info and ButtonConfig.Name then
    EntryWidget.Text_Info:SetText(ButtonConfig.Name)
  end
  if nil ~= EntryWidget.Img_Icon and nil ~= self.IconLoader and nil ~= self.UtilFuncs then
    self.UtilFuncs:LoadAssetIcon(self.IconLoader, self, ButtonConfig.IconPath, EntryWidget, "Img_Icon")
  end
  if EntryWidget.Btn_ClickArea and EntryWidget.Btn_ClickArea.OnClicked then
    self:ReleaseRightBottomEntryClick(EntryIndex)
    self.RightBottomClickHandles = self.RightBottomClickHandles or {}
    self.RightBottomClickHandles[EntryIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Btn_ClickArea.OnClicked, self, self.OnRightBottomButtonClicked, ButtonConfig.Action)
  end
  self:ReleaseRightBottomEntryRedDot(EntryIndex)
  if nil ~= ButtonConfig.RedDotType and nil ~= EntryWidget.UMG_Common_RedDot and nil ~= self.UtilFuncs then
    self.RightBottomRedDotHandleMap = self.RightBottomRedDotHandleMap or {}
    self.RightBottomRedDotHandleMap[EntryIndex] = self.UtilFuncs:RegisterTabRedDotWidget(ButtonConfig.RedDotType, EntryWidget.UMG_Common_RedDot)
  end
end

function lt_CSM_P_PlayerInfo:OnRightBottomEntryReleased(DelegateID, Index)
  if nil ~= Index then
    self:ReleaseRightBottomEntryClick(Index + 1)
    self:ReleaseRightBottomEntryRedDot(Index + 1)
  end
end

function lt_CSM_P_PlayerInfo:ReleaseRightBottomEntryClick(Index)
  if self.RightBottomClickHandles and self.RightBottomClickHandles[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RightBottomClickHandles[Index])
    self.RightBottomClickHandles[Index] = nil
  end
end

function lt_CSM_P_PlayerInfo:ReleaseRightBottomEntryRedDot(Index)
  if self.RightBottomRedDotHandleMap and self.RightBottomRedDotHandleMap[Index] then
    if self.UtilFuncs ~= nil then
      self.UtilFuncs:UnRegisterRedDotWidget(self.RightBottomRedDotHandleMap[Index])
    end
    self.RightBottomRedDotHandleMap[Index] = nil
  end
end

function lt_CSM_P_PlayerInfo:ClearRightBottomClickHandles()
  for _, BindID in pairs(self.RightBottomClickHandles or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.RightBottomClickHandles = nil
  for Index in pairs(self.RightBottomRedDotHandleMap or {}) do
    self:ReleaseRightBottomEntryRedDot(Index)
  end
  self.RightBottomRedDotHandleMap = nil
end

function lt_CSM_P_PlayerInfo:OnRightBottomButtonClicked(DelegateID, Action)
  if "EditDecoration" == Action then
    local MainUI = self.HostController:GetSubModuleSystem("MainUI")
    if MainUI and MainUI.OpenProfileEditUI then
      MainUI:OpenProfileEditUI("Decoration")
    else
      _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OnRightBottomButtonClicked] MainUI missing, Action=%s", tostring(Action))
    end
  elseif "HideUI" == Action then
    if self.HostController ~= nil and nil ~= self.HostController.HideProfileUI then
      self.HostController:HideProfileUI()
    else
      self:UpdateProfileContentVis(false)
    end
  elseif "Share" == Action then
    if nil ~= self.ShareSystem then
      self.ShareSystem:StartShareFlow(self)
    end
  elseif "SocialSetting" == Action then
    local Config = self:GetSubModuleConfig()
    if nil ~= Config then
      _SP.SystemFunctionController:ExecuteSystemJump(Config.SettingsJumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
    end
  else
    _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OnRightBottomButtonClicked] unknown Action=%s", tostring(Action))
  end
end

function lt_CSM_P_PlayerInfo:UpdateProfileContentVis(Visible)
  if Visible then
    self.PlayerInfoWidget.PlayerInformation:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.PlayerInfoWidget.CanvasPanel_Right:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.PlayerInfoWidget.SPButton_FullScreen:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.PlayerInfoWidget.PlayerInformation:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    self.PlayerInfoWidget.CanvasPanel_Right:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    self.PlayerInfoWidget.SPButton_FullScreen:SetVisibility(UE.ESlateVisibility.Visible)
  end
end

function lt_CSM_P_PlayerInfo:GetProfileMenuOptionList()
  local Config = self:GetSubModuleConfig()
  return Config and Config.ProfileMenuOptionList or nil
end

function lt_CSM_P_PlayerInfo:GetProfileEditMenuAction()
  local Config = self:GetSubModuleConfig()
  return Config and Config.ProfileEditMenuAction or nil
end

function lt_CSM_P_PlayerInfo:GetOtherSubModule(SubModuleName)
  if self.HostController ~= nil then
    return self.HostController:GetOtherSubModule(SubModuleName)
  end
  return nil
end

function lt_CSM_P_PlayerInfo:localizationTextByKey(key)
  local Config = self:GetSubModuleConfig()
  local PlayerInfoText = Config and Config.PlayerInfoLocalizationText or nil
  local text_id = PlayerInfoText and PlayerInfoText[key] or nil
  return nil ~= text_id and _SP.MultiLanguageManager:GetLanguageTransData(text_id) or nil
end

function lt_CSM_P_PlayerInfo:GetSubModuleConfig()
  local HostController = self.HostController
  return HostController and HostController.ParentSubModule.SubModuleConfig or nil
end

function lt_CSM_P_PlayerInfo:OpenProfileWidget(WidgetName)
  if self.HostController then
    self.HostController.ViewModel:OpenWidget(WidgetName)
    return true
  end
  _SP.Logger.LogWarn("[lt_CSM_P_PlayerInfo:OpenProfileWidget] ViewModel missing, WidgetName=%s", tostring(WidgetName))
  return false
end

return lt_CSM_P_PlayerInfo
