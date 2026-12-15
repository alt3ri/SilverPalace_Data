local c_UMG_VersionUpdate_MainWidget = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local UIStage = require("ModuleSystem.HotUpdateUIStage")
local RestartReason = require("ModuleSystem.HotUpdateRestartReason")
local HotUpdateUtils = require("ModuleSystem.HotUpdateUtils")
local UIUtil = require("Util/UIUtil/UIUtil")

function c_UMG_VersionUpdate_MainWidget:OnConstruct()
  self.VersionUpdate = self.ParentSubModule.SubSystems.VersionUpdate
  self.stageHandlers = {
    [UIStage.ReceiveVersion] = self.OnShowDownLoad,
    [UIStage.Downloading] = self.OnShowDownLoadInfo,
    [UIStage.DownloadComplete] = self.OnShowDownLoadEnd,
    [UIStage.NoticeUpdateApp] = self.OnShowDownLoadAPP,
    [UIStage.BasePackageDownloadFailed] = self.OnShowBasePackageDownloadFailed,
    [UIStage.ResRestoreComplete] = self.OnShowResDownload,
    [UIStage.DownloadFailed] = self.OnShowDownloadFailed,
    [UIStage.NoNeedToResRestore] = self.OnShowResNoNeedToDownload,
    [UIStage.LocalCheckStart] = self.OnShowLocalCheckStart,
    [UIStage.LocalChecking] = self.OnShowLocalChecking,
    [UIStage.LocalCheckComplete] = self.OnShowLocalCheckComplete,
    [UIStage.PSOCompileStart] = self.OnShowPSOCompileStart,
    [UIStage.PSOCompiling] = self.OnShowPSOCompiling,
    [UIStage.PSOCompileComplete] = self.OnShowPSOCompileComplete,
    [UIStage.SwitchModule] = self.OnShowSwitchModule,
    [UIStage.SwitchTransition] = self.OnShowSwitchTransition,
    [UIStage.ResVerGetFailed] = self.OnShowResVerGetRetry,
    [UIStage.ClientUrlGetFailed] = self.OnShowClientUrlGetRetry,
    [UIStage.SdkPlatformUnavailable] = self.OnShowSdkPlatformUnavailable,
    [UIStage.WaitExitConfirm] = self.OnShowExitConfirm,
    [UIStage.ClientVerErr] = self.OnShowClientVerErr,
    [UIStage.IoStoreFileInfoErr] = self.OnShowIoStoreFileInfoErr,
    [UIStage.CheckNetworkStatusFailed] = self.OnShowCheckNetworkStatusFailed,
    [UIStage.CloseGame] = self.OnShowCloseGameConfirm,
    [UIStage.AccountForbidden] = self.OnShowAccountForbidden,
    [UIStage.DeviceIdError] = self.OnShowDeviceIdError,
    [UIStage.DownloadingNoSpace] = self.OnShowDownloadingNoSpace,
    [UIStage.PreDownloadNoSpace] = self.OnShowPreDownloadNoSpace,
    [UIStage.VerUpdCommonFail] = self.OnVerUpdCommonFail,
    [UIStage.AuditResRestoreUnavailable] = self.OnShowAuditResRestoreUnavailable,
    [UIStage.NeedRestart] = self.OnShowNeedRestart,
    [UIStage.SoHotUpdateFailed] = self.OnShowSoHotUpdateFailed
  }
end

function c_UMG_VersionUpdate_MainWidget:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HotUpdatePercentText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HotUpdatePercentDetail = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HotUpdatePercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Render = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMGDownLoadText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Txt_Item_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_PreDownloadBack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_PreDownloadBack_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_LimitAge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.bind = self.VersionUpdate.OnStageChanged_UI:Register(self, self.OnReceiveTick)
  self.IsLoggedIn = _SP.VersionUpdateManager.Authentic.IsLoggedIn
  self:SetupBtns()
  self.updateTestSetting = _SP.LocalCacheManager:GetLCCommonSetting(1, _SP.LocalCacheManager.SystemType.Login, "LogUpdateUIPlayerStatus")
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Text_Notice", 1010000030)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Text_Setting", 1010000031)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Text_ResRestore", 1010000090)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Text_Exit", 1010000061)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Btn_Exit_Txt_Item_Text", 1010000061)
end

function c_UMG_VersionUpdate_MainWidget:OnUnInitialize()
  _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget  VersionUpdate:OnUnInitialize")
  self.VersionUpdate.OnStageChanged_UI:UnRegister(self.bind)
  self:ReleaseBtns()
  if self.eventSrcLoadId then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.eventSrcLoadId)
    self.eventSrcLoadId = nil
  end
  if self.eventPlayerLoadId then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self.eventPlayerLoadId)
    self.eventPlayerLoadId = nil
  end
end

