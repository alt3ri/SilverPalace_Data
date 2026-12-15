local BattlePreloadHelper = {}
local DEFAULT_BATTLE_FIELD_LOAD_TIMEOUT = 1

function BattlePreloadHelper.ParseInteger(ConfigValue)
  local NumberValue = tonumber(ConfigValue)
  if nil == NumberValue then
    return nil
  end
  return math.floor(NumberValue)
end

function BattlePreloadHelper.ParseConfig(ActionConfig)
  local TargetBattleAreaID = 0
  local OverrideBattleFieldID
  TargetBattleAreaID = ActionConfig.client_param1 ~= nil and ActionConfig.client_param1 ~= "" and BattlePreloadHelper.ParseInteger(ActionConfig.client_param1) or TargetBattleAreaID
  if nil ~= ActionConfig.client_param2 and "" ~= ActionConfig.client_param2 then
    OverrideBattleFieldID = BattlePreloadHelper.ParseInteger(ActionConfig.client_param2)
  end
  return TargetBattleAreaID, OverrideBattleFieldID
end

function BattlePreloadHelper.NewState(ActionConfig)
  local TargetBattleAreaID, OverrideBattleFieldID = BattlePreloadHelper.ParseConfig(ActionConfig)
  return {
    TargetBattleAreaID = TargetBattleAreaID,
    OverrideBattleFieldID = OverrideBattleFieldID,
    PreloadAssetLoadHandle = -1,
    PreloadBattleFieldID = nil,
    LoadTimeout = nil,
    LoadDelegateHandle = nil
  }
end

function BattlePreloadHelper.ResolveBattleFieldID(TargetBattleAreaID, OverrideBattleFieldID)
  if nil ~= OverrideBattleFieldID then
    return OverrideBattleFieldID
  end
  if TargetBattleAreaID and 0 ~= TargetBattleAreaID then
    local BattleAreaModule = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= BattleAreaModule then
      local BattleFieldID = BattleAreaModule:GetBattleFieldID(TargetBattleAreaID)
      if BattleFieldID and 0 ~= BattleFieldID then
        return BattleFieldID
      end
    end
  end
  return nil
end

function BattlePreloadHelper.TickTimeout(BattleFieldLoadTimeout, DeltaTime)
  if nil == BattleFieldLoadTimeout then
    return nil, false
  end
  local NextTimeout = BattleFieldLoadTimeout - DeltaTime
  if NextTimeout <= 0 then
    return nil, true
  end
  return NextTimeout, false
end

function BattlePreloadHelper.IsValidDelegateHandle(DelegateHandle)
  return type(DelegateHandle) == "number" and DelegateHandle > 0
end

function BattlePreloadHelper.IsPreloadPending(State)
  return nil ~= State and nil ~= State.LoadTimeout
end

function BattlePreloadHelper.GetBattlePlayID(Action)
  local ActionID = 0
  if nil ~= Action and nil ~= Action.ParentAction then
    ActionID = Action.ParentAction.ActionID
  end
  return ActionID
end

function BattlePreloadHelper.MakeBattleOverrideParam(State, bReturnNilIfEmpty, Action)
  if nil == State then
    return nil
  end
  if true == bReturnNilIfEmpty and (nil == State.TargetBattleAreaID or 0 == State.TargetBattleAreaID) and nil == State.OverrideBattleFieldID then
    return nil
  end
  return {
    BattleAreaID = State.TargetBattleAreaID,
    BattleFieldID = State.OverrideBattleFieldID,
    BattleAssetLoadHandle = State.PreloadAssetLoadHandle,
    BattlePlayID = BattlePreloadHelper.GetBattlePlayID(Action)
  }
end

function BattlePreloadHelper.ClearLoadDelegate(Action, State)
  if nil == State then
    return
  end
  if not BattlePreloadHelper.IsValidDelegateHandle(State.LoadDelegateHandle) then
    State.LoadDelegateHandle = nil
    return
  end
  local LoadDelegateHandle = State.LoadDelegateHandle
  State.LoadDelegateHandle = nil
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    BattleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(LoadDelegateHandle)
    Action:LevelActionLog("BattlePreloadHelper:ClearLoadDelegate, Unregister BattleField load delegate, Handle:%s", tostring(LoadDelegateHandle))
  else
    Action:LevelActionLogWarn("BattlePreloadHelper:ClearLoadDelegate, BattleFieldModule is nil, Handle:%s", tostring(LoadDelegateHandle))
  end
