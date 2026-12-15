local c_UMG_Profile_PlayerMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_PlayerMain:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BeInHide = false
end

function c_UMG_Profile_PlayerMain:OnUnInitialize()
  if self._FadeOutTimerHandle ~= nil and nil ~= self.ViewModel then
    self.ViewModel:ClearTimer(self._FadeOutTimerHandle)
    self._FadeOutTimerHandle = nil
  end
  self:UnRegisterProfileChangedDelegate()
  if self.PlayerInfoLogic then
    self.PlayerInfoLogic:Destroy()
    self.PlayerInfoLogic = nil
  end
end

function c_UMG_Profile_PlayerMain:OnShow()
  local PlayerInfoWidget = self.WidgetBP.PlayerInfo
  if nil == PlayerInfoWidget then
    return
  end
  self:PlayFadeInAnim(PlayerInfoWidget)
  if nil == self.PlayerInfoLogic then
    self.PlayerInfoLogic = _SP.MakeClass("Module/CommonSubModule/SubModule_Profile/Controller/lt_CSM_P_PlayerInfo"):New()
    self.PlayerInfoLogic:InitPlayerInfo(PlayerInfoWidget, self)
  end
  self:RegisterProfileChangedDelegate()
  self:RefreshProfile()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1011200019)
  if self.BeInHide then
    self:RestoreProfileUI()
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_Profile_PlayerMain:OnHidden()
  self:UnRegisterProfileChangedDelegate()
  if self.PlayerInfoLogic then
    self.PlayerInfoLogic:OnHidePlayerInfo()
  end
end

function c_UMG_Profile_PlayerMain:RefreshProfile()
  if self.PlayerInfoLogic == nil then
    return
  end
  local MainUI = self:GetSubModuleSystem("MainUI")
  local Profile = MainUI and MainUI:GetProfileData()
  if nil == Profile then
    return
  end
  self.PlayerInfoLogic:RefreshPlayerInfo(Profile)
  self.PlayerInfoLogic:RefreshSelfEntryRedDot()
  self.PlayerInfoLogic:InitDecorationHUDImg(Profile, self.WidgetBP.PlayerbBg)
end

