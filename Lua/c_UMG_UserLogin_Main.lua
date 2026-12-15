local c_UMG_UserLogin_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UserLogin_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Start_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Notice_Txt_Item_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Setting_Txt_Item_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Change_Txt_Item_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ResRestore_Txt_Item_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ResRestore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Exit_Txt_Item_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Version_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_ToolsOcclusion_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Notice_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_LimitAge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClearPSO_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Publish_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Filing_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_PreDownload_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_PreDownload_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_PreDownload_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_PreDownload_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Finish_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_PreDownload_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_BG_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Button_Start_Visibility = UE.ESlateVisibility.Visible
  self.WidgetBinding.Btn_Notice_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_ResRestore_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Overlay_ToolsOcclusion_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.UMG_Common_RedDot:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBinding.Btn_ClearPSO_Visibility = UE.ESlateVisibility.Collapsed
  self.ChildLuaObjects = nil
  self.BindHandles = {}
  self.IsLoggedIn = false
  self:SetWidgetLuaBindingLocalizedText("Btn_Notice_Txt_Item_Text", 1010000030)
  self:SetWidgetLuaBindingLocalizedText("Btn_Setting_Txt_Item_Text", 1010000031)
  self:SetWidgetLuaBindingLocalizedText("Btn_ResRestore_Txt_Item_Text", 1010000090)
  self:SetWidgetLuaBindingLocalizedText("Btn_Exit_Txt_Item_Text", 1010000061)
  self.loginBindId_LoginRole = _SP.NetWork:RegisterNetHandler(_SP.NetWork.LoginType.RoleLoginDone, self, self.OnLoginRoleRet)
  local SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  if SysLoginV1 then
    self.abortLoginId = SysLoginV1:RegisterDelAbortLogin(self, self.OnAbortLogin)
  end
  self:UpdataVersion()
  local authentic = _SP.VersionUpdateManager.Authentic
  local isAudit = authentic:IsInAudit()
  if true == isAudit then
    self.WidgetBP.Panel_Notice:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    self.RedDotHandleID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MainMenu_Announcement, self.WidgetBP.UMG_Common_RedDot)
    if self.WidgetBP.Btn_Setting.UMG_Common_RedDot then
      self.RedDotSettingID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MainMenu_Setting, self.WidgetBP.Btn_Setting.UMG_Common_RedDot)
    end
  end
  local Publish_Visibility = UE.ESlateVisibility.Collapsed
  local Filing_Visibility = UE.ESlateVisibility.Collapsed
  if _SP.CPPUtil.IsCNRegion() then
    Publish_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:SetWidgetLuaBindingValue("Txt_Publish_Visibility", Publish_Visibility)
  self:SetWidgetLuaBindingValue("Panel_Filing_Visibility", Filing_Visibility)
end

function c_UMG_UserLogin_Main:OnUnInitialize()
  if self.loginBindId_LoginRole then
    _SP.NetWork:UnRegisterNetHandler(self.loginBindId_LoginRole)
  end
  self.loginBindId_LoginRole = nil
  if self.abortLoginId then
    local SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
    if SysLoginV1 then
      SysLoginV1:UnregisterDelAbortLogin(self.abortLoginId)
      self.abortLoginId = nil
    end
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule and self.RedDotHandleID then
    self.RedDotHandle = RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandleID)
  end
  self.RedDotHandleID = nil
  if RedDotUIModule and self.RedDotSettingID then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotSettingID)
  end
  self.RedDotSettingID = nil
end

