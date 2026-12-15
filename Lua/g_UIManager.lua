local UIManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
UIManager.UIManagerConfig = _SP.MakeClass("Global/GlobalSystem/UImanager/UIManagerConfig"):New()

function UIManager:OnInitialize()
  self.profileName = "g_UIManager"
  self:ConfigureWidgetButtonAudio()
  local CPPUIManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameUIManager.StaticClass())
  if nil == CPPUIManager then
    _SP.Logger.LogWarn("UIManager:Initialize CPPUIManager is nil")
    return
  end
  CPPUIManager:SetListWidgetPoolMode(UE.ESPListWidgetPoolMode.V2)
  self.UIManager = CPPUIManager
  self:RegisterWidgetAudioDefaultsConfig()
  self.MulticastDelegate_OnLanguageChanged = _SP.DeclarationUtil:LuaMultiCastDelegate()
  self.PendingFontLanguageCode = nil
  self.FontResidentCacheCompleteHandle = nil
  self.MartianFont = nil
  self.MartianFontLoadHandle = nil
  self.MartianOperationId = 0
  self.MartianPendingEnable = false
  self.MartianPreviousLanguageType = nil
  self.MartianRestoring = false
  self:RegisterCPPAssetPath()
  self:ConfigureTextLocalizationWhitelist()
  self:ConfigureFontResidentCache()
  self:RegisterNavigationTrackPerformanceConfig()
  self:RegisterLayerRootOrderRegistryConfig()
  self.LanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnMultiLanguageChanged)
  self.SceneWidgetLoadInfo = {}
  self.RequestUIPoolCallBackMap = {}
  self.UIPoolHandleMap = {}
  self.UIPoolCreateFinishedFlags = {}
  self.UIPoolPendingNotifyCreateFinished = {}
  self.UIPoolV2CreateInFlight = 0
  self.bEnableUIDebug = false
  self.bEnableViewModelLog = false
  self.bErrorPanelShow = false
  self.bDisableErrorPanel = false
  self.bHomeKeyValid = true
  self.bDebugDefaultTextReplaceEnable = true
  self.bEnableDefaultTextReplaceFromGM = true
  self.bDebugCodeTextReplaceEnable = false
  self.bEnableCodeTextReplaceGM = false
  self.DisableInputMap = {}
  self.CommonItemUIList = {}
  self.PrepareBPPathList = {}
  self.CommonUIExpansionInfo = {}
  self.CommonUIExpansionLastFree = {}
  self.DisableNavigationMap = {}
  self.CommonLoadingWidget = nil
  self.CommonToastUI = nil
  self.UILoader = _SP.MakeClass("Global/GlobalSystem/UIManager/UILoader/lt_UILoader").New()
  self.WidgetMemoryAudit = _SP.MakeClass("Global/GlobalSystem/UIManager/UIWidgetMemoryAudit").New()
  self.WidgetMemoryAudit:OnInitialize(self.UIManagerConfig.WidgetMemoryAudit)
  self.IconLoaderClass = _SP.MakeClass("Global/GlobalSystem/UIManager/IconLoader/lt_IconLoader")
  self.IconLoaderPool = _SP.BaseType.ObjectPool:new(self, self.InnerCreateIconLoader, self.OnResetIconLoader, self.OnRecycleIconLoader)
  self.RichTextParser_InputActionImage = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_InputActionImage").New()
  self.RichTextPaster_InputTypeOnly = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_InputTypeOnly").New()
  self.RichTextParser_Time = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_Time").New()
  self.RichTextParser_Address = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_Address").New()
  self.RichTextParser_Blank = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_Blank").New()
  self.RichTextParser_Date = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_Date").New()
  self.RichTextParser_Number = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_Number").New()
  self.RichTextParser_Gender = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_Gender").New()
  self.RichTextParser_GenderNoBracket = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_GenderNoBracket").New()
  self.RichTextParser_Annotation = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_Annotation").New()
  self.RichTextParser_Localize = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_Localize").New()
  self.RichTextParser_NBSP = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_NBSP").New()
  self.RichTextParser_WP_Blackboard = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_WPBlackboard").New()
  self.RichTextParser_PlayerName = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_PlayerName").New()
  self.RichTextParser_TextMask = _SP.MakeClass("Global/GlobalSystem/UImanager/RichTextParser/RichTextParser_TextMask").New()
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_InputActionImage)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextPaster_InputTypeOnly)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_Time)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_Address)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_Blank)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_Date)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_Number)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_Gender)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_GenderNoBracket)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_Annotation)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_Localize)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_NBSP)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_WP_Blackboard)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_PlayerName)
  _SP.RichTextUtil.RegisterRichTextParser(self.RichTextParser_TextMask)
  self.UIAudioEndEventCenter = _SP.MakeClass("Global/GlobalSystem/UIManager/UIAudioEndEventCenter").New()
  self.WidgetAnimationPlayer = _SP.MakeClass("Global/GlobalSystem/UIManager/UIManagerSubTable/lt_WidgetAnimationPlayer").New()
  self.UITransitionController = _SP.MakeClass("Global/GlobalSystem/UIManager/UIManagerSubTable/lt_UITransitionController").New()
  self.UITransitionController:OnInitialize()
  self.RichTextReParser = _SP.MakeClass("Util/RichTextUtil/RichTextReParser").New()
  self.LocalizeReParser = _SP.MakeClass("Util/LocalizeUtil/LocalizeReParser").New()
  self.TableMonitorClass = _SP.MakeClass("Global/Common/TableDataMonitor")
  self.UIIconManager = require("Global/GlobalSystem/UIManager/UIIconManager")
  self.UIItemBPManager = require("Global/GlobalSystem/UIManager/UIItemBPManager")
  self.UIFunctionLibrary = require("Global/GlobalSystem/UIManager/UIFunctionLibrary/UIFunctionLibrary")
  self.UIRedDotManager = _SP.MakeClass("Global/GlobalSystem/UIManager/UIRedDotManager").New()
  self.UIMouseCursorManager = _SP.MakeClass("Global/GlobalSystem/UIManager/UIMouseCursorManager").New()
  self.UINavigationActionBarManager = require("Global/GlobalSystem/UIManager/UINavigationActionBarManager")
  self.UINavigationActionBarManager:OnConstruct()
  self.UIInputManager = _SP.MakeClass("Global/GlobalSystem/UIManager/UIInputManager").New()
  self._netLockTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self._netLockTimer:Bind(self, self.OnNetLockTimeOut)
  self.bNetLocked = false
  self:OnNetworkLockStateChange(false)
  self.CommonItemUICreateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Handle_SceneWidgetCreated = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnViewModelSceneWidgetCreated, self, self.CPPCallBack_SceneWidgetCreated)
  self.Handle_PoolItemCreateFinish = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnUIPoolItemCreatedFinish, self, self.OnUIPoolItemCreatedFinish)
  self.Handle_PoolItemExpansionFinish = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnUIPoolItemExpansionFinish, self, self.OnUIPoolItemExpansionFinish)
  self.Handle_PoolItemLimitReached = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnUIPoolItemLimitReached, self, self.OnUIPoolItemLimitReached)
  self.MulticastDelegate_OnWidgetClosed = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MulticastDelegate_OnWidgetClosed_WidgetName = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MulticastDelegate_OnWidgetOpened = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MulticastDelegate_OnSafeZoneMarginChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MulticastDelegate_OnHomeKeyValidChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:RegisterWidgetLayer()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.LoadParamPool = _SP.BaseType.SimpleObjectPool:new({})
  self.UILoaderHandleClass = _SP.MakeClass("Global/GlobalSystem/UIManager/UILoader/lt_UILoader_WidgetCreateHandle")
  self:RegisterBottomPlayerInfo()
  if nil ~= _SP.MultiLanguageManager.LanguageTable then
    self.PendingFontLanguageCode = _SP.MultiLanguageManager.LanguageTable
    self:TryApplyPendingFontLanguage()
  end
  self:SetDebugCodeTextReplaceEnable(false)
end

function UIManager:UILog(...)
  if self.bEnableUIDebug == true then
    _SP.Logger.LogWithGFrameNumber(...)
  end
end

function UIManager:UIWarning(...)
  if self.bEnableUIDebug == true then
    _SP.Logger.LogWarn(...)
  end
end

function UIManager:RegisterListenOnWidgetClosed(LuaObject, CallBack, ...)
  return self.MulticastDelegate_OnWidgetClosed:Register(LuaObject, CallBack, ...)
end

function UIManager:UnRegisterListenOnWidgetClosed(Handle)
  return self.MulticastDelegate_OnWidgetClosed:UnRegister(Handle)
end

function UIManager:RegisterListenOnWidgetOpened(LuaObject, CallBack, ...)
  return self.MulticastDelegate_OnWidgetOpened:Register(LuaObject, CallBack, ...)
end

function UIManager:UnRegisterListenOnWidgetOpened(Handle)
  return self.MulticastDelegate_OnWidgetOpened:UnRegister(Handle)
end

function UIManager:RegisterListenOnSafeZoneMarginChanged(LuaObject, CallBack, ...)
  return self.MulticastDelegate_OnSafeZoneMarginChanged:Register(LuaObject, CallBack, ...)
end

function UIManager:UnRegisterListenOnSafeZoneMarginChanged(Handle)
  return self.MulticastDelegate_OnSafeZoneMarginChanged:UnRegister(Handle)
end

function UIManager:OnNetLockTimeOut()
  if self.bNetLocked then
    local MainWidget = self:GetMainWidget()
    if nil ~= MainWidget and nil ~= MainWidget.UMG_WaitingLoading then
      MainWidget.UMG_WaitingLoading:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  self._netLockTimer:Reset()
end

function UIManager:OnCoreTick(DeltaTime)
  if self._netLockTimer:IsStart() then
    self._netLockTimer:TickEvent(DeltaTime)
  end
  self:FlushPendingUIPoolCreateFinished()
  if self.UILoader ~= nil then
    self.UILoader:OnCoreTick(DeltaTime)
  end
  if nil ~= self.WidgetMemoryAudit then
    self.WidgetMemoryAudit:OnCoreTick(DeltaTime)
  end
  if nil ~= self.RichTextReParser then
    self.RichTextReParser:OnCoreTick(DeltaTime)
  end
  if self.UIRedDotManager then
    self.UIRedDotManager:OnCoreTick(DeltaTime)
  end
  if self.UIGlobalNtfController then
    self.UIGlobalNtfController:OnCoreTick(DeltaTime)
  end
  if self.UIAudioEndEventCenter then
    self.UIAudioEndEventCenter:OnCoreTick(DeltaTime)
  end
  if nil ~= self.UITransitionController then
    self.UITransitionController:OnCoreTick(DeltaTime)
  end
end

function UIManager:OnUnInitialize()
  self:SetDebugDefaultTextReplaceEnable(false)
  self:SetDebugCodeTextReplaceEnable(false)
  if self.FontResidentCacheCompleteHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FontResidentCacheCompleteHandle)
    self.FontResidentCacheCompleteHandle = nil
  end
  if nil ~= self.MartianFontLoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.MartianFontLoadHandle)
    self.MartianFontLoadHandle = nil
  end
  self.MartianOperationId = (self.MartianOperationId or 0) + 1
  self.MartianPendingEnable = false
  self.MartianRestoring = false
  self.MartianFont = nil
  self.MartianPreviousLanguageType = nil
  self.PendingFontLanguageCode = nil
  if nil ~= self.LanguageChangedHandle then
    if nil ~= _SP.MultiLanguageManager and nil ~= _SP.MultiLanguageManager.OnLanguageChangedDelegate then
      _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.LanguageChangedHandle)
    end
    self.LanguageChangedHandle = nil
  end
  _SP.NetWork.LockStateCallBack:UnBind()
  self.ViewModelInLua = {}
  self.ViewModelLoadingMap = {}
  self.WidgetLoadingMap = {}
  self.CommonItemUIList = {}
  self.PrepareBPPathList = {}
  self.CommonUIExpansionInfo = {}
  self.CommonUIExpansionLastFree = {}
  self.DisableInputMap = {}
  self.CommonLoadingWidget = nil
  self.CommonToastUI = nil
  self.UIItemBPManager:OnUninitialize()
  self.UIMouseCursorManager:OnUnInitialize()
  self.UIFunctionLibrary = nil
  if self.UINavigationActionBarManager then
    self.UINavigationActionBarManager:OnUnInitialize()
    self.UINavigationActionBarManager = nil
  end
  if self.UIInputManager then
    self.UIInputManager:OnUnInitialize()
    self.UIInputManager = nil
  end
  self.RichTextReParser:OnUnInitialize()
  self.RichTextReParser = nil
  self.LocalizeReParser = nil
  self.DisableNavigationMap = nil
  if nil ~= self.WidgetAnimationPlayer then
    self.WidgetAnimationPlayer:OnUnInitialize()
    self.WidgetAnimationPlayer = nil
  end
  if nil ~= self.UITransitionController then
    self.UITransitionController:OnUnInitialize()
    self.UITransitionController = nil
  end
  if nil ~= self.UIBlurController then
    self.UIBlurController:OnDestroy()
    self.UIBlurController = nil
  end
  if nil ~= self.UIGlobalNtfController then
    self.UIGlobalNtfController:OnUnInitialize()
    self.UIGlobalNtfController = nil
  end
  if nil ~= self.UILoader then
    self.UILoader:OnUnInitialize()
  end
  if nil ~= self.WidgetMemoryAudit then
    self.WidgetMemoryAudit:OnUnInitialize()
    self.WidgetMemoryAudit = nil
  end
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_InputActionImage)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextPaster_InputTypeOnly)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_Time)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_Address)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_Blank)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_Date)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_Number)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_Gender)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_GenderNoBracket)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_Annotation)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_Localize)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_NBSP)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_WP_Blackboard)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_PlayerName)
  _SP.RichTextUtil.UnRegisterRichTextParser(self.RichTextParser_TextMask)
  self.UIPoolCreateFinishedFlags = {}
  self.UIPoolPendingNotifyCreateFinished = {}
  for key, value in pairs(self.UIPoolHandleMap) do
    if nil ~= value.UsingMap then
      self:DestroyUIPool(value)
    else
      value:OnDestroy()
    end
  end
  self.UIPoolHandleMap = {}
  _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_SceneWidgetCreated)
  _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_PoolItemCreateFinish)
  _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_PoolItemExpansionFinish)
  _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_PoolItemLimitReached)
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  if _SP.SceneManager then
    _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.LevelSwitchEventHandle)
    self.LevelSwitchEventHandle = nil
  end
  if _SP.GameSettingSystem then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self:UnRegisterBottomPlayerInfo()
  self.NavInputKeyToSDKKeyCode = nil
  self.InputLogicKeyToSDKKeyCode = nil
  if false == _SP.IsEditor and self.Handle_OnVersionUpdateFinished then
    _SP.VersionUpdateManager:UnregisterOnVersionUpdateFinished(self.Handle_OnVersionUpdateFinished)
  end
  self.UIManager:DestroyTargetViewModel()
