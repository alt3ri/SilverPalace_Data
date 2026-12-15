local ScenarioFlow = require("Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Utility/ScenarioFlow")
local ScenarioPlayerBase = _SP.LuaClass()
local json = require("Util/Json/dkjson")
local EquipmentData = require("Module.CommonSubModule.SubModule_PlayerDetailData.ModuleSystem.Utils.EquipmentData")

local function IsValidPlayingID(PlayingID)
  return type(PlayingID) == "number" and PlayingID > 0
end

local function FormatVoiceLanguageForDebug(VoiceTypeValue)
  if nil == VoiceTypeValue then
    return "unknown"
  end
  local VoiceTypeKey
  if _SP.MultiLanguageManager and _SP.MultiLanguageManager.GetVoiceType then
    VoiceTypeKey = _SP.MultiLanguageManager:GetVoiceType(VoiceTypeValue)
  end
  if not VoiceTypeKey then
    local VoiceTypeEnum = _SP.DataManager.DataEnumTypeConfig.VoiceTypeEnum
    for Key, Val in pairs(VoiceTypeEnum) do
      if Val == VoiceTypeValue then
        VoiceTypeKey = Key
        break
      end
    end
  end
  if VoiceTypeKey then
    return VoiceTypeKey
  end
  return tostring(VoiceTypeValue)
end

ScenarioPlayerBase.LogVerbosity = {
  Log = 1,
  Warning = 2,
  Error = 3
}
ScenarioPlayerBase.PlayerPauseReason = {
  Scenario = "Scenario",
  Application = "Application",
  Review = "Review",
  ProbeGI = "ProbeGI",
  PlayerLITransition = "PlayerLITransition",
  SectionStreamingSource = "SectionStreamingSource"
}
ScenarioPlayerBase.StatusEnum = {
  None = 1,
  Instanced = 2,
  AssetsLoadingLua = 3,
  AssetsLoadingCPP = 4,
  AssetsPrepared = 5,
  TransitionIn = 6,
  Playing = 7,
  Pause = 8,
  TransitionOut = 9,
  Exit = 10,
  UnLoadAssets = 11
}
ScenarioPlayerBase.ScenarioType2TableName = {
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.A] = _SP.DataManager.DBConfig.TableType.C_AScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.B] = _SP.DataManager.DBConfig.TableType.C_BScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.C] = _SP.DataManager.DBConfig.TableType.C_CScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.D] = _SP.DataManager.DBConfig.TableType.C_DScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.F] = _SP.DataManager.DBConfig.TableType.C_FScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.E1] = _SP.DataManager.DBConfig.TableType.C_E1ScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.G] = _SP.DataManager.DBConfig.TableType.C_GScenarioTable
}
ScenarioPlayerBase.LuaAssetsStep = {
  LoadInstanceConfigTable = 1,
  LoadNodeTable = 2,
  InitWithTable = 3,
  LoadDynamicUI = 4,
  CreateDynamicUI = 5,
  LoadDynamicUIImage = 6,
  PrepareLuaAssetsComplete = 7
}
ScenarioPlayerBase.PrepareCPPPlayerStep = {
  PreInstantiatePlayer = 1,
  ProcessInstantiatePlayer = 2,
  PostInstantiatePlayer = 3,
  PreSpeakerData = 4,
  PostSpeakerData = 5,
  PreparePlayerComplete = 6
}
ScenarioPlayerBase.CameraBlendMode = {POVOnly = 1, POVOnly_SnapShot = 10}
ScenarioPlayerBase.DialogueCameraPitchLevel = {
  Low = -20,
  Medium = -30,
  High = -45,
  TopDown = -70
}
ScenarioPlayerBase.ScenarioSetTransMode = {
  Skip = 0,
  Direct = 1,
  Deferred = 2
}
ScenarioPlayerBase.RecyclableTables = {}
local PrepareTimeOut = 181
local TimeLimitedOptionUIID = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "ScenarioTimeLimitedOptionUIID")) or 27
local ScenarioPOVUIID = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "ScenarioPOVUIID")) or 29
local TimeLimitedOptionSlotKeys = {
  {
    Index = "LeftNodeIndex",
    TextID = "LeftNodeTextID"
  },
  {
    Index = "RightNodeIndex",
    TextID = "RightNodeTextID"
  },
  {
    Index = "LeftDownNodeIndex",
    TextID = "LeftDownNodeTextID"
  },
  {
    Index = "RightDownNodeIndex",
    TextID = "RightDownNodeTextID"
  }
}
local CScenarioCommonQTEOptionUIIDs = {}
local SingleInstanceDynamicUIID = {}

local function IsSingleInstanceDynamicUI(WidgetID)
  return true == SingleInstanceDynamicUIID[WidgetID]
end

function ScenarioPlayerBase:OnConstruct(PlayerParams)
  self.ConstructFailure = false
  self:SetStatus(ScenarioPlayerBase.StatusEnum.None)
  if not PlayerParams then
    self:LogDetail("OnConstruct: PlayerParams is nil", ScenarioPlayerBase.LogVerbosity.Warning, true)
    self.ConstructFailure = true
    return
  end
  self.bEnableTimerFadeOut = false
  self.bEnableOneFrameOneNode = false
  self.bEnablePrepareProtect = false
  self.bRecycled = false
  ScenarioPlayerBase.RecyclableTables.PlayingAudioIDs = true
  self.PlayingAudioIDs = self.PlayingAudioIDs or {}
  ScenarioPlayerBase.RecyclableTables.TablesToUnload = true
  self.TablesToUnload = self.TablesToUnload or {}
  ScenarioPlayerBase.RecyclableTables.AsynLoadingTables = true
  self.AsynLoadingTables = self.AsynLoadingTables or {}
  ScenarioPlayerBase.RecyclableTables.DelayAudioAt2DTimers = true
  self.DelayAudioAt2DTimers = self.DelayAudioAt2DTimers or {}
  self.NodeContentProcessors = {}
  self:RegisterNodeContentProcessors()
  for _, p in ipairs(self.NodeContentProcessors) do
    p:Init(self)
  end
  self.DataManagerLoadIds = {}
  self:SetPlayerParams(PlayerParams)
  self.ScenarioModule = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule
  self.ScenarioSys = self.ScenarioModule.SubSystems.ScenarioSys
  self.bLuaAssetsPrepared = false
  self.bNeedResetOnResume = false
  self.bTrackStarted = false
  self.NodeTimer = nil
  self.IsNodeTimerEnable = true
  self.bTextFree = false
  self.bSeekMusic = false
  self.bStopExit = false
  self.bEnterImmediately = false
  self.bNotRePlay = false
  self.bPlayerPaused = false
  self.PlayerPauseReasons = {}
  self.bPlayerPauseReleased = false
  self.bGlobalPauseHeld = false
  self.PauseTimeDilationOwner = nil
  self.IsPlayAudioAt2D = true
  self.CurrentAudioAt2DPlayID = nil
  if not ScenarioPlayerBase.ScenarioType2TableName[self.ScenarioType] then
    self:LogDetail("OnConstruct: error ScenarioType:" .. self.ScenarioType, ScenarioPlayerBase.LogVerbosity.Error, true)
    self.ConstructFailure = true
    return false
  end
  local InstanceConfig = self.ScenarioSys:GetScenarioInstanceConfig(self.ScenarioInstanceID)
  if not InstanceConfig then
    self:LogDetail("OnConstruct: not find Instance config\239\188\154" .. self.ScenarioInstanceID, ScenarioPlayerBase.LogVerbosity.Error, true)
    self.ConstructFailure = true
    return false
  end
  self.TableId = InstanceConfig.TableId
  self.ClapperPos = InstanceConfig.Position
  self.ClapperRot = InstanceConfig.Rotation
  self:OverrideClapper()
  if InstanceConfig.SecondaryTableId and self:GetGender() == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
    self.TableId = InstanceConfig.SecondaryTableId
  end
  local ScenarioChildTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[ScenarioPlayerBase.ScenarioType2TableName[self.ScenarioType]])
  if not ScenarioChildTable or not ScenarioChildTable[self.TableId] then
    self:LogDetail("OnConstruct: not find ScenarioChildTable\239\188\154" .. self.TableId, ScenarioPlayerBase.LogVerbosity.Error, true)
    self.ConstructFailure = true
    return false
  end
  for _, v in pairs(_SP.SPUtil.split(tostring(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "CScenarioCommonQTEOptionUIIDs") or ""), "#")) do
    if v and tonumber(v) then
      CScenarioCommonQTEOptionUIIDs[tonumber(v)] = true
    end
  end
  for _, v in pairs(_SP.SPUtil.split(tostring(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioConfig, "SingleInstanceDynamicUIIDs") or ""), "#")) do
    local WidgetID = tonumber(v)
    if WidgetID then
      SingleInstanceDynamicUIID[WidgetID] = true
    end
  end
  local ScenarioInstanceTable = ScenarioChildTable[self.TableId]
  self.GraphName = ScenarioInstanceTable.NodeGraph
  self.bExistMale = ScenarioInstanceTable.bExistMale
  self.bEnableEmotionStateMouthWeight = ScenarioInstanceTable.bEnableEmotionStateMouthWeight
  self.Chapter = 0
  self.Act = 0
  self.Sec = 0
  self.Cut = 0
  self.PrepareTimeOut = nil
  self.CurrentActionIDMap = {}
  self.NodeHistory = {}
  local ScenarioConfig = _SP.DataManager.DBConfig.TableType.C_ScenarioConfig
  self.AutoChooseNodeWaitTime = tonumber(_SP.DataManager:GetTablePairValue(ScenarioConfig, "AutoChooseNodeWaitTime")) or 2
  self.UpAndDownFadeOutTime = tonumber(_SP.DataManager:GetTablePairValue(ScenarioConfig, "UpAndDownFadeOutTime")) or 1
  self:InitComponent()
  self:SetStatus(ScenarioPlayerBase.StatusEnum.Instanced)
end

function ScenarioPlayerBase:InitComponent()
end

function ScenarioPlayerBase:SetPlayerParams(PlayerParams)
  self.PlayerParams = PlayerParams
  self.ScenarioInstanceID = PlayerParams.ScenarioInstanceID
  self.ScenarioUISys = PlayerParams.ScenarioUISys
  self.bDisableScenarioUI = PlayerParams.bDisableScenarioUI == true
  _SP.Logger.LogWithGFrameNumber("ScenarioPlayerBase:SetPlayerParams ScenarioInstanceID=%s bDisableScenarioUI=%s", tostring(self.ScenarioInstanceID), tostring(self.bDisableScenarioUI))
  self.ScenarioType = PlayerParams.ScenarioType
  self.IsAutoPlay = PlayerParams.IsAutoPlay
  self.IsPendingAutoPlay = PlayerParams.IsPendingAutoPlay
  self.PlayNodeCallbacks = PlayerParams.PlayNodeCallbacks
  self.PlayEndWithNodeHistoryCallback = PlayerParams.PlayEndWithNodeHistoryCallback
  self.PlotActorHandles = PlayerParams.PlotActorHandles
  self:OverrideClapper()
  self:SetScenarioUIEnabled()
end

function ScenarioPlayerBase:SetScenarioUIEnabled()
  if self.ScenarioUISys and self.ScenarioUISys.SetScenarioUIEnabled then
    self.ScenarioUISys:SetScenarioUIEnabled(self.ScenarioInstanceID, not self.bDisableScenarioUI)
  end
end

function ScenarioPlayerBase:SetStatus(NewPlayerStatus, StatusParams)
  self.Status = NewPlayerStatus
  if self.ComExecutor ~= nil then
    self.ComExecutor:OnPlayerStatusChange(NewPlayerStatus, StatusParams)
  end
end

function ScenarioPlayerBase:Initialize()
  self:OnInitialize()
  self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.InitWithTable)
end

function ScenarioPlayerBase:GetParamTable()
  return self.ScenarioSys and self.ScenarioSys:GetParamTable() or {}
end

function ScenarioPlayerBase:GetEnableCameraPivot()
  return false
end

function ScenarioPlayerBase:GetDisableDragPivotCamera()
  return false
end

function ScenarioPlayerBase:GetDisablePivotCamera()
  return false
end

function ScenarioPlayerBase:RecycleParamTable(param)
  if self.ScenarioSys then
    self.ScenarioSys:RecycleParamTable(param)
  end
  return nil
end

function ScenarioPlayerBase:AddWaitRecycleParamTableName(name)
  if not name then
    return
  end
  if not self.WaitRecycleParamTable then
    self.WaitRecycleParamTable = self:GetParamTable()
  end
  self.WaitRecycleParamTable[name] = true
end

function ScenarioPlayerBase:FindSingleInstanceDynamicUIOwnerOpenIDs()
  local OwnerOpenIDMap = {}
  if not self.NodeContentTable then
    return OwnerOpenIDMap
  end
  for _, NodeContent in pairs(self.NodeContentTable) do
    if NodeContent.UIWidgets and NodeContent.UIOpenIDs and #NodeContent.UIWidgets == #NodeContent.UIOpenIDs then
      for Index, WidgetID in ipairs(NodeContent.UIWidgets) do
        if IsSingleInstanceDynamicUI(WidgetID) then
          local UIOpenID = NodeContent.UIOpenIDs[Index]
          local OwnerOpenID = OwnerOpenIDMap[WidgetID]
          if UIOpenID and (not OwnerOpenID or UIOpenID < OwnerOpenID) then
            OwnerOpenIDMap[WidgetID] = UIOpenID
          end
        end
      end
    end
  end
  return OwnerOpenIDMap
end

function ScenarioPlayerBase:LoadDynamicUIs()
  if not self.NodeContentTable then
    return
  end
  local DynamicUMGTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioDynamicUMGTable)
  local DynamicUIs = {}
  local DynamicUIOpenIDMap = {}
  local SingleInstanceOwnerOpenIDMap = self:FindSingleInstanceDynamicUIOwnerOpenIDs()
  local SingleInstanceOpenIDToOwnerOpenID = {}
  self.SingleInstanceDynamicUIOpenIDMap = SingleInstanceOpenIDToOwnerOpenID
  local DynamicUIWindowLayer = UE.ESPGameUIWindowLayer.LayerDefault
  if self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A and self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bVideoUIForceTopLayer == true then
    DynamicUIWindowLayer = UE.ESPGameUIWindowLayer.LayerSpecialTop
  end
  for _, NodeContent in pairs(self.NodeContentTable) do
    if NodeContent.UIWidgets and NodeContent.UIOpenIDs then
      if #NodeContent.UIWidgets ~= #NodeContent.UIOpenIDs then
        self:LogDetail("LoadDynamicUIs: UIWidgets != UIOpenIDs", ScenarioPlayerBase.LogVerbosity.Warning, true)
        return
      end
      for Index, WidgetID in ipairs(NodeContent.UIWidgets) do
        local UIOpenID = NodeContent.UIOpenIDs[Index]
        local needLoad = true
        if IsSingleInstanceDynamicUI(WidgetID) then
          local SingleInstanceOwnerOpenID = SingleInstanceOwnerOpenIDMap[WidgetID]
          if SingleInstanceOwnerOpenID and UIOpenID ~= SingleInstanceOwnerOpenID then
            SingleInstanceOpenIDToOwnerOpenID[UIOpenID] = SingleInstanceOwnerOpenID
            needLoad = false
          end
        end
        if WidgetID == ScenarioPOVUIID then
          if self.ScenarioPOVUIOpenID then
            needLoad = false
          else
            self.ScenarioPOVUIOpenID = UIOpenID
          end
        end
        if not DynamicUIOpenIDMap[UIOpenID] and needLoad then
          local WidgetConfig = DynamicUMGTable[WidgetID]
          if WidgetConfig then
            local UIPath = WidgetConfig.UIPath
            local UIPathParts = _SP.SPUtil.split(UIPath, "/")
            local WidgetName = _SP.SPUtil.split(UIPathParts[#UIPathParts], "%.")[1]
            local NewWidget = {
              WidgetName = WidgetName,
              WindowLayer = DynamicUIWindowLayer,
              WidgetPath = WidgetConfig.UIPath,
              ZOrder = WidgetConfig.Order,
              LuaFile = "Module/CommonSubModule/SubModule_Scenario/DynamicController/" .. WidgetConfig.UIControllerName,
              UIOpenID = UIOpenID
            }
            if "UMG_Drifting_Words_10" == WidgetName or "UMG_Drifting_Words_11" == WidgetName then
              NewWidget.WindowLayer = 0
            end
            table.insert(DynamicUIs, NewWidget)
          end
          DynamicUIOpenIDMap[UIOpenID] = true
        end
      end
    end
  end
  if next(DynamicUIs) then
    ScenarioPlayerBase.RecyclableTables.DynamicUIOpenIDs = true
    self.DynamicUIOpenIDs = self.DynamicUIOpenIDs or {}
    ScenarioPlayerBase.RecyclableTables.UIOpenIDToControllerID = true
    self.UIOpenIDToControllerID = self.UIOpenIDToControllerID or {}
    ScenarioPlayerBase.RecyclableTables.SingleInstanceDynamicUIOpenIDMap = true
    self.SingleInstanceDynamicUIOpenIDMap = self.SingleInstanceDynamicUIOpenIDMap or {}
    ScenarioPlayerBase.RecyclableTables.DelayCloseUITimers = true
    self.DelayCloseUITimers = self.DelayCloseUITimers or {}
    ScenarioPlayerBase.RecyclableTables.DelayOpenUITimers = true
    self.DelayOpenUITimers = self.DelayOpenUITimers or {}
    for _, Widget in ipairs(DynamicUIs) do
      local UIOpenID = Widget.UIOpenID
      table.insert(self.DynamicUIOpenIDs, UIOpenID)
    end
    self.UIWidgetAssetHandleList = self.ScenarioSys.DynamicUIManager:LoadUserWidgets(DynamicUIs, self, self.OnLoadedDynamicUserWidgetsCallback)
  else
    self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.LoadDynamicUI)
  end
end

function ScenarioPlayerBase:OnLoadedDynamicUserWidgetsCallback()
  self:LogDetail("ScenarioPlayerBase:OnLoadedDynamicUserWidgetsCallback")
  self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.LoadDynamicUI)
end

function ScenarioPlayerBase:CreatedDynamicUserWidget()
  if self.UIWidgetAssetHandleList == nil then
    self:OnCreatedDynamicUserWidget()
    return
  end
  self.DynamicUIControllerIDs = self.ScenarioSys.DynamicUIManager:CreateUserWidget(self.UIWidgetAssetHandleList, self, self.OnCreatedDynamicUserWidget)
  if nil == self.DynamicUIControllerIDs or #self.DynamicUIControllerIDs ~= #self.DynamicUIOpenIDs then
    self:LogDetail("OnLoadedDynamicUserWidgets: create dynamic ui failure", ScenarioPlayerBase.LogVerbosity.Warning, true)
    return
  else
    for Index, DynamicUIOpenID in ipairs(self.DynamicUIOpenIDs) do
      self.UIOpenIDToControllerID[DynamicUIOpenID] = self.DynamicUIControllerIDs[Index]
    end
    if self.SingleInstanceDynamicUIOpenIDMap then
      for AliasedOpenID, OwnerOpenID in pairs(self.SingleInstanceDynamicUIOpenIDMap) do
        self.UIOpenIDToControllerID[AliasedOpenID] = self.UIOpenIDToControllerID[OwnerOpenID]
      end
    end
  end
end

function ScenarioPlayerBase:OnCreatedDynamicUserWidget()
  self:LogDetail("ScenarioPlayerBase:OnCreatedDynamicUserWidget")
  self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.CreateDynamicUI)
end

