local s_CSM_AC_AreaInstanceChange = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AC_AreaInstanceChange:OnConstruct()
  self.TempNewActiveIDMap = {}
  self.TempNewDeActiveIDMap = {}
  self.HandleInstanceQueue = _SP.BaseType.LuaQueue:new()
  self.EnumSystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  self.HandleNumPerTick = 2
  self.SPSystemFunctionController = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSystemFunctionController.StaticClass())
end

function s_CSM_AC_AreaInstanceChange:OnInitialize()
end

function s_CSM_AC_AreaInstanceChange:OnUnInitialize()
  if self.SPSystemFunctionController then
    self.SPSystemFunctionController.NewChangeInstanceIDList:Clear()
    self.SPSystemFunctionController.NewChangeInstanceStateList:Clear()
  end
end

function s_CSM_AC_AreaInstanceChange:OnCoreTick(DeltaTime)
  self:HandleQueue()
  self:CheckNewActiveChange()
end

function s_CSM_AC_AreaInstanceChange:CheckNewActiveChange()
  if not self.SPSystemFunctionController then
    return
  end
  if 0 ~= self.HandleInstanceQueue:Length() then
    return
  end
  local NewChangeInstanceIDList = self.SPSystemFunctionController.NewChangeInstanceIDList
  local Num = NewChangeInstanceIDList:Num()
  if 0 == Num then
    return
  end
  local NewChangeInstanceStateList = self.SPSystemFunctionController.NewChangeInstanceStateList
  _SP.SPUtil.ResetTable(self.TempNewActiveIDMap)
  _SP.SPUtil.ResetTable(self.TempNewDeActiveIDMap)
  for i = 1, Num do
    local InstanceID = NewChangeInstanceIDList:Get(i)
    local InstanceState = NewChangeInstanceStateList:Get(i)
    if InstanceID and InstanceState then
      if 1 == InstanceState then
        self.TempNewActiveIDMap[InstanceID] = true
        if self.TempNewDeActiveIDMap[InstanceID] then
          self.TempNewDeActiveIDMap[InstanceID] = nil
        end
      else
        self.TempNewDeActiveIDMap[InstanceID] = true
        if self.TempNewActiveIDMap[InstanceID] then
          self.TempNewActiveIDMap[InstanceID] = nil
        end
      end
    end
  end
  self.SPSystemFunctionController.NewChangeInstanceIDList:Clear()
  self.SPSystemFunctionController.NewChangeInstanceStateList:Clear()
  for InstanceID, _ in pairs(self.TempNewActiveIDMap) do
    self.HandleInstanceQueue:Enqueue(InstanceID)
  end
  for InstanceID, _ in pairs(self.TempNewDeActiveIDMap) do
    self.HandleInstanceQueue:Enqueue(InstanceID)
  end
end

function s_CSM_AC_AreaInstanceChange:HandleQueue()
  if 0 == self.HandleInstanceQueue:Length() then
    return
  end
  for i = 1, self.HandleNumPerTick do
    self:HandleQueueItem()
  end
end

function s_CSM_AC_AreaInstanceChange:HandleQueueItem()
  if not self.SPSystemFunctionController then
    return
  end
  local InstanceID = self.HandleInstanceQueue:Dequeue()
  if not InstanceID then
    return
  end
  local bActive
  local EnableFuncList, _ = self.SPSystemFunctionController:GetFunctionListByID(InstanceID)
  local Num = EnableFuncList:Num()
  for i = 1, Num do
    local FuncData = EnableFuncList:GetRef(i)
    local FuncType = self.EnumSystemFunctionType[FuncData.SystemName]
    if FuncType and self.ParentSubModule.SysFuncChangeDelegateMap[FuncType] then
      bActive = self.TempNewActiveIDMap[InstanceID] == true
      local SystemParam = {}
      for Key, Value in pairs(FuncData.SystemParam) do
        SystemParam[Key] = Value
      end
      self.ParentSubModule.SysFuncChangeDelegateMap[FuncType]:Broadcast(InstanceID, bActive, SystemParam)
    end
  end
end

return s_CSM_AC_AreaInstanceChange
