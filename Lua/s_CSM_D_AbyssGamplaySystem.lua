local s_CSM_D_AbyssGamplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local NetworkState = {
  None = 0,
  UpdateProgress = 1,
  Finish = 2
}
local PauseUIDisableReason = "AbyssSwitchRoom"
local BattleCheatDialogTitleID = 1000012166
local BattleCheatDialogContentID = 151
local BattleCheatDialogOpenTimeout = 2.0
local MissingTransFormat = "TransInfo(%s) is empty, please check!!!"

local function GetTransTextOrNil(TransID)
  if nil == TransID then
    return nil
  end
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
  if nil == Text or "" == Text or Text == string.format(MissingTransFormat, tostring(TransID)) then
    return nil
  end
  return Text
end

local function FormatErrorText(TemplateText, ErrCode)
  if TemplateText:find("{0}", 1, true) ~= nil then
    return UE.USPFunctionLibrary.FormatText_CPP(TemplateText, tostring(ErrCode))
  end
  return TemplateText
end

local function ResolveBattleCheatErrorText(PopupModule, ErrCode)
  local DedicatedText = GetTransTextOrNil(BattleCheatDialogContentID)
  if nil ~= DedicatedText then
    return FormatErrorText(DedicatedText, ErrCode)
  end
  local ErrorCodeTransIDRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ErrorCodeTransID, ErrCode)
  local MappedTransID = ErrorCodeTransIDRow and tonumber(ErrorCodeTransIDRow.TransID)
  if MappedTransID and MappedTransID > 0 then
    local MappedText = GetTransTextOrNil(MappedTransID)
    if nil ~= MappedText then
      return FormatErrorText(MappedText, ErrCode)
    end
  end
  local DefaultTransID = PopupModule.SubModuleConfig and PopupModule.SubModuleConfig.DefaultErrorCodeTransID
  local DefaultText = GetTransTextOrNil(DefaultTransID)
  if nil ~= DefaultText then
    return FormatErrorText(DefaultText, ErrCode)
  end
  return tostring(ErrCode)
end

local function IsBattleCheatErrCode(ErrCode)
  local CheatErrCode = _SP.MsgEnum and _SP.MsgEnum.EnmTextCode and _SP.MsgEnum.EnmTextCode.ENM_TEXT_BATTLE_CHEAT
  return nil ~= ErrCode and nil ~= CheatErrCode and ErrCode == CheatErrCode
end

function s_CSM_D_AbyssGamplaySystem:OnConstruct()
  _SP.Logger.Log(string.format("[AbyssGameplay]:OnConstruct"))
  self.bSelected = false
  self.AbyssInfo = nil
  self.CurrentRoomInfo = nil
  self.CurrentDungeonTableData = nil
  self.CurrentBattleID = 0
  self.BattleFieldAssetLoadHandle = -1
  self.CurrentDungeonBattleIDs = {}
  self.CurrentDungeonBattleTableData = nil
  self.bPlayScenario = false
  self.bWeatherObjectCreatedFinish = false
  self.NPCLoadCount = 0
  self.AbyssTargets = {}
  self.FailedTargets = {}
  self.bTargetTicking = false
  self.ElapsedTime = 0
  self.bWaitingSwicthTeam = false
  self.BattleType = _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_ABYSS
  self.NetState = NetworkState.None
  self.bBattleAreaLoadFinish = false
  self.bCollectingPrepareTasks = false
  self.bCollectingWaitingList = false
  self.bAbyssPreloadDisposing = false
  self.WaitingTaskMap = {}
  self.WaitingCount = 0
  self.AbyssBattlePreloadByBattleFieldID = {}
  self.AbyssBattlePreloadByBattleID = {}
  self.AbyssBattlePreloadByHandle = {}
  self.AbyssBattlePreloadPendingCount = 0
  self.Play_UID = 0
  self.bWaitingBattleCheatConfirm = false
  self.bBattleCheatDialogShown = false
  self.BattleCheatDialogOpenElapsed = 0
  self.DungeonProcessSystem = self.ParentSubModule.SubSystems.DungeonProcessSystem
  self.OnAbyssBattleStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAbyssBattleEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAbyssProcessUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAbyssTargetFailed = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FastTickHandle = nil
  self.OnDungeonBattleStartHandle = nil
  self.OnDungeonBattleEndHandle = nil
  self.RoleManagerCharacterCreateHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnCharacterCreated)
  self.AbyssLayerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable)
  self.AbyssRoomTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssRoomTable)
  self.RepeatableDungeonsBattleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable)
  self.AbyssTargetTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssTargetTaskTable)
  self.AbyssFinishHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ABYSS_FINISH.cmd, self, self.AbyssFinishRsp)
  self.UpdateAbyssProgressHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ABYSS_PROGRESS_UPDATE.cmd, self, self.UpdateAbyssProgressRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_D_AbyssGamplaySystem:OnInitialize(WaitingList)
  if not self.bSelected then
    return
  end
  self.bAbyssPreloadDisposing = false
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTickFast)
  self.OnDungeonBattleStartHandle = self.DungeonProcessSystem:RegisterDungeonBattleStart(self, self.OnDungeonGameplayBattleStart)
  self.OnDungeonBattleEndHandle = self.DungeonProcessSystem:RegisterDungeonBattleEnd(self, self.OnDungeonGameplayBattleEnd)
  self.BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if self.BattleFieldModule == nil then
    _SP.Logger.LogError("[AbyssGameplay]:OnInitialize, BattleFieldModule is nil")
    self:DungeonGameplayExit()
    return
  end
  self.OnBattleFieldAssetsLoadFinishHandle = self.BattleFieldModule:RegisterBattleFieldAssetLoadFinishDelegate(self, self.OnBattleFieldAssetLoadFinish)
  if nil ~= self.CurrentDungeonTableData and nil ~= self.CurrentDungeonTableData.ShowSpotLight then
    local SpotlightModule = _SP.ModuleManager:GetSubModule("SpotLight")
    if nil ~= SpotlightModule then
      SpotlightModule:AddSpotLight(SpotlightModule.SubModuleConfig.SpotLightKey.Abyss, self.CurrentDungeonTableData.ShowSpotLight)
    end
  end
  self.bCollectingWaitingList = true
  self.WaitingListHandle = WaitingList:RegisterWaitingList("AbyssGameplay")
  self:PreloadAllBattleFieldsInCurrentLayer()
  self:SetConfirmAndPause()
  self.bCollectingWaitingList = false
  self:TryEndWaiting()
end

function s_CSM_D_AbyssGamplaySystem:OnCoreTickFast(DeltaTime)
  self:TickAbyssTarget()
  self:TickBattleCheatDialogGuard(DeltaTime)
end

function s_CSM_D_AbyssGamplaySystem:TickAbyssTarget()
  if not self.bTargetTicking or #self.AbyssTargets <= 0 then
    return
  end
  self.ElapsedTime = self.DungeonProcessSystem.DungeonBattleDeltaTime
  while #self.AbyssTargets > 0 do
    local nextTarget = self.AbyssTargets[1]
    if nextTarget.costtime <= self.ElapsedTime then
      table.remove(self.AbyssTargets, 1)
      table.insert(self.FailedTargets, nextTarget.id)
      self.OnAbyssTargetFailed:Broadcast(nextTarget.id)
    else
      break
    end
  end
end