end

function UIManager:SwitchLanguageType(LanguageType)
  _SP.MultiLanguageManager:SetLanguageType(LanguageType)
end

function UIManager:EnableMartianTextMode()
  local FontManager = self.UIManager and self.UIManager.FontManager or nil
  local Config = self.UIManagerConfig.MartianText
  if nil == FontManager or type(Config) ~= "table" then
    _SP.Logger.LogError("UIManager: MartianText configuration or FontManager is missing")
    return false
  end
  if nil ~= FontManager.IsMartianTextModeEnabled and FontManager:IsMartianTextModeEnabled() then
    return true
  end
  if nil == FontManager.EnableMartianTextMode then
    _SP.Logger.LogWarn("UIManager: Martian text mode is unavailable in this build")
    return false
  end
  if self.MartianPendingEnable then
    return true
  end
  if nil == Config.LanguageType or type(Config.FontPath) ~= "string" or Config.FontPath == "" then
    _SP.Logger.LogError("UIManager: invalid MartianText LanguageType or FontPath")
    return false
  end
  self.MartianOperationId = (self.MartianOperationId or 0) + 1
  local OperationId = self.MartianOperationId
  self.MartianPendingEnable = true
  self.MartianRestoring = false
  if nil == self.MartianPreviousLanguageType then
    self.MartianPreviousLanguageType = _SP.MultiLanguageManager.LanguageTable
  end
  if nil == self.MartianFont then
    self.MartianFontLoadHandle = _SP.LoadManager:AsyncLoadAsset(Config.FontPath, self, self.OnMartianFontLoaded, {OperationId}, "UIManager_MartianFont")
    if nil == self.MartianFontLoadHandle or self.MartianFontLoadHandle <= 0 then
      self.MartianFontLoadHandle = nil
      self.MartianPendingEnable = false
      self.MartianPreviousLanguageType = nil
      _SP.Logger.LogError("UIManager: failed to request Martian font " .. Config.FontPath)
      return false
    end
    return true
  end
  self:RequestMartianLanguage()
  return true
end

function UIManager:OnMartianFontLoaded(Handle, FontObject, OperationId, ErrorCode)
  if self.MartianFontLoadHandle ~= nil then
    _SP.LoadManager:ReleaseLoadHandle(self.MartianFontLoadHandle)
    self.MartianFontLoadHandle = nil
  end
  if OperationId ~= self.MartianOperationId or not self.MartianPendingEnable then
    return
  end
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success or nil == FontObject then
    self.MartianPendingEnable = false
    self.MartianPreviousLanguageType = nil
    _SP.Logger.LogError("UIManager: failed to load Martian font " .. tostring(self.UIManagerConfig.MartianText.FontPath))
    return
  end
  self.MartianFont = FontObject
  self:RequestMartianLanguage()
end

function UIManager:RequestMartianLanguage()
  if not self.MartianPendingEnable or self.MartianFont == nil then
    return false
  end
  local Config = self.UIManagerConfig.MartianText
  local LanguageType = Config.LanguageType
  self.PendingFontLanguageCode = LanguageType
  if _SP.MultiLanguageManager.LanguageTable == LanguageType then
    if self:TryApplyPendingFontLanguage() then
      self:HandleMartianFontLanguageReady()
    end
  else
    self:SwitchLanguageType(LanguageType)
  end
  return true
end

function UIManager:HandleMartianFontLanguageReady()
  if self.MartianPendingEnable then
    self:TryCommitMartianEnable()
  end
  if self.MartianRestoring then
    return self:TryFinishMartianRestore()
  end
  return true
end

function UIManager:TryCommitMartianEnable()
  if not self.MartianPendingEnable or self.MartianFont == nil then
    return false
  end
  local FontManager = self.UIManager and self.UIManager.FontManager or nil
  local TargetLanguage = self.UIManagerConfig.MartianText.LanguageType
  if nil == FontManager or FontManager:GetActiveLanguageCode() ~= TargetLanguage then
    self.MartianPendingEnable = false
    self.MartianPreviousLanguageType = nil
    _SP.Logger.LogError("UIManager: English font profile is not ready; Martian mode was not enabled")
    return false
  end
  if not FontManager:EnableMartianTextMode(self.MartianFont) then
    self.MartianPendingEnable = false
    self.MartianPreviousLanguageType = nil
    _SP.Logger.LogError("UIManager: GlobalFontManager rejected Martian text mode")
    return false
  end
  self.MartianPendingEnable = false
  return true
end

function UIManager:DisableMartianTextMode()
  local FontManager = self.UIManager and self.UIManager.FontManager or nil
  if nil == FontManager or nil == FontManager.DisableMartianTextMode then
    _SP.Logger.LogWarn("UIManager: Martian text mode is unavailable in this build")
    return false
  end
  local bHadMartianPendingRequest = self.MartianPendingEnable or self.MartianRestoring
  self.MartianOperationId = (self.MartianOperationId or 0) + 1
  self.MartianPendingEnable = false
  if bHadMartianPendingRequest then
    self.PendingFontLanguageCode = nil
  end
  if nil ~= self.MartianFontLoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.MartianFontLoadHandle)
    self.MartianFontLoadHandle = nil
  end
  if not FontManager:IsMartianTextModeEnabled() then
    local PreviousLanguageType = self.MartianPreviousLanguageType
    if nil ~= PreviousLanguageType and _SP.MultiLanguageManager.LanguageTable ~= PreviousLanguageType then
      self.MartianRestoring = true
      self.PendingFontLanguageCode = PreviousLanguageType
      self:SwitchLanguageType(PreviousLanguageType)
      return true
    end
    self.MartianPreviousLanguageType = nil
    self.MartianRestoring = false
    self.MartianFont = nil
    return true
  end
  local PreviousLanguageType = self.MartianPreviousLanguageType
  if nil == PreviousLanguageType or _SP.MultiLanguageManager.LanguageTable == PreviousLanguageType then
    local Result = FontManager:DisableMartianTextMode()
    if Result then
      self.MartianPreviousLanguageType = nil
      self.MartianRestoring = false
      self.MartianFont = nil
    end
    return Result
  end
  if not FontManager:DisableMartianTextMode() then
    return false
  end
  self.MartianRestoring = true
  self.PendingFontLanguageCode = PreviousLanguageType
  self:SwitchLanguageType(PreviousLanguageType)
  return true
end

function UIManager:TryFinishMartianRestore()
  if not self.MartianRestoring then
    return true
  end
  local FontManager = self.UIManager and self.UIManager.FontManager or nil
  local PreviousLanguageType = self.MartianPreviousLanguageType
  if nil ~= FontManager and nil ~= PreviousLanguageType and FontManager:GetActiveLanguageCode() == PreviousLanguageType then
    self.MartianRestoring = false
    self.MartianPreviousLanguageType = nil
    self.MartianFont = nil
    return true
  end
  if nil ~= FontManager and nil ~= self.MartianFont then
    FontManager:EnableMartianTextMode(self.MartianFont)
  end
  self.MartianRestoring = false
  _SP.Logger.LogError("UIManager: failed to restore the language before Martian mode")
  return false
end

function UIManager:PrepareLanguageFontResources(LanguageCode)
  local Result = self:PrepareLanguageFontResourcesInner(LanguageCode)
  return Result
end

function UIManager:PrepareLanguageFontResourcesInner(LanguageCode)
  local FontManager = self.UIManager and self.UIManager.FontManager or nil
  if nil == FontManager then
    _SP.Logger.LogWarn("UIManager: FontManager is nil while switching font language")
    return false
  end
  if FontManager:GetActiveLanguageCode() == LanguageCode then
    return true
  end
  local PrepareResult = FontManager:PrepareLanguageResources(LanguageCode)
  if PrepareResult == UE.ESPFontPrepareResult.Ready and FontManager:ActivatePreparedLanguage(LanguageCode) then
    return true
  end
  FontManager:DiscardPreparedLanguage()
  if PrepareResult == UE.ESPFontPrepareResult.InvalidConfig then
    _SP.Logger.LogError("UIManager: invalid font configuration for " .. tostring(LanguageCode))
  elseif PrepareResult == UE.ESPFontPrepareResult.LoadFailed then
    _SP.Logger.LogError("UIManager: failed to build font profile for " .. tostring(LanguageCode))
  end
  if not FontManager:ActivateDefaultLanguageResources() then
    _SP.Logger.LogWarn("UIManager: failed to activate font profile for " .. tostring(LanguageCode) .. ", and the configured default language is unavailable; keeping the previous active fonts")
  else
    _SP.Logger.LogWarn("UIManager: failed to activate font profile for " .. tostring(LanguageCode) .. ", using the configured default language")
  end
  return false
end

function UIManager:ReloadActiveLanguageFontResources()
  local FontManager = self.UIManager and self.UIManager.FontManager or nil
  if nil == FontManager then
    _SP.Logger.LogWarn("UIManager: FontManager is nil while reloading font resources")
    return false
  end
  local Result = FontManager:ReloadActiveLanguageResources()
  return Result
end

function UIManager:OnMultiLanguageChanged(TableType)
  if TableType ~= _SP.MultiLanguageManager.LanguageTable then
    return
  end
  self.PendingFontLanguageCode = TableType
  if self:TryApplyPendingFontLanguage() and self:HandleMartianFontLanguageReady() then
    self:BroadcastLanguageChangedAfterFontReady()
  end
end

function UIManager:StartAsyncLoadAsset_GlobalSystemBase(SystemWaitingList, key)
  self:StartAsyncLoadAsset()
  self.AsyncLoadHandle_GlobalSystemBase = SystemWaitingList:RegisterWaitingList(key)
end

function UIManager:StartAsyncLoadAsset()
  self.AsyncLoadHandle_NavigationTexture = _SP.LoadManager:AsyncLoadAsset(self.UIManagerConfig.UINavigationFocusTexturePath, self, self.OnUINavigationFocusTextureLoaded, {}, "UIManager")
  self.AsyncLoadHandle_SceneWidgetBaseMaterialInstance = _SP.LoadManager:AsyncLoadAsset(self.UIManagerConfig.SceneWidgetBaseMaterialInstancePath, self, self.OnSceneWidgetBaseMaterialInstanceLoadFinish, {}, "UIManager")
end

function UIManager:OnUINavigationFocusTextureLoaded(DelegateID, Texture, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIManager:OnUINavigationFocusTextureLoaded load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if nil == Texture then
    _SP.Logger.LogError("UIManager:OnUINavigationFocusTextureLoaded Texture is nil, DelegateID=%s", tostring(DelegateID))
    return
  end
end

function UIManager:OnSceneWidgetBaseMaterialInstanceLoadFinish(DelegateID, MaterialInstance, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIManager:OnSceneWidgetBaseMaterialInstanceLoadFinish load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
  elseif nil ~= MaterialInstance then
    self.UIManager.SceneWidgetManager:SetDefaultMaterialInstance(MaterialInstance)
  else
    _SP.Logger.LogError("UIManager:OnSceneWidgetBaseMaterialInstanceLoadFinish MaterialInstance is nil, DelegateID=%s", tostring(DelegateID))
  end
  self:OnAsyncLoadOver()
end

function UIManager:OnAsyncLoadOver()
  if self.AsyncLoadHandle_GlobalSystemBase ~= nil then
    self.AsyncLoadHandle_GlobalSystemBase:OnWaitingOver()
    self.AsyncLoadHandle_GlobalSystemBase = nil
  else
    _SP.Logger.LogWarn("GlobalSystemBase:OnAsyncLoadOver AsyncLoadHandle_GlobalSystemBase is nil ")
  end
end

function UIManager:OnPostInitialize()
  _SP.NetWork.LockStateCallBack:Bind(self, self.OnNetworkLockStateChange)
  self.UIIconManager:Initialize()
  self.RichTextReParser:OnInitialize()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.UIMouseCursorManager:OnInitialize()
  self.UINavigationActionBarManager:OnInitialize()
end

function UIManager:BindNetworkStateChange()
  self:OnNetworkLockStateChange(false)
  if not _SP.NetWork.LockStateCallBack:IsBinded() then
    _SP.NetWork.LockStateCallBack:Bind(self, self.OnNetworkLockStateChange)
  else
    _SP.Logger.LogWarn("UIManager:BindNetworkStateChange _SP.NetWork.LockStateCallBack is binded")
  end
end

function UIManager:UnbindNetworkStateChange()
  self:OnNetworkLockStateChange(false)
  if _SP.NetWork.LockStateCallBack:IsBinded() then
    _SP.NetWork.LockStateCallBack:UnBind()
  else
    _SP.Logger.LogWarn("UIManager:UnbindNetworkStateChange _SP.NetWork.LockStateCallBack is not yet binded")
  end
end

function UIManager:OnVersionUpdateFinished()
  local ForceTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ForceOverrideSafeZoneTable)
  local WeakTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WeakOverrideSafeZoneTable)
  local DefaultTbl = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SafeZoneDefaultMarginTable, 1)
  local SafeZoneController = self.UIManager.SafeZoneController
  SafeZoneController:BeginMarginConfigUpdate()
  SafeZoneController:ClearMargin()
  if nil ~= ForceTbl then
    for ID, Config in pairs(ForceTbl) do
      SafeZoneController:RegisterMargin_Force(Config.ModelName, Config.PanddingTop, Config.PanddingBottom, Config.PanddingLeft, Config.PanddingRight)
    end
  end
  if nil ~= WeakTbl then
    for ID, Config in pairs(WeakTbl) do
      SafeZoneController:RegisterMargin_Weak(Config.ModelName, Config.PanddingTop, Config.PanddingBottom, Config.PanddingLeft, Config.PanddingRight)
    end
  end
  if nil ~= DefaultTbl then
    SafeZoneController:RegisterDefaultMargin(DefaultTbl.PanddingTop, DefaultTbl.PanddingBottom, DefaultTbl.PanddingLeft, DefaultTbl.PanddingRight)
  end
  SafeZoneController:EndMarginConfigUpdate()
