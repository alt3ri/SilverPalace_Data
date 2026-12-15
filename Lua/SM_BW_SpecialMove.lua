local SM_BW_SpecialMove = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_SpecialMove.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SpecialMove/SMC_BW_SpecialMove"):New()
SM_BW_SpecialMove.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SpecialMove/SL_BW_SpecialMove"):New()

function SM_BW_SpecialMove:OnConstruct(MainModuleConfig)
end

function SM_BW_SpecialMove:OnInitialize(MainModuleConfig)
end

function SM_BW_SpecialMove:NeedAutoTickSystem()
  return true
end

function SM_BW_SpecialMove:OnUnInitialize()
end

function SM_BW_SpecialMove:GetCurrentHookID()
  local SPSpecialMgr = self:GetSPSpecialMoveManager()
  if SPSpecialMgr then
    return SPSpecialMgr:GetCurrentHookID()
  end
  return -1
end

function SM_BW_SpecialMove:GetCurrentTrackFlyingID()
  local SPSpecialMgr = self:GetSPSpecialMoveManager()
  if SPSpecialMgr then
    return SPSpecialMgr:GetCurrentTrackFlyingID()
  end
  return -1
end

function SM_BW_SpecialMove:GetSPSpecialMoveManager()
  return self.SubSystems.SpecialMove_Manager and self.SubSystems.SpecialMove_Manager:GetSPSpecialMoveManager() or nil
end

return SM_BW_SpecialMove