function c_UMG_UserLogin_Main:OnShow()
  self.InToolList = nil
  self.PreDownloadSwitching = false
  self.PreDownloadConfirmOpen = false
  self:RefreshPreDownloadButton()
  local MainWidget = _SP.UIManager:GetMainWidget()
  if nil ~= MainWidget and nil ~= MainWidget.UMG_WaitingLoading then
    MainWidget.UMG_WaitingLoading:SetRenderOpacity(0.0)
  end
  if _SP.VersionUpdateManager.RegionUtil:IsOverseaPkg() then
    self.WidgetBinding.Overlay_LimitAge_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.Overlay_LimitAge_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  if _SP.VersionUpdateManager.Authentic.IsLoggedIn then
    self:OnAuthenticDone()
  else
    self:OnHeLoginOut()
  end
  self.IsLoggedIn = _SP.VersionUpdateManager.Authentic.IsLoggedIn
  if _SP.GEnv.AuthRequired then
    self.OnHeLoginOutHandle = _SP.VersionUpdateManager.Authentic.OnHeLogoutDelegate:Register(self, self.OnHeLoginOut)
    self.OnAuthenticDoneHandle = _SP.VersionUpdateManager.Authentic.OnAuthenticDone:Register(self, self.OnAuthenticDone)
    local SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
    self.serverInfoUpdateCbId = SysLoginV1:RegisterDelServerInfoReceived(self, self.UpdateServerListCallback)
  else
    self.WidgetBinding.Button_Start_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.OnAntiAddictionID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnAntiAddiction, self, self.OnAntiAddiction)
  self.OnAntiAddictionPopUpResultID = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnAntiAddictionPopUpResult, self, self.OnAntiAddictionPopUpResult)
  if self:IsAntiAddictionPopupOnScreen() then
    self:SetAntiAddictionPopupInputLock(true)
  end
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  self.BindHandles.DelEnterQueue = LoginQueueSystem:RegisterDelEnterQueue(self, self.OnDelEnterQueue)
  self.BindHandles.DelQuitQueueCompleted = LoginQueueSystem:RegisterDelQuitQueueCompleted(self, self.OnEndQueuing)
  self.BindHandles.DelQueueFinished = LoginQueueSystem:RegisterDelQueueFinished(self, self.EnterGame)
  local manager = _SP.VersionUpdateManager
  local completedVersion = manager.PreDownloadCompleteToastVersion
  manager.PreDownloadCompleteToastVersion = nil
  if completedVersion and manager.GetPreDownloadProgress then
    local progress = manager:GetPreDownloadProgress()
    if progress.state == "Ready" and progress.targetVersion == completedVersion then
      self:ShowPreDownloadCompleteToast()
    end
  end
end

function c_UMG_UserLogin_Main:OnHidden()
  _SP.VersionUpdateManager.Resource:StopLoginBGM()
  if self.OnHeLoginOutHandle then
    _SP.VersionUpdateManager.Authentic.OnHeLogoutDelegate:UnRegister(self.OnHeLoginOutHandle)
  end
  self.OnHeLoginOutHandle = nil
  if self.OnAuthenticDoneHandle then
    _SP.VersionUpdateManager.Authentic.OnAuthenticDone:UnRegister(self.OnAuthenticDoneHandle)
  end
  self.OnAuthenticDoneHandle = nil
  if self.OnAntiAddictionID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnAntiAddictionID)
  end
  self.OnAntiAddictionID = nil
  if self.OnAntiAddictionPopUpResultID then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.OnAntiAddictionPopUpResultID)
  end
  self.OnAntiAddictionPopUpResultID = nil
  self:SetAntiAddictionPopupInputLock(false)
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  if self.BindHandles.DelEnterQueue then
    LoginQueueSystem:UnregisterDelEnterQueue(self.BindHandles.DelEnterQueue)
    self.BindHandles.DelEnterQueue = nil
  end
  if self.BindHandles.DelQuitQueueCompleted then
    LoginQueueSystem:UnregisterDelQuitQueueCompleted(self.BindHandles.DelQuitQueueCompleted)
    self.BindHandles.DelQuitQueueCompleted = nil
  end
  if self.BindHandles.DelQueueFinished then
    LoginQueueSystem:UnregisterDelQueueFinished(self.BindHandles.DelQueueFinished)
    self.BindHandles.DelQueueFinished = nil
  end
  local SysLoginV1 = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1
  if SysLoginV1 then
    SysLoginV1:UnregisterDelServerInfoReceived(self.serverInfoUpdateCbId)
    self.serverInfoUpdateCbId = nil
  end
  local MainWidget = _SP.UIManager:GetMainWidget()
  if nil ~= MainWidget and nil ~= MainWidget.UMG_WaitingLoading then
    MainWidget.UMG_WaitingLoading:SetRenderOpacity(1)
  end
  self:ShowLoading(false)
end