function s_CSM_D_AbyssGamplaySystem:OnUnInitialize()
  local SpotlightModule = _SP.ModuleManager:GetSubModule("SpotLight")
  if nil ~= SpotlightModule then
    SpotlightModule:RemoveSpotLight(SpotlightModule.SubModuleConfig.SpotLightKey.Abyss)
  end
  self.bAbyssPreloadDisposing = true
  self:ReleaseAbyssBattleFieldAssets()
  if nil ~= self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self.AbyssInfo = nil
  self.CurrentDungeonTableData = nil
  self.CurrentBattleID = 0
  self.BattleFieldAssetLoadHandle = -1
  self.CurrentDungeonBattleIDs = {}
  self.CurrentDungeonBattleTableData = nil
  self.AbyssTargets = {}
  self.FailedTargets = {}
  self.bTargetTicking = false
  self.bWaitingSwicthTeam = false
  self.BattleType = _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_ABYSS
  self.NetState = NetworkState.None
  if nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  if self.OnDungeonBattleStartHandle then
    self.DungeonProcessSystem:UnRegisterDungeonBattleStart(self.OnDungeonBattleStartHandle)
    self.OnDungeonBattleStartHandle = nil
  end
  if self.OnDungeonBattleEndHandle then
    self.DungeonProcessSystem:UnRegisterDungeonBattleEnd(self.OnDungeonBattleEndHandle)
    self.OnDungeonBattleEndHandle = nil
  end
  if nil ~= self.RoleManagerCharacterCreateHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RoleManagerCharacterCreateHandle)
    self.RoleManagerCharacterCreateHandle = nil
  end
  if nil ~= self.AbyssFinishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.AbyssFinishHandle)
    self.AbyssFinishHandle = nil
  end
  if nil ~= self.UpdateAbyssProgressHandle then
    _SP.NetWork:UnRegisterNetHandler(self.UpdateAbyssProgressHandle)
    self.UpdateAbyssProgressHandle = nil
  end
  if nil ~= self.WeatherCreateHandle then
    if nil ~= self.WeatherActor then
      self.WeatherActor = nil
    end
    self.WeatherCreateHandle:DestroyInteractingObject()
    self.WeatherCreateHandle = nil
  end
  if self.ConfirmAndPauseModule and self.PauseHandle then
    self.ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
    self.PauseHandle = nil
  end
  if nil ~= self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
  self.WaitingTaskMap = {}
  self.WaitingCount = 0
  self.bCollectingWaitingList = false
  self.bCollectingPrepareTasks = false
  self.BattleFieldModule = nil
  self.ConfirmAndPauseModule = nil
  self.Play_UID = 0
  self:ResetBattleCheatConfirmState()
end

function s_CSM_D_AbyssGamplaySystem:OnActive(WaitingList)
  if self.bSelected then
    self.bTargetTicking = true
    self:StartAbyss()
  end
end

function s_CSM_D_AbyssGamplaySystem:AddWaitingTask(TaskName)
  if nil == TaskName or self.WaitingTaskMap[TaskName] == true then
    return
  end
  self.WaitingTaskMap[TaskName] = true
  self.WaitingCount = self.WaitingCount + 1
  _SP.Logger.Log(string.format("[AbyssGameplay]:AddWaitingTask, task:[%s], count:[%d]", TaskName, self.WaitingCount))
end

function s_CSM_D_AbyssGamplaySystem:EndWaiting(TaskName)
  if nil == TaskName or nil == self.WaitingTaskMap[TaskName] then
    return
  end
  self.WaitingTaskMap[TaskName] = nil
  self.WaitingCount = math.max(0, self.WaitingCount - 1)
  _SP.Logger.Log(string.format("[AbyssGameplay]:EndWaiting, task:[%s], count:[%d]", TaskName, self.WaitingCount))
  self:TryEndWaiting()
end

function s_CSM_D_AbyssGamplaySystem:TryEndWaiting()
  if self.bCollectingWaitingList then
    return
  end
  if self.WaitingListHandle ~= nil and self.WaitingCount <= 0 then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
    _SP.Logger.Log("[AbyssGameplay]:TryEndWaiting, initialize waiting finished")
  end
end

function s_CSM_D_AbyssGamplaySystem:PreloadAllBattleFieldsInCurrentLayer()
  local UniqueEntries = {}
  for RoomIndex, BattleID in pairs(self.CurrentDungeonBattleIDs) do
    local BattleData = self.RepeatableDungeonsBattleTable and self.RepeatableDungeonsBattleTable[BattleID]
    local BattleFieldID = BattleData and BattleData.BattleFieldID
    if nil == BattleFieldID or BattleFieldID <= 0 then
      _SP.Logger.LogError(string.format("[AbyssGameplay]:PreloadAllBattleFieldsInCurrentLayer, invalid config, RoomIndex:[%d], BattleID:[%s], BattleFieldID:[%s]", RoomIndex, tostring(BattleID), tostring(BattleFieldID)))
    else
      local Entry = self.AbyssBattlePreloadByBattleFieldID[BattleFieldID]
      if nil == Entry then
        Entry = {
          BattleFieldID = BattleFieldID,
          BattleIDs = {},
          AssetLoadHandle = nil,
          State = "Pending"
        }
        self.AbyssBattlePreloadByBattleFieldID[BattleFieldID] = Entry
        table.insert(UniqueEntries, Entry)
      end
      table.insert(Entry.BattleIDs, BattleID)
      self.AbyssBattlePreloadByBattleID[BattleID] = Entry
    end
  end
  if #UniqueEntries <= 0 then
    _SP.Logger.LogError("[AbyssGameplay]:PreloadAllBattleFieldsInCurrentLayer, no valid battle field to preload")
    return
  end
  local CurLayerID = self:GetCurAbyssLayerID()
  self:AddWaitingTask("BattleAssets")
  self.AbyssBattlePreloadPendingCount = #UniqueEntries
  for _, Entry in ipairs(UniqueEntries) do
    local AssetLoadHandle = self.BattleFieldModule:LoadBattleFieldAssets(Entry.BattleFieldID, false, nil, "AbyssGameplayModule", _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_ABYSS, CurLayerID)
    if nil ~= AssetLoadHandle and AssetLoadHandle > 0 then
      Entry.AssetLoadHandle = AssetLoadHandle
      Entry.State = "Loading"
      self.AbyssBattlePreloadByHandle[AssetLoadHandle] = Entry
      _SP.Logger.Log(string.format("[AbyssGameplay]:Preload battle field, BattleFieldID:[%d], Handle:[%d]", Entry.BattleFieldID, AssetLoadHandle))
      local bIsLoaded, bIsLoading = self.BattleFieldModule:IsBattleFieldAssetsLoaded(AssetLoadHandle)
      if bIsLoaded then
        self:FinishBattleFieldPreloadEntry(Entry, "Loaded")
      elseif not bIsLoading then
        _SP.Logger.LogError(string.format("[AbyssGameplay]:Preload battle field did not enter loading state, BattleFieldID:[%d], Handle:[%d]", Entry.BattleFieldID, AssetLoadHandle))
        self:FinishBattleFieldPreloadEntry(Entry, "Failed")
      end
    else
      _SP.Logger.LogError(string.format("[AbyssGameplay]:Preload battle field failed, BattleFieldID:[%d], Handle:[%s]", Entry.BattleFieldID, tostring(AssetLoadHandle)))
      self:FinishBattleFieldPreloadEntry(Entry, "Failed")
    end
  end
end

function s_CSM_D_AbyssGamplaySystem:FinishBattleFieldPreloadEntry(Entry, TerminalState)
  if nil == Entry or Entry.State == "Loaded" or Entry.State == "Failed" or Entry.State == "Released" then
    return
  end
  Entry.State = TerminalState
  self.AbyssBattlePreloadPendingCount = math.max(0, self.AbyssBattlePreloadPendingCount - 1)
  _SP.Logger.Log(string.format("[AbyssGameplay]:FinishBattleFieldPreloadEntry, BattleFieldID:[%d], State:[%s], PendingCount:[%d]", Entry.BattleFieldID, TerminalState, self.AbyssBattlePreloadPendingCount))
  if self.AbyssBattlePreloadPendingCount <= 0 then
    self:EndWaiting("BattleAssets")
  end
end

function s_CSM_D_AbyssGamplaySystem:OnBattleFieldAssetLoadFinish(AssetLoadHandle)
  if self.bAbyssPreloadDisposing then
    return
  end
  local Entry = self.AbyssBattlePreloadByHandle[AssetLoadHandle]
  if nil == Entry or Entry.State ~= "Loading" then
    return
  end
  self:FinishBattleFieldPreloadEntry(Entry, "Loaded")
  if self.BattleFieldAssetLoadHandle == AssetLoadHandle and self.AbyssBattlePreloadByBattleID[self.CurrentBattleID] == Entry then
    self:OnCurrentBattleFieldAssetReady(AssetLoadHandle)
  end
end