end

function UIManager:OnNetworkLockStateChange(bIsLock)
  _SP.Logger.Log("UIManager:OnNetworkLockStateChange bIsLock : " .. tostring(bIsLock))
  self.bNetLocked = bIsLock
  if bIsLock then
    self._netLockTimer:Start(false, 0.5)
  else
    if self._netLockTimer:IsStart() then
      self._netLockTimer:Reset()
    end
    local MainWidget = self:GetMainWidget()
    if nil ~= MainWidget and nil ~= MainWidget.UMG_WaitingLoading then
      MainWidget.UMG_WaitingLoading:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function UIManager:OnInputDeviceChanged(deviceType)
  if self.UIManager then
    self.UIManager:OnInputDeviceChanged(deviceType)
  end
end

function UIManager:OnMainLevelSwitch(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  local bpInfos = self.UIManagerConfig.BPType
  if ArriveState == UE.ESPGameMainLevelSwitchState.AfterTravelMainLevel then
    if self.UIBlurController ~= nil then
      self.UIBlurController:OnAfterLevelTravel()
    end
  elseif ArriveState == UE.ESPGameMainLevelSwitchState.BeforeTravelToEmptyLevel then
    if self.UIBlurController ~= nil then
      self.UIBlurController:OnBeforeLevelTravel()
    end
    if nil ~= self.UIManager and nil ~= self.UIManager.NavigationManager and nil ~= self.UIManager.NavigationManager.HandleVirtualCursorBeforeTravel then
      self.UIManager.NavigationManager:HandleVirtualCursorBeforeTravel()
    end
    if self.UINavigationActionBarManager then
      self.UINavigationActionBarManager:OnUIPoolReleasedForLevelSwitch()
    end
    if self.UIMouseCursorManager then
      self.UIMouseCursorManager:OnUIPoolReleasedForLevelSwitch()
    end
    if self.UIItemBPManager and self.UIItemBPManager.OnUIPoolReleasedForLevelSwitch then
      self.UIItemBPManager:OnUIPoolReleasedForLevelSwitch()
    end
    self.UIPoolCreateFinishedFlags = {}
    self.UIPoolPendingNotifyCreateFinished = {}
    for delegateId, handle in pairs(self.UIPoolHandleMap) do
      local assetPath = handle:GetAssetPath()
      if nil ~= handle.UsingMap then
        self:DestroyUIPool(handle)
      else
        handle:ReleaseWidget()
      end
    end
    self.UIPoolHandleMap = {}
    if self.UIManager.WidgetPoolV2Manager then
      self.UIManager.WidgetPoolV2Manager:ReleaseAll(false)
    end
  elseif ArriveState == UE.ESPGameMainLevelSwitchState.BeforeShowLoading then
    self:InitDebugDefaultTextReplaceByModuleType(SwitchToTargetModuleType)
  end
end

function UIManager:CreateCommonUI()
  local AuditRecordID
  if self.WidgetMemoryAudit ~= nil then
    AuditRecordID = self.WidgetMemoryAudit:BeginTrace("UIManager.CreateCommonUI", "CommonUI", {
      {
        WidgetPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/WBP_SPGameMainUI.WBP_SPGameMainUI_C"
      },
      {
        WidgetPath = self.UIManagerConfig.LoadingWidgetPath
      },
      {
        WidgetPath = self.UIManagerConfig.ToastWidgetPath
      },
      {
        WidgetPath = self.UIManagerConfig.DialogWidgetPath
      },
      {
        WidgetPath = self.UIManagerConfig.DialogWidgetPath_Hover
      },
      {
        WidgetPath = self.UIManagerConfig.BottomPlayerInfoWidgetPath
      }
    })
  end
  self:CreateMainWidget()
  if self.UIManager and self.UIManager.WidgetPoolV2Manager then
    self.UIManager.WidgetPoolV2Manager.MaxPoolWidgetCount = 300
  end
  self:RegisterPathResidentPoolCounts()
  self:CreateLoadingWidget()
  self:CreateToastWidget()
  local ModuleType = _SP.CPPUtil.GetModuleTypeOnGameInitialize()
  self:CreateDialogWidget()
  self:CreateHoverDialogWidget()
  if self.UINavigationActionBarManager then
    self.UINavigationActionBarManager:OnCreateCommonUI()
  end
  self:RegisterSceneWidgetType()
  self:CreateBottomPlayerInfoWidget()
  if _SP.SceneManager then
    self.LevelSwitchEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitch)
  end
  self.UIBlurController = _SP.MakeClass("Global/GlobalSystem/UIManager/UIManagerSubTable/lt_UIBlurController").New()
  self.UIGlobalNtfController = _SP.MakeClass("Global/GlobalSystem/UIManager/UIManagerSubTable/lt_UIGlobalNtfController").New()
  self.UIItemBPManager:OnInitialize()
  if self.WidgetMemoryAudit ~= nil then
    self.WidgetMemoryAudit:EndTrace(AuditRecordID, "CommonUICreated")
  end
  if self.UIInputManager then
    self.UIInputManager:InitConfig()
  end
end

function UIManager:ResolveUIPoolHandleID(handleOrID)
  if type(handleOrID) == "number" then
    return handleOrID
  end
  if type(handleOrID) == "table" and handleOrID.HandleID then
    return handleOrID.HandleID
  end
  return nil
end

function UIManager:GetOrCreateUIPoolHandle(handleID, assetPath, initNum, controllerPath, ownerSubModule)
  local handle = self.UIPoolHandleMap[handleID]
  if nil ~= handle then
    return handle
  end
  handle = _SP.MakeClass("Global/GlobalSystem/UIManager/UIPoolV2Handle").New(assetPath, initNum, handleID, controllerPath, ownerSubModule)
  self.UIPoolHandleMap[handleID] = handle
  return handle
end

function UIManager:CreateUIPool(assetPath, initNum, subModule, controllerPath, luaObject, callback, ...)
  if not self.UIManager or not self.UIManager.WidgetPoolV2Manager then
    _SP.Logger.LogWarn("UIManager:CreateUIPool WidgetPoolV2Manager nil")
    return nil
  end
  if type(callback) ~= "function" or type(luaObject) ~= "table" then
    _SP.Logger.LogWarn("UIManager:CreateUIPool invalid callback")
    return nil
  end
  initNum = math.floor(initNum or 0)
  self.UIPoolV2CreateInFlight = (self.UIPoolV2CreateInFlight or 0) + 1
  local handleID = self.UIManager.WidgetPoolV2Manager:CreateHandlePool(assetPath, initNum, _SP.GetWorld())
  self.UIPoolV2CreateInFlight = self.UIPoolV2CreateInFlight - 1
  if nil == handleID or handleID <= 0 then
    _SP.Logger.LogWarn("UIManager:CreateUIPool CreateHandlePool failed path=%s", tostring(assetPath))
    return nil
  end
  local handle = self:GetOrCreateUIPoolHandle(handleID, assetPath, initNum, controllerPath, subModule)
  handle:BindCreateCallBack(luaObject, callback, ...)
  if self.UIPoolCreateFinishedFlags[handleID] then
    self.UIPoolCreateFinishedFlags[handleID] = nil
    self.UIPoolPendingNotifyCreateFinished[handleID] = true
  end
  return handle
end

function UIManager:UpdatePathResidentPoolCounts(counts)
  if type(counts) ~= "table" then
    _SP.Logger.LogWarn("UIManager:UpdatePathResidentPoolCounts invalid counts")
    return
  end
  local poolManager = self.UIManager and self.UIManager.WidgetPoolV2Manager
  if not poolManager then
    _SP.Logger.LogWarn("UIManager:UpdatePathResidentPoolCounts WidgetPoolV2Manager nil")
    return
  end
  local globalCounts = self.UIManagerConfig and self.UIManagerConfig.PathResidentPoolCounts
  if type(globalCounts) ~= "table" then
    globalCounts = {}
  end
  self.PathResidentPoolRefCounts = self.PathResidentPoolRefCounts or {}
  self.PathResidentPoolMaxCounts = self.PathResidentPoolMaxCounts or {}
  local ueCounts = UE.TMap("", 0)
  for path, num in pairs(counts) do
    if type(path) == "string" and type(num) == "number" then
      if nil ~= globalCounts[path] then
        _SP.Logger.LogWarn("UIManager:UpdatePathResidentPoolCounts skip global PathResident config path=%s resident=%s", path, tostring(globalCounts[path]))
      else
        local floorNum = math.floor(num)
        if floorNum > 0 then
          self.PathResidentPoolRefCounts[path] = (self.PathResidentPoolRefCounts[path] or 0) + 1
          local oldMax = self.PathResidentPoolMaxCounts[path] or 0
          if floorNum > oldMax then
            self.PathResidentPoolMaxCounts[path] = floorNum
            ueCounts:Add(path, floorNum)
          end
        else
          local ref = self.PathResidentPoolRefCounts[path] or 0
          if ref <= 0 then
            _SP.Logger.LogWarn("UIManager:UpdatePathResidentPoolCounts remove with no ref path=%s", path)
          else
            ref = ref - 1
            if ref <= 0 then
              self.PathResidentPoolRefCounts[path] = nil
              self.PathResidentPoolMaxCounts[path] = nil
              ueCounts:Add(path, 0)
            else
              self.PathResidentPoolRefCounts[path] = ref
            end
          end
        end
      end
    end
  end
  if ueCounts:Num() > 0 then
    poolManager:UpdatePathResidentPoolCounts(ueCounts)
  end
end

function UIManager:FlushPendingUIPoolCreateFinished()
  local pending = self.UIPoolPendingNotifyCreateFinished
  if nil == pending or nil == next(pending) then
    return
  end
  self.UIPoolPendingNotifyCreateFinished = {}
  for handleID, _ in pairs(pending) do
    local handle = self.UIPoolHandleMap[handleID]
    if nil ~= handle and nil ~= handle.NotifyCreateFinished then
      handle:NotifyCreateFinished()
    end
  end
end

function UIManager:DestroyUIPool(handleOrID)
  local handleID = self:ResolveUIPoolHandleID(handleOrID)
  if nil == handleID then
    return
  end
  if self.UIPoolCreateFinishedFlags then
    self.UIPoolCreateFinishedFlags[handleID] = nil
  end
  if self.UIPoolPendingNotifyCreateFinished then
    self.UIPoolPendingNotifyCreateFinished[handleID] = nil
  end
  local handle = self.UIPoolHandleMap[handleID]
  if handle then
    handle:OnDestroy()
    self.UIPoolHandleMap[handleID] = nil
    return
  end
  if self.UIManager and self.UIManager.WidgetPoolV2Manager then
    self.UIManager.WidgetPoolV2Manager:ReleaseHandleAll(handleID)
  end
end

function UIManager:ExpandUIPoolAsync(handleOrID, count, luaObject, callback)
  local handleID = self:ResolveUIPoolHandleID(handleOrID)
  local handle = handleID and self.UIPoolHandleMap[handleID] or nil
  if not (handle and self.UIManager) or not self.UIManager.WidgetPoolV2Manager then
    _SP.Logger.LogWarn("UIManager:ExpandUIPoolAsync invalid handle")
    return
  end
  count = math.floor(count or 0)
  if count <= 0 then
    return
  end
  handle:OnExpansionBegin(luaObject, callback)
  self.UIManager.WidgetPoolV2Manager:ExpandHandlePoolAsync(handleID, count, _SP.GetWorld())
end

function UIManager:OnUIPoolItemCreatedFinish(HandleID)
  local handle = self.UIPoolHandleMap[HandleID]
  if nil ~= handle and nil ~= handle.UsingMap then
    if self.UIPoolCreateFinishedFlags then
      self.UIPoolCreateFinishedFlags[HandleID] = nil
    end
    handle:NotifyCreateFinished()
    return
  end
  if nil == handle and (self.UIPoolV2CreateInFlight or 0) > 0 then
    self.UIPoolCreateFinishedFlags[HandleID] = true
    return
  end
  local CallBackInfo = self.RequestUIPoolCallBackMap[HandleID]
  if nil == CallBackInfo then
    return
  end
  local AssetPath = CallBackInfo.AssetPath
  local Count = CallBackInfo.Count
  local LuaObject = CallBackInfo.LuaObject
  local Callback = CallBackInfo.Callback
  local Args = CallBackInfo.Args
  local AuditRecordID = CallBackInfo.WidgetMemoryAuditRecordID
  local UIPoolHandle = _SP.MakeClass("Global/GlobalSystem/UIManager/UIPoolHandle").New(AssetPath, Count, HandleID)
  _SP.UIManager.UIPoolHandleMap[HandleID] = UIPoolHandle
  Callback(LuaObject, UIPoolHandle, table.unpack(Args))
  if nil ~= self.WidgetMemoryAudit then
    self.WidgetMemoryAudit:EndUIPoolLoad(AuditRecordID, HandleID, AssetPath)
  end
  self.RequestUIPoolCallBackMap[HandleID] = nil
