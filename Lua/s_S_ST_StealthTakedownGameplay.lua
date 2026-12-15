local s_S_ST_StealthTakedownGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local StoryConfig = require("Module/MainModule_Story/SM_S_Story/SMC_S_Story")
local HookMoveDisableSource = "s_S_ST_StealthTakedownGameplay"

function s_S_ST_StealthTakedownGameplay:OnConstruct()
  self.GameplayID = 0
  self.bOpenFailedWidget = false
  self.NPCMonstersInAlertRange = {}
  self.PendingAddAlertNavs = {}
  self.PendingRemoveAlertNavs = {}
  self.CurrentAssassinationMarkMonsterNPCId = nil
  self.AssassinatedMonsterNPCIdMap = {}
  self.ExecutionWidgetAnimPlayedByNPCInstanceId = {}
  self.CurrentAssassnateNPCID = -1
  self.CurrentFoundNPCID = -1
  self.bHookMoveEnabled = true
  self.BattleResult = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID
  self.OnAssassinateBeginDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAssassinateEndDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_S_ST_StealthTakedownGameplay:OnInitialize()
  _SP.Logger.Log("s_S_ST_StealthTakedownGameplay Init")
  self.FoundByEnemyEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterAlertMax, self, self.FoundByEnemy)
  self.AssassinateStartedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterAssassinateStarted, self, self.OnAssassinateBegin)
  self.AssassinateEndEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterAssassinatePostIdle, self, self.OnAssassinateEnd)
  self.NPCMonsterAlertRangeChangedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterAlertRangeChanged, self, self.OnNPCMonsterAlertRangeChanged)
  self.NPCMonsterManagerCpp = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UNPCMonsterManager.StaticClass())
  if self.NPCMonsterManagerCpp == nil then
    _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:OnInitialize, NPCMonsterManagerCpp is nil"))
  end
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  if nil ~= self.InputSystem then
    self.InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.Sneak, true, self, self.SneakButtonOnClick)
    self.InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CommonInteract, true, self, self.OnInteractKeyClick)
  end
  self.RoleManager = self:GetOtherSubModule("RoleManager")
  if nil ~= self.RoleManager then
    self.CharacterOperatorSystem = self.RoleManager:GetSubModuleSystem("CharacterOperatorSystem")
  end
  if nil == self.CharacterOperatorSystem then
    _SP.Logger.LogWarn("[STG]:On initialize CharacterOperatorSystem is nil")
  end
  self.SneakAbility = self:GetOtherSubModule("SneakAbility")
  self.AssassinateAbility = self:GetOtherSubModule("AssassinateAbility")
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil ~= TransmitModule then
    local TransmitSystem = TransmitModule:GetSubModuleSystem("TransmitSystem")
    if nil ~= TransmitSystem then
      self.TransmitFinishHandle = TransmitSystem:RegisterOnTransmitFinishWithData(self, self.OnTransmitFinish)
    end
  end
  local UIControllerSubModule = self.ParentSubModule:GetOtherSubModule("CommonUISubModule")
  if UIControllerSubModule then
    self.Handle = UIControllerSubModule:SetHUDBySystemFunctionGroup("MainHUD_StoryStealth", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "MainHUD_StoryStealth")
  end
end

function s_S_ST_StealthTakedownGameplay:OnActive()
  _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:OnActive"))
  self:UpdateOperationController()
  self:InitMobileOperationController()
end

function s_S_ST_StealthTakedownGameplay:OnPostActive()
  _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:OnPostActive"))
end

