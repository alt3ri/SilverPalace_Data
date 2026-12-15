local c_UMG_Profile_PlayerInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_PlayerInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Spacer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BeInHide = false
end

function c_UMG_Profile_PlayerInfo:OnUnInitialize()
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

function c_UMG_Profile_PlayerInfo:OnShow()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:RegisterMainFrameContent(self)
  end
  local PlayerInfoWidget = self.WidgetBP
  if nil == PlayerInfoWidget then
    return
  end
  self:PlayFadeInAnim(PlayerInfoWidget)
  if nil == self.PlayerInfoLogic then
    self.PlayerInfoLogic = _SP.MakeClass("Module/CommonSubModule/SubModule_Profile/Controller/lt_CSM_P_PlayerInfo"):New()
    self.PlayerInfoLogic:InitPlayerInfo(PlayerInfoWidget, self)
  end
  self:RegisterProfileChangedDelegate()
  local MainUI = self:GetSubModuleSystem("MainUI")
  local Profile = MainUI and MainUI:GetProfileData()
  if nil ~= Profile then
    self.PlayerInfoLogic:RefreshPlayerInfo(Profile)
    self.PlayerInfoLogic:RefreshSelfEntryRedDot()
  end
  if nil ~= MainFrameModule and nil ~= Profile then
    local UtilFuncs = self:GetSubModuleSystem("UtilFuncs")
    local DecorationRow = nil ~= UtilFuncs and UtilFuncs:GetDecorationTableRowByID(Profile.DecorationID) or nil
    local BgHUDIconPath = nil ~= DecorationRow and DecorationRow.ArtworkPath or nil
    if type(BgHUDIconPath) == "string" and "" ~= BgHUDIconPath then
      MainFrameModule:SetProfileBg(BgHUDIconPath)
    end
  end
  self:SetWidgetLuaBindingValue("Spacer_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  if self.BeInHide then
    self:RestoreProfileUI()
  end
end

function c_UMG_Profile_PlayerInfo:OnHidden()
  self:UnRegisterProfileChangedDelegate()
  if self.PlayerInfoLogic then
    self.PlayerInfoLogic:OnHidePlayerInfo()
  end
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:UnRegisterMainFrameContent(self)
  end
end

function c_UMG_Profile_PlayerInfo:PlayFadeInAnim(PlayerInfoWidget)
  if PlayerInfoWidget.Fade_In ~= nil then
    PlayerInfoWidget:PlayAnimation(PlayerInfoWidget.Fade_In, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  else
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerInfo:PlayFadeInAnim PlayerInfoWidget.Fade_In is nil")
  end
  local PlayerInformationWidget = PlayerInfoWidget.PlayerInformation
  if PlayerInformationWidget and PlayerInformationWidget.Fade_In ~= nil then
    PlayerInformationWidget:PlayAnimation(PlayerInformationWidget.Fade_In, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  else
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerInfo:PlayFadeInAnim PlayerInformationWidget or PlayerInformationWidget.Fade_In is nil")
  end
end

function c_UMG_Profile_PlayerInfo:Common_Out_OnAnimationEnd()
  local WidgetBP = self.WidgetBP
  if nil == WidgetBP then
    c_UMG_Profile_PlayerInfo.Super.Common_Out_OnAnimationEnd(self)
    return
  end
  local PlayerInformationWidget = WidgetBP.PlayerInformation
  local MaxEndTime = 0
  for _, Widget in pairs({WidgetBP, PlayerInformationWidget}) do
    if nil ~= Widget and nil ~= Widget.Fade_Out then
      Widget:PlayAnimation(Widget.Fade_Out, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
      local EndTime = Widget.Fade_Out:GetEndTime()
      if MaxEndTime < EndTime then
        MaxEndTime = EndTime
      end
    end
  end
  if MaxEndTime <= 0 then
    c_UMG_Profile_PlayerInfo.Super.Common_Out_OnAnimationEnd(self)
    return
  end
  self._FadeOutTimerHandle = self.ViewModel:StartTimer_Callback(MaxEndTime, self, self.OnFadeOutAllEnd)
end

function c_UMG_Profile_PlayerInfo:OnFadeOutAllEnd()
  self._FadeOutTimerHandle = nil
  c_UMG_Profile_PlayerInfo.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Profile_PlayerInfo:BindEvent_PlayerInformation_PlayerName_Btn_ClickArea_OnClicked()
  local MainUISystem = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUISystem then
    MainUISystem:OpenRenameSystem()
  end
end

function c_UMG_Profile_PlayerInfo:BindEvent_SPButton_FullScreen_OnClicked()
  self:RestoreProfileUI()
end

function c_UMG_Profile_PlayerInfo:BindEvent_PlayerInformation_PlayerUID_Btn_ClickArea_OnClicked()
  local MainUI = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUI then
    MainUI:CopyPlayerUID()
  end
end

function c_UMG_Profile_PlayerInfo:HideProfileUI()
  if self.BeInHide == true then
    return
  end
  self.BeInHide = true
  local PlayerInfoWidget = self.WidgetBP
  local PreviewAnim = PlayerInfoWidget.PreviewAnim
  local bPlay = nil ~= PreviewAnim and self:PlayUserWidgetAnimation({
    WidgetBP = PlayerInfoWidget,
    AnimationName = "PreviewAnim",
    LuaObject = self,
    Callback = self.OnPreviewAnimEnd,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      PlaybackSpeed = 1,
      RestoreState = false
    }
  })
  if true ~= bPlay then
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerInfo:HideProfileUI PreviewAnim play failed, PreviewAnim=%s", tostring(PreviewAnim))
    self:OnPreviewAnimEnd()
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
  if nil ~= self.PlayerInfoLogic then
    self.PlayerInfoLogic:UpdateProfileContentVis(false)
  end
end

function c_UMG_Profile_PlayerInfo:OnPreviewAnimEnd()
  if self.BeInHide ~= true then
    return
  end
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:HideTabUI()
  end
end

function c_UMG_Profile_PlayerInfo:RestoreProfileUI()
  if self.BeInHide == false then
    return
  end
  self.BeInHide = false
  local PlayerInfoWidget = self.WidgetBP
  if PlayerInfoWidget.PreviewAnim ~= nil then
    PlayerInfoWidget:PlayAnimation(PlayerInfoWidget.PreviewAnim, 0, 1, UE.EUMGSequencePlayMode.Reverse, 1.0)
  else
    _SP.Logger.LogWarn("c_UMG_Profile_PlayerInfo:RestoreProfileUI PlayerInfo.PreviewAnim is nil")
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:ShowTabUI()
  end
  if nil ~= self.PlayerInfoLogic then
    self.PlayerInfoLogic:UpdateProfileContentVis(true)
  end
end

function c_UMG_Profile_PlayerInfo:RefreshProfile()
  if self.PlayerInfoLogic == nil then
    return
  end
  local MainUI = self:GetSubModuleSystem("MainUI")
  local Profile = MainUI and MainUI:GetProfileData()
  if nil == Profile then
    return
  end
  self.PlayerInfoLogic:RefreshPlayerInfo(Profile)
  self.PlayerInfoLogic:InitDecorationHUDImg(Profile, self.WidgetBP.PlayerbBg)
end

function c_UMG_Profile_PlayerInfo:RegisterProfileChangedDelegate()
  if self.ProfileChangedBindID ~= nil then
    return
  end
  local MainUI = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUI and nil ~= MainUI.RegisterOnPlayerProfileChangedDelegate then
    self.ProfileChangedBindID = MainUI:RegisterOnPlayerProfileChangedDelegate(self, self.OnPlayerProfileChanged)
  end
end

function c_UMG_Profile_PlayerInfo:UnRegisterProfileChangedDelegate()
  if self.ProfileChangedBindID == nil then
    return
  end
  local MainUI = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUI and nil ~= MainUI.UnRegisterOnPlayerProfileChangedDelegate then
    MainUI:UnRegisterOnPlayerProfileChangedDelegate(self.ProfileChangedBindID)
  end
  self.ProfileChangedBindID = nil
end

function c_UMG_Profile_PlayerInfo:OnPlayerProfileChanged(element_key, new_value)
  self:RefreshElement(element_key, new_value)
end

function c_UMG_Profile_PlayerInfo:RefreshElement(element_key, new_value)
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

function c_UMG_Profile_PlayerInfo:BindEvent_PlayerInformation_Btn_More_ButtonClickedEvent()
  local MoreWidget = self.WidgetBP.PlayerInformation.Btn_More
  if nil == MoreWidget then
    _SP.Logger.LogWarn("[c_UMG_Profile_PlayerInfo:BindEvent_PlayerInfo_PlayerInformation_Btn_More_ButtonClickedEvent] Btn_More missing")
    return
  end
  if self.PlayerInfoLogic then
    self.PlayerInfoLogic:OpenProfileListMenu(MoreWidget)
  end
end

function c_UMG_Profile_PlayerInfo:BindEvent_PlayerInformation_PlayerHead_Btn_PlayerHead_OnClicked()
  local MainUI = self:GetSubModuleSystem("MainUI")
  if nil ~= MainUI then
    MainUI:OpenProfileEditUI("HeadIcon")
  end
end

function c_UMG_Profile_PlayerInfo:BindEvent_PlayerInformation_PlayerTitle_Btn_PlayerTitle_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OnClickPlayerTitle()
  end
end

function c_UMG_Profile_PlayerInfo:BindEvent_PersonalSignature_Btn_ClickArea_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OpenPersonalSignature()
  end
end

function c_UMG_Profile_PlayerInfo:BindEvent_PlayerInformation_ProfileItem01_Btn_ClickArea_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OpenChangeDisplay()
  end
end

function c_UMG_Profile_PlayerInfo:BindEvent_PlayerInformation_ProfileItem02_Btn_ClickArea_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OpenChangeDisplay()
  end
end

function c_UMG_Profile_PlayerInfo:BindEvent_PlayerInformation_ProfileItem03_Btn_ClickArea_OnClicked()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:OpenChangeDisplay()
  end
end

function c_UMG_Profile_PlayerInfo:BindEvent_Btn_AddFriend_ButtonClickedEvent()
  if self.PlayerInfoLogic ~= nil then
    self.PlayerInfoLogic:RequestAddFriend()
  end
end

function c_UMG_Profile_PlayerInfo:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and self.BeInHide == true then
    self:RestoreProfileUI()
    return true
  end
  return false
end

return c_UMG_Profile_PlayerInfo