function ScenarioPlayerBase:LoadDynamicImages()
  if not self.NodeTable then
    self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.LoadDynamicUIImage)
    return
  end
  local DynamicImageIDs = self.ScenarioSys.GetTmpTable("DynamicImageIDs")
  for _, v in pairs(self.NodeTable) do
    if v.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.PlayerChoose then
      local NodeContent = self.NodeContentTable[v.NodeContent]
      DynamicImageIDs[#DynamicImageIDs + 1] = NodeContent and NodeContent.UIStyle or 0
    end
  end
  if #DynamicImageIDs > 0 then
    self:LogDetail("ScenarioPlayerBase:LoadDynamicImages,start to load.")
    if not self.DynamicImages then
      self.DynamicImages = self:GetParamTable()
    end
    local DynamicImageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ScenarioDynamicImageTable)
    for i = 1, #DynamicImageIDs do
      local ID = DynamicImageIDs[i]
      local Path = DynamicImageTable[ID].Path
      if not self.DynamicImages[ID] and Path then
        local paramTab = self:GetParamTable()
        paramTab.Loaded = false
        paramTab.Path = Path
        self.DynamicImages[ID] = paramTab
      end
    end
    for ID, v in pairs(self.DynamicImages) do
      local Path = v.Path
      self:LogDetail("ScenarioPlayerBase:LoadDynamicImages,start load:" .. Path)
      local Handle = _SP.LoadManager:AsyncLoadAsset(Path, self, self.OnLoadedDynamicImageCallback, {ID, Path}, "ScenarioPlayerBase:LoadDynamicImages")
      if Handle < 0 then
        self:OnLoadedDynamicImage(nil, ID)
      else
        v.Handle = Handle
      end
    end
  else
    self:LogDetail("ScenarioPlayerBase:LoadDynamicImages, not need load.")
    self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.LoadDynamicUIImage)
  end
end

function ScenarioPlayerBase:OnLoadedDynamicImageCallback(_, Image, ID, Path, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    self:LogDetail("ScenarioPlayerBase:OnLoadedDynamicImageCallback error, path:" .. Path .. ", ErrorCode:" .. tostring(ErrorCode))
  end
  if Image then
    self:LogDetail("ScenarioPlayerBase:OnLoadedDynamicImageCallback,path:" .. Path)
  else
    self:LogDetail("ScenarioPlayerBase:OnLoadedDynamicImageCallback load failure,path:" .. Path)
  end
  self:OnLoadedDynamicImage(Image, ID)
end

function ScenarioPlayerBase:OnLoadedDynamicImage(Image, ID)
  local target = self.DynamicImages[ID]
  if target then
    target.Image = Image
    target.Loaded = true
  end
  local allLoaded = true
  for _, v in pairs(self.DynamicImages) do
    if allLoaded and not v.Loaded then
      allLoaded = false
    end
  end
  if allLoaded then
    self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.LoadDynamicUIImage)
  end
end

function ScenarioPlayerBase:GetDynamicImageByID(id)
  if not self.DynamicImages or not self.DynamicImages[id] then
    return
  end
  return self.DynamicImages[id].Image
end

function ScenarioPlayerBase:OnLuaAssetsPrepared()
  if self.ScenarioLuaAssetsFlow ~= nil and self.ScenarioLuaAssetsFlow:IsAllDone() == false then
    self:LogDetail("ScenarioPlayerBase:OnLuaAssetsPrepared, Not fully loaded yet")
    return
  end
  self:LogDetail("ScenarioPlayerBase:OnLuaAssetsPrepared")
  self.bLuaAssetsPrepared = true
  if self.PlayerParams.bPrepareCPPAssets then
    local bEnableLog = self:IsEnableScenarioFlowLog()
    self.ScenarioPrepareCPPPlayerFlow = ScenarioFlow.New(self.ScenarioInstanceID, "PrepareCPPAssets", bEnableLog)
    self.ScenarioPrepareCPPPlayerFlow:AddStep(self.PrepareCPPPlayerStep.PreInstantiatePlayer, self, self.PreInstantiatePlayer, {})
    self.ScenarioPrepareCPPPlayerFlow:AddStep(self.PrepareCPPPlayerStep.ProcessInstantiatePlayer, self, self.ProcessInstantiatePlayer, {
      self.PrepareCPPPlayerStep.PreInstantiatePlayer
    })
    self.ScenarioPrepareCPPPlayerFlow:AddStep(self.PrepareCPPPlayerStep.PostInstantiatePlayer, self, self.PostInstantiatePlayer, {
      self.PrepareCPPPlayerStep.ProcessInstantiatePlayer
    })
    self.ScenarioPrepareCPPPlayerFlow:AddStep(self.PrepareCPPPlayerStep.PreSpeakerData, self, self.PreSpeakerData, {
      self.PrepareCPPPlayerStep.PostInstantiatePlayer
    })
    self.ScenarioPrepareCPPPlayerFlow:AddStep(self.PrepareCPPPlayerStep.PostSpeakerData, self, self.PostSpeakerData, {
      self.PrepareCPPPlayerStep.PreSpeakerData
    })
    self.ScenarioPrepareCPPPlayerFlow:AddStep(self.PrepareCPPPlayerStep.PreparePlayerComplete, self, self.PreparePlayerComplete, {
      self.PrepareCPPPlayerStep.PostSpeakerData
    })
    self.ScenarioPrepareCPPPlayerFlow:Run(self:IsRunCPPPlayerFlowImmediately())
  else
    self:LogDetail("s_Common_Scenario:PrepareAssets: Not InternalCall, Skip CPP Assets Prepare")
    self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Broadcast(self.ScenarioInstanceID)
  end
end

function ScenarioPlayerBase:IsRunCPPPlayerFlowImmediately()
  return true
end

function ScenarioPlayerBase:ScenarioPrepareCPPPlayerFlowFinishStep(StepType)
  if self.ScenarioPrepareCPPPlayerFlow ~= nil then
    self.ScenarioPrepareCPPPlayerFlow:FinishStep(StepType)
  end
end

function ScenarioPlayerBase:PreparePlayerComplete()
  self:ScenarioPrepareCPPPlayerFlowFinishStep(self.PrepareCPPPlayerStep.PreparePlayerComplete)
  self.ScenarioPrepareCPPPlayerFlow = nil
  self:PrepareCPPAssets()
end

function ScenarioPlayerBase:OnInitialize()
  self:LogDetail("ScenarioPlayerBase:OnInitialize")
  self.Priority = 0
  self.bVideoUIForceTopLayer = false
  self.BlackFadeInTime = 0
  self.BlackFadeOutTime = 0
  self.UpAndDownFadeOut = false
  self.Chapter = 0
  self.Act = 0
  self.Section = 0
  self.Cut = 0
  if self.InstanceConfigTable then
    local InstanceConfig = self.InstanceConfigTable[1]
    if InstanceConfig then
      if InstanceConfig.Priority then
        self.Priority = InstanceConfig.Priority
      end
      if InstanceConfig.bVideoUIForceTopLayer then
        self.bVideoUIForceTopLayer = true
      end
      if InstanceConfig.BlackFadeInTime then
        self.BlackFadeInTime = InstanceConfig.BlackFadeInTime
      end
      if InstanceConfig.BlackFadeOutTime then
        self.BlackFadeOutTime = InstanceConfig.BlackFadeOutTime
      end
      if InstanceConfig.BlackFadeInOutTime then
        self.BlackFadeInOutTime = InstanceConfig.BlackFadeInOutTime
      end
      if InstanceConfig.bUpAndDownFadeOut then
        self.UpAndDownFadeOut = InstanceConfig.bUpAndDownFadeOut
      end
      if InstanceConfig.Chapter then
        self.Chapter = InstanceConfig.Chapter
      end
      if InstanceConfig.Act then
        self.Act = InstanceConfig.Act
      end
      if InstanceConfig.Section then
        self.Section = InstanceConfig.Section
      end
      if InstanceConfig.Cut then
        self.Cut = InstanceConfig.Cut
      end
    end
  end
  self.DefaultUIStyle = self:GetDefaultUIStyle()
  self.CurrentUIStyle = self.DefaultUIStyle
end

function ScenarioPlayerBase:OnSectionStreamingSourceCompleted(Param)
  local ScenarioInstanceID = Param >> 32
  local NodeID = Param & 4294967295
  if ScenarioInstanceID ~= self.ScenarioInstanceID then
    return
  end
  if not self.SectionStreamingSource or not self.SectionStreamingSource[NodeID] then
    return
  end
  if not self.SectionStreamingSourceState then
    self.SectionStreamingSourceState = {}
  end
  self.SectionStreamingSourceState[NodeID] = true
  self:LogDetail(string.format("ScenarioPlayerBase:OnSectionStreamingSourceCompleted mark completed, NodeID:%s WaitNodeID:%s", tostring(NodeID), tostring(self.WaitSectionStreamingSourceNodeID)))
  if self.WaitSectionStreamingSourceNodeID == NodeID then
    self:CloseSectionStreamingSourceWait()
  end
end

function ScenarioPlayerBase:OnWaitSectionStreamingSource(NodeID, bNotStopBackgroundMusic)
  if self.bPlayerPauseReleased then
    return
  end
  if self.WaitSectionStreamingSourceNodeID then
    return
  end
  if not self.WaitSectionStreamingSourceTransitionID then
    self.WaitSectionStreamingSourceTransitionID = _SP.UIManager:StartTransition(1, 0, "Scenario_WaitSectionStreamingSource")
  end
  self.WaitSectionStreamingSourceNodeID = NodeID
  self:SetPlayerPause(true, ScenarioPlayerBase.PlayerPauseReason.SectionStreamingSource, bNotStopBackgroundMusic)
  self:LogDetail(string.format("ScenarioPlayerBase:OnWaitSectionStreamingSource started, NodeID:%s TransitionID:%s", tostring(NodeID), tostring(self.WaitSectionStreamingSourceTransitionID)))
end

function ScenarioPlayerBase:UnRegisterSectionStreamingSourceWait()
  self.WaitSectionStreamingSourceNodeID = nil
  if self.WaitSectionStreamingSourceTransitionID then
    _SP.UIManager:EndTransition(self.WaitSectionStreamingSourceTransitionID, 0, "Scenario_WaitSectionStreamingSource")
    self.WaitSectionStreamingSourceTransitionID = nil
  end
end

function ScenarioPlayerBase:CloseSectionStreamingSourceWait()
  if not self.WaitSectionStreamingSourceNodeID and not self.WaitSectionStreamingSourceTransitionID then
    return
  end
  self:LogDetail(string.format("ScenarioPlayerBase:CloseSectionStreamingSourceWait, NodeID:%s TransitionID:%s", tostring(self.WaitSectionStreamingSourceNodeID), tostring(self.WaitSectionStreamingSourceTransitionID)))
  self:UnRegisterSectionStreamingSourceWait()
  self:SetPlayerPause(false, ScenarioPlayerBase.PlayerPauseReason.SectionStreamingSource)
end

function ScenarioPlayerBase:UnRegisterSectionStreamingSourceEvent()
end

function ScenarioPlayerBase:IsSectionStreamingCompleted(NodeID)
  return self.SectionStreamingSourceState ~= nil and self.SectionStreamingSourceState[NodeID] == true
end

function ScenarioPlayerBase:ProcessInstantiatePlayer()
  self:SetInstanceConfigDataToCPP()
  self:SetStreamingDataToCPP()
  self:SetMainCharacterGenderToCPP()
  self:SetMultiLanguageCodeToCPP()
  self:SetAudioDataToCPP()
  self:SetTODDataToCPP()
  self:ScenarioPrepareCPPPlayerFlowFinishStep(self.PrepareCPPPlayerStep.ProcessInstantiatePlayer)
end

function ScenarioPlayerBase:PreInstantiatePlayer()
  self:ScenarioPrepareCPPPlayerFlowFinishStep(self.PrepareCPPPlayerStep.PreInstantiatePlayer)
end

function ScenarioPlayerBase:PostInstantiatePlayer()
  self:ScenarioPrepareCPPPlayerFlowFinishStep(self.PrepareCPPPlayerStep.PostInstantiatePlayer)
end

function ScenarioPlayerBase:PreSpeakerData()
  self:ScenarioPrepareCPPPlayerFlowFinishStep(self.PrepareCPPPlayerStep.PreSpeakerData)
end

function ScenarioPlayerBase:PostSpeakerData()
  self:ScenarioPrepareCPPPlayerFlowFinishStep(self.PrepareCPPPlayerStep.PostSpeakerData)
end

function ScenarioPlayerBase:SetInstanceConfigDataToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  ScenarioPlayerManager:SetChapterActSecCut(self.ScenarioInstanceID, self.Chapter, self.Act, self.Section, self.Cut)
  ScenarioPlayerManager:SetGraphName(self.ScenarioInstanceID, self.GraphName)
  ScenarioPlayerManager:SetClapperTransform(self.ScenarioInstanceID, _SP.TypeConversion.NewTransform(self.ClapperPos, self.ClapperRot))
end

function ScenarioPlayerBase:SetStreamingDataToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bEnableStreaming then
    self:LogDetail(string.format("ScenarioPlayerBase:InstantiatePlayer:EnableStreaming, Radius: %f", self.InstanceConfigTable[1].StreamingRadius or 3000))
    ScenarioPlayerManager:SetStreamingRadius(self.ScenarioInstanceID, self.InstanceConfigTable[1].StreamingRadius or 3000)
  end
end

function ScenarioPlayerBase:SetMultiLanguageCodeToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if self.ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
    local LanguageCode = self.ScenarioSys:GetCurrentMultiLanguageCode()
    if LanguageCode then
      ScenarioPlayerManager:SetMultiLanguageCode(self.ScenarioInstanceID, LanguageCode)
    end
  end
end

function ScenarioPlayerBase:SetTODDataToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  local TODPresetIDs = UE.TMap(0, false)
  self.TODPresetPersistent = self:GetParamTable()
  local bHasTODPreset = false
  for _, NodeContent in pairs(self.NodeContentTable) do
    if NodeContent.TODPresetID and NodeContent.TODPresetID > 0 then
      bHasTODPreset = true
      local bPersistentTOD = false
      if NodeContent.bPersistentTOD then
        bPersistentTOD = NodeContent.bPersistentTOD
      end
      TODPresetIDs:Add(NodeContent.TODPresetID, bPersistentTOD)
      if bPersistentTOD then
        self.TODPresetPersistent[NodeContent.TODPresetID] = true
      end
    end
  end
  if bHasTODPreset then
    ScenarioPlayerManager:SetTODPresetIDsToPrepare(self.ScenarioInstanceID, TODPresetIDs)
  end
end

function ScenarioPlayerBase:SetAudioDataToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  if self.InstanceConfigTable and self.InstanceConfigTable[1] then
    if self.InstanceConfigTable[1].ResourceSuffix then
      ScenarioPlayerManager:SetAudioSuffix(self.ScenarioInstanceID, self.InstanceConfigTable[1].ResourceSuffix)
    end
    if self.MainCharacterGenderFullNameForMedia ~= "" and self.InstanceConfigTable[1].bNeedAudioCommonDT and ScenarioPlayerManager.SetNeedAudioCommonDT then
      ScenarioPlayerManager:SetNeedAudioCommonDT(self.ScenarioInstanceID, self.InstanceConfigTable[1].bNeedAudioCommonDT)
    end
  end
  local AudioIDs = UE.TArray(0)
  local bHasAudio = false
  for _, NodeContent in pairs(self.NodeContentTable) do
    local NodeAudioData = self:GetNodeAudioData(NodeContent)
    local AudioAt2DIDs = NodeAudioData and NodeAudioData.AudioAt2DIDs
    if AudioAt2DIDs and #AudioAt2DIDs > 0 then
      for i = 1, #AudioAt2DIDs do
        if AudioAt2DIDs[i] > 0 then
          bHasAudio = true
          AudioIDs:Add(AudioAt2DIDs[i])
        end
      end
    end
  end
  if bHasAudio then
    ScenarioPlayerManager:SetAudioIDsToPrepare(self.ScenarioInstanceID, AudioIDs)
  end
end

function ScenarioPlayerBase:RegisterFadeOut(luaobject, callback, ...)
  if not self.FadeOutCallback then
    self.FadeOutCallback = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  local bindId = self.FadeOutCallback:Register(luaobject, callback, ...)
  return bindId
end

function ScenarioPlayerBase:UnRegisterFadeOut(bindId)
  if self.FadeOutCallback then
    self.FadeOutCallback:UnRegister(bindId)
  end
end

function ScenarioPlayerBase:GetDefaultUIStyle()
  local DefaultUIStyle
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].UIStyle then
    DefaultUIStyle = self.InstanceConfigTable[1].UIStyle
  end
  DefaultUIStyle = DefaultUIStyle or self:GetDefaultUIStyleImp()
  return DefaultUIStyle
end

function ScenarioPlayerBase:GetDefaultUIStyleImp()
  return nil
end

function ScenarioPlayerBase:AddAsynLoadingTables()
end

function ScenarioPlayerBase:GetGender()
  local Gender
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if nil ~= PlayerInfo then
    Gender = PlayerInfo.gender
  end
  if nil == Gender then
    Gender = _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
    _SP.Logger.Log("InitMainCharacterGender Gender Set Default (female)!")
  end
  return Gender
end

function ScenarioPlayerBase:InitMainCharacterGender()
  local Gender = self:GetGender()
  self.MainCharacterGenderShortName = ""
  self.MainCharacterGenderFullName = ""
  self.MainCharacterGenderFullNameForMedia = ""
  if self.ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
    if Gender == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
      self.MainCharacterGenderFullName = "Munin"
    elseif Gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
      if 1 == self.bExistMale or self.bExistMale == true then
        self.MainCharacterGenderShortName = "_H"
        self.MainCharacterGenderFullName = "Hugin"
        self.MainCharacterGenderFullNameForMedia = self.MainCharacterGenderFullName
      else
        self.MainCharacterGenderFullName = "Munin"
      end
    else
      self.MainCharacterGenderFullName = "Munin"
    end
    self:LogDetail(string.format("ScenarioPlayerBase:InitMainCharacterGender %s, %s, %s, %s, %s", self.bExistMale, Gender, self.MainCharacterGenderShortName, self.MainCharacterGenderFullName, self.MainCharacterGenderFullNameForMedia))
  end
end

function ScenarioPlayerBase:SetMainCharacterGenderToCPP()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  ScenarioPlayerManager:SetMainCharacterGenderName(self.ScenarioInstanceID, self.MainCharacterGenderFullName, self.MainCharacterGenderFullNameForMedia)
end

function ScenarioPlayerBase:SetTableLoadID(TableType, LoadID)
  if self.DataManagerLoadIds ~= nil and nil ~= LoadID and -1 ~= LoadID then
    self.DataManagerLoadIds[TableType] = LoadID
  else
    self:LogDetail("ScenarioPlayerBase:SetTableLoadID TableType = %s LoadID Illegal", TableType, ScenarioPlayerBase.LogVerbosity.Error)
  end
end

function ScenarioPlayerBase:UnRegisterTableLoadCallBack(TableType)
  if self.DataManagerLoadIds ~= nil and self.DataManagerLoadIds[TableType] ~= nil then
    _SP.DataManager:CancelLoadTable(TableType, self.DataManagerLoadIds[TableType])
  end
end

function ScenarioPlayerBase:CancelLoadTables()
  if self.DataManagerLoadIds then
    for tableType, LoadID in pairs(self.DataManagerLoadIds) do
      _SP.DataManager:CancelLoadTable(tableType, LoadID)
    end
  end
  self.DataManagerLoadIds = {}
end

function ScenarioPlayerBase:LoadInstanceConfig()
  local TableType = _SP.DataManager.DBConfig.TableType[self.GraphName .. "_InstanceConfig" .. self.MainCharacterGenderShortName]
  local LoadID = _SP.DataManager:LoadTable(TableType, self, self.OnLoadInstanceConfigCallBack)
  self:SetTableLoadID(TableType, LoadID)
end

function ScenarioPlayerBase:OnLoadInstanceConfigCallBack(TableType, bSuccess)
  self:UnRegisterTableLoadCallBack(TableType)
  if not self.GraphName then
    self:LogDetail("ScenarioPlayerBase:graphPath is nil", ScenarioPlayerBase.LogVerbosity.Error)
    return
  end
  self:LogDetail(string.format("ScenarioPlayerBase:OnLoadInstanceConfigCallBack %s, %s", TableType, tostring(bSuccess)))
  if bSuccess then
    self.TablesToUnload[TableType] = false
    self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.LoadInstanceConfigTable)
  else
    self:LogDetail("ScenarioPlayerBase:InstanceConfigTable is nil", ScenarioPlayerBase.LogVerbosity.Error)
    return
  end
  self.InstanceConfigTable = _SP.DataManager:GetTable(TableType)
  if self.InstanceConfigTable ~= nil and self.InstanceConfigTable[1] ~= nil then
    if nil ~= self.InstanceConfigTable[1].bTextFree then
      self.bTextFree = self.InstanceConfigTable[1].bTextFree
    end
    if nil ~= self.InstanceConfigTable[1].bSeekMusic then
      self.bSeekMusic = self.InstanceConfigTable[1].bSeekMusic
    end
    if nil ~= self.InstanceConfigTable[1].bEnterImmediately then
      self.bEnterImmediately = self.InstanceConfigTable[1].bEnterImmediately
    end
    if nil ~= self.InstanceConfigTable[1].bNotRePlay then
      self.bNotRePlay = self.InstanceConfigTable[1].bNotRePlay
    end
    if self.ScenarioSys and self.ScenarioSys.bGameplaySystemActiveBlack then
      if self.InstanceConfigTable[1].bLoadingBlockMusic and not self.bSetLoadingBlockMusic then
        self.ScenarioSys:SetLoadingBlockMusic(true)
        self.bSetLoadingBlockMusic = true
      end
      if self.InstanceConfigTable[1].bBlackScreenBlockMusic and not self.bSetBlackScreenBlockMusic then
        self.ScenarioSys:SetBlackScreenBlockMusic(true)
        self.bSetBlackScreenBlockMusic = true
      end
    end
  end