function s_CSM_D_AbyssGamplaySystem:GetCurrentPreloadedBattleFieldHandle()
  local Entry = self.AbyssBattlePreloadByBattleID[self.CurrentBattleID]
  if nil ~= Entry and Entry.State == "Loaded" and nil ~= Entry.AssetLoadHandle and Entry.AssetLoadHandle > 0 then
    return Entry.AssetLoadHandle
  end
  return -1
end

function s_CSM_D_AbyssGamplaySystem:ReleaseAbyssBattleFieldAssets()
  if self.BattleFieldModule ~= nil and nil ~= self.OnBattleFieldAssetsLoadFinishHandle then
    self.BattleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(self.OnBattleFieldAssetsLoadFinishHandle)
    self.OnBattleFieldAssetsLoadFinishHandle = nil
  end
  if self.BattleFieldModule ~= nil then
    for _, Entry in pairs(self.AbyssBattlePreloadByBattleFieldID) do
      if nil ~= Entry.AssetLoadHandle and Entry.AssetLoadHandle > 0 and Entry.State ~= "Released" then
        self.BattleFieldModule:UnloadBattleFieldAssets(Entry.AssetLoadHandle)
        _SP.Logger.Log(string.format("[AbyssGameplay]:Release battle field, BattleFieldID:[%d], Handle:[%d]", Entry.BattleFieldID, Entry.AssetLoadHandle))
      end
      Entry.State = "Released"
    end
  end
  self.AbyssBattlePreloadByBattleFieldID = {}
  self.AbyssBattlePreloadByBattleID = {}
  self.AbyssBattlePreloadByHandle = {}
  self.AbyssBattlePreloadPendingCount = 0
end

function s_CSM_D_AbyssGamplaySystem:IsAbyssType()
  return self.AbyssInfo ~= nil
end

function s_CSM_D_AbyssGamplaySystem:GetCurrentAbyssInfo()
  if self.AbyssInfo ~= nil and nil ~= self.AbyssInfo.abyss_id and nil ~= self.AbyssInfo.layer and nil ~= self.AbyssInfo.room then
    return self.AbyssInfo.abyss_id, self.AbyssInfo.layer, self.BattleProgress
  else
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:GetCurrentAbyssInfo, invalid AbyssInfo"))
  end
end

function s_CSM_D_AbyssGamplaySystem:PlayScenario()
  if self.CurrentDungeonBattleTableData.ScenarioID ~= nil then
    local ScenarioSubModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
    local ScenarioSystem = ScenarioSubModule and ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
    local PlayerParams = ScenarioSystem.GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = {
      self.CurrentDungeonBattleTableData.ScenarioID
    }
    PlayerParams.FPendingStartHandler = {
      LuaObj = self,
      LuaFun = self.OnScenarioPendingStart
    }
    PlayerParams.FPendingEndHandler = {
      LuaObj = self,
      LuaFun = self.OnScenarioPendingEnd
    }
    PlayerParams.PlayReason = "AbyssGameplaySystem"
    ScenarioSystem:ControllerPlay(PlayerParams)
  else
    self:OnScenarioPendingStart()
    self:OnScenarioPendingEnd()
  end
end

function s_CSM_D_AbyssGamplaySystem:OnScenarioPendingStart()
  self:ClearPreviousBattle()
  self.bInterludePlaying = true
end

function s_CSM_D_AbyssGamplaySystem:OnScenarioPendingEnd()
  self:PrepareForNextBattle()
  _SP.CameraSystem:ResetCameraRotation()
end

function s_CSM_D_AbyssGamplaySystem:ClearPreviousBattle()
  _SP.Logger.Log("[AbyssGameplay]:ClearPreviousBattle")
  if self.CurrentDungeonBattleTableData == nil then
    return
  end
  local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaSystem then
    BattleAreaSystem:DestroyBattleAreaForDungeon(self.CurrentDungeonBattleTableData.BattleAreaID)
  end
end

function s_CSM_D_AbyssGamplaySystem:ClearEnterBattleNPC()
  if not self.DungeonProcessSystem:IsDirectEntryBattle() then
    local FunctionalNPCSystem = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
    if nil ~= FunctionalNPCSystem then
      for i = 1, #self.CurrentDungeonBattleTableData.NPCTemplateID do
        local NPCData = {
          ID = self.CurrentDungeonBattleTableData.NPCTemplateID[i],
          Position = self.CurrentDungeonBattleTableData.NPCLocation[i],
          Rotation = self.CurrentDungeonBattleTableData.NPCRotation[i],
          Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC,
          TemplateID = self.CurrentDungeonBattleTableData.NPCTemplateID[i]
        }
        FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Deactive, NPCData)
        FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, NPCData)
      end
    end
  end
end

function s_CSM_D_AbyssGamplaySystem:GetInteractingObjectSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function s_CSM_D_AbyssGamplaySystem:PrepareForNextBattle()
  _SP.Logger.Log("[AbyssGameplay]:PrepareForNextBattle")
  if self.CurrentDungeonTableData == nil then
    _SP.Logger.LogError("[AbyssGameplay]:PrepareForNextBattle, CurrentDungeonTableData invalid!")
    return
  end
  if nil ~= self.BattleFieldModule then
    self.BattleFieldModule:SetPlayID(self.Play_UID)
  end
  self:MoveCharacterToDefaultLocation()
  if nil ~= self.CurrentDungeonBattleTableData then
    self.bCollectingPrepareTasks = true
    self.BattleFieldAssetLoadHandle = -1
    self.bBattleAreaLoadFinish = false
    self.NPCLoadCount = 0
    self.bWeatherObjectCreatedFinish = true ~= self.CurrentDungeonBattleTableData.EnvironmentControl
    local BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= BattleAreaSystem then
      BattleAreaSystem:CreateBattleAreaForDungeon(self.CurrentDungeonBattleTableData.BattleAreaID, self.CurrentDungeonBattleTableData.BattleFieldID)
    end
    if not self.DungeonProcessSystem:IsDirectEntryBattle() then
      local FunctionalNPCSystem = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
      if nil ~= FunctionalNPCSystem then
        self.NPCLoadCount = #self.CurrentDungeonBattleTableData.NPCTemplateID
        for i = 1, self.NPCLoadCount do
          local NPCData = {
            ID = self.CurrentDungeonBattleTableData.NPCTemplateID[i],
            Position = self.CurrentDungeonBattleTableData.NPCLocation[i],
            Rotation = self.CurrentDungeonBattleTableData.NPCRotation[i],
            Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC,
            TemplateID = self.CurrentDungeonBattleTableData.NPCTemplateID[i]
          }
          local callback = {
            func = self.OnNPCShowFinish,
            object = self
          }
          FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData, callback)
          FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, callback)
        end
      else
        _SP.Logger.LogWarn("[AbyssGameplay]:PrepareForNextBattle, FunctionalNPCModule is nil")
      end
    end
    if true == self.CurrentDungeonBattleTableData.EnvironmentControl then
      local InteractingLoadSystem = self:GetInteractingObjectSystem()
      if nil ~= InteractingLoadSystem then
        self.WeatherLoadHandle = InteractingLoadSystem:LoadInteractingObject(self.SubModuleConfig.WeatherObjectID, self.ParentSubModule.SubModuleConfig.ModuleName)
        self.WeatherLoadHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver)
      else
        _SP.Logger.LogWarn(string.format("[AbyssGameplay]:PrepareForNextBattle, InteractingLoadSystem is invalid"))
      end
    else
      _SP.Logger.Log(string.format("[AbyssGameplay]:no EnvironmentControl"))
    end
    self:PrepareCurrentBattleFieldAssets()
    self.bCollectingPrepareTasks = false
    self:TryLoadingFinish()
  else
    _SP.Logger.LogWarn("[AbyssGameplay]:PrepareForNextBattle, invalid BattleID=", self.CurrentBattleID)
  end
end

