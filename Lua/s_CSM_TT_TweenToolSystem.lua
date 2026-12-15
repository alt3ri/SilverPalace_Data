local s_CSM_TT_TweenToolSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TT_TweenToolSystem:IsRegisteredValid(RegisterID)
  return self.RegisteredLuaObjectList and self.RegisteredLuaObjectList[RegisterID] and self.RegisteredLuaObjectList[RegisterID].LuaObject ~= nil
end

function s_CSM_TT_TweenToolSystem:EnsureListExists(map, RegisterID)
  if not map[RegisterID] then
    map[RegisterID] = {}
  end
  return map[RegisterID]
end

function s_CSM_TT_TweenToolSystem:RemoveMarkedItems(dataMap, markToRemoveList)
  if not dataMap or not markToRemoveList then
    return
  end
  local markToClearRegisterIDList = {}
  for RegisterID, IndexList in pairs(markToRemoveList) do
    if dataMap[RegisterID] then
      table.sort(IndexList, function(a, b)
        return b < a
      end)
      for _, index in ipairs(IndexList) do
        table.remove(dataMap[RegisterID], index)
      end
      if 0 == #dataMap[RegisterID] then
        table.insert(markToClearRegisterIDList, RegisterID)
      end
    end
  end
  for _, RegisterID in ipairs(markToClearRegisterIDList) do
    if dataMap[RegisterID] then
      dataMap[RegisterID] = nil
    end
  end
end

function s_CSM_TT_TweenToolSystem:OnConstruct(waitingList)
  self.WaitPlayProgressBarAnimMap = {}
  self.WaitNumberValueChangeAnimMap = {}
  self.UniqueValueChangeAnimMap = {}
  self.UniqueValueChangeIndex = 0
  self.RegisteredLuaObjectList = {}
  self.WaitTimerMap = {}
  self.UniqueTimerIndex = 0
end

function s_CSM_TT_TweenToolSystem:OnInitialize(waitingList)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_TT_TweenToolSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_TT_TweenToolSystem:OnActive()
end

function s_CSM_TT_TweenToolSystem:OnClear(waitingList)
end

function s_CSM_TT_TweenToolSystem:OnUnInitialize()
  self.WaitPlayProgressBarAnimMap = {}
  self.WaitNumberValueChangeAnimMap = {}
  self.RegisteredLuaObjectList = {}
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_TT_TweenToolSystem:RegisterTweenTool(LuaObject)
  for k, v in pairs(self.RegisteredLuaObjectList or {}) do
    if v.LuaObject == LuaObject then
      return v.Index
    elseif v.LuaObject == nil then
      self.RegisteredLuaObjectList[k] = {LuaObject = LuaObject, Index = k}
      return k
    end
  end
  self.RegisteredLuaObjectList = self.RegisteredLuaObjectList or {}
  local NewIndex = #self.RegisteredLuaObjectList + 1
  self.RegisteredLuaObjectList[NewIndex] = {LuaObject = LuaObject, Index = NewIndex}
  return NewIndex
end

function s_CSM_TT_TweenToolSystem:UnregisterTweenTool(Index)
  if self.RegisteredLuaObjectList and self.RegisteredLuaObjectList[Index] then
    self.RegisteredLuaObjectList[Index].LuaObject = nil
  end
  self:ClearAllTweenAnimByRegisterID(Index)
end

