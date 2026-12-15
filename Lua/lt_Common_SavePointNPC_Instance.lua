local lt_Common_SavePointNPC_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")

function lt_Common_SavePointNPC_Instance:OnInteractingObjectCreateOver(ID)
  self.ParentSystem:OnSavePointObjectCreateOver(self.InstanceData.ID)
  self.InteractingObjectHandle:SetInteractingObjectDeActive()
end

function lt_Common_SavePointNPC_Instance:Init(InParentSystem, InID, InInstanceData, InTemplateData, InExtraInfo)
  self:OnConstruct_Base(InParentSystem, InID, InInstanceData, InTemplateData, InExtraInfo)
end

function lt_Common_SavePointNPC_Instance:Reset()
  self:Destroy()
end

function lt_Common_SavePointNPC_Instance:Destroy()
  self:Destroy_Base()
end

function lt_Common_SavePointNPC_Instance:ProcessVisibility()
  if self.bVisible then
    self.InteractingObjectHandle:SetHideInGame(false, false)
  else
    self.InteractingObjectHandle:SetHideInGame(true, false)
  end
end

return lt_Common_SavePointNPC_Instance