function c_UMG_VersionUpdate_MainWidget:OnShow()
  self.DownloadCompleteDisplayed = false
  self.VerifyDisplayedProgress = nil
  self.IsLeavingPreDownload = false
  self:SetWidgetLuaBindingValue("Btn_PreDownloadBack_bIsEnabled", true)
  self:RefreshPreDownloadButtons()
  self:SetWidgetLuaBindingValue("Render", 0.0)
  self.WidgetBP.ProgressBar_HotUpdatePercent:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.TextBlock_Notice:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.TextBlock_Progress:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.TextBlock_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.TextBlock_Den:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.DownloadingUIOnShow = false
  self.UpdateStartAudioID = nil
  _SP.VersionUpdateManager.Resource:StartLoginBGM()
  if _SP.GEnv.AuthRequired then
    self.OnHeLoginOutHandle = _SP.VersionUpdateManager.Authentic.OnHeLogoutDelegate:Register(self, self.OnHeLoginOut)
    self.OnAuthenticDoneHandle = _SP.VersionUpdateManager.Authentic.OnAuthenticDone:Register(self, self.OnAuthenticDone)
  end
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self:OnLanguageChanged()
end

function c_UMG_VersionUpdate_MainWidget:OnHidden()
  _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget:OnHidden")
  if _SP.GEnv.AuthRequired then
    _SP.VersionUpdateManager.Authentic.OnHeLogoutDelegate:UnRegister(self.OnHeLoginOutHandle)
    _SP.VersionUpdateManager.Authentic.OnAuthenticDone:UnRegister(self.OnAuthenticDoneHandle)
  end
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
    self.OnLanguageChangedHandle = nil
  end
end

function c_UMG_VersionUpdate_MainWidget:OnLanguageChanged()
  self.WidgetBP.Btn_Notice.Txt_Item:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000030))
  self.WidgetBP.Btn_Setting.Txt_Item:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000031))
  self.WidgetBP.Btn_Exit.Txt_Item:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000061))
  local DescID = 1
  if self.IsLoggedIn then
    DescID = 1010000022
  else
    DescID = 1010000023
  end
  local BtnTextStr = _SP.MultiLanguageManager:GetLanguageTransData(DescID)
  self.WidgetBP.Btn_Change.Txt_Item:SetText(BtnTextStr)
  self:RefreshVersionText()
end

function c_UMG_VersionUpdate_MainWidget:RefreshVersionText()
  if self.WidgetBP.Txt_Version == nil then
    return
  end
  local version = HotUpdateUtils.GetDisplayVersion()
  if nil == version or "" == version then
    return
  end
  self.WidgetBP.Txt_Version:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1010000032, nil, version))
end

function c_UMG_VersionUpdate_MainWidget:GetDownloadSpeedTxt(byte)
  if nil == byte then
    return ""
  end
  if byte < 1024000 then
    return self:ByteToKB(byte) .. "KB/s"
  else
    return self:ByteToMB(byte) .. "MB/s"
  end
end

function c_UMG_VersionUpdate_MainWidget:GetProgressDesc(bytesDone, bytesTotal)
  if nil == bytesDone or nil == bytesTotal then
    return ""
  end
  local mbDescFmt = "%sMB"
  local gbDescFmt = "%sGB"
  local resDescFmt = "%s/%s"
  local doneDesc = string.format(gbDescFmt, self:ByteToGB(bytesDone))
  local totalDesc = string.format(gbDescFmt, self:ByteToGB(bytesTotal))
  if bytesDone < 1048576000 then
    doneDesc = string.format(mbDescFmt, self:ByteToMB(bytesDone))
  end
  if bytesTotal < 1048576000 then
    totalDesc = string.format(mbDescFmt, self:ByteToMB(bytesTotal))
  end
  return string.format(resDescFmt, doneDesc, totalDesc)
end

function c_UMG_VersionUpdate_MainWidget:ByteToKB(byte)
  return string.format("%.2f", byte / 1000)
end

function c_UMG_VersionUpdate_MainWidget:ByteToMB(byte)
  return string.format("%.2f", byte / 1000 / 1024)
end

function c_UMG_VersionUpdate_MainWidget:ByteToGB(byte)
  return string.format("%.2f", byte / 1000 / 1024 / 1024)
end

function c_UMG_VersionUpdate_MainWidget:ShowCommonDialog(config)
  self:SetWidgetLuaBindingValue("Render", 0)
  if type(config.title) == "number" then
    config.title = _SP.MultiLanguageManager:GetLanguageTransData(config.title)
  end
  local errorInfo = config.showErrorCode and self.VersionUpdate.ErrorInfo
  if errorInfo and errorInfo.ui_stage == self.CurrentUIStage then
    config.content = errorInfo.content_id or config.content
  else
    errorInfo = nil
  end
  if "number" == type(config.content) then
    config.content = _SP.MultiLanguageManager:GetLanguageTransData(config.content)
  end
  if errorInfo then
    local errorCode = tostring(errorInfo.error_code)
    if errorInfo.show_raw_error_code and errorInfo.raw_error_code ~= nil then
      errorCode = errorCode .. " / " .. tostring(errorInfo.raw_error_code)
    end
    config.content = UIUtil.AppendErrorCode(config.content, errorCode)
  end
  config.luaObject = self
  if _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate then
    _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate:OnOpenDialog(config)
  end
end