end

function UIManager:OnUIPoolItemExpansionFinish(HandleID)
  local Handle = self.UIPoolHandleMap[HandleID]
  if nil == Handle then
    return
  end
  if nil == Handle.OnExpansionFinish then
    return
  end
  Handle:OnExpansionFinish()
end

function UIManager:OnUIPoolItemLimitReached(HandleID)
  local Handle = self.UIPoolHandleMap[HandleID]
  if nil ~= Handle and nil ~= Handle.OnExpansionFailed then
    Handle:OnExpansionFailed()
  end
  local RequestInfo = self.RequestUIPoolCallBackMap and self.RequestUIPoolCallBackMap[HandleID]
  if nil ~= RequestInfo then
    self.RequestUIPoolCallBackMap[HandleID] = nil
    if nil ~= self.WidgetMemoryAudit then
      self.WidgetMemoryAudit:EndUIPoolLoad(RequestInfo.WidgetMemoryAuditRecordID, HandleID, RequestInfo.AssetPath)
    end
  end
  for bpPath, delegateId in pairs(self.CommonItemUIList) do
    if delegateId == HandleID then
      if nil ~= self.CommonUIExpansionInfo[bpPath] then
        self.CommonUIExpansionInfo[bpPath] = nil
        self.CommonUIExpansionLastFree[bpPath] = nil
        _SP.Logger.LogWarn(string.format("UIManager:OnUIPoolItemLimitReached abort pending expansion. path=%s delegate=%d", tostring(bpPath), HandleID))
      end
      break
    end
  end
end

function UIManager:RequestUIPoolCreateItem(AssetPath, Count, LuaObject, Callback, ...)
  local AuditRecordID
  if self.WidgetMemoryAudit ~= nil then
    AuditRecordID = self.WidgetMemoryAudit:BeginUIPoolLoad(AssetPath, Count)
  end
  local DelegateID = self.UIManager.WidgetPoolManager:GetWidgetListByPath(AssetPath, Count, _SP.GetWorld())
  self.RequestUIPoolCallBackMap[DelegateID] = {
    AssetPath = AssetPath,
    Count = Count,
    LuaObject = LuaObject,
    Callback = Callback,
    Args = {
      ...
    },
    WidgetMemoryAuditRecordID = AuditRecordID
  }
  return DelegateID
end

function UIManager:ReleaseUIPoolCreateItem(DelegateID)
  if nil == DelegateID then
    return
  end
  self.RequestUIPoolCallBackMap[DelegateID] = nil
  local UIPoolHandle = self.UIPoolHandleMap[DelegateID]
  if UIPoolHandle then
    UIPoolHandle:ReleaseWidget()
  elseif self.UIManager and self.UIManager.WidgetPoolManager and self.UIManager.WidgetPoolManager.CancelDelegateRequest then
    self.UIManager.WidgetPoolManager:CancelDelegateRequest(DelegateID)
  end
end

function UIManager:RequestCommonItemUI(bpInfo)
  if not self.CommonItemUIList[bpInfo.BPPath] then
    self.CommonItemUIList[bpInfo.BPPath] = self:RequestUIPoolCreateItem(bpInfo.BPPath, bpInfo.BPNum, self, self.OnCommonUIItemCreateOver, bpInfo.BPPath)
  elseif self.UIPoolHandleMap[self.CommonItemUIList[bpInfo.BPPath]] then
    self.CommonItemUICreateDelegate:Broadcast(bpInfo.BPPath)
  else
    _SP.Logger.LogWarn(string.format("UIManager:CommonItemUI RequestCommonItemUI failed"))
  end
end

function UIManager:OnCommonUIItemCreateOver(poolHandle, bpPath)
  self.PrepareBPPathList[bpPath] = nil
  if nil == next(self.PrepareBPPathList) and self.LevelSwitchWaitingHandle then
    self.LevelSwitchWaitingHandle:OnWaitingOver()
    self.LevelSwitchWaitingHandle = nil
  end
  if not poolHandle then
    return
  end
  poolHandle:BindExpansionCallBack(self, self.OnCommonUIItemExpansion)
  self.CommonItemUICreateDelegate:Broadcast(bpPath)
end