end

function ScenarioPlayerBase:LoadNodeTable()
  if not self.GraphName then
    self:LogDetail("ScenarioPlayerBase:graphPath is nil", ScenarioPlayerBase.LogVerbosity.Error)
    return
  end
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_NodeTable" .. self.MainCharacterGenderShortName]] = "NodeTable"
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_NodeContentTable" .. self.MainCharacterGenderShortName]] = "NodeContentTable"
  self.AsynLoadingTables[_SP.DataManager.DBConfig.TableType[self.GraphName .. "_Audio" .. self.MainCharacterGenderShortName]] = "NodeAudioTable"
  self:AddAsynLoadingTables()
  for TableType, TableContainer in pairs(self.AsynLoadingTables) do
    local LoadID = _SP.DataManager:LoadTable(TableType, self, self.OnLoadedTable)
    self:SetTableLoadID(TableType, LoadID)
  end
end

function ScenarioPlayerBase:OnLoadedTable(TableType, bSuccess)
  if self.bRecycled then
    return
  end
  local TableName = self.AsynLoadingTables[TableType]
  if nil == TableName then
    self:LogDetail("ScenarioPlayerBase:OnLoadedTable Multiple calls", ScenarioPlayerBase.LogVerbosity.Error)
    return
  end
  self:UnRegisterTableLoadCallBack(TableType)
  if self.Status == ScenarioPlayerBase.StatusEnum.UnLoadAssets then
    self:LogDetail("ScenarioPlayerBase:OnLoadedTable Marked UnLoaded, Discard!")
    return
  end
  self:LogDetail(string.format("ScenarioPlayerBase:OnLoadedTable %s, %s", TableType, tostring(bSuccess)))
  if bSuccess then
    self.TablesToUnload[TableType] = false
  end
  if nil ~= TableName then
    self[TableName] = _SP.DataManager:GetTable(TableType)
    self.AsynLoadingTables[TableType] = nil
  end
  if not next(self.AsynLoadingTables) then
    if self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      self.ScenarioSys.DPlayerManager:AddPendingLoadAllTables(self.ScenarioInstanceID)
    else
      self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.LoadNodeTable)
    end
  end
end

function ScenarioPlayerBase:GetSpeakerCount()
  return 0
end

function ScenarioPlayerBase:OnLoadAllTables()
  self:LogDetail("ScenarioPlayerBase:OnLoadAllTables")
  self:Initialize()
end

function ScenarioPlayerBase:UnloadTables()
  for tableType, bUnload in pairs(self.TablesToUnload) do
    _SP.DataManager:UnLoadTable(tableType)
  end
  self.TablesToUnload = {}
  self:CancelLoadTables()
end

function ScenarioPlayerBase:OverrideClapper()
  local bClapperTransformUpdate = false
  if self.PlayerParams then
    if self.PlayerParams.OverrideClapperPos then
      if self.ClapperPos and self.PlayerParams.OverrideClapperPos ~= self.ClapperPos then
        bClapperTransformUpdate = true
        self:LogDetail("ScenarioPlayerBase:OverrideClapper , ClapperPos:" .. tostring(self.PlayerParams.OverrideClapperPos))
      end
      self.ClapperPos = self.PlayerParams.OverrideClapperPos
    end
    if self.PlayerParams.OverrideClapperRot then
      if self.ClapperRot and self.PlayerParams.OverrideClapperRot ~= self.ClapperRot then
        bClapperTransformUpdate = true
        self:LogDetail("ScenarioPlayerBase:OverrideClapper , ClapperRot:" .. tostring(self.PlayerParams.OverrideClapperRot))
      end
      self.ClapperRot = self.PlayerParams.OverrideClapperRot
    end
  end
  if bClapperTransformUpdate then
    self:OnClapperTransformUpdate()
  end
end

function ScenarioPlayerBase:OnClapperTransformUpdate()
end

function ScenarioPlayerBase:PrepareAssets()
  self:LogDetail("ScenarioPlayerBase:PrepareAssets")
  if not self.bLuaAssetsPrepared then
    self:PrepareLuaAssets()
  else
    self:OnLuaAssetsPrepared()
  end
end

function ScenarioPlayerBase:PrepareLuaAssets()
  self:LogDetail("ScenarioPlayerBase:PrepareLuaAssets")
  self:SetStatus(ScenarioPlayerBase.StatusEnum.AssetsLoadingLua)
  self:InitMainCharacterGender()
  local bEnableLog = self:IsEnableScenarioFlowLog()
  self.ScenarioLuaAssetsFlow = ScenarioFlow.New(self.ScenarioInstanceID, "LuaAssets", bEnableLog)
  self.ScenarioLuaAssetsFlow:AddStep(self.LuaAssetsStep.LoadInstanceConfigTable, self, self.LoadInstanceConfig, {})
  self.ScenarioLuaAssetsFlow:AddStep(self.LuaAssetsStep.LoadNodeTable, self, self.LoadNodeTable, {
    self.LuaAssetsStep.LoadInstanceConfigTable
  })
  self.ScenarioLuaAssetsFlow:AddStep(self.LuaAssetsStep.InitWithTable, self, self.Initialize, {
    self.LuaAssetsStep.LoadNodeTable
  })
  self.ScenarioLuaAssetsFlow:AddStep(self.LuaAssetsStep.LoadDynamicUI, self, self.LoadDynamicUIs, {
    self.LuaAssetsStep.InitWithTable
  })
  self.ScenarioLuaAssetsFlow:AddStep(self.LuaAssetsStep.CreateDynamicUI, self, self.CreatedDynamicUserWidget, {
    self.LuaAssetsStep.LoadDynamicUI
  })
  self.ScenarioLuaAssetsFlow:AddStep(self.LuaAssetsStep.LoadDynamicUIImage, self, self.LoadDynamicImages, {
    self.LuaAssetsStep.InitWithTable
  })
  self.ScenarioLuaAssetsFlow:AddStep(self.LuaAssetsStep.PrepareLuaAssetsComplete, self, self.PrepareLuaAssetsComplete, {
    self.LuaAssetsStep.CreateDynamicUI,
    self.LuaAssetsStep.LoadDynamicUIImage
  })
  self.ScenarioLuaAssetsFlow:Run(self:IsRunLuaAssetsFlowImmediately())
end

function ScenarioPlayerBase:IsRunLuaAssetsFlowImmediately()
  return true
end

function ScenarioPlayerBase:IsEnableScenarioFlowLog()
  return false
end

function ScenarioPlayerBase:PrepareLuaAssetsComplete()
  self:ScenarioLuaAssetsFlowFinishStep(self.LuaAssetsStep.PrepareLuaAssetsComplete)
  self.ScenarioLuaAssetsFlow = nil
  self:OnLuaAssetsPrepared()
end

function ScenarioPlayerBase:ScenarioLuaAssetsFlowFinishStep(StepType)
  if self.ScenarioLuaAssetsFlow ~= nil then
    self.ScenarioLuaAssetsFlow:FinishStep(StepType)
  end
end

function ScenarioPlayerBase:PrepareCPPAssets()
  if self.ScenarioPrepareCPPPlayerFlow ~= nil and self.ScenarioPrepareCPPPlayerFlow:IsAllDone() == false then
    self:LogDetail("ScenarioPlayerBase:PrepareCPPAssets, Not fully execute yet")
    return
  end
  self:LogDetail("ScenarioPlayerBase:PrepareCPPAssets")
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  self:SetStatus(ScenarioPlayerBase.StatusEnum.AssetsLoadingCPP)
  ScenarioPlayerManager:PrepareAssets(self.ScenarioInstanceID)
  if self.bEnablePrepareProtect then
    self.PrepareTimeOut = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
    self.PrepareTimeOut:Bind(self, self.OnPrepareTimeOut)
    local TimeOut = PrepareTimeOut
    if _SP.IsEditor then
      TimeOut = PrepareTimeOut * 2
    end
    self.PrepareTimeOut:Start(false, TimeOut)
  end
  for _, p in ipairs(self.NodeContentProcessors) do
    p:PrepareCPPAssets(self)
  end
end

function ScenarioPlayerBase:OnPrepareTimeOut()
  self:LogDetail("ScenarioPlayerBase:OnPrepareTimeOut")
  self.PrepareTimeOut = nil
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  local TimeOutDesc = ScenarioPlayerManager:GetPrepareTimeOutDesc(self.ScenarioInstanceID)
  TimeOutDesc = TimeOutDesc or ""
  _SP.UIManager:ShowErrorPanel(string.format("%d Scenario load timeout \239\188\140%s", self.ScenarioInstanceID, TimeOutDesc), "")
  self.ScenarioSys:CPPCallBack_OnScenarioAssetsPrepared(self.ScenarioInstanceID)
end

function ScenarioPlayerBase:OnAssetsPrepared()
  self:LogDetail("ScenarioPlayerBase:OnAssetsPrepared")
  self:SetStatus(ScenarioPlayerBase.StatusEnum.AssetsPrepared)
end

function ScenarioPlayerBase:PrePlay()
end

function ScenarioPlayerBase:Play()
  if self.ScenarioSys then
    if self.bSetLoadingBlockMusic then
      self.ScenarioSys:SetLoadingBlockMusic(false)
      self.bSetLoadingBlockMusic = false
    end
    if self.bSetBlackScreenBlockMusic then
      self.ScenarioSys:SetBlackScreenBlockMusic(false)
      self.bSetBlackScreenBlockMusic = false
    end
  end
  if self.ComExecutor ~= nil then
    local StatusParams = {}
    StatusParams.ExecuteObject = self
    StatusParams.FinishCallBack = self.DoPlay
    self:SetStatus(ScenarioPlayerBase.StatusEnum.TransitionIn, StatusParams)
  else
    self:DoPlay()
  end
end

function ScenarioPlayerBase:DoPlay()
  self:LogDetail("ScenarioPlayerBase:Play")
  self:PrePlay()
  if self:ShouldOpenPanel() then
    self:OpenPanel()
  end
  self:PlayStartNode()
  self:PostPlay()
  if self.ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
    self:TrackDataReport_Scenario(true, self.ScenarioInstanceID, self.ScenarioType)
    self.bTrackStarted = true
  end
end

function ScenarioPlayerBase:PostPlay()
end

function ScenarioPlayerBase:PlayStartNode()
  self:SetStatus(ScenarioPlayerBase.StatusEnum.Playing)
  local startId = self:GetStartNode()
  self:SwitchDisableStateNormal()
  if startId then
    self:PlayNode(startId)
    self:SetClapperSpline()
  else
    self:LogDetail("Can not find StartNode", ScenarioPlayerBase.LogVerbosity.Warning, true)
  end
end

function ScenarioPlayerBase:SetClapperSpline()
  local Manager = self:GetScenarioPlayerManager()
  if not Manager or not Manager.SetClapperSpline then
    return
  end
  local Config = self.InstanceConfigTable and self.InstanceConfigTable[1]
  local SplineID = Config and Config.ClapperboardSplineID
  if not SplineID or SplineID <= 0 then
    return
  end
  Manager:SetClapperSpline(self.ScenarioInstanceID, SplineID)
end

function ScenarioPlayerBase:GetForbidSkip()
  local bForbidSkip = false
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bForbidSkip == true then
    bForbidSkip = true
  end
  return bForbidSkip
end

function ScenarioPlayerBase:OpenPanel()
  if not self.ScenarioUISys then
    self:LogDetail("OpenPanel:ScenarioUISys is nil ", ScenarioPlayerBase.LogVerbosity.Warning, false)
    return
  end
  local bForbidSkip = self:GetForbidSkip()
  _SP.Logger.LogWithGFrameNumber("ScenarioPlayerBase:OpenPanel ScenarioInstanceID=%s CurrentNode=%s ScenarioType=%s UIStyle=%s bDisableScenarioUI=%s bForbidSkip=%s bTextFree=%s", tostring(self.ScenarioInstanceID), tostring(self.CurrentNode), tostring(self.ScenarioType), tostring(self.CurrentUIStyle), tostring(self.bDisableScenarioUI), tostring(bForbidSkip), tostring(self.bTextFree))
  local bOpened = self.ScenarioUISys:ShowPanel(self.ScenarioType, true, not bForbidSkip, self.CurrentUIStyle, nil, self.ScenarioInstanceID)
  if bOpened then
    self.OnSkipBindId = self.ScenarioUISys:RegisterOnSkipCurScenarioEvent(self, self.OnSkip)
  end
end

function ScenarioPlayerBase:ClosePanel(bForce)
  _SP.Logger.LogWithGFrameNumber("ScenarioPlayerBase:ClosePanel ScenarioInstanceID=%s CurrentNode=%s bForce=%s", tostring(self.ScenarioInstanceID), tostring(self.CurrentNode), tostring(bForce))
  if not self.ScenarioUISys then
    self:LogDetail("ClosePanel:ScenarioUISys is nil ", ScenarioPlayerBase.LogVerbosity.Warning, false)
    return
  end
  if self.OnSkipBindId then
    self.ScenarioUISys:UnRegisterOnSkipCurScenarioEvent(self.OnSkipBindId)
  end
  self.ScenarioUISys:ShowPanel(self.ScenarioType, false, nil, self.CurrentUIStyle, bForce, self.ScenarioInstanceID)
end

function ScenarioPlayerBase:OnSkip()
end

function ScenarioPlayerBase:GetStartNode()
  for k, v in pairs(self.NodeTable) do
    if v.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.ScenarioStart then
      return k, v
    end
  end
end

function ScenarioPlayerBase:Pause(bInstantly)
  self:LogDetail(string.format("ScenarioPlayerBase:Pause ScenarioInstanceID: %d", self.ScenarioInstanceID))
  self:SetStatus(ScenarioPlayerBase.StatusEnum.Pause)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:Pause(self.ScenarioInstanceID, not not bInstantly)
  end
end

function ScenarioPlayerBase:SetPlayerPause(pause, pauseReason, bNotStopBackgroundMusic)
  self:ApplyPlayerPauseReason(pauseReason or ScenarioPlayerBase.PlayerPauseReason.Scenario, pause, bNotStopBackgroundMusic)
end

function ScenarioPlayerBase:CancelPlayerPauseReason(pauseReason)
  self:ApplyPlayerPauseReason(pauseReason or ScenarioPlayerBase.PlayerPauseReason.Application, false)
end

function ScenarioPlayerBase:ApplyPlayerPauseReason(pauseReason, bHold, bNotStopBackgroundMusic)
  if self.bPlayerPauseReleased then
    return
  end
  if bHold then
    if self.PlayerPauseReasons[pauseReason] then
      self:LogDetail(string.format("ScenarioPlayerBase:ApplyPlayerPauseReason: hold repeated. reason:%s", pauseReason))
      return
    end
    self.PlayerPauseReasons[pauseReason] = true
  else
    if not self.PlayerPauseReasons[pauseReason] then
      self:LogDetail(string.format("ScenarioPlayerBase:ApplyPlayerPauseReason: release ignored, reason not held:%s", pauseReason))
      return
    end
    self.PlayerPauseReasons[pauseReason] = nil
  end
  local bShouldPause = nil ~= next(self.PlayerPauseReasons)
  if bShouldPause == self.bPlayerPaused then
    return
  end
  self.bPlayerPaused = bShouldPause
  self:LogDetail(string.format("ScenarioPlayerBase:ApplyPlayerPauseReason: %s, ScenarioInstanceID: %d, reason:%s", tostring(bShouldPause), self.ScenarioInstanceID, pauseReason))
  if bShouldPause then
    if bNotStopBackgroundMusic then
      self:PlayAudioAt2D("PauseAudio", 120023)
    else
      self:PlayAudioAt2D("PauseAudio", 120001)
    end
    local TimeDilation = self.ScenarioModule:GetOtherSubModule("TimeDilation")
    if TimeDilation then
      self.PauseTimeDilationOwner = TimeDilation
      self.bGlobalPauseHeld = true
      self:LogDetail("ScenarioPlayerBase:ApplyPlayerPauseReason: TimeDilation.RequestGamePause")
      TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.Scenario)
    end
  else
    self:PlayAudioAt2D("ResumeAudio", 120002)
    if self.bGlobalPauseHeld then
      local TimeDilation = self.PauseTimeDilationOwner
      self.bGlobalPauseHeld = false
      self.PauseTimeDilationOwner = nil
      self:LogDetail("ScenarioPlayerBase:ApplyPlayerPauseReason: TimeDilation.CancelGamePause")
      TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.Scenario)
    end
  end
end

function ScenarioPlayerBase:ReleaseAllPlayerPauseReasons()
  if self.bPlayerPauseReleased then
    return
  end
  self.bPlayerPauseReleased = true
  self:UnRegisterProbeGIUpdateEvent()
  self:UnRegisterPlayerLITransitionEvent()
  self:UnRegisterSectionStreamingSourceWait()
  self.WaitProbeGIUpdatePause = false
  self.WaitPlayerLITransitionPause = false
  if self.ScenarioUISys and self.ScenarioUISys.CloseScenarioReview then
    self.ScenarioUISys:CloseScenarioReview(self)
  end
  local bWasPaused = self.bPlayerPaused
  self.PlayerPauseReasons = {}
  self.bPlayerPaused = false
  if self.bGlobalPauseHeld then
    local TimeDilation = self.PauseTimeDilationOwner
    self.bGlobalPauseHeld = false
    self.PauseTimeDilationOwner = nil
    self:LogDetail("ScenarioPlayerBase:ReleaseAllPlayerPauseReasons: TimeDilation.CancelGamePause")
    TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.Scenario)
  end
  if bWasPaused then
    self:PlayAudioAt2D("ResumeAudio", 120002)
  end
end

function ScenarioPlayerBase:IsPlaying()
  return self.Status == ScenarioPlayerBase.StatusEnum.Playing
end

function ScenarioPlayerBase:Resume(bInstantly)
  self:LogDetail(string.format("ScenarioPlayerBase:Resume ScenarioInstanceID: %d", self.ScenarioInstanceID))
  self:SetStatus(ScenarioPlayerBase.StatusEnum.Playing)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:Resume(self.ScenarioInstanceID, not not bInstantly)
    if self.bNeedResetOnResume then
      self.bNeedResetOnResume = false
      self:Reset()
    end
  end
end

function ScenarioPlayerBase:Reset()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:Reset(self.ScenarioInstanceID)
  end
end

function ScenarioPlayerBase:ExecutePlayNodeCallback(nodeId)
  if self.PlayNodeCallbacks and self.PlayNodeCallbacks[nodeId] and self.PlayNodeCallbacks[nodeId].Delegate then
    self.PlayNodeCallbacks[nodeId].Delegate:Broadcast()
    self:LogDetail(string.format("ScenarioPlayerBase:PlayNode Node %d Callback Broadcast", nodeId))
    for i = #self.PlayNodeCallbacks[nodeId].events, 1, -1 do
      if self.PlayNodeCallbacks[nodeId].events[i].IsAutoUnregister then
        self.PlayNodeCallbacks[nodeId].Delegate:UnRegister(self.PlayNodeCallbacks[nodeId].events[i].bindId)
        table.remove(self.PlayNodeCallbacks[nodeId].events, i)
      end
    end
    if 0 == #self.PlayNodeCallbacks[nodeId].events then
      self.PlayNodeCallbacks[nodeId] = {}
    end
  end
end

function ScenarioPlayerBase:IsVariableBranchFeatureEnabled()
  local Manager = self:GetScenarioPlayerManager()
  if not Manager or not Manager.IsVariableBranchFeatureEnabled then
    return true
  end
  return Manager:IsVariableBranchFeatureEnabled() == true