function s_CSM_D_AbyssGamplaySystem:PrepareCurrentBattleFieldAssets()
  local Entry = self.AbyssBattlePreloadByBattleID[self.CurrentBattleID]
  if nil ~= Entry and nil ~= Entry.AssetLoadHandle and Entry.AssetLoadHandle > 0 then
    self.BattleFieldAssetLoadHandle = Entry.AssetLoadHandle
    if nil ~= self.DungeonProcessSystem and nil ~= self.DungeonProcessSystem.DungeonInfo then
      self.DungeonProcessSystem.DungeonInfo.BattleAssetLoadHandle = Entry.AssetLoadHandle
    end
    if Entry.State == "Loaded" then
      _SP.Logger.Log(string.format("[AbyssGameplay]:Use preloaded battle field, BattleID:[%d], BattleFieldID:[%d], Handle:[%d]", self.CurrentBattleID, Entry.BattleFieldID, Entry.AssetLoadHandle))
      self:OnCurrentBattleFieldAssetReady(Entry.AssetLoadHandle)
      return
    elseif Entry.State == "Loading" then
      _SP.Logger.Log(string.format("[AbyssGameplay]:Wait preloading battle field, BattleID:[%d], BattleFieldID:[%d], Handle:[%d]", self.CurrentBattleID, Entry.BattleFieldID, Entry.AssetLoadHandle))
      return
    end
  end
  local GameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
  if nil == GameplayFightModule then
    _SP.Logger.LogError("[AbyssGameplay]:PrepareCurrentBattleFieldAssets, GameplayFightModule is nil")
    return
  end
  local CurLayerID = self:GetCurAbyssLayerID()
  _SP.Logger.Log(string.format("[AbyssGameplay]:PrepareCurrentBattleFieldAssets, load on demand, BattleID:[%s], BattleFieldID:[%s], LayerID:[%s]", tostring(self.CurrentBattleID), tostring(self.CurrentDungeonBattleTableData.BattleFieldID), tostring(CurLayerID)))
  self.BattleFieldAssetLoadHandle = GameplayFightModule:LoadBattleAssets(self.CurrentDungeonBattleTableData.BattleFieldID, self, self.OnBattleAreaLoadFinish, true, nil, "AbyssGameplayModule", _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_ABYSS, CurLayerID)
  if nil == self.BattleFieldAssetLoadHandle or self.BattleFieldAssetLoadHandle <= 0 then
    _SP.Logger.LogError(string.format("[AbyssGameplay]:PrepareCurrentBattleFieldAssets, load on demand failed, BattleFieldID:[%s], Handle:[%s]", tostring(self.CurrentDungeonBattleTableData.BattleFieldID), tostring(self.BattleFieldAssetLoadHandle)))
  elseif nil ~= self.BattleFieldModule then
    local bIsLoaded = self.BattleFieldModule:IsBattleFieldAssetsLoaded(self.BattleFieldAssetLoadHandle)
    if bIsLoaded then
      self:OnCurrentBattleFieldAssetReady(self.BattleFieldAssetLoadHandle)
    end
  end
end

function s_CSM_D_AbyssGamplaySystem:OnCurrentBattleFieldAssetReady(AssetLoadHandle)
  if nil == AssetLoadHandle or AssetLoadHandle <= 0 or self.BattleFieldAssetLoadHandle ~= AssetLoadHandle then
    return
  end
  self.bBattleAreaLoadFinish = true
  if nil ~= self.DungeonProcessSystem and nil ~= self.DungeonProcessSystem.DungeonInfo then
    self.DungeonProcessSystem.DungeonInfo.BattleAssetLoadHandle = AssetLoadHandle
  end
  self:TryLoadingFinish()
end

function s_CSM_D_AbyssGamplaySystem:OnBattleAreaLoadFinish(BattleFieldID, AssetLoadHandle)
  if self.BattleFieldAssetLoadHandle == AssetLoadHandle then
    _SP.Logger.Log("[AbyssGameplay]:OnBattleAreaLoadFinish, BattleFieldID=%s, AssetLoadHandle=%s", tostring(BattleFieldID), tostring(AssetLoadHandle))
    self:OnCurrentBattleFieldAssetReady(AssetLoadHandle)
  end
end

function s_CSM_D_AbyssGamplaySystem:OnNPCShowFinish(NPCID, InteractingObjectID)
  _SP.Logger.Log("[AbyssGameplay]:OnNPCShowFinish, NPCID=", NPCID)
  local InteractingSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  if nil ~= InteractingSubModule and nil ~= InteractingObjectID then
    InteractingSubModule:RegisterAlwaysTick(InteractingObjectID)
  end
  self.NPCLoadCount = self.NPCLoadCount - 1
  self:TryLoadingFinish()
end

function s_CSM_D_AbyssGamplaySystem:OnCharacterCreated()
  _SP.Logger.Log(string.format("[AbyssGameplay]:OnCharacterCreated"))
  self.bWaitingSwicthTeam = false
  self:TryLoadingFinish()
end

function s_CSM_D_AbyssGamplaySystem:OnInteractingObjectLoadOver(InteractingObjectID)
  _SP.Logger.Log(string.format("[AbyssGameplay]:OnInteractingObjectLoadOver"))
  if self.WeatherLoadHandle ~= nil and self.SubModuleConfig.WeatherObjectID == InteractingObjectID then
    self.WeatherLoadHandle.OnLoadingOver:UnBind()
    local LocationUE = _SP.TypeConversion:NewTransform(_SP.BaseType.FVector:new(0, 0, 0), _SP.BaseType.FRotator:new(0, 0, 0))
    self.WeatherCreateHandle = self.WeatherLoadHandle:CreateLoadedInteractingObject(LocationUE, 0, false)
    self.WeatherCreateHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver)
  end
end

function s_CSM_D_AbyssGamplaySystem:OnInteractingObjectCreateOver(InteractingObjectInstanceID)
  self.bWeatherObjectCreatedFinish = true
  self.WeatherCreateHandle.Delegate_OnInteractingCreateOver:UnBind()
  self.WeatherActor = self.WeatherCreateHandle:GetInteractingObjectActor(InteractingObjectInstanceID)
  self:TryLoadingFinish()
end

function s_CSM_D_AbyssGamplaySystem:SwitchWeatherToNormal()
  if self.WeatherActor ~= nil then
    _SP.Logger.Log(string.format("[AbyssGameplay]:SwitchWeatherToNormal"))
    self.WeatherActor:DisableThunder()
    self.WeatherActor:DisableFog()
  end
end

function s_CSM_D_AbyssGamplaySystem:SwitchWeatherToBattle()
  if self.WeatherActor ~= nil then
    _SP.Logger.Log(string.format("[AbyssGameplay]:SwitchWeatherToBattle"))
    self.WeatherActor:EnableThunder()
    self.WeatherActor:EnableFog()
  end
  self:ClearEnterBattleNPC()
end

function s_CSM_D_AbyssGamplaySystem:TryLoadingFinish()
  if self.bCollectingPrepareTasks then
    return
  end
  if self.bBattleAreaLoadFinish == true and (self.NPCLoadCount <= 0 or self.DungeonProcessSystem:IsDirectEntryBattle()) and true == self.bWeatherObjectCreatedFinish and self.bWaitingSwicthTeam == false then
    if true == self.bInterludePlaying then
      self.bInterludePlaying = false
    end
    self.DungeonProcessSystem:DungeonGameplayPrepareReady()
    self:ResumePlayerInput()
    if self.DungeonProcessSystem:IsDirectEntryBattle() then
      self.DungeonProcessSystem:StartDungeonBattle()
    end
  end
end

function s_CSM_D_AbyssGamplaySystem:MoveCharacterToDefaultLocation()
  _SP.Logger.Log("[AbyssGameplay]:MoveCharacterToDefaultLocation")
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  local TransmitSystemModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil == WorldRegionModule or nil == TransmitSystemModule then
    _SP.Logger.Log(string.format("[AbyssGameplay]:MoveCharacterToDefaultLocation, Module miss!"))
    return
  end
  local MapData = WorldRegionModule:GetCurrentMapData()
  local Transform = _SP.TypeConversion.NewTransform(MapData.DefaultPos, MapData.DefaultRot)
  _SP.Logger.Log(string.format("[AbyssGameplay]:MoveCharacter,Pos:x:[%s],y:[%s],z:[%s]", MapData.DefaultPos.x, MapData.DefaultPos.y, MapData.DefaultPos.z))
  _SP.Logger.Log(string.format("[AbyssGameplay]:MoveCharacter,Rot,pitch:[%s],yaw:[%s],roll:[%s]", MapData.DefaultRot.pitch, MapData.DefaultRot.yaw, MapData.DefaultRot.roll))
  local transmitOpts = {bPlayFadeIn = false}
  TransmitSystemModule:TransmitByTransform(Transform, transmitOpts)
