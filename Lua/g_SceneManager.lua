local SceneManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
SceneManager.SceneManagerConfig = _SP.MakeClass("Global/GlobalSystem/SceneManager/SceneManagerConfig"):New()

function SceneManager:OnInitialize()
  self.profileName = "g_SceneManager"
  self.CurrentMainLevel = ""
  self.CurrentSwitcher = nil
  self.bStartUpReturnRequested = false
  self.bBackingToStartUp = false
  self.OnMainLevelSwitchStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function SceneManager:OnPostInitialize()
end

function SceneManager:OnUnInitialize()
end

function SceneManager:OnFastCoreTick(DeltaTime)
  if self.CurrentSwitcher ~= nil and type(self.CurrentSwitcher) == "table" and type(self.CurrentSwitcher.OnFastCoreTick) == "function" then
    self.CurrentSwitcher.OnFastCoreTick(self.CurrentSwitcher, DeltaTime)
  end
end

function SceneManager:OnMainLevelSwitchOver(FromMainLevel, ToMainLevel)
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.Normal)
  self.CurrentSwitcher:OnUnInitialize()
  self.CurrentSwitcher = nil
  _SP.ModuleManager:OnSceneSwitchOver()
  _SP.UIManager.RichTextReParser:RequestReParse()
end

function SceneManager:SwitchMainLevel(SwitchToMainLevelPath, SwitchToModule, bCustomLoading, MapID, SceneSwitchID)
  _SP.Logger.Log(string.format("SceneManager:SwitchMainLevel SwitchToMainLevelPath : %s SwitchToModule : %s", tostring(SwitchToMainLevelPath), tostring(SwitchToModule)))
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.LoadLevel)
  local FromModule = _SP.CommonDefine.ModuleType.None
  if _SP.ModuleManager.CurrentModuleType ~= nil then
    FromModule = _SP.ModuleManager.CurrentModuleType
  end
  if nil ~= self.CurrentSwitcher then
    _SP.Logger.LogWarn(string.format("SceneManager:SwitchMainLevel Current is in switching CurrentMainLevel : %s SiwthTo : %s", self.CurrentMainLevel, tostring(self.CurrentSwitcher.LoadingInfo.SwitchToMainLevel)))
  end
  local track_event = {}
  track_event.scene_switch_id = SceneSwitchID
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Scene_Switch, config.SubCategoryType.Preload, track_event)
  local MainLevelSwitcher = _SP.MakeClass("Global/GlobalSystem/SceneManager/MainLevelSwitcher").New()
  MainLevelSwitcher:OnInitialize(bCustomLoading, SwitchToMainLevelPath, FromModule, SwitchToModule, self.CurrentMainLevel, self.OnMainLevelSwitchOver, self, MapID, SceneSwitchID)
  self.CurrentSwitcher = MainLevelSwitcher
  return true
end

function SceneManager:SwitchSameLevel(SwitchToMainLevelPath, SwitchToModule, bCustomLoading, MapID, SceneSwitchID)
  _SP.Logger.Log(string.format("SceneManager:SwitchSameLevel SwitchToMainLevelPath : %s SwitchToModule : %s", tostring(SwitchToMainLevelPath), tostring(SwitchToModule)))
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.LoadLevel)
  local FromModule = _SP.CommonDefine.ModuleType.None
  if _SP.ModuleManager.CurrentModuleType ~= nil then
    FromModule = _SP.ModuleManager.CurrentModuleType
  end
  if nil ~= self.CurrentSwitcher then
    _SP.Logger.LogWarn(string.format("SceneManager:SwitchSameLevel Current is in switching CurrentMainLevel : %s SiwthTo : %s", self.CurrentMainLevel, tostring(self.CurrentSwitcher.LoadingInfo.SwitchToMainLevel)))
  end
  local track_event = {}
  track_event.scene_switch_id = SceneSwitchID
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Scene_Switch, config.SubCategoryType.Preload, track_event)
  local MainLevelSwitcher = _SP.MakeClass("Global/GlobalSystem/SceneManager/SameLevelSwitcher").New()
  MainLevelSwitcher:OnInitialize(bCustomLoading, SwitchToMainLevelPath, FromModule, SwitchToModule, self.CurrentMainLevel, self.OnMainLevelSwitchOver, self, MapID, SceneSwitchID)
  self.CurrentSwitcher = MainLevelSwitcher
  return true
end

function SceneManager:StartInEditor(SwitchToMainLevelPath, SwitchToModule)
  do
    local EditorSwitcher = _SP.MakeClass("EditorStarter/SceneManager_EditorStarter").New()
    EditorSwitcher:OnInitialize(SwitchToMainLevelPath, SwitchToModule)
    self.CurrentSwitcher = EditorSwitcher
  end