function s_S_ST_StealthTakedownGameplay:OnUnInitialize()
  _SP.Logger.Log("s_S_ST_StealthTakedownGameplay UnInit")
  if self.InputSystem ~= nil then
    self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.Sneak, true, self)
    self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.CommonInteract, true, self)
  end
  if nil ~= self.FoundByEnemyEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.FoundByEnemyEventID)
    self.FoundByEnemyEventID = nil
  end
  if nil ~= self.AssassinateStartedEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.AssassinateStartedEventID)
    self.AssassinateStartedEventID = nil
  end
  if nil ~= self.AssassinateEndEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.AssassinateEndEventID)
    self.AssassinateEndEventID = nil
  end
  if nil ~= self.NPCMonsterAlertRangeChangedEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.NPCMonsterAlertRangeChangedEventID)
    self.NPCMonsterAlertRangeChangedEventID = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  end
  if self.bHookMoveEnabled == false and nil ~= self.CharacterOperatorSystem then
    self.CharacterOperatorSystem:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.HookMove, true, HookMoveDisableSource)
    _SP.Logger.Log("[STG]:On un initialize HookMove disable source released")
  end
  self.CharacterOperatorSystem = nil
  if nil ~= self.TransmitFinishHandle then
    local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
    if nil ~= TransmitModule then
      local TransmitSystem = TransmitModule:GetSubModuleSystem("TransmitSystem")
      if nil ~= TransmitSystem then
        TransmitSystem:UnRegisterOnTransmitFinishWithData(self.TransmitFinishHandle)
        self.TransmitFinishHandle = nil
      end
    end
  end
  self.GameplayID = 0
  self.bOpenFailedWidget = false
  self.NPCMonstersInAlertRange = {}
  self.PendingAddAlertNavs = {}
  self.PendingRemoveAlertNavs = {}
  self:RemoveAllAssassinationMarkNavWidget()
  self:ReleaseOperationController()
  self:ReleaseMobileOperationController()
  self.CurrentAssassnateNPCID = -1
  self.CurrentFoundNPCID = -1
  self.ExecutionWidgetAnimPlayedByNPCInstanceId = {}
  self.bHookMoveEnabled = true
  local UIControllerSubModule = self.ParentSubModule:GetOtherSubModule("CommonUISubModule")
  if UIControllerSubModule and self.Handle then
    UIControllerSubModule:DisableHUDSystemFunctionGroup(self.Handle)
    self.Handle = nil
  end
end

function s_S_ST_StealthTakedownGameplay:OnCoreTick()
  self:FlushAssassinatableState()
  self:UpdateAssassinationMarkNavWidget()
end

function s_S_ST_StealthTakedownGameplay:FlushPendingRemoveAlertNavs()
  if next(self.PendingRemoveAlertNavs) == nil then
    return
  end
  for MonsterID, _ in pairs(self.PendingRemoveAlertNavs) do
    if nil ~= self.NPCMonstersInAlertRange[MonsterID] then
      self.NPCMonstersInAlertRange[MonsterID] = nil
      self:RemoveAlertNavWidget(MonsterID)
    end
  end
  self.PendingRemoveAlertNavs = {}
end

function s_S_ST_StealthTakedownGameplay:FlushPendingAddAlertNavs()
  if next(self.PendingAddAlertNavs) == nil then
    return
  end
  for MonsterID, _ in pairs(self.PendingAddAlertNavs) do
    self.NPCMonstersInAlertRange[MonsterID] = true
  end
  self.PendingAddAlertNavs = {}
end

function s_S_ST_StealthTakedownGameplay:FlushAssassinatableState()
  if self.NPCMonsterManagerCpp == nil or nil == self.CharacterOperatorSystem then
    return
  end
  local NPCIDs = self.NPCMonsterManagerCpp:GetAssassinatableNPCIDs()
  if nil == NPCIDs or nil == NPCIDs.Length or NPCIDs:Length() < 1 then
    if self.bHookMoveEnabled == false then
      self.bHookMoveEnabled = true
      self.CharacterOperatorSystem:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.HookMove, true, HookMoveDisableSource)
      _SP.Logger.Log("[STG]:Flush assassinatable state HookMove disable source released")
    end
  elseif self.bHookMoveEnabled == true then
    self.bHookMoveEnabled = false
    self.CharacterOperatorSystem:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.HookMove, false, HookMoveDisableSource)
    _SP.Logger.Log("[STG]:Flush assassinatable state HookMove disable source registered")
  end
end

function s_S_ST_StealthTakedownGameplay:FoundByEnemy(MonsterID)
  if self.bOpenFailedWidget == false then
    _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:FoundByEnemy, MonsterID:%d", MonsterID))
    self.bOpenFailedWidget = true
    self.CurrentFoundNPCID = MonsterID
    if self.ParentSubModule ~= nil and nil ~= self.ParentSubModule.OwnerSystem then
      self.ParentSubModule.OwnerSystem:SetState(StoryConfig.EStoryState.GameFailed)
      self.ParentSubModule.OwnerSystem:OpenFailedWidget()
    end
  end