function c_UMG_UserLogin_Main:SetAntiAddictionPopupInputLock(bLock)
  local CppUIManager = _SP.UIManager and _SP.UIManager.UIManager
  if self.bAntiAddictionPopupInputLocked == true == bLock or nil == CppUIManager then
    return
  end
  _SP.Logger.Log(string.format("c_UMG_UserLogin_Main:SetAntiAddictionPopupInputLock: %s", tostring(bLock)))
  self.bAntiAddictionPopupInputLocked = bLock
  if bLock then
    _SP.UIManager:DeactiveUINavigation("AntiAddictionPopup")
    CppUIManager:DisableInput("AntiAddictionPopup")
  else
    _SP.UIManager:ActiveUINavigation("AntiAddictionPopup")
    CppUIManager:EnableInput("AntiAddictionPopup")
  end
end

function c_UMG_UserLogin_Main:IsAntiAddictionPopupOnScreen()
  local AlertClass = UE.UHeSDKRealnameAlertWidget
  if nil == AlertClass then
    return false
  end
  local Widgets = UE.TArray(UE.UUserWidget)
  UE.UWidgetBlueprintLibrary.GetAllWidgetsOfClass(self.WidgetBP, Widgets, AlertClass, true)
  return Widgets:Num() > 0
end

function c_UMG_UserLogin_Main:OnAntiAddiction(AntiType)
  if 1 == AntiType or 2 == AntiType or 3 == AntiType then
    self:SetAntiAddictionPopupInputLock(true)
  end
end

function c_UMG_UserLogin_Main:OnAntiAddictionPopUpResult()
  self:SetAntiAddictionPopupInputLock(false)
end

function c_UMG_UserLogin_Main:SetChildLuaObjects(InChildLuaObjects)
  self.ChildLuaObjects = InChildLuaObjects
  if _SP.GEnv.AuthRequired then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  end
end

function c_UMG_UserLogin_Main:UpdateServerListCallback(serverInfo, bSuccess)
  if not bSuccess then
    self:ShowLoading(false)
  end
end

function c_UMG_UserLogin_Main:OnAuthenticDone()
  self.IsLoggedIn = true
  self:SetWidgetLuaBindingLocalizedText("Btn_Change_Txt_Item_Text", 1010000022)
  if _SP.GEnv.AuthRequired and not self.InToolList then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Button_Start)
  end
  local resRestoreVisibility = (not _SP.CPPUtil.IsHotUpdate() or _SP.VersionUpdateManager.AuditNoDownload) and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible
  self:SetWidgetLuaBindingValue("Btn_ResRestore_Visibility", resRestoreVisibility)
  self:SetWidgetLuaBindingValue("Btn_Notice_Visibility", UE.ESlateVisibility.Visible)
  self.WidgetBP.UMG_Common_RedDot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:RefreshPreDownloadButton()
end

function c_UMG_UserLogin_Main:OnHeLoginOut()
  self.IsLoggedIn = false
  self:SetWidgetLuaBindingLocalizedText("Btn_Change_Txt_Item_Text", 1010000023)
  self:SetWidgetLuaBindingValue("Btn_ResRestore_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Notice_Visibility", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Common_RedDot:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not self.InToolList then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Button_Air)
  end
  self:RefreshPreDownloadButton()
end

function c_UMG_UserLogin_Main:OnLoginRoleRet(MsgInfo)
  self:ShowLoading(false)
end

function c_UMG_UserLogin_Main:OnAbortLogin(errorCode)
  _SP.Logger.Log("[LoginProcedure] c_UMG_UserLogin_Main:OnAbortLogin Login flow finished with abort, errorCode = " .. tostring(errorCode))
  self:OnEndQueuing()
  if self.ChildLuaObjects and self.ChildLuaObjects.EndLoginQueue and type(self.ChildLuaObjects.EndLoginQueue) == "function" then
    self.ChildLuaObjects:EndLoginQueue()
  end
  self:ShowLoading(false)
end

function c_UMG_UserLogin_Main:OnDelEnterQueue(RemainQueue, RemainTime, bSucceed, ErrStr)
  _SP.Logger.Log(string.format("[LoginProcedure] c_UMG_UserLogin_Main:OnDelEnterQueue RemainQueue=%s RemainTime=%s bSucceed=%s", tostring(RemainQueue), tostring(RemainTime), tostring(bSucceed)))
  self:ShowLoading(false)
  if not bSucceed then
    self:OnEndQueuing()
  else
    self.WidgetBinding.Button_Start_Visibility = UE.ESlateVisibility.Visible
    if self.WidgetBP.Button_Start then
      self.WidgetBP.Button_Start:SetVisibility(UE.ESlateVisibility.Visible)
      _SP.Logger.Log("[LoginProcedure] OnDelEnterQueue: Button_Start set Visible, actual=" .. tostring(self.WidgetBP.Button_Start:GetVisibility()) .. " IsVisible=" .. tostring(self.WidgetBP.Button_Start:IsVisible()))
    else
      _SP.Logger.LogError("[LoginProcedure] OnDelEnterQueue: Button_Start widget is nil!")
    end
    self:OpenQueuingUMG()
  end
  self:RefreshPreDownloadButton()
