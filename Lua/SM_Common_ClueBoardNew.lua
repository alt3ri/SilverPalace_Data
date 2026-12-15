local SM_Common_ClueBoardNew = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ClueBoardNew.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ClueBoardNew/SMC_Common_ClueBoardNew"):New()
SM_Common_ClueBoardNew.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ClueBoardNew/SL_Common_ClueBoardNew"):New()
local FIRST_OPEN_SETTING_ID = _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.ClueBoardNew_FirstOpen
local FIRST_OPEN_VERSION = 1
local _WarnedNotReady = false
local _WarnedVersionMismatch = false
local LEVELC_INTERCEPTOR_TOKEN = "ClueBoardNew"
local LEVELC_INTERCEPTOR_PRIORITY = 100

local function _ReadFirstOpenMap()
  local SettingInfo = _SP.GameSettingSystem:GetCustomSetting(FIRST_OPEN_SETTING_ID)
  if type(SettingInfo) ~= "table" then
    return nil
  end
  return SettingInfo
end

local function _WriteFirstOpenMap(Map)
  local SettingInfo = {version = FIRST_OPEN_VERSION, value = Map}
  _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, FIRST_OPEN_SETTING_ID, SettingInfo)
end

function SM_Common_ClueBoardNew:OnConstruct()
  self.CurrentCaseID = 0
  self.CaseSwitcherHandle = nil
  self.ClueBoardSwitcherHandle = nil
  self.GuideParams = nil
  self.Delegate_SwitchBoard = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OpenBoardSidebar = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_ToUIopState = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_AddBtnSelected = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_EnterDramaState = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_ExitDramaState = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_UIAnimStateEnter = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_UIAnimStateExit = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CaseUIUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AddBtnDisappearEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnCaseClose = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_ClueBoardNew_SessionUIRefresh = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_BoardSnapshotUpdated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_GetClueSideArrived = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CaseSubModule = self:GetOtherSubModule("CaseModule")
  self.bOpenByGameplaySystem = false
  self._ReminderShownMap = {}
  self._PendingCaseReminderMap = {}
end

function SM_Common_ClueBoardNew:NeedAutoTickSystem()
  return true
end

function SM_Common_ClueBoardNew:OnInitialize(MainModuleConfig)
  self.CaseHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CaseBoard)
  if self.CaseHandle ~= nil then
    self.CaseHandle:RegisterOnSystemFunctionActive(self, self._OnCaseSystemFunctionActive)
    self.CaseHandle:RegisterOnSystemFunctionDeActive(self, self._OnCaseSystemFunctionDeActive)
    self.CaseHandle:RegisterOnSystemFunctionSwitchFinish(self, self._OnCaseSystemFunctionSwitchFinish)
  end
  self.ClueBoardHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ClueBoard)
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ClueBoard, self, self._OnClueBoardSystemFunctionCheck)
  if nil ~= self.ClueBoardHandle then
    self.ClueBoardHandle:RegisterOnSystemFunctionActive(self, self._OnClueBoardSystemFunctionActive)
    self.ClueBoardHandle:RegisterOnSystemFunctionDeActive(self, self._OnClueBoardSystemFunctionDeActive)
  end
end

function SM_Common_ClueBoardNew:OnUnInitialize()
  _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ClueBoard)
  _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CaseBoard)
  self.CaseHandle = nil
  self.ClueBoardHandle = nil
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ClueBoard)
end

function SM_Common_ClueBoardNew:OnSystemFunctionConstruct(params, WaitingList)
end

function SM_Common_ClueBoardNew:_OnCaseSystemFunctionActive(Params)
  self.CaseSwitcherHandle = Params.SwitcherHandle
  self.bOpenByGameplaySystem = false
  self.GuideParams = Params.ObserverParams ~= nil and Params.ObserverParams.Guide_Highlight or nil
  self:OpenCaseBoardWidget()
end

function SM_Common_ClueBoardNew:_OnCaseSystemFunctionDeActive(Params)
  self.Delegate_OnCaseClose:Broadcast(self:GetCurrentCaseID())
  self:TrackDataReport_CaseBoardNew_CaseLeave({})
  self:GetViewModel():CloseWidget("UMG_CaseBoardNew_Main")
