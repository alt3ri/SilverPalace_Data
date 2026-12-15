local SM_BW_SewerRegion = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_SewerRegion.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SewerRegion/SMC_BW_SewerRegion"):New()
SM_BW_SewerRegion.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SewerRegion/SL_BW_SewerRegion"):New()
SM_BW_SewerRegion.SewerZoneEventType = SM_BW_SewerRegion.SubModuleConfig.SewerZoneEventType

function SM_BW_SewerRegion:OnConstruct(MainModuleConfig)
  self.Delegate_SewerZoneChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_BW_SewerRegion:OnInitialize(MainModuleConfig)
end

function SM_BW_SewerRegion:OnUnInitialize()
  if self.Delegate_SewerZoneChanged ~= nil then
    self.Delegate_SewerZoneChanged:RemoveAll()
    self.Delegate_SewerZoneChanged = nil
  end
end

function SM_BW_SewerRegion:RegisterSewerZoneChanged(LuaObject, Callback)
  if self.Delegate_SewerZoneChanged == nil then
    _SP.Logger.LogWarn("[WP_SEWER] SM_BW_SewerRegion:RegisterSewerZoneChanged delegate missing")
    return -1
  end
  return self.Delegate_SewerZoneChanged:Register(LuaObject, Callback)
end

function SM_BW_SewerRegion:UnRegisterSewerZoneChanged(BindID)
  if self.Delegate_SewerZoneChanged == nil then
    return
  end
  self.Delegate_SewerZoneChanged:UnRegister(BindID)
end

function SM_BW_SewerRegion:CheckTransformReady(TargetTransform)
  return self.SubSystems.WPSewerRegionStreamingSystem:CheckTransformReady(TargetTransform)
end

function SM_BW_SewerRegion:GetPendingWorldID()
  return self.SubSystems.WPSewerRegionStreamingSystem:GetPendingWorldID()
end

function SM_BW_SewerRegion:GetAllSewerWorldIDByHostWorldID(InHostWorldID)
  return self.SubSystems.WPSewerRegionStreamingSystem:GetAllSewerWorldIDByHostWorldID(InHostWorldID)
end

return SM_BW_SewerRegion
