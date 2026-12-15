local s_BW_InteractingObject_UIActionSystem_K2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ShowTbl = {
  [UE.EWorldState.EWS_Normal] = true,
  [UE.EWorldState.EWS_PreInteractive] = true,
  [UE.EWorldState.EWS_Interactive] = true
}
local LOG_TAG = "[MultiListK3]:{UIActionSystem} "

local function CompareShowDataPriority(Left, Right)
  if Left.ShowPriority == Right.ShowPriority then
    return Left.HandleID < Right.HandleID
  end
  return Left.ShowPriority > Right.ShowPriority
end

local function FormatHandleOrder(OrderList)
  if nil == OrderList or 0 == #OrderList then
    return "empty"
  end
  return table.concat(OrderList, ",")
end

function s_BW_InteractingObject_UIActionSystem_K2:LogShowListSnapshot(Context, ExtraInfo)
  local Parts = {}
  for Index, Value in ipairs(self.ShowDataList) do
    table.insert(Parts, string.format("%d:H%d,P%d,S%d", Index, Value.HandleID, Value.ShowPriority or 0, Value.State or -1))
  end
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " %s | ShowLen=%d DataLen=%d NowInst=%s WorldState=%s%s | List[%s]", tostring(Context), self.ShowLength or 0, self.DataLength or 0, tostring(self.NowInstanceID), tostring(_SP.WorldStateSystem:GetCurrentWorldState()), ExtraInfo and " | " .. ExtraInfo or "", #Parts > 0 and table.concat(Parts, "; ") or "empty")
end

function s_BW_InteractingObject_UIActionSystem_K2:LogSyncAction(Action, OldOrder, NewOrder, ExtraInfo)
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " SyncAction=%s | OldOrder[%s] NewOrder[%s]%s", tostring(Action), FormatHandleOrder(OldOrder), FormatHandleOrder(NewOrder), ExtraInfo and " | " .. ExtraInfo or "")
end

function s_BW_InteractingObject_UIActionSystem_K2:OnInitialize(waitingList)
  self.ShowDataList = {}
  self.HandleMap = {}
  self.UIActionTable = {}
  self.NextHandleID = 0
  self.DataLength = 0
  self.ShowLength = 0
  self.NowInstanceID = nil
  self.NowSelectedInstanceID = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader("s_BW_InteractingObject_UIActionSystem_K2")
  self.OnRemoveUIAction = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAddUIAction = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRefreshUIAction = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectUIAction = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:OnWorldStateEnter()
  self.EnterWorldState_Handle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
end

function s_BW_InteractingObject_UIActionSystem_K2:GetCharacterOperatorSystem()
  if self.CharacterOperatorSystem ~= nil then
    return self.CharacterOperatorSystem
  else
    local RoleManagerModule = self:GetOtherSubModule("RoleManager")
    if RoleManagerModule then
      self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    else
      _SP.Logger.LogWarn("s_BW_InteractingObject_UIActionSystem_K2:OnInitialize RoleManagerModule is nil")
    end
  end
  return self.CharacterOperatorSystem
end

function s_BW_InteractingObject_UIActionSystem_K2:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.EnterWorldState_Handle)
  self.UIActionTable = {}
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_BW_InteractingObject_UIActionSystem_K2:OnConstruct(waitingList)
end

function s_BW_InteractingObject_UIActionSystem_K2:OnClear(waitingList)
end

