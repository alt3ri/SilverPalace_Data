local s_BW_InteractingObject_UIHookAction = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DEFAULT_ACTION_ICON = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Interaction.T_Navigation_Hud_Interaction"
local FALLBACK_NAV_TYPE = 31
local SPECIAL_MOVE_SOURCE = "s_BW_InteractingObject_UIHookAction"

local function CopyPosition(Position)
  local X, Y, Z
  local PositionType = type(Position)
  if "userdata" == PositionType then
    X, Y, Z = Position.X, Position.Y, Position.Z
  elseif "table" == PositionType then
    if Position.x ~= nil then
      X, Y, Z = Position.x, Position.y, Position.z
    else
      X, Y, Z = Position.X, Position.Y, Position.Z
    end
  else
    return nil
  end
  if type(X) ~= "number" or type(Y) ~= "number" or type(Z) ~= "number" then
    return nil
  end
  return {
    x = X,
    y = Y,
    z = Z
  }
end

function s_BW_InteractingObject_UIHookAction:OnInitialize(WaitingList)
  self.UIActionTable = {}
  self.DestroyingActionTable = {}
  self.NextHandleID = 0
  self.NavType = nil
  self.NavModule = nil
  self.bWarnedNavTypeMissing = false
  self.bWarnedNavConfigMissing = false
  self.bUnInitializing = false
  self.OnUIActionRegistered = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUIActionUnregistered = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUIActionNavigationCreated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUIActionNavigationDestroyed = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUIActionStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCurrentUIActionChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Frame = 0
  self.BlockedThroughFrame = -1
  self.NextTriggerTime = 0
  self.World = _SP.GetWorld()
  self.FastTickHandle = nil
  self.bInputBound = false
  self.bSpecialMoveBlocked = false
  self.WorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
  self.LevelSwitchHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
end

function s_BW_InteractingObject_UIHookAction:OnUnInitialize()
  self.bUnInitializing = true
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.WorldStateHandle)
  self:UpdateFastTickRegistration()
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.LevelSwitchHandle)
  self:SetInputBound(false)
  self:SetSpecialMoveBlocked(false)
  if self.UIActionSystem then
    for Name, Handle in pairs(self.PriorityHandles or {}) do
      self.UIActionSystem["UnBindOn" .. Name](self.UIActionSystem, Handle)
    end
  end
  for _, ActionData in pairs(self.UIActionTable) do
    if ActionData.Controller then
      ActionData.Controller:CancelPresentation()
    end
    self:DestroyNavigationTrackForAction(ActionData)
  end
  for _, ActionData in pairs(self.DestroyingActionTable) do
    if ActionData.Controller then
      ActionData.Controller:CancelPresentation()
    end
    self:DestroyNavigationTrackForAction(ActionData)
  end
  self.UIActionTable = {}
  self.DestroyingActionTable = {}
  self.NavModule = nil
  self.NavType = nil
  if self.OnUIActionRegistered then
    self.OnUIActionRegistered:RemoveAll()
  end
  if self.OnUIActionUnregistered then
    self.OnUIActionUnregistered:RemoveAll()
  end
  if self.OnUIActionNavigationCreated then
    self.OnUIActionNavigationCreated:RemoveAll()
  end
  if self.OnUIActionNavigationDestroyed then
    self.OnUIActionNavigationDestroyed:RemoveAll()
  end
  self.OnUIActionStateChanged:RemoveAll()
  self.OnCurrentUIActionChanged:RemoveAll()
  self.UIActionSystem = nil
  self.CharacterOperatorSystem = nil
  self.World = nil
end

function s_BW_InteractingObject_UIHookAction:GetNavType()
  if self.NavType ~= nil then
    return self.NavType
  end
  local NavType = _SP.DataManager.DataEnumTypeConfig.NavType.FunTrap
  if nil == NavType then
    if not self.bWarnedNavTypeMissing then
      self.bWarnedNavTypeMissing = true
      _SP.Logger.LogWarn(string.format("s_BW_InteractingObject_UIHookAction:GetNavType NavType.FunTrap not found in C_NavTable, fallback to %d", FALLBACK_NAV_TYPE))
    end
    NavType = FALLBACK_NAV_TYPE
  end
  self.NavType = NavType
  return NavType
end

function s_BW_InteractingObject_UIHookAction:GetNavModule()
  if self.NavModule == nil then
    self.NavModule = self:GetOtherSubModule("NavigationSubModule")
  end
  return self.NavModule