function UIManager:OnCommonUIItemExpansion(delegateId)
  for bpPath, v in pairs(self.CommonItemUIList) do
    if v == delegateId then
      local curHandle = self.UIPoolHandleMap[delegateId]
      local expansionList = self.CommonUIExpansionInfo[bpPath]
      if nil == curHandle or nil == expansionList then
        self.CommonUIExpansionInfo[bpPath] = nil
        self.CommonUIExpansionLastFree[bpPath] = nil
        return
      end
      local len = #expansionList
      local freeWidgetNum = curHandle:GetFreeWidgetNum()
      local lastFree = self.CommonUIExpansionLastFree[bpPath]
      self.CommonUIExpansionLastFree[bpPath] = freeWidgetNum
      local waitToRemovePos = {}
      for i = 1, len do
        local expansionInfo = expansionList[i]
        if nil == expansionInfo then
          break
        end
        if freeWidgetNum < expansionInfo.Count then
          if nil ~= lastFree and freeWidgetNum <= lastFree then
            self.CommonUIExpansionInfo[bpPath] = nil
            self.CommonUIExpansionLastFree[bpPath] = nil
            if nil ~= curHandle.OnExpansionFailed then
              curHandle:OnExpansionFailed()
            end
            _SP.Logger.LogWarn(string.format("UIManager:OnCommonUIItemExpansion no progress, abort pending expansion. path=%s delegate=%d free=%d need=%d", tostring(bpPath), delegateId, freeWidgetNum, expansionInfo.Count))
            return
          end
          if not curHandle:ExpansionHandle(math.max(expansionInfo.Count - freeWidgetNum, 10)) then
            self.CommonUIExpansionInfo[bpPath] = nil
            self.CommonUIExpansionLastFree[bpPath] = nil
            _SP.Logger.LogWarn(string.format("UIManager:OnCommonUIItemExpansion expansion rejected. path=%s delegate=%d free=%d need=%d", tostring(bpPath), delegateId, freeWidgetNum, expansionInfo.Count))
            return
          end
          break
        end
        if expansionInfo.LuaObject and expansionInfo.ExpansionCallback and type(expansionInfo.LuaObject) == "table" and type(expansionInfo.ExpansionCallback) == "function" then
          expansionInfo.ExpansionCallback(expansionInfo.LuaObject, table.unpack(expansionInfo.Args))
          freeWidgetNum = freeWidgetNum - expansionInfo.Count
          waitToRemovePos[#waitToRemovePos + 1] = i
        end
      end
      local currentList = self.CommonUIExpansionInfo[bpPath]
      if nil ~= currentList then
        for i = #waitToRemovePos, 1, -1 do
          table.remove(currentList, waitToRemovePos[i])
        end
        if nil == next(currentList) then
          self.CommonUIExpansionInfo[bpPath] = nil
          self.CommonUIExpansionLastFree[bpPath] = nil
        end
      end
      break
    end
  end
end

function UIManager:GetCommonItemBP(bpPath, count, luaObject, expansionCallback, ...)
  local commonItemBPList = {}
  local delegateId = self.CommonItemUIList[bpPath]
  local curHandle = self.UIPoolHandleMap[delegateId]
  local expansionLock = false
  if not curHandle then
    _SP.Logger.LogWarn(string.format("UIManager:GetCommonItemBP curHandle is nil"))
    return nil, expansionLock
  end
  local freeWidgetNum = curHandle:GetFreeWidgetNum()
  if count > freeWidgetNum then
    local expansionInfo = {}
    expansionInfo.Path = bpPath
    expansionInfo.Count = count
    expansionInfo.LuaObject = luaObject
    expansionInfo.ExpansionCallback = expansionCallback
    expansionInfo.Args = {
      ...
    }
    if not self.CommonUIExpansionInfo[bpPath] then
      self.CommonUIExpansionInfo[bpPath] = {}
      local bExpansionStarted = curHandle:ExpansionHandle(math.max(count - freeWidgetNum, 10))
      if not bExpansionStarted then
        self.CommonUIExpansionInfo[bpPath] = nil
        self.CommonUIExpansionLastFree[bpPath] = nil
        _SP.Logger.LogWarn(string.format("UIManager:GetCommonItemBP expansion rejected. path=%s count=%d free=%d", tostring(bpPath), count, freeWidgetNum))
        return nil, expansionLock
      end
    end
    self.CommonUIExpansionInfo[bpPath][#self.CommonUIExpansionInfo[bpPath] + 1] = expansionInfo
    expansionLock = true
    return nil, expansionLock
  else
    for i = 1, count do
      local widget = curHandle:PickWidget()
      commonItemBPList[#commonItemBPList + 1] = widget
    end
  end
  return commonItemBPList, expansionLock
end

function UIManager:RecycleCommonItemBP(bpPath, widgets)
  local delegateId = self.CommonItemUIList[bpPath]
  local curHandle = self.UIPoolHandleMap[delegateId]
  if not curHandle then
    _SP.Logger.LogWarn(string.format("UIManager:RecycleCommonItemBP curHandle is nil"))
    return
  end
  if 0 == #widgets then
    return
  end
  for i = 1, #widgets do
    curHandle:PushWidget(widgets[i])
  end
end

function UIManager:ReleaseCommonItemBP(bpPath)
  local delegateId = self.CommonItemUIList[bpPath]
  local curHandle = self.UIPoolHandleMap[delegateId]
  if not curHandle then
    _SP.Logger.LogWarn(string.format("UIManager:ReleaseCommonItemBP curHandle is nil"))
    return
  end
  curHandle:ReleaseWidget()
  self.CommonItemUIList[bpPath] = nil
end

function UIManager:ClearHandle(delegateId)
  local curHandle = self.UIPoolHandleMap[delegateId]
  if not curHandle then
    return
  end
  curHandle:OnDestroy()
  self.UIPoolHandleMap[delegateId] = nil
end

function UIManager:StartBlur(Tag)
  if self.UIBlurController ~= nil then
    self.UIBlurController:StartBlur(Tag)
  end
end

function UIManager:EndBlur(Tag)
  if self.UIBlurController ~= nil then
    self.UIBlurController:EndBlur(Tag)
  end
end

function UIManager:IsInputEnabled()
  if self.DisableInputMap and next(self.DisableInputMap) ~= nil then
    return false
  end
  if self.UIManager then
    return self.UIManager:IsEnableInput()
  end
  return true
end

function UIManager:DisableInput(Source)
  if nil == Source then
    Source = ""
  end
  _SP.Logger.LogWithGFrameNumber("UIManager:DisableInput, Source : %s", Source)
  if nil == self.DisableInputMap then
    self.DisableInputMap = {}
  end
  self.DisableInputMap[Source] = true
  if self.UIManager then
    self.UIManager:DisableInput(Source)
  end
  local MainWidget = self:GetMainWidget()
  if nil ~= MainWidget then
    MainWidget.Image_DisableInput:SetVisibility(UE.ESlateVisibility.Visible)
  end
end

function UIManager:EnableInput(Source)
  if nil == Source then
    Source = ""
  end
  _SP.Logger.LogWithGFrameNumber("UIManager:EnableInput, Source : %s", Source)
  if nil == self.DisableInputMap then
    self.DisableInputMap = {}
  end
  self.DisableInputMap[Source] = nil
  if self.UIManager then
    self.UIManager:EnableInput(Source)
  end
  if nil ~= next(self.DisableInputMap) then
    return
  end
  local MainWidget = self:GetMainWidget()
  if nil ~= MainWidget then
    MainWidget.Image_DisableInput:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function UIManager:RegisterSceneWidgetType()
  local StyleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SceneWidgetStyleTable)
  for _, v in pairs(StyleTable) do
    local WidgetType = v.ID
    local WidgetSize = _SP.TypeConversion.toUEVector2D(_SP.BaseType.FVector2D:new(v.WidgetSizeX, v.WidgetSizeY))
    local bRotateToScreen = v.bRotateToScreen
    local OffsetPosition = _SP.TypeConversion.toUEVector(v.OffsetPosition)
    local OffsetRotation = _SP.TypeConversion.toUERotator(v.OffsetRotation)
    local CurveTypeID = v.CurveTypeID
    local bAvoidObstruction = v.bAvoidObstruction
    local Pivot = _SP.TypeConversion.toUEVector2D(_SP.BaseType.FVector2D:new(v.PivotX, v.PivotY))
    local bScaleWithFOV = v.bScaleWithFOV
    local RenderAccuracy = v.RenderAccuracy
    local bRotateToCamera = v.bRotateToCamera
    self.UIManager.SceneWidgetManager:RegisterSceneWidgetType(WidgetType, WidgetSize, bRotateToScreen, OffsetPosition, OffsetRotation, CurveTypeID, bAvoidObstruction, Pivot, bScaleWithFOV, RenderAccuracy, bRotateToCamera)
  end
end

function UIManager:OnWidgetCreated(Widget, ControllerID, ViewModelID, WindowLayer, bExclusiveInput, bFromSubController)
  if self.UIManager == nil then
    return
  end
  if nil ~= self.WidgetMemoryAudit then
    self.WidgetMemoryAudit:OnWidgetCreated(Widget, ControllerID, ViewModelID, WindowLayer)
  end
  self.UIManager:OnUserWidgetCreated(ControllerID, Widget, ViewModelID, WindowLayer, bExclusiveInput, bFromSubController)
end

function UIManager:OnWidgetOpened(ControllerID, WidgetPath)
  if self.UIManager == nil then
    return
  end
  if nil ~= self.WidgetMemoryAudit then
    self.WidgetMemoryAudit:OnWidgetOpened(ControllerID, WidgetPath)
  end
  self.MulticastDelegate_OnWidgetOpened:Broadcast(ControllerID, WidgetPath)
  self.UIManager:OnUserWidgetOpened(ControllerID)
end

function UIManager:OnWidgetClosed(ControllerID, bExitFromKey, WidgetName)
  if self.UIManager == nil then
    return
  end
  if self.UIInputManager then
    self.UIInputManager:TryStartCloseCoolDownOnWidgetClosed(WidgetName)
  end
  if nil ~= self.WidgetMemoryAudit then
    self.WidgetMemoryAudit:OnWidgetClosed(ControllerID, bExitFromKey)
  end
  self.MulticastDelegate_OnWidgetClosed:Broadcast(ControllerID, WidgetName)
  self.UIManager:OnUserWidgetClosed(ControllerID, bExitFromKey)
  self.MulticastDelegate_OnWidgetClosed_WidgetName:Broadcast(ControllerID)
end

function UIManager:OnSafeZoneMarginChanged(PaddingTop, PaddingBottom, PaddingLeft, PaddingRight)
  self.MulticastDelegate_OnSafeZoneMarginChanged:Broadcast(PaddingTop, PaddingBottom, PaddingLeft, PaddingRight)
end

function UIManager:OnWidgetDestroyed(ControllerID, bFromSubController)
  if self.UIManager == nil then
    return
  end
  if nil ~= self.WidgetMemoryAudit then
    self.WidgetMemoryAudit:OnWidgetDestroyed(ControllerID)
  end
  self.UIManager:OnUserWidgetDestroyed(ControllerID, bFromSubController)
end

function UIManager:NotifyAddChildToPanel(TargetPanelWidget, ParentWidget, ParentControllerID, ChildWidget, ChildControllerID)
  if self.UIManager == nil or nil == self.UIManager.UserWidgetQueue then
    return
  end
  self.UIManager.UserWidgetQueue:NotifyAddedAsChild(ChildControllerID, ParentControllerID, TargetPanelWidget)
end

function UIManager:NotifyRemoveChildFromPanel(ChildControllerID)
  if self.UIManager == nil or nil == self.UIManager.UserWidgetQueue then
    return
  end
  self.UIManager.UserWidgetQueue:NotifyRemovedFromParent(ChildControllerID)
end

function UIManager:IsWidgetInNavigationPath(TargetWidget)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager then
    return false
  end
  return false
end

function UIManager:ActiveUINavigation(Source)
  if self.DisableNavigationMap == nil or nil == next(self.DisableNavigationMap) then
    _SP.UIManager:UILog("[UINavigationManager] UIManager:ActiveUINavigation Source: " .. tostring(Source))
    self:_ApplyActiveUINavigation(true)
    return
  end
  _SP.UIManager:UILog("[UINavigationManager] UIManager:ActiveUINavigation Source: " .. tostring(Source) .. "  OldCount: " .. tostring(self.DisableNavigationMap[Source]))
  self.DisableNavigationMap[Source] = nil
  if nil == next(self.DisableNavigationMap) then
    self:_ApplyActiveUINavigation(true)
  end
end

function UIManager:DeactiveUINavigation(Source, bForced)
  if self.DisableNavigationMap == nil then
    self.DisableNavigationMap = {}
  end
  local OldCount = self.DisableNavigationMap[Source]
  local Count = (OldCount and OldCount or 0) + 1
  self.DisableNavigationMap[Source] = Count
  _SP.UIManager:UILog("[UINavigationManager] UIManager:DeactiveUINavigation Source: " .. tostring(Source) .. " bForced: " .. tostring(bForced) .. " Count:" .. tostring(Count))
  if nil ~= next(self.DisableNavigationMap) then
    self:_ApplyActiveUINavigation(false)
    return
  end
  if true == bForced then
    self:_ApplyActiveUINavigation(false)
    self.DisableNavigationMap = {}
  end
end

function UIManager:_ApplyActiveUINavigation(bActive)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager then
    return
  end
  self.bUINavigationActive = bActive
  if bActive then
    self.UIManager.NavigationManager:ActiveUINavigation()
  else
    self.UIManager.NavigationManager:DeActiveUINavigation()
  end
  _SP.Logger.Log("[UINavigationManager] UIManager:_ApplyActiveUINavigation bActive: " .. tostring(bActive))
end

function UIManager:StartVirtualCursorDebug()
end

function UIManager:SetNavigationContextId(TargetWidget, InContextID, bFocusReplaced, bCheckCurrentPath, bMarkSnapshotsDirty, bCheckExisting, bCheckObserver)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager or nil == self.UIManager.NavigationManager.SetContextId then
    return
  end
  if nil == TargetWidget then
    _SP.Logger.LogError("UIManager:SetNavigationContextId TargetWidget is nil !!!")
    return
  end
  if nil == bMarkSnapshotsDirty then
  end
  if nil == bCheckExisting then
  end
  self.UIManager.NavigationManager:SetContextId(TargetWidget, InContextID, true == bFocusReplaced, nil == bCheckCurrentPath and true or true == bCheckCurrentPath, bMarkSnapshotsDirty, bCheckExisting, true == bCheckObserver)
end

function UIManager:ForceSetNavigationContextId(TargetWidget, InContextID)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager or nil == self.UIManager.NavigationManager.ForceSetContextId then
    return
  end
  self.UIManager.NavigationManager:ForceSetContextId(TargetWidget, InContextID)
end

function UIManager:SwitchFocus(TargetWidget, bMarkAllSnapshot, bResetFocusChain)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager or nil == self.UIManager.NavigationManager.ScriptSwitchFocus then
    return
  end
  if nil == bMarkAllSnapshot then
    bMarkAllSnapshot = true
  end
  if nil == bResetFocusChain then
    bResetFocusChain = false
  end
  self.UIManager.NavigationManager:ScriptSwitchFocus(TargetWidget, bMarkAllSnapshot, bResetFocusChain)
end

function UIManager:SetCurrentNavigationChild(ParentWidget, ChildWidget, bSetDefault)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager or nil == self.UIManager.NavigationManager.ScriptSetCurrentNavigationChild then
    return
  end
  self.UIManager.NavigationManager:ScriptSetCurrentNavigationChild(ParentWidget, ChildWidget, true == bSetDefault)
end

function UIManager:SetNextNavigationTo(TargetWidget, TargetIndex, bReset)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager then
    return false
  end
end

function UIManager:AddSelfFocusObserverView(TargetWidget, ...)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager or nil == self.UIManager.NavigationManager.AddSelfFocusObserverView then
    return
  end
  local UEObserverWidgets = UE.TArray(UE.UWidget)
  local ObserverWidgets = {
    ...
  }
  for _, widget in pairs(ObserverWidgets) do
    if widget then
      UEObserverWidgets:Add(widget)
    end
  end
  self.UIManager.NavigationManager:AddSelfFocusObserverView(TargetWidget, UEObserverWidgets)
end

function UIManager:RemoveSelfFocusObserverView(TargetWidget, ...)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager or nil == self.UIManager.NavigationManager.RemoveSelfFocusObserverView then
    return
  end
  local UEObserverWidgets = UE.TArray(UE.UWidget)
  local ObserverWidgets = {
    ...
  }
  for _, widget in pairs(ObserverWidgets) do
    if widget then
      UEObserverWidgets:Add(widget)
    end
  end
  self.UIManager.NavigationManager:RemoveSelfFocusObserverView(TargetWidget, UEObserverWidgets)
end

function UIManager:InsertToWidgetQueueFilterList(TargetWidgetName)
  if self.UIManager == nil or nil == self.UIManager.UserWidgetQueue then
    return
  end
  self.UIManager.UserWidgetQueue:InsertToWidgetQueueFilterList(TargetWidgetName)
end

function UIManager:GetRootUserWidgetID(UserWidgetID)
  if self.UIManager == nil or nil == self.UIManager.UserWidgetQueue then
    return -1
  end
  return self.UIManager.UserWidgetQueue:GetRootUserWidgetID(UserWidgetID)
end

function UIManager:ResetCurrentNavigationView(bForced)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager then
    return
  end
end

function UIManager:ResetAllNavigation(bShouldLoseFocus)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager then
    return
  end
end

function UIManager:ReArriveCurrentNavigationView()
end

function UIManager:GetCurrentNavigationUserWidgetID()
end

function UIManager:GetCurrentNavigationItemID()
end

function UIManager:NavigationToItem(NavigationID)
end

function UIManager:RequestSceneWidgetAssemble(InSceneWidgetType, InFunctionConsumerType, InConsumerID)
  return self.UIManager.SceneWidgetManager:RequestSceneWidgetAssemble(_SP.GetWorld(), InSceneWidgetType, InFunctionConsumerType, InConsumerID)
end

function UIManager:DestroySceneWidget(ComponentID)
  return self.UIManager.SceneWidgetManager:DestroySceneWidget(ComponentID)
end

function UIManager:ShowMovieTextureToTop(Texture, bAutoSize)
  _SP.Logger.LogWithGFrameNumber("UIManager MovieTexture:ShowMovieTextureToTop bAutoSize : %s", tostring(bAutoSize))
  self.UIManager:ShowMovieTextureToTop(Texture, bAutoSize)
end

function UIManager:ShowMovieTextureToBottom(Texture, bAutoSize)
  _SP.Logger.LogWithGFrameNumber("UIManager MovieTexture:ShowMovieTextureToBottom bAutoSize : %s", tostring(bAutoSize))
  self.UIManager:ShowMovieTextureToBottom(Texture, bAutoSize)
end

function UIManager:StopTopMovieTexture()
  _SP.Logger.LogWithGFrameNumber("UIManager MovieTexture:StopTopMovieTexture")
  self.UIManager:StopTopMovieTexture()
end

function UIManager:StopBottomMovieTexture()
  _SP.Logger.LogWithGFrameNumber("UIManager MovieTexture:StopBottomMovieTexture")
  self.UIManager:StopBottomMovieTexture()
end

function UIManager:CreateMainWidget()
  local MainWidgetBP = UE.LoadClass("/Game/StartUpDev/UI/UIBP_P/CommonUI/WBP_SPGameMainUI.WBP_SPGameMainUI_C")
  self.UIManager:CreateMainWidget(MainWidgetBP)
  if _SP.IsEditor == false then
    self.Handle_OnVersionUpdateFinished = _SP.VersionUpdateManager:RegisterOnVersionUpdateFinished(self, self.OnVersionUpdateFinished)
  else
    self:OnVersionUpdateFinished()
  end
end

function UIManager:CreateLoadingWidget()
  _SP.Logger.Log(string.format("UIManager:CreateLoadingWidget"))
  local LoadingUIClass = UE.LoadClass(self.UIManagerConfig.LoadingWidgetPath)
  local LoadingUIWidget = UE.UWidgetBlueprintLibrary.Create(_SP.GetWorld(), LoadingUIClass)
  self.CommonLoadingWidget = LoadingUIWidget
  self.UIManager:AddWidgetToLayer_FromManager(UE.ESPGameUIWindowLayer.LayerLoading, LoadingUIWidget, 0)
end

function UIManager:GetTopControllerID()
  return self.UIManager:GetTopControllerID()
end

function UIManager:RequestUINavigationActionBar(ControllerID, SelectedStyle, SlotWidget)
  if self.UINavigationActionBarManager then
    self.UINavigationActionBarManager:RequestActionBar(ControllerID, SelectedStyle, SlotWidget)
  end
end

function UIManager:ReleaseUINavigationActionBar(ControllerID)
  if self.UINavigationActionBarManager then
    self.UINavigationActionBarManager:ReleaseActionBar(ControllerID)
  end
end

function UIManager:UpdateUINavigationActionBar(ControllerID, EntryInfos)
  if self.UINavigationActionBarManager then
    self.UINavigationActionBarManager:UpdateActionBar(ControllerID, EntryInfos)
  end
end

function UIManager:CreateToastWidget()
  _SP.Logger.Log(string.format("UIManager:CreateToastWidget"))
  local ToastUIClass = UE.LoadClass(self.UIManagerConfig.ToastWidgetPath)
  self.CommonToastUI = UE.UWidgetBlueprintLibrary.Create(_SP.GetWorld(), ToastUIClass)
  self.UIManager:AddWidgetToLayer_FromManager(UE.ESPGameUIWindowLayer.LayerTop, self.CommonToastUI, 0)
end

function UIManager:CreateDialogWidget()
  _SP.Logger.Log(string.format("UIManager:CreateDialogWidget"))
  local UIClass = UE.LoadClass(self.UIManagerConfig.DialogWidgetPath)
  self.CommonDialogUI = UE.UWidgetBlueprintLibrary.Create(_SP.GetWorld(), UIClass)
  self.UIManager:AddWidgetToLayer_FromManager(UE.ESPGameUIWindowLayer.LayerTop, self.CommonDialogUI, 0)
end

function UIManager:CreateHoverDialogWidget()
  _SP.Logger.Log(string.format("UIManager:CreateHoverDialogWidget"))
  local UIClass = UE.LoadClass(self.UIManagerConfig.DialogWidgetPath_Hover)
  self.CommonDialogUI_Hover = UE.UWidgetBlueprintLibrary.Create(_SP.GetWorld(), UIClass)
  self.UIManager:AddWidgetToLayer_FromManager(UE.ESPGameUIWindowLayer.LayerDebug, self.CommonDialogUI_Hover, 10)
end

function UIManager:IsWidgetOpened(ControllerID)
  return self.UIManager.UserWidgetQueue:EnsureNodeExists(ControllerID)
end

function UIManager:GetMainWidget()
  if self.UIManager == nil then
    _SP.Logger.LogWarn("UIManager:GetMainWidget UIManager is nil")
    return nil
  end
  local MainWidget = self.UIManager:GetMainWidget()
  return MainWidget
end

function UIManager:RegisterWidgetLayer()
  for key, value in pairs(self.UIManagerConfig.LayerWidgetName) do
    self.UIManager:RegisterWidgetLayerName(key, value)
  end
end

function UIManager:RegisterCPPAssetPath()
  for pathType, assetPath in pairs(self.UIManagerConfig.CPPAssetPath) do
    self.UIManager:RegisterCPPAssetPath(pathType, assetPath)
  end
end

function UIManager:RegisterPathResidentPoolCounts()
  local counts = self.UIManagerConfig.PathResidentPoolCounts
  if type(counts) ~= "table" then
    return
  end
  local poolManager = self.UIManager and self.UIManager.WidgetPoolV2Manager
  if not poolManager then
    _SP.Logger.LogWarn("UIManager:RegisterPathResidentPoolCounts WidgetPoolV2Manager nil")
    return
  end
  local ueCounts = UE.TMap("", 0)
  for path, num in pairs(counts) do
    if type(path) == "string" and type(num) == "number" then
      ueCounts:Add(path, math.floor(num))
    end
  end
  poolManager:SetPathResidentPoolCounts(ueCounts)
end

function UIManager:ConfigureTextLocalizationWhitelist()
  if self.UIManager == nil then
    return false
  end
  local config = self.UIManagerConfig.TextLocalizationWhitelist
  if nil == config then
    config = {}
  end
  if type(config) ~= "table" then
    _SP.Logger.LogWarn("UIManager: TextLocalizationWhitelist must be a list")
    return false
  end
  local count = 0
  for key in pairs(config) do
    if type(key) ~= "number" or 0 ~= key % 1 or key < 1 then
      _SP.Logger.LogWarn("UIManager: TextLocalizationWhitelist must be a dense list")
      return false
    end
    count = count + 1
  end
  for index = 1, count do
    if nil == config[index] then
      _SP.Logger.LogWarn("UIManager: TextLocalizationWhitelist must be a dense list")
      return false
    end
  end
  local entries = UE.TArray(UE.FSPTextLocalizationWhitelistEntry())
  for index, value in ipairs(config) do
    local property = type(value) == "table" and value.Property or nil
    if type(value) == "table" and nil == value.Property then
      property = "Text"
    end
    if type(value) ~= "table" or type(value.UMG) ~= "string" or "string" ~= type(value.WidgetPath) or "Text" ~= property and "HintText" ~= property and "*" ~= property then
      _SP.Logger.LogWarn("UIManager: invalid TextLocalizationWhitelist entry %s", tostring(index))
      return false
    end
    local entry = UE.FSPTextLocalizationWhitelistEntry()
    entry.UMG = value.UMG
    entry.WidgetPath = value.WidgetPath
    entry.Property = property
    entries:Add(entry)
  end
  if not self.UIManager:SetTextLocalizationWhitelist(entries) then
    _SP.Logger.LogWarn("UIManager: TextLocalizationWhitelist requires exact UMG class and widget paths")
    return false
  end
  return true
end

function UIManager:ConfigureWidgetButtonAudio()
  local Config = require("Global/GlobalSystem/UIManager/WidgetButtonAudioConfig")
  if type(Config) ~= "table" or type(Config.Enabled) ~= "boolean" or "boolean" ~= type(Config.PressFallbackEnabled) or "boolean" ~= type(Config.DeduplicationEnabled) or "boolean" ~= type(Config.WidgetLifetimeGuardEnabled) or "boolean" ~= type(Config.WaitForGamepadInputEnabled) then
    _SP.Logger.LogError("UIManager: WidgetButtonAudioConfig must contain five boolean switches")
    return false
  end
  if UE.UWidgetButtonAudioSettings == nil then
    _SP.Logger.LogError("UIManager: WidgetButtonAudioSettings requires the matching C++ build")
    return false
  end
  local Options = UE.FWidgetButtonAudioOptions()
  Options.bEnabled = Config.Enabled
  Options.bPressFallbackEnabled = Config.PressFallbackEnabled
  Options.bDeduplicationEnabled = Config.DeduplicationEnabled
  Options.bWidgetLifetimeGuardEnabled = Config.WidgetLifetimeGuardEnabled
  Options.bWaitForGamepadInputEnabled = Config.WaitForGamepadInputEnabled
  return UE.UWidgetButtonAudioSettings.SetOptions(Options)
end

function UIManager:SetWidgetButtonAudioEnabled(Enabled)
  if type(Enabled) ~= "boolean" or UE.UWidgetButtonAudioSettings == nil then
    _SP.Logger.LogError("UIManager: SetWidgetButtonAudioEnabled requires a boolean and the matching C++ build")
    return false
  end
  local Options = UE.UWidgetButtonAudioSettings.GetOptions()
  Options.bEnabled = Enabled
  if not UE.UWidgetButtonAudioSettings.SetOptions(Options) then
    return false
  end
  local Config = require("Global/GlobalSystem/UIManager/WidgetButtonAudioConfig")
  if type(Config) == "table" then
    Config.Enabled = Enabled
  end
  return true
end

function UIManager:RegisterWidgetAudioDefaultsConfig()
  local config = require("Global/GlobalSystem/UIManager/WidgetAudioDefaults")
  if type(config) ~= "table" then
    _SP.Logger.LogError("UIManager: WidgetAudioDefaults must be a class/event table")
    return false
  end
  local entries = UE.TArray(UE.FWidgetAudioDefaultEntry())
  for classPath, events in pairs(config) do
    if type(classPath) ~= "string" or type(events) ~= "table" then
      _SP.Logger.LogError("UIManager: invalid WidgetAudioDefaults class entry")
      return false
    end
    local widgetClass = UE.LoadClass(classPath)
    if nil == widgetClass then
      _SP.Logger.LogError("UIManager: WidgetAudioDefaults class not found: " .. classPath)
      return false
    end
    for eventName, audioID in pairs(events) do
      if type(eventName) ~= "string" or "" == eventName or type(audioID) ~= "number" or 0 ~= audioID % 1 or audioID < 0 or audioID > 2147483647 then
        _SP.Logger.LogError("UIManager: invalid WidgetAudioDefaults event/ID for " .. classPath)
        return false
      end
      local entry = UE.FWidgetAudioDefaultEntry()
      entry.WidgetClass = widgetClass
      entry.EventName = eventName
      entry.AudioID = audioID
      entries:Add(entry)
    end
  end
  if not UE.UWidgetAudioDefaultRegistry.SetDefaults(entries) then
    _SP.Logger.LogError("UIManager: failed to register WidgetAudioDefaults; previous table retained")
    return false
  end
  return true
end

function UIManager:RegisterTransitionWidgetAudioConfig()
  local config = self.UIManagerConfig.TransitionWidgetAudio
  if type(config) ~= "table" then
    _SP.Logger.LogError("UIManager: TransitionWidgetAudio config is missing")
    return
  end
  local showAudioID = config.ShowAudioID
  local hideAudioID = config.HideAudioID
  local bValidAudioIDs = type(showAudioID) == "number" and 0 == showAudioID % 1 and showAudioID >= 0 and type(hideAudioID) == "number" and 0 == hideAudioID % 1 and hideAudioID >= 0
  if not bValidAudioIDs then
    _SP.Logger.LogError("UIManager: TransitionWidgetAudio config values must be non-negative integers")
    return
  end
  self.UIManager:RegisterTransitionWidgetAudioConfig(showAudioID, hideAudioID)
end

function UIManager:ConfigureFontResidentCache()
  local FontManager = self.UIManager and self.UIManager.FontManager or nil
  local Config = self.UIManagerConfig.FontResidentCache
  if nil == FontManager or type(Config) ~= "table" then
    _SP.Logger.LogError("UIManager: FontResidentCache configuration is missing")
    return
  end
  local MaxResidentMB = tonumber(Config.MaxResidentMB) or 72
  local AllowSynchronousCacheMiss = Config.AllowSynchronousCacheMiss == true
  FontManager:ConfigureResidentFontCache(MaxResidentMB, AllowSynchronousCacheMiss)
  self.FontResidentCacheCompleteHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(FontManager.OnResidentFontCachePreloadCompleted, self, self.OnFontResidentCachePreloadCompleted)
  if true == Config.PreloadOnInitialize and not FontManager:StartResidentFontPreload() then
    _SP.Logger.LogError("UIManager: failed to start resident font preload")
  end
end

function UIManager:TryApplyPendingFontLanguage()
  if self.PendingFontLanguageCode == nil then
    return false
  end
  local FontManager = self.UIManager and self.UIManager.FontManager or nil
  if nil == FontManager then
    return false
  end
  if FontManager:IsResidentFontCachePreloading() then
    return false
  end
  local LanguageCode = self.PendingFontLanguageCode
  self.PendingFontLanguageCode = nil
  self:PrepareLanguageFontResources(LanguageCode)
  return true
end

function UIManager:BroadcastLanguageChangedAfterFontReady()
  local LanguageChangedDelegate = self.MulticastDelegate_OnLanguageChanged
  if nil == LanguageChangedDelegate then
    _SP.Logger.LogWarn("UIManager: language changed delegate is unavailable after font resources became ready")
    return
  end
  LanguageChangedDelegate:Broadcast()
end

function UIManager:OnFontResidentCachePreloadCompleted(DelegateId)
  local FontManager = self.UIManager and self.UIManager.FontManager or nil
  if nil ~= FontManager then
    local ResidentMB = FontManager:GetResidentFontBytes() / 1024 / 1024
    if FontManager:IsResidentFontCacheReady() then
      _SP.Logger.Log(string.format("UIManager: resident font cache ready, %.2f MiB", ResidentMB))
    else
      _SP.Logger.LogError("UIManager: resident font cache preload failed")
    end
  end
  if self:TryApplyPendingFontLanguage() and self:HandleMartianFontLanguageReady() then
    self:BroadcastLanguageChangedAfterFontReady()
  end
end

function UIManager:RegisterNavigationTrackPerformanceConfig()
  local config = self.UIManagerConfig.NavigationTrackPerformance
  if type(config) ~= "table" then
    _SP.Logger.LogWarn("UIManager: NavigationTrackPerformance config is missing; using C++ defaults")
    return
  end
  if type(config.bOptimizationEnabled) == "boolean" then
    self.UIManager:SetNavigationTrackOptimizationEnabled(config.bOptimizationEnabled)
  else
    _SP.Logger.LogWarn("UIManager: invalid NavigationTrackPerformance.bOptimizationEnabled; using C++ default")
  end
  if type(config.PositionTolerancePixels) == "number" then
    self.UIManager:SetNavigationTrackPositionTolerancePixels(config.PositionTolerancePixels)
  else
    _SP.Logger.LogWarn("UIManager: invalid NavigationTrackPerformance.PositionTolerancePixels; using C++ default")
  end
  if "number" == type(config.WorldPositionToleranceCm) then
    self.UIManager:SetNavigationTrackWorldPositionToleranceCm(config.WorldPositionToleranceCm)
  else
    _SP.Logger.LogWarn("UIManager: invalid NavigationTrackPerformance.WorldPositionToleranceCm; using C++ default")
  end
  if "number" == type(config.SlowAttributeInterval) then
    self.UIManager:SetNavigationTrackSlowAttributeInterval(config.SlowAttributeInterval)
  else
    _SP.Logger.LogWarn("UIManager: invalid NavigationTrackPerformance.SlowAttributeInterval; using C++ default")
  end
end

function UIManager:RegisterLayerRootOrderRegistryConfig()
  local config = self.UIManagerConfig.LayerRootOrderRegistry
  if type(config) ~= "table" then
    _SP.Logger.LogError("UIManager: LayerRootOrderRegistry config is missing")
    return
  end
  local maxRootOrdersPerBand = config.MaxRootOrdersPerBand
  local proactiveCompactThreshold = config.ProactiveCompactThreshold
  local minConfiguredZOrder = config.MinConfiguredZOrder
  local maxConfiguredZOrder = config.MaxConfiguredZOrder
  local bAllIntegers = type(maxRootOrdersPerBand) == "number" and 0 == maxRootOrdersPerBand % 1 and type(proactiveCompactThreshold) == "number" and 0 == proactiveCompactThreshold % 1 and type(minConfiguredZOrder) == "number" and 0 == minConfiguredZOrder % 1 and type(maxConfiguredZOrder) == "number" and 0 == maxConfiguredZOrder % 1
  if not bAllIntegers then
    _SP.Logger.LogError("UIManager: LayerRootOrderRegistry config values must be integers")
    return
  end
  local bConfigured = self.UIManager:ConfigureLayerRootOrderRegistry(maxRootOrdersPerBand, minConfiguredZOrder, maxConfiguredZOrder, proactiveCompactThreshold)
  if true ~= bConfigured then
    _SP.Logger.LogError("UIManager: failed to register LayerRootOrderRegistry config")
  end
end

function UIManager:TryCompactLayerRootOrderBands()
  if self.UIManager == nil then
    return false
  end
  return self.UIManager:TryCompactLayerRootOrderBands(_SP.GetWorld()) == true
end

function UIManager:GetCPPViewModel(ViewModelName)
  return self.UIManager:GetActiveViewModel(ViewModelName)
end

function UIManager:GetViewModel(ViewModelID)
  return self.UILoader:GetViewModel(ViewModelID)
end

function UIManager:FindControllerByID(ControllerID)
  local ViewModelID = _SP.UIManager:FindViewModelIdByUserWidgetId(ControllerID)
  if not ViewModelID then
    return nil
  end
  local ViewModel = _SP.UIManager:GetViewModel(ViewModelID)
  if not ViewModel then
    return nil
  end
  return ViewModel:GetWidgetLuaObjectByID(ControllerID)
end

function UIManager:FindViewModelIdByUserWidgetId(UserWidgetID)
  if self.UIManager == nil or nil == self.UIManager.FindViewModelIdByUserWidgetId then
    return nil
  end
  return self.UIManager:FindViewModelIdByUserWidgetId(UserWidgetID)
end

function UIManager:FindViewModelByUserWidgetName(UserWidgetName)
  local UserWidget, _AssetCount, UserWidgetID = _SP.UIManager:GetUserWidgetByAssetName(UserWidgetName)
  if not UserWidget then
    return nil
  end
  return UserWidget, UserWidgetID
end

function UIManager:RegisterLuaViewModel(ViewModelName, LuaViewModel)
  self.ViewModelInLua[ViewModelName] = LuaViewModel
end

function UIManager:CPPCallBack_OnViewModelCreated()
  local CreateOverViewModelList = {}
  for key, value in pairs(self.ViewModelLoadingMap) do
    local ViewModel = self.UIManager:GetActiveViewModel(key)
    if nil == ViewModel then
      _SP.Logger.Log(string.format("UIManager:CPPCallBack_OnViewModelCreatedViewModelName : %s is nil", tostring(key)))
      break
    end
    ViewModel:OnViewModelInitialize()
    if self.UIManager:CheckViewModelIsInMap(key) then
      local ViewModelName = key
      _SP.Logger.Log(string.format("UIManager:CPPCallBack_OnViewModelCreatedViewModelName : %s", tostring(ViewModelName)))
      local callback = value.callback
      local luaobject = value.luaobject
      local args = value.args
      callback(luaobject, ViewModelName, table.unpack(args))
      table.insert(CreateOverViewModelList, key)
    end
  end
  for index, value in ipairs(CreateOverViewModelList) do
    self.ViewModelLoadingMap[value] = nil
  end
end

function UIManager:CreateWidget(ViewModelName, WidgetPanelList, luaobject, callback, ...)
  _SP.Logger.Log(string.format("UIManager:CreateWidget ViewModelName : %s", tostring(ViewModelName)))
  if #WidgetPanelList < 1 then
    _SP.Logger.Log(string.format("UIManager:CreateWidget ViewModelName : %s WidgetPanelList Length is 0", tostring(ViewModelName)))
    return
  end
  local LoadingWidgetList = {}
  for i = 1, #WidgetPanelList do
    local WidgetPanelConfig = WidgetPanelList[i]
    if WidgetPanelConfig.WidgetPath == nil or WidgetPanelConfig.WidgetPath == "" then
      _SP.Logger.LogWarn(string.format("UIManager:CreateWidget ViewModelName : %s WidgetPath is nil", tostring(ViewModelName)))
      return
    end
    table.insert(LoadingWidgetList, WidgetPanelConfig.WidgetPath)
    local bNotAsyncLoad = WidgetPanelConfig.bAsyncLoad == false
    self.UIManager:CreateViewModelWidget(ViewModelName, WidgetPanelConfig.WidgetPath, WidgetPanelConfig.WindowLayer, WidgetPanelConfig.ZOrder, not bNotAsyncLoad)
  end
  self.WidgetLoadingMap[ViewModelName] = {
    LoadingList = LoadingWidgetList,
    luaobject = luaobject,
    callback = callback,
    args = {
      ...
    }
  }
end

function UIManager:CPPCallBack_OnViewModelWidgetCreated()
  _SP.UIManager:UILog(string.format("UIManager:CPPCallBack_OnViewModelWidgetCreated"))
  local LoadingFinishList = {}
  for key, value in pairs(self.WidgetLoadingMap) do
    local LoadingList = value.LoadingList
    local Counter = 0
    local bLoadNotOver = true
    for _, WidgetPath in ipairs(LoadingList) do
      if self.UIManager:CheckViewModelWidgetIsCreated(key, WidgetPath) == true then
        Counter = Counter + 1
      else
        bLoadNotOver = true
      end
    end
    if Counter == #LoadingList then
      local luaobject = value.luaobject
      local callback = value.callback
      local args = value.args
      callback(luaobject, table.unpack(args))
      table.insert(LoadingFinishList, key)
      _SP.UIManager:UILog(string.format("UIManager:CPPCallBack_OnViewModelWidgetCreated WidgetListLoadFinish : %s", key))
    elseif Counter > #LoadingList then
      _SP.Logger.LogWarn(string.format("UIManager:CPPCallBack_OnViewModelWidgetCreated LoadOver but Counter get more : %s", key))
    elseif false == bLoadNotOver then
      _SP.Logger.LogWarn(string.format("UIManager:CPPCallBack_OnViewModelWidgetCreated LoadOver but Counter not full : %s", key))
    end
  end
  for index, value in ipairs(LoadingFinishList) do
    self.WidgetLoadingMap[value] = nil
  end
end

function UIManager:GetSceneWidgetComponentWidgetType(ActorID)
  return self.UIManager.SceneWidgetManager:GetSceneWidgetComponentWidgetType(ActorID)
end

function UIManager:GetSceneWidgetComponentActorID(SceneWidgetComponentID)
  return self.UIManager.SceneWidgetManager:GetSceneWidgetComponentOwnerActorID(SceneWidgetComponentID)
end

function UIManager:SetSceneWidgetComponentDistanceCurve(SceneWidgetComponentID, DistanceCurve)
  return self.UIManager.SceneWidgetManager:SetSceneWidgetComponentDistanceCurve(SceneWidgetComponentID, DistanceCurve)
end

function UIManager:LoadSceneWidgetBlueprint(ViewModelName, WidgetPath, ActorID, luaobject, callback, ...)
  _SP.UIManager:UILog(string.format("UIManager:LoadSceneWidgetBlueprint ViewModelName : %s WidgetPath : %s", tostring(ViewModelName), tostring(WidgetPath)))
  if nil == WidgetPath or "" == WidgetPath then
    _SP.Logger.LogWarn(string.format("UIManager:LoadSceneWidgetBlueprint ViewModelName : %s WidgetPath is nil", tostring(ViewModelName)))
    return
  end
  local AuditRecordID
  if nil ~= self.WidgetMemoryAudit then
    AuditRecordID = self.WidgetMemoryAudit:BeginSceneWidgetLoad(ViewModelName, WidgetPath, ActorID)
  end
  self.UIManager.SceneWidgetManager:LoadSceneWidgetBlueprint(ViewModelName, WidgetPath, ActorID)
  self.SceneWidgetLoadInfo[ActorID] = {
    luaobject = luaobject,
    callback = callback,
    args = {
      ...
    },
    WidgetPath = WidgetPath,
    WidgetMemoryAuditRecordID = AuditRecordID
  }
end

function UIManager:CPPCallBack_SceneWidgetCreated(ActorID)
  if self.SceneWidgetLoadInfo[ActorID] ~= nil then
    local Widget = self.UIManager.SceneWidgetManager:GetSceneWidget(ActorID)
    if nil == Widget then
      _SP.Logger.LogWarn(string.format("UIManager:CPPCallBack_SceneWidgetCreated Widget is nil ActorID : %s", tostring(ActorID)))
      return
    end
    local luaobject = self.SceneWidgetLoadInfo[ActorID].luaobject
    local callback = self.SceneWidgetLoadInfo[ActorID].callback
    local WidgetPath = self.SceneWidgetLoadInfo[ActorID].WidgetPath
    local args = self.SceneWidgetLoadInfo[ActorID].args
    local AuditRecordID = self.SceneWidgetLoadInfo[ActorID].WidgetMemoryAuditRecordID
    callback(luaobject, ActorID, WidgetPath, Widget, table.unpack(args))
    if nil ~= self.WidgetMemoryAudit then
      self.WidgetMemoryAudit:EndSceneWidgetLoad(AuditRecordID, ActorID, WidgetPath)
    end
    self.SceneWidgetLoadInfo[ActorID] = nil
  else
    _SP.Logger.LogWarn(string.format("UIManager:CPPCallBack_SceneWidgetCreated SceneWidgetLoadInfo is nil ActorID : %s", tostring(ActorID)))
  end
end

function UIManager:SceneWidgetCreateOver(SceneWidgetComponentID, UserWidget)
  _SP.UIManager:UILog(string.format("UIManager:SceneWidgetCreateOver ActorID : %s", tostring(SceneWidgetComponentID)))
  self.UIManager.SceneWidgetManager:SceneWidgetBlueprintCreateOver(SceneWidgetComponentID, UserWidget)
end

function UIManager:ShowErrorPanel(ErrorInfo, CallStack)
  _SP.Logger.LogErrorWithoutPanel(string.format("ErrorInfo : %s , CallStack : %s", tostring(ErrorInfo), tostring(debug.traceback())))
end

function UIManager:ShowErrorPanel_LuaInner(ErrorInfo, CallStack)
  _SP.UIManager:UILog("UIManager:ShowErrorPanel_LuaInner")
end

function UIManager:DestroyTargetViewModel(ViewModelName)
  _SP.UIManager:UILog("UIManager:DestroyTargetViewModel :" .. tostring(ViewModelName))
  self.UIManager:DestroyTargetViewModel(ViewModelName)
  self.ViewModelInLua[ViewModelName] = nil
  if nil ~= self.ViewModelLoadingMap[ViewModelName] then
    self.ViewModelLoadingMap[ViewModelName] = nil
  end
end

function UIManager:ShowLoadingWidget(FormModule, ToModule, LoadingType, MapID)
  local StartPercent = self.NextLoadingStartPercent
  self.NextLoadingStartPercent = nil
  if nil == self.CommonLoadingWidget then
    _SP.Logger.LogWarn(string.format("UIManager:ShowLoadingWidget CommonLoadingWidget is nil "))
    return
  end
  self.CommonLoadingWidget:ShowLoading(LoadingType, MapID, StartPercent)
end

function UIManager:HideLoadingWidget()
  self.NextLoadingStartPercent = nil
  if nil == self.CommonLoadingWidget then
    _SP.Logger.LogWarn(string.format("UIManager:ShowLoadingWidget CommonLoadingWidget is nil "))
    return
  end
  self.CommonLoadingWidget:HideLoading()
end

function UIManager:ShowToastWidget(Content)
  if self.CommonToastUI == nil then
    _SP.Logger.LogWarn(string.format("UIManager:ShowToastWidget CommonToastUI is nil "))
    return
  end
  if not self.CommonToastUI:IsVisible() then
    self.CommonToastUI:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.CommonToastUI:Init(Content)
  end
end

function UIManager:HideToastWidget()
  if self.CommonToastUI == nil then
    _SP.Logger.LogWarn(string.format("UIManager:HideToastWidget CommonToastUI is nil "))
    return
  end
  self.CommonToastUI:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function UIManager:ShowCommonDialogWidget(args)
  if self.CommonDialogUI == nil then
    _SP.Logger.LogWarn(string.format("UIManager:ShowCommonDialogWidget CommonDialogUI is nil "))
    return
  end
  if not self.CommonDialogUI:IsVisible() then
    self.CommonDialogUI:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.CommonDialogUI:Init(args)
  end
end

function UIManager:HideCommonDialogWidget()
  if self.CommonDialogUI == nil then
    _SP.Logger.LogWarn(string.format("UIManager:HideCommonDialogWidget CommonDialogUI is nil "))
    return
  end
  self.CommonDialogUI:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function UIManager:ShowCommonDialogWidget_Hover(args)
  if self.CommonDialogUI_Hover == nil then
    _SP.Logger.LogWarn(string.format("UIManager:ShowCommonDialogWidget_Hover CommonDialogUI_Hover is nil "))
    return
  end
  if not self.CommonDialogUI_Hover:IsVisible() then
    self:DeactiveUINavigation("ShowCommonDialogWidget_Hover")
    if self.UIManager then
      self.UIManager:DisableInput("ShowCommonDialogWidget_Hover")
    end
    self.CommonDialogUI_Hover:Init(args)
  end
end

function UIManager:HideCommonDialogWidget_Hover()
  if self.CommonDialogUI_Hover == nil then
    _SP.Logger.LogWarn(string.format("UIManager:HideCommonDialogWidget_Hover CommonDialogUI_Hover is nil "))
    return
  end
  self:ActiveUINavigation("ShowCommonDialogWidget_Hover")
  if self.UIManager then
    self.UIManager:EnableInput("ShowCommonDialogWidget_Hover")
  end
  self.CommonDialogUI_Hover:UnInit()
end

function UIManager:CreateIconLoader(Tag)
  return self.IconLoaderPool:Get(Tag)
end

function UIManager:InnerCreateIconLoader(Tag)
  return self.IconLoaderClass.New(Tag)
end

function UIManager:OnResetIconLoader(IconLoader, Tag)
  IconLoader:OnConstruct(Tag)
end

function UIManager:OnRecycleIconLoader(IconLoader)
  IconLoader:OnRecycle()
end

function UIManager:RequestUILoadHandle(WidgetInfoTbl, ParentSubModule, Tag)
  return self.UILoaderHandleClass.New(self.UILoader, WidgetInfoTbl, ParentSubModule, Tag)
end

function UIManager:SetWidgetMemoryAuditAutoMonitorEnabled(bEnabled)
  if self.WidgetMemoryAudit ~= nil then
    self.WidgetMemoryAudit:SetEnabled(bEnabled)
  end
end

function UIManager:ReloadWidgetMemoryAuditConfig()
  if self.WidgetMemoryAudit ~= nil then
    self.WidgetMemoryAudit:RefreshConfig(self.UIManagerConfig.WidgetMemoryAudit)
  end
end

function UIManager:GetLastWidgetMemoryAuditManifestPath()
  if self.WidgetMemoryAudit ~= nil then
    return self.WidgetMemoryAudit:GetLastManifestPath()
  end
  return nil
end

function UIManager:SetTransitionDelegate(TransitionID, luaObj, callback_AnimInEnd, callback_AnimOutEnd)
  if self.UITransitionController ~= nil then
    self.UITransitionController:SetTransitionDelegate(TransitionID, luaObj, callback_AnimInEnd, callback_AnimOutEnd)
  end
end

function UIManager:StartTransition(TransitionStyleID, Duration, Tag, Args)
  if self.UITransitionController ~= nil then
    local TransitionID = self.UITransitionController:StartTransition(TransitionStyleID, Duration, Tag, Args)
    self.UITransitionController:AcquireTransitionAudio(TransitionID)
    return TransitionID
  end
  return nil
end

function UIManager:EndTransition(TransitionID, Duration, Tag, Args)
  if self.UITransitionController == nil then
    return false
  end
  return self.UITransitionController:EndTransition(TransitionID, Duration, Tag, Args) == true
end

function UIManager:PreloadDynamicTransition(StyleRowID, LuaObject, Callback)
  if self.UITransitionController == nil then
    return nil
  end
  return self.UITransitionController:PreloadDynamicTransition(StyleRowID, LuaObject, Callback)
end

function UIManager:IsDynamicTransitionReady(StyleRowID)
  return self.UITransitionController ~= nil and self.UITransitionController:IsDynamicTransitionReady(StyleRowID)
end

function UIManager:ReleaseDynamicTransitionCache(StyleRowID)
  return self.UITransitionController ~= nil and self.UITransitionController:ReleaseDynamicTransitionCache(StyleRowID)
end

function UIManager:HasTransition(TransitionID)
  if nil == TransitionID or nil == self.UITransitionController then
    return false
  end
  return self.UITransitionController:HasActiveTransition(TransitionID)
end

function UIManager:GetUserWidgetByAssetName(AssetName)
  local UserWidget, AssetCount, UserWidgetID = self.UIManager:GetUserWidgetByAssetName(AssetName .. "_C")
  return UserWidget, AssetCount, UserWidgetID
end

function UIManager:IsWidgetCenterInHitPath(TargetWidget)
  if self.UIManager == nil or nil == self.UIManager.GetWidgetCenterHitPathQueryResult then
    return false
  end
  local bSuccess, QueryResult = self.UIManager:GetWidgetCenterHitPathQueryResult(TargetWidget)
  if not bSuccess or nil == QueryResult then
    return false
  end
  return QueryResult.bIsCenterInHitPath == true
end

function UIManager:SetDefaultTypeSoftwareMouseCursorWidget(UserWidget)
  self.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(UserWidget)
end

function UIManager:SetDefaultTypeSoftwareMouseCursorWidgetWithScale(UserWidget, Scale)
  self.UIManager:SetDefaultTypeSoftwareMouseCursorWidgetWithScale(UserWidget, Scale)
end

function UIManager:CheckEnableUITests()
  if self.UIManager == nil or nil == self.UIManager.IsUIAutomationTestEnabled then
    return false
  end
  return self.UIManager:IsUIAutomationTestEnabled()
end

function UIManager:TryGetUIAutomationTestName()
  if not self:CheckEnableUITests() then
    return nil
  end
  return self.UIManager:GetUIAutomationTestName()
end

function UIManager:TryGetUITestsLevelPath()
  if not self:CheckEnableUITests() then
    return nil
  end
  return "/Game/LogicRes/FeatureTest/UINavigationTest/UINavigationTest.UINavigationTest"
end

function UIManager:IsTransitioning()
  local Controller = self.UITransitionController
  if nil == Controller or nil == Controller.IsTransitioning then
    return false
  end
  return Controller:IsTransitioning() == true
end

function UIManager:RegisterBottomPlayerInfo()
  self.RoleLoginRetID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ROLE_LOGIN.cmd, self, self.RoleLoginRet)
  self.RoleLoginOutReID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ROLE_LOGOUT.cmd, self, self.RoleLoginOutRet)