end

function s_S_ST_StealthTakedownGameplay:GetAlertValue(MonsterID)
  return self.NPCMonsterManagerCpp:GetNPCAlertValue(MonsterID)
end

function s_S_ST_StealthTakedownGameplay:OnAssassinateBegin(MonsterID)
  _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:OnAssassinateBegin, MonsterID:%d", MonsterID or 0))
  self.OnAssassinateBeginDelegate:Broadcast(MonsterID)
  self.AssassinatedMonsterNPCIdMap[MonsterID] = true
  self.CurrentAssassnateNPCID = MonsterID
  self:SetMobileOperationControllerActive(false)
end

function s_S_ST_StealthTakedownGameplay:OnAssassinateEnd(MonsterID)
  _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:OnAssassinateEnd, MonsterID:%d", MonsterID or 0))
  self.OnAssassinateEndDelegate:Broadcast(MonsterID)
  if self.CurrentAssassnateNPCID == self.CurrentAssassinationMarkMonsterNPCId then
    self:RemoveCurrentAssassinationMarkNavWidget()
  end
  self.AssassinatedMonsterNPCIdMap[MonsterID] = nil
  self.CurrentAssassnateNPCID = -1
end

function s_S_ST_StealthTakedownGameplay:OnNPCMonsterAlertRangeChanged(BitData)
  local Type = BitData >> 31 & 1
  local MonsterID = BitData & 2147483647
  if nil == Type or nil == MonsterID then
    _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:OnNPCMonsterAlertRangeChanged, wrong info"))
    return
  end
  if Type == self.SubModuleConfig.AlertRangeChangeType.In then
    self.PendingAddAlertNavs[MonsterID] = true
    self.PendingRemoveAlertNavs[MonsterID] = nil
    _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:OnNPCMonsterAlertRangeChanged, enter Monster:[%d] alert range", MonsterID))
  elseif Type == self.SubModuleConfig.AlertRangeChangeType.Out then
    self.PendingRemoveAlertNavs[MonsterID] = true
    self.PendingAddAlertNavs[MonsterID] = nil
    _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:OnNPCMonsterAlertRangeChanged, leave Monster:[%d] alert range", MonsterID))
  else
    _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:OnNPCMonsterAlertRangeChanged, unbehavior AlertRangeChange type, MonsterID:%d, Type:%d", MonsterID, Type))
  end
end

function s_S_ST_StealthTakedownGameplay:ResetMonster(MonsterID)
  local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
  if nil ~= NPCMonsterModule then
    local MonsterManager = NPCMonsterModule:GetSubModuleSystem("NPCMonsterManager")
    local ClusterID = NPCMonsterModule:GetClusterInfoByInstanceID(MonsterID)
    if MonsterManager and nil ~= ClusterID then
      MonsterManager:DestroyCluster(ClusterID, UE.ENPCMonsterClusterType.Static)
      _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:ResetMonster, MonsterID:[%d],ClusterID:[%d]", MonsterID, ClusterID))
    else
      _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:ResetMonster, ClusterID is nil, MonsterID:[%d]", MonsterID))
    end
  end
end

function s_S_ST_StealthTakedownGameplay:GetNavModule()
  if self.NavModule == nil then
    self.NavModule = self:GetOtherSubModule("NavigationSubModule")
    return self.NavModule
  else
    return self.NavModule
  end
end

function s_S_ST_StealthTakedownGameplay:GetWorldRegionModule()
  if self.WorldRegionModule == nil then
    self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    return self.WorldRegionModule
  else
    return self.WorldRegionModule
  end
end