end

function ScenarioPlayerBase:IsAudioPlotGenderFilterFeatureEnabled()
  local Manager = self:GetScenarioPlayerManager()
  if not Manager or not Manager.IsAudioPlotGenderFilterFeatureEnabled then
    return true
  end
  return Manager:IsAudioPlotGenderFilterFeatureEnabled() == true
end

function ScenarioPlayerBase:IsVariableBranchControlNode(nodeId)
  local Node = nodeId and self.NodeTable and self.NodeTable[nodeId]
  if not Node then
    return false
  end
  local NodeContentType = _SP.DataManager.DataEnumTypeConfig.NodeContentType
  local NodeDriveType = _SP.DataManager.DataEnumTypeConfig.NodeDriveType
  return Node.NodeContentType == NodeContentType.VariableBranch and Node.NodeDriveType == NodeDriveType.Time
end

function ScenarioPlayerBase:GetScenarioTaskModule()
  if not self.TaskModule and self.ScenarioUISys and self.ScenarioUISys.ParentSubModule then
    self.TaskModule = self.ScenarioUISys.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  end
  return self.TaskModule
end

function ScenarioPlayerBase:GetTaskLocalVar(taskType, taskID, varID)
  local TaskModule = self:GetScenarioTaskModule()
  if not TaskModule or not TaskModule.GetTaskLocalVar then
    if not self.bLoggedMissingTaskLocalVar then
      self.bLoggedMissingTaskLocalVar = true
      self:LogDetail("ScenarioPlayerBase:GetTaskLocalVar is not provided yet", ScenarioPlayerBase.LogVerbosity.Warning, true)
    end
    return nil
  end
  return TaskModule:GetTaskLocalVar(taskType, taskID, varID)
end

function ScenarioPlayerBase:CompareVariableBranchValue(LeftValue, Relation, RightValue)
  if "=" == Relation then
    return LeftValue == RightValue
  elseif "!=" == Relation then
    return LeftValue ~= RightValue
  elseif ">" == Relation then
    return RightValue < LeftValue
  elseif ">=" == Relation then
    return RightValue <= LeftValue
  elseif "<" == Relation then
    return LeftValue < RightValue
  elseif "<=" == Relation then
    return LeftValue <= RightValue
  end
  return false
end

function ScenarioPlayerBase:ToVariableBranchNumber(Value)
  if type(Value) == "number" then
    return Value
  end
  if type(Value) == "string" then
    return tonumber(Value)
  end
  return nil
end

function ScenarioPlayerBase:IsVariableBranchConditionMatched(Node, bLog)
  if not Node then
    return false
  end
  local TaskType = tonumber(Node.VariableTaskType) or 0
  local TaskID = tonumber(Node.VariableTaskID) or 0
  local ReadVariableID = tonumber(Node.VariableReadVariableID) or 0
  local Relation = Node.VariableRelation
  if type(Relation) == "string" then
    Relation = Relation:match("^%s*(.-)%s*$")
  end
  if TaskType <= 0 or TaskID <= 0 or ReadVariableID <= 0 or nil == Relation or "" == Relation then
    if bLog then
      self:LogDetail(string.format("ScenarioPlayerBase:IsVariableBranchConditionMatched invalid condition, node=%s", tostring(Node.ID)), ScenarioPlayerBase.LogVerbosity.Warning, true)
    end
    return false
  end
  local LeftValue = self:ToVariableBranchNumber(self:GetTaskLocalVar(TaskType, TaskID, ReadVariableID))
  if nil == LeftValue then
    if bLog then
      self:LogDetail(string.format("ScenarioPlayerBase:IsVariableBranchConditionMatched read variable failed, node=%s taskType=%s task=%s var=%s", tostring(Node.ID), tostring(TaskType), tostring(TaskID), tostring(ReadVariableID)), ScenarioPlayerBase.LogVerbosity.Warning, true)
    end
    return false
  end
  local CompareVariableID = tonumber(Node.VariableCompareVariableID) or 0
  local RightValue
  if CompareVariableID > 0 then
    RightValue = self:ToVariableBranchNumber(self:GetTaskLocalVar(TaskType, TaskID, CompareVariableID))
  else
    RightValue = self:ToVariableBranchNumber(Node.VariableTargetValue)
  end
  if nil == RightValue then
    if bLog then
      self:LogDetail(string.format("ScenarioPlayerBase:IsVariableBranchConditionMatched compare value failed, node=%s", tostring(Node.ID)), ScenarioPlayerBase.LogVerbosity.Warning, true)
    end
    return false
  end
  if not self:CompareVariableBranchValue(LeftValue, Relation, RightValue) then
    return false
  end
  if bLog then
    self:LogDetail(string.format("ScenarioPlayerBase:IsVariableBranchConditionMatched node=%s %s %s %s", tostring(Node.ID), tostring(LeftValue), tostring(Relation), tostring(RightValue)))
  end
  return true
end

function ScenarioPlayerBase:ResolveVariableBranchNode(nodeId, bApply)
  local ControlNode = nodeId and self.NodeTable and self.NodeTable[nodeId]
  if not ControlNode or not self:IsVariableBranchFeatureEnabled() then
    return nil
  end
  local FallbackNodeId
  local NextNodes = ControlNode.NextNodes
  local DriveType = _SP.DataManager.DataEnumTypeConfig.NodeDriveType
  if NextNodes then
    for i = 1, #NextNodes do
      local NextNodeId = NextNodes[i]
      local NextNode = self.NodeTable[NextNodeId]
      if NextNode and NextNode.NodeDriveType == DriveType.VariableBranch then
        if self:IsVariableBranchConditionMatched(NextNode, bApply) then
          local TargetNodeId = NextNode.NextNodes and NextNode.NextNodes[1]
          if TargetNodeId and self.NodeTable[TargetNodeId] then
            return TargetNodeId
          end
        end
      elseif NextNode and not FallbackNodeId then
        FallbackNodeId = NextNodeId
      end
    end
  end
  if FallbackNodeId and bApply then
    self:LogDetail(string.format("ScenarioPlayerBase:ResolveVariableBranchNode no condition matched, use fallback %s from %s", tostring(FallbackNodeId), tostring(nodeId)), ScenarioPlayerBase.LogVerbosity.Warning)
  end
  return FallbackNodeId
end

function ScenarioPlayerBase:IsSectionStreamingSourceNode(NodeContent)
  if not NodeContent then
    return false
  end
  local Location = NodeContent.StreamingSourceLocation
  local Radius = NodeContent.StreamingSourceRadius
  if not (Location and Radius) or Radius <= 0 then
    return false
  end
  return 0 ~= (Location.x or 0) or 0 ~= (Location.y or 0) or 0 ~= (Location.z or 0)
end

function ScenarioPlayerBase:GetSectionStreamingSourceParams(NodeContent)
  if not self:IsSectionStreamingSourceNode(NodeContent) then
    return nil
  end
  return NodeContent.StreamingSourceLocation, NodeContent.StreamingSourceRadius
end

function ScenarioPlayerBase:GetSectionStreamingSourceNextNodes(NodeID, NodeTable)
  if NodeTable and NodeTable.NextNodes and #NodeTable.NextNodes > 0 then
    return NodeTable.NextNodes
  end
  return nil
end

function ScenarioPlayerBase:CheckSectionStreamingSource(nodeId, bNotStopBackgroundMusic)
  local NodeTable = self.NodeTable and self.NodeTable[nodeId]
  if not NodeTable then
    return
  end
  if not self.NodeContentTable then
    return
  end
  local NodeContent = self.NodeContentTable[NodeTable.NodeContent]
  if not NodeContent then
    return
  end
  if not self.SectionStreamingSource then
    self.SectionStreamingSource = {}
  end
  local CheckLength = 3
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager and next(self.SectionStreamingSource) ~= nil and self:IsSectionStreamingSourceNode(NodeContent) then
    local ToRemove
    for k, _ in pairs(self.SectionStreamingSource) do
      self.AddSectionStreamingSourceVisited = {}
      if not self:IsValidRangeSectionStreamingSource(nodeId, k, CheckLength) then
        ScenarioPlayerManager:DestroyScenarioSectionStreamingSource(self.ScenarioInstanceID, k)
        ToRemove = ToRemove or {}
        table.insert(ToRemove, k)
        if self.SectionStreamingSourceState then
          self.SectionStreamingSourceState[k] = nil
        end
      end
    end
    if ToRemove then
      for _, v in ipairs(ToRemove) do
        self.SectionStreamingSource[v] = nil
      end
    end
  end
  self:AddSectionStreamingSource(nodeId, NodeTable, CheckLength - 1)
  if self.WaitSectionStreamingSourceNodeID and self.WaitSectionStreamingSourceNodeID ~= nodeId then
    self:CloseSectionStreamingSourceWait()
  end
  if self:IsSectionStreamingSourceNode(NodeContent) and self.SectionStreamingSourceState and self.SectionStreamingSourceState[nodeId] == false then
    self:OnWaitSectionStreamingSource(nodeId, bNotStopBackgroundMusic)
  end
end

function ScenarioPlayerBase:IsValidRangeSectionStreamingSource(curNodeID, targetNodeID, CheckLength)
  self.AddSectionStreamingSourceVisited[curNodeID] = true
  if curNodeID == targetNodeID then
    return true
  end
  if CheckLength <= 0 then
    return false
  end
  local NodeTable = self.NodeTable[curNodeID]
  if not NodeTable then
    return false
  end
  local NextNodes = self:GetSectionStreamingSourceNextNodes(curNodeID, NodeTable)
  if not NextNodes or #NextNodes < 1 then
    return false
  end
  CheckLength = CheckLength - 1
  for i = 1, #NextNodes do
    local nodeID = NextNodes[i]
    if CheckLength >= 0 and not self.AddSectionStreamingSourceVisited[nodeID] and self:IsValidRangeSectionStreamingSource(nodeID, targetNodeID, CheckLength) then
      return true
    end
  end
  return false
end

function ScenarioPlayerBase:AddSectionStreamingSource(NodeID, NodeTable, CheckLength)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager or not NodeTable then
    return
  end
  local NextNodes = self:GetSectionStreamingSourceNextNodes(NodeID, NodeTable)
  if not NextNodes or #NextNodes < 1 then
    return
  end
  CheckLength = CheckLength - 1
  for i = 1, #NextNodes do
    local targetNodeID = NextNodes[i]
    local targetNodeTable = self.NodeTable[targetNodeID]
    local targetNodeContent = targetNodeTable and self.NodeContentTable[targetNodeTable.NodeContent]
    if targetNodeContent and not self.SectionStreamingSource[targetNodeID] and self:IsSectionStreamingSourceNode(targetNodeContent) then
      local Location, Radius = self:GetSectionStreamingSourceParams(targetNodeContent)
      if Location and Radius then
        if not self.SectionStreamingSourceState then
          self.SectionStreamingSourceState = {}
        end
        self.SectionStreamingSourceState[targetNodeID] = false
        self:LogDetail(string.format("ScenarioPlayerBase:AddSectionStreamingSource ScenarioInstanceID:%s NodeID:%s Location:(%s,%s,%s) Radius:%s", tostring(self.ScenarioInstanceID), tostring(targetNodeID), tostring(Location.x), tostring(Location.y), tostring(Location.z), tostring(Radius)))
        ScenarioPlayerManager:CreateScenarioSectionStreamingSource(self.ScenarioInstanceID, targetNodeID, _SP.TypeConversion.toUEVector(Location), Radius)
        self.SectionStreamingSource[targetNodeID] = true
      end
    end
    if CheckLength > 0 and targetNodeTable then
      self:AddSectionStreamingSource(targetNodeID, targetNodeTable, CheckLength)
    end
  end
end

function ScenarioPlayerBase:PlayNode(nodeId)
  if self:IsVariableBranchControlNode(nodeId) then
    local ResolvedNodeId = self:ResolveVariableBranchNode(nodeId, true)
    if not ResolvedNodeId or ResolvedNodeId == nodeId then
      self:LogDetail("ScenarioPlayerBase:PlayNode variable branch has no matched target, node:" .. tostring(nodeId), ScenarioPlayerBase.LogVerbosity.Warning, true)
      return false
    end
    self:LogDetail(string.format("ScenarioPlayerBase:PlayNode resolve variable branch %s -> %s", tostring(nodeId), tostring(ResolvedNodeId)))
    return self:PlayNode(ResolvedNodeId)
  end
  if not self.NodeTable[nodeId] then
    self:LogDetail("can not find node:" .. nodeId, ScenarioPlayerBase.LogVerbosity.Warning, true)
    return false
  end
  self:AddNodeToHistory(nodeId, false)
  self:ExecutePlayNodeCallback(nodeId)
  self.CurrentNode = nodeId
  self:CloseDynamicUI(nodeId)
  self:OpenDynamicUI(nodeId)
  self:PreCurrentNodeStart()
  if self.NodeTable[nodeId].NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.SequenceStart then
    self:PlayNodeSequenceStart(nodeId)
  elseif self.NodeTable[nodeId].NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.ScenarioEnd then
    self:PlayNodeScenarioEnd(nodeId)
  elseif self.NodeTable[nodeId].NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.Normal then
    self:PlayNodeNormal(nodeId)
  elseif self.NodeTable[nodeId].NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose then
    self:PlayNodePlayerChoose(nodeId)
  end
  for _, p in ipairs(self.NodeContentProcessors) do
    p:ProcessNode(nodeId)
  end
end

function ScenarioPlayerBase:RegisterNodeContentProcessors()
end

function ScenarioPlayerBase:FormatDelayTime(DelayTime)
  if not DelayTime then
    return 0
  end
  if DelayTime > 0 then
    return math.floor(DelayTime * 1000 + 0.5) / 1000
  else
    return 0
  end
end

function ScenarioPlayerBase:CloseDynamicUI(nodeId)
  local NodeContentID = self.NodeTable[nodeId].NodeContent
  if NodeContentID then
    local NodeContent = self.NodeContentTable[NodeContentID]
    if NodeContent and NodeContent.UICloseIDs then
      if NodeContent.UICloseDelayTimes then
        if #NodeContent.UICloseDelayTimes ~= #NodeContent.UICloseIDs then
          self:LogDetail("UICloseDelayTimes length not equal to UICloseIDs length", ScenarioPlayerBase.LogVerbosity.Warning, true)
          return
        end
        for Index, DelayTime in ipairs(NodeContent.UICloseDelayTimes) do
          local targetUICloseID = NodeContent.UICloseIDs[Index]
          DelayTime = self:FormatDelayTime(DelayTime)
          if DelayTime > 0 then
            local DelayTimer = _SP.DeclarationUtil.LuaTimerEvent()
            DelayTimer:Bind(self, self.OnDelayCloseUITimerEnd, DelayTimer)
            DelayTimer:Start(false, DelayTime)
            if not self.DelayCloseUITimers then
              self.DelayCloseUITimers = {}
            end
            self.DelayCloseUITimers[DelayTimer] = targetUICloseID
          else
            self:DoCloseOneDynamicUI(targetUICloseID)
          end
        end
      else
        for _, UICloseID in ipairs(NodeContent.UICloseIDs) do
          self:DoCloseOneDynamicUI(UICloseID)
        end
      end
    end
  end
end

function ScenarioPlayerBase:OnDelayCloseUITimerEnd(DelayTimer)
  local UICloseID = self.DelayCloseUITimers[DelayTimer]
  self.DelayCloseUITimers[DelayTimer] = nil
  self:DoCloseOneDynamicUI(UICloseID)
end

function ScenarioPlayerBase:DoCloseOneDynamicUI(UICloseID)
  if not UICloseID then
    return
  end
  local ControllerID = self.UIOpenIDToControllerID and self.UIOpenIDToControllerID[UICloseID]
  if ControllerID then
    self.ScenarioSys.DynamicUIManager:CloseDynamicWidget(ControllerID)
  else
    self:LogDetail("Can not find ControllerID for UICloseID:" .. UICloseID, ScenarioPlayerBase.LogVerbosity.Warning, true)
  end
end

function ScenarioPlayerBase:GetOptionNodeInfos(NodeId)
  local OptionNodeIDs = {}
  local OptionNodeTextIDs = {}
  local NodeTab = self.NodeTable[NodeId]
  if not NodeTab then
    return OptionNodeIDs, OptionNodeTextIDs
  end
  local nextNodes = NodeTab.NextNodes
  local nodeContentType = NodeTab.NodeContentType
  local nextNodesCount = nextNodes and #nextNodes or 0
  if nextNodesCount < 1 or nodeContentType ~= _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose then
    return OptionNodeIDs, OptionNodeTextIDs
  end
  for i = 1, nextNodesCount do
    local tempNextNodeID = nextNodes[i]
    local node = self.NodeTable[tempNextNodeID]
    if node then
      table.insert(OptionNodeIDs, tempNextNodeID)
      if node.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.PlayerChoose then
        local NodeContent = self.NodeContentTable[node.NodeContent]
        if NodeContent and NodeContent.TextID and NodeContent.TextID > 0 and self.TextTable and self.TextTable[NodeContent.TextID] then
          table.insert(OptionNodeTextIDs, self.TextTable[NodeContent.TextID].Text)
        else
          table.insert(OptionNodeTextIDs, 0)
        end
      else
        table.insert(OptionNodeTextIDs, 0)
      end
    end
  end
  return OptionNodeIDs, OptionNodeTextIDs
end

function ScenarioPlayerBase:PreProcessDynamicUIParam(NodeId, UIOpenID, UIWidget, Param, DelayTime)
  if UIWidget == TimeLimitedOptionUIID then
    local NodeTab = self.NodeTable[NodeId]
    if not NodeTab then
      return Param, DelayTime, true
    end
    local nextNodes = NodeTab.NextNodes
    local nodeContentType = NodeTab.NodeContentType
    local nextNodesCount = nextNodes and #nextNodes or 0
    if nodeContentType ~= _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose then
      self:LogDetail("not PlayerChoose node cannot show TimeLimitedOptionUI", ScenarioPlayerBase.LogVerbosity.Warning, true)
      return Param, DelayTime, true
    end
    if nextNodesCount < 2 or nextNodesCount > 5 then
      self:LogDetail("node show TimeLimitedOptionUI,nextNodes count must be 2~5", ScenarioPlayerBase.LogVerbosity.Warning, true)
      return Param, DelayTime, true
    end
    local newParam = {}
    if Param then
      for k, v in pairs(json.decode(Param)) do
        newParam[k] = v
      end
    end
    local OptionNodes = {}
    local OptionSlotIndex = 0
    for i = 1, nextNodesCount do
      local node = self.NodeTable[nextNodes[i]]
      if node then
        if node.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.PlayerChoose then
          local NodeContent = self.NodeContentTable[node.NodeContent]
          if NodeContent and NodeContent.TextID and NodeContent.TextID > 0 and self.TextTable and self.TextTable[NodeContent.TextID] then
            OptionSlotIndex = OptionSlotIndex + 1
            local OptionSlot = TimeLimitedOptionSlotKeys[OptionSlotIndex]
            if OptionSlot then
              newParam[OptionSlot.Index] = i
              newParam[OptionSlot.TextID] = self.TextTable[NodeContent.TextID].Text
              OptionNodes[i] = nextNodes[i]
            end
          end
        elseif not newParam.TimeOutNodeIndex then
          newParam.TimeOutNodeIndex = i
          OptionNodes[i] = nextNodes[i]
        end
      end
    end
    local bOptionParamValid = newParam.LeftNodeIndex ~= nil and newParam.TimeOutNodeIndex ~= nil
    if OptionSlotIndex >= 2 then
      bOptionParamValid = bOptionParamValid and nil ~= newParam.RightNodeIndex
    end
    if OptionSlotIndex >= 3 then
      bOptionParamValid = bOptionParamValid and nil ~= newParam.LeftDownNodeIndex
    end
    if OptionSlotIndex >= 4 then
      bOptionParamValid = bOptionParamValid and nil ~= newParam.RightDownNodeIndex
    end
    if bOptionParamValid then
      self.IsInOption = true
      newParam.Player = self
      newParam.OnPlayerChoose = self.OnPlayerChoose
      self.OptionNodes = OptionNodes
      self.ShowCommonQTEOption = true
      self.ShowCommonQTEOptionUIOpenID = UIOpenID
      if self.ScenarioUISys and self.ScenarioUISys.SimulateTest then
        return newParam, 0, true
      end
      return newParam, 0, false
    else
      self:LogDetail("node show TimeLimitedOptionUI,nextNodes config error", ScenarioPlayerBase.LogVerbosity.Warning, true)
      return Param, DelayTime, true
    end
  elseif CScenarioCommonQTEOptionUIIDs[UIWidget] then
    local NodeTab = self.NodeTable[NodeId]
    if not NodeTab then
      return Param, DelayTime, true
    end
    local nextNodes = NodeTab.NextNodes
    local nodeContentType = NodeTab.NodeContentType
    local nextNodesCount = nextNodes and #nextNodes or 0
    if nodeContentType ~= _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose then
      self:LogDetail("not PlayerChoose node cannot show CScenarioCommonQTEOptionUIIDs", ScenarioPlayerBase.LogVerbosity.Warning, true)
      return Param, DelayTime, true
    end
    if nextNodesCount < 1 then
      self:LogDetail("nextNodesCount < 1 cannot show CScenarioCommonQTEOptionUIIDs", ScenarioPlayerBase.LogVerbosity.Warning, true)
      return Param, DelayTime, true
    end
    local newParam = {}
    if Param then
      for k, v in pairs(json.decode(Param)) do
        newParam[k] = v
      end
    end
    local OptionNodeIDs, _ = self:GetOptionNodeInfos(NodeId)
    if #OptionNodeIDs < 1 then
      self:LogDetail("node show CScenarioCommonQTEOptionUIIDs,nextNodes config error", ScenarioPlayerBase.LogVerbosity.Warning, true)
      return Param, DelayTime, true
    end
    self.IsInOption = true
    newParam.Player = self
    self.OptionNodes = OptionNodeIDs
    self.ShowCommonQTEOption = true
    self.ShowCommonQTEOptionUIOpenID = UIOpenID
    if self.ScenarioUISys and self.ScenarioUISys.SimulateTest then
      return newParam, 0, true
    end
    return newParam, 0, false
  elseif UIWidget == ScenarioPOVUIID then
    return Param, DelayTime, true
  end
  return Param, DelayTime, false