function s_BW_InteractingObject_UIActionSystem_K2:RegisterUIAction(InteractingInstanceID, ActionShowNameID, ActionIcon, ShowPriority, luaobject, callback, ...)
  self.NextHandleID = self.NextHandleID + 1
  self.DataLength = self.DataLength + 1
  self.UIActionTable[InteractingInstanceID] = self.UIActionTable[InteractingInstanceID] or {}
  if not ActionIcon or "" == ActionIcon then
    ActionIcon = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Interaction.T_Navigation_Hud_Interaction"
  end
  self.UIActionTable[InteractingInstanceID][self.NextHandleID] = {
    InstanceID = InteractingInstanceID,
    ActionID = self.NextHandleID,
    ActionName = ActionShowNameID,
    ActionIcon = ActionIcon,
    ShowPriority = ShowPriority or 0,
    luaobject = luaobject,
    callback = callback,
    args = {
      ...
    }
  }
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if ShowTbl[WorldState] then
    if WorldState == UE.EWorldState.EWS_Normal then
      self.NowInstanceID = nil
    elseif not self.NowInstanceID then
      self.NowInstanceID = InteractingInstanceID
    end
  end
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " Register | HandleID=%d InstID=%s NameID=%s Priority=%s WorldState=%s", self.NextHandleID, tostring(InteractingInstanceID), tostring(ActionShowNameID), tostring(ShowPriority or 0), tostring(WorldState))
  self.IconLoader:LoadIcon(ActionIcon, self, self.OnAddNewData, InteractingInstanceID, self.NextHandleID)
  return self.NextHandleID
end

function s_BW_InteractingObject_UIActionSystem_K2:OnAddNewData(ImgTexture, InteractingInstanceID, HandleID)
  if not ImgTexture then
    _SP.Logger.Log(LOG_TAG .. " s_BW_InteractingObject_UIActionSystem_K2:OnAddNewData \229\155\190\230\160\135\229\138\160\232\189\189\229\164\177\232\180\165")
    return
  end
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if not ShowTbl[WorldState] then
    _SP.Logger.Log(LOG_TAG .. " s_BW_InteractingObject_UIActionSystem_K2:OnAddNewData \229\189\147\229\137\141\228\184\150\231\149\140\231\138\182\230\128\129\228\184\141\230\148\175\230\140\129")
    return
  end
  local bShouldSyncShowList = self.UIActionTable and self.UIActionTable[InteractingInstanceID]
  if not bShouldSyncShowList or _SP.SPUtil.CountTableNum(bShouldSyncShowList) <= 0 then
    _SP.Logger.Log(LOG_TAG .. " s_BW_InteractingObject_UIActionSystem_K2:OnAddNewData UIActionTable\228\184\186\231\169\186")
    return
  end
  if not bShouldSyncShowList[HandleID] then
    _SP.Logger.Log(LOG_TAG .. " s_BW_InteractingObject_UIActionSystem_K2:OnAddNewData HandleID\228\184\141\229\173\152\229\156\168")
    return
  end
  if not self.NowInstanceID or self.NowInstanceID == InteractingInstanceID then
    self:SyncShowListAfterDataChange(true)
  end
  self:LogShowListSnapshot("Register.End", "HandleID=" .. HandleID)
  self:CheckCurrentUIActionNum()
end

function s_BW_InteractingObject_UIActionSystem_K2:UnRegisterUIAction(InstanceID, UIActionID)
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " UnRegister | HandleID=%s InstID=%s", tostring(UIActionID), tostring(InstanceID))
  if not self.UIActionTable[InstanceID] then
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " UnRegister.Skip | InstID=%s not found", tostring(InstanceID))
    return
  end
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  local bShouldSyncShowList = ShowTbl[WorldState] and (not self.NowInstanceID or self.NowInstanceID == InstanceID)
  self:LogShowListSnapshot("UnRegister.Before", "HandleID=" .. tostring(UIActionID) .. " Sync=" .. tostring(bShouldSyncShowList))
  if self.UIActionTable[InstanceID][UIActionID] then
    self.DataLength = self.DataLength - 1
    self.UIActionTable[InstanceID][UIActionID] = nil
  end
  if bShouldSyncShowList then
    self:SyncShowListAfterDataChange(false, UIActionID)
  else
    local Index = self:GetShowIndextByHandleID(UIActionID)
    if Index then
      self.ShowDataList[Index].NeedRemove = true
      self.ShowDataList[Index].State = self.SubModuleConfig.ShowState.OutStart
      self.OnRemoveUIAction:Broadcast(Index)
    end
  end
  self:LogShowListSnapshot("UnRegister.End", "HandleID=" .. tostring(UIActionID))
  self:CheckCurrentUIActionNum()