end

function s_BW_InteractingObject_UIHookAction:RegisterUIAction(InteractingInstanceID, ActionShowNameID, ActionIcon, ShowPriority, Position, luaobject, callback, ...)
  local bPositionValid, PositionSnapshot = pcall(CopyPosition, Position)
  if not bPositionValid or not PositionSnapshot then
    _SP.Logger.LogWarn("s_BW_InteractingObject_UIHookAction:RegisterUIAction Position must contain numeric world coordinates")
    return nil
  end
  if not ActionIcon or "" == ActionIcon then
    ActionIcon = DEFAULT_ACTION_ICON
  end
  self.NextHandleID = self.NextHandleID + 1
  local ActionData = {
    InstanceID = InteractingInstanceID,
    ActionID = self.NextHandleID,
    NavPointID = self.NextHandleID,
    ActionName = ActionShowNameID,
    ActionIcon = ActionIcon,
    ShowPriority = ShowPriority or 0,
    Position = PositionSnapshot,
    luaobject = luaobject,
    callback = callback,
    args = table.pack(...),
    NavigationControllerID = nil,
    bNavigationCreated = false,
    State = "Inactive"
  }
  self.UIActionTable[ActionData.ActionID] = ActionData
  self:UpdateFastTickRegistration()
  if self:IsWorldAllowed() then
    self:CreateNavigationTrackForAction(ActionData)
  end
  self.OnUIActionRegistered:Broadcast(ActionData.ActionID, ActionData)
  return ActionData.ActionID
end

function s_BW_InteractingObject_UIHookAction:UnRegisterUIAction(InstanceID, ActionID)
  local ActionData = self:GetUIActionDataByHandleID(ActionID)
  if not ActionData or ActionData.InstanceID ~= InstanceID then
    return
  end
  self.UIActionTable[ActionID] = nil
  ActionData.luaobject = nil
  ActionData.callback = nil
  ActionData.args = nil
  self.DestroyingActionTable[ActionID] = ActionData
  self.OnUIActionUnregistered:Broadcast(ActionID, ActionData)
  if not ActionData.bExecuting then
    if ActionData.Controller and ActionData.Controller.bHasShown and self:IsWorldAllowed() then
      self:SetActionState(ActionData, "Leaving")
    else
      self:FinishRemoval(ActionData)
    end
  end
  self:RefreshSelection()
end

function s_BW_InteractingObject_UIHookAction:GetUIActionDataByHandleID(ActionID)
  return self.UIActionTable[ActionID]
end

function s_BW_InteractingObject_UIHookAction:ClickUIActionByHandleID(ActionID)
  local Accepted, Results = self:ExecuteAction(ActionID)
  if not Accepted then
    return false
  end
  return table.unpack(Results, 1, Results.n)
end

function s_BW_InteractingObject_UIHookAction:CreateNavigationTrackForAction(ActionData)
  local NavModule = self:GetNavModule()
  if nil == NavModule then
    _SP.Logger.LogWarn("s_BW_InteractingObject_UIHookAction:CreateNavigationTrackForAction NavigationSubModule is nil")
    return false
  end
  local NavType = self:GetNavType()
  local NavSys = NavModule:GetSubModuleSystem("Navigation")
  if nil == NavSys then
    _SP.Logger.LogWarn("s_BW_InteractingObject_UIHookAction:CreateNavigationTrackForAction Navigation system is nil")
    return false
  end
  if nil == NavSys:GetNavTypeConfigByNavType(NavType) then
    if not self.bWarnedNavConfigMissing then
      self.bWarnedNavConfigMissing = true
      _SP.Logger.LogError(string.format("s_BW_InteractingObject_UIHookAction:CreateNavigationTrackForAction C_NavTypeTable has no NavType %d, " .. "navigation point skipped until the table is updated", NavType))
    end
    return false
  end
  local Position = ActionData.Position
  local NavParam = NavModule:GetNavParam()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  NavParam.WorldID = WorldRegionModule and WorldRegionModule:GetCurrentWorldID() or 0
  NavParam.LocationX = Position.x
  NavParam.LocationY = Position.y
  NavParam.LocationZ = Position.z
  NavParam.IconPath = ActionData.ActionIcon
  NavParam.bAutoExitNav = false
  NavModule:SetNavigationPoint(NavType, ActionData.NavPointID, NavParam)
  ActionData.bNavigationRequested = true
  return true
end

