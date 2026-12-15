local lt_Common_NormalConversationNPC_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")
lt_Common_NormalConversationNPC_Instance.Type = {
  None = 1,
  PlayScenario = 2,
  OpenShop = 3
}

function lt_Common_NormalConversationNPC_Instance:Construct()
  self.HideStates = {}
  if self.TemplateData.HideStates ~= nil then
    for _, v in pairs(self.TemplateData.HideStates) do
      local state = tonumber(v)
      if nil ~= state then
        self.HideStates[state] = true
      end
    end
  end
end

function lt_Common_NormalConversationNPC_Instance:Destroy()
  self:Deactivate()
  self:Destroy_Base()
end

function lt_Common_NormalConversationNPC_Instance:OnInteractingObjectLoadOver()
  self.ParentSystem:OnInteractingObjectSpawnFinished(self.InstanceData.ID, self.InteractingObjectHandle.InteractingObjectInstanceID)
end

function lt_Common_NormalConversationNPC_Instance:OnInteractingObjectCreateOver(ID)
  if self.LoadFinishCallback ~= nil then
    self.LoadFinishCallback.func(self.LoadFinishCallback.object, self.InstanceData.ID, self.InteractingObjectHandle.InteractingObjectInstanceID)
  end
end

function lt_Common_NormalConversationNPC_Instance:AddCollision()
  local RowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NormalConversationNPCTable, self.InstanceData.TemplateID)
  if nil == RowData or RowData.CollisionHeight <= 0 or RowData.CollisionRadius <= 0 then
    return
  end
  local FunctionalNPCCollisionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPFunctionalNPCCollisionSystem.StaticClass())
  if nil == FunctionalNPCCollisionSystem then
    _SP.Logger.LogWarn(string.format("lt_Common_NormalConversationNPC_Instance:AddCollision not found"))
    return
  end
  FunctionalNPCCollisionSystem:AddCollision(self.InteractingObjectHandle.InteractingObjectInstanceID, RowData.CollisionHeight, RowData.CollisionRadius)
end

function lt_Common_NormalConversationNPC_Instance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  _SP.Logger.Log(string.format("lt_Common_NormalConversationNPC_Instance:OnInteractingObjectStateChange, ID:%d, last:%d, current:%d", ID, LastState, CurrentState))
  if self.ParentSystem.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCStateChangeDelegateList[self.InstanceData.ID] ~= nil then
    self.ParentSystem.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCStateChangeDelegateList[self.InstanceData.ID]:Broadcast(LastState, CurrentState)
  end
end

function lt_Common_NormalConversationNPC_Instance:Activate()
  if self.Active == true then
    return
  end
  self.bCanActive = true
  self.Active = true
end

function lt_Common_NormalConversationNPC_Instance:Deactivate()
  if self.Active == false then
    return
  end
  self.Active = false
end

return lt_Common_NormalConversationNPC_Instance