end

function c_UMG_UserLogin_Main:OpenQueuingUMG()
  _SP.Logger.Log("[LoginProcedure] c_UMG_UserLogin_Main:OpenQueuingUMG")
  local UserLoginLoad = _SP.ModuleManager.CurrentModule.SubModules.UserLogin.SubSystems.UserLoginLoad
  if not UserLoginLoad then
    _SP.Logger.LogError("[LoginProcedure] OpenQueuingUMG: UserLoginLoad is nil")
    return
  end
  local args = {}
  args.Title = self.GetTextUseID(1010000083)
  args.Content = self.GetTextUseID(1010000096)
  args.CancelContentID = 1010000105
  args.ConfirmContentID = 1010000106
  args.CallbackObject = self
  args.CancelCallBack = self.CancelQueuing
  args.ConfirmCallBack = self.ConfirmQueuing
  UserLoginLoad:OnOpenDialog(args)
end

function c_UMG_UserLogin_Main:ConfirmQueuing()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
end

function c_UMG_UserLogin_Main:StartQueuing()
  _SP.Logger.Log("[LoginProcedure] c_UMG_UserLogin_Main:StartQueuing Login flow started")
  self:ShowLoading(true)
  _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.SystemV1:ConnectToSelectedServer(true)
end

function c_UMG_UserLogin_Main:OnEndQueuing()
  _SP.ModuleManager.CurrentModule.SubModules.UserLogin.SubSystems.UserLoginLoad:QueueEndsCloseUI()
  local resRestoreVisibility = (not _SP.CPPUtil.IsHotUpdate() or _SP.VersionUpdateManager.AuditNoDownload) and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible
  self:SetWidgetLuaBindingValue("Btn_ResRestore_Visibility", resRestoreVisibility)
  if _SP.GEnv.AuthRequired then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  end
  if self.WidgetBP.Button_Start then
    if _SP.GEnv.AuthRequired then
      self.WidgetBP.Button_Start:SetVisibility(UE.ESlateVisibility.Visible)
    else
      self.WidgetBP.Button_Start:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self:ShowLoading(false)
  self:RefreshPreDownloadButton()
end

function c_UMG_UserLogin_Main:CancelQueuing()
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  LoginQueueSystem:QuitQueueReq()
end

function c_UMG_UserLogin_Main:EnterGame()
  _SP.Logger.Log("[LoginProcedure] c_UMG_UserLogin_Main:EnterGame - queue done, version checked")
  _SP.ModuleManager.CurrentModule.SubModules.UserLogin.SubSystems.UserLoginLoad:QueueEndsCloseUI()
  if _SP.VersionUpdateManager.Authentic:CanEnterGame() then
    self:ShowLoading(true)
  else
    _SP.Logger.Log("[LoginProcedure] EnterGame: blocked by anti-addiction, stop loading and stay on login screen")
    self:ShowLoading(false)
  end
end