end

function SM_Common_ClueBoardNew:_OnCaseSystemFunctionSwitchFinish()
  if self.LevelActionPendingCaseID then
    local PendingCaseID = self.LevelActionPendingCaseID
    self.LevelActionPendingCaseID = nil
    self:EnterClueBoard(PendingCaseID)
  end
end

function SM_Common_ClueBoardNew:OpenClueBoardFromGameplaySystem(CaseID)
  self.bOpenByGameplaySystem = true
  self:SetCurrentCaseID(CaseID)
  self:OpenClueBoardWidget()
  self:RegisterLevelCInterceptor()
end

function SM_Common_ClueBoardNew:OpenCaseBoardFromGameplaySystem()
  self.bOpenByGameplaySystem = true
  self:OpenCaseBoardWidget()
end

function SM_Common_ClueBoardNew:_OnClueBoardSystemFunctionCheck(Params, SwitchSource)
  if SwitchSource == _SP.SystemFunctionController.Config.SwitchSource.None then
    return true
  end
  if Params.ActiveParams then
    local CaseID = 0
    if Params.ActiveParams.ClueBoard then
      CaseID = math.tointeger(Params.ActiveParams.ClueBoard.CaseID) or 0
    end
    if 0 == CaseID then
      _SP.Logger.LogWarn("[SM_Common_ClueBoardNew] _OnClueBoardSystemFunctionCheck with invalid CaseID: %s", tostring(CaseID))
      self:ShowNoValidCaseToast()
      return false
    end
    if self.CaseSubModule:GetCaseData(CaseID) == nil then
      _SP.Logger.LogWarn("[SM_Common_ClueBoardNew] _OnClueBoardSystemFunctionCheck with invalid CaseID: %s", tostring(CaseID))
      return false
    end
  elseif 0 == self.CurrentCaseID or nil == self.CaseSubModule:GetCaseData(self.CurrentCaseID) then
    _SP.Logger.LogWarn("[SM_Common_ClueBoardNew] _OnClueBoardSystemFunctionCheck no ActiveParams with invalid CurrentCaseID: %s", tostring(self.CurrentCaseID))
    self:ShowNoValidCaseToast()
    return false
  end
  return true
end

function SM_Common_ClueBoardNew:_OnClueBoardSystemFunctionActive(Params)
  self.ClueBoardSwitcherHandle = Params.SwitcherHandle
  self.bOpenByGameplaySystem = false
  if Params.ActiveParams then
    local CaseID = 0
    if Params.ActiveParams.ClueBoard then
      CaseID = math.tointeger(Params.ActiveParams.ClueBoard.CaseID) or 0
    end
    if 0 == CaseID then
      _SP.Logger.LogWarn("[CBN_SM_Common_ClueBoardNew] _OnClueBoardSystemFunctionActive with invalid CaseID: %s", tostring(CaseID))
      self:ShowNoValidCaseToast()
      self:TryExitClueBoardSystem()
      return
    end
    self:SetCurrentCaseID(CaseID)
  elseif 0 == self.CurrentCaseID or self.CaseSubModule:GetCaseData(self.CurrentCaseID) == nil then
    self:ShowNoValidCaseToast()
    _SP.Logger.LogWarn("[CBN_SM_Common_ClueBoardNew] _OnClueBoardSystemFunctionActive no ActiveParams with invalid CurrentCaseID: %s", tostring(self.CurrentCaseID))
    self:TryExitClueBoardSystem()
    return
  end
  self:OpenClueBoardWidget()
  self.GuideParams = nil ~= Params.ObserverParams and Params.ObserverParams.Guide_Highlight or nil
  self:RegisterLevelCInterceptor()
end

function SM_Common_ClueBoardNew:ShowNoValidCaseToast()
  local PopUpSubModule = self:GetOtherSubModule("Popup")
  if PopUpSubModule then
    PopUpSubModule:ShowToastWidgetByID(1755100071)
  end
end

function SM_Common_ClueBoardNew:OpenClueBoardWidget()
  self:GetViewModel():OpenWidget("UMG_ClueBoardNew_Panel")
