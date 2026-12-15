local s_InteractingObject_UIActionSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local NextInstOrder = 0
local NextUIActionID = 0

function s_InteractingObject_UIActionSystem:OnConstruct(waitingList)
  self.ShowTbl = {
    [UE.EWorldState.EWS_Min] = 0,
    [UE.EWorldState.EWS_Normal] = 1,
    [UE.EWorldState.EWS_Focus] = 0,
    [UE.EWorldState.EWS_Interrogate] = 0,
    [UE.EWorldState.EWS_PostFight] = 0,
    [UE.EWorldState.EWS_Fight] = 0,
    [UE.EWorldState.EWS_PreFight] = 0,
    [UE.EWorldState.EWS_Dialogue] = 0,
    [UE.EWorldState.EWS_Die] = 0,
    [UE.EWorldState.EWS_PreInteractive] = 1,
    [UE.EWorldState.EWS_Interactive] = 1,
    [UE.EWorldState.EWS_Max] = 0,
    [UE.EWorldState.EWS_MAX] = 0
  }
  self.RefreshType = {
    Add = 1,
    Reduce = 2,
    StateChange = 3
  }
end

function s_InteractingObject_UIActionSystem:OnInitialize(waitingList)
  self.bIsShowActionList = false
  self.UIActionTable = {}
  self.InstOrderTable = {}
  self.OnRefrshUIActionTable = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.EnterWorldState_Handle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
end

function s_InteractingObject_UIActionSystem:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.EnterWorldState_Handle)
  self.UIActionTable = nil
end

function s_InteractingObject_UIActionSystem:OnInitializeNetworkData(waitingList)
end

function s_InteractingObject_UIActionSystem:OnActive()
end

function s_InteractingObject_UIActionSystem:OnClear(waitingList)
end

function s_InteractingObject_UIActionSystem:OnCoreTick()
end

function s_InteractingObject_UIActionSystem:OnWorldStateEnter(FromWorldState, ToWorldState)
  self:RefreshUIList(self.RefreshType.StateChange)
end

function s_InteractingObject_UIActionSystem:RegisterUIAction(InteractingInstanceID, ActionShowNameID, ActionIcon, ShowPriority, luaobject, callback, ...)
  _SP.Logger.LogWithGFrameNumber("s_InteractingObject_UIActionSystem:RegisterUIAction InteractingInstanceID : %s , ActionShowNameID : %s UIActionID : %s", tostring(InteractingInstanceID), tostring(ActionShowNameID), tostring(NextUIActionID))
  NextUIActionID = NextUIActionID + 1
  self.UIActionTable = self.UIActionTable or {}
  self.UIActionTable[InteractingInstanceID] = self.UIActionTable[InteractingInstanceID] or {}
  if not self.InstOrderTable[InteractingInstanceID] then
    NextInstOrder = NextInstOrder + 1
    self.InstOrderTable[InteractingInstanceID] = NextInstOrder
  end
  local handle = {
    InteractingInstanceID = InteractingInstanceID,
    ActionID = NextUIActionID,
    ActionName = ActionShowNameID,
    ActionIcon = ActionIcon,
    ShowPriority = ShowPriority or 0,
    luaobject = luaobject,
    callback = callback,
    args = {
      ...
    }
  }
  self.UIActionTable[InteractingInstanceID][NextUIActionID] = handle
  self:RefreshUIList(self.RefreshType.Add, InteractingInstanceID)
  return NextUIActionID
end

function s_InteractingObject_UIActionSystem:UnRegisterUIAction(InstanceID, UIActionID)
  _SP.Logger.LogWithGFrameNumber("s_InteractingObject_UIActionSystem:UnRegisterUIAction InteractingInstanceID : %s , ActionShowNameID : %s", tostring(InstanceID), tostring(UIActionID))
  self.LastInstID = InstanceID
  local removeKeyList = {}
  local ActionIdex = 0
  for k, v in pairs(self.UIActionTable) do
    if nil ~= v[UIActionID] then
      ActionIdex = self:GetActionIndex(k, UIActionID)
      v[UIActionID] = nil
    end
    local bIsEmpty = true
    for InstanceID, Table in pairs(v) do
      bIsEmpty = false
    end
    if true == bIsEmpty then
      table.insert(removeKeyList, k)
    end
  end
  for k, v in pairs(removeKeyList) do
    self.UIActionTable[v] = nil
    self.InstOrderTable[v] = nil
  end
  self:RefreshUIList(self.RefreshType.Reduce, ActionIdex)
end