end

function SceneManager:OnMainModuleSwitchOver()
  if self.CurrentSwitcher ~= nil and nil ~= self.CurrentSwitcher.OnMainModuleSwitchOver and type(self.CurrentSwitcher.OnMainModuleSwitchOver) == "function" then
    self.CurrentSwitcher:OnMainModuleSwitchOver()
  end
end

function SceneManager:OnBreakOut(BreakOutReason)
  if self.CurrentSwitcher ~= nil then
    self.CurrentSwitcher:OnBreakOutHappened(BreakOutReason)
  end
end

function SceneManager:OnMainModuleSwitchBreakOut(BreakOutReason)
  _SP.Logger.Log("SceneManager:OnMainModuleSwitchBreakOut start")
  _SP.Logger.LogWithGFrameNumber("SceneManager:OnMainModuleSwitchBreakOut BreakOutReason : %s", tostring(BreakOutReason))
  if BreakOutReason == self.SceneManagerConfig.BreakOutReason.NetWorkBreakOut then
    _SP.ModuleManager.CurrentModule:OnNetWorkBreakOut()
  end
  self.CurrentSwitcher:OnUnInitialize()
  self.CurrentSwitcher = nil
  self:BackToStartUp_Inner(false)
  _SP.Logger.Log("SceneManager:OnMainModuleSwitchBreakOut ends")
end

function SceneManager:IsReturningToStartUp()
  return self.bStartUpReturnRequested == true or true == self.bBackingToStartUp
end

function SceneManager:BackToStartUp(BreakOutReason)
  if self:IsReturningToStartUp() then
    _SP.Logger.LogWarn("SceneManager:BackToStartUp ignored, return to startup already requested")
    return
  end
  self.bStartUpReturnRequested = true
  if self.CurrentSwitcher ~= nil then
    self:OnBreakOut(BreakOutReason)
  else
    self:BackToStartUp_Inner(true)
  end
end

function SceneManager:BackToStartUp_Inner(bUnInitialize)
  if self.bBackingToStartUp == true then
    _SP.Logger.LogWarn("SceneManager:BackToStartUp_Inner ignored, return to startup already in progress")
    return
  end
  self.bStartUpReturnRequested = true
  self.bBackingToStartUp = true
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.Normal)
  _SP.Logger.Log("SceneManager:BackToStartUp start")
  if self.DelegateHandle_RealBack ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.DelegateHandle_RealBack)
    self.DelegateHandle_RealBack = nil
  end
  self.bBackToStartUp_UnInitialize = bUnInitialize
  self.DelegateHandle_RealBack = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BackToStartUpEvent, self, self.OnBackToStartUp_Real)
  UE.ULuaEventStack.CppDispatchEvent(UE.ESPGameLuaEvent.BackToStartUpEvent, _SP.GetWorld(), 0)
end

function SceneManager:OnBackToStartUp_Real()
  if self.DelegateHandle_RealBack ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.DelegateHandle_RealBack)
    self.DelegateHandle_RealBack = nil
  end
  _SP.Logger.Log("SceneManager:OnBackToStartUp_Real start")
  if self.bBackToStartUp_UnInitialize == true then
    _SP.ModuleManager:UnInitializeMainModule()
  end
  if nil ~= self.CurrentSwitcher then
    self.CurrentSwitcher:OnUnInitialize()
    self.CurrentSwitcher = nil
  end
  _SP.AudioUtil.StopAllPlayAudio()
  if nil ~= _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.LoginV1 then
    _SP.NetWork:LogOutRole(false)
    _SP.NetWork:DisConnect()
    _SP.UIManager:OnNetworkLockStateChange(false)
  end
  _SP.TrackSystem:ActiveAppLifecycleTrack({logout_type = 0}, 300)
  UE.UGameplayStatics.OpenLevel(_SP.GetWorld(), "/Game/StartUpDev/StartUpLevelDev", true)
  _SP.LuaApp:DeInit()
  _SP.LuaApp:Init()
  _SP.Logger.Log("SceneManager:BackToStartUp ends")
end

function SceneManager:IsLoading()
  return self.CurrentSwitcher ~= nil
end

function SceneManager:GetCurrentModuleType()
  if self:IsLoading() then
    if self.CurrentSwitcher.LoadingInfo == nil then
      return _SP.CommonDefine.ModuleType.None
    end
    return self.CurrentSwitcher.LoadingInfo.SwitchToModule
  end
  return _SP.ModuleManager.CurrentModuleType
end

return SceneManager