end

function ScenarioPlayerBase:OpenDynamicUI(nodeId)
  local NodeContentID = self.NodeTable[nodeId].NodeContent
  if NodeContentID then
    local NodeContent = self.NodeContentTable[NodeContentID]
    if NodeContent and NodeContent.UIOpenIDs then
      if NodeContent.UIOpenDelayTimes then
        if #NodeContent.UIOpenDelayTimes ~= #NodeContent.UIOpenIDs then
          self:LogDetail("UIOpenDelayTimes length not equal to UIOpenIDs length", ScenarioPlayerBase.LogVerbosity.Warning, true)
          return
        end
        for Index, DelayTime in ipairs(NodeContent.UIOpenDelayTimes) do
          local targetUIOpenID = NodeContent.UIOpenIDs[Index]
          local UIWidget = NodeContent.UIWidgets and NodeContent.UIWidgets[Index] or 0
          local UIParam = NodeContent.UIParams and NodeContent.UIParams[Index] or nil
          local targetParam, delayTime, ignore = self:PreProcessDynamicUIParam(nodeId, targetUIOpenID, UIWidget, UIParam, self:FormatDelayTime(DelayTime))
          if not ignore then
            if delayTime > 0 then
              local DelayTimer = _SP.DeclarationUtil.LuaTimerEvent()
              DelayTimer:Bind(self, self.OnDelayOpenUITimerEnd, DelayTimer)
              DelayTimer:Start(false, delayTime)
              local paramTab = self:GetParamTable()
              paramTab.UIOpenID = targetUIOpenID
              paramTab.Param = targetParam
              self.DelayOpenUITimers[DelayTimer] = paramTab
            else
              self:DoOpenOneDynamicUI(targetUIOpenID, targetParam)
            end
          end
        end
      else
        for Index, UIOpenID in ipairs(NodeContent.UIOpenIDs) do
          local UIWidget = NodeContent.UIWidgets and NodeContent.UIWidgets[Index] or 0
          local UIParam = NodeContent.UIParams and NodeContent.UIParams[Index] or nil
          local targetParam, _, ignore = self:PreProcessDynamicUIParam(nodeId, UIOpenID, UIWidget, UIParam, 0)
          if not ignore then
            self:DoOpenOneDynamicUI(UIOpenID, targetParam)
          end
        end
      end
    end
    self:TryOpenPOVUI(nodeId)
  end
end

function ScenarioPlayerBase:TryOpenPOVUI(nodeId)
  local NodeTab = self.NodeTable[nodeId]
  if not NodeTab then
    return
  end
  local nextNodes = NodeTab.NextNodes
  if not self.ScenarioPOVInfo or not self.ScenarioPOVInfo[nodeId] then
    local nodeContentType = NodeTab.NodeContentType
    local NodeContent = self.NodeContentTable[NodeTab.NodeContent]
    if not NodeContent or nodeContentType ~= _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose then
      return
    end
    if #nextNodes > 0 and NodeContent.UIWidgets and #NodeContent.UIWidgets > 0 and NodeContent.UIParams then
      local Info
      for i = 1, #NodeContent.UIWidgets do
        local UIWidget = NodeContent.UIWidgets[i]
        if UIWidget == ScenarioPOVUIID and NodeContent.UIParams[i] then
          local UIParam = json.decode(NodeContent.UIParams[i])
          local targetNodeID = UIParam and tonumber(UIParam.NodeID)
          local targetNodeIDIndex = -1
          for index = 1, #nextNodes do
            if nextNodes[index] == targetNodeID then
              targetNodeIDIndex = index
              break
            end
          end
          if targetNodeIDIndex > 0 then
            if not Info then
              Info = {}
              Info.UIParams = {}
              Info.SelectedIndex = {}
              Info.OptionNodes = {}
            end
            table.insert(Info.UIParams, UIParam)
            table.insert(Info.SelectedIndex, targetNodeIDIndex)
            Info.OptionNodes[targetNodeIDIndex] = targetNodeID
          else
            self:LogDetail("ScenarioPlayerBase:TryOpenPOVUI: not find POV targetNode.", ScenarioPlayerBase.LogVerbosity.Warning, true)
          end
        end
      end
      if Info then
        if not self.ScenarioPOVInfo then
          self.ScenarioPOVInfo = {}
        end
        self.ScenarioPOVInfo[nodeId] = Info
      end
    end
  end
  local Info = self.ScenarioPOVInfo and self.ScenarioPOVInfo[nodeId]
  if Info and self.ScenarioPOVUIOpenID then
    local allSelected = true
    for _, v in pairs(Info.OptionNodes) do
      allSelected = allSelected and (self.OptionRecord and self.OptionRecord[v] or false)
    end
    if allSelected and #nextNodes > #Info.SelectedIndex then
      return
    end
    self.IsInOption = true
    for k, v in pairs(Info.OptionNodes) do
      if not self.OptionNodes then
        self.OptionNodes = self:GetParamTable()
      end
      self.OptionNodes[k] = v
    end
    self.ShowScenarioPOVOption = true
    self:DoOpenOneDynamicUI(self.ScenarioPOVUIOpenID, {
      self.ScenarioInstanceID,
      Info,
      self.OptionRecord,
      self,
      self.OnPlayerChoose
    })
  end
end

function ScenarioPlayerBase:OnDelayOpenUITimerEnd(DelayTimer)
  local target = self.DelayOpenUITimers[DelayTimer]
  self:DoOpenOneDynamicUI(target.UIOpenID, target.Param)
  self.DelayOpenUITimers[DelayTimer] = self:RecycleParamTable(target)
end

function ScenarioPlayerBase:DoOpenOneDynamicUI(UIOpenID, Param)
  if not UIOpenID then
    return
  end
  local ControllerID = self.UIOpenIDToControllerID and self.UIOpenIDToControllerID[UIOpenID]
  if ControllerID then
    self.ScenarioSys.DynamicUIManager:OpenDynamicWidget(ControllerID, Param, self.ScenarioInstanceID)
  else
    self:LogDetail("Can not find ControllerID for UIOpenID:" .. UIOpenID, ScenarioPlayerBase.LogVerbosity.Warning, true)
  end
end

function ScenarioPlayerBase:PlayNodeSequenceStart(nodeId)
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:Play(self.ScenarioInstanceID)
    self:SetStatus(ScenarioPlayerBase.StatusEnum.Playing)
  end
  if self.NodeTable[nodeId] then
    local NodeContentID = self.NodeTable[nodeId].NodeContent
    if NodeContentID then
      local NodeContent = self.NodeContentTable[NodeContentID]
      local NodeAudioData = NodeContent and self:GetNodeAudioData(NodeContent)
      self:PlayAudioAt2DData(NodeAudioData, nodeId, true)
    end
  end
  self:OnCurrentNodeEnd()
end

function ScenarioPlayerBase:PlayAudioAt2DData(NodeAudioData, LoopNodeID, bPlaySequenceStartAudio)
  local AudioAt2DIDs = NodeAudioData and NodeAudioData.AudioAt2DIDs
  if not AudioAt2DIDs or 0 == #AudioAt2DIDs then
    return
  end
  local AudioAt2DDelayTimes = NodeAudioData.AudioAt2DDelayTimes
  local bAudioAt2DNotInterrupt = NodeAudioData.bAudioAt2DNotInterrupt
  local AudioAt2DIDAtSpeakerIDs = NodeAudioData.AudioAt2DIDAtSpeakerIDs
  local AudioAt2DIDSockets = NodeAudioData.AudioAt2DIDSockets
  local AudioAt2DIDLoopTimes = NodeAudioData.AudioAt2DIDLoopTimes
  local bPlayedSequenceStartAudio = false
  for i = 1, #AudioAt2DIDs do
    if AudioAt2DIDs[i] > 0 then
      if bPlaySequenceStartAudio and not bPlayedSequenceStartAudio then
        self:OnFirstSequenceStartAudio()
        bPlayedSequenceStartAudio = true
      end
      local DelayTime = AudioAt2DDelayTimes and self:FormatDelayTime(AudioAt2DDelayTimes[i]) or 0
      local bNotInterrupt = bAudioAt2DNotInterrupt and true == bAudioAt2DNotInterrupt[i] or false
      local SpeakerID = AudioAt2DIDAtSpeakerIDs and AudioAt2DIDAtSpeakerIDs[i] or 0
      local SpeakerSocket = AudioAt2DIDSockets and AudioAt2DIDSockets[i] or ""
      local LoopTime = AudioAt2DIDLoopTimes and AudioAt2DIDLoopTimes[i] or 0
      local LoopKey = tostring(LoopNodeID) .. ":" .. tostring(i)
      if DelayTime <= 0 then
        self:OnPlayAudioAt2DInternal(AudioAt2DIDs[i], bNotInterrupt, SpeakerID, SpeakerSocket, LoopTime, LoopKey)
      else
        local DelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent).New()
        DelayTimer:Bind(self, self.OnDelayPlayAudioAt2DTimerEnd, DelayTimer)
        DelayTimer:Start(false, DelayTime)
        self.DelayAudioAt2DTimers[DelayTimer] = {
          AudioID = AudioAt2DIDs[i],
          bNotInterrupt = bNotInterrupt,
          SpeakerID = SpeakerID,
          SpeakerSocket = SpeakerSocket,
          LoopTime = LoopTime,
          LoopKey = LoopKey
        }
      end
    end
  end
end

function ScenarioPlayerBase:OnFirstSequenceStartAudio()
end

function ScenarioPlayerBase:OnDelayPlayAudioAt2DTimerEnd(Timer)
  local AudioInfo = self.DelayAudioAt2DTimers[Timer]
  self.DelayAudioAt2DTimers[Timer] = nil
  if AudioInfo then
    self:OnPlayAudioAt2DInternal(AudioInfo.AudioID, AudioInfo.bNotInterrupt, AudioInfo.SpeakerID, AudioInfo.SpeakerSocket, AudioInfo.LoopTime, AudioInfo.LoopKey)
  end
end

function ScenarioPlayerBase:OnPlayAudioAt2DInternal(AudioID, bNotInterrupt, SpeakerID, SpeakerSocket, LoopTime, LoopKey)
  if not self:TryRegisterAudioAt2DLoop(AudioID, bNotInterrupt, SpeakerID, SpeakerSocket, LoopTime, LoopKey) then
    return
  end
  if self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B then
    self:SendAudioInfo(AudioID)
  end
  self:PlayAudioAt2DOnce(AudioID, bNotInterrupt, SpeakerID, SpeakerSocket, LoopTime, LoopKey)
end

function ScenarioPlayerBase:PlayAudioAt2DOnce(AudioID, bNotInterrupt, SpeakerID, SpeakerSocket, LoopTime, LoopKey)
  local AudioType = "AudioAt2DID"
  local PlayID
  if nil ~= SpeakerID and SpeakerID > 0 and 4294967295 ~= SpeakerID then
    PlayID = self:PlayAudioAt3DWithActor(AudioType, AudioID, SpeakerID, SpeakerSocket, bNotInterrupt, LoopTime)
  else
    PlayID = self:PlayAudioAt2D(AudioType, AudioID, bNotInterrupt, LoopTime)
  end
  self:OnAudioAt2DLoopPlayStarted(LoopKey, PlayID, SpeakerID)
  return PlayID
end

function ScenarioPlayerBase:TryRegisterAudioAt2DLoop(AudioID, bNotInterrupt, SpeakerID, SpeakerSocket, LoopTime, LoopKey)
  return true
end

function ScenarioPlayerBase:OnAudioAt2DLoopPlayStarted(LoopKey, PlayID, SpeakerID)
end

function ScenarioPlayerBase:PlayAudioAt3DWithActor(AudioType, AudioID, SpeakerID, SpeakerSocket, bNotInterrupt, LoopTime)
  if not AudioID then
    self:LogDetail("ScenarioPlayerBase--Audio:PlayAudioAt3DWithActor: AudioID is nil", ScenarioPlayerBase.LogVerbosity.Warning)
    return 0
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    local PlayId = ScenarioPlayerManager:PlayAudio2dAtActor(self.ScenarioInstanceID, AudioID, SpeakerID, SpeakerSocket)
    local AudioIDList = self:GetAudioIDs("AudioAt3DWithActor")
    if IsValidPlayingID(PlayId) and self:NeedCacheAudioIDList(bNotInterrupt, LoopTime) then
      table.insert(AudioIDList, {PlayId = PlayId, SpeakerID = SpeakerID})
    end
    return PlayId
  end
  return 0
end

function ScenarioPlayerBase:PlayAudioAtActor(AudioType, AudioID, ActorType, ActorID, bDialogue)
  if not AudioID then
    self:LogDetail("ScenarioPlayerBase--Audio:PlayAudioAtActor: AudioID is nil", ScenarioPlayerBase.LogVerbosity.Warning)
    return 0
  end
  local AudioIDList = self:GetAudioIDs(AudioType)
  local PlayId = _SP.AudioUtil.PlayAudioByActorIDSync(AudioID, ActorType, ActorID, bDialogue)
  self:LogDetail(string.format("ScenarioPlayerBase--Audio:PlayAudioAtActor: Type: %s, AudioId: %s, PlayId: %s", AudioType, AudioID, PlayId))
  if IsValidPlayingID(PlayId) then
    table.insert(AudioIDList, {PlayId = PlayId})
  end
  return PlayId
end

function ScenarioPlayerBase:PlayNodeScenarioEnd(nodeId)
  if self.ScenarioSys and self.ScenarioSys:TryStartBlackFadeOut(self) then
    return
  end
  self:Exit()
end

function ScenarioPlayerBase:PlayNodeNormal(nodeId)
  local NodeContent = self.NodeContentTable[self.NodeTable[nodeId].NodeContent]
  if NodeContent then
    if self.ExceptionNodeContentNodeIDTab then
      for k, _ in pairs(self.ExceptionNodeContentNodeIDTab) do
        self.ExceptionNodeContentNodeIDTab[k] = nil
      end
    end
    self:PlayNormalNode(NodeContent)
  else
    if not self.ExceptionNodeContentNodeIDTab then
      self.ExceptionNodeContentNodeIDTab = {}
    end
    if not self.ExceptionNodeContentNodeIDTab[nodeId] then
      self:LogDetail("ScenarioPlayerBase:PlayNodeNormal First Error, NodeContent is nil,nodeId is " .. tostring(nodeId) .. ",status is " .. tostring(self.Status), ScenarioPlayerBase.LogVerbosity.Warning)
      self.ExceptionNodeContentNodeIDTab[nodeId] = true
      self:OnCurrentNodeEnd()
    else
      self:LogDetail("ScenarioPlayerBase:PlayNodeNormal Repeat Error, NodeContent is nil,nodeId is " .. tostring(nodeId) .. ",status is " .. tostring(self.Status), ScenarioPlayerBase.LogVerbosity.Warning)
      self.ExceptionNodeContentNodeIDTab = nil
      self:Exit()
    end
  end
end

function ScenarioPlayerBase:PlayNodePlayerChoose(nodeId)
  if self:PlayOptionNode() then
    return
  end
  local NodeTable = self.NodeTable[nodeId]
  local NodeContent = self.NodeContentTable[NodeTable.NodeContent]
  if NodeContent then
    self:PlayNormalNode(NodeContent, true)
    if self.IsInOption and not NodeTable.bNotAutoChoose and self.AutoChooseNodeWaitTime and self.AutoChooseNodeWaitTime > 0.001 then
      if self.PlayerChooseNodeTimer then
        self.PlayerChooseNodeTimer:Reset()
      end
      self.PlayerChooseNodeTimer = _SP.DeclarationUtil.LuaTimerEvent()
      self.PlayerChooseNodeTimer:Bind(self, self.PlayerChooseNodeTimerEnd)
      self.PlayerChooseNodeTimer:Start(false, self.AutoChooseNodeWaitTime)
    end
  end
end

function ScenarioPlayerBase:PlayerChooseNodeTimerEnd()
  if self.PlayerChooseNodeTimer then
    self.PlayerChooseNodeTimer:Reset()
  end
  if self.ScenarioUISys and self.IsInOption and self:CanAutoChooseOption() then
    self.ScenarioUISys:AutoSelectOptions(self:GetOptionAutoSelectIndex())
  end
end

function ScenarioPlayerBase:AddNodeToHistory(nodeId, bOptionNode)
  for _, HistoryNode in pairs(self.NodeHistory) do
    if HistoryNode.NodeID == nodeId then
      return
    end
  end
  local NewHistoryNode = {NodeID = nodeId, bOptionNode = bOptionNode}
  table.insert(self.NodeHistory, NewHistoryNode)
end

function ScenarioPlayerBase:SetOptionRecord(nodeId)
  if not self.OptionRecord then
    self.OptionRecord = self:GetParamTable()
    self:AddWaitRecycleParamTableName("OptionRecord")
  end
  self.OptionRecord[nodeId] = true
  self:AddNodeToHistory(nodeId, true)
end

function ScenarioPlayerBase:AddOptionSelectIndexRecord(index)
  if not self.OptionSelectIndexTab then
    self.OptionSelectIndexTab = self:GetParamTable()
  end
  if not self.OptionSelectIndexTab[self.CurrentNode] then
    self.OptionSelectIndexTab[self.CurrentNode] = self:GetParamTable()
  end
  self.OptionSelectIndexTab[self.CurrentNode][index] = true
end

function ScenarioPlayerBase:RemoveOptionSelectIndexRecord()
  if not self.OptionSelectIndexTab then
    return
  end
  for k, v in pairs(self.OptionSelectIndexTab) do
    self.OptionSelectIndexTab[k] = self:RecycleParamTable(v)
  end
  self.OptionSelectIndexTab = self:RecycleParamTable(self.OptionSelectIndexTab)
end

function ScenarioPlayerBase:IsOptionSelectIndexRecord(nodeID, index)
  if not self.OptionSelectIndexTab or not self.OptionSelectIndexTab[nodeID] then
    return false
  end
  return self.OptionSelectIndexTab[nodeID][index]
end