end

function UIManager:UnRegisterBottomPlayerInfo()
  if self.RoleLoginRetID then
    _SP.NetWork:UnRegisterNetHandler(self.RoleLoginRetID)
    self.RoleLoginRetID = nil
  end
  if self.RoleLoginOutReID then
    _SP.NetWork:UnRegisterNetHandler(self.RoleLoginOutReID)
    self.RoleLoginOutReID = nil
  end
end

function UIManager:CreateBottomPlayerInfoWidget()
  _SP.Logger.Log(string.format("UIManager:CreateBottomPlayerInfoWidget"))
  local LoadingUIClass = UE.LoadClass(self.UIManagerConfig.BottomPlayerInfoWidgetPath)
  local LoadingUIWidget = UE.UWidgetBlueprintLibrary.Create(_SP.GetWorld(), LoadingUIClass)
  self.BottomPlayerInfoWidget = LoadingUIWidget
  self.UIManager:AddWidgetToLayer_FromManager(UE.ESPGameUIWindowLayer.LayerSpecialTop, LoadingUIWidget, 0)
  self.BottomPlayerInfoWidget:SetUserID(_SP.NetWork:GetPlayerUID())
  self.bBottomPlayerInfoWidgetVisible = false
  if self.bBottomPlayerInfoWidgetVisible == false then
    self:SetBottomPlayerInfoWidgetVisibility(false)
  end