function s_CSM_TT_TweenToolSystem:TweenProgressBarPercent(RegisterID, ProgreeBarWidget, TargetPercent, PlayTime, DelayTime, FinishCallback, Curve)
  if not self:IsRegisteredValid(RegisterID) or not ProgreeBarWidget then
    return
  end
  TargetPercent = TargetPercent or 0
  PlayTime = PlayTime or 1
  DelayTime = DelayTime or 0
  local TweenProgressBarData = {
    RegisterID = RegisterID,
    ProgreeBarWidget = ProgreeBarWidget,
    StartPercent = ProgreeBarWidget.Percent or 0,
    TargetPercent = TargetPercent,
    PlayTime = PlayTime,
    DelayTime = DelayTime,
    DeltaPlayAnimTime = 0,
    DeltaDalayTime = 0,
    FinishCallback = FinishCallback,
    Curve = Curve
  }
  if PlayTime <= 0 and DelayTime <= 0 then
    ProgreeBarWidget:SetPercent(TargetPercent)
    if FinishCallback and type(FinishCallback) == "function" then
      FinishCallback(self.RegisteredLuaObjectList[RegisterID].LuaObject, TargetPercent)
    end
    return
  end
  self.WaitPlayProgressBarAnimMap = self.WaitPlayProgressBarAnimMap or {}
  self:EnsureListExists(self.WaitPlayProgressBarAnimMap, RegisterID)
  table.insert(self.WaitPlayProgressBarAnimMap[RegisterID], TweenProgressBarData)
end

function s_CSM_TT_TweenToolSystem:StopTweenProgressBarAnim(RegisterID, ProgreeBarWidget, bStopInLastFrame)
  if self.WaitPlayProgressBarAnimMap and self.WaitPlayProgressBarAnimMap[RegisterID] then
    for key, TweenData in pairs(self.WaitPlayProgressBarAnimMap[RegisterID]) do
      if TweenData.ProgreeBarWidget == ProgreeBarWidget then
        if bStopInLastFrame then
          TweenData.ProgreeBarWidget:SetPercent(TweenData.TargetPercent)
        end
        table.remove(self.WaitPlayProgressBarAnimMap[RegisterID], key)
        break
      end
    end
  end
end

function s_CSM_TT_TweenToolSystem:SetTimer(RegisterID, DelayTime, Loop, Callback)
  if not self:IsRegisteredValid(RegisterID) or not Callback then
    return
  end
  if not DelayTime or DelayTime < 0 then
    if type(Callback) == "function" then
      Callback(self.RegisteredLuaObjectList[RegisterID].LuaObject)
    end
    return
  end
  self.UniqueTimerIndex = self.UniqueTimerIndex + 1
  local TimerEntryData = {
    RegisterID = RegisterID,
    DelayTime = DelayTime,
    Loop = Loop,
    Callback = Callback,
    DeltaTimerTime = 0,
    UniqueId = self.UniqueTimerIndex
  }
  self.WaitTimerMap = self.WaitTimerMap or {}
  self:EnsureListExists(self.WaitTimerMap, RegisterID)
  table.insert(self.WaitTimerMap[RegisterID], TimerEntryData)
  return self.UniqueTimerIndex
end

function s_CSM_TT_TweenToolSystem:StopTimer(RegisterID, UniqueTimerIndex)
  if self.WaitTimerMap and self.WaitTimerMap[RegisterID] then
    for key, TimerData in pairs(self.WaitTimerMap[RegisterID]) do
      if TimerData.UniqueId == UniqueTimerIndex then
        table.remove(self.WaitTimerMap[RegisterID], key)
        break
      end
    end
    if 0 == #self.WaitTimerMap[RegisterID] then
      self.WaitTimerMap[RegisterID] = nil
    end
  end
end