function ScenarioPlayerBase:GetOptionAutoSelectIndex()
  local curNode = self.NodeTable[self.CurrentNode]
  local nextNodes = curNode and curNode.NextNodes
  if not nextNodes then
    return -1
  end
  local fallbackIndex = -1
  local autoPlayNextNodes = curNode.AutoPlayNextNodes
  if autoPlayNextNodes then
    for i = 1, #autoPlayNextNodes do
      local targetID = autoPlayNextNodes[i]
      for index = 1, #nextNodes do
        if targetID == nextNodes[index] then
          fallbackIndex = index
          if not self.OptionRecord or not self.OptionRecord[targetID] then
            return index
          end
        end
      end
    end
    if #autoPlayNextNodes < #nextNodes then
      for index = 1, #nextNodes do
        if not self.OptionRecord or not self.OptionRecord[nextNodes[index]] then
          return index
        end
      end
    end
  else
    for index = 1, #nextNodes do
      fallbackIndex = index
      if not self.OptionRecord or not self.OptionRecord[nextNodes[index]] then
        return index
      end
    end
  end
  return fallbackIndex
end

function ScenarioPlayerBase:GetOptionAutoChooseCountdownRemaining()
  local Timer = self.PlayerChooseNodeTimer
  if not (self.IsInOption and Timer) or not Timer:IsStart() then
    return -1
  end
  return Timer:GetRemainingTime()
end

function ScenarioPlayerBase:GetOptionAutoChooseCountdown()
  if self.IsInOption ~= true then
    return false, -1, 0
  end
  if not self.AutoChooseNodeWaitTime or not (self.AutoChooseNodeWaitTime > 0.001) then
    return false, -1, 0
  end
  if not self:CanAutoChooseOption() then
    return false, -1, 0
  end
  local AutoSelectIndex = self:GetOptionAutoSelectIndex()
  if AutoSelectIndex < 1 then
    return false, -1, 0
  end
  return true, AutoSelectIndex, self.AutoChooseNodeWaitTime
end

function ScenarioPlayerBase:GetSpeakerNameID(NodeContent)
  if NodeContent and NodeContent.SpeakerName then
    return NodeContent.SpeakerName
  end
  return 0
end

function ScenarioPlayerBase:GetOptionUnlockText(NodeContent)
  local UnlockTextID = NodeContent and NodeContent.UnlockTextID
  if UnlockTextID and UnlockTextID > 0 and self.TextTable and self.TextTable[UnlockTextID] then
    return self.TextTable[UnlockTextID].Text
  end
  return 0
end

function ScenarioPlayerBase:PlayOptionNode()
  self.IsInOption = true
  local nextNodes = self.NodeTable[self.CurrentNode].NextNodes
  if nextNodes and not self.ShowCommonQTEOption and not self.ShowScenarioPOVOption and self.NodeTable[self.CurrentNode].NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.PlayerChoose and #nextNodes > 0 and self.ScenarioUISys then
    local LineOptions = self.ScenarioSys.GetTmpTable("PlayOptionNode_LineOptions")
    if self.OptionNodes then
      self.OptionNodes = self:RecycleParamTable(self.OptionNodes)
    end
    self.OptionNodes = self:GetParamTable()
    self:AddWaitRecycleParamTableName("OptionNodes")
    local allSelected = true
    local notOptionNodeID
    for i = 1, #nextNodes do
      local node = self.NodeTable[nextNodes[i]]
      if node then
        if node.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.PlayerChoose then
          local NodeContent = self.NodeContentTable[node.NodeContent]
          if NodeContent and NodeContent.TextID and NodeContent.TextID > 0 and self.TextTable and self.TextTable[NodeContent.TextID] then
            local lock
            local taskInfo = NodeContent.PlayerChooseUnlockTaskInfo
            if taskInfo and 3 == #taskInfo and not self.ScenarioUISys.SimulateTest then
              if not self.TaskModule then
                self.TaskModule = self.ScenarioUISys.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
              end
              if self.TaskModule then
                lock = not self.TaskModule:IsStepFinished(taskInfo[1], taskInfo[2], taskInfo[3])
                self:LogDetail("ScenarioPlayerBase:PlayOptionNode Index is:" .. i .. ",lock is:" .. tostring(lock))
              end
            end
            if not self.ScenarioUISys.PlayUnlockInfo then
              self.ScenarioUISys.PlayUnlockInfo = {}
            end
            local playUnlock = false
            if false == lock then
              local PlayUnlockInfo = self.ScenarioUISys.PlayUnlockInfo
              if not PlayUnlockInfo[self.ScenarioInstanceID] then
                PlayUnlockInfo[self.ScenarioInstanceID] = {}
              end
              if not PlayUnlockInfo[self.ScenarioInstanceID][node.ID] then
                playUnlock = true
              end
              PlayUnlockInfo[self.ScenarioInstanceID][node.ID] = true
            end
            local Line = self.ScenarioSys.GetTmpTable("PlayOptionNode_Line" .. i)
            Line.text = self.TextTable[NodeContent.TextID].Text
            Line.unlockText = self:GetOptionUnlockText(NodeContent)
            Line.dynamicImage = self:GetDynamicImageByID(NodeContent.UIStyle or 0)
            local isExit = 99 == NodeContent.UIStyle
            if isExit then
              Line.selected = false
            else
              Line.selected = self.OptionRecord and self.OptionRecord[node.ID] or false
            end
            allSelected = allSelected and (Line.selected or isExit)
            local playerInfo = _SP.NetWork:GetPlayerInfo()
            Line.speaker = self:GetSpeakerNameID(NodeContent) or 0
            Line.lock = lock
            Line.playUnlock = playUnlock
            table.insert(LineOptions, Line)
            self:LogDetail("ScenarioPlayerBase:PlayOptionNode Index is:" .. i .. ",text is:" .. Line.text .. ",unlockText is:" .. tostring(Line.unlockText) .. ",lock is:" .. tostring(Line.lock) .. ",playUnlock is:" .. tostring(Line.playUnlock))
            table.insert(self.OptionNodes, nextNodes[i])
          end
        else
          notOptionNodeID = node.ID
        end
      end
    end
    if notOptionNodeID and allSelected then
      self.IsInOption = false
      self:PlayNode(notOptionNodeID)
      return true
    else
      local bShowOptions = self.ScenarioUISys:ShowOptions(LineOptions, self, self.OnPlayerChoose)
      if not bShowOptions then
        self:OnPlayerChoose(self:GetOptionAutoSelectIndex())
        return true
      end
    end
  end
end

function ScenarioPlayerBase:CreateReverseLookup(EnumTable, ReverseTable)
  for k, v in pairs(EnumTable) do
    ReverseTable[v] = k
  end
end

function ScenarioPlayerBase:OnPlayNormalNode(NodeContent, DisableTimer)
  self:TryShowOneLine(NodeContent)
  self:PlayAudio(NodeContent)
end

function ScenarioPlayerBase:IsShowOneLineEnable()
  return true
end

function ScenarioPlayerBase:IsProtectTimeEnable()
  return false
end

function ScenarioPlayerBase:StopPlayCurrentAudio()
  if not self.CurrentAudioInfo then
    return
  end
  local count = #self.CurrentAudioInfo
  if count > 0 then
    for i = 1, count do
      local index = count - i + 1
      local PlayingID = self.CurrentAudioInfo[index]
      self.CurrentAudioInfo[index] = nil
      if IsValidPlayingID(PlayingID) then
        _SP.AudioUtil.StopPlayAudio(PlayingID)
      end
    end
  end
end

function ScenarioPlayerBase:GetShowOneLineID(NodeContent)
  return nil
end

function ScenarioPlayerBase:TryShowOneLine(NodeContent)
  if self:IsShowOneLineEnable() then
    self.CurrentShowLine = false
    if NodeContent.UIStyle == 10000 then
      self:TryHideCurrentLine()
      self:StopPlayCurrentAudio()
    elseif NodeContent.UIStyle == 10001 then
    elseif NodeContent.TextID and NodeContent.TextID > 0 and self.TextTable and self.TextTable[NodeContent.TextID] and self.ScenarioUISys then
      local LineConfig = self.TextTable[NodeContent.TextID]
      local Line = self.ScenarioSys.GetTmpTable("TryShowOneLine_Line")
      Line.text = LineConfig.Text
      Line.speaker = self:GetSpeakerNameID(NodeContent) or 0
      if NodeContent.UIStyle then
        Line.UIStyle = NodeContent.UIStyle
        self.CurrentUIStyle = NodeContent.UIStyle
      else
        Line.UIStyle = self.DefaultUIStyle
        self.CurrentUIStyle = self.DefaultUIStyle
      end
      if NodeContent.HeadIcon and NodeContent.HeadIcon > 0 then
        Line.HeadIcon = NodeContent.HeadIcon
      end
      Line.LineID = self:GetShowOneLineID(NodeContent)
      Line.ContentTime = self:GetNodeContentTime(NodeContent) or 0
      Line.ContentTimeScale = self:GetSubtitleContentTimeScale(NodeContent)
      self.CurrentShowLine = self.ScenarioUISys:ShowOneLine(Line, self.ScenarioInstanceID) == true
    end
    if self:IsProtectTimeEnable() then
      self.ScenarioUISys:SetCurrentNodeProtect(true, NodeContent.ProtectTime)
    end
  end
end

function ScenarioPlayerBase:TryHideCurrentLine()
  local ScenarioUISys = self.ScenarioModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:HideCurrentLine()
  end
end

function ScenarioPlayerBase:OpenSkipUI(Args)
  if self.ScenarioUISys then
    local bOpened = self.ScenarioUISys:OpenSkipUI(Args, self.ScenarioInstanceID)
    if bOpened then
      self.ScenarioUISys:SetSkipUIOpenState(true)
    end
  end
end

function ScenarioPlayerBase:CloseSkipUI()
  if self.ScenarioUISys then
    self.ScenarioUISys:CloseSkipUI()
    self.ScenarioUISys:SetSkipUIOpenState(false)
  end
end

function ScenarioPlayerBase:IsSkipUIOpened()
  local PopupSystem = self.ScenarioModule.SubSystems.ScenarioSys:GetOtherSubModule("Popup")
  if PopupSystem then
    return PopupSystem:GetSubModuleSystem("PopupSystem"):IsDialogOpened()
  end
  return false
end

function ScenarioPlayerBase:GetAudioIDs(AudioType)
  local AudioIDList = self.PlayingAudioIDs[AudioType]
  if nil == AudioIDList then
    AudioIDList = self:GetParamTable()
    self.PlayingAudioIDs[AudioType] = AudioIDList
  end
  return AudioIDList
end

function ScenarioPlayerBase:PlayAudioAt2D(AudioType, AudioID, bNotInterrupt, LoopTime)
  if not AudioID then
    self:LogDetail("ScenarioPlayerBase--Audio:PlayAudioAt2D: AudioID is nil", ScenarioPlayerBase.LogVerbosity.Warning)
    return 0
  end
  local AudioIDList = self:GetAudioIDs(AudioType)
  local PlayId = _SP.AudioUtil.PlayAudioAt2DSync(AudioID)
  self:LogDetail(string.format("ScenarioPlayerBase--Audio:PlayAudioAt2D: Type: %s, AudioId: %s, PlayId: %s", AudioType, AudioID, PlayId))
  if IsValidPlayingID(PlayId) then
    if self:NeedCacheAudioIDList(bNotInterrupt, LoopTime) then
      table.insert(AudioIDList, {PlayId = PlayId})
    end
    if "AudioAt2DID" == AudioType then
      self.CurrentAudioAt2DPlayID = PlayId
    end
  end
  return PlayId
end

function ScenarioPlayerBase:NeedCacheAudioIDList(bNotInterrupt, LoopTime)
  return not bNotInterrupt
end

function ScenarioPlayerBase:PlayESAudioAt2D(AudioType, AudioID)
  if not AudioID then
    self:LogDetail("ScenarioPlayerBase--Audio:PlayESAudioAt2D: AudioID is nil", ScenarioPlayerBase.LogVerbosity.Warning)
    return 0
  end
  local AudioIDList = self:GetAudioIDs(AudioType)
  local PlayId = _SP.AudioUtil.PlayESAudioAt2DSync(AudioID)
  self:LogDetail(string.format("ScenarioPlayerBase--Audio:PlayESAudioAt2D: Type: %s, AudioId: %s, PlayId: %s", AudioType, AudioID, PlayId))
  if IsValidPlayingID(PlayId) then
    table.insert(AudioIDList, {PlayId = PlayId})
  end
  return PlayId
end

function ScenarioPlayerBase:StopGlobalAudioAt2D()
  if self.ScenarioSys and self.ScenarioSys.GlobalAudioAt2DPlayID and IsValidPlayingID(self.ScenarioSys.GlobalAudioAt2DPlayID) then
    _SP.AudioUtil.StopPlayAudio(self.ScenarioSys.GlobalAudioAt2DPlayID)
    self.ScenarioSys.GlobalAudioAt2DPlayID = nil
  end
end

function ScenarioPlayerBase:PlayESAudioAtLocation(AudioType, AudioID, Location)
  if nil == AudioID then
    self:LogDetail("ScenarioPlayerBase--Audio:PlayESAudioAtLocation: AudioID is nil", ScenarioPlayerBase.LogVerbosity.Warning)
    return 0
  end
  local AudioIDList = self:GetAudioIDs(AudioType)
  local PlayId = _SP.AudioUtil.PlayESAudioAtLocationSync(AudioID, Location, nil, "ScenarioPlayerBase")
  self:LogDetail(string.format("ScenarioPlayerBase--Audio:PlayESAudioAtLocation: Type: %s, AudioId: %s, PlayId: %s", tostring(AudioType), tostring(AudioID), tostring(PlayId)))
  if IsValidPlayingID(PlayId) then
    table.insert(AudioIDList, {PlayId = PlayId})
  end
  return PlayId
end

function ScenarioPlayerBase:GetNodeAudioData(NodeContent)
  if not NodeContent or not self.NodeAudioTable then
    return nil
  end
  return self.NodeAudioTable[NodeContent.ID]
end

function ScenarioPlayerBase:GetNodeAudioTransSex(NodeAudioData)
  if not NodeAudioData then
    return nil
  end
  local AudioTransTypes = NodeAudioData.AudioTransTypes
  local AudioTransSexs = NodeAudioData.AudioTransSexs
  if not AudioTransTypes or not AudioTransSexs then
    return nil
  end
  local CurrentAudioTransType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  if nil == CurrentAudioTransType then
    return nil
  end
  for Ndx, AudioTransType in ipairs(AudioTransTypes) do
    if AudioTransType == CurrentAudioTransType then
      return AudioTransSexs[Ndx]
    end
  end
  return nil
end

function ScenarioPlayerBase:ShouldSkipAudioPlotForGender(AudioTransSex)
  if 0 ~= AudioTransSex and 1 ~= AudioTransSex then
    return false
  end
  local Gender = self:GetGender()
  if Gender == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    return 1 == AudioTransSex
  elseif Gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
    return 0 == AudioTransSex
  end
  return false
end

function ScenarioPlayerBase:ResolveAudioPlotIDForPlay(NodeContent, NodeAudioData, bLogWhenSkip)
  local AudioPlotID = NodeAudioData and NodeAudioData.AudioPlotID or 0
  if AudioPlotID <= 0 then
    return 0
  end
  if not self:IsAudioPlotGenderFilterFeatureEnabled() then
    return AudioPlotID
  end
  local AudioTransSex = self:GetNodeAudioTransSex(NodeAudioData)
  if not self:ShouldSkipAudioPlotForGender(AudioTransSex) then
    return AudioPlotID
  end
  if false ~= bLogWhenSkip then
    self:LogDetail(string.format("Skip AudioPlotID for gender: ScenarioInstanceID=%s NodeID=%s AudioPlotID=%s AudioTransSex=%s Gender=%s", tostring(self.ScenarioInstanceID), tostring(NodeContent and NodeContent.ID), tostring(AudioPlotID), tostring(AudioTransSex), tostring(self:GetGender())))
  end
  return 0
end

function ScenarioPlayerBase:GetNodeAudioTransData(NodeContent)
  local NodeAudioData = self:GetNodeAudioData(NodeContent)
  if not NodeAudioData then
    return nil, nil
  end
  return NodeAudioData.AudioTransTypes, NodeAudioData.AudioTransTimes
end

function ScenarioPlayerBase:TryLogAudioTransStatus(NodeContent, NodeAudioData)
  if not self.ScenarioSys or not self.ScenarioSys.bEnablePrintAudioTransStatus then
    return
  end
  local AudioPlotID = NodeAudioData and NodeAudioData.AudioPlotID or 0
  if AudioPlotID <= 0 then
    return
  end
  local CurAudioTransType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.VoiceLanguage)
  local VoiceLanguageStr = FormatVoiceLanguageForDebug(CurAudioTransType)
  local StatusStr = "no match"
  local AudioTransTypes = NodeAudioData and NodeAudioData.AudioTransTypes
  local AudioTransStatus = NodeAudioData and NodeAudioData.AudioTransStatus
  if AudioTransTypes and AudioTransStatus then
    for Ndx, AudioTransType in ipairs(AudioTransTypes) do
      if AudioTransType == CurAudioTransType then
        StatusStr = tostring(AudioTransStatus[Ndx])
        break
      end
    end
  end
  local ScenarioStr = string.format("%s \231\171\160%s \229\185\149%s \232\138\130%s \230\174\181%s", tostring(self.ScenarioInstanceID or -1), tostring(self.Chapter or 0), tostring(self.Act or 0), tostring(self.Section or 0), tostring(self.Cut or 0))
  self:LogDetail(string.format("PlayAudio AudioTransStatus: Session=%s NodeID=%s AudioPlotID=%s CurVoiceLanguage=%s Status=%s", ScenarioStr, tostring(NodeContent and NodeContent.ID), tostring(AudioPlotID), VoiceLanguageStr, StatusStr))
  local ScenarioMsg = string.format("[PlayAudio AudioTransStatus]\n\229\156\186\230\172\161: %s\nNodeID=%s AudioPlotID=%s\n\232\175\173\231\179\187=%s \232\175\173\233\159\179\231\138\182\230\128\129=%s", ScenarioStr, tostring(NodeContent and NodeContent.ID), tostring(AudioPlotID), VoiceLanguageStr, StatusStr)
  UE.UKismetSystemLibrary.PrintString(_SP.GetWorld(), ScenarioMsg, true, false, UE.FLinearColor(1, 1, 0, 1), 10, "ScenarioAudioTransStatus")
end

function ScenarioPlayerBase:PlayAudio(NodeContent)
  self:PlayAudio_2D(NodeContent)
  self:PlayAudio_Plot(NodeContent)
end

function ScenarioPlayerBase:PlayAudio_2D(NodeContent)
  if not NodeContent then
    return
  end
  local NodeAudioData = self:GetNodeAudioData(NodeContent)
  self:TryLogAudioTransStatus(NodeContent, NodeAudioData)
  if self.IsPlayAudioAt2D then
    self:PlayAudioAt2DData(NodeAudioData, NodeContent.ID, false)
  end
end