end

function s_CSM_D_AbyssGamplaySystem:OnDungeonGameplayBattleStart()
  self.OnAbyssBattleStart:Broadcast()
  self:SwitchWeatherToBattle()
end

function s_CSM_D_AbyssGamplaySystem:OnDungeonGameplayBattleEnd()
  self.OnAbyssBattleEnd:Broadcast(self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS)
  self:SwitchWeatherToNormal()
end

function s_CSM_D_AbyssGamplaySystem:SetConfirmAndPause()
  self.ConfirmAndPauseModule = self.ParentSubModule:GetOtherSubModule("ConfirmAndPause")
  if self.ConfirmAndPauseModule ~= nil then
    local PopupDialogParams = {
      PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.Abyss,
      LuaObject = self,
      BattlePauseParamFunc = self.GetPauseParam,
      PauseButtonCallback = self.PauseButtonCallBack
    }
    self.PauseHandle = self.ConfirmAndPauseModule:SetPauseParam(PopupDialogParams)
  end
end

function s_CSM_D_AbyssGamplaySystem:GetPauseParam()
  return self.DungeonProcessSystem.Battle_UID, self.DungeonProcessSystem.BattleType, self.CurrentDungeonBattleTableData.BattleFieldID
end

function s_CSM_D_AbyssGamplaySystem:PauseButtonCallBack(PauseButtonEnum)
  if PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Continue then
    _SP.Logger.Log("[AbyssGameplay]:PauseButtonCallBack, Continue")
  elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Rechallenge then
    _SP.Logger.Log("[AbyssGameplay]:PauseButtonCallBack, Rechallenge")
    self.DungeonProcessSystem:ReChallenge()
  elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Save then
    _SP.Logger.Log("[AbyssGameplay]:PauseButtonCallBack, Save")
    self:DungeonGameplayExit()
  elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    _SP.Logger.Log("[AbyssGameplay]:PauseButtonCallBack, Quit")
    self.DungeonProcessSystem:MidwayQuit()
  end
end

function s_CSM_D_AbyssGamplaySystem:RequestRechallenge()
  if self.AbyssInfo == nil or nil == self.AbyssInfo.abyss_id or nil == self.AbyssInfo.layer then
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:RequestRechallenge, invalid info"))
    self:DungeonGameplayExit()
    return
  end
  _SP.Logger.Log("[AbyssGameplay]:RequestRechallenge")
  local AbyssModule = _SP.ModuleManager:GetSubModule("AbyssSystem")
  if nil ~= AbyssModule then
    AbyssModule:ReqEnterAbyss(self.AbyssInfo.abyss_id, self.AbyssInfo.layer, 1)
  end
end

function s_CSM_D_AbyssGamplaySystem:DealAbyssPrepare()
  _SP.Logger.Log("[AbyssGameplay]:DealAbyssPrepare")
  if self.bPlayScenario then
    self:PlayScenario()
  else
    self:PrepareForNextBattle()
  end
end

function s_CSM_D_AbyssGamplaySystem:StartAbyss()
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType ~= _SP.CommonDefine.ModuleType.Dungeon then
    return
  end
  self:ResetBattleCheatConfirmState()
  local LuaParam = {
    LuaObj = self,
    Type = self.SubModuleConfig.DungeonProcessOverrideLayer.Runtime,
    PrepareFunc = self.DealAbyssPrepare,
    SettlementFunc = self.DealAbyssSettlement,
    ExitFunc = self.DungeonGameplayExit,
    LeaveBattleReqFunc = self.DealAbyssLeaveBattleReq
  }
  self.DungeonProcessSystem:StartRepeatableDungeon(LuaParam)
end

function s_CSM_D_AbyssGamplaySystem:DealAbyssLeaveBattleReq(Body)
  local ResultType = self.DungeonProcessSystem.BattleResultType
  local ResultEnum = _SP.MsgEnum.EBattleResultType
  local bHandled = false
  if ResultType ~= ResultEnum.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL and ResultType ~= ResultEnum.ENM_BATTLE_RESULT_TYPE_RECHALLENGE then
    local BattleCommon = _SP.ModuleManager and _SP.ModuleManager:GetSubModule("BattleCommon")
    bHandled = nil ~= BattleCommon and BattleCommon:SendLeaveBattleAfterVerifyLogFlush(Body) == true
  end
  _SP.Logger.Log(string.format("[AbyssGameplay]:DealAbyssLeaveBattleReq, battle_uid=%s, result=%s, wait_verify_log=%s", tostring(Body and Body.battle_uid), tostring(ResultType), tostring(bHandled)))
  return bHandled
end

function s_CSM_D_AbyssGamplaySystem:GetTotalElapsedTimeMS()
  local CostTime = 0
  for _, v in pairs(self.AbyssInfo.finish_time) do
    CostTime = CostTime + v
  end
  return CostTime
end

function s_CSM_D_AbyssGamplaySystem:GetAbyssBattleTime()
  local Res = 0
  for _, BattleID in pairs(self.CurrentDungeonBattleIDs) do
    Res = Res + self.RepeatableDungeonsBattleTable[BattleID].LimitTime
  end
  return Res
end

function s_CSM_D_AbyssGamplaySystem:UpdateDungeonInfo()
  local InfoRequiredByProcess = {
    BattleID = self.CurrentBattleID,
    DungeonID = self:GetCurAbyssLayerID(),
    DungeonType = 1,
    MonsterLevel = self.CurrentRoomInfo.MonsterLevelID,
    DungeonTime = self.CurrentDungeonTableData.DungeonTime or 1800,
    BattleFieldID = self.CurrentDungeonBattleTableData.BattleFieldID or 0,
    BattleAssetLoadHandle = self:GetCurrentPreloadedBattleFieldHandle(),
    BattleAreaID = self.CurrentDungeonBattleTableData.BattleAreaID,
    LimitTime = self:GetAbyssBattleTime(),
    BattleStartTime = self:GetTotalElapsedTimeMS() / 1000,
    MonsterAttributeScaleID = self.CurrentRoomInfo.AttributeID,
    MonsterAttributeRateMap = UE.TMap(0, 0),
    AffixID = self.CurrentRoomInfo.AffixID or 0,
    BattleType = self.BattleType,
    IsDirectEntryBattle = false
  }
  self.DungeonProcessSystem:UpdateDungeonInfo(InfoRequiredByProcess)
  self.OnAbyssProcessUpdate:Broadcast()
end

function s_CSM_D_AbyssGamplaySystem:DungeonsEnterAlready(msg)
  if msg and 0 == msg.result and 2 == msg.cur_system then
    _SP.Logger.Log(string.format("[AbyssGameplay]:DungeonsEnterAlready"))
    self.bSelected = true
    self:SetCurrentAbyssData(msg)
    self:UpdateDungeonInfo()
  end
end