end

local CharacterOperatorSystem

function s_BW_InteractingObject_UIActionSystem_K2:CheckCurrentUIActionNum()
  CharacterOperatorSystem = self:GetCharacterOperatorSystem()
  if not CharacterOperatorSystem then
    _SP.Logger.LogWithGFrameNumber("s_BW_InteractingObject_UIActionSystem_K2:CheckCurrentUIActionNum CharacterOperatorSystem is nil")
    return
  end
  local bToDisableSpecialMove = false
  if self.DataLength and self.DataLength > 0 then
    local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
    if not ShowTbl[WorldState] then
      bToDisableSpecialMove = false
      return
    end
    bToDisableSpecialMove = true
  else
    bToDisableSpecialMove = false
  end
  if true == bToDisableSpecialMove then
    CharacterOperatorSystem:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.HookMove, false, "s_BW_InteractingObject_UIActionSystem_K2")
    CharacterOperatorSystem:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.SM_RapidAscent, false, "s_BW_InteractingObject_UIActionSystem_K2")
    CharacterOperatorSystem:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.SM_RapidDescent, false, "s_BW_InteractingObject_UIActionSystem_K2")
  else
    CharacterOperatorSystem:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.HookMove, true, "s_BW_InteractingObject_UIActionSystem_K2")
    CharacterOperatorSystem:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.SM_RapidAscent, true, "s_BW_InteractingObject_UIActionSystem_K2")
    CharacterOperatorSystem:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.SM_RapidDescent, true, "s_BW_InteractingObject_UIActionSystem_K2")
  end
end

function s_BW_InteractingObject_UIActionSystem_K2:OnWorldStateEnter(FromWorldState, ToWorldState)
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " WorldStateEnter | From=%s To=%s", tostring(FromWorldState), tostring(ToWorldState))
  local TargetList = self:BuildShowDataList()
  if self:IsSameShowDataList(self.ShowDataList, TargetList) then
    if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
      self.NowInstanceID = nil
      self.ClickHandleID = nil
    end
    self.OnRefreshUIAction:Broadcast()
    self:LogShowListSnapshot("WorldStateEnter.KeepDisplay")
    self:CheckCurrentUIActionNum()
    return
  end
  local RetainedHandles = {}
  for _, Value in ipairs(self.ShowDataList) do
    if Value.State < self.SubModuleConfig.ShowState.OutStart then
      RetainedHandles[Value.HandleID] = true
    end
  end
  for key, value in pairs(self.ShowDataList) do
    local RemoveIndex = self:SwitchUIActionState(value.HandleID, self.SubModuleConfig.ShowState.OutStart)
    if RemoveIndex then
      self.OnRemoveUIAction:Broadcast(RemoveIndex)
    end
  end
  self:UpdateAllUIAction()
  for key, value in pairs(self.ShowDataList) do
    if RetainedHandles[value.HandleID] then
      value.State = self.SubModuleConfig.ShowState.OnDisplay
    end
    self.OnAddUIAction:Broadcast(key, self.ShowDataList[key])
  end
  self:LogShowListSnapshot("WorldStateEnter.End")
  self:CheckCurrentUIActionNum()
end

function s_BW_InteractingObject_UIActionSystem_K2:IsSameShowDataList(OldList, NewList)
  if #OldList ~= #NewList then
    return false
  end
  for Index, Value in ipairs(OldList) do
    local NewValue = NewList[Index]
    if Value.State >= self.SubModuleConfig.ShowState.OutStart or Value.NeedRemove or Value.HandleID ~= NewValue.HandleID or Value.InstanceID ~= NewValue.InstanceID or Value.ActionName ~= NewValue.ActionName or Value.ActionIcon ~= NewValue.ActionIcon or Value.ShowPriority ~= NewValue.ShowPriority then
      return false
    end
  end
  return true