function s_InteractingObject_UIActionSystem:RefreshUIList(RefreshType, Param)
  local bIsEmpty = true
  for key, value in pairs(self.UIActionTable) do
    bIsEmpty = false
    break
  end
  if false == bIsEmpty then
    local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
    local showvalue = self.ShowTbl[WorldState]
    if 1 == showvalue then
      self.ParentSubModule:OpenWidget("UMG_BigWorld_InteractingObject_MultiList")
      self.bIsShowActionList = true
    elseif self.bIsShowActionList == true then
      self.ParentSubModule:CloseWidget("UMG_BigWorld_InteractingObject_MultiList")
      self.bIsShowActionList = false
    end
  elseif self.bIsShowActionList == true then
    self.ParentSubModule:CloseWidget("UMG_BigWorld_InteractingObject_MultiList")
    self.bIsShowActionList = false
  end
  if self.OnRefrshUIActionTable ~= nil then
    self.OnRefrshUIActionTable:Broadcast(RefreshType, Param)
  end
end

function s_InteractingObject_UIActionSystem:GetActionIndex(InstanceID, ActionID)
  local bIsNormal = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal
  local NowOrder = self.InstOrderTable[InstanceID]
  local ForwardNum = 0
  if bIsNormal then
    for k, v in pairs(self.UIActionTable) do
      if NowOrder > self.InstOrderTable[k] then
        ForwardNum = ForwardNum + _SP.SPUtil.CountTableNum(v)
      end
    end
  end
  for k, v in pairs(self.UIActionTable[InstanceID]) do
    if k <= ActionID then
      ForwardNum = ForwardNum + 1
    end
  end
  if ForwardNum <= 0 then
    _SP.Logger.LogWithGFrameNumber("s_InteractingObject_UIActionSystem:GetActionIndex() Index is Error, WorldState is UE.EWorldState.EWS_Normal? %s, InstID: %d, ActionID: %d", bIsNormal, InstanceID, ActionID)
  end
  return ForwardNum
end

function s_InteractingObject_UIActionSystem:GetIdByIndex(Index)
  local bIsNormal = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal
  local InstID = -1
  local ActionID = -1
  local ActionNum = 0
  if bIsNormal then
    local OrderTemp = {}
    for k, v in pairs(self.InstOrderTable) do
      OrderTemp[#OrderTemp + 1] = {Inst = k, Order = v}
    end
    table.sort(OrderTemp, function(a, b)
      return a.Order < b.Order
    end)
    for i, v in ipairs(OrderTemp) do
      ActionNum = ActionNum + _SP.SPUtil.CountTableNum(self.UIActionTable[v.Inst])
      if Index <= ActionNum then
        ActionNum = ActionNum - _SP.SPUtil.CountTableNum(self.UIActionTable[v.Inst])
        InstID = v.Inst
        break
      end
    end
  else
    InstID = self.LastInstID
  end
  local Temp = {}
  for k, v in pairs(self.UIActionTable[InstID]) do
    Temp[#Temp + 1] = v
  end
  table.sort(Temp, function(a, b)
    return a.ActionID < b.ActionID
  end)
  ActionID = Temp[Index - ActionNum].ActionID
  return InstID, ActionID
end

function s_InteractingObject_UIActionSystem:CallActionEvent(Index)
  if self.UIActionTable == nil then
    return false
  end
  local InstID, ActionID = self:GetIdByIndex(Index)
  local bSucc = false
  if self.UIActionTable[InstID] ~= nil and self.UIActionTable[InstID][ActionID] ~= nil then
    local handle = self.UIActionTable[InstID][ActionID]
    local LuaTable = handle.luaobject
    local CallFunction = handle.callback
    local args = handle.args
    bSucc = CallFunction(LuaTable, table.unpack(args))
  end
  return bSucc
end

function s_InteractingObject_UIActionSystem:GetActionInfo(Index)
  local InstID, ActionID = self:GetIdByIndex(Index)
  local Info = self.UIActionTable[InstID][ActionID]
  return Info
end

function s_InteractingObject_UIActionSystem:GetNowActionNum()
  local bIsNormal = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal
  local Num = 0
  if bIsNormal then
    for k, v in pairs(self.UIActionTable) do
      Num = Num + _SP.SPUtil.CountTableNum(v)
    end
  else
    Num = _SP.SPUtil.CountTableNum(self.UIActionTable[self.LastInstID])
  end
  return Num
end

function s_InteractingObject_UIActionSystem:GetLastInstID()
  return self.LastInstID
end

return s_InteractingObject_UIActionSystem