function s_CSM_D_AbyssGamplaySystem:SetCurrentAbyssData(msg)
  if msg.abyss_info == nil then
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:SetCurrentAbyssData, abyss_info is nil"))
    return
  end
  if nil == self.AbyssLayerTable or nil == self.AbyssRoomTable or nil == self.RepeatableDungeonsBattleTable then
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:SetCurrentAbyssData, AbyssDataTable is nil"))
    return
  end
  if nil ~= msg.abyss_info.play_id then
    self.Play_UID = msg.abyss_info.play_id
  end
  _SP.Logger.Log(string.format("[AbyssGameplay]:SetCurrentAbyssData, AbyssID=%d, LayerIndex=%d, RoomIndex=%d", msg.abyss_info.abyss_id, msg.abyss_info.layer, msg.abyss_info.room))
  self.AbyssInfo = msg.abyss_info
  for _, LayerInfo in pairs(self.AbyssLayerTable) do
    if LayerInfo.LayerIndex == self.AbyssInfo.layer and LayerInfo.AbyssID == self.AbyssInfo.abyss_id then
      self.CurrentDungeonTableData = LayerInfo
      self.CurrentDungeonBattleIDs = {}
      if nil ~= self.AbyssRoomTable then
        for RoomIndex, RoomID in pairs(LayerInfo.RoomID) do
          self.CurrentDungeonBattleIDs[RoomIndex] = self.AbyssRoomTable[RoomID].BattleID
        end
      end
      for _, TargetID in pairs(LayerInfo.TargetTasks) do
        table.insert(self.AbyssTargets, {
          id = TargetID,
          costtime = self.AbyssTargetTable[TargetID].CostTime
        })
      end
      table.sort(self.AbyssTargets, function(a, b)
        return a.costtime < b.costtime
      end)
    end
  end
  if nil ~= self.CurrentDungeonBattleIDs[self.AbyssInfo.room] then
    self.BattleProgress = self.AbyssInfo.room
    self.CurrentBattleID = self.CurrentDungeonBattleIDs[self.BattleProgress]
    self.CurrentRoomInfo = self.AbyssRoomTable[self.CurrentDungeonTableData.RoomID[self.BattleProgress]]
    if nil ~= self.RepeatableDungeonsBattleTable[self.CurrentBattleID] then
      self.CurrentDungeonBattleTableData = self.RepeatableDungeonsBattleTable[self.CurrentBattleID]
    else
      _SP.Logger.LogWarn(string.format("[AbyssGameplay]:SetCurrentAbyssData, invalid abyss battleid,AbyssID:%d, LayerIndex:%d, RoomIndex:%d", msg.abyss_info.abyss_id, msg.abyss_info.layer, msg.abyss_info.room))
    end
  else
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:SetCurrentAbyssData, do not exist roomindex:[%d]", self.AbyssInfo.room))
  end
end

function s_CSM_D_AbyssGamplaySystem:PausePlayerInput()
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.ConfirmAndPauseUI, PauseUIDisableReason)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return
  end
  _SP.Logger.Log(string.format("[AbyssGameplay]:PausePlayerInput"))
  RoleManager:SetCharacterSwitchDisabled(true, "AbyssSwitchRoom")
  RoleManager:SetCharacterInoperable(true, "AbyssSwitchRoom")
end

function s_CSM_D_AbyssGamplaySystem:ResumePlayerInput()
  if self.AbyssTransitionID then
    _SP.UIManager:EndTransition(self.AbyssTransitionID, nil, "AbyssGameplay:OnLeaveBattleField")
  end
  _SP.Logger.Log(string.format("[AbyssGameplay]:ResumePlayerInput, close transition ui"))
  _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.ConfirmAndPauseUI, PauseUIDisableReason)
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    return
  end
  _SP.Logger.Log(string.format("[AbyssGameplay]:ResumePlayerInput"))
  RoleManager:SetCharacterSwitchDisabled(false, "AbyssSwitchRoom")
  RoleManager:SetCharacterInoperable(false, "AbyssSwitchRoom")
end

function s_CSM_D_AbyssGamplaySystem:DealAbyssSettlement()
  _SP.Logger.Log("[AbyssGameplay]:DealAbyssSettlement, battle result type:[%d]", self.DungeonProcessSystem.BattleResultType)
  self.DungeonProcessSystem.bVictory = self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS
  if self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self:ApplyTransitionBetweenRooms()
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
    self:DealAbyssFinish(_SP.MsgEnum.EnmAbyssFinishReason.ENM_ABYSS_FINISH_REASON_NORMAL)
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL then
    self:DealAbyssFinish(_SP.MsgEnum.EnmAbyssFinishReason.ENM_ABYSS_FINISH_REASON_NORMAL)
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
    self:DealAbyssFinish(_SP.MsgEnum.EnmAbyssFinishReason.ENM_ABYSS_FINISH_REASON_GIVE_UP)
  elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_RECHALLENGE then
    self:DealAbyssFinish(_SP.MsgEnum.EnmAbyssFinishReason.ENM_ABYSS_FINISH_REASON_REPLAY)
  else
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:DealAbyssSettlement, invalid battle result type:[%d]", self.DungeonProcessSystem.BattleResultType))
    self:DungeonGameplayExit()
  end
end

function s_CSM_D_AbyssGamplaySystem:ApplyTransitionBetweenRooms()
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.ConfirmAndPauseUI, PauseUIDisableReason)
  if self.BattleProgress < #self.CurrentDungeonBattleIDs and self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    _SP.Logger.Log(string.format("[AbyssGameplay]:ApplyTransitionBetweenRooms, exit next room"))
    self.AbyssTransitionID = _SP.UIManager:StartTransition(_SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.Bird, nil, "AbyssGameplay:EnterBattleField")
    if self.AbyssTransitionID then
      _SP.UIManager:SetTransitionDelegate(self.AbyssTransitionID, self, self.UpdateAbyssProgressReq, nil)
    end
  else
    _SP.Logger.Log(string.format("[AbyssGameplay]:ApplyTransitionBetweenRooms, not exit next room"))
    self:UpdateAbyssProgressReq()
  end
end

function s_CSM_D_AbyssGamplaySystem:SendRequestCurTeamData()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule ~= nil then
    self.PlayerDetailDataModule:SendRequestCurTeamData()
  else
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:SendRequestCurTeamData, invalid PlayerDetailDataModule"))
  end
end

function s_CSM_D_AbyssGamplaySystem:UpdateAbyssProgressReq()
  self:PausePlayerInput()
  self.bWaitingSwicthTeam = true
  local CurAbyssID, CurLayerIndex, CurRoomIndex = self:GetCurrentAbyssInfo()
  local CostTime = math.tointeger(math.floor(self.DungeonProcessSystem.DungeonBattleDeltaTime * 1000 + 0.5)) - self:GetTotalElapsedTimeMS()
  local PrepareTimeMS = math.floor(_SP.CommonDefine.StartBattlePrepareTime * 1000 + 0.5)
  CostTime = math.max(PrepareTimeMS, CostTime)
  table.insert(self.AbyssInfo.finish_time, CostTime)
  if nil ~= CurAbyssID and nil ~= CurLayerIndex and nil ~= CurRoomIndex then
    local body = {
      abyss_id = CurAbyssID,
      layer = CurLayerIndex,
      room = CurRoomIndex,
      finish_time = CostTime
    }
    if _SP.NetWork:IsNetMode() then
      self.NetState = NetworkState.UpdateProgress
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ABYSS_PROGRESS_UPDATE, body, false)
      _SP.Logger.Log(string.format("[AbyssGameplay]:UpdateAbyssProgressReq, current AbyssID:%d, LayerIndex:%d, RoomIndex:%d", CurAbyssID, CurLayerIndex, CurRoomIndex))
    end
  else
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:UpdateAbyssProgressReq, invalid abyss info"))
  end
end

function s_CSM_D_AbyssGamplaySystem:UpdateAbyssProgressRsp(msg)
  self.NetState = NetworkState.None
  if msg and 0 == msg.result then
    _SP.Logger.Log(string.format("[AbyssGameplay]:UpdateAbyssProgressRsp, battle result:%d", self.DungeonProcessSystem.BattleResultType))
    if self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
      self:UpdateCurrentAbyssData()
      self.DungeonProcessSystem.bVictory = true
      if self.BattleProgress > #self.CurrentDungeonBattleIDs then
        self:DealAbyssFinish()
      else
        if msg.play_id ~= nil then
          self.Play_UID = msg.play_id
        end
        self:SendRequestCurTeamData()
        self:StartAbyss()
      end
    elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
      self.DungeonProcessSystem.bVictory = false
      self:DealAbyssFinish()
    elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL then
      self.DungeonProcessSystem.bVictory = false
      self:DealAbyssFinish()
    elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
      self.DungeonProcessSystem.bVictory = false
      self:DealAbyssFinish()
    end
  else
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:UpdateAbyssProgressRsp error code:%d", msg.result))
    self:DungeonGameplayExit()
  end
end