end

function s_BW_InteractingObject_UIActionSystem_K2:GetActiveShowHandleOrder()
  local HandleOrder = {}
  for _, value in ipairs(self.ShowDataList) do
    if value.State < self.SubModuleConfig.ShowState.OutStart then
      table.insert(HandleOrder, value.HandleID)
    end
  end
  return HandleOrder
end

function s_BW_InteractingObject_UIActionSystem_K2:IsSameHandleOrder(OldOrder, NewOrder)
  if #OldOrder ~= #NewOrder then
    return false
  end
  for Index, HandleID in ipairs(OldOrder) do
    if NewOrder[Index] ~= HandleID then
      return false
    end
  end
  return true
end

function s_BW_InteractingObject_UIActionSystem_K2:IsAppendHandleOrder(OldOrder, NewOrder)
  if #NewOrder ~= #OldOrder + 1 then
    return false
  end
  for Index, HandleID in ipairs(OldOrder) do
    if NewOrder[Index] ~= HandleID then
      return false
    end
  end
  return true
end

function s_BW_InteractingObject_UIActionSystem_K2:SyncShowListAfterDataChange(bIsRegister, RemovedHandleID)
  local TargetList = self:BuildShowDataList()
  local bSameData = self:IsSameShowDataList(self.ShowDataList, TargetList)
  if bSameData then
    if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
      self.NowInstanceID = nil
      self.ClickHandleID = nil
    end
    self.OnRefreshUIAction:Broadcast()
    self:LogShowListSnapshot("Sync.KeepDisplay")
    return
  end
  local OldStateMap = {}
  local OldOrder = self:GetActiveShowHandleOrder()
  for _, value in ipairs(self.ShowDataList) do
    if value.State < self.SubModuleConfig.ShowState.OutStart then
      OldStateMap[value.HandleID] = value.State
    end
  end
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " SyncStart | IsRegister=%s RemovedHandleID=%s OldOrder[%s]", tostring(bIsRegister), tostring(RemovedHandleID), FormatHandleOrder(OldOrder))
  self:UpdateAllUIAction()
  for _, value in ipairs(self.ShowDataList) do
    if nil ~= OldStateMap[value.HandleID] then
      value.State = OldStateMap[value.HandleID]
    end
  end
  local NewOrder = {}
  for _, value in ipairs(self.ShowDataList) do
    table.insert(NewOrder, value.HandleID)
  end
  if bIsRegister then
    if 0 == #OldOrder and nil == next(OldStateMap) then
      self:LogSyncAction("AddAll.FirstOpen", OldOrder, NewOrder)
      for Index, value in ipairs(self.ShowDataList) do
        self.OnAddUIAction:Broadcast(Index, value)
      end
      self:LogShowListSnapshot("SyncEnd")
      return
    end
    if 0 == #OldOrder and nil ~= next(OldStateMap) then
      for _, HandleID in ipairs(NewOrder) do
        if nil == OldStateMap[HandleID] then
          self:LogSyncAction("Refresh.AfterOutAnim", OldOrder, NewOrder, "NewHandleID=" .. HandleID)
          self.OnRefreshUIAction:Broadcast()
          self:LogShowListSnapshot("SyncEnd")
          return
        end
      end
      self:LogSyncAction("Skip.NoNewHandle", OldOrder, NewOrder)
      self:LogShowListSnapshot("SyncEnd")
      return
    end
    if self:IsAppendHandleOrder(OldOrder, NewOrder) then
      self:LogSyncAction("AddOne.Append", OldOrder, NewOrder, "AddIndex=" .. #NewOrder)
      self.OnAddUIAction:Broadcast(#NewOrder, self.ShowDataList[#NewOrder])
      self:LogShowListSnapshot("SyncEnd")
      return
    end
    self:LogSyncAction("Refresh.ContentChanged", OldOrder, NewOrder)
    self.OnRefreshUIAction:Broadcast()
    self:LogShowListSnapshot("SyncEnd")
    return
  end
  if not bIsRegister then
    if 0 == #NewOrder then
      if #OldOrder > 0 then
        self:LogSyncAction("Refresh.CloseAll", OldOrder, NewOrder)
        self.OnRefreshUIAction:Broadcast()
      else
        self:LogSyncAction("Skip.AlreadyEmpty", OldOrder, NewOrder)
      end
      self:LogShowListSnapshot("SyncEnd")
      return
    end
    if #NewOrder ~= #OldOrder then
      self:LogSyncAction("Refresh.CountChanged", OldOrder, NewOrder, string.format("Old=%d New=%d", #OldOrder, #NewOrder))
      self.OnRefreshUIAction:Broadcast()
      self:LogShowListSnapshot("SyncEnd")
      return
    end
    self:LogSyncAction("Refresh.UnregisterContentChanged", OldOrder, NewOrder)
    self.OnRefreshUIAction:Broadcast()
    self:LogShowListSnapshot("SyncEnd")
    return
  end
end

function s_BW_InteractingObject_UIActionSystem_K2:BuildShowDataList()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if not ShowTbl[WorldState] then
    return {}
  end
  local InstanceID = self.NowInstanceID
  if WorldState == UE.EWorldState.EWS_Normal then
    InstanceID = nil
  end
  local ShowDataList = {}
  if InstanceID then
    for HandleID, value in pairs(self.UIActionTable[InstanceID] or {}) do
      local ShowData = {
        InstanceID = value.InstanceID,
        HandleID = value.ActionID,
        ActionName = value.ActionName,
        ActionIcon = value.ActionIcon,
        ShowPriority = value.ShowPriority,
        NeedRemove = false,
        State = self.SubModuleConfig.ShowState.LogStart
      }
      table.insert(ShowDataList, ShowData)
    end
  else
    for InstanceID, InstanceData in pairs(self.UIActionTable) do
      for HandleID, value in pairs(self.UIActionTable[InstanceID]) do
        local ShowData = {
          InstanceID = value.InstanceID,
          HandleID = value.ActionID,
          ActionName = value.ActionName,
          ActionIcon = value.ActionIcon,
          ShowPriority = value.ShowPriority,
          NeedRemove = false,
          State = self.SubModuleConfig.ShowState.LogStart
        }
        table.insert(ShowDataList, ShowData)
      end
    end
  end
  table.sort(ShowDataList, CompareShowDataPriority)
  return ShowDataList
end

function s_BW_InteractingObject_UIActionSystem_K2:UpdateAllUIAction()
  local ShowDataList = self:BuildShowDataList()
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
    self.NowInstanceID = nil
    self.ClickHandleID = nil
  end
  self.ShowDataList = ShowDataList
  self.HandleMap = {}
  self.ShowLength = #self.ShowDataList
  for key, value in pairs(self.ShowDataList) do
    self.HandleMap[value.HandleID] = key
  end
  self:LogShowListSnapshot("UpdateAllUIAction")
end

function s_BW_InteractingObject_UIActionSystem_K2:ClearAllUIAction()
  local Number = 0
  for key, value in pairs(self.ShowDataList) do
    if value.NeedRemove and self.UIActionTable[value.InstanceID] and self.UIActionTable[value.InstanceID][value.HandleID] then
      Number = Number + 1
      self.UIActionTable[value.InstanceID][value.HandleID] = nil
      self.DataLength = self.DataLength - 1
    end
  end
  self.ShowLength = 0
  self.ShowDataList = {}
  self.HandleMap = {}
  self:CheckCurrentUIActionNum()
end

function s_BW_InteractingObject_UIActionSystem_K2:AddNewUIAction(InGas)
  local ShowData = {
    InstanceID = InGas.InstanceID,
    HandleID = InGas.ActionID,
    ActionName = InGas.ActionName,
    ActionIcon = InGas.ActionIcon,
    ShowPriority = InGas.ShowPriority or 0,
    NeedRemove = false,
    State = self.SubModuleConfig.ShowState.LogStart
  }
  self.ShowLength = self.ShowLength + 1
  table.insert(self.ShowDataList, ShowData)
  self.HandleMap[ShowData.HandleID] = #self.ShowDataList
  return self.ShowLength
end

function s_BW_InteractingObject_UIActionSystem_K2:SwitchUIActionState(HandleID, InState, NeedRemove)
  if self.HandleMap[HandleID] == nil then
    return nil
  end
  local index = self.HandleMap[HandleID]
  if nil == self.ShowDataList[index] then
    return nil
  end
  if not InState then
    return nil
  end
  if InState > self.ShowDataList[index].State then
    self.ShowDataList[index].State = InState
    if InState == self.SubModuleConfig.ShowState.OutStart then
      self.ShowLength = self.ShowLength - 1
      if nil ~= NeedRemove then
        self.ShowDataList[index].NeedRemove = NeedRemove
      end
      self:RemoveUIAction(index)
    end
  end
  return index
end

function s_BW_InteractingObject_UIActionSystem_K2:RemoveUIAction(InIndex)
  if self.ShowDataList[InIndex] == nil then
    return
  end
  local HandleID = self.ShowDataList[InIndex].HandleID
  local InstanceID = self.ShowDataList[InIndex].InstanceID
  local NeedRemove = self.ShowDataList[InIndex].NeedRemove
  if NeedRemove and self.UIActionTable[InstanceID] and self.UIActionTable[InstanceID][HandleID] then
    self.DataLength = self.DataLength - 1
    self.UIActionTable[InstanceID][HandleID] = nil
    self.HandleMap[HandleID] = nil
  end
  self:CheckCurrentUIActionNum()
end

function s_BW_InteractingObject_UIActionSystem_K2:ClickUIActionByHandleID(Index)
  local State = self:GetShowDataStateByIndex(Index)
  local HandleID = self:GetShowDataHandleIdByIndex(Index)
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " Click | Index=%s HandleID=%s State=%s ShowLen=%d", tostring(Index), tostring(HandleID), tostring(State), self.ShowLength or 0)
  if not State or State == self.SubModuleConfig.ShowState.OutStart then
    self:LogShowListSnapshot("Click.Fail.InvalidState", "Index=" .. tostring(Index))
    return false
  end
  local UIActionData = self:GetUIActionDataByHandleID(HandleID)
  if UIActionData and UIActionData.luaobject and UIActionData.callback then
    self.NowInstanceID = UIActionData.InstanceID
    self.ClickHandleID = HandleID
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " Click.Success | Index=%s HandleID=%s InstID=%s", tostring(Index), tostring(HandleID), tostring(UIActionData.InstanceID))
    return UIActionData.callback(UIActionData.luaobject, table.unpack(UIActionData.args))
  end
  self:LogShowListSnapshot("Click.Fail.NoData", "Index=" .. tostring(Index) .. " HandleID=" .. tostring(HandleID))
  return false
end

function s_BW_InteractingObject_UIActionSystem_K2:SelectUIActionByHandleID(Index)
  if nil == Index then
    self.NowSelectedInstanceID = nil
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " Select | Index=nil")
    self.OnSelectUIAction:Broadcast(nil, nil)
    return true
  end
  local State = self:GetShowDataStateByIndex(Index)
  local HandleID = self:GetShowDataHandleIdByIndex(Index)
  _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " Select | Index=%s HandleID=%s State=%s ShowLen=%d", tostring(Index), tostring(HandleID), tostring(State), self.ShowLength or 0)
  if not State or State == self.SubModuleConfig.ShowState.OutStart then
    self:LogShowListSnapshot("Select.Fail.InvalidState", "Index=" .. tostring(Index))
    return false
  end
  local UIActionData = self:GetUIActionDataByHandleID(HandleID)
  if UIActionData and UIActionData.InstanceID then
    self.NowSelectedInstanceID = UIActionData.InstanceID
    _SP.Logger.LogWithGFrameNumber(LOG_TAG .. " Select.Success | Index=%s HandleID=%s InstID=%s", tostring(Index), tostring(HandleID), tostring(UIActionData.InstanceID))
    self.OnSelectUIAction:Broadcast(HandleID, UIActionData.InstanceID)
    return true
  end
  self:LogShowListSnapshot("Select.Fail.NoData", "Index=" .. tostring(Index) .. " HandleID=" .. tostring(HandleID))
  return false