function s_BW_InteractingObject_UIHookAction:DestroyNavigationTrackForAction(ActionData)
  if not ActionData.bNavigationRequested then
    return
  end
  ActionData.bNavigationRequested = false
  local NavModule = self:GetNavModule()
  if nil == NavModule then
    return
  end
  NavModule:RemoveNavigationPoint(self:GetNavType(), ActionData.NavPointID)
end

function s_BW_InteractingObject_UIHookAction:OnNavigationControllerReady(PointID, Controller)
  local ActionData = self:GetUIActionDataByHandleID(PointID)
  if not (nil ~= ActionData and ActionData.bNavigationRequested) or not self:IsWorldAllowed() then
    return false
  end
  ActionData.NavigationControllerID = Controller.ControllerID or Controller.WidgetControllerID
  ActionData.Controller = Controller
  ActionData.bVisualReady = false
  ActionData.bNavigationCreated = true
  if not self.bUnInitializing then
    self.OnUIActionNavigationCreated:Broadcast(ActionData.ActionID, ActionData, Controller)
  end
  return true
end

function s_BW_InteractingObject_UIHookAction:OnNavigationControllerDestroyed(PointID, Controller)
  local ActionData = self.UIActionTable[PointID] or self.DestroyingActionTable[PointID]
  if not ActionData or ActionData.Controller ~= Controller then
    return false
  end
  ActionData.Controller = nil
  ActionData.bVisualReady = false
  ActionData.bExecuting = false
  ActionData.State = "Inactive"
  ActionData = self.UIActionTable[PointID]
  if nil ~= ActionData then
    local DestroyControllerID = Controller.ControllerID or Controller.WidgetControllerID
    if nil ~= ActionData.NavigationControllerID and nil ~= DestroyControllerID and ActionData.NavigationControllerID ~= DestroyControllerID then
      return false
    end
    ActionData.NavigationControllerID = nil
    ActionData.bNavigationCreated = false
  else
    ActionData = self.DestroyingActionTable[PointID]
    if nil == ActionData then
      return false
    end
    self.DestroyingActionTable[PointID] = nil
  end
  if not self.bUnInitializing then
    self.OnUIActionNavigationDestroyed:Broadcast(ActionData.ActionID, ActionData, Controller)
    self:RefreshSelection()
  end
  return true
end

function s_BW_InteractingObject_UIHookAction:IsWorldAllowed()
  local State = _SP.WorldStateSystem:GetCurrentWorldState()
  return not self.bUnInitializing and not self.bChangingMap and (State == UE.EWorldState.EWS_Normal or State == UE.EWorldState.EWS_Fight)
end

function s_BW_InteractingObject_UIHookAction:UpdateFastTickRegistration()
  local bHasActions = next(self.UIActionTable) ~= nil
  local bShouldTick = self:IsWorldAllowed() and (bHasActions or self.bSpecialMoveBlocked == true)
  if bShouldTick and not bHasActions then
    for _, Data in pairs(self.DestroyingActionTable) do
      if Data.bExecuting then
        bShouldTick = false
        break
      end
    end
  end
  if bShouldTick then
    if nil == self.FastTickHandle then
      self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastTick)
    end
  elseif nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
end

function s_BW_InteractingObject_UIHookAction:GetGameTime()
  return UE.UGameplayStatics.GetTimeSeconds(_SP.GetWorld())
end

function s_BW_InteractingObject_UIHookAction:InitPriorityObservers()
  if self.UIActionSystem then
    return
  end
  self.UIActionSystem = self.ParentSubModule:GetSubModuleSystem("UIActionSystem")
  if self.UIActionSystem then
    self.PriorityHandles = {}
    for _, Name in ipairs({
      "AddUIAction",
      "RemoveUIAction",
      "RefreshUIAction",
      "SelectUIAction"
    }) do
      self.PriorityHandles[Name] = self.UIActionSystem["BindOn" .. Name](self.UIActionSystem, self, self.OnPriorityChanged)
    end
  end
end

function s_BW_InteractingObject_UIHookAction:HasHigherPriorityAction()
  self:InitPriorityObservers()
  local System = self.UIActionSystem
  if System then
    for _, Data in pairs(System:GetShowDataList()) do
      if Data.State ~= nil and Data.State < self.SubModuleConfig.ShowState.OutStart then
        return true
      end
    end
  end
  local Manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  local Info = Manager and Manager:GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if Info then
    local OK, HasTarget = Info:GetCurrentHasExecuteTarget_CPP()
    return OK and HasTarget
  end
  return false
