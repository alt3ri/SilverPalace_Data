local lt_Common_TeleportPointNPC_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")
local TeleportPointUnlockLogicKey = "UnlockTeleportPoint"

function lt_Common_TeleportPointNPC_Instance:OnInteractingObjectCreateOver(ID)
  self.ParentSystem:OnTeleportPointObjectCreateOver(self.InstanceData.ID)
end

function lt_Common_TeleportPointNPC_Instance:Unlock()
  if self.InteractingObjectHandle then
    self.InteractingObjectHandle:SendLogicEvent(TeleportPointUnlockLogicKey)
  end
  self:RefreshIcon(2)
end

function lt_Common_TeleportPointNPC_Instance:Init(InParentSystem, InID, InInstanceData, InTemplateData, InExtraInfo)
  self:OnConstruct_Base(InParentSystem, InID, InInstanceData, InTemplateData, InExtraInfo)
end

function lt_Common_TeleportPointNPC_Instance:Reset()
  self:Destroy()
end

function lt_Common_TeleportPointNPC_Instance:Destroy()
  self:Destroy_Base()
end

return lt_Common_TeleportPointNPC_Instance