end

function s_BW_InteractingObject_UIActionSystem_K2:IsUIActionInstanceIDCurrentSelected(InstanceID)
  return self.NowSelectedInstanceID == InstanceID
end

function s_BW_InteractingObject_UIActionSystem_K2:GetShowDataList()
  return self.ShowDataList
end

function s_BW_InteractingObject_UIActionSystem_K2:GetShowDataByIndex(InIndex)
  return self.ShowDataList[InIndex]
end

function s_BW_InteractingObject_UIActionSystem_K2:GetShowDataStateByIndex(InIndex)
  if self.ShowDataList[InIndex] then
    return self.ShowDataList[InIndex].State
  end
  return nil
end

function s_BW_InteractingObject_UIActionSystem_K2:GetShowDataHandleIdByIndex(InIndex)
  if self.ShowDataList[InIndex] then
    return self.ShowDataList[InIndex].HandleID
  end
  return nil
end

function s_BW_InteractingObject_UIActionSystem_K2:GetShowLength()
  return self.ShowLength or 0
end

function s_BW_InteractingObject_UIActionSystem_K2:GetShowIndextByHandleID(InHandleId)
  return self.HandleMap[InHandleId]
end

function s_BW_InteractingObject_UIActionSystem_K2:GetUIActionDataByHandleID(InHandleId)
  local InIndex = self.HandleMap[InHandleId]
  if not InIndex then
    return nil
  end
  local InstanceID = self.ShowDataList[InIndex].InstanceID
  if not InstanceID then
    return nil
  end
  return self.UIActionTable[InstanceID][InHandleId]