end

function s_BW_InteractingObject_UIHookAction:OnPriorityChanged()
  if next(self.UIActionTable) == nil or not self:IsWorldAllowed() then
    return
  end
  self.BlockedThroughFrame = self.Frame + 1
  self:RefreshSelection()
end

function s_BW_InteractingObject_UIHookAction:SetInputBound(Bound)
  if self.bInputBound == Bound then
    return
  end
  local Input = self:GetOtherSubModule("InputSystem")
  if not Input then
    return
  end
  local Action = _SP.DataManager.DataEnumTypeConfig.InputAction.SpecialMoveAction
  if Bound then
    Input:BindInputStateAndInputActionForOtherSystem(Action, true, self, self.OnInputPressed)
  else
    Input:UnBindInputStateAndInputActionForOtherSystem(Action, true, self)
  end
  self.bInputBound = Bound
end

function s_BW_InteractingObject_UIHookAction:SetSpecialMoveBlocked(Blocked)
  if self.bSpecialMoveBlocked == Blocked then
    return
  end
  if not self.CharacterOperatorSystem then
    local Role = self:GetOtherSubModule("RoleManager")
    self.CharacterOperatorSystem = Role and Role:GetSubModuleSystem("CharacterOperatorSystem")
  end
  if not self.CharacterOperatorSystem then
    return
  end
  for _, Move in ipairs({
    UE.ESPSpecialMoveFunction.HookMove,
    UE.ESPSpecialMoveFunction.SM_RapidAscent,
    UE.ESPSpecialMoveFunction.SM_RapidDescent
  }) do
    self.CharacterOperatorSystem:SetSpecialMoveEnable(Move, not Blocked, SPECIAL_MOVE_SOURCE)
  end
  self.bSpecialMoveBlocked = Blocked
end

function s_BW_InteractingObject_UIHookAction:GetScreenScore(Data)
  local World = _SP.GetWorld()
  local Player = UE.UGameplayStatics.GetPlayerController(World, 0)
  if not Player then
    return nil
  end
  local Size = UE.UWidgetLayoutLibrary.GetViewportSize(World)
  if Size.X <= 0 or Size.Y <= 0 then
    return nil
  end
  local P = Data.Position
  local Screen = UE.FVector2D(0, 0)
  if not UE.UGameplayStatics.ProjectWorldToScreen(Player, UE.FVector(P.x, P.y, P.z), Screen, false) then
    return nil
  end
  if Screen.X < 0 or Screen.Y < 0 or Screen.X > Size.X or Screen.Y > Size.Y then
    return nil
  end
  local X, Y = Screen.X / Size.X - 0.5, Screen.Y / Size.Y - 0.5
  return X * X + Y * Y
end

function s_BW_InteractingObject_UIHookAction:SetActionState(Data, State)
  if Data.State == State then
    return
  end
  Data.State = State
  if Data.Controller then
    Data.Controller:ApplyActionState(State)
  end
  if not self.bUnInitializing then
    self.OnUIActionStateChanged:Broadcast(Data.ActionID, State)
  end
end

function s_BW_InteractingObject_UIHookAction:RefreshSelection()
  if self.bRefreshing or self.bUnInitializing then
    return
  end
  self.bRefreshing = true
  local Allowed = self:IsWorldAllowed()
  local Higher = Allowed and next(self.UIActionTable) ~= nil and self:HasHigherPriorityAction()
  if Higher then
    self.BlockedThroughFrame = self.Frame + 1
  end
  local Best, BestScore
  local HasExecuting = false
  for _, Data in pairs(self.UIActionTable) do
    HasExecuting = HasExecuting or true == Data.bExecuting
    if Allowed and not Higher and self.Frame > self.BlockedThroughFrame and Data.bVisualReady and not Data.bExecuting and type(Data.callback) == "function" and Data.luaobject then
      local Score = self:GetScreenScore(Data)
      if Score and (not Best or Data.ShowPriority > Best.ShowPriority or Data.ShowPriority == Best.ShowPriority and (BestScore > Score or Score == BestScore and (Data.ActionID == self.CurrentActionID or Best.ActionID ~= self.CurrentActionID and Data.ActionID < Best.ActionID))) then
        Best, BestScore = Data, Score
      end
    end
  end
  for _, Data in pairs(self.DestroyingActionTable) do
    HasExecuting = HasExecuting or true == Data.bExecuting
  end
  local ID = Best and Best.ActionID or nil
  self.CurrentActionID = ID
  for _, Data in pairs(self.UIActionTable) do
    if not Data.bExecuting then
      self:SetActionState(Data, Data == Best and "Valid" or "Inactive")
    end
  end
  if Allowed and (Best or HasExecuting or self.bSpecialMoveBlocked and self.Frame <= self.BlockedThroughFrame) then
    self.ReleaseSourceFrame = nil
    self:SetSpecialMoveBlocked(true)
  elseif self.bSpecialMoveBlocked then
    self.ReleaseSourceFrame = self.ReleaseSourceFrame or self.Frame + 1
    if not Allowed or self.Frame >= self.ReleaseSourceFrame then
      self:SetSpecialMoveBlocked(false)
    end
  end
  self:SetInputBound(Allowed and nil ~= Best)
  local Executable = nil ~= Best and self:GetGameTime() >= self.NextTriggerTime
  if self.LastNotifiedID ~= ID or self.LastNotifiedExecutable ~= Executable then
    self.LastNotifiedID, self.LastNotifiedExecutable = ID, Executable
    self.OnCurrentUIActionChanged:Broadcast(ID, Executable)
  end
  self.bRefreshing = false
  self:UpdateFastTickRegistration()
