local SM_Common_AbyssSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AbyssSystem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AbyssSystem/SMC_Common_AbyssSystem"):New()
SM_Common_AbyssSystem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AbyssSystem/SL_Common_AbyssSystem"):New()

function SM_Common_AbyssSystem:OnConstruct(MainModuleConfig)
end

function SM_Common_AbyssSystem:OnInitialize(MainModuleConfig)
end

function SM_Common_AbyssSystem:OnUnInitialize()
end

function SM_Common_AbyssSystem:InitNetData(WaitingList)
  return self:GetAbyssMainSystem():InitNetData(WaitingList)
end

function SM_Common_AbyssSystem:IsNetDataReady()
  return self:GetAbyssMainSystem().bAbyssDataValid == true
end

function SM_Common_AbyssSystem:GetAbyssSnapShot()
  return self:GetAbyssMainSystem():GetAbyssSnapShot()
end

function SM_Common_AbyssSystem:ReqEnterAbyss(AbyssID, LayerIndex, RoomIndex)
  return self:GetAbyssMainSystem():ReqEnterAbyss(AbyssID, LayerIndex, RoomIndex)
end

function SM_Common_AbyssSystem:ReqGiveUpProgress()
  return self:GetAbyssMainSystem():ReqGiveUpProgress()
end

function SM_Common_AbyssSystem:GetActivePermnantAbyssID()
  return self:GetAbyssMainSystem():GetCurrentAbyssID(false)
end

function SM_Common_AbyssSystem:GetActiveRotationAbyssID()
  return self:GetAbyssMainSystem():GetCurrentAbyssID(true)
end

function SM_Common_AbyssSystem:GetActiveAbyssList()
  return self:GetAbyssMainSystem():GetActiveAbyssList()
end

function SM_Common_AbyssSystem:GetAbyssInfoByID(AbyssID)
  return self:GetAbyssMainSystem():GetAbyssInfoByID(AbyssID)
end

function SM_Common_AbyssSystem:ReqAbyssStarReward(AbyssID)
  return self:GetAbyssMainSystem():ReqAbyssStarReward(AbyssID)
end

function SM_Common_AbyssSystem:RegisterAbyssDataUpdate(LuaObject, Callback, ...)
  return self:GetAbyssMainSystem().OnAbyssDataUpdateDelegate:Register(LuaObject, Callback)
end

function SM_Common_AbyssSystem:UnregisterAbyssDataUpdate(BindID)
  return self:GetAbyssMainSystem().OnAbyssDataUpdateDelegate:UnRegister(BindID)
end

function SM_Common_AbyssSystem:RegisterAbyssDataInfoReady(LuaObject, Callback)
  local AbyssMainSystem = self:GetAbyssMainSystem()
  local Delegate = AbyssMainSystem and AbyssMainSystem.OnAbyssDataInfoReadyDelegate
  if Delegate then
    return Delegate:Register(LuaObject, Callback)
  end
  return nil
end

function SM_Common_AbyssSystem:UnregisterAbyssDataInfoReady(BindID)
  if not BindID then
    return
  end
  local AbyssMainSystem = self:GetAbyssMainSystem()
  local Delegate = AbyssMainSystem and AbyssMainSystem.OnAbyssDataInfoReadyDelegate
  if Delegate and Delegate.BindInfo and Delegate.BindInfo[BindID] then
    return Delegate:UnRegister(BindID)
  end
end

function SM_Common_AbyssSystem:LeaveAbyss(bContinue)
  return self:GetAbyssMainSystem():LeaveAbyss(bContinue)
end

function SM_Common_AbyssSystem:GetAbyssMainSystem()
  return self:GetSubModuleSystem("AbyssMain")
end

return SM_Common_AbyssSystem