function ScenarioPlayerBase:PlayAudio_Plot(NodeContent)
  if not NodeContent then
    return
  end
  local NodeAudioData = self:GetNodeAudioData(NodeContent)
  if not self.CurrentAudioInfo then
    self.CurrentAudioInfo = self:GetParamTable()
    self:AddWaitRecycleParamTableName("CurrentAudioInfo")
  end
  local AudioPlotID = self:ResolveAudioPlotIDForPlay(NodeContent, NodeAudioData)
  if AudioPlotID > 0 then
    self:StopGlobalAudioAt2D()
    local PlayingID
    if NodeContent.Is3DAudio then
      local AudioPosition = NodeContent.AudioPosition or self.ClapperPos
      PlayingID = self:PlayESAudioAtLocation("AudioPlotID", AudioPlotID, AudioPosition)
    else
      PlayingID = self:PlayESAudioAt2D("AudioPlotID", AudioPlotID)
    end
    if IsValidPlayingID(PlayingID) then
      self.CurrentAudioInfo[#self.CurrentAudioInfo + 1] = PlayingID
      if self.ScenarioSys then
        self.ScenarioSys.GlobalAudioAt2DPlayID = PlayingID
      end
    end
  end
end

function ScenarioPlayerBase:GetSubtitleContentTimeScale(NodeContent)
  local ContentTimeScale = self.ScenarioSys.Slomo
  local GlobalTimeModule = self.ScenarioSys.GlobalTimeModule
  if GlobalTimeModule then
    ContentTimeScale = ContentTimeScale * GlobalTimeModule:QueryCurrentDilationValue()
  end
  return ContentTimeScale
end

function ScenarioPlayerBase:GetNodeContentTime(NodeContent)
  if not NodeContent then
    return
  end
  return NodeContent.ContentTime
end

function ScenarioPlayerBase:PlayNormalNode(NodeContent, DisableTimer)
  self:OnPlayNormalNode(NodeContent, DisableTimer)
  if not DisableTimer then
    local ContentTime
    local bAutoExecuteNextNode = false
    local NodeContentTime, _, _, OffsetTime = self:GetNodeContentTime(NodeContent)
    NodeContentTime = NodeContentTime or 0
    OffsetTime = math.max(tonumber(OffsetTime) or 0, 0)
    if self.bEnableOneFrameOneNode then
      ContentTime = 0.033
      if NodeContentTime > 0.001 then
        ContentTime = NodeContentTime + OffsetTime
      else
        bAutoExecuteNextNode = true
      end
    else
      ContentTime = NodeContentTime + OffsetTime
    end
    if nil ~= ContentTime and ContentTime > 0.001 then
      if self.NodeTimer then
        self.NodeTimer:Reset()
      end
      self.NodeTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
      self.NodeTimer:Bind(self, self.NodeTimerEnd, bAutoExecuteNextNode, false)
      self.NodeTimer:Start(false, ContentTime)
    else
      self:NodeTimerEnd(true, true)
    end
  end
end

function ScenarioPlayerBase:OnFadeOut()
  if self.CheckFadeOutTimer then
    self.CheckFadeOutTimer:Reset()
  end
  if self.FadeOutCallback then
    self.FadeOutCallback:Broadcast()
  end
end

function ScenarioPlayerBase:GetScenarioUILayout()
  return nil
end

function ScenarioPlayerBase:Tick(RawDeltaTime, DeltaTime)
  if self.ComExecutor ~= nil then
    self.ComExecutor:Tick(DeltaTime)
  end
  if self.Status == ScenarioPlayerBase.StatusEnum.Playing then
    if self.WaitProbeGIUpdateTime and os.clock() - self.WaitProbeGIUpdateTime > 5 then
      self.WaitProbeGIUpdateTime = nil
      self:OnProbeGIUpdateSuccess()
    end
    if self.bCommitPlayerLITransition and self.bCommitPlayerLITransition >= 0 then
      self.bCommitPlayerLITransition = self.bCommitPlayerLITransition - 1
      if self.bCommitPlayerLITransition < 0 then
        self:OnCommitPlayerLITransition()
      end
    end
    if self.WaitPlayerLITransitionRealTime then
      local RealTimeNow = UE.UGameplayStatics.GetRealTimeSeconds(_SP.OwningGameInstance)
      local RealTimeElapsed = RealTimeNow - self.WaitPlayerLITransitionRealTime
      if RealTimeElapsed > 0.5 then
        self.WaitPlayerLITransitionRealTime = nil
        self.WaitPlayerLITransitionOSClock = nil
        self:OnPlayerLITransitionSuccess()
        DeltaTime = RawDeltaTime
      end
    end
    if self.ScenarioUISys and self.ScenarioUISys.SimulateTest and self.IsInOption and self.ShowCommonQTEOption then
      self:OnPlayerChoose(1)
    end
    if self.NodeTimer and self.IsNodeTimerEnable then
      self.NodeTimer:TickEvent(DeltaTime)
    end
    if self.PlayerChooseNodeTimer and self.IsNodeTimerEnable then
      self.PlayerChooseNodeTimer:TickEvent(DeltaTime)
    end
    if self.CheckFadeOutTimer then
      self.CheckFadeOutTimer:TickEvent(DeltaTime)
    end
    if self.DelayOpenUITimers then
      for Timer, _ in pairs(self.DelayOpenUITimers) do
        Timer:TickEvent(DeltaTime)
      end
    end
    if self.DelayCloseUITimers then
      for Timer, _ in pairs(self.DelayCloseUITimers) do
        Timer:TickEvent(DeltaTime)
      end
    end
    if self.DelayAudioAt2DTimers then
      for Timer, _ in pairs(self.DelayAudioAt2DTimers) do
        Timer:TickEvent(DeltaTime)
      end
    end
    for _, p in ipairs(self.NodeContentProcessors) do
      p:Tick(DeltaTime)
    end
  elseif self.Status == ScenarioPlayerBase.StatusEnum.AssetsLoadingLua then
    if nil ~= self.ScenarioLuaAssetsFlow then
      self.ScenarioLuaAssetsFlow:Tick(DeltaTime)
    end
    if nil ~= self.ScenarioPrepareCPPPlayerFlow then
      self.ScenarioPrepareCPPPlayerFlow:Tick(DeltaTime)
    end
  elseif self.Status == ScenarioPlayerBase.StatusEnum.AssetsLoadingCPP and self.PrepareTimeOut then
    self.PrepareTimeOut:TickEvent(DeltaTime)
  end
end

function ScenarioPlayerBase:CanNodeEndByTimer()
  return true
end

function ScenarioPlayerBase:CanAutoChooseOption()
  return self:CanNodeEndByTimer()
end

function ScenarioPlayerBase:NodeTimerEnd(bAutoExecuteNextNode, FinishImmediately)
  self:OnNodeTimerEnd()
  if self.NodeTimer then
    self.NodeTimer:Reset()
  end
  if not FinishImmediately then
    self.bPlayingNewNode = true
  end
  if bAutoExecuteNextNode then
    self:OnCurrentNodeEnd()
  elseif self:CanNodeEndByTimer() then
    self:OnCurrentNodeEnd()
  end
end

function ScenarioPlayerBase:OnNodeTimerEnd()
end

function ScenarioPlayerBase:JumpToNode(nodeId)
  self:PostCurrentNodeEnd(true)
  if self.ScenarioUISys then
    if self.IsInOption then
      self.ScenarioUISys:HideOptions()
      self.IsInOption = false
    end
    if self.ShowCommonQTEOption then
      if self.ShowCommonQTEOptionUIOpenID then
        local ControllerID = self.UIOpenIDToControllerID and self.UIOpenIDToControllerID[self.ShowCommonQTEOptionUIOpenID]
        if ControllerID then
          self.ScenarioSys.DynamicUIManager:CloseDynamicWidget(ControllerID)
        end
        self.ShowCommonQTEOptionUIOpenID = nil
      end
      self.ShowCommonQTEOption = false
    end
    if self.ShowScenarioPOVOption then
      if self.ScenarioPOVInfo and self.ScenarioPOVInfo[self.CurrentNode] then
        local UIOpenID = self.ScenarioPOVInfo[self.CurrentNode].UIOpenID
        if UIOpenID then
          local ControllerID = self.UIOpenIDToControllerID and self.UIOpenIDToControllerID[UIOpenID]
          if ControllerID then
            self.ScenarioSys.DynamicUIManager:CloseDynamicWidget(ControllerID)
          end
        end
      end
      self.ShowScenarioPOVOption = false
    end
  end
  if nodeId then
    self:PlayNode(nodeId)
  end
  self:PostJumpToNode(nodeId)
end

function ScenarioPlayerBase:PostJumpToNode(nodeId)
end

function ScenarioPlayerBase:PreCurrentNodeStart()
  local NodeData = self.CurrentNode and self.NodeTable and self.NodeTable[self.CurrentNode]
  if self.ScenarioUISys then
    self.ScenarioUISys:OnPreCurrentNodeStart({
      ScenarioInstanceID = self.ScenarioInstanceID,
      bForbidAutoPlay = NodeData and NodeData.bForbidAutoPlay == true or false,
      bAutoNext = NodeData and true == NodeData.bAutoNext or false
    })
  end
  if self.ComExecutor then
    self.ComExecutor:OnPreCurrentNodeStart()
  end
end

function ScenarioPlayerBase:IsNodeCanParallel()
  return false
end

function ScenarioPlayerBase:PostCurrentNodeEnd(bIsJump)
  if self.NodeTimer then
    self.NodeTimer:Reset()
  end
  if not self:IsNodeCanParallel() or bIsJump then
    if self.DelayOpenUITimers then
      for Timer, _ in pairs(self.DelayOpenUITimers) do
        self.DelayOpenUITimers[Timer] = self:RecycleParamTable(self.DelayOpenUITimers[Timer])
      end
    end
    if self.DelayCloseUITimers then
      for Timer, _ in pairs(self.DelayCloseUITimers) do
        self.DelayCloseUITimers[Timer] = nil
      end
    end
    if self.DelayAudioAt2DTimers then
      for Timer, _ in pairs(self.DelayAudioAt2DTimers) do
        self.DelayAudioAt2DTimers[Timer] = nil
      end
    end
    for _, p in ipairs(self.NodeContentProcessors) do
      p:PostCurrentNodeEnd()
    end
  end
  if self.ComExecutor then
    self.ComExecutor:OnPostCurrentNodeEnd()
  end
end

function ScenarioPlayerBase:OnCurrentNodeEnd(isOptionNode)
  self:PostCurrentNodeEnd()
  if not isOptionNode then
    local NodeData = self.CurrentNode and self.NodeTable[self.CurrentNode]
    if NodeData and NodeData.bNodeEndWait == true and self.ScenarioSys.MultiCastDelegate_OnNodeEndWaitForResume then
      self:LogDetail(string.format("ScenarioPlayerBase:OnNodeEndWaitForResume ScenarioInstanceID: %d Node %d", self.ScenarioInstanceID, self.CurrentNode))
      self.ScenarioSys.MultiCastDelegate_OnNodeEndWaitForResume:Broadcast(self.ScenarioInstanceID, self.CurrentNode)
      self:OnNodeEndWait()
      return
    end
    self:PlayNextNode()
  end
end

function ScenarioPlayerBase:OnNodeEndWait()
end

function ScenarioPlayerBase:HasNodeEndWait()
  if not self.NodeTable then
    return false
  end
  for k, v in pairs(self.NodeTable) do
    if v and v.bNodeEndWait == true then
      return true
    end
  end
  return false
end

function ScenarioPlayerBase:PlayNextNode()
  local NextNodeId = self:GetNextNode()
  if NextNodeId then
    self:PlayNode(NextNodeId)
  end
end

function ScenarioPlayerBase:GetNextNode()
  local nextNodes = self.NodeTable[self.CurrentNode].NextNodes
  if nextNodes and #nextNodes >= 1 then
    local nextNode = nextNodes[1]
    return nextNode
  end
end

function ScenarioPlayerBase:GetNodeTODContent(node, TODNodeContent)
  local Node = self.NodeTable[node]
  local NodeContent = Node and self.NodeContentTable and self.NodeContentTable[Node.NodeContent]
  if NodeContent and NodeContent.TODPresetID and NodeContent.TODPresetID > 0 and NodeContent.bPersistentTOD == true then
    return NodeContent
  end
  return TODNodeContent
end

function ScenarioPlayerBase:DFSFindJumpNode(node, Visited, WaitToVisit, WaitToVisitTOD, TODNodeContent, FromNode)
  if not Visited[node] then
    Visited[node] = true
    if node ~= FromNode then
      TODNodeContent = self:GetNodeTODContent(node, TODNodeContent)
    end
    local nextNodes = self.NodeTable[node] and self.NodeTable[node].NextNodes
    if nextNodes and #nextNodes >= 1 then
      for _, NextNodeID in ipairs(nextNodes) do
        if self.NodeTable[NextNodeID] then
          if 1 == self.NodeTable[NextNodeID].IsJumpNode then
            if self:GetNodeTODContent(NextNodeID) then
              return NextNodeID, nil
            end
            return NextNodeID, TODNodeContent
          elseif not Visited[NextNodeID] then
            WaitToVisit[#WaitToVisit + 1] = NextNodeID
            WaitToVisitTOD[#WaitToVisitTOD + 1] = TODNodeContent
          end
        end
      end
    end
  end
  if #WaitToVisit >= 1 then
    local NextToVisit = WaitToVisit[#WaitToVisit]
    local NextToVisitTOD = WaitToVisitTOD[#WaitToVisitTOD]
    WaitToVisit[#WaitToVisit] = nil
    WaitToVisitTOD[#WaitToVisitTOD] = nil
    return self:DFSFindJumpNode(NextToVisit, Visited, WaitToVisit, WaitToVisitTOD, NextToVisitTOD, FromNode)
  end
  return -1, TODNodeContent
end

function ScenarioPlayerBase:GetNextJumpNode(fromNode)
  local Visited = self.ScenarioSys.GetTmpTable("GetNextJumpNode_Visited")
  local WaitToVisit = self.ScenarioSys.GetTmpTable("GetNextJumpNode_WaitToVisit")
  local WaitToVisitTOD = self.ScenarioSys.GetTmpTable("GetNextJumpNode_WaitToVisitTOD")
  return self:DFSFindJumpNode(fromNode, Visited, WaitToVisit, WaitToVisitTOD, nil, fromNode)
end

function ScenarioPlayerBase:IsEndNode(NodeID)
  if self.NodeTable[NodeID] then
    return self.NodeTable[NodeID].NodeContentType == _SP.DataManager.DataEnumTypeConfig.NodeContentType.ScenarioEnd
  end
end

function ScenarioPlayerBase:OnPlayerChoose(Index)
  self.ShowCommonQTEOption = false
  self.ShowScenarioPOVOption = false
  if self.PlayerChooseNodeTimer then
    self.PlayerChooseNodeTimer:Reset()
  end
  self:AddOptionSelectIndexRecord(Index)
  self.IsInOption = false
  if self.OptionNodes and self.OptionNodes[Index] then
    self.ScenarioUISys:RecordReportData_Option(self.CurrentNode, Index)
    local OptionNode = self.NodeTable[self.OptionNodes[Index]]
    if OptionNode and OptionNode.NextNodes then
      self:SetOptionRecord(OptionNode.ID)
      self:ExecutePlayNodeCallback(OptionNode.ID)
      self:OnCurrentNodeEnd(true)
      self:PlayNode(OptionNode.NextNodes[1])
    end
  end
end

function ScenarioPlayerBase:OnPlayNextNode()
end

function ScenarioPlayerBase:Stop()
  self:LogDetail(string.format("ScenarioPlayerBase:Stop ScenarioInstanceID: %d", self.ScenarioInstanceID))
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:Stop(self.ScenarioInstanceID)
  end
  self.bStopExit = false
end

function ScenarioPlayerBase:StopAudioPlayID(PlayID, SpeakerID)
  if IsValidPlayingID(PlayID) then
    self:LogDetail(string.format("ScenarioPlayerBase--Audio:StopAudioPlayID: PlayID: %s, SpeakerID: %s", PlayID, tostring(SpeakerID)))
    _SP.AudioUtil.StopPlayAudio(PlayID)
    if SpeakerID and SpeakerID > 0 then
      local ScenarioPlayerManager = self:GetScenarioPlayerManager()
      if ScenarioPlayerManager then
        ScenarioPlayerManager:StopAudio2dAtActor(self.ScenarioInstanceID, PlayID, SpeakerID)
      end
    end
  end
end

function ScenarioPlayerBase:StopAudio()
  if self.PlayingAudioIDs and next(self.PlayingAudioIDs) then
    for Name, PlayingAudioIDs in pairs(self.PlayingAudioIDs) do
      if nil ~= PlayingAudioIDs then
        for _, PlayingAudioData in ipairs(PlayingAudioIDs) do
          self:StopAudioPlayID(PlayingAudioData.PlayId, PlayingAudioData.SpeakerID)
        end
        self:RecycleParamTable(PlayingAudioIDs)
      end
    end
    self.PlayingAudioIDs = {}
  end
end

function ScenarioPlayerBase:Exit(bForce)
  if self.ComExecutor ~= nil then
    self:PreExit()
    local StatusParams = {}
    StatusParams.ExecuteObject = self
    StatusParams.FinishCallBack = self.DoExit
    StatusParams.CallBackParam = bForce
    self:SetStatus(ScenarioPlayerBase.StatusEnum.TransitionOut, StatusParams)
  else
    self:DoExit(bForce)
  end
end

function ScenarioPlayerBase:DoExit(bForce)
  self:LogDetail(string.format("ScenarioPlayerBase:Exit ScenarioInstanceID: %d", self.ScenarioInstanceID))
  self:LogDetail("ScenarioPlayerBase:Exit")
  if self.bTrackStarted and self.ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
    self:TrackDataReport_Scenario(false, self.ScenarioInstanceID, self.ScenarioType)
  end
  self.bTrackStarted = false
  if nil == bForce then
    bForce = false
  end
  self:SetStatus(ScenarioPlayerBase.StatusEnum.Exit)
  self:ReleaseMusicState()
  self:PreExit(bForce)
  local InstanceConfig = self.InstanceConfigTable and self.InstanceConfigTable[1]
  local ExitTODPresetID = InstanceConfig and InstanceConfig.ExitTODPresetID or 0
  if ExitTODPresetID and ExitTODPresetID > 0 then
    local TODModule = _SP.ModuleManager.CurrentModule.SubModules.TODModule
    if TODModule and TODModule.SubSystems and TODModule.SubSystems.TODSystem then
      TODModule:SetTODByPreset(ExitTODPresetID)
    end
  end
  if self.PlayEndWithNodeHistoryCallback then
    self.PlayEndWithNodeHistoryCallback:Broadcast(self.NodeHistory)
  end
  self:RemoveOptionSelectIndexRecord()
  if self.WaitRecycleParamTable then
    for k, _ in pairs(self.WaitRecycleParamTable) do
      self[k] = self:RecycleParamTable(self[k])
    end
    self.WaitRecycleParamTable = self:RecycleParamTable(self.WaitRecycleParamTable)
  end
  if not bForce and self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
    self.ScenarioSys.DPlayerManager:AddPendingEndPlayer(self.ScenarioInstanceID)
  else
    self.ScenarioModule.SubSystems.ScenarioSys:OnPlayerEnd(self.ScenarioInstanceID)
  end
end

function ScenarioPlayerBase:UnloadDynamicUIResources()
  local DynamicUIManager = self.ScenarioSys and self.ScenarioSys.DynamicUIManager
  if self.DynamicUIControllerIDs and next(self.DynamicUIControllerIDs) then
    if DynamicUIManager then
      DynamicUIManager:DestroyCreatedUserWidget(self.DynamicUIControllerIDs)
    end
    self.DynamicUIControllerIDs = nil
  end
  if self.UIWidgetAssetHandleList then
    if DynamicUIManager then
      DynamicUIManager:ReleaseUserWidgetAssets(self.UIWidgetAssetHandleList)
    end
    self.UIWidgetAssetHandleList = nil
  end
  if self.DynamicImages then
    for _, v in pairs(self.DynamicImages) do
      v.Image = nil
      local Handle = v.Handle
      if Handle and Handle > 0 then
        _SP.LoadManager:ReleaseLoadHandle(Handle)
      end
      self:RecycleParamTable(v)
    end
    self.DynamicImages = self:RecycleParamTable(self.DynamicImages)
  end
end

function ScenarioPlayerBase:PreExit(bForce)
  if self.bPreExitFinish == true then
    return
  end
  self.bPreExitFinish = true
  self:ReleaseAllPlayerPauseReasons()
  if self.ScenarioUILayout then
    self.ScenarioUILayout:Clear()
    self.ScenarioUILayout = nil
  end
  self:StopAudio()
  if self.ScenarioSys:IsLastScenarioInQueue(self.ScenarioInstanceID) then
    self:SwitchDisableStateBigWorldNormal()
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if ScenarioPlayerManager then
    ScenarioPlayerManager:Exit(self.ScenarioInstanceID)
  end
  if self:ShouldOpenPanel() then
    self:ClosePanel(bForce)
  end
  self:UnloadDynamicUIResources()
  if self.ScenarioUISys and self.ScenarioUISys.ClearScenarioUIEnabled then
    self.ScenarioUISys:ClearScenarioUIEnabled(self.ScenarioInstanceID)
  end
  self:OnExit()
end

function ScenarioPlayerBase:OnExit()
end

function ScenarioPlayerBase:StopExit(bForce)
  self:LogDetail(string.format("ScenarioPlayerBase:StopExit ScenarioInstanceID: %d", self.ScenarioInstanceID))
  self.bStopExit = true
  self.bEnableNodeEndWait = false
  if not bForce and self.ScenarioSys and self.ScenarioSys:TryStartBlackFadeOut(self) then
    return
  end
  self:Stop()
  self:Exit(true)
end

function ScenarioPlayerBase:UnloadAssets()
  self:UnRegisterSectionStreamingSourceEvent()
  self:UnloadDynamicUIResources()
  self:ReleaseAllPlayerPauseReasons()
  self:LogDetail(string.format("ScenarioPlayerBase:UnloadAssets ScenarioInstanceID: %d", self.ScenarioInstanceID))
  self:SetStatus(ScenarioPlayerBase.StatusEnum.UnLoadAssets)
  for _, p in ipairs(self.NodeContentProcessors) do
    p:UnloadAssets(self)
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  local PersistentTODPresetID
  if self.CurTODPresetID then
    if not self.TODPresetPersistent or not self.TODPresetPersistent[self.CurTODPresetID] then
      local TODModule = _SP.ModuleManager.CurrentModule.SubModules.TODModule
      if TODModule then
        TODModule:RemoveTODByPresetID(self.CurTODPresetID)
        ScenarioPlayerManager:SetTODPresetIDsRemoved(self.ScenarioInstanceID, self.CurTODPresetID)
      end
    elseif self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B then
      PersistentTODPresetID = self.CurTODPresetID
    end
    self.CurTODPresetID = nil
  end
  self:RecycleParamTable(self.TODPresetPersistent)
  if ScenarioPlayerManager then
    local bAllowTick = not self.ScenarioModule.SubSystems.ScenarioSys.bClearing and self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D
    ScenarioPlayerManager:DestroyPlayer(self.ScenarioInstanceID, bAllowTick)
  end
  local TODModule = _SP.ModuleManager.CurrentModule.SubModules.TODModule
  if PersistentTODPresetID and TODModule then
    TODModule:SetTODByPreset(PersistentTODPresetID, true)
  end
  self:UnloadTables()
  if self.NodeTimer then
    self.NodeTimer:UnBind()
    self.NodeTimer = nil
  end
  local PlayerParams = self.PlayerParams
  self.PlayerParams = nil
  if PlayerParams then
    self.ScenarioSys.RecyclePlayerParams(PlayerParams, "ScenarioPlayerBase:UnloadAssets")
  end
end

function ScenarioPlayerBase:GetScenarioPlayerManager()
  if self.ScenarioPlayerManager == nil then
    self.ScenarioPlayerManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UScenarioPlayerManager.StaticClass())
    if self.ScenarioPlayerManager == nil then
      self:LogDetail("ScenarioPlayerManager is nil", ScenarioPlayerBase.LogVerbosity.Error)
    end
  end
  return self.ScenarioPlayerManager
end

function ScenarioPlayerBase:TempTeleportCharacter()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    self:LogDetail("ScenarioPlayerBase:TempTeleportCharacter RoleManagerModule is nil", ScenarioPlayerBase.LogVerbosity.Warning)
    return
  end
  local Transform = _SP.TypeConversion.NewTransform(self.ClapperPos, _SP.BaseType.FRotator:new(0, 0, 90))
end

function ScenarioPlayerBase:GetCurrentNodeContent()
  if not (self.CurrentNode and self.NodeContentTable and self.NodeTable) or not self.TextTable then
    return nil
  end
  local CurrentNodeContent = self.NodeContentTable[self.NodeTable[self.CurrentNode].NodeContent]
  return CurrentNodeContent
end

function ScenarioPlayerBase:GetCurrentNodeContentText()
  local CurrentNodeContent = self:GetCurrentNodeContent()
  if CurrentNodeContent then
    local TextRow = self.TextTable[CurrentNodeContent.TextID or 0]
    if TextRow then
      return TextRow.Text
    end
  end
  return nil
end

function ScenarioPlayerBase:LogDetail(LogContent, InLogVerbosity, bConfig)
  if not LogContent then
    return
  end
  if nil == InLogVerbosity then
    InLogVerbosity = ScenarioPlayerBase.LogVerbosity.Log
  end
  if InLogVerbosity == ScenarioPlayerBase.LogVerbosity.Log and not self:EnableLog() then
    return
  end
  if nil == bConfig then
    bConfig = false
  end
  local Prefix
  if bConfig then
    Prefix = "LogScenarioPlayerConfig"
  else
    Prefix = "LogScenarioPlayer"
  end
  local Context = string.format("%s: IsAutoPlay %d, ScenarioInstanceID#%d, ScenarioType#%d, CurrentNode#%d", Prefix, self.IsAutoPlay == true and 1 or 0, self.ScenarioInstanceID or -1, self.ScenarioType or -1, self.CurrentNode or -1)
  local DetailedContent = string.format("%s, %s", Context, LogContent)
  if InLogVerbosity == ScenarioPlayerBase.LogVerbosity.Log then
    if self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
      _SP.Logger.Log(DetailedContent)
    else
      _SP.Logger.LogWithGFrameNumber(DetailedContent)
    end
  elseif InLogVerbosity == ScenarioPlayerBase.LogVerbosity.Warning then
    _SP.Logger.LogWarn(DetailedContent)
  elseif InLogVerbosity == ScenarioPlayerBase.LogVerbosity.Error then
    _SP.Logger.LogError(DetailedContent)
  end
end

function ScenarioPlayerBase:EnableLog()
  local bEnableLog = true
  if self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.D then
    bEnableLog = self.ScenarioModule.bEnableDebug
  end
  return bEnableLog
end

function ScenarioPlayerBase:ShouldOpenPanel()
  return true
end

function ScenarioPlayerBase:ChangeMultiLanguageCode()
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if not ScenarioPlayerManager then
    return
  end
  local LanguageCode = self.ScenarioSys:GetCurrentMultiLanguageCode()
  if LanguageCode then
    ScenarioPlayerManager:ChangeMultiLanguageCode(self.ScenarioInstanceID, LanguageCode)
  end
end

function ScenarioPlayerBase:SendAudioInfo(EventID)
end

function ScenarioPlayerBase:SwitchDisableStateNormal()
end

function ScenarioPlayerBase:SwitchDisableStateBigWorldNormal()
end

function ScenarioPlayerBase:GetAllStartTimeNode()
  local AllStartTimeNode = self:GetParamTable()
  for k, v in pairs(self.NodeTable) do
    if v.NodeDriveType == _SP.DataManager.DataEnumTypeConfig.NodeDriveType.ScenarioStart then
      AllStartTimeNode[1] = v.NodeContent and self.NodeContentTable[v.NodeContent] or nil
      if AllStartTimeNode[1] then
        local StartNodeContentTime = self:GetNodeContentTime(AllStartTimeNode[1])
        if 0 == StartNodeContentTime then
          local NextNodes = self:GetParamTable()
          NextNodes[1] = v.NextNodes[1]
          while #NextNodes > 0 do
            local CurrentNodeID = NextNodes[#NextNodes]
            NextNodes[#NextNodes] = nil
            if CurrentNodeID then
              local NodeInfo = self.NodeTable[CurrentNodeID]
              if NodeInfo then
                AllStartTimeNode[#AllStartTimeNode + 1] = self.NodeContentTable[NodeInfo.NodeContent]
                local NodeContentTime = self:GetNodeContentTime(AllStartTimeNode[#AllStartTimeNode])
                if 0 == NodeContentTime then
                  NextNodes[#NextNodes + 1] = NodeInfo.NextNodes[1]
                end
              end
            end
          end
          self:RecycleParamTable(NextNodes)
        end
      end
      return AllStartTimeNode
    end
  end
  return AllStartTimeNode
end

function ScenarioPlayerBase:GetMusicKey()
  return "Scenario:" .. tostring(self.ScenarioInstanceID)
end

function ScenarioPlayerBase:AcquireMusicState(AudioID)
  self.MusicStateAudioID = AudioID
  _SP.MusicManager:Acquire(self:GetMusicKey(), {
    State = {AudioID}
  })
end

function ScenarioPlayerBase:ReleaseMusicState()
  local Key = self:GetMusicKey()
  if _SP.MusicManager:HasRequest(Key) then
    _SP.MusicManager:Release(Key)
  end
end

function ScenarioPlayerBase:TryPlayStateAudio()
  local MusicDefine = require("Global/GlobalSystem/MusicManager/MusicDefine")
  self:AcquireMusicState(MusicDefine.Event.AKE_Set_State_Process_Cutscene)
end

function ScenarioPlayerBase:PlayDefaultAudioAt2D()
  local MusicDefine = require("Global/GlobalSystem/MusicManager/MusicDefine")
  local Key = self:GetMusicKey()
  if _SP.MusicManager:HasRequest(Key) then
    _SP.MusicManager:Acquire(Key, {
      ResetStory = {
        MusicDefine.Event.AKE_Set_Func_Reset_Story_State
      },
      State = {
        self.MusicStateAudioID
      }
    })
    return
  end
  self:PlayAudioAt2D("StateAudio", MusicDefine.Event.AKE_Set_Func_Reset_Story_State)
end

function ScenarioPlayerBase:PauseNodeTimer()
  self.IsNodeTimerEnable = false
end

function ScenarioPlayerBase:ResumeNodeTimer()
  self.IsNodeTimerEnable = true
end

function ScenarioPlayerBase:OnSetTODByPreset(TODPresetID)
  if not TODPresetID or TODPresetID < 1 then
    return
  end
  if not self.CurTODPresetID then
    self.CurTODPresetID = TODPresetID
    return
  end
  local ScenarioPlayerManager = self:GetScenarioPlayerManager()
  if self.CurTODPresetID ~= TODPresetID and ScenarioPlayerManager then
    ScenarioPlayerManager:SetTODPresetIDsRemoved(self.ScenarioInstanceID, self.CurTODPresetID)
    self.CurTODPresetID = TODPresetID
  end
end

function ScenarioPlayerBase:OnWaitProbeGIUpdate(bNotStopBackgroundMusic)
  if self.bPlayerPauseReleased then
    return
  end
  local TODModule = _SP.ModuleManager.CurrentModule.SubModules.TODModule
  if not TODModule or not TODModule.SubSystems.TODSystem then
    return
  end
  local TODSystem = TODModule.SubSystems.TODSystem:GetTODSystemUE()
  if not TODSystem or not TODSystem:IsNeedWaitProbeGIUpdate() then
    return
  end
  self:LogDetail("ScenarioPlayerBase:OnWaitProbeGIUpdate")
  if not self.WaitProbeGIUpdateEventID then
    self.WaitProbeGIUpdateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnProbeGIUpdateSuccess, self, self.OnProbeGIUpdateSuccess)
  end
  if not self.WaitProbeGIUpdateTransitionID then
    self.WaitProbeGIUpdateTransitionID = _SP.UIManager:StartTransition(1, 0, "Scenario_WaitProbeGIUpdate")
  end
  self:SetPlayerPause(true, ScenarioPlayerBase.PlayerPauseReason.ProbeGI, bNotStopBackgroundMusic)
  self.WaitProbeGIUpdatePause = true
  self.WaitProbeGIUpdateTime = os.clock()
end

function ScenarioPlayerBase:UnRegisterProbeGIUpdateEvent()
  self.WaitProbeGIUpdateTime = nil
  if self.WaitProbeGIUpdateEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.WaitProbeGIUpdateEventID)
    self.WaitProbeGIUpdateEventID = nil
  end
  if self.WaitProbeGIUpdateTransitionID then
    _SP.UIManager:EndTransition(self.WaitProbeGIUpdateTransitionID, 0, "Scenario_WaitProbeGIUpdate")
    self.WaitProbeGIUpdateTransitionID = nil
  end
end

function ScenarioPlayerBase:OnProbeGIUpdateSuccess()
  self:LogDetail("CScenarioPlayer:OnProbeGIUpdateSuccess")
  self:UnRegisterProbeGIUpdateEvent()
  self.WaitProbeGIUpdatePause = false
  self:SetPlayerPause(false, ScenarioPlayerBase.PlayerPauseReason.ProbeGI)
end

function ScenarioPlayerBase:OnWaitPlayerLITransition(TargetPosition, bNotStopBackgroundMusic)
  if self.bPlayerPauseReleased or not TargetPosition then
    return
  end
  local WorldRegion = self.ScenarioUISys:GetOtherSubModule("WorldRegionModule")
  if not WorldRegion then
    return
  end
  local ForceCheck = self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.C
  if not WorldRegion:TryBeginPlayerLITransition(TargetPosition, ForceCheck) then
    return
  end
  self:LogDetail("ScenarioPlayerBase:OnWaitPlayerLITransition")
  if not self.WaitPlayerLITransitionID then
    self.WaitPlayerLITransitionID = _SP.UIManager:StartTransition(1, 0, "Scenario_WaitPlayerLITransition")
  end
  self:SetPlayerPause(true, ScenarioPlayerBase.PlayerPauseReason.PlayerLITransition, bNotStopBackgroundMusic)
  self.WaitPlayerLITransitionPause = true
  self.WaitPlayerLITransitionRealTime = UE.UGameplayStatics.GetRealTimeSeconds(_SP.OwningGameInstance)
  self.bCommitPlayerLITransition = 1
  self.CommitPlayerLITransitionPosition = TargetPosition
end

function ScenarioPlayerBase:OnCommitPlayerLITransition()
  if self.bPlayerPauseReleased then
    return
  end
  local WorldRegion = self.ScenarioUISys:GetOtherSubModule("WorldRegionModule")
  if not WorldRegion then
    return
  end
  self:LogDetail("ScenarioPlayerBase:OnCommitPlayerLITransition")
  WorldRegion:CommitPlayerLITransition(self.CommitPlayerLITransitionPosition)
  self.bCommitPlayerLITransition = -1
  self.CommitPlayerLITransitionPosition = nil
end

function ScenarioPlayerBase:UnRegisterPlayerLITransitionEvent()
  self.WaitPlayerLITransitionRealTime = nil
  self.WaitPlayerLITransitionOSClock = nil
  if self.WaitPlayerLITransitionID then
    _SP.UIManager:EndTransition(self.WaitPlayerLITransitionID, 0, "Scenario_WaitPlayerLITransition")
    self.WaitPlayerLITransitionID = nil
  end
  if self.bCommitPlayerLITransition and self.bCommitPlayerLITransition >= 0 then
    self.bCommitPlayerLITransition = -1
    local WorldRegion = self.ScenarioUISys:GetOtherSubModule("WorldRegionModule")
    if WorldRegion then
      WorldRegion:CancelPlayerLITransition()
    end
  end
end

function ScenarioPlayerBase:OnPlayerLITransitionSuccess()
  self:LogDetail("ScenarioPlayerBase:OnPlayerLITransitionSuccess")
  self:UnRegisterPlayerLITransitionEvent()
  self.WaitPlayerLITransitionPause = false
  self:SetPlayerPause(false, ScenarioPlayerBase.PlayerPauseReason.PlayerLITransition)
end

function ScenarioPlayerBase:GetDialogueCameraTrans()
  local PivotOffset = self:GetTransitionInCameraPivotOffset()
  local RelativeLocation = UE.FVector(tonumber(PivotOffset.x) or 0, tonumber(PivotOffset.y) or 0, tonumber(PivotOffset.z) or 0)
  local Rot = _SP.BaseType.FRotator:new(0, 0, 0)
  local OriginTransform = _SP.TypeConversion.NewTransform(self.ClapperPos, Rot)
  local ChildWorldLoc = UE.UKismetMathLibrary.TransformLocation(OriginTransform, RelativeLocation)
  ChildWorldLoc.z = ChildWorldLoc.z + self:GetTransitionInCameraHeight()
  local PivotOriginTransform = _SP.TypeConversion.NewTransform(ChildWorldLoc, Rot)
  return PivotOriginTransform
end

function ScenarioPlayerBase:GetCameraPivotTransform()
  local PivotOffset = self:GetTransitionInCameraPivotOffset()
  local RelativeLocation = UE.FVector(tonumber(PivotOffset.x) or 0, tonumber(PivotOffset.y) or 0, tonumber(PivotOffset.z) or 0)
  local OriginTransform = _SP.TypeConversion.NewTransform(self.ClapperPos, self.ClapperRot)
  local ChildWorldLoc = UE.UKismetMathLibrary.TransformLocation(OriginTransform, RelativeLocation)
  local PivotOriginTransform = _SP.TypeConversion.NewTransform(ChildWorldLoc, self.ClapperRot)
  return PivotOriginTransform
end

function ScenarioPlayerBase:GetCameraPivotRotator()
  local CustomRotator
  local OverrideRoator = false
  local PivotRotator = self:GetTransitionInCameraPivotRotator()
  if 0 == PivotRotator.pitch and 0 == PivotRotator.yaw and 0 == PivotRotator.roll then
    local Pitch = self.DialogueCameraPitchLevel.Low
    CustomRotator = _SP.TypeConversion.toUERotator(_SP.BaseType.FRotator:new(Pitch, 0, 0))
    OverrideRoator = false
  else
    CustomRotator = _SP.TypeConversion.toUERotator(PivotRotator)
    OverrideRoator = true
  end
  return CustomRotator, OverrideRoator
end

function ScenarioPlayerBase:GetTransitionInCameraHeight()
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].TransitionInCameraHeight then
    return self.InstanceConfigTable[1].TransitionInCameraHeight
  end
  return 170
end

function ScenarioPlayerBase:GetTransitionInCameraPivotOffset()
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].TransitionInCameraPivotOffset then
    return self.InstanceConfigTable[1].TransitionInCameraPivotOffset
  end
  return _SP.BaseType.FVector:new(0, 0, 0)
end

function ScenarioPlayerBase:GetTransitionInCameraPivotRotator()
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].TransitionInCameraPivotRotator then
    return self.InstanceConfigTable[1].TransitionInCameraPivotRotator
  end
  return _SP.BaseType.FRotator:new(0, 0, 0)
end

function ScenarioPlayerBase:HasCameraCurveInNode()
  if not self.NodeContentTable then
    return false
  end
  for _, NodeContent in pairs(self.NodeContentTable) do
    if NodeContent.CameraCurveIDs and #NodeContent.CameraCurveIDs >= 1 then
      return true
    end
  end
  return false
end

function ScenarioPlayerBase:TrackDataReport_Scenario(bIsStart, ScenarioID, ScenarioType)
  if not ScenarioID or not ScenarioType then
    self:LogDetail("[Linc][DataReport] ScenarioPlayerBase:TrackDataReport_Scenario --- ScenarioID or ScenarioType is nil")
    return
  end
  if bIsStart then
    if not self.ScenarioUISys then
      return
    end
    local WorldRegion = self.ScenarioUISys:GetOtherSubModule("WorldRegionModule")
    if not WorldRegion then
      return
    end
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    local StoryActionID = _SP.TrackSystem:UpdateActionID("Stage_Start")
    if not self.CurrentActionIDMap then
      self.CurrentActionIDMap = {}
    end
    self.CurrentActionIDMap[ScenarioID] = StoryActionID
    event_data.action_id = StoryActionID
    event_data.stage_id = WorldRegion:GetCurrentMapID()
    event_data.scenario_id = ScenarioID
    event_data.scenario_type = tostring(ScenarioType)
    local config = _SP.TrackSystem.Config
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Stage_Start, config.CategoryType.Story, config.SubCategoryType.Story, event_data)
  else
    if not self.ScenarioUISys then
      return
    end
    local WorldRegion = self.ScenarioUISys:GetOtherSubModule("WorldRegionModule")
    if not WorldRegion then
      return
    end
    local event_data = _SP.TrackSystem:GetEventDataFromPool()
    if self.CurrentActionIDMap and self.CurrentActionIDMap[ScenarioID] then
      event_data.action_id = self.CurrentActionIDMap[ScenarioID]
    else
      event_data.action_id = _SP.TrackSystem:GetActionID("Stage_Start") or 1
    end
    event_data.stage_id = WorldRegion:GetCurrentMapID()
    event_data.scenario_id = ScenarioID
    event_data.scenario_type = tostring(ScenarioType)
    event_data.is_skip = self.ScenarioUISys.CurrentScenarioIsSkip and 1 or 0
    if self.ScenarioUISys.OptionRecord ~= nil then
      event_data.selected_option = json.encode(self.ScenarioUISys.OptionRecord)
      self.ScenarioUISys:ClearReportData_Option()
    end
    local config = _SP.TrackSystem.Config
    _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Stage_End, config.CategoryType.Story, config.SubCategoryType.Story, event_data)
    self.ScenarioUISys:RecordReportData_Skip(false)
  end
end

function ScenarioPlayerBase:GetInstanceNormalPOIVisibilityConfig()
  local NormalPOIVisibilityConfig = {}
  if self.InstanceConfigTable and self.InstanceConfigTable[1] and self.InstanceConfigTable[1].bOverrideNormalPOIVisible == true then
    NormalPOIVisibilityConfig = self.InstanceConfigTable[1].NormalVisiblePOIs
  end
  return NormalPOIVisibilityConfig
end

return ScenarioPlayerBase