function s_S_ST_StealthTakedownGameplay:AddAlertNavWidget(MonsterID)
  local NavModule = self:GetNavModule()
  local WorldRegionModule = self:GetWorldRegionModule()
  if nil ~= NavModule and nil ~= WorldRegionModule then
    local NavParam = NavModule:GetNavParam()
    local CurrentWorldID = WorldRegionModule:GetCurrentWorldID() or 0
    local LocationUE = self.NPCMonsterManagerCpp:GetNPCLocation(MonsterID)
    if nil == LocationUE then
      return
    end
    NavParam.WorldID = CurrentWorldID
    NavParam.LocationX = LocationUE.X
    NavParam.LocationY = LocationUE.Y
    NavParam.LocationZ = LocationUE.Z
    NavParam.bAutoExitNav = false
    NavParam.bTrackOnBorder = false
    NavParam.FunctionConsumerType = UE.ESPActorType.e_at_Monster
    NavParam.ObjectSystemType = _SP.DataManager.DataEnumTypeConfig.NavObjectType.FunctionalNPC
    NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.StoryWarningTape, MonsterID, NavParam)
  else
    _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:AddAlertNavWidget, other SubModule is nil"))
  end
end

function s_S_ST_StealthTakedownGameplay:RemoveAlertNavWidget(MonsterID)
  local NavModule = self:GetNavModule()
  if nil ~= NavModule then
    NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.StoryWarningTape, MonsterID)
    _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:RemoveAlertNavWidget, MonsterID:%d", MonsterID))
  else
    _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:RemoveAlertNavWidget, NavigationSubModule is nil"))
  end
end

function s_S_ST_StealthTakedownGameplay:AddAssassinationMarkNavWidget(MonsterNPCInstanceID)
  self:SetMobileOperationControllerActive(true)
  local NavModule = self:GetNavModule()
  local WorldRegionModule = self:GetWorldRegionModule()
  if nil ~= NavModule and nil ~= WorldRegionModule then
    local NavParam = NavModule:GetNavParam()
    local CurrentWorldID = WorldRegionModule:GetCurrentWorldID() or 0
    local LocationUE = self.NPCMonsterManagerCpp:GetNPCLocation(MonsterNPCInstanceID)
    if LocationUE then
      NavParam.WorldID = CurrentWorldID
      NavParam.LocationX = LocationUE.X
      NavParam.LocationY = LocationUE.Y
      NavParam.LocationZ = LocationUE.Z
      NavParam.bAutoExitNav = false
      NavParam.bTrackOnBorder = false
      NavParam.SocketName = "soc_lookat_UI"
      NavParam.ConsumerID = MonsterNPCInstanceID
      NavParam.FunctionConsumerType = UE.ESPActorType.e_at_PatrolNPC
      NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.AssassinationMark, MonsterNPCInstanceID, NavParam)
      self.ExecutionWidgetAnimPlayedByNPCInstanceId[MonsterNPCInstanceID] = false
      return true
    end
  else
    _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:AddAssassinationMarkNavWidget, other SubModule is nil"))
  end
  return false
end

function s_S_ST_StealthTakedownGameplay:RemoveAssassinationMarkNavWidget(MonsterNPCInstanceID)
  local NavModule = self:GetNavModule()
  if nil ~= NavModule then
    NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.AssassinationMark, MonsterNPCInstanceID)
    _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:RemoveAssassinationMarkNavWidget, MonsterNPCInstanceID:%d", MonsterNPCInstanceID))
  else
    _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:RemoveAssassinationMarkNavWidget, NavigationSubModule is nil"))
  end
  self.ExecutionWidgetAnimPlayedByNPCInstanceId[MonsterNPCInstanceID] = nil
end

function s_S_ST_StealthTakedownGameplay:UpdateAssassinationMarkNavWidget()
  if self.NPCMonsterManagerCpp then
    local MonsterNPCId = self:GetClosestAssassinatableNPCID()
    if self.CurrentAssassinationMarkMonsterNPCId ~= MonsterNPCId then
      if MonsterNPCId then
        if not self.AssassinatedMonsterNPCIdMap[MonsterNPCId] then
          self:RemoveCurrentAssassinationMarkNavWidget()
          local NPCInstanceId = self.NPCMonsterManagerCpp:TryGetAvatarIDFromNPCID(MonsterNPCId)
          if self:AddAssassinationMarkNavWidget(NPCInstanceId) then
            self.CurrentAssassinationMarkMonsterNPCId = MonsterNPCId
          end
        end
      elseif self.CurrentAssassinationMarkMonsterNPCId ~= self.CurrentAssassnateNPCID then
        self:RemoveCurrentAssassinationMarkNavWidget()
      end
    end
  end
end