end

function s_BW_InteractingObject_UIHookAction:GetCurrentUIActionID()
  return self.CurrentActionID
end

function s_BW_InteractingObject_UIHookAction:CanExecuteUIAction(ActionID)
  local Data = self.UIActionTable[ActionID]
  return nil ~= ActionID and ActionID == self.CurrentActionID and nil ~= Data and Data.bVisualReady == true and not Data.bExecuting and self:IsWorldAllowed() and self.Frame > self.BlockedThroughFrame and not self:HasHigherPriorityAction() and nil ~= self:GetScreenScore(Data) and self:GetGameTime() >= self.NextTriggerTime
end

function s_BW_InteractingObject_UIHookAction:ExecuteAction(ActionID)
  if not self:CanExecuteUIAction(ActionID) then
    return false
  end
  local Data = self.UIActionTable[ActionID]
  if not Data.luaobject or type(Data.callback) ~= "function" then
    return false
  end
  local Object, Callback, Args = Data.luaobject, Data.callback, Data.args
  Data.bExecuting = true
  self.NextTriggerTime = self:GetGameTime() + math.max(0, self.SubModuleConfig.UIHookAction.TriggerInterval or 0)
  self.BlockedThroughFrame = self.Frame
  self:SetSpecialMoveBlocked(true)
  self:SetActionState(Data, "Executing")
  local Results = table.pack(Callback(Object, table.unpack(Args, 1, Args.n)))
  self:RefreshSelection()
  return true, Results
end

function s_BW_InteractingObject_UIHookAction:TryExecuteCurrentUIAction(ExpectedActionID)
  local ID = ExpectedActionID or self.CurrentActionID
  local Accepted = self:ExecuteAction(ID)
  return Accepted
end

function s_BW_InteractingObject_UIHookAction:OnInputPressed()
  self:TryExecuteCurrentUIAction()
end

function s_BW_InteractingObject_UIHookAction:OnVisualReady(ActionID, Controller)
  local Data = self.UIActionTable[ActionID]
  if not (Data and Data.Controller == Controller and Data.bNavigationRequested) or not self:IsWorldAllowed() then
    return
  end
  Data.bVisualReady = true
  self:RefreshSelection()
end

function s_BW_InteractingObject_UIHookAction:FinishRemoval(Data)
  self:DestroyNavigationTrackForAction(Data)
  if not Data.Controller then
    self.DestroyingActionTable[Data.ActionID] = nil
  end
end

function s_BW_InteractingObject_UIHookAction:OnActionAnimationFinished(ActionID, Controller, State)
  local Data = self.UIActionTable[ActionID] or self.DestroyingActionTable[ActionID]
  if not Data or Data.Controller ~= Controller then
    return
  end
  if "Executing" == State then
    Data.bExecuting = false
    if self.DestroyingActionTable[ActionID] then
      self:FinishRemoval(Data)
    end
    self:RefreshSelection()
  elseif "Leaving" == State then
    self:FinishRemoval(Data)
  end
end