function c_UMG_UserLogin_Main:BindEvent_Button_Start_OnClicked()
  _SP.Logger.Log("[LoginProcedure] Button_Start_OnClicked fired! IsLoggedIn=" .. tostring(self.IsLoggedIn) .. " AuthRequired=" .. tostring(_SP.GEnv.AuthRequired))
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  _SP.Logger.Log("[LoginProcedure] Button_Start_OnClicked: IsInQueue=" .. tostring(LoginQueueSystem:IsInQueue()) .. " QueueState=" .. tostring(LoginQueueSystem:GetCurState()))
  if not _SP.VersionUpdateManager.Authentic:CanEnterGame() then
    _SP.Logger.Log("[LoginProcedure] Button_Start: blocked by anti-addiction, ignore click")
    return
  end
  if LoginQueueSystem:IsInQueue() then
    _SP.Logger.Log("[LoginProcedure] Button_Start: in queue -> OpenQueuingUMG")
    self:OpenQueuingUMG()
    return
  end
  if LoginQueueSystem:IsLoginFlowActive() then
    _SP.Logger.Log("[LoginProcedure] Button_Start: login flow busy (state=" .. tostring(LoginQueueSystem:GetCurState()) .. "), ignore duplicate click")
    return
  end
  if self.IsLoggedIn then
    _SP.Logger.Log("[LoginProcedure] Button_Start: logged in, not in queue -> StartQueuing")
    self:StartQueuing()
  elseif _SP.GEnv.AuthRequired then
    _SP.Logger.Log("[LoginProcedure] Button_Start: auth not logged in -> HeLogin")
    _SP.VersionUpdateManager.Authentic:HeLogin()
  else
    _SP.Logger.LogWarn("[LoginProcedure] Button_Start: unauth & not logged in -> nothing to do (button should be Collapsed)")
  end
end

function c_UMG_UserLogin_Main:BindEvent_Button_LimitAge_OnClicked()
  local LoginModule = _SP.ModuleManager.CurrentModule.SubModules.LoginV1
  if LoginModule then
    LoginModule:OpenLimitAge()
  end
  local VersionUpdateModule = _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate
  if VersionUpdateModule then
    VersionUpdateModule:OpenAgreementPopup("LimitAge")
  end
end

function c_UMG_UserLogin_Main:BindEvent_Btn_Filing_OnClicked()
  UE.USPUIFunctionLibrary.LaunchURLByHeSDK("https://beian.miit.gov.cn/")
end

function c_UMG_UserLogin_Main:BindEvent_Btn_Notice_Btn_Item_OnClicked()
  _SP.ModuleManager.CurrentModule.SubModules.Announcement:OpenAnnouncePanel()
end

function c_UMG_UserLogin_Main:BindEvent_Btn_Setting_Btn_Item_OnClicked()
  _SP.ModuleManager.CurrentModule.SubModules.GameSettingUI:OnOpenUI()
end

function c_UMG_UserLogin_Main:BindEvent_Btn_ClearPSO_Btn_Item_OnClicked()
  local Popup = _SP.ModuleManager.CurrentModule.SubModules.Popup
  local PopupSystem = Popup and Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogError("c_UMG_UserLogin_Main:PopupSystem is nil, skip clearing PSO")
    return
  end
  local args = {}
  args.title = self.GetTextUseID(1010300371)
  args.content = self.GetTextUseID(1010300372)
  args.luaObject = self
  args.confirmCallBack = self.OnConfirmClearPSO
  args.cancelCallBack = self.OnCancelClearPSO
  args.ConfirmDescId = 1010300233
  args.CancelDescId = 1010300232
  args.isNotShowClose = true
  PopupSystem:OnOpenDialog(args)
end

function c_UMG_UserLogin_Main:OnConfirmClearPSO()
  _SP.Logger.Log("c_UMG_UserLogin_Main:ClearPSO confirmed, clearing PSO markers")
  UE.UPSOCompileExt.Get():ClearPSOMarkers()
end

function c_UMG_UserLogin_Main:OnCancelClearPSO()
end

function c_UMG_UserLogin_Main:BindEvent_Btn_Change_Btn_Item_OnClicked()
  if _SP.GEnv.AuthRequired then
    if self.IsLoggedIn then
      self:RequestLogOutGame()
    else
      _SP.VersionUpdateManager.Authentic:HeLogin()
    end
  elseif self.IsLoggedIn then
    self:OnHeLoginOut()
  else
    self:OnAuthenticDone()
  end
end

function c_UMG_UserLogin_Main:RequestLogOutGame()
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  if LoginQueueSystem:IsInQueue() then
    local args = {}
    args.Title = self.GetTextUseID(1010000083)
    args.Content = self.GetTextUseID(1010000107)
    args.CallbackObject = self
    args.ConfirmContentID = 1010000147
    args.CancelContentID = 1010000148
    args.ConfirmCallBack = self.OpenLoginOutPopup
    _SP.ModuleManager.CurrentModule.SubModules.UserLogin.SubSystems.UserLoginLoad:OnOpenDialog(args)
  elseif _SP.GEnv.AuthRequired then
    self:OpenLoginOutPopup()
  else
    self:LogOutCurrentUser()
  end
