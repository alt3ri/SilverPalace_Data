local lt_MO_Controller_MobileOperation = {}

function lt_MO_Controller_MobileOperation:OnConstruct(ParentSystem, DelegateID, Tag, UsedMobileOperationTypeList)
  self.ParentSystem = ParentSystem
  self.DelegateID = DelegateID
  self.Tag = Tag
  self.bActive = false
  UsedMobileOperationTypeList = UsedMobileOperationTypeList or {}
  self.CurMobileOperationType = UsedMobileOperationTypeList[1] or _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.None
  self.RequireDynamicButtonMap = {}
  for _, MobileOperationType in pairs(UsedMobileOperationTypeList) do
    local Config = self.ParentSystem:GetMobileOperationTypeConfig(MobileOperationType)
    if Config then
      for _, EntryID in pairs(Config.EntryList) do
        if self.ParentSystem:IsDynamicButton(EntryID) then
          self.RequireDynamicButtonMap[EntryID] = true
        end
      end
    end
  end
  self.Delegate_LoadedButtonFinish = _SP.DeclarationUtil.LuaDelegate()
end

function lt_MO_Controller_MobileOperation:OnDestruct()
  self.Delegate_LoadedButtonFinish:UnBind()
end

function lt_MO_Controller_MobileOperation:Activate(InMobileOperationType)
  if InMobileOperationType then
    self:SetMobileOperationType(InMobileOperationType)
  end
  if self.bActive then
    return
  end
  self.bActive = true
  self.ParentSystem:ActiveControllerByDelegateID(self.DelegateID)
end

function lt_MO_Controller_MobileOperation:DeActivate()
  if not self.bActive then
    return
  end
  self.bActive = false
  self.ParentSystem:DeActivateControllerByDelegateID(self.DelegateID)
end

function lt_MO_Controller_MobileOperation:Release()
  self.ParentSystem:ReleaseControllerByDelegateID(self.DelegateID)
end

function lt_MO_Controller_MobileOperation:SetMobileOperationType(InMobileOperationType)
  if not InMobileOperationType then
    return
  end
  self.CurMobileOperationType = InMobileOperationType
  self.ParentSystem:SetMobileOperationTypeByDelegateID(self.DelegateID)
end

function lt_MO_Controller_MobileOperation:GetMobileOperationType()
  return self.CurMobileOperationType
end

return lt_MO_Controller_MobileOperation
