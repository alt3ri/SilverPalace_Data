local c_UMG_Login_Announcement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Login_Announcement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    AnnouncementTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AnnouncementContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_refuse_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_refuse_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AnnouncementConfirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_AnnouncementConfirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_refuse_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AnnouncementConfirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.bCoreTick = false
  self.bAnnouncementTickBound = false
  self.VersionUpdateSystem = self:GetSubModuleSystem("VersionUpdate")
  self.SysStartUpDev = self.ParentSubModule.SubSystems.StartUpDev
end

function c_UMG_Login_Announcement:OnUnInitialize()
  if self.bAnnouncementTickBound and self.SysStartUpDev and self.SysStartUpDev.OnAnnouncementTick then
    self.SysStartUpDev.OnAnnouncementTick:UnBind()
    self.bAnnouncementTickBound = false
  end
end

function c_UMG_Login_Announcement:OnShow()
  if not self.bAnnouncementTickBound and self.SysStartUpDev and self.SysStartUpDev.OnAnnouncementTick then
    self.SysStartUpDev.OnAnnouncementTick:Bind(self, self.OnCoreTick)
    self.bAnnouncementTickBound = true
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_AnnouncementConfirm_Text_Info_Text", 1010000021)
  self:SetWidgetLuaBindingLocalizedText("Btn_refuse_Text_Info_Text", 1010000020)
  _SP.TrackSystem:ActiveCommonTrack(_SP.TrackSystem.Config.Event_ID.Device_Auth, {auth_step = 0})
end

function c_UMG_Login_Announcement:OnHidden()
  if self.CurPopupName == "Disclaimer" then
    self.SysStartUpDev:OnAnnouncementHidden()
    self.bCoreTick = false
  end
end

function c_UMG_Login_Announcement:OnCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  local button = self.WidgetBP.Btn_AnnouncementConfirm
  local scrollBox = self.WidgetBP.ScrollBox_Content
  if scrollBox:GetScrollOffset() >= scrollBox:GetScrollOffsetOfEnd() then
    button:SetVisibility(UE.ESlateVisibility.Visible)
    self.bCoreTick = false
  end
end

function c_UMG_Login_Announcement:Open(PopupName)
  if not PopupName then
    return
  end
  self.CurPopupName = PopupName
  if "Disclaimer" == PopupName then
    self:SetWidgetLuaBindingLocalizedText("AnnouncementTitle", 1010000024)
    local locId = self:GetDisclaimerContentId()
    self:SetWidgetLuaBindingLocalizedText("AnnouncementContent", locId)
    self:SetWidgetLuaBindingValue("Btn_refuse_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingValue("Btn_AnnouncementConfirm_Visibility", UE.ESlateVisibility.Hidden)
    self.SysStartUpDev:OnAnnouncementVisible()
    self.bCoreTick = true
  elseif "LimitAge" == PopupName then
    self:SetWidgetLuaBindingLocalizedText("AnnouncementTitle", 1010000074)
    self:SetWidgetLuaBindingLocalizedText("AnnouncementContent", 1010000075)
    self:SetWidgetLuaBindingValue("Btn_refuse_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_AnnouncementConfirm_Visibility", UE.ESlateVisibility.Visible)
    self.bCoreTick = false
  else
    return
  end
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_Login_Announcement:BindEvent_Btn_AnnouncementConfirm_ButtonClickedEvent()
  if self.CurPopupName == "LimitAge" then
    self.ViewModel:CloseWidget(self.WidgetName)
  elseif self.CurPopupName == "Disclaimer" then
    _SP.TrackSystem:ProcessPrivacy(true)
    self.ViewModel:CloseWidget(self.WidgetName)
    _SP.LocalCacheManager:SaveCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "DisclaimerAgree", "true")
    if self.VersionUpdateSystem then
      self.VersionUpdateSystem:ContinueLogin()
    end
  end
end

function c_UMG_Login_Announcement:BindEvent_Btn_refuse_ButtonClickedEvent()
  self:Btn_refuse_OnButtonClicked()
end

function c_UMG_Login_Announcement:Btn_refuse_OnButtonClicked()
  _SP.TrackSystem:ProcessPrivacy(false)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010000050)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(1010000018)
  args.content = string.format(tips)
  args.confirmCallBack = self.OnClickedReadAgreement
  args.cancelCallBack = self.OnClickedRefuseAgreement
  args.CancelDescId = 1010000016
  args.ConfirmDescId = 1010000017
  args.luaObject = self
  if _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate then
    _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate:OnOpenDialog(args)
  end
end

function c_UMG_Login_Announcement:OnClickedReadAgreement()
end

function c_UMG_Login_Announcement:OnClickedRefuseAgreement()
  _SP.SPUtil.ExitGame()
end

function c_UMG_Login_Announcement:GetDisclaimerContentId()
  local resId = 1010000036
  if _SP.CPPUtil.IsCNRegion() then
    resId = 1010000036
  else
    resId = 1010000124
  end
  return resId
end

return c_UMG_Login_Announcement