function s_BW_InteractingObject_UIHookAction:ClearVisuals()
  self.CurrentActionID = nil
  self:SetInputBound(false)
  self:SetSpecialMoveBlocked(false)
  self.ReleaseSourceFrame = nil
  for _, List in ipairs({
    self.UIActionTable,
    self.DestroyingActionTable
  }) do
    for _, Data in pairs(List) do
      if Data.Controller then
        Data.Controller:CancelPresentation()
      end
      Data.bVisualReady, Data.bExecuting, Data.State = false, false, "Inactive"
      self:DestroyNavigationTrackForAction(Data)
    end
  end
  self:RefreshSelection()
end

function s_BW_InteractingObject_UIHookAction:OnWorldStateEnter()
  if not self:IsWorldAllowed() then
    self:ClearVisuals()
  else
    self:RefreshSelection()
  end
end

function s_BW_InteractingObject_UIHookAction:OnMainLevelSwitchStateChange(_, ArriveState)
  if ArriveState == UE.ESPGameMainLevelSwitchState.BeforeShowLoading then
    self.bChangingMap = true
    self:ClearVisuals()
    self.UIActionTable, self.DestroyingActionTable = {}, {}
    self.NextTriggerTime = 0
  elseif ArriveState == UE.ESPGameMainLevelSwitchState.SwitchMainLevelOver then
    self.bChangingMap = false
    self.World = _SP.GetWorld()
    self:RefreshSelection()
  end
end

function s_BW_InteractingObject_UIHookAction:OnFastTick()
  if self.bUnInitializing then
    return
  end
  if not self:IsWorldAllowed() then
    self:ClearVisuals()
    return
  end
  if next(self.UIActionTable) == nil and not self.bSpecialMoveBlocked then
    self:UpdateFastTickRegistration()
    return
  end
  self.Frame = self.Frame + 1
  local World = _SP.GetWorld()
  if self.World ~= World then
    self:ClearVisuals()
    self.UIActionTable = {}
    self.DestroyingActionTable = {}
    self.World = World
    self.NextTriggerTime = 0
  end
  if self:IsWorldAllowed() then
    for _, Data in pairs(self.UIActionTable) do
      if not Data.bNavigationRequested and not Data.Controller then
        self:CreateNavigationTrackForAction(Data)
      end
    end
  end
  self:RefreshSelection()
end

function s_BW_InteractingObject_UIHookAction:BindOnUIActionStateChanged(Object, Callback)
  return self.OnUIActionStateChanged:Register(Object, Callback)
end

function s_BW_InteractingObject_UIHookAction:UnBindOnUIActionStateChanged(Handle)
  self.OnUIActionStateChanged:UnRegister(Handle)
end

function s_BW_InteractingObject_UIHookAction:BindOnCurrentUIActionChanged(Object, Callback)
  return self.OnCurrentUIActionChanged:Register(Object, Callback)
end

function s_BW_InteractingObject_UIHookAction:UnBindOnCurrentUIActionChanged(Handle)
  self.OnCurrentUIActionChanged:UnRegister(Handle)
end

function s_BW_InteractingObject_UIHookAction:BindOnUIActionRegistered(Luaobject, Callback)
  return self.OnUIActionRegistered:Register(Luaobject, Callback)
end

function s_BW_InteractingObject_UIHookAction:UnBindOnUIActionRegistered(BindID)
  self.OnUIActionRegistered:UnRegister(BindID)
end

function s_BW_InteractingObject_UIHookAction:BindOnUIActionUnregistered(Luaobject, Callback)
  return self.OnUIActionUnregistered:Register(Luaobject, Callback)
end

function s_BW_InteractingObject_UIHookAction:UnBindOnUIActionUnregistered(BindID)
  self.OnUIActionUnregistered:UnRegister(BindID)
end

function s_BW_InteractingObject_UIHookAction:BindOnUIActionNavigationCreated(Luaobject, Callback)
  return self.OnUIActionNavigationCreated:Register(Luaobject, Callback)
end

function s_BW_InteractingObject_UIHookAction:UnBindOnUIActionNavigationCreated(BindID)
  self.OnUIActionNavigationCreated:UnRegister(BindID)
end

function s_BW_InteractingObject_UIHookAction:BindOnUIActionNavigationDestroyed(Luaobject, Callback)
  return self.OnUIActionNavigationDestroyed:Register(Luaobject, Callback)
end

function s_BW_InteractingObject_UIHookAction:UnBindOnUIActionNavigationDestroyed(BindID)
  self.OnUIActionNavigationDestroyed:UnRegister(BindID)
end

return s_BW_InteractingObject_UIHookAction