function c_UMG_VersionUpdate_MainWidget:ShowDialogWithPreDownloadCancel(config)
  if self.VersionUpdate.IsPreDownload then
    config.cancelCallBack = self.BindEvent_Btn_PreDownloadBack_OnClicked
    config.CancelDescId = self.ParentSubModule.SubModuleConfig.LocIDs.Cancel
  end
  self:ShowCommonDialog(config)
end

function c_UMG_VersionUpdate_MainWidget:ShowCommonProgress(config)
  self:SetWidgetLuaBindingValue("Render", 1.0)
  local downloadText = _SP.MultiLanguageManager:GetLanguageTransData(config.textId)
  local progress = math.min(1, math.max(0, tonumber(config.progress) or 0))
  self:SetWidgetLuaBindingValue("UMGDownLoadText", downloadText)
  self:SetWidgetLuaBindingValue("HotUpdatePercent", progress)
  self:SetWidgetLuaBindingValue("HotUpdatePercentText", string.format("%.2f", progress * 100) .. "%")
  self:SetWidgetLuaBindingValue("HotUpdatePercentDetail", config.progressDetail or "")
  if config.showUI then
    self.WidgetBP.TextBlock_Num:SetVisibility(config.hideDetail and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    if config.hideDetail then
      self.WidgetBP.TextBlock_Den:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if config.showUI and not self.DownloadingUIOnShow then
    self.WidgetBP.ProgressBar_HotUpdatePercent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.TextBlock_Notice:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.TextBlock_Progress:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.DownloadingUIOnShow = true
    self.WidgetBP.Btn_Change:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_ClearPSO:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Exit:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Setting:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_VersionUpdate_MainWidget:ShowDownloadProgress(renderValue)
  self.VerifyDisplayedProgress = nil
  self.WidgetBP.TextBlock_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Render", renderValue)
  local loadTotalSize = self.VersionUpdate:GetDownLoadTotalSize()
  local isFakeRecoveryActive = self.VersionUpdate:IsFakeRecoveryProgressActive()
  local loadProcess = isFakeRecoveryActive and self.VersionUpdate:GetFakeRecoveryDownloadProcess() or self.VersionUpdate:GetDownLoadProcess()
  local loadFileSize = isFakeRecoveryActive and self.VersionUpdate:GetFakeRecoveryDownloadedSize() or self.VersionUpdate:GetDownLoadFileSize()
  if self.VersionUpdate.IsPreDownload then
    local progress = _SP.VersionUpdateManager:GetPreDownloadProgress()
    loadTotalSize = progress.totalBytes
    loadFileSize = progress.downloadedBytes
    loadProcess = progress.downloadProgress * 100
    isFakeRecoveryActive = false
  end
  loadProcess = math.min(100, math.max(0, tonumber(loadProcess) or 0))
  loadTotalSize = math.max(0, tonumber(loadTotalSize) or 0)
  loadFileSize = math.max(0, tonumber(loadFileSize) or 0)
  if loadTotalSize > 0 then
    loadFileSize = math.min(loadFileSize, loadTotalSize)
  end
  local loadSpeed = self.VersionUpdate:GetDownloadSpeed()
  if nil ~= loadSpeed and loadSpeed < 0 then
    _SP.Logger.LogError(string.format("VersionUpdate: negative download speed from Dolphin: %d B/s", loadSpeed))
    loadSpeed = 0
  end
  local downloadTextId = _SP.VersionUpdateManager.IsFormal and 1010000049 or 1010000092
  local downloadText = _SP.MultiLanguageManager:GetLanguageTransData(downloadTextId)
  local loadSpeedDesc = self:GetDownloadSpeedTxt(loadSpeed)
  local loadProgressDesc = self:GetProgressDesc(loadFileSize, loadTotalSize)
  self:SetWidgetLuaBindingValue("UMGDownLoadText", downloadText)
  self:SetWidgetLuaBindingValue("HotUpdatePercent", loadProcess / 100)
  self:SetWidgetLuaBindingValue("HotUpdatePercentText", string.format("%.2f", loadProcess) .. "%")
  self:SetWidgetLuaBindingValue("HotUpdatePercentDetail", isFakeRecoveryActive and loadProgressDesc or string.format("%s (%s)", loadSpeedDesc, loadProgressDesc))
  if not self.DownloadingUIOnShow then
    self.WidgetBP.ProgressBar_HotUpdatePercent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.TextBlock_Notice:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.TextBlock_Progress:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.DownloadingUIOnShow = true
    self.WidgetBP.Btn_Change:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_ClearPSO:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Exit:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Setting:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_VersionUpdate_MainWidget:OnReceiveTick(stage)
  if not stage then
    return
  end
  if stage ~= UIStage.PSOCompiling and stage ~= UIStage.Downloading and stage ~= UIStage.SwitchTransition and stage ~= UIStage.LocalChecking and stage ~= UIStage.MountPaking then
    _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget  OnReceiveTick" .. stage)
  end
  self.CurrentUIStage = stage
  self:RefreshPreDownloadButtons()
  if stage ~= UIStage.Downloading and stage ~= UIStage.DownloadComplete and stage ~= UIStage.WaitExitConfirm then
    self.DownloadCompleteDisplayed = false
    self.VerifyDisplayedProgress = nil
  end
  local handler = self.stageHandlers[stage]
  if handler then
    handler(self)
  end
end

function c_UMG_VersionUpdate_MainWidget:OnShowDownloadingNoSpace()
  _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget OnReceiveTick: stages DownloadFailed ")
  self:ShowDialogWithPreDownloadCancel({
    showErrorCode = true,
    title = 1010000050,
    content = 1010300235,
    confirmCallBack = self.OnClickedGoOnDownload,
    cancelCallBack = self.OnClickedQuitDownload,
    ConfirmDescId = 1010000052,
    CancelDescId = 1010000016,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowDownLoad()
  _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget OnReceiveTick: stages ReceiveVersion ")
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local loadTotalSize = self.VersionUpdate:GetDownLoadTotalSize()
  loadTotalSize = self:ByteToGB(loadTotalSize)
  self:ShowDialogWithPreDownloadCancel({
    title = 1010000050,
    content = 1010000047,
    confirmCallBack = self.OnClickedAccept,
    cancelCallBack = self.OnClickedRefuse,
    CancelDescId = locIDs.ExitGame,
    isNotShowClose = true,
    downloadTips = _SP.MultiLanguageManager:GetLanguageTransData(1010000067) .. loadTotalSize .. " GB"
  })
  _SP.TrackSystem:ActiveAppLifecycleTrack({}, 110)
end

function c_UMG_VersionUpdate_MainWidget:ShowDownloadTailProcessing(bComplete)
  local progress = 1
  if not bComplete then
    progress = math.max(self.VerifyDisplayedProgress or 0, self.VersionUpdate:GetDownloadTailProgress())
    self.VerifyDisplayedProgress = progress
  end
  self:ShowCommonProgress({
    textId = 1010000184,
    progress = progress,
    progressDetail = "",
    hideDetail = true,
    showUI = true
  })
  if bComplete then
    self.VerifyDisplayedProgress = nil
  end
end

function c_UMG_VersionUpdate_MainWidget:OnShowDownLoadInfo()
  if self.VersionUpdate:IsDownloadTailProcessing() then
    if not self.DownloadCompleteDisplayed then
      self:ShowDownloadProgress(1.0)
      self.DownloadCompleteDisplayed = true
      return
    end
    self:ShowDownloadTailProcessing(false)
    return
  end
  self.DownloadCompleteDisplayed = false
  self:ShowDownloadProgress(1.0)
end

function c_UMG_VersionUpdate_MainWidget:OnShowDownLoadEnd()
  if self.VersionUpdate:WasDownloadTailProcessingAtCompletion() then
    self:ShowDownloadTailProcessing(true)
    return
  end
  self:ShowDownloadProgress(1.0)
end

function c_UMG_VersionUpdate_MainWidget:OnShowDownLoadAPP()
  local platform = string.lower(tostring(_SP.GEnv.Platform or ""))
  local channel = _SP.VersionUpdateManager:GetVersionUpdateChannel()
  local contentId = 1010000079
  if "win64" == platform or "windows" == platform or "editor" == platform then
    if channel.IsBilibili then
      contentId = 1010310035
    else
      contentId = 1010000194
    end
  elseif "android" == platform then
    if channel.IsBilibili then
      contentId = 1010310035
    else
      contentId = 1010310036
    end
  elseif "ios" == platform then
    contentId = 1010310036
  elseif "ps5" == platform then
    contentId = 1010000063
  end
  self:ShowCommonDialog({
    title = 1010000050,
    content = contentId,
    confirmCallBack = self.OnClickedConfirmUpdateApp,
    ConfirmDescId = 1010000080,
    CancelDescId = 1010000016,
    isNotShowClose = true
  })
  _SP.TrackSystem:ActiveAppLifecycleTrack({}, 125)
end

function c_UMG_VersionUpdate_MainWidget:OnShowResDownload()
  self:ShowCommonDialog({
    title = 1010000050,
    content = 1010000071,
    confirmCallBack = self.OnClickedResourceRestoreComplete,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowNeedRestart()
  local restartOrder = self.VersionUpdate.RestartRequestOrder or {}
  local contentId = 1010000154
  if 1 == #restartOrder and restartOrder[1] == RestartReason.SoStaged then
    contentId = 1010000150
  elseif 1 == #restartOrder and restartOrder[1] == RestartReason.SoRollback then
    contentId = 1010000193
  end
  self:ShowCommonDialog({
    title = 1010000050,
    content = contentId,
    confirmCallBack = self.OnClickedRestartGame,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowSoHotUpdateFailed()
  self:ShowCommonDialog({
    showErrorCode = true,
    title = 1010000050,
    content = 1010000152,
    confirmCallBack = self.OnClickedQuitGame,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowResNoNeedToDownload()
  self:ShowCommonDialog({
    title = 1010000050,
    content = 1010000072,
    confirmCallBack = self.OnClickedResNoNeed2Restore,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowSwitchModule()
  if self.UpdateStartAudioID then
    _SP.AudioUtil.StopPlayAudio(self.UpdateStartAudioID)
    self.UpdateStartAudioID = nil
  end
  _SP.AudioUtil.PlayAudioAt2DSync(14208)
  self.bTransitionVideoEverPlayed = false
  self.TransitionStartTime = os.time()
  self.WidgetBP.ProgressBar_HotUpdatePercent:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.TextBlock_Notice:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.TextBlock_Progress:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.TextBlock_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.TextBlock_Den:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Change:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Exit:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Setting:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_ClearPSO:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.DownloadingUIOnShow = false
end

function c_UMG_VersionUpdate_MainWidget:OnShowSwitchTransition()
  local isPlaying = _SP.VersionUpdateManager.Resource:IsUpdate2LoginVidPlaying()
  if isPlaying then
    self.bTransitionVideoEverPlayed = true
  end
  local bFinished = self.bTransitionVideoEverPlayed and not isPlaying
  local bTimeout = os.time() - self.TransitionStartTime >= 5
  if bFinished or bTimeout then
    self.VersionUpdate:OnSwitchTransitionDone()
  end
end

function c_UMG_VersionUpdate_MainWidget:OnShowExitConfirm()
  self:ShowCommonDialog({
    title = 1010000016,
    content = 1010000019,
    confirmCallBack = self.OnClickedQuitGame,
    cancelCallBack = self.OnClickedCancelQuitGame
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowClientVerErr()
  local isPreDownload = self.VersionUpdate.IsPreDownload
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  self:ShowCommonDialog({
    showErrorCode = true,
    title = isPreDownload and locIDs.Prompt or locIDs.Error,
    content = 1010000015,
    confirmCallBack = isPreDownload and self.BindEvent_Btn_PreDownloadBack_OnClicked or self.OnClickedQuitGame,
    ConfirmDescId = isPreDownload and locIDs.Cancel or nil,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowIoStoreFileInfoErr()
  self:ShowCommonDialog({
    showErrorCode = true,
    title = 1010000016,
    content = 1010000196,
    confirmCallBack = self.OnClickedQuitGame,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowSdkPlatformUnavailable()
  local locIds = self.ParentSubModule.SubModuleConfig.LocIDs
  self:ShowCommonDialog({
    showErrorCode = true,
    title = locIds.Prompt,
    content = locIds.SdkPlatformUnavailable,
    ConfirmDescId = locIds.ExitGame,
    confirmCallBack = self.OnClickedQuitGame,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowClientUrlGetRetry()
  _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget:OnShowClientUrlGetRetry")
  local args = {
    showErrorCode = true,
    title = 1010000050,
    content = self.VersionUpdate and self.VersionUpdate.ClientUrlAreaInvalid and 1010000189 or 1010000183,
    confirmCallBack = self.OnClickedGetResVerRetry,
    isNotShowClose = true
  }
  args.cancelCallBack = self.OnClickedGetResVerQuit
  self:ShowDialogWithPreDownloadCancel(args)
end

function c_UMG_VersionUpdate_MainWidget:OnShowResVerGetRetry()
  _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget:OnShowResVerGetRetry ")
  local args = {
    showErrorCode = true,
    title = 1010000050,
    content = 1010000089,
    confirmCallBack = self.OnClickedGetResVerRetry,
    isNotShowClose = true
  }
  args.cancelCallBack = self.OnClickedGetResVerQuit
  self:ShowDialogWithPreDownloadCancel(args)
end

function c_UMG_VersionUpdate_MainWidget:OnClickedGetResVerRetry()
  if self.VersionUpdate then
    self.VersionUpdate:OnclickedResVerGetRetry()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnClickedGetResVerQuit()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickedResVerGetQuit()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:GetDownloadFailureTextId(failureKind)
  local failureTextIds = self.ParentSubModule.SubModuleConfig.LocIDs.DownloadFailure
  local textId = failureTextIds[failureKind] or failureTextIds.Unknown
  local platform = string.lower(tostring(_SP.GEnv.Platform or ""))
  if "Extract" == failureKind and ("android" == platform or "ios" == platform) then
    textId = failureTextIds.MobileExtract
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.MultiLanguageManager.StartUpTable, textId)
  if nil == row or nil == row.TransInfo then
    return failureTextIds.Unknown
  end
  return textId
end

function c_UMG_VersionUpdate_MainWidget:OnShowDownloadFailed()
  _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget OnReceiveTick: stages DownloadFailed ")
  local contentId = self:GetDownloadFailureTextId(self.VersionUpdate:GetDownloadFailureKind())
  self:ShowDialogWithPreDownloadCancel({
    showErrorCode = true,
    title = 1010000050,
    content = contentId,
    confirmCallBack = self.OnClickedGoOnDownload,
    cancelCallBack = self.OnClickedQuitDownload,
    ConfirmDescId = 1010000052,
    CancelDescId = 1010000016,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowCheckNetworkStatusFailed()
  _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget OnReceiveTick: stages CheckNetworkStatusFailed ")
  self:ShowDialogWithPreDownloadCancel({
    showErrorCode = true,
    title = 1010000083,
    content = 1010000084,
    confirmCallBack = self.OnClickedNetworkCheckRetry,
    ConfirmDescId = 1010000085,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnClickedNetworkCheckRetry()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickNetworkCheckRetry()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnShowPreDownloadNoSpace()
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  self:ShowCommonDialog({
    showErrorCode = true,
    title = locIDs.Prompt,
    content = self.VersionUpdate.PreDownloadNoSpaceMessage,
    confirmCallBack = self.BindEvent_Btn_PreDownloadBack_OnClicked,
    ConfirmDescId = locIDs.Confirm,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowCloseGameConfirm()
  if self.VersionUpdate == nil then
    _SP.Logger.LogError("VersionUpdate is nil")
    return
  end
  self:ShowCommonDialog({
    showErrorCode = true,
    title = 1010000083,
    content = self.VersionUpdate.CloseGameMessage,
    confirmCallBack = self.OnClickedQuitGame,
    ConfirmDescId = 1010000085,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowDeviceIdError()
  if self.VersionUpdate == nil then
    _SP.Logger.LogError("VersionUpdate is nil")
    return
  end
  self:ShowCommonDialog({
    showErrorCode = true,
    title = 1010000083,
    content = 1010000126,
    confirmCallBack = self.OnShowAccountForbidden_Internal,
    ConfirmDescId = 1010000085,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowAccountForbidden()
  if self.VersionUpdate == nil then
    _SP.Logger.LogError("VersionUpdate is nil")
    return
  end
  self:ShowCommonDialog({
    showErrorCode = true,
    title = 1010000083,
    content = 1010000003,
    confirmCallBack = self.OnShowAccountForbidden_Internal,
    ConfirmDescId = 1010000085,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowAccountForbidden_Internal()
  _SP.VersionUpdateManager.Authentic:HeLogout(false)
  self.VersionUpdate:OnClickedBackToAuth()
end

function c_UMG_VersionUpdate_MainWidget:OnShowAuditResRestoreUnavailable()
  self:ShowCommonDialog({
    title = 1010000050,
    content = 1010000186,
    confirmCallBack = self.OnClickedAuditResRestoreUnavailable,
    ConfirmDescId = 1010000085,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnClickedAuditResRestoreUnavailable()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickedAuditResRestoreUnavailable()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnVerUpdCommonFail()
  if self.VersionUpdate == nil then
    _SP.Logger.LogError("VersionUpdate is nil")
    return
  end
  self:ShowCommonDialog({
    showErrorCode = true,
    title = 1010000083,
    content = 1038,
    confirmCallBack = self.OnShowAccountForbidden_Internal,
    ConfirmDescId = 1010000085,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowLocalCheckStart()
  local totalSize = self.VersionUpdate:GetMD5File2CheckTotalNum()
  local curSize = 0
  local progress = totalSize > 0 and curSize / totalSize or 0
  self:ShowCommonProgress({
    textId = 1010000129,
    progress = progress,
    progressDetail = string.format("%s/%s", tostring(curSize), tostring(totalSize)),
    showUI = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowLocalChecking()
  local totalSize = self.VersionUpdate:GetMD5File2CheckTotalNum()
  local curSize = self.VersionUpdate:GetCurCheckedMD5FilesNum()
  local progress = totalSize > 0 and curSize / totalSize or 0
  self:ShowCommonProgress({
    textId = 1010000129,
    progress = progress,
    progressDetail = string.format("%s/%s", tostring(curSize), tostring(totalSize)),
    showUI = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowLocalCheckComplete()
  local totalSize = self.VersionUpdate:GetMD5File2CheckTotalNum()
  self:ShowCommonProgress({
    textId = 1010000129,
    progress = 1,
    progressDetail = string.format("%s/%s", tostring(totalSize), tostring(totalSize)),
    showUI = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowPSOCompileStart()
  local stat = self.VersionUpdate:GetPSOCurStats()
  local loadTotalSize = stat.TotalCompletedTasks + stat.TotalActiveTasks + stat.TotalWaitingTasks + stat.TotalSkippedTasks
  local loadedSize = stat.TotalCompletedTasks + stat.TotalSkippedTasks
  local loadProcess = 0 ~= loadTotalSize and loadedSize / loadTotalSize or 0
  self:ShowCommonProgress({
    textId = 1010000130,
    progress = loadProcess,
    progressDetail = "",
    hideDetail = true,
    showUI = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowPSOCompiling()
  local stat = self.VersionUpdate:GetPSOCurStats()
  local loadTotalSize = stat.TotalCompletedTasks + stat.TotalActiveTasks + stat.TotalWaitingTasks + stat.TotalSkippedTasks
  local loadedSize = stat.TotalCompletedTasks + stat.TotalSkippedTasks
  local loadProcess = 0 ~= loadTotalSize and loadedSize / loadTotalSize or 0
  self:ShowCommonProgress({
    textId = 1010000130,
    progress = loadProcess,
    progressDetail = "",
    hideDetail = true,
    showUI = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnShowPSOCompileComplete()
  self:ShowCommonProgress({
    textId = 1010000130,
    progress = 1,
    progressDetail = "",
    hideDetail = true,
    showUI = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnClickedGoOnDownload()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickedDownloadFailedContinue()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnClickedQuitDownload()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickedDownloadFailedQuit()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnClickedAccept()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickedAcceptDownload()
    _SP.UIManager:HideToastWidget()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnClickedResourceRestoreComplete()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickedRefuse()
    _SP.Logger.Log("ResourceRestoreComplete")
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnClickedResNoNeed2Restore()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickedResNoNeed2Restore()
    _SP.Logger.Log("ResourceRestoreComplete")
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnClickedRefuse()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickedRefuse()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack({}, 120)
end

function c_UMG_VersionUpdate_MainWidget:OnClickedConfirm()
  if self.VersionUpdate then
    self.VersionUpdate:OnClickedDownloadConfirm()
    _SP.UIManager:ShowLoginWidget()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:Btn_LimitAge_OnButtonClicked()
  local LoginModule = _SP.ModuleManager.CurrentModule.SubModules.LoginV1
  if LoginModule then
    LoginModule:OpenLimitAge()
  end
  local VersionUpdateModule = _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate
  if VersionUpdateModule then
    VersionUpdateModule:OpenAgreementPopup("LimitAge")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnClickedConfirmUpdateApp()
  _SP.TrackSystem:ActiveAppLifecycleTrack({result = 1}, 126)
  local launched, reason, errorCode = _SP.VersionUpdateManager:VersionUpdateJump()
  if false == launched then
    self.VersionUpdate:NoticeBasePackageDownloadFailed(reason, errorCode)
    return
  end
  self:OnClickedQuitGame()
end

function c_UMG_VersionUpdate_MainWidget:OnShowBasePackageDownloadFailed()
  self:ShowCommonDialog({
    showErrorCode = true,
    title = 1010000050,
    content = 1010000203,
    ConfirmDescId = 1010000204,
    CancelDescId = 1010000205,
    confirmCallBack = self.OnClickedRetryBasePackageDownload,
    cancelCallBack = self.OnClickedQuitGame,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnClickedRetryBasePackageDownload()
  local launched, reason, errorCode = _SP.VersionUpdateManager:TryLaunchAndroidBasePackageDownload()
  if launched then
    self:OnClickedQuitGame()
  else
    self.VersionUpdate:NoticeBasePackageDownloadFailed(reason, errorCode)
  end
end

function c_UMG_VersionUpdate_MainWidget:OnClickedRefuseUpdateApp()
  _SP.TrackSystem:ActiveAppLifecycleTrack({result = 2}, 126)
  self:OnClickedQuitGame()
end

function c_UMG_VersionUpdate_MainWidget:OnClickedRestartGame()
  local platform = string.lower(tostring(_SP.GEnv.Platform or ""))
  if "ios" == platform then
    self:OnClickedQuitGame()
  else
    UE.USPGameLuaFunctionLibrary.RestartApplication()
  end
end

function c_UMG_VersionUpdate_MainWidget:OnClickedQuitGame()
  self.VerifyDisplayedProgress = nil
  _SP.SPUtil.ExitGame()
end

function c_UMG_VersionUpdate_MainWidget:OnClickedCancelQuitGame()
  if self.VersionUpdate then
    self.VersionUpdate:OnExitCanceled()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:OnHeLoginOut()
  self.IsLoggedIn = false
  self:UpdateButtonChangeText()
  self.WidgetBP.Btn_Change:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Btn_ClearPSO:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Exit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Btn_Setting:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_VersionUpdate_MainWidget:OnAuthenticDone(ChannelUserName)
  self.IsLoggedIn = true
  self:UpdateButtonChangeText()
  self.WidgetBP.Btn_Change:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_ClearPSO:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Exit:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Setting:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_VersionUpdate_MainWidget:AwakeAuthLogin_Clicked()
  if not _SP.GEnv.AuthRequired then
    return
  end
  local authentic = _SP.VersionUpdateManager.Authentic
  if _SP.GEnv.AuthRequired and not _SP.VersionUpdateManager:IsOnHeLogin() then
    authentic:HeLogin()
    return
  end
end

function c_UMG_VersionUpdate_MainWidget:SetLoginEntryPromptVisible(bVisible)
  local WidgetBP = self.WidgetBP
  if nil == WidgetBP or nil == WidgetBP.Overlay_StartNotice then
    return
  end
  if not bVisible then
    WidgetBP.Overlay_StartNotice:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local authentic = _SP.VersionUpdateManager.Authentic
  if authentic and authentic.IsLoggedIn then
    return
  end
  self:RefreshStartNoticeText()
  WidgetBP.Overlay_StartNotice:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_VersionUpdate_MainWidget:RefreshStartNoticeText()
  local WidgetBP = self.WidgetBP
  if nil == WidgetBP then
    return
  end
  local rawText = _SP.MultiLanguageManager:GetLanguageTransData(1010000081)
  local promptText = _SP.RichTextUtil.TryRichTextConversation(rawText)
  local textBlock = WidgetBP.TextBlock_Start
  if nil ~= textBlock then
    textBlock:SetText(promptText)
  end
  local promptIcon = WidgetBP.InputPrompt_Start
  if nil ~= promptIcon then
    promptIcon:SetText("<img id=\"Gamepad_FaceButton_Bottom\"/>")
  end
end

function c_UMG_VersionUpdate_MainWidget:Button_LimitAge_OnButtonClicked()
  local LoginModule = _SP.ModuleManager.CurrentModule.SubModules.LoginV1
  if LoginModule then
    LoginModule:OpenLimitAge()
  end
  local VersionUpdateModule = _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate
  if VersionUpdateModule then
    VersionUpdateModule:OpenAgreementPopup("LimitAge")
  end
end

function c_UMG_VersionUpdate_MainWidget:BtnChangeOnClicked()
  if _SP.GEnv.AuthRequired then
    if self.IsLoggedIn then
      local LoginModule = _SP.ModuleManager.CurrentModule.SubModules.LoginV1
      if LoginModule then
        LoginModule:OpenLoginOutPopup()
      else
        _SP.VersionUpdateManager.Authentic:HeLogout(false)
      end
    else
      _SP.VersionUpdateManager.Authentic:HeLogin()
    end
  else
    self.IsLoggedIn = not self.IsLoggedIn
    self:UpdateButtonChangeText()
  end
end

function c_UMG_VersionUpdate_MainWidget:BindEvent_Btn_ClearPSO_Btn_Item_OnClicked()
  self:ShowCommonDialog({
    title = 1010300371,
    content = 1010300372,
    confirmCallBack = self.OnConfirmClearPSO,
    cancelCallBack = self.OnCancelClearPSO,
    ConfirmDescId = 1010300233,
    CancelDescId = 1010300232,
    isNotShowClose = true
  })
end

function c_UMG_VersionUpdate_MainWidget:OnConfirmClearPSO()
  _SP.Logger.Log("c_UMG_VersionUpdate_MainWidget:ClearPSO confirmed, clearing PSO markers")
  UE.UPSOCompileExt.Get():ClearPSOMarkers()
end

function c_UMG_VersionUpdate_MainWidget:OnCancelClearPSO()
end

function c_UMG_VersionUpdate_MainWidget:BtnExitOnClicked()
  if self.VersionUpdate then
    self.VersionUpdate:OnExitClicked()
  else
    _SP.Logger.LogError("VersionUpdate is nil")
  end
end

function c_UMG_VersionUpdate_MainWidget:BtnSettingOnClicked()
  _SP.ModuleManager.CurrentModule.SubModules.GameSettingUI:OnOpenUI()
end

function c_UMG_VersionUpdate_MainWidget:UpdateButtonChangeText()
  local DescID = 1
  if self.IsLoggedIn then
    DescID = 1010000022
  else
    DescID = 1010000023
  end
  local BtnTextStr = _SP.MultiLanguageManager:GetLanguageTransData(DescID)
  self.WidgetBP.Btn_Change.Txt_Item:SetText(BtnTextStr)
end

function c_UMG_VersionUpdate_MainWidget:SetupBtns()
  self.WidgetBP.Btn_ResRestore:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Notice:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Change:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.BindBtnChange = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Change.Btn_Item.OnClicked, self, function()
    self:BtnChangeOnClicked()
  end)
  self.WidgetBP.Btn_ClearPSO:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Exit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.BindBtnExit = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Exit.Btn_Item.OnClicked, self, function()
    self:BtnExitOnClicked()
  end)
  self.WidgetBP.Btn_Setting:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.BindBtnSetting = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Setting.Btn_Item.OnClicked, self, function()
    self:BtnSettingOnClicked()
  end)
  self:UpdateButtonChangeText()
  self.WidgetBP.Btn_Exit.Txt_Item:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010000061))
  self:RefreshPreDownloadButtons()
end

function c_UMG_VersionUpdate_MainWidget:RefreshPreDownloadButtons()
  local preDownload = self.VersionUpdate.IsPreDownload
  self:SetWidgetLuaBindingValue("Btn_PreDownloadBack_Visibility", not (not preDownload or self.IsLeavingPreDownload) and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  if preDownload or _SP.VersionUpdateManager.RegionUtil:IsOverseaPkg() then
    self:SetWidgetLuaBindingValue("Overlay_LimitAge_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Overlay_LimitAge_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_VersionUpdate_MainWidget:BindEvent_Btn_PreDownloadBack_OnClicked()
  if self.VersionUpdate:CancelPreDownload() then
    self.IsLeavingPreDownload = true
    self:SetWidgetLuaBindingValue("Btn_PreDownloadBack_bIsEnabled", false)
    self:RefreshPreDownloadButtons()
  end
end

function c_UMG_VersionUpdate_MainWidget:ReleaseBtns()
  if self.BindBtnChange then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBtnChange)
  end
  if self.BindBtnExit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBtnExit)
  end
  if self.BindBtnSetting then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBtnSetting)
  end
end

return c_UMG_VersionUpdate_MainWidget
