local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Capture = {}
Capture.__index = Capture

local function TryWorldHeight(map, x, y)
  local candidates = {
    map and map.MapViewMgr,
    map and map.MapView,
    map and map.MapViewMgr and map.MapViewMgr.MapStatus,
    map
  }
  for _, object in ipairs(candidates) do
    if object then
      for _, name in ipairs({
        "GetWorldHeightAt",
        "GetHeightAtWorld",
        "RaycastWorldHeight",
        "GetWorldPositionAt"
      }) do
        if type(object[name]) == "function" then
          local ok, value = pcall(object[name], object, x, y)
          if ok then
            if type(value) == "table" then
              value = value.Z or value.z
            end
            value = tonumber(value)
            if value == value and value ~= math.huge and value ~= -math.huge then
              return value
            end
          end
        end
      end
    end
  end
  return nil
end

local function CurrentMap()
  local manager = _SP and _SP.ModuleManager
  local module = manager and manager:GetSubModule("BigMapSubModule")
  local view = module and module:GetViewModel()
  return view and view:GetWidgetLuaObject("UMG_BigMap_Main")
end

function Capture:IsCurrent()
  local owner, state = self.Owner, self.State
  return self.Active and owner.GameMapCapture == self and owner.ProductionState == state and nil ~= state and state:IsParameterSessionCurrent(self.SessionId) and _SP.ModuleManager.CurrentModule == self.MainModule and not _SP.SceneManager:IsLoading()
end

function Capture:Destroy(restore)
  self.Active = false
  local released = true
  if self.TickHandle then
    local ticker = _SP.LuaCoreTicker
    local ok, result = false
    if nil ~= ticker and type(ticker.UnRegisterLuaCoreTick) == "function" then
      ok, result = pcall(function()
        local unregistered = ticker:UnRegisterLuaCoreTick(self.TickHandle)
        return unregistered
      end)
    end
    if ok and false ~= result then
      self.TickHandle = nil
    else
      released = false
    end
  end
  if self.SwitcherHandle and self.SwitchWastedBindID then
    local ok, result = pcall(self.SwitcherHandle.UnRegisterSwitchWasted, self.SwitcherHandle, self.SwitchWastedBindID)
    if ok and false ~= result then
      self.SwitchWastedBindID = nil
    else
      released = false
    end
  end
  for i = #self.Handles, 1, -1 do
    local handle = self.Handles[i]
    local ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, handle)
    if ok and false ~= result then
      table.remove(self.Handles, i)
    else
      released = false
    end
  end
  if not released then
    return false
  end
  self.Map, self.Pointer = nil, nil
  if self.Owner.GameMapCapture == self then
    self.Owner.GameMapCapture = nil
  end
  if restore and self.Owner.ProductionState == self.State and not self.State.Closed and _SP.ModuleManager.CurrentModule == self.MainModule and not _SP.SceneManager:IsLoading() and Support.IsWidgetValid(self.Owner.WidgetBP) then
    self.Owner.WidgetBP:SetVisibility(UE.ESlateVisibility.Visible)
  end
  return true
end

function Capture:IsMapCurrent()
  local map = self.Map
  return map and CurrentMap() == map and map.bIsShow == true and Support.IsWidgetValid(map.WidgetBP) and map.MapView and Support.IsWidgetValid(map.MapView.Frame)
end

function Capture:Finish(result)
  local owner, current = self.Owner, self:IsCurrent()
  if not self:Destroy() then
    return false
  end
  if current and Support.IsWidgetValid(owner.WidgetBP) then
    owner.WidgetBP:SetVisibility(UE.ESlateVisibility.Visible)
    if result then
      owner:ShowResult(result, "map_capture")
    end
  end
end

function Capture:OnStart(_, info, position)
  if not (self:IsCurrent() and self:IsMapCurrent()) or self.Map.bCtrlPressed or self.Map.MapView:IsInTween() then
    return
  end
  if tostring(info.InputKey) ~= "LeftMouseButton" and not tostring(info.InputKey):match("Touch") then
    return
  end
  local geometry = self.Map.MapView.Frame:GetTickSpaceGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(geometry, position) then
    return
  end
  self.Pointer = {
    X = position.X,
    Y = position.Y,
    Key = tostring(info.InputKey),
    Moved = false
  }
end

function Capture:OnMove(_, info)
  local pointer = self.Pointer
  if not self:IsCurrent() or not pointer then
    return
  end
  local pos = info.CurrentStayPos
  if (pos.X - pointer.X) ^ 2 + (pos.Y - pointer.Y) ^ 2 > 64 then
    pointer.Moved = true
  end
end

function Capture:OnEnd(_, info, position)
  local pointer = self.Pointer
  self.Pointer = nil
  if not (self:IsCurrent() and self:IsMapCurrent() and pointer) or pointer.Moved or pointer.Key ~= tostring(info.InputKey) or self.Map.bCtrlPressed or self.Map.MapView:IsInTween() then
    return
  end
  if (position.X - pointer.X) ^ 2 + (position.Y - pointer.Y) ^ 2 > 64 then
    return
  end
  local geometry = self.Map.MapView.Frame:GetTickSpaceGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(geometry, position) then
    return
  end
  local localPosition = UE.USlateBlueprintLibrary.AbsoluteToLocal(geometry, position)
  local x, y = self.Map.MapViewMgr.MapStatus:PosMapToWorld(localPosition.X, localPosition.Y)
  self.PendingCoordinate = {
    X = x,
    Y = y,
    Z = TryWorldHeight(self.Map, x, y)
  }