end

function SM_Common_ClueBoardNew:OpenCaseBoardWidget()
  self:GetViewModel():OpenWidget("UMG_CaseBoardNew_Main")
  self:TrackDataReport_CaseBoardNew_CaseEnter({})
end

function SM_Common_ClueBoardNew:RegisterLevelCInterceptor()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if PopupQueue then
    PopupQueue:RegisterLevelCInterceptor(LEVELC_INTERCEPTOR_TOKEN, self, LEVELC_INTERCEPTOR_PRIORITY, function(req)
      return self:_IsClueLevelCData(req)
    end)
  end
end

function SM_Common_ClueBoardNew:UnRegisterLevelCInterceptor()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if PopupQueue then
    PopupQueue:UnregisterLevelCInterceptor(LEVELC_INTERCEPTOR_TOKEN)
  end
end

function SM_Common_ClueBoardNew:OnCaseUIOpen(CaseID)
  if self.CaseSubModule then
    self.CaseSubModule:BroadCastOnCaseUIOpen(CaseID)
  else
    _SP.Logger.LogWarn("[CBN_SM_Common_ClueBoardNew] OnCaseUIOpen Failed No CaseSubModule CaseID: %s", tostring(CaseID))
  end
end

function SM_Common_ClueBoardNew:_OnClueBoardSystemFunctionDeActive(Params)
  self:UnRegisterLevelCInterceptor()
  self:GetViewModel():CloseWidget("UMG_ClueBoardNew_Panel")
end

function SM_Common_ClueBoardNew:_IsClueLevelCData(req)
  if type(req) ~= "table" or "table" ~= type(req.ShowData) then
    return false
  end
  local ClueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CaseClueTable)
  if type(ClueCfgMap) ~= "table" then
    return false
  end
  for _, EachTipInfo in pairs(req.ShowData) do
    if type(EachTipInfo) == "table" and EachTipInfo.id and ClueCfgMap[EachTipInfo.id] then
      local ClueCfg = ClueCfgMap[EachTipInfo.id]
      return ClueCfg and ClueCfg.ClueSourceType == _SP.DataManager.DataEnumTypeConfig.CaseClueSourceType.System
    end
  end
  return false
end

function SM_Common_ClueBoardNew:OnLevelCIntercept(req)
  if req and type(req.ShowData) == "table" and self.Delegate_GetClueSideArrived then
    self.Delegate_GetClueSideArrived:Broadcast(req.ShowData)
  end
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if PopupQueue and PopupQueue.SubModuleConfig and PopupQueue.SubModuleConfig.LevelCInterceptResult then
    return PopupQueue.SubModuleConfig.LevelCInterceptResult.Consumed
  end
  return 1
end

function SM_Common_ClueBoardNew:SetCurrentCaseID(CaseID)
  self.CurrentCaseID = CaseID or 0
  self:GetSubModuleSystem("CaseBoardMain"):SetCurrentCaseID(self.CurrentCaseID)
  self:GetSubModuleSystem("ClueDrag"):SetCurrentCaseID(self.CurrentCaseID)
end

function SM_Common_ClueBoardNew:GetCurrentCaseID()
  local mainId = self:GetSubModuleSystem("CaseBoardMain"):GetCurrentCaseID() or 0
  local smId = self.CurrentCaseID or 0
  return 0 ~= mainId and mainId or smId
end

function SM_Common_ClueBoardNew:MarkLevelActionPendingOpenCaseID(CaseID)
  self.LevelActionPendingCaseID = CaseID or nil
end