function s_CSM_TT_TweenToolSystem:TweenNumberValueChange(RegisterID, StartValue, TargetValue, PlayTime, DelayTime, UpdateCallback, FinishCallback, Curve)
  if not self:IsRegisteredValid(RegisterID) then
    return
  end
  self.UniqueValueChangeIndex = self.UniqueValueChangeIndex + 1
  local TweenNumberValueChangeData = {
    RegisterID = RegisterID,
    StartValue = StartValue,
    TargetValue = TargetValue,
    PlayTime = PlayTime,
    DelayTime = DelayTime,
    UpdateCallback = UpdateCallback,
    FinishCallback = FinishCallback,
    DeltaPlayAnimTime = 0,
    DeltaDalayTime = 0,
    UniqueId = self.UniqueValueChangeIndex,
    Curve = Curve
  }
  if PlayTime <= 0 then
    if UpdateCallback and type(UpdateCallback) == "function" then
      UpdateCallback(self.RegisteredLuaObjectList[RegisterID].LuaObject, TargetValue)
    end
    if FinishCallback and type(FinishCallback) == "function" then
      FinishCallback(self.RegisteredLuaObjectList[RegisterID].LuaObject, TargetValue)
    end
    return
  end
  self.WaitNumberValueChangeAnimMap = self.WaitNumberValueChangeAnimMap or {}
  self:EnsureListExists(self.WaitNumberValueChangeAnimMap, RegisterID)
  table.insert(self.WaitNumberValueChangeAnimMap[RegisterID], TweenNumberValueChangeData)
  self.UniqueValueChangeAnimMap[self.UniqueValueChangeIndex] = TweenNumberValueChangeData
  return self.UniqueValueChangeIndex
end

function s_CSM_TT_TweenToolSystem:StopTweenNumberValueChange(RegisterID, ValueChangeUniqueID, bStopInLastFrame)
  if self.WaitNumberValueChangeAnimMap and self.WaitNumberValueChangeAnimMap[RegisterID] then
    for key, TweenData in pairs(self.WaitNumberValueChangeAnimMap[RegisterID]) do
      if self.UniqueValueChangeAnimMap[ValueChangeUniqueID] == TweenData then
        if bStopInLastFrame then
          TweenData.UpdateCallback(self.RegisteredLuaObjectList[RegisterID].LuaObject, TweenData.TargetValue)
        end
        table.remove(self.WaitNumberValueChangeAnimMap[RegisterID], key)
        self.UniqueValueChangeAnimMap[ValueChangeUniqueID] = nil
        break
      end
    end
  end
end

function s_CSM_TT_TweenToolSystem:OnCoreTick(DeltaTime)
  self:CheckProgressBarAnim(DeltaTime)
  self:CheckNumberValueChangeAnim(DeltaTime)
  self:CheckTimer(DeltaTime)
end

function s_CSM_TT_TweenToolSystem:CheckProgressBarAnim(DeltaTime)
  local MarkToRemoveIndexList = {}
  for RegisterID, TweenDataList in pairs(self.WaitPlayProgressBarAnimMap or {}) do
    if self:IsRegisteredValid(RegisterID) then
      for key, TweenData in pairs(TweenDataList) do
        TweenData.DeltaDalayTime = (TweenData.DeltaDalayTime or 0) + DeltaTime
        if TweenData.DeltaDalayTime >= TweenData.DelayTime then
          TweenData.DeltaPlayAnimTime = (TweenData.DeltaPlayAnimTime or 0) + DeltaTime
          local PlayTime = TweenData.PlayTime or 1
          local Progress = math.min(TweenData.DeltaPlayAnimTime / PlayTime, 1)
          local Rate = Progress
          if TweenData.Curve then
            Rate = TweenData.Curve:GetFloatValue(Progress)
          end
          local CurrentPercent = TweenData.StartPercent + (TweenData.TargetPercent - TweenData.StartPercent) * Rate
          TweenData.ProgreeBarWidget:SetPercent(CurrentPercent)
          if Progress >= 1 then
            if TweenData.FinishCallback and type(TweenData.FinishCallback) == "function" then
              TweenData.FinishCallback(self.RegisteredLuaObjectList[RegisterID].LuaObject, TweenData.TargetPercent)
            end
            if not MarkToRemoveIndexList[RegisterID] then
              MarkToRemoveIndexList[RegisterID] = {}
            end
            table.insert(MarkToRemoveIndexList[RegisterID], key)
          end
        end
      end
    end
  end
  self:RemoveMarkedItems(self.WaitPlayProgressBarAnimMap, MarkToRemoveIndexList)
end

