local It_Common_MailBox_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")

function It_Common_MailBox_Instance:OnInteractingObjectCreateOver(ID)
  self:SendMailBoxState(self.bPendingShowEffect)
end

function It_Common_MailBox_Instance:Init(InParentSystem, InID, InInstanceData, InTemplateData, InExtraInfo)
  self:OnConstruct_Base(InParentSystem, InID, InInstanceData, InTemplateData, InExtraInfo)
  self.bShowEffect = false
  self.bPendingShowEffect = false
end

function It_Common_MailBox_Instance:Reset()
  self:Destroy()
end

function It_Common_MailBox_Instance:Destroy()
  self:Destroy_Base()
  self.bShowEffect = false
  self.bPendingShowEffect = false
end

function It_Common_MailBox_Instance:ProcessVisibility()
  if self.bVisible then
    self.InteractingObjectHandle:SetHideInGame(false, false)
  else
    self.InteractingObjectHandle:SetHideInGame(true, false)
  end
end

function It_Common_MailBox_Instance:SendMailBoxState(bExistMail)
  if not self.bIsCreatedOver then
    self.bPendingShowEffect = bExistMail
    return
  end
  if self.bShowEffect == bExistMail then
    return
  end
  self.bShowEffect = bExistMail
  if bExistMail and self.InteractingObjectHandle then
    self.InteractingObjectHandle:SendLogicEvent("RecieveMessage")
  else
    self.InteractingObjectHandle:SendLogicEvent("EmptyMessage")
  end
end

return It_Common_MailBox_Instance