end

function Capture:Bind(map)
  local widget = map.WidgetBP.TouchEventWidget
  self.Map = map
  for _, binding in ipairs({
    {
      widget.OnTouchedStart,
      self.OnStart
    },
    {
      widget.OnTouchedMove,
      self.OnMove
    },
    {
      widget.OnTouchedEnd,
      self.OnEnd
    }
  }) do
    local handle = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(binding[1], self, function(owner, ...)
      local ok, failure = pcall(binding[2], owner, ...)
      if not ok then
        owner:Fail(failure)
      end
    end)
    if nil == handle then
      error("game-map capture delegate unavailable")
    end
    self.Handles[#self.Handles + 1] = handle
  end
end

function Capture:Fail(failure)
  if _SP.Logger and _SP.Logger.LogWarn then
    _SP.Logger.LogWarn("QAGM\229\156\176\229\155\190\229\143\150\231\130\185\229\164\177\232\180\165: %s", tostring(failure))
  end
  self:Finish(Support.Result(false, "Unavailable", "\230\184\184\230\136\143\229\156\176\229\155\190\229\143\150\231\130\185\230\154\130\228\184\141\229\143\175\231\148\168"))
end

function Capture:Tick(delta)
  if not self:IsCurrent() then
    self:Destroy(true)
    return
  end
  if self.MapSwitchWasted then
    self:Finish(Support.Result(false, "Unavailable", "\230\184\184\230\136\143\229\156\176\229\155\190\229\143\150\231\130\185\230\154\130\228\184\141\229\143\175\231\148\168"))
    return
  end
  if self.PendingCoordinate then
    local result = self.State:CaptureMinimapPosition(self.SessionId, self.PendingCoordinate)
    self:Finish(result)
    return
  end
  local map = CurrentMap()
  if self.Map then
    if not (map == self.Map and Support.IsWidgetValid(map.WidgetBP)) or map.bIsShow ~= true then
      self:Finish(Support.Result(false, "Cancelled", "\229\183\178\229\143\150\230\182\136\229\156\176\229\155\190\229\143\150\231\130\185"))
    end
  elseif map and map.bIsShow == true and Support.IsWidgetValid(map.WidgetBP) and map.MapView and map.MapViewMgr and map.MapViewMgr.MapStatus then
    self:Bind(map)
    if Support.IsWidgetValid(self.Owner.WidgetBP) then
      self.Owner.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    self.Elapsed = self.Elapsed + (tonumber(delta) or 0)
    if self.Elapsed >= 15 then
      self:Finish(Support.Result(false, "Unavailable", "\232\175\183\229\133\136\230\137\147\229\188\128\230\184\184\230\136\143\229\156\176\229\155\190"))
    end
  end
end

function Capture.Start(owner, sessionId)
  local state = owner.ProductionState
  local session = state and state:GetParameterSession()
  if not session or session.Id ~= sessionId or not session.IsMinimap then
    return Support.Result(false, "ExpiredSession", "\228\189\141\231\189\174\231\188\150\232\190\145\228\188\154\232\175\157\229\183\178\229\164\177\230\149\136")
  end
  if owner.GameMapCapture then
    return Support.Result(false, "Pending", "\230\173\163\229\156\168\231\173\137\229\190\133\229\156\176\229\155\190\229\143\150\231\130\185")
  end
  local self = setmetatable({
    Owner = owner,
    State = state,
    SessionId = sessionId,
    MainModule = _SP.ModuleManager.CurrentModule,
    Active = true,
    Handles = {},
    Elapsed = 0
  }, Capture)
  owner.GameMapCapture = self
  local ok, failure = pcall(function()
    local map = CurrentMap()
    if not map or map.bIsShow ~= true then
      local controller = _SP.SystemFunctionController
      self.SwitcherHandle = controller:SwitchMutexGroup("BigMapPanel", controller.Config.SwitchReason.UserOperation, "BigMapPanel", {}, false)
      if not self.SwitcherHandle then
        error("game-map switch unavailable")
      end
      self.SwitchWastedBindID = self.SwitcherHandle:RegisterSwitchWasted(self, function(capture)
        capture.MapSwitchWasted = true
      end)
      if not self.SwitchWastedBindID or -1 == self.SwitchWastedBindID then
        error("game-map switch listener unavailable")
      end
    end
    self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, function(capture, delta)
      local tickOk, tickFailure = pcall(capture.Tick, capture, delta)
      if not tickOk then
        capture:Fail(tickFailure)
      end
    end)
    if not self.TickHandle then
      error("game-map capture ticker unavailable")
    end
  end)
  if not ok then
    self:Fail(failure)
    return Support.Result(false, "Unavailable", "\230\184\184\230\136\143\229\156\176\229\155\190\229\143\150\231\130\185\230\154\130\228\184\141\229\143\175\231\148\168")
  end
  return Support.Result(true, "AwaitingCoordinate", "\232\175\183\229\156\168\230\184\184\230\136\143\229\156\176\229\155\190\229\141\149\229\135\187\228\189\141\231\189\174\239\188\140\229\133\179\233\151\173\229\156\176\229\155\190\229\143\175\229\143\150\230\182\136")
end

return Capture