end

function UIManager:SetBottomPlayerInfoWidgetVisibility(bVisible)
  if self.BottomPlayerInfoWidget then
    self.BottomPlayerInfoWidget:SetVisibility(bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  self.bBottomPlayerInfoWidgetVisible = bVisible
end

function UIManager:RoleLoginRet(msgInfo)
  if 0 ~= msgInfo.result then
    return
  end
  self.BottomPlayerInfoWidget:SetUserID(_SP.NetWork:GetPlayerUID())
end

function UIManager:RoleLoginOutRet(msgInfo)
  _SP.Logger.Log(string.format("UIManager:UMG_Common_BottomPlayerInfo \231\142\169\229\174\182\231\153\187\229\135\186"))
  self.BottomPlayerInfoWidget:SetUserID(nil)
end

function UIManager:SetUINavigationCheckNewFocusPathDiff(bCheck)
  if self.UIManager == nil or nil == self.UIManager.NavigationManager or nil == self.UIManager.NavigationManager.SetCheckNewFocusPathDiff then
    return
  end
  self.UIManager.NavigationManager:SetCheckNewFocusPathDiff(bCheck)
end

function UIManager:GetPopupLinkWidget()
  if not self.UIManager then
    return
  end
  return self.UIManager.PopupLinkWidget
end

function UIManager:RegisterUIInputBinding(ControllerID, InputBindingInfo)
  if not self.UIInputManager then
    return
  end
  self.UIInputManager:RegisterUIInputBinding(ControllerID, InputBindingInfo)
end

function UIManager:UnRegisterUIInputBinding(ControllerID, LogicKey, InputAction)
  if not self.UIInputManager then
    return
  end
  self.UIInputManager:UnRegisterUIInputBinding(ControllerID, LogicKey, InputAction)
end

function UIManager:OnCloseWidgetCoolDown(Source)
  if not self.UIInputManager then
    return
  end
  self.UIInputManager:OnCloseWidgetCoolDown(Source)
end

function UIManager:IsCloseWidgetInCoolDown(WidgetName)
  if not self.UIInputManager then
    return false
  end
  return self.UIInputManager:IsCloseWidgetInCoolDown(WidgetName)
end

function UIManager:MarkGamepadBCloseRequest(Source)
  if not self.UIInputManager then
    return
  end
  self.UIInputManager:MarkGamepadBCloseRequest(Source)
end

function UIManager:IsDispatchingGamepadBInCoolDown(ControllerID, EventName)
  if not self.UIInputManager then
    return false
  end
  return self.UIInputManager:IsDispatchingGamepadBInCoolDown(ControllerID, EventName)
end

function UIManager:RegisterUIInputBindingList(ControllerID, InputBindingList, bRegisterClose)
  if not self.UIInputManager then
    return
  end
  self.UIInputManager:RegisterUIInputBindingList(ControllerID, InputBindingList, bRegisterClose)
end

function UIManager:UnRegisterUIInputBindingList(ControllerID)
  if not self.UIInputManager then
    return
  end
  self.UIInputManager:UnRegisterUIInputBindingList(ControllerID)
end

function UIManager:SetUIInputKeyEnable(LogicKey, bEnable)
  if self.UIManager and self.UIManager.SPUIInputManager then
    self.UIManager.SPUIInputManager:SetUIInputKeyEnable(LogicKey, bEnable)
  end
end

function UIManager:AddLogicKeyWhiteList(LogicKey)
  if self.UIManager and self.UIManager.SPUIInputManager then
    self.UIManager.SPUIInputManager:AddLogicKeyWhiteList(LogicKey)
  end
end

function UIManager:RemoveLogicKeyWhiteList(LogicKey)
  if self.UIManager and self.UIManager.SPUIInputManager then
    self.UIManager.SPUIInputManager:RemoveLogicKeyWhiteList(LogicKey)
  end
end

function UIManager:AddInputActionWhiteList(InputAction)
  if self.UIManager and self.UIManager.SPUIInputManager then
    self.UIManager.SPUIInputManager:AddInputActionWhiteList(InputAction)
  end
end

function UIManager:RemoveInputActionWhiteList(InputAction)
  if self.UIManager and self.UIManager.SPUIInputManager then
    self.UIManager.SPUIInputManager:RemoveInputActionWhiteList(InputAction)
  end
end

function UIManager:SetFullExclusive(ControllerID, FullExclusiveRoute)
  if self.UIManager and self.UIManager.SPUIInputManager then
    self.UIManager.SPUIInputManager:SetFullExclusive(ControllerID, FullExclusiveRoute or 0)
  end
end

function UIManager:ClearFullExclusive()
  if self.UIManager and self.UIManager.SPUIInputManager then
    self.UIManager.SPUIInputManager:ClearFullExclusive()
  end
end

function UIManager:SetHomeKeyValid(bValid)
  if self.bHomeKeyValid == bValid then
    return
  end
  self.bHomeKeyValid = bValid
  self.MulticastDelegate_OnHomeKeyValidChanged:Broadcast(bValid)
  _SP.Logger.LogWithGFrameNumber("UIManager SetHomeKeyValid : %s", tostring(bValid))
end

function UIManager:IsHomeKeyValid()
  return self.bHomeKeyValid
end

function UIManager:RegisterHomeKeyValidChanged(LuaObject, Callback, ...)
  return self.MulticastDelegate_OnHomeKeyValidChanged:Register(LuaObject, Callback, ...)
end

function UIManager:UnRegisterHomeKeyValidChanged(BindID)
  self.MulticastDelegate_OnHomeKeyValidChanged:UnRegister(BindID)
end

function UIManager:_BuildNavInputKeyToSDKKeyCodeMap()
  local NavKey = UE and UE.EUINavigationInputKey
  if nil == NavKey then
    return nil
  end
  local Entries = {
    {
      NavKey.FaceButton_Bottom,
      0
    },
    {
      NavKey.FaceButton_Right,
      1
    },
    {
      NavKey.FaceButton_Left,
      2
    },
    {
      NavKey.FaceButton_Top,
      3
    },
    {
      NavKey.LThumbstick_Top,
      4
    },
    {
      NavKey.LThumbstick_Bottom,
      5
    },
    {
      NavKey.LThumbstick_Left,
      6
    },
    {
      NavKey.LThumbstick_Right,
      7
    },
    {
      NavKey.DPad_Top,
      8
    },
    {
      NavKey.DPad_Bottom,
      9
    },
    {
      NavKey.DPad_Left,
      10
    },
    {
      NavKey.DPad_Right,
      11
    }
  }
  local Map = {}
  for _, Entry in ipairs(Entries) do
    if nil == Entry[1] then
      return nil
    end
    Map[Entry[1]] = Entry[2]
  end
  return Map
end

function UIManager:_BuildInputLogicKeyToSDKKeyCodeMap()
  local EnumConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local LogicKey = EnumConfig and EnumConfig.InputLogicKey
  if nil == LogicKey or nil == LogicKey.LK_Key_Escape then
    return nil
  end
  return {
    [LogicKey.LK_Key_Escape] = 1001
  }
end

function UIManager:_GetNavInputKeyToSDKKeyCodeMap()
  if self.NavInputKeyToSDKKeyCode == nil then
    self.NavInputKeyToSDKKeyCode = self:_BuildNavInputKeyToSDKKeyCodeMap()
  end
  return self.NavInputKeyToSDKKeyCode
end

function UIManager:_GetInputLogicKeyToSDKKeyCodeMap()
  if self.InputLogicKeyToSDKKeyCode == nil then
    self.InputLogicKeyToSDKKeyCode = self:_BuildInputLogicKeyToSDKKeyCodeMap()
  end
  return self.InputLogicKeyToSDKKeyCode
end

function UIManager:ForwardUIInputEventToSDK(UIInputEvent)
  if nil == UIInputEvent or nil == _SP.HESDKExt then
    return
  end
  local KeyCode
  local NavMap = self:_GetNavInputKeyToSDKKeyCodeMap()
  if nil ~= NavMap then
    KeyCode = NavMap[UIInputEvent.NavInputKey]
  end
  if nil == KeyCode then
    local LogicMap = self:_GetInputLogicKeyToSDKKeyCodeMap()
    if nil ~= LogicMap then
      KeyCode = LogicMap[UIInputEvent.InputLogicKey]
    end
  end
  if nil == KeyCode then
    return
  end
  _SP.HESDKExt:OnGamepadKeyInput(KeyCode)
end

function UIManager:InitDebugDefaultTextReplaceByModuleType(ModuleType)
end

function UIManager:SetDisableDefaultTextReplaceFromGM(bDisable)
end

function UIManager:SetEnableCodeTextReplaceFromGM(bEnable)
end

function UIManager:SetDebugDefaultTextReplaceEnable(bEnable)
end

function UIManager:SetDebugCodeTextReplaceEnable(bEnable)
end

function UIManager:GetDebugCodeTextReplaceEnable()
end

return UIManager