end

function c_UMG_UserLogin_Main:OpenLoginOutPopup()
  if _SP.GEnv.AuthRequired and self.IsLoggedIn and _SP.ModuleManager.CurrentModule.SubModules.LoginV1 then
    _SP.ModuleManager.CurrentModule.SubModules.LoginV1:OpenLoginOutPopup()
  end
end

function c_UMG_UserLogin_Main:LogOutCurrentUser()
  _SP.VersionUpdateManager.Authentic:HeLogout(false)
end

function c_UMG_UserLogin_Main:RefreshPreDownloadButton()
  local manager = _SP.VersionUpdateManager
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  self.PreDownloadCanStart = false
  if manager.GetPreDownloadProgress == nil then
    self:SetWidgetLuaBindingValue("Btn_PreDownload_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_PreDownload_bIsEnabled", false)
    _SP.Logger.LogError("[PreDownload] progress API is not loaded")
    return nil
  end
  local progress = manager:GetPreDownloadProgress()
  local IsShowPreDownload = progress.planReady == true
  self:SetWidgetLuaBindingValue("Panel_PreDownload_Visibility", IsShowPreDownload and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if not IsShowPreDownload then
    return progress
  end
  local available = true == progress.hasPreDownload and progress.planReady == true and not manager.IsAuditVersion
  self:SetWidgetLuaBindingValue("Btn_PreDownload_Visibility", available and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  local loginModule = _SP.ModuleManager.CurrentModule.SubModules.LoginV1
  local queue = loginModule and loginModule.SubSystems.QueueSystem
  local busy = queue and queue:IsLoginFlowActive()
  local blocked = true == manager.Authentic.IsAntiAddictionBlocked
  local state = progress.state
  self.PreDownloadCanStart = available and ("Idle" == state or "Ready" == state or "Failed" == state or "Canceled" == state) and not busy and not blocked and not self.PreDownloadSwitching and not manager.bJumpToVersionUpdate
  self:SetWidgetLuaBindingValue("Panel_Finish_Visibility", "Ready" == state and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Txt_PreDownload_Visibility", "Ready" == state and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Panel_BG_VX_Visibility", "Ready" == state and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  if "Ready" == state then
    self:SetWidgetLuaBindingLocalizedText("Txt_PreDownload_Text", locIDs.PreDownloadFinished)
  elseif progress.downloadedBytes > 0 then
    local percent = math.floor(math.max(0, math.min(1, progress.downloadProgress)) * 100)
    self:SetWidgetLuaBindingLocalizedText("Txt_PreDownload_Text", locIDs.PreDownloadProgress, nil, percent)
  else
    self:SetWidgetLuaBindingLocalizedText("Txt_PreDownload_Text", locIDs.PreDownload)
  end
  self:SetWidgetLuaBindingValue("Btn_PreDownload_bIsEnabled", self.PreDownloadCanStart)
  return progress
end

function c_UMG_UserLogin_Main:BindEvent_Btn_DownLoad_ButtonClickedEvent()
  self:BindEvent_Btn_PreDownload_OnClicked()
end

function c_UMG_UserLogin_Main:BindEvent_Btn_PreDownload_OnClicked()
  local progress = self:RefreshPreDownloadButton()
  if not self.PreDownloadCanStart or self.PreDownloadConfirmOpen then
    return
  end
  if progress.state == "Ready" then
    self:ShowPreDownloadCompleteToast()
    return
  end
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local remaining = math.max(0, progress.totalBytes - progress.downloadedBytes)
  local size = string.format("%.2f", remaining / 1000 / 1024 / 1024) .. "GB"
  self.PreDownloadConfirmOpen = true
  _SP.ModuleManager.CurrentModule.SubModules.Popup.SubSystems.PopupSystem:OnOpenDialog({
    subPopupType = "UMG_Popup_Description_Download",
    title = self.GetTextUseID(locIDs.PreDownload),
    content = self.GetTextUseID(locIDs.PreDownloadConfirmContent),
    downloadTips = _SP.LocalizeUtil.FormatText(self.GetTextUseID(locIDs.PreDownloadSize), size),
    ConfirmDescId = locIDs.Confirm,
    CancelDescId = locIDs.Cancel,
    luaObject = self,
    confirmCallBack = self.OnConfirmPreDownload,
    cancelCallBack = self.OnCancelPreDownload,
    closeCallBack = self.OnCancelPreDownload
  })
end

function c_UMG_UserLogin_Main:OnConfirmPreDownload()
  self.PreDownloadConfirmOpen = false
  local progress = self:RefreshPreDownloadButton()
  if not self.PreDownloadCanStart then
    return
  end
  if progress and progress.state == "Ready" then
    self:ShowPreDownloadCompleteToast()
    return
  end
  if _SP.VersionUpdateManager:JumpToVersionUpdate({
    type = "PreDownload"
  }) then
    self.PreDownloadSwitching = true
    self:SetWidgetLuaBindingValue("Btn_PreDownload_bIsEnabled", false)
    self.PreDownloadCanStart = false
  else
    _SP.Logger.LogWarn("[PreDownload] entry rejected or already switching")
  end
end

function c_UMG_UserLogin_Main:OnCancelPreDownload()
  self.PreDownloadConfirmOpen = false
end

function c_UMG_UserLogin_Main:ShowPreDownloadCompleteToast()
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  _SP.ModuleManager.CurrentModule.SubModules.Popup.SubSystems.PopupSystem:ShowToastWidgetByID(locIDs.PreDownloadCompleteToast)
end

function c_UMG_UserLogin_Main:BindEvent_Btn_ResRestore_Btn_Item_OnClicked()
  local args = {}
  args.title = self.GetTextUseID(1010000083)
  args.content = self.GetTextUseID(1010000091)
  args.luaObject = self
  args.confirmCallBack = self.OnConfirmResRestore
  args.cancelCallBack = self.OnCancelResRestore
  args.isNotShowClose = true
  _SP.ModuleManager.CurrentModule.SubModules.Popup.SubSystems.PopupSystem:OnOpenDialog(args)
end

function c_UMG_UserLogin_Main:OnConfirmResRestore()
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  if LoginQueueSystem:IsInQueue() then
    LoginQueueSystem:QuitQueueReq()
  end
  local args = {}
  args.type = "ResRestore"
  _SP.VersionUpdateManager:JumpToVersionUpdate(args)
end

function c_UMG_UserLogin_Main:OnCancelResRestore()
end

function c_UMG_UserLogin_Main:BindEvent_Btn_Exit_Btn_Item_OnClicked()
  local LoginQueueSystem = _SP.ModuleManager.CurrentModule.SubModules.LoginV1.SubSystems.QueueSystem
  if LoginQueueSystem:IsInQueue() then
    local args = {}
    args.Title = self.GetTextUseID(1010000016)
    args.Content = self.GetTextUseID(1010000108)
    args.CancelContentID = 1010000148
    args.ConfirmContentID = 1010000147
    args.CallbackObject = self
    args.ConfirmCallBack = self.OnClickedQuitGame
    _SP.ModuleManager.CurrentModule.SubModules.UserLogin.SubSystems.UserLoginLoad:OnOpenDialog(args)
  else
    local args = {}
    args.title = self.GetTextUseID(1010000016)
    local tips = self.GetTextUseID(1010000019)
    args.content = tips
    args.CancelContentID = 1010000147
    args.ConfirmContentID = 1010000148
    args.luaObject = self
    args.confirmCallBack = self.OnClickedQuitGame
    args.cancelCallBack = self.OnClickedCancelQuitGame
    _SP.ModuleManager.CurrentModule.SubModules.Popup.SubSystems.PopupSystem:OnOpenDialog(args)
  end
end

function c_UMG_UserLogin_Main:OnClickedQuitGame()
  _SP.SPUtil.ExitGame()
end

function c_UMG_UserLogin_Main:OnClickedCancelQuitGame()
end

function c_UMG_UserLogin_Main:UpdataVersion()
  self:SetWidgetLuaBindingLocalizedText("Txt_Version_Text", 1010000032, nil, tostring(_SP.CPPUtil.GetLastestVersion()))
end

function c_UMG_UserLogin_Main:ShowLoading(bShow)
  if bShow then
    _SP.ModuleManager.CurrentModule.SubModules.LoadingIndicator:ShowLoading()
  else
    _SP.ModuleManager.CurrentModule.SubModules.LoadingIndicator:HideLoading()
  end
end

function c_UMG_UserLogin_Main.GetTextUseID(TextID)
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID)
end

return c_UMG_UserLogin_Main