function c_UMG_Profile_PlayerMain:PlayFadeInAnim(PlayerInfoWidget)
  if PlayerInfoWidget.Fade_In ~= nil then
    PlayerInfoWidget:PlayAnimation(PlayerInfoWidget.Fade_In, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  else
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerMain:PlayFadeInAnim PlayerInfoWidget.Fade_In is nil")
  end
  local PlayerInformationWidget = PlayerInfoWidget.PlayerInformation
  if PlayerInformationWidget and PlayerInformationWidget.Fade_In ~= nil then
    PlayerInformationWidget:PlayAnimation(PlayerInformationWidget.Fade_In, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  else
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerMain:PlayFadeInAnim PlayerInformationWidget or PlayerInformationWidget.Fade_In is nil")
  end
  local PlayerbBgWidget = self.WidgetBP.PlayerbBg
  if PlayerbBgWidget and PlayerbBgWidget.Fade_In ~= nil then
    PlayerbBgWidget:PlayAnimation(PlayerbBgWidget.Fade_In, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  else
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerMain:PlayFadeInAnim PlayerbBgWidget or PlayerbBgWidget.Fade_In is nil")
  end
  local PlayerbFgWidget = self.WidgetBP.PlayerbFg
  if PlayerbFgWidget and PlayerbFgWidget.Fade_In ~= nil then
    PlayerbFgWidget:PlayAnimation(PlayerbFgWidget.Fade_In, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  else
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerMain:PlayFadeInAnim PlayerbFgWidget or PlayerbFgWidget.Fade_In is nil")
  end
end

function c_UMG_Profile_PlayerMain:Common_Out_OnAnimationEnd()
  local WidgetBP = self.WidgetBP
  if nil == WidgetBP then
    c_UMG_Profile_PlayerMain.Super.Common_Out_OnAnimationEnd(self)
    return
  end
  local PlayerInfoWidget = WidgetBP.PlayerInfo
  local PlayerInformationWidget = PlayerInfoWidget and PlayerInfoWidget.PlayerInformation
  local MaxEndTime = 0
  for _, Widget in pairs({
    PlayerInfoWidget,
    PlayerInformationWidget,
    WidgetBP.PlayerbBg,
    WidgetBP.PlayerbFg
  }) do
    if nil ~= Widget and nil ~= Widget.Fade_Out then
      Widget:PlayAnimation(Widget.Fade_Out, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
      local EndTime = Widget.Fade_Out:GetEndTime()
      if MaxEndTime < EndTime then
        MaxEndTime = EndTime
      end
    end
  end
  if MaxEndTime <= 0 then
    c_UMG_Profile_PlayerMain.Super.Common_Out_OnAnimationEnd(self)
    return
  end
  self._FadeOutTimerHandle = self.ViewModel:StartTimer_Callback(MaxEndTime, self, self.OnFadeOutAllEnd)
end

function c_UMG_Profile_PlayerMain:OnFadeOutAllEnd()
  self._FadeOutTimerHandle = nil
  c_UMG_Profile_PlayerMain.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Profile_PlayerMain:RegisterProfileChangedDelegate()
  if self.ProfileChangedBindID ~= nil then
    return
  end
  local MainUI = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUI and nil ~= MainUI.RegisterOnPlayerProfileChangedDelegate then
    self.ProfileChangedBindID = MainUI:RegisterOnPlayerProfileChangedDelegate(self, self.OnPlayerProfileChanged)
  end
end

function c_UMG_Profile_PlayerMain:UnRegisterProfileChangedDelegate()
  if self.ProfileChangedBindID == nil then
    return
  end
  local MainUI = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUI and nil ~= MainUI.UnRegisterOnPlayerProfileChangedDelegate then
    MainUI:UnRegisterOnPlayerProfileChangedDelegate(self.ProfileChangedBindID)
  end
  self.ProfileChangedBindID = nil
end

function c_UMG_Profile_PlayerMain:OnPlayerProfileChanged(element_key, new_value)
  self:RefreshElement(element_key, new_value)
end

function c_UMG_Profile_PlayerMain:RefreshElement(element_key, new_value)
  if self.PlayerInfoLogic == nil then
    return
  end
  local Logic = self.PlayerInfoLogic
  if "Name" == element_key then
    Logic:RefreshName(new_value)
  elseif "HeadIcon" == element_key then
    Logic:RefreshHeadIcon(new_value)
  elseif "HeadFrame" == element_key then
    Logic:RefreshHeadFrame(new_value)
  elseif "Title" == element_key then
    Logic:RefreshTitle(new_value)
  elseif "Decoration" == element_key then
    Logic:RefreshDecoration(new_value, self.WidgetBP.PlayerbBg)
  elseif "Introduction" == element_key then
    Logic:RefreshIntroduction(new_value)
  elseif "DisplayCharacters" == element_key then
    Logic:RefreshCharacterList(new_value)
  end
end

function c_UMG_Profile_PlayerMain:HideProfileUI()
  if self.BeInHide == true then
    return
  end
  self.BeInHide = true
  local PlayerInfoWidget = self.WidgetBP.PlayerInfo
  if PlayerInfoWidget.PreviewAnim ~= nil then
    PlayerInfoWidget:PlayAnimation(PlayerInfoWidget.PreviewAnim, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  else
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerMain:HideProfileUI PlayerInfo.PreviewAnim is nil")
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", UE.ESlateVisibility.Hidden)
  if nil ~= self.PlayerInfoLogic then
    self.PlayerInfoLogic:UpdateProfileContentVis(false)
  end
end

function c_UMG_Profile_PlayerMain:RestoreProfileUI()
  if self.BeInHide == false then
    return
  end
  self.BeInHide = false
  local PlayerInfoWidget = self.WidgetBP.PlayerInfo
  if PlayerInfoWidget.PreviewAnim ~= nil then
    PlayerInfoWidget:PlayAnimation(PlayerInfoWidget.PreviewAnim, 0, 1, UE.EUMGSequencePlayMode.Reverse, 1.0)
  else
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerMain:RestoreProfileUI PlayerInfo.PreviewAnim is nil")
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if nil ~= self.PlayerInfoLogic then
    self.PlayerInfoLogic:UpdateProfileContentVis(true)
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PlayerInformation_PlayerName_Btn_ClickArea_OnClicked()
  _SP.SystemFunctionController:SwitchDependentGroup("RenameUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RenameUI")
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PlayerInformation_Btn_More_ButtonClickedEvent()
  local PlayerInfoWidget = self.WidgetBP and self.WidgetBP.PlayerInfo
  local MoreWidget = PlayerInfoWidget and PlayerInfoWidget.PlayerInformation and PlayerInfoWidget.PlayerInformation.Btn_More
  if nil == MoreWidget then
    _SP.Logger.LogWarn("[c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PlayerInformation_Btn_More_ButtonClickedEvent] Btn_More missing")
    return
  end
  if self.PlayerInfoLogic then
    self.PlayerInfoLogic:OpenProfileListMenu(MoreWidget)
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PlayerInformation_PlayerHead_Btn_PlayerHead_OnClicked()
  local MainUI = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUI then
    MainUI:OpenProfileEditUI("HeadIcon")
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PlayerInformation_PlayerTitle_Btn_PlayerTitle_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OnClickPlayerTitle()
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PersonalSignature_Btn_ClickArea_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OpenPersonalSignature()
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PlayerInformation_ProfileItem01_Btn_ClickArea_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OpenChangeDisplay()
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PlayerInformation_ProfileItem02_Btn_ClickArea_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OpenChangeDisplay()
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PlayerInformation_ProfileItem03_Btn_ClickArea_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OpenChangeDisplay()
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local MainUI = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUI then
    MainUI:TryExitSystem()
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_PlayerInformation_PlayerUID_Btn_ClickArea_OnClicked()
  local MainUI = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUI then
    MainUI:CopyPlayerUID()
  end
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_SPButton_FullScreen_OnClicked()
  self:RestoreProfileUI()
end

function c_UMG_Profile_PlayerMain:BindEvent_PlayerInfo_Btn_AddFriend_ButtonClickedEvent()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:RequestAddFriend()
  end
end

function c_UMG_Profile_PlayerMain:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and self.BeInHide == true then
    self:RestoreProfileUI()
    return true
  end
  return false
end

return c_UMG_Profile_PlayerMain