function s_S_ST_StealthTakedownGameplay:IsCurrentAssassnateNPCIDAlreadyShowAssassinationMark()
  return self.CurrentAssassinationMarkMonsterNPCId == self.CurrentAssassnateNPCID
end

function s_S_ST_StealthTakedownGameplay:GetAssassinationMarkWidgetExecutionWidgetAnimPlayedByNPCInstanceID(NPCInstanceId)
  return self.ExecutionWidgetAnimPlayedByNPCInstanceId[NPCInstanceId]
end

function s_S_ST_StealthTakedownGameplay:MarkAssassinationWidgetExecutionAnimationPlayed(AssassnateNPCInstanceID)
  if not AssassnateNPCInstanceID then
    return
  end
  self.ExecutionWidgetAnimPlayedByNPCInstanceId[AssassnateNPCInstanceID] = true
end

function s_S_ST_StealthTakedownGameplay:RemoveCurrentAssassinationMarkNavWidget()
  if self.CurrentAssassinationMarkMonsterNPCId then
    local LastNPCInstanceId = self.NPCMonsterManagerCpp:TryGetAvatarIDFromNPCID(self.CurrentAssassinationMarkMonsterNPCId)
    self:RemoveAssassinationMarkNavWidget(LastNPCInstanceId)
    self.CurrentAssassinationMarkMonsterNPCId = nil
    self:SetMobileOperationControllerActive(false)
  end
end

function s_S_ST_StealthTakedownGameplay:RemoveAllAssassinationMarkNavWidget()
  local NavModule = self:GetNavModule()
  if nil ~= NavModule then
    NavModule:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.AssassinationMark)
    self.CurrentAssassinationMarkMonsterNPCId = nil
    _SP.Logger.Log("s_S_ST_StealthTakedownGameplay:RemoveAllAssassinationMarkNavWidget")
  else
    _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:RemoveAllAssassinationMarkNavWidget, NavigationSubModule is nil"))
  end
  self.AssassinatedMonsterNPCIdMap = {}
  self.ExecutionWidgetAnimPlayedByNPCInstanceId = {}
end

function s_S_ST_StealthTakedownGameplay:NotifyBattleEnd(BattleType, BattleResult)
  _SP.Logger.Log(string.format("[STD]:BattleEnd"))
  self.BattleResult = BattleResult
end

function s_S_ST_StealthTakedownGameplay:Rechallenge()
  _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:Rechallenge"))
  local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil == WorldEnemyEncounter then
    _SP.Logger.LogWarn("[STD], WorldEnemyEncounter is nil")
    return
  end
  if not WorldEnemyEncounter:IsInBattle() then
    self:MoveCharacteToResetPoint(false)
  else
    WorldEnemyEncounter:OverrideProcessOnBattleClear(self, self.OverrideBattleClear)
  end
end

function s_S_ST_StealthTakedownGameplay:MoveCharacteToResetPoint(bCombatFailed)
  _SP.Logger.Log(string.format("[STD]:move character,bCombatFailed:[%s]", bCombatFailed))
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil == TransmitModule then
    _SP.Logger.Log("[STD]:TransmitModule is nil")
    return
  end
  local ResetPointSubmodule = _SP.ModuleManager:GetSubModule("ResetPoint")
  if nil == ResetPointSubmodule then
    _SP.Logger.Log("[STD]:ResetPointSubmodule is nil")
    return
  end
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    _SP.Logger.Log("[STD]:WorldRegionModule is nil")
    return
  end
  local CurrentMapID = WorldRegionModule:GetCurrentMapID()
  local bFound, ResetLocation, ResetRotation = false
  local ResetPointData = ResetPointSubmodule:GetLastPersistentResetPointData()
  local TaskResetPointID = ResetPointData and ResetPointData.ResetPointID
  if nil ~= CurrentMapID and CurrentMapID > 0 and nil ~= TaskResetPointID and TaskResetPointID > 0 then
    local bHasMap, ResetPointMapID = ResetPointSubmodule:QueryResetPointMapID(TaskResetPointID)
    if bHasMap and ResetPointMapID == CurrentMapID then
      bFound, ResetLocation, ResetRotation = ResetPointSubmodule:QueryResetPoint(TaskResetPointID)
      if bFound then
        _SP.Logger.Log(string.format("[STD]:use task reset point, MapID:%s, ResetPointID:%s", tostring(CurrentMapID), tostring(TaskResetPointID)))
      end
    end
  end
  if not bFound then
    bFound, ResetLocation, ResetRotation = ResetPointSubmodule:QueryResetPointByMapID(CurrentMapID)
  end
  if true == bFound then
    local LocationUE = _SP.TypeConversion.NewTransform(ResetLocation, ResetRotation)
    local transmitOpts = {}
    if not bCombatFailed then
      transmitOpts.bPlayFadeIn = true
    else
      transmitOpts.bPlayFadeIn = true
      transmitOpts.bCombatFailure = true
      transmitOpts.bUseBirdEffect = false
    end
    TransmitModule:TransmitByTransform(LocationUE, transmitOpts)
  else
    _SP.Logger.LogWarn(string.format("[STD]:no valid reset point"))
  end