function s_CSM_D_AbyssGamplaySystem:UpdateCurrentAbyssData()
  local _, _, CurrentRoomIndex = self:GetCurrentAbyssInfo()
  if nil ~= CurrentRoomIndex then
    self.BattleProgress = CurrentRoomIndex + 1
    if self.BattleProgress <= #self.CurrentDungeonBattleIDs and nil ~= self.CurrentDungeonBattleIDs[self.BattleProgress] then
      self.CurrentBattleID = self.CurrentDungeonBattleIDs[self.BattleProgress]
      self.CurrentRoomInfo = self.AbyssRoomTable[self.CurrentDungeonTableData.RoomID[self.BattleProgress]]
      self.bPlayScenario = true
      if nil ~= self.RepeatableDungeonsBattleTable[self.CurrentBattleID] then
        self.CurrentDungeonBattleTableData = self.RepeatableDungeonsBattleTable[self.CurrentBattleID]
      end
      self:UpdateDungeonInfo()
    end
  end
end

function s_CSM_D_AbyssGamplaySystem:DealAbyssFinish(FinishReason)
  self.bTargetTicking = false
  if not self.DungeonProcessSystem.bVictory then
    local battleField = _SP.ModuleManager.CurrentModule:GetSubModule("BattleFieldModule")
    if nil ~= battleField then
      battleField:EndCurrentBattle()
    end
  end
  self:AbyssFinishReq(FinishReason)
end

function s_CSM_D_AbyssGamplaySystem:AbyssFinishReq(FinishReason)
  if self.AbyssInfo == nil or nil == self.AbyssInfo.abyss_id then
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:AbyssFinishReq, invalid info"))
    return
  end
  local FinishedTask = {}
  if self.DungeonProcessSystem.bVictory then
    for _, v in pairs(self.AbyssTargets) do
      table.insert(FinishedTask, v.id)
    end
  end
  local Body = {
    abyss_id = self.AbyssInfo.abyss_id,
    task_finish = FinishedTask,
    is_win = self.DungeonProcessSystem.bVictory,
    finish_reason = FinishReason
  }
  if _SP.NetWork:IsNetMode() then
    self.NetState = NetworkState.Finish
    self.CachedFinishReason = FinishReason
    _SP.Logger.Log("[AByssGameplay]:abyss finish request")
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ABYSS_FINISH, Body, false)
  end
end

function s_CSM_D_AbyssGamplaySystem:AbyssFinishRsp(msg)
  self.NetState = NetworkState.None
  if nil == msg or nil == msg.result then
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:AbyssFinishRsp, msg is invalid"))
    self:DungeonGameplayExit()
    return
  end
  if 0 == msg.result then
    if self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
      _SP.SystemFunctionController:SwitchMutexGroup("AbyssSettlementUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "bIsSuccess", true, false)
      _SP.Logger.Log(string.format("[AbyssGameplay]:AbyssFinishRsp, victory"))
    elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
      local CurLayerID = self:GetCurAbyssLayerID()
      local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable, CurLayerID)
      local Tips
      if Config and Config.BuffDesc then
        Tips = Config.BuffDesc[1]
      end
      local Param = {
        ID = _SP.DataManager.DataEnumTypeConfig.CommonFailType.Abyss,
        Tips = Tips,
        BtnParams = {
          {
            Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Exit,
            Luaobject = self,
            Callback = self.ClickExitCallback
          },
          {
            Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Retry,
            Luaobject = self,
            Callback = self.ClickRebirthCallback
          }
        }
      }
      self.DeathUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("DeathUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "DeathUI", Param)
      if not self.DeathUIHandle then
        _SP.Logger.LogWarn(string.format("[AbyssGameplay]:AbyssFinishRsp, dead open failed"))
        self:ClickExitCallback()
        return
      end
      _SP.Logger.Log(string.format("[AbyssGameplay]:AbyssFinishRsp, dead failed"))
    elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL then
      local CurLayerID = self:GetCurAbyssLayerID()
      local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable, CurLayerID)
      local Tips
      if Config and Config.BuffDesc then
        Tips = Config.BuffDesc[1]
      end
      local Param = {
        ID = _SP.DataManager.DataEnumTypeConfig.CommonFailType.Abyss,
        Tips = Tips,
        BtnParams = {
          {
            Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Exit,
            Luaobject = self,
            Callback = self.ClickExitCallback
          },
          {
            Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Retry,
            Luaobject = self,
            Callback = self.ClickRebirthCallback
          }
        }
      }
      self.DeathUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("DeathUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "DeathUI", Param)
      if not self.DeathUIHandle then
        _SP.Logger.LogWarn(string.format("[AbyssGameplay]:AbyssFinishRsp, timeout open failed"))
        self:ClickExitCallback()
        return
      end
      _SP.Logger.Log(string.format("[AbyssGameplay]:AbyssFinishRsp, timeout failed"))
    elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
      self:DungeonGameplayExit()
      _SP.Logger.Log(string.format("[AbyssGameplay]:AbyssFinishRsp, force failed"))
    elseif self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_RECHALLENGE then
      _SP.Logger.Log(string.format("[AbyssGameplay]:AbyssFinishRsp, rechallenge"))
      self:RequestRechallenge()
    else
      _SP.Logger.LogWarn(string.format("[AbyssGameplay]:unknown result type:[%d]", self.DungeonProcessSystem.BattleResultType))
      self:DungeonGameplayExit()
    end
  else
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:AbyssFinishRsp, invalid result:[%d]", msg.result))
    self:DungeonGameplayExit()
  end
end

function s_CSM_D_AbyssGamplaySystem:GetCurAbyssLayerID()
  local P_AbyssLayerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable)
  if not P_AbyssLayerTable then
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:GetCurAbyssLayerID, P_AbyssLayerTable is nil"))
    return
  end
  local AbyssID, LayerIndex, RoomIndex = self:GetCurrentAbyssInfo()
  for TempLayerID, Config in pairs(P_AbyssLayerTable) do
    if AbyssID == Config.AbyssID and LayerIndex == Config.LayerIndex then
      return TempLayerID
    end
  end
end

function s_CSM_D_AbyssGamplaySystem:ClickExitCallback()
  local AbyssSystemModule = self:GetOtherSubModule("AbyssSystem")
  if not AbyssSystemModule then
    _SP.Logger.LogWarn(string.format("[AbyssGameplay]:ClickExitCallback, AbyssSystemModule is nil"))
    return
  end
  AbyssSystemModule:LeaveAbyss(false)
  if self.DeathUIHandle then
    self.DeathUIHandle:OnSystemExit()
    self.DeathUIHandle = nil
  end
end

function s_CSM_D_AbyssGamplaySystem:ClickRebirthCallback()
  local AbyssID, LayerIndex, RoomIndex = self:GetCurrentAbyssInfo()
  _SP.SystemFunctionController:SwitchMutexGroup("AbyssFormation", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {AbyssID = AbyssID, LayerIndex = LayerIndex}, false)
end

function s_CSM_D_AbyssGamplaySystem:DungeonGameplayExit(LeaveBattleRspMsg)
  if self.bWaitingBattleCheatConfirm then
    _SP.Logger.Log("[AbyssGameplay]:Exit deferred, waiting battle cheat dialog confirm")
    return
  end
  if nil ~= LeaveBattleRspMsg and self:TryShowBattleCheatErrorDialog(LeaveBattleRspMsg.ret) then
    return
  end
  if self.DungeonProcessSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_RECHALLENGE then
    _SP.Logger.Log(string.format("[AbyssGameplay]:Exit, reason:rechallenge"))
    self:DealAbyssSettlement()
  else
    _SP.Logger.Log(string.format("[AbyssGameplay]:Exit, reason:force exit"))
    self:TravelBackToWorld()
  end
end

function s_CSM_D_AbyssGamplaySystem:TravelBackToWorld()
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.LogFormat("[AbyssGameplay]:DoDungeonExit, back to mapid=%d", FinishEnterMapMsg.world_map_id)
    WorldRegionModule:TravelToMapFormal(FinishEnterMapMsg.world_map_id, true, true, self, self.OnTravelToMap)
  end
end