function s_CSM_TT_TweenToolSystem:CheckNumberValueChangeAnim(DeltaTime)
  local MarkToRemoveIndexList = {}
  for RegisterID, TweenDataList in pairs(self.WaitNumberValueChangeAnimMap or {}) do
    if self:IsRegisteredValid(RegisterID) then
      for key, TweenData in pairs(TweenDataList) do
        TweenData.DeltaDalayTime = (TweenData.DeltaDalayTime or 0) + DeltaTime
        if TweenData.DeltaDalayTime >= TweenData.DelayTime then
          TweenData.DeltaPlayAnimTime = (TweenData.DeltaPlayAnimTime or 0) + DeltaTime
          local PlayTime = TweenData.PlayTime or 1
          local Progress = math.min(TweenData.DeltaPlayAnimTime / PlayTime, 1)
          local Rate = Progress
          if TweenData.Curve then
            Rate = TweenData.Curve:GetFloatValue(Progress)
          end
          local CurrentValue = TweenData.StartValue + (TweenData.TargetValue - TweenData.StartValue) * Rate
          if TweenData.UpdateCallback and type(TweenData.UpdateCallback) == "function" then
            TweenData.UpdateCallback(self.RegisteredLuaObjectList[RegisterID].LuaObject, CurrentValue)
          end
          if Progress >= 1 then
            if TweenData.FinishCallback and "function" == type(TweenData.FinishCallback) then
              TweenData.FinishCallback(self.RegisteredLuaObjectList[RegisterID].LuaObject, TweenData.TargetValue)
            end
            if not MarkToRemoveIndexList[RegisterID] then
              MarkToRemoveIndexList[RegisterID] = {}
            end
            table.insert(MarkToRemoveIndexList[RegisterID], key)
            if self.UniqueValueChangeAnimMap[TweenData.UniqueId] then
              self.UniqueValueChangeAnimMap[TweenData.UniqueId] = nil
            end
          end
        end
      end
    end
  end
  self:RemoveMarkedItems(self.WaitNumberValueChangeAnimMap, MarkToRemoveIndexList)
end

function s_CSM_TT_TweenToolSystem:ClearAllTweenAnimByRegisterID(RegisterID)
  if self.WaitPlayProgressBarAnimMap and self.WaitPlayProgressBarAnimMap[RegisterID] then
    self.WaitPlayProgressBarAnimMap[RegisterID] = nil
  end
  if self.WaitNumberValueChangeAnimMap and self.WaitNumberValueChangeAnimMap[RegisterID] then
    for key, TweenData in pairs(self.WaitNumberValueChangeAnimMap[RegisterID]) do
      if self.UniqueValueChangeAnimMap[TweenData.UniqueId] then
        self.UniqueValueChangeAnimMap[TweenData.UniqueId] = nil
      end
    end
    self.WaitNumberValueChangeAnimMap[RegisterID] = nil
  end
  if self.WaitTimerMap and self.WaitTimerMap[RegisterID] then
    self.WaitTimerMap[RegisterID] = nil
  end
end

function s_CSM_TT_TweenToolSystem:CheckTimer(DeltaTime)
  local MarkToRemoveIndexList = {}
  for RegisterID, TimerDataList in pairs(self.WaitTimerMap or {}) do
    if self:IsRegisteredValid(RegisterID) then
      for key, TimerData in pairs(TimerDataList) do
        TimerData.DeltaTimerTime = (TimerData.DeltaTimerTime or 0) + DeltaTime
        if TimerData.DeltaTimerTime >= TimerData.DelayTime then
          if TimerData.Callback and type(TimerData.Callback) == "function" then
            TimerData.Callback(self.RegisteredLuaObjectList[RegisterID].LuaObject)
          end
          if TimerData.Loop then
            TimerData.DeltaTimerTime = 0
          else
            if not MarkToRemoveIndexList[RegisterID] then
              MarkToRemoveIndexList[RegisterID] = {}
            end
            table.insert(MarkToRemoveIndexList[RegisterID], key)
          end
        end
      end
    end
  end
  self:RemoveMarkedItems(self.WaitTimerMap, MarkToRemoveIndexList)
end

return s_CSM_TT_TweenToolSystem