function SM_Common_ClueBoardNew:EnterClueBoard(CaseID)
  if not CaseID then
    return
  end
  self:SetCurrentCaseID(CaseID)
  local CaseCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, CaseID)
  local CaseType = _SP.DataManager.DataEnumTypeConfig.CaseType.Main
  if CaseCfg then
    CaseType = CaseCfg.CaseType
  end
  _SP.SystemFunctionController:SwitchMutexGroup("ClueBoard", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ClueBoard", {CaseID = CaseID, CaseType = CaseType}, false)
end

function SM_Common_ClueBoardNew:OpenClueBoardAttachment(CaseID)
  if CaseID then
    self:SetCurrentCaseID(CaseID)
  end
  self:GetSubModuleSystem("ClueDrag"):OpenClueDragUI()
end

function SM_Common_ClueBoardNew:EnterCaseBoard(CaseID)
  self:GetSubModuleSystem("CaseBoardMain"):EnterCaseBoard(CaseID)
end

function SM_Common_ClueBoardNew:OpenCaseVideo(PerformID)
  local sys = self:GetSubModuleSystem("CaseVideo")
  if sys and sys.SetPendingPerformID then
    sys:SetPendingPerformID(PerformID)
  end
  self:OpenWidget("UMG_ClueBoardNew_CaseVideo")
end

function SM_Common_ClueBoardNew:TryExitCaseSystem()
  if self.CaseSwitcherHandle then
    self.CaseSwitcherHandle:OnSystemExit()
    self.CaseSwitcherHandle = nil
  end
end

function SM_Common_ClueBoardNew:TryExitClueBoardSystem()
  if self.ClueBoardSwitcherHandle then
    self.ClueBoardSwitcherHandle:OnSystemExit()
    self.ClueBoardSwitcherHandle = nil
  end
end

function SM_Common_ClueBoardNew:IsFirstOpenCaseBoard(CaseID)
  if not CaseID or CaseID <= 0 then
    _SP.Logger.LogWarn("[CBN_SM_Common_ClueBoardNew] IsFirstOpenCaseBoard invalid CaseID: %s", tostring(CaseID))
    return false
  end
  local CaseID_Str = tostring(CaseID)
  if not _SP.GameSettingSystem:IsInitCustomUserSetting() then
    if not _WarnedNotReady then
      _SP.Logger.LogWarn("[CBN_SM_Common_ClueBoardNew] IsFirstOpenCaseBoard: CustomUserSetting not ready yet, treat as first open. (one-shot)")
      _WarnedNotReady = true
    end
    return true
  end
  local Map = _ReadFirstOpenMap()
  return not Map or not Map[CaseID_Str]
end

function SM_Common_ClueBoardNew:MarkCaseBoardOpened(CaseID)
  if not CaseID or CaseID <= 0 then
    _SP.Logger.LogWarn("[CBN_SM_Common_ClueBoardNew] MarkCaseBoardOpened invalid CaseID: %s", tostring(CaseID))
    return
  end
  local CaseID_Str = tostring(CaseID)
  if not _SP.GameSettingSystem:IsInitCustomUserSetting() then
    _SP.Logger.LogWarn("[CBN_SM_Common_ClueBoardNew] MarkCaseBoardOpened skipped: CustomUserSetting not ready, CaseID=%d", CaseID)
    return
  end
  local OldMap = _ReadFirstOpenMap()
  if OldMap and OldMap[CaseID_Str] then
    return
  end
  local NewMap = {}
  if OldMap then
    for k, v in pairs(OldMap) do
      NewMap[k] = v
    end
  end
  NewMap[CaseID_Str] = 1
  _WriteFirstOpenMap(NewMap)
  _SP.GameSettingSystem:SaveCustomCommonSetting()
  _SP.Logger.LogFormat("[CBN_SM_Common_ClueBoardNew] MarkCaseBoardOpened CaseID=%s", CaseID_Str)
end

function SM_Common_ClueBoardNew:ClearFirstOpenCaseBoard(CaseID)
  if not _SP.GameSettingSystem:IsInitCustomUserSetting() then
    _SP.Logger.LogWarn("[CBN_SM_Common_ClueBoardNew] ClearFirstOpenCaseBoard skipped: CustomUserSetting not ready.")
    return
  end
  if not CaseID or CaseID <= 0 then
    _WriteFirstOpenMap({})
    _SP.GameSettingSystem:SaveCustomCommonSetting()
    _SP.Logger.LogFormat("[CBN_SM_Common_ClueBoardNew] ClearFirstOpenCaseBoard ALL")
    return
  end
  local CaseID_Str = tostring(CaseID)
  local OldMap = _ReadFirstOpenMap()
  if not OldMap or not OldMap[CaseID_Str] then
    return
  end
  local NewMap = {}
  for k, v in pairs(OldMap) do
    if k ~= CaseID_Str then
      NewMap[k] = v
    end
  end
  _WriteFirstOpenMap(NewMap)
  _SP.GameSettingSystem:SaveCustomCommonSetting()
  _SP.Logger.LogFormat("[CBN_SM_Common_ClueBoardNew] ClearFirstOpenCaseBoard CaseID=%s", CaseID_Str)
end

function SM_Common_ClueBoardNew:RefreshCaseNewPerformRedDot(CaseID, PerformIDList)
  if not CaseID or CaseID <= 0 then
    return
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  local caseData = self.CaseSubModule and self.CaseSubModule:GetCaseData(CaseID)
  local hasUnplayed = caseData and caseData.HasUnplayedVideo and caseData:HasUnplayedVideo(PerformIDList)
  RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Case_NewPerformance, CaseID, true == hasUnplayed, "SM_Common_ClueBoardNew:NewPerformRead")
