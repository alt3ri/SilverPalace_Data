local SM_Common_AirWall = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AirWall.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AirWall/SMC_Common_AirWall"):New()
SM_Common_AirWall.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AirWall/SL_Common_AirWall"):New()

function SM_Common_AirWall:OnConstruct(MainModuleConfig)
end

function SM_Common_AirWall:OnInitialize(MainModuleConfig)
end

function SM_Common_AirWall:OnUnInitialize()
end

function SM_Common_AirWall:NeedAutoTickSystem()
  return true
end

function SM_Common_AirWall:RegisterOnAirWallExitInnerBorder(luaobject, callback, ...)
  return self.SubSystems.AirWallSystem:RegisterOnAirWallExitInnerBorder(luaobject, callback, ...)
end

function SM_Common_AirWall:UnRegisterOnAirWallExitInnerBorder(BindID)
  self.SubSystems.AirWallSystem:UnRegisterOnAirWallExitInnerBorder(BindID)
end

function SM_Common_AirWall:GetIsInAirWallArea()
  local IsInAirWallArea = self.SubSystems.AirWallSystem:GetIsInAirWallArea()
  if nil == IsInAirWallArea then
    IsInAirWallArea = false
  end
  return IsInAirWallArea
end

function SM_Common_AirWall:SetAirWallPostProcessByIndex(bEnter, VignetteIndex, CheckTime)
  self.SubSystems.AirWallPostProcess:SetAirWallPostProcessByIndex(bEnter, VignetteIndex, CheckTime)
end

function SM_Common_AirWall:SetAirWallPostProcessByBlendTime(bEnter, BlendTime, CheckTime)
  self.SubSystems.AirWallPostProcess:SetAirWallPostProcessByBlendTime(bEnter, BlendTime, CheckTime)
end

return SM_Common_AirWall