function s_CSM_D_AbyssGamplaySystem:OnTravelToMap()
  if self.AbyssInfo ~= nil and nil ~= self.AbyssInfo.abyss_id then
    _SP.SystemFunctionController:SetSystemParam("AbyssAutoOpen_Main", self.AbyssInfo.abyss_id .. "#")
  end
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.LogFormat("[AbyssGameplay]:OnTravelToMap, back to mapid=%d", FinishEnterMapMsg.world_map_id)
    WorldRegionModule:ReleaseHoldForTravelToMap(FinishEnterMapMsg.world_map_id)
  end
end

function s_CSM_D_AbyssGamplaySystem:OnEstablish()
  if self.NetState == NetworkState.UpdateProgress then
    _SP.Logger.Log("[AbyssGameplay]:on establish,updateprogress")
    self:UpdateAbyssProgressReq()
  elseif self.NetState == NetworkState.Finish then
    _SP.Logger.Log("[AbyssGameplay]:on establish,finish")
    self:AbyssFinishReq(self.CachedFinishReason)
  end
end

function s_CSM_D_AbyssGamplaySystem:ResetBattleCheatConfirmState()
  self.bWaitingBattleCheatConfirm = false
  self.bBattleCheatDialogShown = false
  self.BattleCheatDialogOpenElapsed = 0
end

function s_CSM_D_AbyssGamplaySystem:GetBattleCheatDialogWidget()
  local PopupModule = self:GetOtherSubModule("Popup")
  local ViewModel = PopupModule and PopupModule.GetViewModel and PopupModule:GetViewModel()
  local DialogName = PopupModule and PopupModule.DefaultSubPopupType or "UMG_Popup_Dialog"
  local DialogWidget = ViewModel and ViewModel.GetWidgetLuaObject and ViewModel:GetWidgetLuaObject(DialogName)
  return PopupModule, DialogWidget
end

function s_CSM_D_AbyssGamplaySystem:IsOwnBattleCheatDialogShowing()
  local _, DialogWidget = self:GetBattleCheatDialogWidget()
  return nil ~= DialogWidget and DialogWidget.bIsShow == true and DialogWidget.confirmCallBack == self.OnBattleCheatDialogConfirm and DialogWidget.luaObject == self
end

function s_CSM_D_AbyssGamplaySystem:IsCommonDialogGroupPending()
  local Controller = _SP.SystemFunctionController or self:GetOtherSubModule("SystemFunctionController")
  if nil == Controller then
    return false
  end
  if Controller.IsGroupSwitching and Controller:IsGroupSwitching("CommonDialog") then
    return true
  end
  local SwitchState = Controller.Config and Controller.Config.SwitchState
  if Controller.GetGroupState and SwitchState and nil ~= SwitchState.None then
    return Controller:GetGroupState("CommonDialog") ~= SwitchState.None
  end
  return false
end

function s_CSM_D_AbyssGamplaySystem:TickBattleCheatDialogGuard(DeltaTime)
  if not self.bWaitingBattleCheatConfirm then
    return
  end
  if self:IsOwnBattleCheatDialogShowing() then
    self.bBattleCheatDialogShown = true
    return
  end
  if self.bBattleCheatDialogShown then
    _SP.Logger.LogWarn("[AbyssGameplay]:BattleCheatErrorDialog dismissed or preempted without confirm, fallback to travel back to world, battle_uid=%s", tostring(self.DungeonProcessSystem.Battle_UID))
    self:ResetBattleCheatConfirmState()
    self:TravelBackToWorld()
    return
  end
  self.BattleCheatDialogOpenElapsed = self.BattleCheatDialogOpenElapsed + (DeltaTime or 0)
  local bGroupPending = self:IsCommonDialogGroupPending()
  if not bGroupPending or self.BattleCheatDialogOpenElapsed >= BattleCheatDialogOpenTimeout then
    _SP.Logger.LogWarn("[AbyssGameplay]:BattleCheatErrorDialog failed to appear, elapsed=%.2fs, pending=%s, fallback to travel back to world, battle_uid=%s", self.BattleCheatDialogOpenElapsed, tostring(bGroupPending), tostring(self.DungeonProcessSystem.Battle_UID))
    self:ResetBattleCheatConfirmState()
    self:TravelBackToWorld()
  end
end

function s_CSM_D_AbyssGamplaySystem:TryShowBattleCheatErrorDialog(ErrCode)
  if not IsBattleCheatErrCode(ErrCode) then
    return false
  end
  if self.bWaitingBattleCheatConfirm then
    _SP.Logger.LogWarn("[AbyssGameplay]:BattleCheatErrorDialog already pending, errcode=%d, battle_uid=%s", ErrCode, tostring(self.DungeonProcessSystem.Battle_UID))
    return true
  end
  local PopupModule, DialogWidget = self:GetBattleCheatDialogWidget()
  local PopupSystem = PopupModule and PopupModule:GetSubModuleSystem("PopupSystem")
  _SP.Logger.LogWarn("[AbyssGameplay]:BattleCheatErrorDialog, errcode=%d, battle_uid=%s, popup=%s, widget=%s, guard_tick=%s", ErrCode, tostring(self.DungeonProcessSystem.Battle_UID), tostring(nil ~= PopupSystem), tostring(nil ~= DialogWidget), tostring(nil ~= self.FastTickHandle))
  if nil == PopupModule or nil == PopupSystem or nil == DialogWidget or nil == self.FastTickHandle then
    return false
  end
  self.bWaitingBattleCheatConfirm = true
  self.bBattleCheatDialogShown = false
  self.BattleCheatDialogOpenElapsed = 0
  local DialogArgs = {
    title = GetTransTextOrNil(BattleCheatDialogTitleID) or "",
    content = ResolveBattleCheatErrorText(PopupModule, ErrCode),
    confirmCallBack = self.OnBattleCheatDialogConfirm,
    luaObject = self,
    isNotShowClose = true,
    isDisableQuickKeyClose = true
  }
  PopupSystem:OnOpenDialog(DialogArgs)
  local bShowing = self:IsOwnBattleCheatDialogShowing()
  if bShowing or self:IsCommonDialogGroupPending() then
    self.bBattleCheatDialogShown = bShowing
    self.bTargetTicking = false
    return true
  end
  _SP.Logger.LogWarn("[AbyssGameplay]:BattleCheatErrorDialog open rejected, rollback wait state, errcode=%d, battle_uid=%s", ErrCode, tostring(self.DungeonProcessSystem.Battle_UID))
  self:ResetBattleCheatConfirmState()
  return false
end

function s_CSM_D_AbyssGamplaySystem:OnBattleCheatDialogConfirm()
  _SP.Logger.Log("[AbyssGameplay]:BattleCheatDialogConfirm, travel back to world")
  self:ResetBattleCheatConfirmState()
  self:TravelBackToWorld()
end

function s_CSM_D_AbyssGamplaySystem:RegisterAbyssBattleStart(luaobject, callback, ...)
  return self.OnAbyssBattleStart:Register(luaobject, callback, ...)
end

function s_CSM_D_AbyssGamplaySystem:RegisterAbyssBattleEnd(luaobject, callback, ...)
  return self.OnAbyssBattleEnd:Register(luaobject, callback, ...)
end

function s_CSM_D_AbyssGamplaySystem:RegisterAbyssProcessUpdate(luaobject, callback, ...)
  return self.OnAbyssProcessUpdate:Register(luaobject, callback, ...)
end

function s_CSM_D_AbyssGamplaySystem:RegisterAbyssTargetFailed(luaobject, callback, ...)
  return self.OnAbyssTargetFailed:Register(luaobject, callback, ...)
end

function s_CSM_D_AbyssGamplaySystem:UnRegisterAbyssBattleStart(BindID)
  self.OnAbyssBattleStart:UnRegister(BindID)
end

function s_CSM_D_AbyssGamplaySystem:UnRegisterAbyssBattleEnd(BindID)
  self.OnAbyssBattleEnd:UnRegister(BindID)
end

function s_CSM_D_AbyssGamplaySystem:UnRegisterAbyssProcessUpdate(BindID)
  self.OnAbyssProcessUpdate:UnRegister(BindID)
end

function s_CSM_D_AbyssGamplaySystem:UnRegisterAbyssTargetFailed(BindID)
  self.OnAbyssTargetFailed:UnRegister(BindID)
end

return s_CSM_D_AbyssGamplaySystem
