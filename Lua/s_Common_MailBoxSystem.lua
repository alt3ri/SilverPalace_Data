local s_Common_MailBoxSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_MailBoxSystem:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_Common_MailBoxSystem:OnConstruct"))
  self.ObjectPool = {}
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.MailBox
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_MailBoxTemplateTable
  self.MainBoxSystem = self.ParentSubModule.SubSystems.MailBoxSystem
  self.InteractingSystem = nil
  self.LetterSystem = nil
  self.MailBoxSystem = nil
  self:InitTableData()
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnMailBoxObjectStateChange)
  self.CurrentLiveMailBoxObjects = {}
end

function s_Common_MailBoxSystem:OnInitializeNetworkData(WaitingList)
end

function s_Common_MailBoxSystem:OnInitialize(WaitingList)
  self:CreateObjectPool()
  local LetterSystem = self:GetLetterSystem()
  if nil ~= LetterSystem then
    self.LetterRecvBindID = LetterSystem:RegisterOnLetterRecvDelegate(self, self.OnLetterRecieve)
    self.LetterAllReadBindID = LetterSystem:RegisterOnLetterAllReadDelegate(self, self.OnLetterAllRead)
  end
end

function s_Common_MailBoxSystem:OnUnInitialize()
  _SP.Logger.Log(string.format("s_Common_MailBoxSystem:OnUnInitialize"))
  self.InteractingSystem = nil
  self.LetterSystem = nil
  self.CurrentLiveMailBoxObjects = nil
  self.ObjectPool = {}
  local LetterSystem = self:GetLetterSystem()
  if nil ~= LetterSystem then
    if nil ~= self.LetterRecvBindID then
      LetterSystem:UnRegisterOnLetterRecvDelegate(self.LetterRecvBindID)
    end
    if nil ~= self.LetterAllReadBindID then
      LetterSystem:UnRegisterOnLetterAllReadDelegate(self.LetterAllReadBindID)
    end
  end
  if nil ~= self.OnFunctionalNPCStateChangeHandle then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
  end
  self.OnFunctionalNPCStateChangeHandle = nil
  if nil ~= self.OnDoCullingCheckHandle and self.FunctionalNPCSystem.DoCullingCheckNotify then
    self.FunctionalNPCSystem.DoCullingCheckNotify:UnRegister(self.OnDoCullingCheckHandle)
  end
  self.OnDoCullingCheckHandle = nil
end

function s_Common_MailBoxSystem:InitTableData()
  self.MailBoxTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MailBoxTemplateTable)
end

function s_Common_MailBoxSystem:GetInteractingSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function s_Common_MailBoxSystem:GetLetterSystem()
  if self.LetterSystem ~= nil then
    return self.LetterSystem
  end
  local LetterSystem = self.ParentSubModule.MainModule:GetSubModule("Letter")
  if LetterSystem then
    self.LetterSystem = LetterSystem
  end
  return self.LetterSystem
end

function s_Common_MailBoxSystem:OnLetterRecieve()
  for _, MailBoxInstance in pairs(self.CurrentLiveMailBoxObjects) do
    if nil ~= MailBoxInstance then
      MailBoxInstance:SendMailBoxState(true)
    end
  end
end

function s_Common_MailBoxSystem:OnLetterAllRead()
  for _, MailBoxInstance in pairs(self.CurrentLiveMailBoxObjects) do
    if nil ~= MailBoxInstance then
      MailBoxInstance:SendMailBoxState(false)
    end
  end
end

function s_Common_MailBoxSystem:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.MailBoxObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MailBoxNPCInstanceLuaTablePath).New()
    table.insert(self.ObjectPool, Object)
  end
end

function s_Common_MailBoxSystem:GetLuaObjectFromPool()
  if #self.ObjectPool > 0 then
    return table.remove(self.ObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MailBoxNPCInstanceLuaTablePath).New()
  end
end

function s_Common_MailBoxSystem:ReturnLuaObjectToPool(Object)
  self.ObjectPool[#self.ObjectPool + 1] = Object
end

function s_Common_MailBoxSystem:OnMailBoxObjectStateChange(InstanceState, NPCData)
  if nil == NPCData then
    _SP.Logger.LogWarn(string.format("s_Common_MailBoxSystem:OnMailBoxObjectStateChange, NPCData is nil"))
    return
  end
  local InteractingSystem = self:GetInteractingSystem()
  if nil == InteractingSystem then
    _SP.Logger.LogWarn(string.format("s_Common_MailBoxSystem:OnMailBoxObjectStateChange, InteractingSystem is nil"))
    return
  end
  local LetterSystem = self:GetLetterSystem()
  local id = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if nil == self.CurrentLiveMailBoxObjects[id] then
      local TemplateData = self.MailBoxTemplateTable[NPCData.TemplateID]
      if nil ~= TemplateData then
        local MailBox = self:GetLuaObjectFromPool()
        MailBox:Init(self, id, NPCData, TemplateData)
        local bExsitMail = LetterSystem and LetterSystem:IsAnyValidLetterUnRead()
        MailBox:SendMailBoxState(bExsitMail)
        self.CurrentLiveMailBoxObjects[id] = MailBox
      end
    end
  elseif InstanceState == SwitchState.Active then
    if nil == self.CurrentLiveMailBoxObjects[id] then
      local TemplateData = self.MailBoxTemplateTable[NPCData.TemplateID]
      if nil ~= TemplateData then
        local MailBox = self:GetLuaObjectFromPool()
        MailBox:Init(self, id, NPCData, TemplateData)
        local bExsitMail = LetterSystem and LetterSystem:IsAnyValidLetterUnRead()
        MailBox:SendMailBoxState(bExsitMail)
        self.CurrentLiveMailBoxObjects[id] = MailBox
      end
    end
  elseif InstanceState == SwitchState.Unload then
    local LiveObject = self.CurrentLiveMailBoxObjects[id]
    if nil ~= LiveObject then
      LiveObject:Reset()
      self:ReturnLuaObjectToPool(LiveObject)
      self.CurrentLiveMailBoxObjects[id] = nil
    end
  end
end

return s_Common_MailBoxSystem
