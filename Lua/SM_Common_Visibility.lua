local SM_Common_Visibility = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Visibility.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Visibility/SMC_Common_Visibility"):New()
SM_Common_Visibility.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Visibility/SL_Common_Visibility"):New()

function SM_Common_Visibility:OnConstruct(MainModuleConfig)
end

function SM_Common_Visibility:OnInitialize(MainModuleConfig)
end

function SM_Common_Visibility:OnUnInitialize()
end

function SM_Common_Visibility:CheckDynamicObjectVisibility(InLocationX, InLocationY, InLocationZ)
  return self.SubSystems.VisibilitySystem:CheckDynamicObjectVisibility(InLocationX, InLocationY, InLocationZ)
end

function SM_Common_Visibility:CheckStaticObjectVisibility(InInstanceID, InSystemID, InLocationX, InLocationY, InLocationZ, InVisibilityDistance)
  return self.SubSystems.VisibilitySystem:CheckStaticObjectVisibility(InInstanceID, InSystemID, InLocationX, InLocationY, InLocationZ, InVisibilityDistance)
end

function SM_Common_Visibility:DrawVoxel(InInstanceID)
  return self.SubSystems.VisibilitySystem:DrawVoxel(InInstanceID)
end

function SM_Common_Visibility:DrawNearestVoxel()
  return self.SubSystems.VisibilitySystem:DrawNearestVoxel()
end

function SM_Common_Visibility:SetDebugMode(InMode)
  return self.SubSystems.VisibilitySystem:SetDebugMode(InMode)
end

function SM_Common_Visibility:SetCheckType(InType)
  return self.SubSystems.VisibilitySystem:SetCheckType(InType)
end

function SM_Common_Visibility:SetCheckStep(InStep)
  return self.SubSystems.VisibilitySystem:SetCheckStep(InStep)
end

function SM_Common_Visibility:SetDrawPVSData(InDraw)
  return self.SubSystems.VisibilitySystem:SetDrawPVSData(InDraw)
end

return SM_Common_Visibility