end

function BattlePreloadHelper.StartPreload(Action, State, bBoss)
  if nil == State then
    Action:LevelActionLogWarn("BattlePreloadHelper:StartPreload, BattlePreloadState is nil")
    return false
  end
  local BattleFieldID = BattlePreloadHelper.ResolveBattleFieldID(State.TargetBattleAreaID, State.OverrideBattleFieldID)
  if nil == BattleFieldID then
    Action:LevelActionLog("BattlePreloadHelper:StartPreload, skip BattleField preload, TargetBattleAreaID:%s, OverrideBattleFieldID:%s", tostring(State.TargetBattleAreaID), tostring(State.OverrideBattleFieldID))
    return false
  end
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  local PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if BattleFieldModule and PlayerDetailDataModule then
    local CIDs = PlayerDetailDataModule:GetCurrentTeamCharacterCIDsConst()
    BattleFieldModule:CachePlayerTeamPawnID(CIDs)
  end
  local AssetLoadHandle
  local GameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
  if GameplayFightModule then
    local ActionID = BattlePreloadHelper.GetBattlePlayID(Action)
    local BattleType = _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_PATROL
    if bBoss then
      BattleType = _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_BOSS
    end
    AssetLoadHandle = GameplayFightModule:LoadBattleAssets(BattleFieldID, Action, Action.OnBattleFieldAssetLoadFinish, true, nil, "TaskSystemAction", BattleType, ActionID)
  else
    _SP.Logger.LogError("BattlePreloadHelper.StartPreload cant find GameplayFightModule")
    return false
  end
  State.PreloadBattleFieldID = BattleFieldID
  State.PreloadAssetLoadHandle = AssetLoadHandle
  State.LoadTimeout = DEFAULT_BATTLE_FIELD_LOAD_TIMEOUT
  Action:EnsureBattleActionTick()
  Action:LevelActionLog("BattlePreloadHelper:StartPreload, BattleField preload start, BattleFieldID:%s, Handle:%s", tostring(BattleFieldID), tostring(AssetLoadHandle))
  return true
end

function BattlePreloadHelper.HandleLoadFinish(Action, State, BattleFieldID, AssetLoadHandle)
  if not BattlePreloadHelper.IsPreloadPending(State) then
    Action:LevelActionLog("BattlePreloadHelper:HandleLoadFinish, ignored with no pending preload, BattleFieldID:%s", tostring(BattleFieldID))
    return false
  end
  if AssetLoadHandle ~= State.PreloadAssetLoadHandle then
    Action:LevelActionLog("BattlePreloadHelper:HandleLoadFinish, ignored unmatched BattleFieldID:%s, PendingBattleFieldID:%s, PendingBattleAssetLoadHandle:%s", tostring(BattleFieldID), tostring(State.PreloadBattleFieldID), tostring(State.PreloadAssetLoadHandle))
    return false
  end
  Action:LevelActionLog("BattlePreloadHelper:HandleLoadFinish, BattleField preload finish, BattleFieldID:%s, Handle:%s", tostring(BattleFieldID), tostring(State.LoadDelegateHandle))
  State.LoadTimeout = nil
  State.PreloadBattleFieldID = nil
  BattlePreloadHelper.ClearLoadDelegate(Action, State)
  return true
end

function BattlePreloadHelper.TickPreloadTimeout(Action, State, DeltaTime)
  if not BattlePreloadHelper.IsPreloadPending(State) then
    return false
  end
  local NextLoadTimeout, bLoadTimeout = BattlePreloadHelper.TickTimeout(State.LoadTimeout, DeltaTime)
  State.LoadTimeout = NextLoadTimeout
  if bLoadTimeout then
    Action:LevelActionLog("BattlePreloadHelper:TickPreloadTimeout, BattleField preload timeout, BattleFieldID:%s, Handle:%s, force proceed", tostring(State.PreloadBattleFieldID), tostring(State.LoadDelegateHandle))
    State.PreloadBattleFieldID = nil
    BattlePreloadHelper.ClearLoadDelegate(Action, State)
    return true
  end
  return false
end

function BattlePreloadHelper.ResetState(Action, State)
  if nil == State then
    return
  end
  State.LoadTimeout = nil
  State.PreloadBattleFieldID = nil
  State.PreloadAssetLoadHandle = nil
  BattlePreloadHelper.ClearLoadDelegate(Action, State)
end

return BattlePreloadHelper