end

function s_S_ST_StealthTakedownGameplay:OverrideBattleClear()
  _SP.Logger.Log("[STD]:BattleClear")
  _SP.GetSPGameSystem(UE.USPWorldStateManager):OnDieEnd()
  local NPCEnterBattle = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattle then
    NPCEnterBattle:ForceExitBattleImmediate("StealthTakeDown")
  end
  self:MoveCharacteToResetPoint(true)
end

function s_S_ST_StealthTakedownGameplay:QuitGameplay()
  _SP.Logger.Log("[STD]:QuitGameplay")
end

function s_S_ST_StealthTakedownGameplay:OnTransmitFinish(Data)
  _SP.Logger.Log("s_S_ST_StealthTakedownGameplay:OnTransmitFinish")
  self.ParentSubModule.OwnerSystem:SetState(StoryConfig.EStoryState.None)
  self.BattleResult = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID
  self.ParentSubModule.OwnerSystem:CloseFailedWidget()
  self.bOpenFailedWidget = false
  if -1 ~= self.CurrentFoundNPCID then
    self:ResetMonster(self.CurrentFoundNPCID)
    self.CurrentFoundNPCID = -1
  end
  if -1 ~= self.CurrentAssassnateNPCID then
    self:ResetMonster(self.CurrentAssassnateNPCID)
    self.CurrentAssassnateNPCID = -1
  end
  self.NPCMonsterManagerCpp:ResetAllClusterAlertValue()
  self:RemoveAllAssassinationMarkNavWidget()
end

function s_S_ST_StealthTakedownGameplay:GetBattleFailedText()
  local State = self.ParentSubModule.OwnerSystem.State
  if State == StoryConfig.EStoryState.GameFailed then
    return 1940100001, 1940100002
  elseif State == StoryConfig.EStoryState.BattleFailed then
    return 1940100007, 1940100008
  end
end

function s_S_ST_StealthTakedownGameplay:SneakButtonOnClick()
end

function s_S_ST_StealthTakedownGameplay:OnInteractKeyClick()
  if self.AssassinateAbility == nil or nil == self.NPCMonsterManagerCpp then
    return
  end
  local NPCID = self:GetClosestAssassinatableNPCID()
  if nil == NPCID then
    return
  end
  self.AssassinateAbility:TryAssassinate(NPCID)
end

function s_S_ST_StealthTakedownGameplay:GetRoleManagerModule()
  if self.RoleManagerModule ~= nil then
    return self.RoleManagerModule
  else
    self.RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if self.RoleManagerModule == nil then
      _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:GetRoleManagerModule, RoleManager is nil"))
    end
    return self.RoleManagerModule
  end
end