end

function SM_Common_ClueBoardNew:MarkCaseStageReminderShown(CaseID, ServerStageID)
  if not (CaseID and not (CaseID <= 0) and ServerStageID) or ServerStageID <= 0 then
    return
  end
  local StageSet = self._ReminderShownMap[CaseID]
  if not StageSet then
    StageSet = {}
    self._ReminderShownMap[CaseID] = StageSet
  end
  StageSet[ServerStageID] = true
  _SP.Logger.LogFormat("[CBN_SM_Common_ClueBoardNew] MarkCaseStageReminderShown CaseID=%d serverStage=%d", CaseID, ServerStageID)
end

function SM_Common_ClueBoardNew:IsCaseStageReminderShown(CaseID, ServerStageID)
  if not (CaseID and not (CaseID <= 0) and ServerStageID) or ServerStageID <= 0 then
    return true
  end
  local StageSet = self._ReminderShownMap[CaseID]
  if not StageSet then
    return false
  end
  return nil ~= StageSet[ServerStageID]
end

function SM_Common_ClueBoardNew:SetPendingCaseStageReminder(CaseID, ServerStageID)
  if not (CaseID and not (CaseID <= 0) and ServerStageID) or ServerStageID <= 0 then
    return
  end
  local CasePending = self._PendingCaseReminderMap[CaseID]
  if not CasePending then
    CasePending = {}
    self._PendingCaseReminderMap[CaseID] = CasePending
  end
  CasePending[ServerStageID] = true
  _SP.Logger.LogFormat("[CBN_SM_Common_ClueBoardNew] SetPendingCaseStageReminder CaseID=%d serverStage=%d", CaseID, ServerStageID)
end

function SM_Common_ClueBoardNew:TryConsumePendingCaseStageReminder(CaseID, ServerStageID)
  local CasePending = self._PendingCaseReminderMap[CaseID]
  if not CasePending or not CasePending[ServerStageID] then
    return false
  end
  CasePending[ServerStageID] = nil
  if not next(CasePending) then
    self._PendingCaseReminderMap[CaseID] = nil
  end
  return true
end

function SM_Common_ClueBoardNew:PeekPendingCaseStageReminder(CaseID, ServerStageID)
  local CasePending = self._PendingCaseReminderMap[CaseID]
  if not CasePending then
    return false
  end
  return nil ~= CasePending[ServerStageID]
end

function SM_Common_ClueBoardNew:ClearPendingCaseStageReminder(CaseID)
  if CaseID and CaseID > 0 then
    self._PendingCaseReminderMap[CaseID] = nil
    return
  end
  self._PendingCaseReminderMap = {}
end

function SM_Common_ClueBoardNew:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function SM_Common_ClueBoardNew:TrackDataReport_CaseBoardNew_CaseEnter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CaseBoard")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Case, config.SubCategoryType.Case_Enter, event_data)
end

function SM_Common_ClueBoardNew:TrackDataReport_CaseBoardNew_CaseLeave(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("CaseBoard")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Case, config.SubCategoryType.Case_Leave, event_data)
end

return SM_Common_ClueBoardNew
