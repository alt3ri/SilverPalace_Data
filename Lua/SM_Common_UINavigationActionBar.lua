local SM_Common_UINavigationActionBar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_UINavigationActionBar.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UINavigationActionBar/SMC_Common_UINavigationActionBar"):New()
SM_Common_UINavigationActionBar.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UINavigationActionBar/SL_Common_UINavigationActionBar"):New()

function SM_Common_UINavigationActionBar:OnConstruct(MainModuleConfig)
end

function SM_Common_UINavigationActionBar:OnInitialize(MainModuleConfig)
end

function SM_Common_UINavigationActionBar:OnUnInitialize()
end

function SM_Common_UINavigationActionBar:RequestActionBar(ControllerID, SelectedStyle, SlotWidget)
  local ManagerSys = self:GetSubModuleSystem("Manager")
  if not ManagerSys then
    return
  end
  ManagerSys:RequestActionBar(ControllerID, SelectedStyle, SlotWidget)
end

function SM_Common_UINavigationActionBar:ReleaseActionBar(ControllerID)
  local ManagerSys = self:GetSubModuleSystem("Manager")
  if not ManagerSys then
    return
  end
  ManagerSys:ReleaseActionBar(ControllerID)
end

function SM_Common_UINavigationActionBar:UpdateActionBar(ControllerID, EntryInfos)
  local ManagerSys = self:GetSubModuleSystem("Manager")
  if not ManagerSys then
    return
  end
  ManagerSys:UpdateActionBar(ControllerID, EntryInfos)
end

return SM_Common_UINavigationActionBar