function s_S_ST_StealthTakedownGameplay:GetClosestAssassinatableNPCID()
  local NPCIDs = self.NPCMonsterManagerCpp:GetAssassinatableNPCIDs()
  if nil == NPCIDs then
    return nil
  end
  if nil == self.AssassinateAbility then
    return nil
  end
  local RoleManager = self:GetRoleManagerModule()
  if nil == RoleManager then
    _SP.Logger.LogWarn(string.format("s_S_ST_StealthTakedownGameplay:GetClosestAssassinatableNPCID, RoleManager is nil"))
    return
  end
  local RolePosX, RolePosY, RolePosZ = RoleManager:GetCurrentCharacterLocation()
  local ClosestNPCID
  local MinDistanceSq = math.huge
  if nil ~= NPCIDs.Length and nil ~= NPCIDs.Get then
    local Count = NPCIDs:Length()
    for Index = 1, Count do
      local CandidateID = NPCIDs:Get(Index)
      if type(CandidateID) == "number" and CandidateID > 0 and self.AssassinateAbility:CanAssassinateNPC(CandidateID) then
        local NPCLocationUE = self.NPCMonsterManagerCpp:GetNPCLocation(CandidateID)
        if nil ~= NPCLocationUE then
          local DeltaX = NPCLocationUE.X - RolePosX
          local DeltaY = NPCLocationUE.Y - RolePosY
          local DeltaZ = NPCLocationUE.Z - RolePosZ
          local DistanceSq = DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ
          if MinDistanceSq > DistanceSq then
            MinDistanceSq = DistanceSq
            ClosestNPCID = CandidateID
          end
        end
      end
    end
  else
    _SP.Logger.Log(string.format("s_S_ST_StealthTakedownGameplay:GetClosestAssassinatableNPCID, no exist valid npc"))
    return nil
  end
  return ClosestNPCID
end

function s_S_ST_StealthTakedownGameplay:_FindFirstAssassinatableNPCID()
  local NPCIDs = self.NPCMonsterManagerCpp:GetAssassinatableNPCIDs()
  if nil == NPCIDs then
    return nil
  end
  if nil ~= NPCIDs.Length and nil ~= NPCIDs.Get then
    local Count = NPCIDs:Length()
    for Index = 1, Count do
      local Candidate = NPCIDs:Get(Index)
      if type(Candidate) == "number" and Candidate > 0 then
        return Candidate
      end
    end
    return nil
  end
  if type(NPCIDs) == "table" then
    for _, Candidate in ipairs(NPCIDs) do
      if type(Candidate) == "number" and Candidate > 0 then
        return Candidate
      end
    end
  end
  return nil
end

function s_S_ST_StealthTakedownGameplay:RegisterAssassinateBegin(luaobject, callback, ...)
  return self.OnAssassinateBeginDelegate:Register(luaobject, callback, ...)
end

function s_S_ST_StealthTakedownGameplay:UnRegisterAssassinateBegin(BindID)
  self.OnAssassinateBeginDelegate:UnRegister(BindID)
end

function s_S_ST_StealthTakedownGameplay:RegisterAssassinateEnd(luaobject, callback, ...)
  return self.OnAssassinateEndDelegate:Register(luaobject, callback, ...)
end

function s_S_ST_StealthTakedownGameplay:UnRegisterAssassinateEnd(BindID)
  self.OnAssassinateEndDelegate:UnRegister(BindID)
end

function s_S_ST_StealthTakedownGameplay:UpdateOperationController()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.OperationTipController = CommonUISubModule:GetOperationTipController("StealthTakedownGameplay")
  end
  if self.OperationTipController then
    self.OperationTipController:SetOperationType(_SP.DataManager.DataEnumTypeConfig.OperationType.StealthTakedown)
    self.OperationTipController:Activate()
  end
end

function s_S_ST_StealthTakedownGameplay:ReleaseOperationController()
  if self.OperationTipController then
    self.OperationTipController:DeActivate()
    self.OperationTipController:Release()
    self.OperationTipController = nil
  end
end

function s_S_ST_StealthTakedownGameplay:InitMobileOperationController()
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if not MobileOperationModule then
    return
  end
  self.MobileOperationController = MobileOperationModule:GetMobileOperationController("StealthTakedownGameplay", {
    _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.StealthAssasination
  })
  if not self.MobileOperationController then
    return
  end
  self.MobileOperationController:SetMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.StealthAssasination)
end

function s_S_ST_StealthTakedownGameplay:ReleaseMobileOperationController()
  if self.MobileOperationController then
    self.MobileOperationController:Release()
    self.MobileOperationController = nil
  end
end

function s_S_ST_StealthTakedownGameplay:SetMobileOperationControllerActive(bActive)
  if self.MobileOperationController then
    if bActive then
      self.MobileOperationController:Activate()
    else
      self.MobileOperationController:DeActivate()
    end
  end
end

return s_S_ST_StealthTakedownGameplay