end

function s_BW_InteractingObject_UIActionSystem_K2:BindOnAddUIAction(Luaobject, Callback)
  return self.OnAddUIAction:Register(Luaobject, Callback)
end

function s_BW_InteractingObject_UIActionSystem_K2:UnBindOnAddUIAction(BindID)
  self.OnAddUIAction:UnRegister(BindID)
end

function s_BW_InteractingObject_UIActionSystem_K2:BindOnRemoveUIAction(Luaobject, Callback)
  return self.OnRemoveUIAction:Register(Luaobject, Callback)
end

function s_BW_InteractingObject_UIActionSystem_K2:UnBindOnRemoveUIAction(BindID)
  self.OnRemoveUIAction:UnRegister(BindID)
end

function s_BW_InteractingObject_UIActionSystem_K2:BindOnRefreshUIAction(Luaobject, Callback)
  return self.OnRefreshUIAction:Register(Luaobject, Callback)
end

function s_BW_InteractingObject_UIActionSystem_K2:UnBindOnRefreshUIAction(BindID)
  self.OnRefreshUIAction:UnRegister(BindID)
end

function s_BW_InteractingObject_UIActionSystem_K2:BindOnSelectUIAction(Luaobject, Callback)
  return self.OnSelectUIAction:Register(Luaobject, Callback)
end

function s_BW_InteractingObject_UIActionSystem_K2:UnBindOnSelectUIAction(BindID)
  self.OnSelectUIAction:UnRegister(BindID)
end

return s_BW_InteractingObject_UIActionSystem_K2
