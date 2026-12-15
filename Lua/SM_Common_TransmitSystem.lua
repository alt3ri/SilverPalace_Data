local SM_Common_TransmitSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TransmitSystem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TransmitSystem/SMC_Common_TransmitSystem"):New()
SM_Common_TransmitSystem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TransmitSystem/SL_Common_TransmitSystem"):New()

function SM_Common_TransmitSystem:OnConstruct(MainModuleConfig)
end

function SM_Common_TransmitSystem:OnInitialize(MainModuleConfig)
end

function SM_Common_TransmitSystem:OnUnInitialize()
end

function SM_Common_TransmitSystem:TransmitByID(TransmitID, opts)
  self.SubSystems.TransmitSystem:TransmitByID(TransmitID, opts)
end

function SM_Common_TransmitSystem:TransmitByTransform(InUETransform, opts)
  self.SubSystems.TransmitSystem:TransmitByTransform(InUETransform, opts)
end

function SM_Common_TransmitSystem:TransmitToSubLevelByMapID(MapID, opts)
  self.SubSystems.TransmitSystem:TransmitToSubLevelByMapID(MapID, opts)
end

function SM_Common_TransmitSystem:DirectlyTransmit(InUETransform, bFindFeetBase, CameraResetMode, bMaintainMovement)
  self.SubSystems.TransmitSystem:DirectlyTransmit(InUETransform, bFindFeetBase, CameraResetMode, bMaintainMovement)
end

function SM_Common_TransmitSystem:RegisterOnTransmitSwitchStateChangeEvent(luaobject, callback, ...)
  if self.SubSystems.TransmitSystem.OnTransmitSwitchStateChange then
    return self.SubSystems.TransmitSystem.OnTransmitSwitchStateChange:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_TransmitSystem:UnRegisterOnTransmitSwitchStateChangeEvent(BindId)
  if self.SubSystems.TransmitSystem.OnTransmitSwitchStateChange then
    self.SubSystems.TransmitSystem.OnTransmitSwitchStateChange:UnRegister(BindId)
  end
end

function SM_Common_TransmitSystem:RegisterOnTransmitFinishWithData(luaobject, callback, ...)
  if self.SubSystems.TransmitSystem ~= nil then
    return self.SubSystems.TransmitSystem:RegisterOnTransmitFinishWithData(luaobject, callback, ...)
  end
end

function SM_Common_TransmitSystem:UnRegisterOnTransmitFinishWithData(BindID)
  if self.SubSystems.TransmitSystem ~= nil then
    self.SubSystems.TransmitSystem:UnRegisterOnTransmitFinishWithData(BindID)
  end
end

function SM_Common_TransmitSystem:RegisterOnTransmitStart(luaobject, callback, ...)
  if self.SubSystems.TransmitSystem ~= nil then
    return self.SubSystems.TransmitSystem:RegisterOnTransmitStart(luaobject, callback, ...)
  end
end

function SM_Common_TransmitSystem:UnRegisterOnTransmitStart(BindID)
  if self.SubSystems.TransmitSystem ~= nil then
    self.SubSystems.TransmitSystem:UnRegisterOnTransmitStart(BindID)
  end
end

function SM_Common_TransmitSystem:GetTransmitToSubLevel()
  if self.SubSystems.TransmitSystem then
    return self.SubSystems.TransmitSystem.bTransmitToSubLevel
  end
  return false
end

function SM_Common_TransmitSystem:GetTargetMapID()
  if self.SubSystems.TransmitSystem then
    return self.SubSystems.TransmitSystem.TargetMapID
  end
  return nil
end

function SM_Common_TransmitSystem:GetTargetSpawnTransfrom()
  if self.SubSystems.TransmitSystem then
    return self.SubSystems.TransmitSystem.SpawnTransform
  end
  return nil
end

function SM_Common_TransmitSystem:IsLocationStreamingCompletedInWP(InTransform)
  local TransmitSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTransmitSystem.StaticClass())
  if TransmitSystemUE then
    return TransmitSystemUE:IsLocationStreamingCompletedInWP(InTransform)
  end
  return false
end

function SM_Common_TransmitSystem:FastTransmitByTransform(InUETransform)
  self.SubSystems.TransmitSystem:FastTransmitByTransform(InUETransform)
end

return SM_Common_TransmitSystem
